//! The source tree and its reader: `v3/ast/sexpr.shard`'s twin, function for function.
//!
//! A file's bytes are read as the language reads them and by nothing else — its
//! whitespace, its delimiters, its numerals, its string escapes, a universe list on a
//! name. No name has a meaning here. A file that does not read is refused with the
//! language's reason and the byte offset where reading stopped, as the loader's
//! `READ-ERROR` record has them.
//!
//! The tree is `SExpr`'s, constructor for constructor. Two things differ from the shard
//! text, neither in what is read: positions are offsets into the file where the shard
//! reader holds the input that is left, and a string's bytes are `u8` — the shard reader
//! computes the bytes of a `\u{…}` escape with no bound, so that a number from U+400000 up
//! has a first "byte" past 255; here it stands as 255, which is no UTF-8 either, and
//! every use of a string that is no UTF-8 is refused (`read.rs`).

use crate::ast::IntLit;

/// `SExpr` (sexpr.shard): a numeral of any sign, a symbol, a symbol with its universe
/// list, a string as its bytes, a list.
#[derive(Clone, Debug, PartialEq)]
pub enum Value {
    Num(IntLit),
    Sym(String),
    SymU(String, Vec<Value>),
    Str(Vec<u8>),
    List(Vec<Value>),
}

impl Value {
    pub fn symbol(s: &str) -> Value {
        Value::Sym(s.to_string())
    }
    pub fn list(items: Vec<Value>) -> Value {
        Value::List(items)
    }
    /// A plain symbol's text. A symbol with a universe list is none: a program takes no
    /// universe arguments (classify.shard: `bad_universe_suffix`), and each of the shard
    /// readers this one follows matches `(SSym x)` alone where it wants a name.
    pub fn as_symbol(&self) -> Option<&str> {
        match self {
            Value::Sym(s) => Some(s),
            _ => None,
        }
    }
    /// A symbol's text, with a universe list or without: for the few places where the
    /// shard twin reads through the list (`(SSymU x _)` taken as `x`).
    pub fn as_name(&self) -> Option<&str> {
        match self {
            Value::Sym(s) | Value::SymU(s, _) => Some(s),
            _ => None,
        }
    }
    /// A string's bytes, as written with its escapes decoded: UTF-8 or not.
    pub fn as_string(&self) -> Option<&[u8]> {
        match self {
            Value::Str(bs) => Some(bs),
            _ => None,
        }
    }
    pub fn as_num(&self) -> Option<&IntLit> {
        match self {
            Value::Num(n) => Some(n),
            _ => None,
        }
    }
    /// A numeral that is a position: not negative, and within the machine's word.
    pub fn as_index(&self) -> Option<usize> {
        use num_traits::ToPrimitive;
        self.as_num().and_then(|n| n.to_usize())
    }
    pub fn list_iter(&self) -> Option<std::slice::Iter<'_, Value>> {
        match self {
            Value::List(xs) => Some(xs.iter()),
            _ => None,
        }
    }
    /// The empty list.
    pub fn is_null(&self) -> bool {
        matches!(self, Value::List(xs) if xs.is_empty())
    }
}

/// `show_sexpr`: the tree on one line, a string's printable escapes written back and its
/// other bytes as they are (bytes that are no UTF-8 shown by the replacement character:
/// this text is for a message, never read back).
impl std::fmt::Display for Value {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        fn items(f: &mut std::fmt::Formatter<'_>, xs: &[Value]) -> std::fmt::Result {
            for (i, x) in xs.iter().enumerate() {
                if i > 0 {
                    f.write_str(" ")?;
                }
                write!(f, "{x}")?;
            }
            Ok(())
        }
        match self {
            Value::Num(n) => write!(f, "{n}"),
            Value::Sym(s) => f.write_str(s),
            Value::SymU(s, ls) => {
                write!(f, "{s}.{{")?;
                items(f, ls)?;
                f.write_str("}")
            }
            Value::Str(bs) => {
                let mut out: Vec<u8> = Vec::with_capacity(bs.len() + 2);
                for &b in bs {
                    match b {
                        b'"' => out.extend(b"\\\""),
                        b'\\' => out.extend(b"\\\\"),
                        b'\n' => out.extend(b"\\n"),
                        b'\t' => out.extend(b"\\t"),
                        b'\r' => out.extend(b"\\r"),
                        _ => out.push(b),
                    }
                }
                write!(f, "\"{}\"", String::from_utf8_lossy(&out))
            }
            Value::List(xs) => {
                f.write_str("(")?;
                items(f, xs)?;
                f.write_str(")")
            }
        }
    }
}

/// Why a file does not read, and the byte offset where reading stopped.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub struct ReadError(pub &'static str, pub usize);

impl std::fmt::Display for ReadError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "read error {}: at byte {}", self.0, self.1)
    }
}

/// `SRes`: a tree and where the input goes on; nothing but whitespace and comments was
/// left; or an error.
type Res = Result<Option<(Value, usize)>, ReadError>;

fn fail<T>(reason: &'static str, at: usize) -> Result<T, ReadError> {
    Err(ReadError(reason, at))
}

/// The language's whitespace (kernel/util.shard `byte_ws`): space, line feed, carriage
/// return, tab — and no other. A form feed or a no-break space is a character of a symbol.
fn is_ws(c: u8) -> bool {
    matches!(c, b' ' | b'\n' | b'\r' | b'\t')
}

/// A delimiter ends an atom: whitespace, the parentheses, the string quote, the comment
/// mark and both braces.
fn is_delim(c: u8) -> bool {
    is_ws(c) || matches!(c, b'(' | b')' | b'"' | b';' | b'{' | b'}')
}

fn hex_val(c: u8) -> Option<u32> {
    (c as char).to_digit(16)
}

/// `read_budget`: what a file's reading may spend — a tree and each item of a list one.
const READ_BUDGET: i64 = 100_000_000;

struct Reader<'a> {
    src: &'a [u8],
}

impl Reader<'_> {
    fn at(&self, i: usize) -> Option<u8> {
        self.src.get(i).copied()
    }

    /// Past whitespace and comments, a comment running from `;` to the line's end.
    fn skip_blank(&self, mut i: usize) -> usize {
        while let Some(c) = self.at(i) {
            if is_ws(c) {
                i += 1;
            } else if c == b';' {
                i += 1;
                while let Some(d) = self.at(i) {
                    i += 1;
                    if d == b'\n' {
                        break;
                    }
                }
            } else {
                break;
            }
        }
        i
    }

    /// One tree from the input, whitespace and comments skipped first.
    fn read_expr(&self, i0: usize, fuel: i64) -> Res {
        if fuel < 0 {
            return fail("reader_fuel", i0);
        }
        let i = self.skip_blank(i0);
        let Some(c) = self.at(i) else { return Ok(None) };
        match c {
            b'(' => self.read_list(i + 1, fuel - 1),
            b')' => fail("unexpected_close", i),
            b'"' => self.read_string(i + 1, i),
            b'\'' => fail("no_quote", i),
            b'{' | b'}' => fail("stray_brace", i),
            _ => self.read_atom(i, fuel - 1),
        }
    }

    /// After `(`: the items to the matching `)`. The shard reader spends one of its budget
    /// for each item as it goes along the list; so here.
    fn read_list(&self, i0: usize, mut fuel: i64) -> Res {
        let mut acc = Vec::new();
        let mut i = i0;
        loop {
            if fuel < 0 {
                return fail("reader_fuel", i);
            }
            let j = self.skip_blank(i);
            match self.at(j) {
                None => return fail("unterminated_list", j),
                Some(b')') => return Ok(Some((Value::List(acc), j + 1))),
                Some(_) => match self.read_expr(j, fuel - 1)? {
                    Some((x, rest)) => {
                        acc.push(x);
                        i = rest;
                        fuel -= 1;
                    }
                    None => return fail("unterminated_list", j),
                },
            }
        }
    }

    /// A numeral or a symbol, with its universe list where the atom ends in `.` and `{`
    /// follows.
    fn read_atom(&self, i: usize, fuel: i64) -> Res {
        let mut end = i;
        while self.at(end).is_some_and(|c| !is_delim(c)) {
            end += 1;
        }
        let a = &self.src[i..end];
        let Some(&c0) = a.first() else { return fail("empty_atom", i) };
        let digits = |ds: &[u8]| -> Option<IntLit> {
            if ds.iter().all(|d| d.is_ascii_digit()) { IntLit::parse_bytes(ds, 10) } else { None }
        };
        if c0.is_ascii_digit() {
            return match digits(a) {
                Some(n) => Ok(Some((Value::Num(n), end))),
                None => fail("bad_numeral", i),
            };
        }
        if c0 == b'-' && a.get(1).is_some_and(|d| d.is_ascii_digit()) {
            // `-7`: a numeral
            return match digits(&a[1..]) {
                Some(n) => Ok(Some((Value::Num(-n), end))),
                None => fail("bad_numeral", i),
            };
        }
        // a symbol is text: bytes that are no UTF-8 name nothing
        let dot = a.last() == Some(&b'.');
        let name = if dot { &a[..a.len() - 1] } else { a };
        let Ok(x) = std::str::from_utf8(name) else { return fail("bad_symbol", i) };
        let brace = self.at(end) == Some(b'{');
        match (dot, brace) {
            (true, true) => self.read_levels(end + 1, x, fuel),
            (false, false) => Ok(Some((Value::Sym(x.to_string()), end))),
            _ => fail("bad_universe_suffix", i),
        }
    }

    /// After `NAME.{`: the level terms to `}`.
    fn read_levels(&self, i0: usize, s: &str, mut fuel: i64) -> Res {
        let mut acc = Vec::new();
        let mut i = i0;
        loop {
            if fuel < 0 {
                return fail("reader_fuel", i);
            }
            let j = self.skip_blank(i);
            match self.at(j) {
                None => return fail("unterminated_universe_list", j),
                Some(b'}') => return Ok(Some((Value::SymU(s.to_string(), acc), j + 1))),
                Some(_) => match self.read_expr(j, fuel - 1)? {
                    Some((x, rest)) => {
                        acc.push(x);
                        i = rest;
                        fuel -= 1;
                    }
                    None => return fail("unterminated_universe_list", j),
                },
            }
        }
    }

    /// After the opening quote: the bytes to the closing quote, escapes decoded — `\n`,
    /// `\t`, `\r`, `\\`, `\"`, `\xHH` (one byte) and `\u{H…}` (one to six hex digits, as
    /// UTF-8). Every other byte is taken as written. `start` is where the quote stands.
    fn read_string(&self, mut i: usize, start: usize) -> Res {
        let mut acc: Vec<u8> = Vec::new();
        loop {
            let Some(c) = self.at(i) else { return fail("unterminated_string", start) };
            if c == b'"' {
                return Ok(Some((Value::Str(acc), i + 1)));
            }
            if c != b'\\' {
                acc.push(c);
                i += 1;
                continue;
            }
            let Some(e) = self.at(i + 1) else { return fail("unterminated_string", start) };
            match e {
                b'n' => acc.push(b'\n'),
                b't' => acc.push(b'\t'),
                b'r' => acc.push(b'\r'),
                b'\\' => acc.push(b'\\'),
                b'"' => acc.push(b'"'),
                b'x' => {
                    let (Some(h1), Some(h2)) = (self.at(i + 2).and_then(hex_val), self.at(i + 3).and_then(hex_val)) else {
                        return fail("bad_escape", i);
                    };
                    acc.push((16 * h1 + h2) as u8);
                    i += 4;
                    continue;
                }
                b'u' => {
                    if self.at(i + 2) != Some(b'{') {
                        return fail("bad_escape", i);
                    }
                    // every hex digit that follows; more than six are refused
                    let (mut j, mut cp, mut k) = (i + 3, 0u32, 0usize);
                    while let Some(h) = self.at(j).and_then(hex_val) {
                        cp = if k < 6 { cp * 16 + h } else { cp };
                        k += 1;
                        j += 1;
                    }
                    if self.at(j) != Some(b'}') || k == 0 || k > 6 {
                        return fail("bad_escape", i);
                    }
                    utf8_of(cp, &mut acc);
                    i = j + 1;
                    continue;
                }
                _ => return fail("bad_escape", i),
            }
            i += 2;
        }
    }
}

/// `utf8_of`: a number as UTF-8 bytes, by the encoding's arithmetic and with no test of
/// the number — a surrogate's three bytes are no UTF-8, and a number from U+400000 up has
/// a first byte past 255 in the shard reader, 255 here (the file's head).
fn utf8_of(cp: u32, out: &mut Vec<u8>) {
    let tail = |sh: u32| (128 + ((cp >> sh) & 63)) as u8;
    if cp < 128 {
        out.push(cp as u8);
    } else if cp < 2048 {
        out.extend([(192 + (cp >> 6)) as u8, tail(0)]);
    } else if cp < 65536 {
        out.extend([(224 + (cp >> 12)) as u8, tail(6), tail(0)]);
    } else {
        out.extend([(240 + (cp >> 18)).min(255) as u8, tail(12), tail(6), tail(0)]);
    }
}

/// `read_all`: every top-level tree of a file, or the first error and its byte offset.
pub fn read_all(src: &[u8]) -> Result<Vec<Value>, ReadError> {
    let rd = Reader { src };
    let mut out = Vec::new();
    let mut i = 0;
    let mut fuel = READ_BUDGET;
    loop {
        if fuel < 0 {
            return fail("reader_fuel", i);
        }
        match rd.read_expr(i, fuel)? {
            None => return Ok(out),
            Some((x, rest)) => {
                out.push(x);
                i = rest;
                fuel -= 1;
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn read(s: &[u8]) -> Result<Vec<Value>, ReadError> {
        read_all(s)
    }
    fn one(s: &[u8]) -> Value {
        let mut xs = read(s).unwrap_or_else(|e| panic!("{}: {e}", String::from_utf8_lossy(s)));
        assert_eq!(xs.len(), 1, "{}", String::from_utf8_lossy(s));
        xs.remove(0)
    }
    fn sym(s: &str) -> Value {
        Value::symbol(s)
    }
    fn num(n: i64) -> Value {
        Value::Num(n.into())
    }
    fn st(bs: &[u8]) -> Value {
        Value::Str(bs.to_vec())
    }

    /// The escapes are the language's: `\xHH` is one byte and takes no `;`, `\u{H…}` is
    /// UTF-8, and no other letter after a backslash is read.
    #[test]
    fn a_string_is_read_by_the_languages_escapes() {
        assert_eq!(one(br#""a\n\t\r\\\"b""#), st(b"a\n\t\r\\\"b"));
        assert_eq!(one(br#""\x41;""#), st(b"A;"));
        assert_eq!(one(br#""\x41""#), st(b"A"));
        assert_eq!(one(br#""\xff\x00""#), st(&[255, 0]));
        assert_eq!(one(br#""\u{20AC}""#), st("€".as_bytes()));
        assert_eq!(one(br#""\u{41}\u{e9}\u{10FFFF}""#), st("Aé\u{10FFFF}".as_bytes()));
        // a surrogate's bytes are written, and are no UTF-8
        assert_eq!(one(br#""\u{D800}""#), st(&[0xED, 0xA0, 0x80]));
        assert!(std::str::from_utf8(one(br#""\u{FFFFFF}""#).as_string().unwrap()).is_err());
        // a byte from 128 up as written, a line break included
        assert_eq!(one(b"\"\xff\n\xc3\xa9\""), st(b"\xff\n\xc3\xa9"));
        for bad in [
            &br#""\a""#[..],
            br#""\b""#,
            br#""\f""#,
            br#""\v""#,
            br#""\|""#,
            br#""\0""#,
            br#""\x4""#,
            br#""\x4g""#,
            br#""\x"#,
            br#""\u""#,
            br#""\u"#,
            br#""\u{}""#,
            br#""\u{1234567}""#,
            br#""\u{12""#,
            br#""\u{g}""#,
            br#""\u41""#,
        ] {
            assert_eq!(read(bad).map_err(|e| e.0), Err("bad_escape"), "{}", String::from_utf8_lossy(bad));
        }
        assert_eq!(read(br#"(f "abc"#), Err(ReadError("unterminated_string", 3)));
        assert_eq!(read(br#""abc\"#), Err(ReadError("unterminated_string", 0)));
        // the offset of a bad escape is its backslash
        assert_eq!(read(br#"(f "ab\q")"#), Err(ReadError("bad_escape", 6)));
    }

    /// A symbol is any run of bytes to a delimiter: what a Scheme reader takes for a
    /// quote, a character, a boolean, a vector or a pair is a symbol or refused here.
    #[test]
    fn a_symbol_is_the_languages() {
        for s in ["+5", "#t", "#\\a", "`x", ",x", "|a", "[x]", "a.b", "f'", "<=", "α", "__big", "@f", "-", "-x", "q.\u{c}b", "a\u{a0}b"] {
            assert_eq!(one(s.as_bytes()), sym(s), "{s}");
        }
        assert_eq!(one(b"(f\"a\"g)"), Value::list(vec![sym("f"), st(b"a"), sym("g")]));
        assert_eq!(one(b"(a;c\n b)"), Value::list(vec![sym("a"), sym("b")]));
        assert_eq!(read(b"'x"), Err(ReadError("no_quote", 0)));
        assert_eq!(read(b"(f 'x)"), Err(ReadError("no_quote", 3)));
        assert_eq!(read(b"(a . b)"), Err(ReadError("bad_universe_suffix", 3)));
        assert_eq!(read(b"(use Init.)"), Err(ReadError("bad_universe_suffix", 5)));
        assert_eq!(read(b"a{"), Err(ReadError("bad_universe_suffix", 0)));
        assert_eq!(read(b"{"), Err(ReadError("stray_brace", 0)));
        assert_eq!(read(b"(f })"), Err(ReadError("stray_brace", 3)));
        assert_eq!(read(b"(f \xff)"), Err(ReadError("bad_symbol", 3)));
        assert_eq!(read(b"(f"), Err(ReadError("unterminated_list", 2)));
        assert_eq!(read(b"(f ; c"), Err(ReadError("unterminated_list", 6)));
        assert_eq!(read(b")"), Err(ReadError("unexpected_close", 0)));
        // a byte that is no UTF-8 in a comment is no part of what is read
        assert_eq!(read(b"; \xff\n(f) ; \xfe"), Ok(vec![Value::list(vec![sym("f")])]));
        assert_eq!(read(b" \t\r\n"), Ok(vec![]));
    }

    #[test]
    fn a_numeral_is_digits_throughout_and_of_any_size() {
        assert_eq!(one(b"42"), num(42));
        assert_eq!(one(b"-7"), num(-7));
        assert_eq!(one(b"-0"), num(0));
        assert_eq!(one(b"007"), num(7));
        let big = "99999999999999999999999999999999";
        assert_eq!(one(big.as_bytes()), Value::Num(big.parse().unwrap()));
        assert_eq!(one(format!("-{big}").as_bytes()), Value::Num(-big.parse::<IntLit>().unwrap()));
        for bad in ["7x", "1.", "-1.", "1e5", "0x10", "-7-", "1_000"] {
            assert_eq!(read(bad.as_bytes()).map_err(|e| e.0), Err("bad_numeral"), "{bad}");
        }
        assert_eq!(one(b"-"), sym("-"));
        assert_eq!(one(b"-x"), sym("-x"));
        assert_eq!(one(b"+5"), sym("+5"));
        assert_eq!(one(b"(proj S 1 x)").list_iter().unwrap().nth(2).unwrap().as_index(), Some(1));
        assert_eq!(num(-1).as_index(), None);
    }

    /// A universe list is kept on its symbol, which is then no plain symbol: a `use` line
    /// that holds one is no shorter line, and a program has no reading of it.
    #[test]
    fn a_universe_list_stays_on_its_symbol() {
        let v = one(b"(f (PProd.{1 u} Nat Nat))");
        let inner = v.list_iter().unwrap().nth(1).unwrap().list_iter().unwrap().next().unwrap().clone();
        assert_eq!(inner, Value::SymU("PProd".into(), vec![num(1), sym("u")]));
        assert_eq!(inner.as_symbol(), None);
        assert_eq!(inner.as_name(), Some("PProd"));
        assert_eq!(format!("{v}"), "(f (PProd.{1 u} Nat Nat))");
        assert_eq!(one(b"List.{}"), Value::SymU("List".into(), vec![]));
        // what follows the list is the next token
        assert_eq!(
            one(b"(us.{1}e Init)"),
            Value::list(vec![Value::SymU("us".into(), vec![num(1)]), sym("e"), sym("Init")])
        );
        let u = one(b"(use Init.{1})");
        assert_eq!(u.list_iter().unwrap().nth(1).unwrap().as_symbol(), None);
        assert_eq!(
            one(b"(f Nat.{0}.succ)"),
            Value::list(vec![sym("f"), Value::SymU("Nat".into(), vec![num(0)]), sym(".succ")])
        );
        assert_eq!(read(b"(f Nat.{0"), Err(ReadError("unterminated_universe_list", 9)));
        assert_eq!(read(b"Nat. {0}").map_err(|e| e.0), Err("bad_universe_suffix"));
    }

    #[test]
    fn a_tree_is_shown_as_it_reads_back() {
        for s in ["(f \"a\\n\\t\\r\\\\\\\"b\" -3 (g) () x.{u v})", "\"é\"", "()"] {
            assert_eq!(format!("{}", one(s.as_bytes())), s);
        }
        assert!(one(b"()").is_null());
        assert!(!one(b"(())").is_null());
    }
}
