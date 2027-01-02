//! The bootstrap evaluator: it reads a shard program's sources — the
//! toolchain's own (v3/kernel/) first of all — and runs them.
//!
//! The crate is in the trust base (docs/LAW.md "The trust base"). Its only
//! contract is to load and evaluate programs faithfully — no proof work
//! happens here. The checker and everything above it are programs this
//! evaluator runs.
//!
//! `plain` reads a closure as the V3 loader's plain route reads it: files as
//! modules under a root, names as identities, `use`, views linked to their
//! implementations; from the source and a table of facts about the constants
//! of Init it cites. `eval` runs what it read; `prim` is the
//! primitives' table. `v3/kernel/test/parity_test.sh` (the toolchain's
//! closures) and `plain_test.sh` (ordinary ones) compare the reader with the
//! loader.

pub mod ast;
pub mod eval;
pub mod plain;
pub mod prim;

// The process allocator. The evaluator's values are reference-counted
// constructor blocks and BigInts, allocated and freed at the dispatch rate;
// mimalloc's thread-local free lists make that materially cheaper than
// glibc's.
#[global_allocator]
static GLOBAL: mimalloc::MiMalloc = mimalloc::MiMalloc;

#[cfg(test)]
mod tests {
    use super::*;

    /// What a toolchain file opens of Init: the types these sources cite, and the constructors
    /// of `Bool`, `List` and `Option` by name (`Prod.mk` is written under its type).
    const OPEN: &str = "(use Init Bool Int List Nat Option Prod)\n(use Init.Bool false true)\n(use Init.List cons nil)\n(use Init.Option none some)\n";

    /// The table the toolchain's sources are read by, the tree's own.
    const FACTS: &str = include_str!("../../v3/kernel/init.facts");

    /// A closure on disk under a scratch root of its own: its files (the last
    /// is the root file), the facts.
    fn closure(files: &[(&str, &str)], facts: &str) -> (std::path::PathBuf, plain::Loader) {
        let (root, l) = try_closure(files, facts);
        (root, l.expect("the closure loads"))
    }

    /// The same, for a closure that may be refused.
    fn try_closure(files: &[(&str, &str)], facts: &str) -> (std::path::PathBuf, Result<plain::Loader, plain::LoadError>) {
        use std::sync::atomic::{AtomicUsize, Ordering};
        static N: AtomicUsize = AtomicUsize::new(0);
        let root = std::env::temp_dir().join(format!("shard_boot_{}_{}", std::process::id(), N.fetch_add(1, Ordering::Relaxed)));
        let _ = std::fs::remove_dir_all(&root);
        for (rel, src) in files {
            let p = root.join(rel);
            std::fs::create_dir_all(p.parent().unwrap()).unwrap();
            std::fs::write(&p, src).unwrap();
        }
        let fp = root.join("facts");
        std::fs::write(&fp, facts).unwrap();
        let entry = root.join(files.last().unwrap().0);
        let l = plain::load(&root, Some(&fp), None, &[entry]);
        (root, l)
    }

    /// A toolchain file `kernel/t.shard` holding `src` under those opens, read whole by the
    /// tree's table.
    fn toolchain(src: &str) -> plain::Loader {
        let file = format!("{OPEN}{src}\n");
        let (root, l) = closure(&[("kernel/t.shard", &file)], FACTS);
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        l
    }

    /// The value of `call` in a toolchain file holding `src`.
    fn eval_str(src: &str, call: &str) -> ast::Expr {
        let l = toolchain(&format!("{src}\n(fn probe () Int {call})"));
        let m = plain::out::module(&l.t);
        eval::eval(&m, &ast::Expr::Call("kernel.t.probe".into(), vec![])).expect("eval succeeds")
    }

    fn has_line(l: &plain::Loader, line: &str) {
        let dump = plain::out::dump(&l.t);
        assert!(dump.lines().any(|x| x == line), "no line `{line}` in\n{dump}");
    }

    fn int(n: i64) -> ast::Expr {
        ast::Expr::IntLit(n.into())
    }

    fn true_v() -> ast::Expr {
        ast::Expr::Ctor("True".into(), Vec::new())
    }
    fn false_v() -> ast::Expr {
        ast::Expr::Ctor("False".into(), Vec::new())
    }

    /// A constructor value: `nctor("Foo", vec![…])` is `Ctor("Foo", […])`.
    fn nctor(name: &str, args: Vec<ast::Expr>) -> ast::Expr {
        ast::Expr::Ctor(name.into(), args)
    }

    /// A (List X) value of the runtime's cells from element values.
    fn expr_spine(items: Vec<ast::Expr>) -> ast::Expr {
        let mut acc = nctor("Nil", Vec::new());
        for it in items.into_iter().rev() {
            acc = nctor("Cons", vec![it, acc]);
        }
        acc
    }

    /// The `(List Int)` value `(Cons x0 (Cons x1 … Nil))`.
    fn int_list(xs: &[i64]) -> ast::Expr {
        expr_spine(xs.iter().map(|&x| int(x)).collect())
    }

    // ------------------------------------------------------------------
    // String literals: "abc" is the library's text (std/string; docs/LAW.md
    // §6, 61) — the text module's function from bytes at the literal's
    // UTF-8 —, and a file that holds one is given the module.
    // ------------------------------------------------------------------

    /// The library's text module, the three modules it stands on — a run of bytes, a byte and
    /// the library's list — and the file that makes a list of the library's of Lean's and
    /// back, as the tree has them: a scratch root that holds them is a root with a library.
    const TEXT_MODULE: [(&str, &str); 9] = [
        ("std/list/mod.req.shard", include_str!("../../v3/std/list/mod.req.shard")),
        ("std/list/list.shard", include_str!("../../v3/std/list/list.shard")),
        ("std/list_init.shard", include_str!("../../v3/std/list_init.shard")),
        ("std/uint/mod.req.shard", include_str!("../../v3/std/uint/mod.req.shard")),
        ("std/uint/uint.shard", include_str!("../../v3/std/uint/uint.shard")),
        ("std/bytearray/mod.req.shard", include_str!("../../v3/std/bytearray/mod.req.shard")),
        ("std/bytearray/bytearray.shard", include_str!("../../v3/std/bytearray/bytearray.shard")),
        ("std/string/mod.req.shard", include_str!("../../v3/std/string/mod.req.shard")),
        ("std/string/string.shard", include_str!("../../v3/std/string/string.shard")),
    ];

    /// The value of `call`, a `(List Nat)`, in a toolchain file holding `src` under a root
    /// that holds the text module. `(bytes s)` is there the numbers of a text's bytes: the
    /// text's run of bytes, which the byte array's module gives as numbers, a list of the
    /// library's made Lean's for a file that is on Lean's lists.
    fn eval_with_text(src: &str, call: &str) -> ast::Expr {
        let bytes = "(fn bytes ((s std.string.String)) (List Nat) \
                     (std.list_init.List.toInit (std.bytearray.ByteArray.toNats (std.string.String.toUTF8 s))))";
        let file = format!("(import \"../std/bytearray\")\n(import \"../std/list_init.shard\")\n{OPEN}{bytes}\n{src}\n(fn probe () (List Nat) {call})\n");
        let mut files: Vec<(&str, &str)> = TEXT_MODULE.to_vec();
        files.push(("kernel/t.shard", &file));
        let (root, l) = closure(&files, FACTS);
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        let m = plain::out::module(&l.t);
        eval::eval(&m, &ast::Expr::Call("kernel.t.probe".into(), vec![])).expect("eval succeeds")
    }

    #[test]
    fn string_literal_is_the_librarys_text() {
        let m = "(fn id ((x Int)) Int x)";
        // 'x'=120, '+'=43, 'y'=121.
        assert_eq!(eval_with_text(m, "(bytes \"x+y\")"), int_list(&[120, 43, 121]));
        // The empty text has no byte.
        assert_eq!(eval_with_text(m, "(bytes \"\")"), int_list(&[]));
        // Digits are their ASCII codes, not their numeric value.
        assert_eq!(eval_with_text(m, "(bytes \"0\")"), int_list(&[48]));
        // Bytes, not code points: λ (U+03BB) is two.
        assert_eq!(eval_with_text(m, "(bytes \"λ\")"), int_list(&[0xCE, 0xBB]));
    }

    /// A text is no list: a list-shaped fn takes the numbers of its bytes, which the two
    /// modules' functions read, and two texts joined have the bytes of both.
    #[test]
    fn text_bytes_are_a_list() {
        let m = "(fn tail ((xs (List Nat))) (List Nat) \
                   (match xs (nil nil) ((cons _ r) r)))";
        assert_eq!(eval_with_text(m, "(tail (bytes \"hello\"))"), int_list(&[101, 108, 108, 111]));
        assert_eq!(
            eval_with_text(m, "(bytes (std.string.String.append \"a\" \"bc\"))"),
            int_list(&[97, 98, 99])
        );
    }

    /// A root that holds no library: the module a literal's file is given is not found, and
    /// the closure does not load — a literal is read as nothing else.
    #[test]
    fn string_literal_needs_the_text_module() {
        use std::sync::atomic::{AtomicUsize, Ordering};
        static N: AtomicUsize = AtomicUsize::new(0);
        let root = std::env::temp_dir().join(format!("shard_boot_notext_{}_{}", std::process::id(), N.fetch_add(1, Ordering::Relaxed)));
        let _ = std::fs::remove_dir_all(&root);
        let p = root.join("kernel/t.shard");
        std::fs::create_dir_all(p.parent().unwrap()).unwrap();
        std::fs::write(&p, format!("{OPEN}(fn probe () Int 0)\n(fn g () Int \"x\")\n")).unwrap();
        let fp = root.join("facts");
        std::fs::write(&fp, FACTS).unwrap();
        let r = plain::load(&root, Some(&fp), None, &[p]);
        let _ = std::fs::remove_dir_all(&root);
        match r {
            Err(e) => assert!(e.0.contains("std/string") || e.0.contains("std.string"), "{}", e.0),
            Ok(l) => assert!(l.t.unread.iter().any(|u| format!("{u:?}").contains("no_text")), "{:?}", l.t.unread),
        }
    }

    // ------------------------------------------------------------------
    // A user fn and a primitive.
    // ------------------------------------------------------------------

    #[test]
    fn call_add_two_three() {
        assert_eq!(
            eval_str("(fn add ((a Int) (b Int)) Int (+ a b))", "(add 2 3)"),
            ast::Expr::IntLit(5.into())
        );
    }

    /// Catches arg-order bugs `+` (symmetric) would mask.
    #[test]
    fn call_first_arg() {
        assert_eq!(
            eval_str("(fn first ((a Int) (b Int)) Int a)", "(first 7 9)"),
            ast::Expr::IntLit(7.into())
        );
    }

    // ------------------------------------------------------------------
    // Primitives: one example each.
    // ------------------------------------------------------------------

    #[test]
    fn prim_arithmetic() {
        let m = "(fn id ((x Int)) Int x)";
        assert_eq!(eval_str(m, "(- 10 3)"),     ast::Expr::IntLit(7.into()));
        assert_eq!(eval_str(m, "(* 6 7)"),      ast::Expr::IntLit(42.into()));
        assert_eq!(eval_str(m, "(/ 17 5)"),     ast::Expr::IntLit(3.into()));
        assert_eq!(eval_str(m, "(mod 17 5)"),   ast::Expr::IntLit(2.into()));
        assert_eq!(eval_str(m, "(mod -3 5)"),   ast::Expr::IntLit(2.into()));
    }

    /// Arbitrary precision: arithmetic past i64 range must be exact, not
    /// wrap. A machine integer wraps silently in a release build, and the
    /// checker's arithmetic runs through these primitives.
    #[test]
    fn prim_arithmetic_is_arbitrary_precision() {
        use std::str::FromStr;
        let m = "(fn id ((x Int)) Int x)";
        let big = |s: &str| ast::Expr::IntLit(ast::IntLit::from_str(s).expect("int"));
        // i64::MAX + 1 — the classic wrap.
        assert_eq!(
            eval_str(m, "(+ 9223372036854775807 1)"),
            big("9223372036854775808")
        );
        // i64::MAX² — the product of two large multipliers.
        assert_eq!(
            eval_str(m, "(* 9223372036854775807 9223372036854775807)"),
            big("85070591730234615847396907784232501249")
        );
        // i64::MIN has no i64 negation; -(MIN) must come out exact.
        assert_eq!(
            eval_str(m, "(- 0 -9223372036854775808)"),
            big("9223372036854775808")
        );
        // Round-trip: the huge product divided back down is exact.
        assert_eq!(
            eval_str(
                m,
                "(/ (* 9223372036854775807 9223372036854775807) 9223372036854775807)"
            ),
            big("9223372036854775807")
        );
        // Comparisons see magnitude, not truncated bits.
        assert_eq!(
            eval_str(m, "(< 9223372036854775807 (+ 9223372036854775807 1))"),
            true_v()
        );
    }

    /// The table's paired division entries: `/`+`tmod` (truncating) and
    /// `ediv`+`mod` (Euclidean) each satisfy a = b*q + r across all sign
    /// combinations, with their respective remainder ranges. A source's `/`
    /// and `mod` at Int are Init's `Int.ediv` and `Int.emod`, the Euclidean pair,
    /// and its truncating remainder is `Int.tmod`: the bare `tmod` and `ediv`
    /// are the back end's, and a source that writes one is not read.
    #[test]
    fn prim_division_pairs() {
        let m = "(fn id ((x Int)) Int x)";
        let int = |n: i64| ast::Expr::IntLit(n.into());
        for (a, b) in [(7i64, 10i64), (-7, 10), (7, -10), (-7, -10), (23, 4), (-23, 4)] {
            // truncating pair: q rounds toward zero, r follows the dividend.
            assert_eq!(prim2("/", a, b), Some(int(a / b)), "(/ {a} {b})");
            assert_eq!(prim2("tmod", a, b), Some(int(a % b)), "(tmod {a} {b})");
            // Euclidean pair: 0 <= r < |b|.
            let (eq, er) = (prim2("ediv", a, b).unwrap(), prim2("mod", a, b).unwrap());
            assert_eq!(er, int(a.rem_euclid(b)), "(mod {a} {b})");
            let (ast::Expr::IntLit(eqv), ast::Expr::IntLit(erv)) = (&eq, &er) else {
                panic!("non-int division result");
            };
            assert_eq!(ast::IntLit::from(b) * eqv + erv, a.into(), "ediv/mod identity at ({a}, {b})");
            // the source's pair is the Euclidean one
            assert_eq!(eval_str(m, &format!("(/ {a} {b})")), eq, "source (/ {a} {b})");
            assert_eq!(eval_str(m, &format!("(mod {a} {b})")), er, "source (mod {a} {b})");
            assert_eq!(eval_str(m, &format!("(Int.tmod {a} {b})")), int(a % b), "source (Int.tmod {a} {b})");
        }
        for spelling in ["(fn f ((a Int) (b Int)) Int (ediv a b))", "(fn f ((a Int) (b Int)) Int (tmod a b))"] {
            let file = format!("{OPEN}{spelling}\n");
            let (root, l) = closure(&[("kernel/t.shard", &file)], FACTS);
            let _ = std::fs::remove_dir_all(root);
            assert!(l.t.unread.iter().any(|u| format!("{u:?}").contains("renamed_primitive")), "{spelling}: {:?}", l.t.unread);
        }
    }

    /// `bshl` and `bshr` by any count that is a natural number: Init's
    /// `Int.shiftLeft` and `Int.shiftRight`. A negative count is stuck.
    #[test]
    fn prim_shifts_by_any_count() {
        let int = |n: i64| Some(ast::Expr::IntLit(n.into()));
        assert_eq!(prim2("bshr", 5, 64), int(0));
        assert_eq!(prim2("bshr", -5, 64), int(-1));
        assert_eq!(prim2("bshr", -5, 1), int(-3));
        assert_eq!(prim2("bshr", -1, 5_000_000_000), int(-1));
        assert_eq!(prim2("bshl", 0, 5_000_000_000), int(0));
        assert_eq!(prim2("bshl", 1, 5_000_000_000), None);
        assert_eq!(prim2("bshl", 1, -1), None);
        assert_eq!(prim2("bshr", 1, -1), None);
        let big = prim2("bshl", -5, 100).unwrap();
        assert_eq!(format!("{big:?}").contains("6338253001141147007483516026880"), true, "{big:?}");
    }

    /// A source literal of any size is read exactly (the V3 reader builds
    /// integers by arithmetic and has no ceiling).
    #[test]
    fn oversized_literal_is_exact() {
        use std::str::FromStr;
        let big = "99999999999999999999999999999999";
        let want = ast::Expr::IntLit(ast::IntLit::from_str(big).expect("int"));
        assert_eq!(eval_str("(fn id ((x Int)) Int x)", big), want);
        assert_eq!(eval_str("(fn id ((x Int)) Int x)", &format!("(- 0 -{big})")), want);
    }

    #[test]
    fn prim_bitwise() {
        let m = "(fn id ((x Int)) Int x)";
        assert_eq!(eval_str(m, "(band 12 10)"), ast::Expr::IntLit(8.into()));
        assert_eq!(eval_str(m, "(bor 12 10)"),  ast::Expr::IntLit(14.into()));
        assert_eq!(eval_str(m, "(bxor 12 10)"), ast::Expr::IntLit(6.into()));
        assert_eq!(eval_str(m, "(bshl 1 4)"),   ast::Expr::IntLit(16.into()));
        assert_eq!(eval_str(m, "(bshr 16 2)"),  ast::Expr::IntLit(4.into()));
    }

    /// The three comparisons, in a call and as an `if` condition (the
    /// fused-compare path).
    #[test]
    fn prim_comparisons() {
        let m = "(fn pick ((a Int) (b Int)) Int (if (< a b) 1 (if (= a b) 2 (if (<= b a) 3 4))))";
        assert_eq!(eval_str(m, "(= 3 3)"),  true_v());
        assert_eq!(eval_str(m, "(= 3 4)"),  false_v());
        assert_eq!(eval_str(m, "(< 1 2)"),  true_v());
        assert_eq!(eval_str(m, "(< 2 2)"),  false_v());
        assert_eq!(eval_str(m, "(<= 5 5)"), true_v());
        assert_eq!(eval_str(m, "(<= 6 5)"), false_v());
        assert_eq!(eval_str(m, "(pick 1 2)"), ast::Expr::IntLit(1.into()));
        assert_eq!(eval_str(m, "(pick 2 2)"), ast::Expr::IntLit(2.into()));
        assert_eq!(eval_str(m, "(pick 3 2)"), ast::Expr::IntLit(3.into()));
    }

    #[test]
    fn prim_in_user_fn() {
        assert_eq!(
            eval_str("(fn square ((x Int)) Int (* x x))", "(square 9)"),
            ast::Expr::IntLit(81.into())
        );
    }

    // ------------------------------------------------------------------
    // Control flow — if, match, let — and data types.
    // ------------------------------------------------------------------

    /// `if` dispatches on the boolean a comparison returns — fused with the
    /// comparison, and through a value (`neg` returns the cell, `abs2` reads it).
    #[test]
    fn if_branches() {
        let src = r#"
(fn abs ((x Int)) Int (if (< x 0) (- 0 x) x))
(fn neg ((x Int)) Bool (< x 0))
(fn abs2 ((x Int)) Int (if (neg x) (- 0 x) x))
"#;
        for (input, expected) in [("(abs -5)", 5), ("(abs 7)", 7), ("(abs 0)", 0), ("(abs2 -5)", 5), ("(abs2 7)", 7)] {
            assert_eq!(eval_str(src, input), int(expected));
        }
    }

    /// Constructors as values, no match — Ctor is just data.
    #[test]
    fn ctor_as_value() {
        let src = "(fn make_pair ((x Int) (y Int)) (Prod Int Int) (Prod.mk x y))";
        assert_eq!(eval_str(src, "(make_pair 3 7)"), nctor("Pair", vec![int(3), int(7)]));
    }

    /// Match + recursion: `len` over a List — type defs, ctor recognition,
    /// nested-list values, pattern bindings, BVar resolution under match
    /// arms, and a recursive Call.
    #[test]
    fn match_list_length() {
        let src = r#"
(fn len ((xs (List Int))) Int
  (match xs
    (nil 0)
    ((cons _ rest) (+ 1 (len rest)))))
"#;
        assert_eq!(eval_str(src, "(len (cons 10 (cons 20 (cons 30 nil))))"), int(3));
    }

    /// Nested pattern: `(Cons a (Cons b _))` binds two PVars at
    /// distinct depths, picks up arity from a sub-pattern, and
    /// the body uses both bindings.
    #[test]
    fn match_nested_pattern() {
        let src = r#"
(fn first_two_sum ((xs (List Int))) Int
  (match xs
    ((cons a (cons b _)) (+ a b))
    (_ 0)))
"#;
        assert_eq!(eval_str(src, "(first_two_sum (cons 10 (cons 20 (cons 30 nil))))"), int(30));
        assert_eq!(eval_str(src, "(first_two_sum (cons 5 nil))"), int(0));
        assert_eq!(eval_str(src, "(first_two_sum nil)"), int(0));
    }

    /// Sequential `let`: each right-hand side sees the bindings before it,
    /// the body sees them all. Catches mis-counting of binder depth in a
    /// right-hand side and in the body.
    #[test]
    fn let_sequential() {
        let src = r#"
(fn add_squares ((a Int) (b Int)) Int
  (let ((aa (* a a))
        (bb (+ aa (* b b))))
    (+ aa bb)))
"#;
        assert_eq!(eval_str(src, "(add_squares 3 4)"), int(34));
        has_line(&toolchain(src), "fn kernel.t.add_squares 0 (Int Int) Int (let ((* #1 #1)) (let ((+ #0 (* #1 #1))) (+ #1 #0)))");
    }

    /// A dotted citation names an identity, in full or from the file's own
    /// module down: `Stack.mk` in a term and a pattern, `lib.push` as a call
    /// head, `lib.Stack` as a type — each printed by its last component.
    #[test]
    fn dotted_citations() {
        let src = r#"
(use Init Int)
(type Stack (mk Int))
(fn push ((n Int) (s lib.Stack)) Stack (match s ((Stack.mk k) (Stack.mk (+ k n)))))
(fn top ((s Stack)) Int (match s ((lib.Stack.mk k) k)))
(fn go () Int (top (lib.push 5 (Stack.mk 1))))
"#;
        let (root, l) = closure(&[("lib.shard", src)], "");
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        let m = plain::out::module(&l.t);
        assert_eq!(eval::eval(&m, &ast::Expr::Call("lib.go".into(), vec![])).unwrap(), int(6));
        assert_eq!(
            plain::out::dump(&l.t),
            "fn lib.go 0 () Int (lib.top (lib.push 5 (lib.Stack.mk 1)))\nfn lib.push 0 (Int lib.Stack) lib.Stack (match #0 ((lib.Stack.mk _) (lib.Stack.mk (+ #0 #2))))\nfn lib.top 0 (lib.Stack) Int (match #0 ((lib.Stack.mk _) #0))\ntype lib.Stack 0 (lib.Stack.mk Int)\n"
        );
    }

    /// `(T Type)` binders: a type parameter, in scope for the binders after
    /// it and the result, never a runtime parameter; the dump numbers it by
    /// first occurrence, as the V3 dump does.
    #[test]
    fn type_binders() {
        let src = r#"
(fn first ((T Type) (xs (List T)) (d T)) T
  (match xs (nil d) ((cons x _) x)))
"#;
        let l = toolchain(src);
        let m = plain::out::module(&l.t);
        let f = m.fns.iter().find(|f| f.name == "kernel.t.first").expect("the fn is declared");
        assert_eq!(f.params.len(), 2);
        assert_eq!(f.params[1], f.ret);
        assert!(matches!(f.ret, ast::Type::TVar(_)));
        assert_eq!(eval_str(src, "(first (cons 7 nil) 0)"), int(7));
        has_line(&l, "fn kernel.t.first 1 ((List ?0) ?0) ?0 (match #1 (List.nil #0) ((List.cons _ _) #1))");
        has_line(&l, "type List 1 (List.nil) (List.cons ?0 (List ?0))");
    }

    /// `match` on an `Option`-shaped value — bare zero-arg ctors AND
    /// ctors with bindings in the same match.
    #[test]
    fn match_option() {
        let src = r#"
(fn unwrap_or ((o (Option Int)) (default Int)) Int
  (match o
    (none default)
    ((some x) x)))
"#;
        assert_eq!(eval_str(src, "(unwrap_or (some 42) 0)"), int(42));
        assert_eq!(eval_str(src, "(unwrap_or none 99)"), int(99));
    }

    // ------------------------------------------------------------------
    // The primitive table (prim.rs::try_apply) and the evaluator's fast arms
    // over one value matrix. The toolchain's side of the primitives is
    // v3/ast/prog.shard's table under `ev`, compared with this evaluator
    // by v3/meta/test/prims_test.shard.
    // ------------------------------------------------------------------

    /// The two-Int primitives of the table.
    const SHARED_INT2: &[&str] = &[
        "+", "-", "*", "/", "mod", "tmod", "ediv",
        "band", "bor", "bxor", "bshl", "bshr",
        "=", "<", "<=",
    ];

    /// The Int value matrix: zero, units, small values, sign mixes,
    /// shift-range edges (63/64/65, negative), i64 boundaries, and
    /// integers past i64.
    fn int_matrix() -> Vec<ast::IntLit> {
        use std::str::FromStr;
        let mut v: Vec<ast::IntLit> = [0i64, 1, -1, 2, -7, 10, -10, 63, 64, 65, -64]
            .iter()
            .map(|&n| ast::IntLit::from(n))
            .collect();
        v.push(ast::IntLit::from(i64::MAX));
        v.push(ast::IntLit::from(i64::MIN));
        v.push(ast::IntLit::from_str("18446744073709551616").unwrap()); // 2^64
        v.push(ast::IntLit::from_str("-100000000000000000000000000000007").unwrap());
        v
    }

    /// The evaluator's FAST ARMS (eval.rs `apply_other`: the primitives
    /// tagged at lowering and applied directly on `Val`s) agree with the
    /// native table on the full pair matrix — values AND domains: where the
    /// table leaves a call stuck (b=0 division, a negative shift count, a
    /// left shift past the sizes) the evaluator must report UnknownCall,
    /// never a value or a crash. Untagged names take the general path, so the sweep also pins
    /// that path's conversion for every shared primitive.
    #[test]
    fn prim_fast_path_matches_table() {
        let m = ast::Module::default();
        let vals = int_matrix();
        for name in SHARED_INT2 {
            for a in &vals {
                for b in &vals {
                    let args = [
                        ast::Expr::IntLit(a.clone()),
                        ast::Expr::IntLit(b.clone()),
                    ];
                    fast_path_point(&m, name, &args);
                }
            }
        }
    }

    // ------------------------------------------------------------------
    // Init's entries of the table (prog.shard 18–38, as ev.shard applies
    // them), the `if` rule, the reader's names, views and types.
    // ------------------------------------------------------------------

    fn prim2(name: &str, a: i64, b: i64) -> Option<ast::Expr> {
        prim::try_apply(name, &[ast::Expr::IntLit(a.into()), ast::Expr::IntLit(b.into())])
    }

    /// Int's divisions are total (a zero divisor gives 0, a remainder by
    /// zero the dividend); Nat's set is total where Lean's is, defined on
    /// naturals only, and its decisions are Init's cells.
    #[test]
    fn prim_init_entries() {
        let int = |n: i64| Some(ast::Expr::IntLit(n.into()));
        assert_eq!(prim2("Int.tdiv", -7, 2), int(-3));
        assert_eq!(prim2("Int.tdiv", 7, 0), int(0));
        assert_eq!(prim2("Int.tmod", -7, 2), int(-1));
        assert_eq!(prim2("Int.tmod", -7, 0), int(-7));
        assert_eq!(prim2("Int.ediv", -7, 2), int(-4));
        assert_eq!(prim2("Int.ediv", -7, 0), int(0));
        assert_eq!(prim2("Int.emod", -7, 2), int(1));
        assert_eq!(prim2("Int.emod", -7, 0), int(-7));
        assert_eq!(prim2("Nat.sub", 3, 5), int(0));
        assert_eq!(prim2("Nat.sub", 5, 3), int(2));
        assert_eq!(prim2("Nat.div", 7, 0), int(0));
        assert_eq!(prim2("Nat.mod", 7, 0), int(7));
        assert_eq!(prim2("Nat.mod", 7, 4), int(3));
        assert_eq!(prim2("Nat.gcd", 12, 18), int(6));
        assert_eq!(prim2("Nat.gcd", 0, 5), int(5));
        assert_eq!(prim2("Nat.pow", 2, 10), int(1024));
        assert_eq!(prim2("Nat.pow", 7, 0), int(1));
        assert_eq!(prim2("Nat.shiftLeft", 3, 4), int(48));
        assert_eq!(prim2("Nat.shiftRight", 48, 4), int(3));
        assert_eq!(prim2("Nat.shiftRight", 48, 200), int(0));
        assert_eq!(prim2("Nat.land", 12, 10), int(8));
        assert_eq!(prim2("Nat.lor", 12, 10), int(14));
        assert_eq!(prim2("Nat.xor", 12, 10), int(6));
        assert_eq!(prim2("Nat.beq", 4, 4), Some(nctor("Bool.true", vec![])));
        assert_eq!(prim2("Nat.ble", 5, 4), Some(nctor("Bool.false", vec![])));
        assert_eq!(prim2("Nat.decLt", 4, 5), Some(nctor("Decidable.isTrue", vec![])));
        assert_eq!(prim2("Nat.decEq", 4, 5), Some(nctor("Decidable.isFalse", vec![])));
        // outside the naturals, and past K's count limit: stuck, never a value
        assert_eq!(prim2("Nat.sub", -1, 1), None);
        assert_eq!(prim2("Nat.add", 1, -1), None);
        assert_eq!(prim2("Nat.pow", 2, 5_000_000_000), None);
        assert_eq!(prim2("Nat.shiftLeft", 1, 5_000_000_000), None);
        assert_eq!(prim2("Nat.shiftLeft", 0, 5_000_000_000), int(0));
    }

    /// `if` takes the then-branch iff the cell is the second constructor of
    /// a two-constructor type (prog.shard's EIf): the prelude's Bool, and
    /// any other such type the closure declares.
    #[test]
    fn if_reads_the_second_constructor() {
        let src = r#"
(type Dec (No) (Yes))
(fn pick ((d Dec)) Int (if d 1 2))
"#;
        assert_eq!(eval_str(src, "(pick Yes)"), int(1));
        assert_eq!(eval_str(src, "(pick No)"), int(2));
    }

    /// Init's `Bool`, `List`, `Option` and `Prod` are the runtime's cells, by identity:
    /// a comparison's result is a `Bool`, a literal's bytes a `List`, read by the tree's own
    /// table of Init's facts.
    #[test]
    fn cells_are_inits_constructors() {
        let src = r#"
(use Init Bool Int List Option Prod)
(use Init.Bool false true)
(use Init.List cons nil)
(use Init.Option none some)
(fn less ((a Int) (b Int)) Bool (< a b))
(fn pick ((b Bool)) Int (match b (true 1) (false 2)))
(fn count ((xs (List Int))) Int (match xs (nil 0) ((cons _ r) (+ 1 (count r)))))
(fn first ((p (Prod Int Int))) Int (match p ((Prod.mk a _) a)))
(fn get ((o (Option Int))) Int (match o (none 0) ((some v) v)))
(fn go () Int
  (+ (* 10 (pick (less 1 2)))
    (+ (pick (less 2 1))
      (+ (* 100 (count (list 97 98 99))) (* 1000 (+ (first (Prod.mk 4 5)) (get (some 3))))))))
"#;
        let (root, l) = closure(&[("kernel/main.shard", src)], FACTS);
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        let m = plain::out::module(&l.t);
        assert_eq!(eval::eval(&m, &ast::Expr::Call("kernel.main.go".into(), vec![])).unwrap(), int(7312));
    }

    /// `Scope::rank` orders names as a citation's candidates stand, without
    /// building them: every candidate has a rank, an earlier one a lower
    /// rank, and a name that is no candidate has none.
    #[test]
    fn rank_is_the_candidates_order() {
        use plain::{Open, Scope};
        let sc = Scope {
            ident: "a.b".into(),
            tag: "a.b.c".into(),
            opened: vec![
                Open::All("x.y".into()),
                Open::Some("a.b.T".into(), vec!["K".into(), "L".into()]),
                Open::All(String::new()),
                Open::All("a.b".into()),
            ],
            vis: vec![],
        };
        let bare = Scope { ident: String::new(), opened: vec![], ..sc.clone() };
        for sc in [&sc, &bare] {
            for n in ["K", "f", "T.K", "L.m", "Init.List.cons", "Init", "y.f"] {
                let cs = sc.candidates(n);
                // each candidate once, where it first stands; the empty name is none
                let firsts: Vec<&String> =
                    cs.iter().enumerate().filter(|(i, k)| !k.is_empty() && cs.iter().position(|c| c == *k) == Some(*i)).map(|(_, k)| k).collect();
                let ranks: Vec<usize> = firsts.iter().map(|k| sc.rank(k, n).unwrap_or_else(|| panic!("{k} for {n}: no rank"))).collect();
                assert!(ranks.windows(2).all(|w| w[0] < w[1]), "{n}: {firsts:?} ranked {ranks:?}");
                for other in ["q.K", "a.bK", "a.b.c.K", "xK", ""] {
                    if !cs.iter().any(|c| c == other) {
                        assert_eq!(sc.rank(other, n), None, "{other} for {n}");
                    }
                }
            }
        }
    }

    /// A directory module: the consumer reads the view; the implementation
    /// is linked after it — its `type` and `fn`s under the view's `sig`s,
    /// by a private file of the sealed directory or by the implementation
    /// file itself — and the closure runs.
    #[test]
    fn view_is_linked_to_its_implementation() {
        let view = "(use Init Int)\n(sig type Stack)\n(sig fn empty () Stack)\n(sig fn push ((n Int) (s Stack)) Stack)\n(sig fn top ((s Stack)) Int)\n";
        let imp = "(import \"rep.shard\")\n(use Init Int)\n(fn top ((s Stack)) Int (match s ((Stack.mk k) k)))\n";
        let rep = "(use Init Int)\n(type Stack (mk Int))\n(fn empty () Stack (Stack.mk 0))\n(fn push ((n Int) (s Stack)) Stack (match s ((Stack.mk k) (Stack.mk (+ k n)))))\n";
        let app = "(import \"lib\")\n(use Init Int)\n(use lib)\n(fn go () Int (top (push 5 (push 2 (empty)))))\n";
        let (root, l) =
            closure(&[("lib/mod.req.shard", view), ("lib/rep.shard", rep), ("lib/lib.shard", imp), ("app.shard", app)], "");
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(
            plain::out::dump(&l.t),
            "fn app.go 0 () Int (lib.top (lib.push 5 (lib.push 2 (lib.empty))))
fn lib.empty 0 () lib.Stack (lib.Stack.mk 0)
fn lib.push 0 (Int lib.Stack) lib.Stack (match #0 ((lib.Stack.mk _) (lib.Stack.mk (+ #0 #2))))
fn lib.top 0 (lib.Stack) Int (match #0 ((lib.Stack.mk _) #0))
type lib.Stack 0 (lib.Stack.mk Int)
"
        );
        let m = plain::out::module(&l.t);
        assert_eq!(eval::eval(&m, &ast::Expr::Call("app.go".into(), vec![])).unwrap(), int(7));
    }

    /// A type a view keeps opaque may hold an invariant: the implementation's `structure`
    /// takes the place of the view's `sig type`, its proof field erased; and a view's function
    /// that takes evidence is called with it written and its program passes none — read off
    /// the `sig`'s own binders, the consumer's call standing before the implementation's fn.
    #[test]
    fn view_type_holds_an_invariant() {
        let view = "(use Init Nat)\n(sig type Pos)\n(sig fn Pos.of ((n Nat) (h (< 0 n))) Pos)\n(sig fn Pos.val ((p Pos)) Nat)\n";
        let imp = "(use Init Nat)\n(structure Pos () (n Nat) (ok (< 0 n)))\n(fn Pos.of ((n Nat) (h (< 0 n))) Pos (Pos.mk n h))\n(fn Pos.val ((p Pos)) Nat (Pos.n p))\n";
        let app = "(import \"lib\")\n(use Init Nat)\n(use lib)\n(theorem three_pos () (< 0 3) (by decide))\n(fn three () Pos (Pos.of 3 three_pos))\n(fn back () Nat (Pos.val three))\n";
        let (root, l) = closure(&[("lib/mod.req.shard", view), ("lib/lib.shard", imp), ("app.shard", app)], "");
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(
            plain::out::dump(&l.t),
            "fn app.back 0 () Nat (lib.Pos.val (app.three))
fn app.three 0 () lib.Pos (lib.Pos.of 3)
fn lib.Pos.of 0 (Nat) lib.Pos (lib.Pos.mk #0)
fn lib.Pos.val 0 (lib.Pos) Nat (match #0 ((lib.Pos.mk _) #0))
type lib.Pos 0 (lib.Pos.mk Nat)
"
        );
        let m = plain::out::module(&l.t);
        assert_eq!(eval::eval(&m, &ast::Expr::Call("app.back".into(), vec![])).unwrap(), int(3));
    }

    /// A structure stands under its view's `sig type` by its form, as a `type` does: where
    /// no program form cites it — here `A`, which only a field of `B` is at —, and by no
    /// citation from another module.
    #[test]
    fn view_structure_stands_at_its_form() {
        let view = "(use Init Nat)\n(sig type A)\n(sig type B)\n(sig fn B.get ((b B)) Nat)\n";
        let imp = "(use Init Nat)\n(structure A () (n Nat) (ok (< 0 n)))\n(structure B () (a A) (kk Nat))\n(fn B.get ((b B)) Nat (match b ((B.mk a k) k)))\n";
        let app = "(import \"lib\")\n(use Init Nat)\n(use lib)\n(fn c ((b B)) Nat (B.get b))\n";
        let (root, l) = closure(&[("lib/mod.req.shard", view), ("lib/lib.shard", imp), ("app.shard", app)], "");
        let _ = std::fs::remove_dir_all(root);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(
            plain::out::dump(&l.t),
            "fn app.c 0 (lib.B) Nat (lib.B.get #0)
fn lib.B.get 0 (lib.B) Nat (match #0 ((lib.B.mk _ _) #0))
type lib.A 0 (lib.A.mk Nat)
type lib.B 0 (lib.B.mk lib.A Nat)
"
        );
    }

    /// Names are identities: a module per file, a citation through `use`,
    /// a file's own types opened.
    #[test]
    fn plain_reader_names() {
        let lib = r#"
(use Init Int)
(type Stack (Mk Int))
(fn push ((n Int) (s Stack)) Stack (match s ((Mk k) (Mk (+ k n)))))
"#;
        let app = r#"
(import "lib.shard")
(use Init Int)
(use a.lib)
(use a.lib.Stack)
(fn top ((s Stack)) Int (match s ((Mk k) k)))
(fn go () Int (top (push 5 (Mk (/ 7 2)))))
"#;
        let (root, l) = closure(&[("a/lib.shard", lib), ("a/app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(
            plain::out::dump(&l.t),
            "fn a.app.go 0 () Int (a.app.top (a.lib.push 5 (a.lib.Stack.Mk (Int.ediv 7 2))))
fn a.app.top 0 (a.lib.Stack) Int (match #0 ((a.lib.Stack.Mk _) #0))
fn a.lib.push 0 (Int a.lib.Stack) a.lib.Stack (match #0 ((a.lib.Stack.Mk _) (a.lib.Stack.Mk (+ #0 #2))))
type a.lib.Stack 0 (a.lib.Stack.Mk Int)
"
        );
        let m = plain::out::module(&l.t);
        let call = ast::Expr::Call("a.app.go".into(), vec![]);
        assert_eq!(eval::eval(&m, &call).unwrap(), ast::Expr::IntLit(8.into()));
        let _ = std::fs::remove_dir_all(root);
    }

    /// An operator's entry is its operands'
    /// type's, a comparison where Init's Bool is expected is the decision's
    /// value, an implicit type argument is not written and a proof is
    /// passed over — all from the binders' types and the facts.
    #[test]
    fn plain_reader_by_types() {
        let facts = r#"
(ind Nat - () (Nat.zero Nat.succ) int)
(ind Bool - () (Bool.false Bool.true) (e 0 (Bool.false) (Bool.true)))
(ind List - ((x k)) (List.nil List.cons) (e 1 (List.nil) (List.cons 0 (List 0))))
(ctor List.nil List ((i d)) ())
(ctor List.cons List ((i d) (x k) (x k)) (t t))
(ctor Bool.false Bool () ())
(ctor Bool.true Bool () ())
(ind Fin - ((x d)) (Fin.mk) row)
(ctor Fin.mk Fin ((i p) (x k) (x p)) (t f))
(def Fin.val - ((i k) (x k)) (Fin 0 i x))
"#;
        let app = r#"
(use Init Bool Fin Int List Nat)
(use Init.List cons nil)
(fn pred ((n Nat)) Nat (- n 1))
(fn half ((x Int)) Int (/ x 2))
(fn small ((n Nat)) Bool (< n 10))
(fn firsts ((xs (List Nat))) (List Nat)
  (match xs
    (nil nil)
    ((cons x t) (@List.cons Nat (pred x) (firsts t)))))
(fn index ((i (Fin 4))) Nat (Fin.val i))
(fn clamp ((n Nat) (h (< n 4))) (Fin 4) (Fin.mk n h))
(fn go () Nat (match (firsts (cons 0 (cons 5 nil))) (nil 99) ((cons a _) (+ a (if (small 3) 100 200)))))
"#;
        let (root, l) = closure(&[("app.shard", app)], facts);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        let dump = plain::out::dump(&l.t);
        for line in [
            "fn app.pred 0 (Nat) Nat (Nat.sub #0 1)",
            "fn app.half 0 (Int) Int (Int.ediv #0 2)",
            "fn app.small 0 (Nat) Bool (if (< #0 10) (Bool.true) (Bool.false))",
            "fn app.firsts 0 ((List Nat)) (List Nat) (match #0 (List.nil (List.nil)) ((List.cons _ _) (List.cons (app.pred #1) (app.firsts #0))))",
            "fn app.index 0 (Fin) Nat #0",
            "fn app.clamp 0 (Nat) Fin #0",
            "type Bool 0 (Bool.false) (Bool.true)",
            "type List 1 (List.nil) (List.cons ?0 (List ?0))",
        ] {
            assert!(dump.lines().any(|l| l == line), "no line `{line}` in\n{dump}");
        }
        let m = plain::out::module(&l.t);
        let call = ast::Expr::Call("app.go".into(), vec![]);
        // pred 0 is 0 at Nat; small 3 is Init's true
        assert_eq!(eval::eval(&m, &call).unwrap(), ast::Expr::IntLit(100.into()));
        let _ = std::fs::remove_dir_all(root);
    }

    /// A function that takes a function: the call names an instance, and the instance is the
    /// template's source read with its function binder standing for what was passed — a
    /// name, and a lambda lifted with the local it uses as its leading parameter.
    #[test]
    fn plain_reader_reads_an_instance() {
        let app = r#"
(use Init Int)
(type (L T) (N) (C T (L T)))
(fn each ((f (-> Int Int)) (xs (L Int))) (L Int) (match xs (N N) ((C x t) (C (f x) (each f t)))))
(fn inc ((x Int)) Int (+ x 1))
(fn all ((xs (L Int))) (L Int) (each inc xs))
(fn shift ((k Int) (xs (L Int))) (L Int) (each (fun ((y Int)) Int (+ y k)) xs))
(fn head ((xs (L Int))) Int (match xs (N 0) ((C x t) x)))
(fn go () Int (+ (head (all (C 1 N))) (head (shift 10 (C 5 N)))))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(plain::out::dump(&l.t), "fn app.all 0 ((app.L Int)) (app.L Int) (app.app_each.of.app_inc_0 #0)
fn app.app_each.of.app_inc_0 0 ((app.L Int)) (app.L Int) (match #0 (app.L.N (app.L.N)) ((app.L.C _ _) (app.L.C (app.inc #1) (app.app_each.of.app_inc_0 #0))))
fn app.app_each.of.app_shift_lam_1_1 0 (Int (app.L Int)) (app.L Int) (match #0 (app.L.N (app.L.N)) ((app.L.C _ _) (app.L.C (app.shift.lam_1 #3 #1) (app.app_each.of.app_shift_lam_1_1 #3 #0))))
fn app.go 0 () Int (+ (app.head (app.all (app.L.C 1 (app.L.N)))) (app.head (app.shift 10 (app.L.C 5 (app.L.N)))))
fn app.head 0 ((app.L Int)) Int (match #0 (app.L.N 0) ((app.L.C _ _) #1))
fn app.inc 0 (Int) Int (+ #0 1)
fn app.shift 0 (Int (app.L Int)) (app.L Int) (app.app_each.of.app_shift_lam_1_1 #1 #0)
fn app.shift.lam_1 0 (Int Int) Int (+ #0 #1)
type app.L 1 (app.L.N) (app.L.C ?0 (app.L ?0))
");
        let m = plain::out::module(&l.t);
        let call = ast::Expr::Call("app.go".into(), vec![]);
        // 1 + 1, and 5 + 10
        assert_eq!(eval::eval(&m, &call).unwrap(), ast::Expr::IntLit(17.into()));
        let _ = std::fs::remove_dir_all(root);
    }

    /// A lambda passed as a function states its result, and what states its type fixes a
    /// call's type arguments whatever its place: `(- 1 2)` stands before the lambda and is
    /// read at the Int the lambda's result states — Int's subtraction, where read first it
    /// would be Nat's and the instance at Nat.
    #[test]
    fn plain_reader_reads_at_what_is_stated() {
        let app = r#"
(use Init Int)
(fn pick ((a Type) (d a) (f (-> Int a)) (x Int)) a (if (< x 0) d (f x)))
(fn go ((x Int)) Int (pick (- 1 2) (fun ((y Int)) Int (+ y 1)) x))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(plain::out::dump(&l.t), "fn app.app_pick_Int.of.app_go_lam_1_0 0 (Int Int) Int (if (< #0 0) #1 (app.go.lam_1 #0))
fn app.go 0 (Int) Int (app.app_pick_Int.of.app_go_lam_1_0 (- 1 2) #0)
fn app.go.lam_1 0 (Int) Int (+ #0 1)
");
        let m = plain::out::module(&l.t);
        let neg = ast::Expr::Call("app.go".into(), vec![ast::Expr::IntLit((-5).into())]);
        assert_eq!(eval::eval(&m, &neg).unwrap(), ast::Expr::IntLit((-1).into()));
        let _ = std::fs::remove_dir_all(root);
    }

    /// A `let`'s binding is read at the type it states and its variable is at it; and a type
    /// argument that only the type expected of the call fixes names the instance — where the
    /// data arguments state none (`expected`), and where no argument is at it (`made`). A
    /// binding's type may name a type parameter of its function (`paired`). `(- 1 2)` is
    /// Int's subtraction, -1, and each instance is at Int.
    #[test]
    fn plain_reader_reads_at_a_stated_binding_and_an_expected_type() {
        let app = r#"
(use Init Int)
(type (L T) (N) (C T (L T)))
(fn idf ((y Int)) Int y)
(fn pick2 ((a Type) (d a) (e a) (p (-> Int Int)) (x Int)) a (if (< (p x) 0) d e))
(fn bound ((x Int)) Int (let ((d Int (- 1 2))) (pick2 d d idf x)))
(fn expected ((x Int)) Int (pick2 (- 1 2) 7 idf x))
(fn mk ((a Type) (f (-> Int Int)) (x Int)) (L a) L.N)
(fn made ((x Int)) (L Int) (mk idf x))
(type (P A B) (MkP A B))
(fn paired ((a Type) (x a)) (P a Int) (let ((p (P a Int) (P.MkP x (- 1 2)))) p))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(plain::out::dump(&l.t), "fn app.app_mk_Int.of.app_idf_0 0 (Int) (app.L Int) (app.L.N)
fn app.app_pick2_Int.of.app_idf_0 0 (Int Int Int) Int (if (< (app.idf #0) 0) #2 #1)
fn app.bound 0 (Int) Int (let ((- 1 2)) (app.app_pick2_Int.of.app_idf_0 #0 #0 #1))
fn app.expected 0 (Int) Int (app.app_pick2_Int.of.app_idf_0 (- 1 2) 7 #0)
fn app.idf 0 (Int) Int #0
fn app.made 0 (Int) (app.L Int) (app.app_mk_Int.of.app_idf_0 #0)
fn app.paired 1 (?0) (app.P ?0 Int) (let ((app.P.MkP #0 (- 1 2))) #0)
type app.L 1 (app.L.N) (app.L.C ?0 (app.L ?0))
type app.P 2 (app.P.MkP ?0 ?1)
");
        let m = plain::out::module(&l.t);
        let at = |f: &str, x: i64| eval::eval(&m, &ast::Expr::Call(f.into(), vec![ast::Expr::IntLit(x.into())])).unwrap();
        assert_eq!(at("app.bound", -5), ast::Expr::IntLit((-1).into()));
        assert_eq!(at("app.expected", -5), ast::Expr::IntLit((-1).into()));
        assert_eq!(at("app.expected", 5), ast::Expr::IntLit(7.into()));
        let _ = std::fs::remove_dir_all(root);
    }

    /// The form without a result is a proof's: as a program's function it is named and left.
    #[test]
    fn plain_reader_wants_a_lambdas_result() {
        let app = r#"
(use Init Int)
(fn twice ((f (-> Int Int)) (x Int)) Int (f (f x)))
(fn go ((x Int)) Int (twice (fun ((y Int)) (+ y 1)) x))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert_eq!(l.t.unread.len(), 1, "{:?}", l.t.unread);
        assert_eq!(l.t.unread[0].1.0, "lambda_result");
        let _ = std::fs::remove_dir_all(root);
    }

    /// One identity, one program: a function of the source named as the instance another
    /// function takes of a template, above it and below it, and one named as a lambda it
    /// lifts. The reader reads neither under such a name — it had kept whichever it entered
    /// last — and says so; the loader refuses the load (`name_taken`).
    #[test]
    fn plain_reader_leaves_a_name_two_programs_claim() {
        for app in [
            r#"
(use Init Int)
(fn tw ((f (-> Int Int)) (n Int)) Int (f (f n)))
(fn inc ((n Int)) Int (+ n 1))
(fn app_tw.of.app_inc_0 ((n Int)) Int 1000)
(fn caller ((n Int)) Int (tw inc n))
"#,
            r#"
(use Init Int)
(fn tw ((f (-> Int Int)) (n Int)) Int (f (f n)))
(fn inc ((n Int)) Int (+ n 1))
(fn caller ((n Int)) Int (tw inc n))
(fn app_tw.of.app_inc_0 ((n Int)) Int 1000)
"#,
        ] {
            let (root, l) = closure(&[("app.shard", app)], "");
            let said: Vec<(&str, &str)> = l.t.unread.iter().map(|(n, u)| (n.as_str(), u.0)).collect();
            assert_eq!(said, [("app.app_tw.of.app_inc_0", "name_taken")], "{:?}", l.t.unread);
            assert!(matches!(l.t.find_decl("app.app_tw.of.app_inc_0"), Some(plain::Decl::Fn { body: None, .. })));
            let _ = std::fs::remove_dir_all(root);
        }
        let lam = r#"
(use Init Int)
(fn tw ((f (-> Int Int)) (n Int)) Int (f (f n)))
(fn caller.lam_1 ((x Int)) Int (+ x 1000))
(fn caller ((n Int)) Int (tw (fun ((y Int)) Int (+ y 1)) n))
"#;
        let (root, l) = closure(&[("app.shard", lam)], "");
        let said: Vec<(&str, &str)> = l.t.unread.iter().map(|(n, u)| (n.as_str(), u.0)).collect();
        assert_eq!(said, [("app.caller.lam_1", "name_taken")], "{:?}", l.t.unread);
        let _ = std::fs::remove_dir_all(root);
    }

    /// AN `if` THAT STANDS AS A TEST IS A BOOL VALUE (classify.shard `test_expected`): a
    /// comparison in a branch of it is the decision's value, `(if TEST true false)`, as the
    /// load that checks reads it — the reader had left it the bare comparison, one function
    /// in two texts (the loader's pin `readings_test_if`).
    #[test]
    fn plain_reader_reads_an_if_that_is_a_test_as_a_bool() {
        let app = r#"
(use Init Bool Int Nat)
(use Init.Bool false true)
(fn pick ((q Bool) (c Int)) Nat (if (if q (if (= c 0) false true) (< c 0)) 1 0))
(fn last ((h Nat)) Nat (if (if (= h 8) true (= h 17)) 1 0))
"#;
        let (root, l) = closure(&[("app.shard", app)], FACTS);
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        let dump = plain::out::dump(&l.t);
        assert!(
            dump.contains("fn app.pick 0 (Bool Int) Nat (if (if #1 (if (= #0 0) (Bool.false) (Bool.true)) (if (< #0 0) (Bool.true) (Bool.false))) 1 0)"),
            "{dump}"
        );
        assert!(
            dump.contains("fn app.last 0 (Nat) Nat (if (if (= #0 8) (Bool.true) (if (= #0 17) (Bool.true) (Bool.false))) 1 0)"),
            "{dump}"
        );
        let _ = std::fs::remove_dir_all(root);
    }

    /// What has no reading is named and left out: a derivation that writes functions.
    #[test]
    fn plain_reader_names_what_it_leaves() {
        let app = r#"
(use Init Int)
(type Coin (H) (T))
(derive Coin eq)
(fn inc ((x Int)) Int (+ x 1))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert_eq!(l.t.unread.len(), 1);
        assert_eq!((l.t.unread[0].0.as_str(), l.t.unread[0].1.0), ("app", "derive"));
        assert_eq!(plain::out::dump(&l.t), "fn app.inc 0 (Int) Int (+ #0 1)
type app.Coin 0 (app.Coin.H) (app.Coin.T)
");
        let _ = std::fs::remove_dir_all(root);
    }

    /// A `structure` read off its form: a type of a program on its first citation — its
    /// constructor at the fields that are data, the proof fields and the parameter that is
    /// a proposition erased —, a projection the field's variable under a match, `make` and
    /// `with` over it, and a structure of another file whose proof is of that file's
    /// predicate. One that no program form cites has no line.
    #[test]
    fn plain_reader_reads_a_structure() {
        let lib = r#"
(use Init Nat)
(inductive Even () (-> Nat Prop)
  (zero (Even 0))
  (step (forall ((n Nat)) (-> (Even n) (Even (+ n 2))))))
(structure Ev () (n Nat) (ok (Even n)))
(fn ev0 () Ev (Ev.mk 0 Even.zero))
(fn ev_up ((e Ev)) Ev (match e ((Ev.mk k h) (Ev.mk (+ k 2) (Even.step k h)))))
"#;
        let app = r#"
(import "lib.shard")
(use Init Eq Int Nat)
(use a.lib)
(structure Span () (lo Nat) (hi Nat) (ok (<= lo hi)))
(structure Box ((a Type) (p Prop)) (val a) (h p) (len Nat))
(structure Unused () (x Nat))
(fn span ((n Nat)) Span (make Span (hi n) (ok (Nat.le_refl n)) (lo n)))
(fn wide ((s Span) (k Nat) (h (<= (Span.lo s) k))) Span (with Span s (hi k) (ok h)))
(fn width ((s Span)) Nat (- (Span.hi s) (Span.lo s)))
(fn ends ((s Span)) Nat (match s ((Span.mk a b _) (+ a b))))
(fn boxed ((n Int)) (Box Int (= 1 1)) (@Box.mk Int (= 1 1) n (Eq.refl 1) 2))
(fn unbox ((a Type) (p Prop) (b (Box a p))) a (Box.val b))
(fn of ((k Nat) (h (Even k))) Ev (Ev.mk k h))
(fn go () Nat (+ (Ev.n (ev_up (ev0))) (+ (ends (span 3)) (width (span 9)))))
"#;
        let (root, l) = closure(&[("a/lib.shard", lib), ("a/app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        for line in [
            "type a.app.Span 0 (a.app.Span.mk Nat Nat)",
            "type a.app.Box 1 (a.app.Box.mk ?0 Nat)",
            "type a.lib.Ev 0 (a.lib.Ev.mk Nat)",
            "fn a.app.span 0 (Nat) a.app.Span (a.app.Span.mk #0 #0)",
            "fn a.app.wide 0 (a.app.Span Nat) a.app.Span (a.app.Span.mk (match #1 ((a.app.Span.mk _ _) #1)) #0)",
            "fn a.app.width 0 (a.app.Span) Nat (Nat.sub (match #0 ((a.app.Span.mk _ _) #0)) (match #0 ((a.app.Span.mk _ _) #1)))",
            "fn a.app.ends 0 (a.app.Span) Nat (match #0 ((a.app.Span.mk _ _) (+ #1 #0)))",
            "fn a.app.boxed 0 (Int) (a.app.Box Int) (a.app.Box.mk #0 2)",
            "fn a.app.unbox 1 ((a.app.Box ?0)) ?0 (match #0 ((a.app.Box.mk _ _) #1))",
            "fn a.app.of 0 (Nat) a.lib.Ev (a.lib.Ev.mk #0)",
            "fn a.lib.ev_up 0 (a.lib.Ev) a.lib.Ev (match #0 ((a.lib.Ev.mk _) (a.lib.Ev.mk (+ #0 2))))",
        ] {
            has_line(&l, line);
        }
        assert!(!plain::out::dump(&l.t).contains("Unused"));
        let m = plain::out::module(&l.t);
        let call = ast::Expr::Call("a.app.go".into(), vec![]);
        // the even number after 0, and 3 + 3 with a width of 0
        assert_eq!(eval::eval(&m, &call).unwrap(), ast::Expr::IntLit(8.into()));
        let _ = std::fs::remove_dir_all(root);
    }

    /// A structure whose fields are proofs, data and functions over a program's types, one
    /// function at least, is a package and no value of a program: a fn with a binder at it
    /// has no program of its own, and nothing is said. A structure with a package in a field
    /// is one. The type of a data field that stands before the first function is registered,
    /// as the loader's walk registers it.
    #[test]
    fn plain_reader_leaves_a_package() {
        let app = r#"
(use Init Int Nat)
(structure In () (k Nat))
(structure Op () (i In) (ok (= 1 1)) (f (-> Int Int)) (k Int))
(structure Held () (op Op) (n Int))
(fn use_op ((o Op) (x Int)) Int x)
(fn use_held ((h Held) (x Int)) Int x)
(fn inc ((x Int)) Int (+ x 1))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(plain::out::dump(&l.t), "fn app.inc 0 (Int) Int (+ #0 1)\ntype app.In 0 (app.In.mk Nat)\n");
        let _ = std::fs::remove_dir_all(root);
    }

    /// A field that quantifies over a proposition and concludes in it is a proof: the
    /// variables a quantification binds are bound where its body is tested.
    #[test]
    fn plain_reader_reads_a_quantified_proof_field() {
        let app = r#"
(use Init Nat)
(structure Q () (n Nat) (h (forall ((p Prop)) (-> p p))) (g (forall ((P (-> Nat Prop)) (k Nat)) (-> (P k) (P k)))))
(fn q_n ((q Q)) Nat (Q.n q))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        assert_eq!(plain::out::dump(&l.t), "fn app.q_n 0 (app.Q) Nat (match #0 ((app.Q.mk _) #0))\ntype app.Q 0 (app.Q.mk Nat)\n");
        let _ = std::fs::remove_dir_all(root);
    }

    /// What the form does not settle is said, and nothing that rests on it is printed: a
    /// field that is a function and no package's — from a proof, over a function —, and a
    /// field whose type names what two declarations answer, the later one of the file and
    /// an imported one, of which K read the form with the first alone.
    #[test]
    fn plain_reader_says_what_a_structure_does_not_settle() {
        let lib = "(def Fact () Prop (= 1 1))\n";
        let app = r#"
(import "lib.shard")
(use Init Int Nat)
(use lib)
(structure A () (f (-> (= 1 1) Nat)) (k Nat))
(structure H () (f (-> (-> Nat Nat) Nat)))
(structure S () (n Nat) (h Fact))
(fn ga ((a A)) Nat 1)
(fn gh ((x Nat)) H (gh x))
(fn gs ((s S)) Nat (S.n s))
(type Fact (F))
(fn inc ((x Int)) Int (+ x 1))
"#;
        let (root, l) = closure(&[("lib.shard", lib), ("app.shard", app)], "");
        let why = |n: &str| -> Vec<&str> { l.t.unread.iter().filter(|(m, _)| m == n).map(|(_, u)| u.0).collect() };
        assert_eq!(why("app.A"), ["structure_field"], "{:?}", l.t.unread);
        assert_eq!(why("app.H"), ["structure_field"], "{:?}", l.t.unread);
        assert_eq!(why("app.S"), ["ambiguous_type"], "{:?}", l.t.unread);
        for f in ["app.ga", "app.gh", "app.gs"] {
            assert_eq!(why(f).len(), 1, "{f}: {:?}", l.t.unread);
        }
        assert_eq!(plain::out::dump(&l.t), "fn app.inc 0 (Int) Int (+ #0 1)\ntype app.Fact 0 (app.Fact.F)\n");
        let _ = std::fs::remove_dir_all(root);
    }

    /// Structures that hold structures are each read once: a chain of twenty, each with two
    /// fields at the one before, reads at once.
    #[test]
    fn plain_reader_reads_a_chain_of_structures_once() {
        let mut app = String::from("(use Init Nat)\n(structure S0 () (n Nat))\n");
        for i in 1..=20 {
            app.push_str(&format!("(structure S{i} () (a S{}) (b S{}))\n", i - 1, i - 1));
        }
        app.push_str("(fn f ((s S20)) Nat 1)\n");
        let started = std::time::Instant::now();
        let (root, l) = closure(&[("app.shard", &app)], "");
        assert!(started.elapsed().as_secs() < 5, "{:?}", started.elapsed());
        assert!(l.t.unread.is_empty(), "{:?}", l.t.unread);
        has_line(&l, "type app.S20 0 (app.S20.mk app.S19 app.S19)");
        has_line(&l, "type app.S0 0 (app.S0.mk Nat)");
        let _ = std::fs::remove_dir_all(root);
    }

    /// A structure the form does not settle as a program's type — here a field at an
    /// `inductive`, which this reader reads as none — is named once, where a program form
    /// first cites it, and has no line; nor has a fn with a binder at it.
    #[test]
    fn plain_reader_names_a_structure_it_does_not_read() {
        let app = r#"
(use Init Int Nat)
(inductive Col () Type (red Col) (green Col))
(structure Pix () (c Col) (x Nat))
(fn pix_x ((p Pix)) Nat (Pix.x p))
(fn pix_y ((p Pix)) Nat (Pix.x p))
(fn inc ((x Int)) Int (+ x 1))
"#;
        let (root, l) = closure(&[("app.shard", app)], "");
        let of_pix: Vec<&str> = l.t.unread.iter().filter(|(n, _)| n == "app.Pix").map(|(_, u)| u.0).collect();
        assert_eq!(of_pix, ["structure_field"], "{:?}", l.t.unread);
        assert_eq!(plain::out::dump(&l.t), "fn app.inc 0 (Int) Int (+ #0 1)\n");
        let _ = std::fs::remove_dir_all(root);
    }

    /// A universe list, and a file that is not a list of forms. A declaration of the logic is
    /// named with a universe list or without, and a program reads the name; a term, a
    /// pattern, a function's name and a type's parameter take none, and each is said; a type
    /// whose constructor is no list is said, and stops nothing. A top-level tree that is no
    /// list headed by a word — a byte-order mark, a head that bears a universe list, an
    /// empty list — and an import of more than its path refuse the closure.
    #[test]
    fn plain_reader_and_a_universe_list() {
        let app = r#"
(use Init Nat)
(structure S.{u} () (a Nat))
(def M.{u} () Type Nat)
(fn get ((s S)) Nat (S.a s))
(fn at ((n M)) Nat n)
(fn term () Nat Nat.zero.{})
(fn pat ((n Nat)) Nat (match n (x.{} 0)))
(fn named.{u} () Nat 0)
(type (T A.{0} B) (mk B))
(type U ())
(type V a)
(type (W 5) (wmk Nat))
(fn wmk.of ((n Nat)) Nat n)
(fn opened () Nat (wmk.of 3))
(def D.{u u} () Type Nat)
(fn twice ((n D)) Nat n)
(def (L x) () Type Nat)
(fn listed ((n L)) Nat n)
(fn short)
(extern cut)
"#;
        let (root, l) = closure(&[("app.shard", app)], FACTS);
        let mut said: Vec<(&str, &str)> = l.t.unread.iter().map(|(n, u)| (n.as_str(), u.0)).collect();
        said.sort();
        assert_eq!(
            said,
            [
                ("app", "bad_name"),
                ("app.T", "bad_name"),
                ("app.U", "bad_constructor"),
                ("app.V", "bad_constructor"),
                ("app.W", "bad_name"),
                ("app.cut", "bad_shape"),
                ("app.listed", "unknown_type"),
                ("app.pat", "bad_universe_suffix"),
                ("app.short", "bad_shape"),
                ("app.term", "bad_universe_suffix"),
                ("app.twice", "unknown_type"),
            ],
            "{:?}",
            l.t.unread
        );
        has_line(&l, "fn app.get 0 (app.S) Nat (match #0 ((app.S.mk _) #0))");
        has_line(&l, "fn app.at 0 (Nat) Nat #0");
        // a type with no reading opens no constructor's name: `wmk.of` is the function
        has_line(&l, "fn app.opened 0 () Nat (app.wmk.of 3)");
        let _ = std::fs::remove_dir_all(root);
        // a structure named with a universe list implements no `sig type` of its view
        let view = "(sig type S)\n(sig fn get ((s S)) Init.Nat)\n";
        let imp = "(structure S.{u} () (a Init.Nat))\n(fn get ((s S)) Init.Nat (S.a s))\n";
        let main = "(import \"lib\")\n(fn q ((s lib.S)) Init.Nat (lib.get s))\n";
        let (root, l) = closure(&[("lib/mod.req.shard", view), ("lib/lib.shard", imp), ("main.shard", main)], FACTS);
        assert!(plain::out::dump(&l.t).contains("sigtype lib.S 0"), "{}", plain::out::dump(&l.t));
        let _ = std::fs::remove_dir_all(root);
        for (bad, why) in [
            ("\u{feff}(fn q () Init.Nat 5)\n", "unknown_form"),
            ("(use.{1} Init)\n(fn q () Init.Nat 5)\n", "unknown_form"),
            ("()\n", "unknown_form"),
            ("\"s\"\n", "unknown_form"),
            ("(import \"lib.shard\" x)\n", "(import \"FILE\")"),
            ("(import \"lib.shard\".{0})\n", "(import \"FILE\")"),
            ("(record () (a Init.Nat))\n", "record"),
            ("(fn q () Init.Nat 'x)\n", "read error no_quote: at byte 18"),
        ] {
            let (root, l) = try_closure(&[("lib.shard", "(fn one () Init.Nat 1)\n"), ("app.shard", bad)], FACTS);
            match l {
                Ok(_) => panic!("read: {bad}"),
                Err(e) => assert!(e.0.contains(why), "{bad}: {}", e.0),
            }
            let _ = std::fs::remove_dir_all(root);
        }
    }

    /// One (name, args) point through `eval::eval` against the native table:
    /// equal values, or stuck (UnknownCall) exactly where the table is None.
    fn fast_path_point(m: &ast::Module, name: &str, args: &[ast::Expr]) {
        let native = prim::try_apply(name, args);
        let call = ast::Expr::Call(name.into(), args.to_vec());
        match (eval::eval(m, &call), native) {
            (Ok(got), Some(want)) => assert_eq!(got, want, "fast path drift at ({name} {args:?})"),
            (Err(eval::EvalError::UnknownCall(n)), None) => assert_eq!(n, name),
            (got, want) => panic!(
                "fast path vs table at ({name} {args:?}): evaluator {got:?}, table {want:?}"
            ),
        }
    }

}
