#!/usr/bin/env bash
# The Rust bootstrap's reader (rust_bootstrap/src/plain/) against the loader, over ordinary
# closures: one whose files are modules under a root, whose names are identities and whose data
# is Init's, read by the Rust evaluator with no K — from the source and the facts about Init's
# constants the loader prints for it (`load.shard --facts OUT`, meta/facts.shard) — must be
# the program the loader reads: the two dumps (`load.shard --dump`, `eval dump --root`) are one
# canonical text (meta/dump.shard's header). parity_test.sh is the same comparison over the
# toolchain's own closures, read by the tree's table (v3/kernel/init.facts).
#
#   complete  a closure the reader reads whole (it exits 0): the two dumps byte for byte
#             — v3/examples/calc/calc_main.shard (calc over the host, the library's bytes, std/init_list)
#             — v3/std/mem.shard and v3/pins/loader/record_basic (records: the type, the
#               accessors and the updaters, `make` and `with` rewritten)
#             — v3/pins/loader/view_basic (a directory module: the view's sigs under the
#               implementation's type and fns; a dotted constructor citation)
#             — v3/tools/shardfmt/fmt.shard with its two directory modules (print, reads),
#               their private files and what those cite of Init; its `(derive CNode size)`
#               writes definitions with no program, and the reader passes it
#             — v3/pins/readings/build_proof.shard and two files of v3/examples/template:
#               functions that take a function, each instance read from its template's
#               source at a name, a partial application, a lambda, an operation of Init
#             — v3/pins/readings/stated.shard: a call at the type arguments its arguments
#               state, an argument that states none standing before the lambda or the
#               named function that fixes its type; a `let`'s binding read at the type it
#               states, one that names a type parameter too; a type argument that only the
#               type expected of the call fixes
#             — v3/pins/readings/forward.shard: a call of a function declared later in the
#               file, its arguments at the callee's parameter types and the call at its
#               result type; read by a load that checks and, once more, by the reading of
#               programs alone (`load.shard --unchecked`), each the reader's text
#             — v3/pins/readings/realize_own.shard: a definition of the file itself given
#               its program by a `realize` and called below it; read both ways too
#             — v3/examples/string/module_main.shard, on the library's own text, a module
#               behind a view (std/string): a text made by handing a view's function the
#               evidence, the opaque type a structure of the implementation made by its
#               constructor under a `dif`, the view's definitions run as the programs the
#               implementation realizes them by, a function by a measure that matches on
#               what three others answered; read both ways too, no directory named
#             — v3/examples/bytes/bytes_main.shard, on the library's byte and its run of
#               bytes, two modules behind views (std/uint, std/bytearray), one view importing
#               the other: a structure a view states in full built and read, its evidence
#               erased; a view's definition run as the program an implementation realizes it
#               by, that implementation a consumer of the other view; the decisions the two
#               views register; read both ways too, no directory named, and run
#             — v3/pins/readings/char_lit.shard: a character literal, `(char "x")`, the
#               constructor of the library's character at the one character's scalar
#               value; read both ways too
#             — v3/pins/readings/tokens.shard: the language's tokens where another reader
#               of s-expressions would read something else — a string's escapes, in a
#               character literal too, a byte from 128 up as written, and words with a
#               bracket, a `#`, a leading `+`, a backquote, a bar or a comma; read both
#               ways too
#             — v3/pins/readings/structure.shard and v3/pins/loader/struct_proj: a
#               `structure` in programs, which the reader reads off its form where the
#               loader asks K — a type of a program on its first citation, its constructor
#               at the fields that are data, a projection, a pattern that binds a proof,
#               `make` and `with`, a type and a proposition parameter, a structure of
#               another file whose last field is a proof of that file's predicate; read
#               both ways too
#             — v3/pins/loader/view_evidence and view_invariant: a view's function that
#               takes evidence, called with it written, its program passing none; and a type
#               a view keeps opaque whose implementation is a structure with a proof field —
#               read both ways too, where the load that reads programs alone is given the
#               directory and passes the proofs of the view's requirements over; and
#               view_fulfills_obligation, an implementation's function by a measure, whose
#               descent's proof that load passes over as well
#             — v3/pins/loader/view_order_type: a consumer read after its directory's check
#               is read against the view, as one read before it — the two orders' programs
#               one text, the reader's, under both loads, and the text of the load given
#               no directory at all, which links it by reach; and a function or a constructor
#               the view does not show refused in both orders by both loads
#             — v3/pins/reach/clean.shard: a view's implementation that consumes another
#               view, neither directory named
#             — v3/pins/readings/far_text, a root that holds no library: every path under
#               `std/` read under the library's root by both (`--std-root`), a literal's
#               text module among them; read both ways too, and run by both
#   partial   a closure with forms the reader has no reading for (a package passed to a
#             template, a derivation that writes functions, a derived view; it exits 3 and
#             names each on standard error): every line it prints is a line of the loader's dump, and
#             their number is the one stated here — but for the lines of a function the two
#             readings give differently, whose number is stated too
#             — v3/pins/readings/main.shard, the two readings' fixture: three such lines
#   refused   a file the language's reader refuses is refused by the Rust reader for the
#             loader's reason at the loader's byte — a quote, a numeral that is not digits
#             throughout, an escape the language has not, a lone dot, a stray brace, a string
#             and a list that do not end, a symbol whose bytes are no UTF-8 —, and a string
#             literal that is no UTF-8 is `bad_string` to both; a byte that is no UTF-8 in
#             a COMMENT is read over by both
#   run       calc's `main` run by the Rust evaluator directly on the closure it read prints
#             what the loader's run of the same program prints, over the differential's inputs;
#             and the structure pin's `main`, which prints a line a check
#
# The reader links every view it loads to its implementation; the loader links a directory it
# is given as a root (and checks it there), so a closure's directories are named to it.
#
# The loader runs on $EVAL, the suite's engine; the reader under test is always the Rust
# evaluator's own.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
RUST=./rust_bootstrap/target/release/eval
[ -x "$RUST" ] || { echo "plain_test: no Rust evaluator at $RUST (cargo build --release --manifest-path rust_bootstrap/Cargo.toml)"; exit 1; }
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "plain_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"   # Init on demand from the pinned export and its index
d=$(mktemp -d)
T=$(mktemp -d -p v3 plain_scratch_XXXXXX)   # the files the token cases write: a root the loader reads, under the tree
trap 'rm -rf "$d" "$T"' EXIT
failed=0; checks=0
s=$(date +%s)

# ROOT FILE DIR…: the loader's dump in $d/L and its facts in $d/facts, the reader's dump in
# $d/R, what it left unread in $d/E, its exit code in $rc. No directory is named for a view the
# closure consumes: a dump prints every program, so the loader links the implementation
# behind each view by itself, checked on its own (LINKED BY REACH), as the reader links every
# view it reads. A DIR given is one a row means to name
both() {
  local root=$1 file=$2; shift 2
  "$EVAL" direct v3/tools/load.shard --root "$root" $INIT ${UNCHECKED:-} ${STDROOT:-} --facts "$d/facts" --dump "$file" "$@" > "$d/L" 2>&1 \
    || { echo "plain_test: load --dump failed on $file"; head -3 "$d/L"; return 1; }
  "$RUST" dump --root "$root" --facts "$d/facts" ${STDROOT:-} "$file" > "$d/R" 2> "$d/E"; rc=$?
}
complete() {   # ROOT FILE DIR…
  checks=$((checks+1))
  both "$@" || { failed=$((failed+1)); return; }
  if [ "$rc" -ne 0 ]; then echo "plain_test: $2: the reader exits $rc"; head -3 "$d/E"; failed=$((failed+1)); return; fi
  if cmp -s "$d/L" "$d/R"; then echo "plain_test: $2: complete, $(wc -l < "$d/L") declarations byte-identical"
  else echo "plain_test: $2 differs"; diff "$d/L" "$d/R" | head -6 | cut -c1-200; failed=$((failed+1)); fi
}
partial() {   # SAME TOTAL UNREAD OWN ROOT FILE DIR…
  local same=$1 total=$2 unread=$3 own=$4; shift 4
  checks=$((checks+1))
  both "$@" || { failed=$((failed+1)); return; }
  if [ "$rc" -ne 3 ]; then echo "plain_test: $2: the reader exits $rc, not 3"; head -3 "$d/E"; failed=$((failed+1)); return; fi
  extra=$(comm -13 <(sort "$d/L") <(sort "$d/R") | wc -l)
  got="$(( $(wc -l < "$d/R") - extra )) of $(wc -l < "$d/L"), $(grep -c '^UNREAD ' "$d/E") unread"
  if [ "$extra" -ne "$own" ]; then echo "plain_test: $2: $extra lines that are not the loader's, expected $own"; comm -13 <(sort "$d/L") <(sort "$d/R") | head -4 | cut -c1-200; failed=$((failed+1)); return; fi
  if [ "$got" = "$same of $total, $unread unread" ]; then echo "plain_test: $2: partial, $got; $([ "$own" = 0 ] && echo "every line the loader's" || echo "$own lines the reading without elaboration's own")"
  else echo "plain_test: $2: $got, expected $same of $total, $unread unread"; failed=$((failed+1)); fi
}

complete v3 v3/examples/calc/calc_main.shard
cp "$d/facts" "$d/calc.facts"
complete v3 v3/std/mem.shard
complete v3/pins/loader/record_basic v3/pins/loader/record_basic/main.shard
complete v3/pins/loader/view_basic v3/pins/loader/view_basic/main.shard v3/pins/loader/view_basic/lib
complete v3 v3/tools/shardfmt/fmt.shard
# a function that takes a function: its instances read from its source — a name, a partial
# application, a lambda, an operation of Init, a template that passes its function on
complete v3 v3/pins/readings/build_proof.shard
complete v3 v3/examples/template/add_offset.shard
complete v3 v3/examples/template/named.shard
complete v3 v3/pins/readings/stated.shard
# a function declared later in the file: by the load that checks, then by the build's reading
complete v3 v3/pins/readings/forward.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/forward.shard
# a definition of the load itself realized and called below: the reading of programs alone
# finds its program (the realized constant is entered as a function head at its realize)
complete v3 v3/pins/readings/realize_own.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/realize_own.shard
# the library's own text (std/string, a module behind a view): a text made by its constructor
# under a `dif`, its proof a theorem at the test's evidence; the view's definitions realized
# by the implementation; a function by a measure that matches on what three others answered
complete v3 v3/examples/string/module_main.shard
UNCHECKED=--unchecked complete v3 v3/examples/string/module_main.shard
# a string literal is the library's text: the call of the text module's function at the bytes
# written, in a plain file that is given the module's view and in an implementation behind a
# view that names no text
complete v3 v3/examples/string/literal_main.shard
cp "$d/facts" "$d/literal.facts"
UNCHECKED=--unchecked complete v3 v3/examples/string/literal_main.shard
# a character literal is the library's character: the structure's constructor at the scalar
# value of the one character written, the module's view given as for a string literal
complete v3 v3/pins/readings/char_lit.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/char_lit.shard
# a text as its characters: the decoder a byte a step, a character made through a decision
# under a `dif`, the view's definitions of a character's bytes run as their realizations
complete v3 v3/examples/string/chars_main.shard
UNCHECKED=--unchecked complete v3 v3/examples/string/chars_main.shard
# the functions on a text: a list of texts joined, digits read into an `Option`, the order's
# three answers matched, a split by a measure and its pieces joined, a loop of characters
complete v3 v3/examples/string/funcs_main.shard
UNCHECKED=--unchecked complete v3 v3/examples/string/funcs_main.shard
# the library's byte and its run of bytes (std/uint, std/bytearray), two modules behind views,
# one's view importing the other's: a structure a view states in full built and read, its
# evidence erased; a view's definition realized by an implementation that is itself a consumer
# of the other view; `=` at two bytes and at two runs by the decisions the views register
complete v3 v3/examples/bytes/bytes_main.shard
cp "$d/facts" "$d/bytes.facts"
UNCHECKED=--unchecked complete v3 v3/examples/bytes/bytes_main.shard
# the library's list (std/list), a module behind a view that states its type and six
# functions in full: the consumer's own instances of the view's functions, a list form at the
# library's type, a type of the consumer's that holds a list of itself
complete v3 v3/examples/list/list_main.shard
cp "$d/facts" "$d/list.facts"
UNCHECKED=--unchecked complete v3 v3/examples/list/list_main.shard
# a view that states functions in full, and a law about one of them: the reading of programs
# alone, in which a function has no constant of K, passes that law over, and its program is
# the checked load's and the reader's
complete v3/pins/loader/view_fn v3/pins/loader/view_fn/main.shard v3/pins/loader/view_fn/lib
UNCHECKED=--unchecked complete v3/pins/loader/view_fn v3/pins/loader/view_fn/main.shard v3/pins/loader/view_fn/lib
# a root that holds no library, read under the library's root (`--std-root`, the loader's flag
# and the reader's): the library's host file and the byte array's module, which the program
# imports by `std/…` from its own root, and the text module it is given for its literals — the module's directory named
# to the loader by the path it has on the host
FAR=v3/pins/readings/far_text
STDROOT="--std-root v3" complete $FAR $FAR/main.shard
cp "$d/facts" "$d/far.facts"
STDROOT="--std-root v3" UNCHECKED=--unchecked complete $FAR $FAR/main.shard
# the library's root and the files spelled another way — a leading `./`, a `..` that leads
# back, a slash at the end — are the same load, to the reader as to the loader: each compares
# a path by its parts from the working directory
STDROOT="--std-root ./v3/../v3/" complete $FAR ./$FAR/main.shard
# and a library's root that names no directory under the working directory — absolute,
# climbing above it, empty — is refused by the reader as by the loader (std_test.sh)
for bad in "/tmp" "../x" ""; do
  checks=$((checks+1))
  "$RUST" dump --root $FAR --facts "$d/far.facts" --std-root "$bad" $FAR/main.shard > "$d/R" 2> "$d/E"; rc=$?
  if [ "$rc" = 2 ] && grep -q "the library's root is a directory under the working directory" "$d/E"; then echo "plain_test: the library's root '$bad': refused by the reader"
  else echo "plain_test: the library's root '$bad' is not refused by the reader (exit $rc)"; head -2 "$d/E"; failed=$((failed+1)); fi
done
# a `structure` in programs: an E type on its first citation, read off its form
complete v3 v3/pins/readings/structure.shard
cp "$d/facts" "$d/structure.facts"
UNCHECKED=--unchecked complete v3 v3/pins/readings/structure.shard
complete v3/pins/loader/struct_proj v3/pins/loader/struct_proj/main.shard
# a view's function that takes evidence, a view's opaque type that holds an invariant, an
# implementation's function by a measure with its descent proven beside it, and a view that
# registers the decision of equality at its type: `=` there is the call of the view's function
for p in view_evidence view_invariant view_fulfills_obligation view_derive_own; do
  complete v3/pins/loader/$p v3/pins/loader/$p/main.shard v3/pins/loader/$p/lib
  UNCHECKED=--unchecked complete v3/pins/loader/$p v3/pins/loader/$p/main.shard v3/pins/loader/$p/lib
done
# THE ORDER OF A LOAD'S ROOTS: a consumer is read against the view where the directory was
# checked before it as where it is checked after (v3/pins/loader/view_order_type and the five
# pins on its files). The program is one text in both orders and the reader's, by the load
# that checks and by the reading of programs alone; and what the view does not show — a
# function of the implementation, the opaque type's constructor — is refused in both orders
# by both loads: read after the directory's check it had been a program
O=v3/pins/loader/view_order_type
for u in "" --unchecked; do
  UNCHECKED=$u complete $O $O/main.shard $O/box
  checks=$((checks+1))
  if "$EVAL" direct v3/tools/load.shard --root $O $INIT $u --dump $O/box $O/main.shard > "$d/L2" 2>&1 && cmp -s "$d/L" "$d/L2"; then
    echo "plain_test: $O ${u:-checked}: the directory given first, the same $(wc -l < "$d/L2") declarations"
  else echo "plain_test: $O ${u:-checked}: the directory given first, another program or no load"; diff "$d/L" "$d/L2" | head -6 | cut -c1-200; failed=$((failed+1)); fi
  checks=$((checks+1))
  if "$EVAL" direct v3/tools/load.shard --root $O $INIT $u --dump $O/main.shard > "$d/L2" 2>&1 && cmp -s "$d/L" "$d/L2"; then
    echo "plain_test: $O ${u:-checked}: the directory not given, linked by reach, the same $(wc -l < "$d/L2") declarations"
  else echo "plain_test: $O ${u:-checked}: the directory not given, another program or no load"; diff "$d/L" "$d/L2" | head -6 | cut -c1-200; failed=$((failed+1)); fi
  for c in "private peek" "ctor open"; do
    set -- $c
    for roots in "$O/$1.shard $O/box" "$O/box $O/$1.shard"; do
      checks=$((checks+1))
      "$EVAL" direct v3/tools/load.shard --root $O $INIT $u $roots > "$d/L3" 2>&1; lrc=$?
      if [ "$lrc" -ne 0 ] && grep -q "^REFUSE $1\.$2 " "$d/L3" && ! grep -q "^RUNNABLE fn $1\.$2 " "$d/L3"; then :
      else echo "plain_test: $roots ${u:-checked}: $1.$2 is not refused (exit $lrc)"; grep -E "$1\.$2|^LOAD:" "$d/L3" | head -3 | cut -c1-200; failed=$((failed+1)); fi
    done
  done
done
# LINKED BY REACH: a consumer of a view whose implementation consumes another view, no
# directory named — the loader links both by itself, the consumed one through the other's
# check, and its program is the reader's (v3/pins/reach; reach_test.sh)
complete v3 v3/pins/reach/clean.shard
UNCHECKED=--unchecked complete v3 v3/pins/reach/clean.shard
# a view that registers a decision at two instances of one type (`(Box Nat)`, `(Box Int)`): the
# reader calls a registered decision only where neither operand is seen at another type, and
# leaves the function where one is — a numeral inside a constructor, read as a `Nat`
# beside a `(Box Int)` — unread and said; every line it reads is the loader's. (With the
# operands the other way round the loader's two readings call two decisions and the load
# that checks refuses the function: the loader's pin `readings_decision`.)
partial 9 10 1 0 v3/pins/readings/box_eq v3/pins/readings/box_eq/main.shard v3/pins/readings/box_eq/lib
# an integer of twenty digits, read exactly by both, in a file that holds no string literal
# and is not given the text module
complete v3 v3/pins/readings/big_literal.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/big_literal.shard
# a literal is the text module's function at the cells of the library's list (std/list) BY
# IDENTITY: a file with a type `List` of its own and a function of its own under the module's
# dotted name reads its literal as every file does, in the load that checks, in the reading
# of programs alone and in the reader — the last two had resolved both spellings through the
# file's scope; and so does a file that opens Lean's `List` and runs Lean's list functions
# beside its literal
complete v3 v3/pins/readings/own_list_text.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/own_list_text.shard
complete v3 v3/pins/readings/lean_list_text.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/lean_list_text.shard
# the language's tokens, read by the reader's own reader of source text (plain/sexpr.rs, the
# twin of ast/sexpr.shard): a string's escapes, a byte from 128 up, and the words another
# reader of s-expressions takes for a quote, a list, a number or a boolean
complete v3 v3/pins/readings/tokens.shard
UNCHECKED=--unchecked complete v3 v3/pins/readings/tokens.shard
# what the language's reader refuses, the Rust reader refuses for the same reason at the same
# byte (the loader's `READ-ERROR FILE REASON: at byte N`); and a literal whose bytes are no
# UTF-8 is `bad_string` to both
refused_alike() {   # ROOT FILE REASON
  checks=$((checks+1))
  "$EVAL" direct v3/tools/load.shard --root "$1" $INIT "$2" > "$d/L" 2>&1; lrc=$?
  "$RUST" dump --root "$1" --facts "$d/facts" "$2" > "$d/R" 2> "$d/E"; rc=$?
  l=$(grep -m1 -o "$3: .*" "$d/L"); r=$(grep -m1 -o "$3: .*" "$d/E")
  if [ "$lrc" != 0 ] && [ "$rc" != 0 ] && [ -n "$l" ] && [ "$l" = "$r" ]; then echo "plain_test: ${2#"$T"/}: refused by both, $l"
  else echo "plain_test: $2: the loader exits $lrc ($l), the reader $rc ($r)"; head -2 "$d/E"; failed=$((failed+1)); fi
}
refused_alike v3 v3/pins/loader/read_error/main.shard unterminated_list
refused_alike v3 v3/pins/loader/str_bad_utf8/main.shard bad_string
tok() {   # NAME REASON BYTES (printf's escapes): a file of those bytes, refused alike
  printf "$3" > "$T/$1.shard"
  refused_alike "$T" "$T/$1.shard" "$2"
}
tok quote no_quote "(fn f () Init.Nat 'x)\n"
tok numeral bad_numeral '(fn f () Init.Nat 7x)\n'
tok escape bad_escape '(fn f () Init.Nat (g "a\\q"))\n'
tok hex bad_escape '(fn f () Init.Nat (g "\\x4"))\n'
tok dot bad_universe_suffix '(fn f () Init.Nat (g . h))\n'
tok brace stray_brace '(fn f () Init.Nat })\n'
tok string unterminated_string '(fn f () Init.Nat "abc\n'
tok symbol bad_symbol '(fn f\377 () Init.Nat 0)\n'
# an import's path is a text: a string token whose bytes are no UTF-8 names no file, and both
# readers refuse the form for it (the loader: `LOAD-ERROR FILE bad_import: …`)
printf '(import "\\xff.shard")\n(fn f () Init.Nat 1)\n' > "$T/imp.shard"
checks=$((checks+1))
"$EVAL" direct v3/tools/load.shard --root "$T" $INIT "$T/imp.shard" > "$d/L" 2>&1; lrc=$?
"$RUST" dump --root "$T" --facts "$d/facts" "$T/imp.shard" > "$d/R" 2> "$d/E"; rc=$?
if [ "$lrc" != 0 ] && [ "$rc" != 0 ] && grep -qF 'bad_import: (import "FILE"): the path is no UTF-8' "$d/L" && grep -qF '(import "FILE"): the path is no UTF-8' "$d/E"; then echo "plain_test: imp.shard: an import whose path is no UTF-8 is refused by both"
else echo "plain_test: imp.shard: the loader exits $lrc, the reader $rc"; grep -m1 'ERROR' "$d/L"; head -1 "$d/E"; failed=$((failed+1)); fi
# a byte that is no UTF-8 in a comment is no part of what is read
printf '; \377\n(fn f () Init.Nat 5) ; \376\n' > "$T/comment.shard"
checks=$((checks+1))
if both "$T" "$T/comment.shard" && [ "$rc" = 0 ] && cmp -s "$d/L" "$d/R"; then echo "plain_test: comment.shard: a byte that is no UTF-8 in a comment, read over by both"
else echo "plain_test: comment.shard: the two readings differ (the reader exits $rc)"; head -2 "$d/E"; failed=$((failed+1)); fi
# the readings' fixture: what the reader leaves unread it says, and every line it reads is the
# loader's — a function the loader's two readings read to two programs is refused by the load
# that checks and is in no dump (the loader's pins `readings_*`)
partial 200 210 8 0 v3 v3/pins/readings/main.shard

# the run: one line of the differential's inputs per argument
checks=$((checks+1))
lines=()
while IFS= read -r line || [ -n "$line" ]; do lines+=("$line"); done < v3/kernel/test/fixtures/calc_inputs.txt
# and a line that is not UTF-8: a program's arguments are bytes, on every engine
lines+=($'9\xff1')
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.calc.calc_main.main v3/examples/calc/calc_main.shard -- "${lines[@]}" > "$d/want" 2>&1; wrc=$?
"$RUST" direct --root v3 --facts "$d/calc.facts" v3/examples/calc/calc_main.shard "${lines[@]}" > "$d/got" 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "plain_test: the run failed (the loader's exit $wrc, the reader's $grc)"; head -3 "$d/got"; failed=$((failed+1))
elif cmp -s "$d/want" "$d/got"; then echo "plain_test: calc's main on the closure the reader read: byte-identical to the loader's run over ${#lines[@]} inputs"
else echo "plain_test: the run differs"; diff "$d/want" "$d/got" | head -6; failed=$((failed+1)); fi

# the literal example's run: the reader's program writes what the loader's does
checks=$((checks+1))
F=v3/examples/string/literal_main.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.string.literal_main.main "$F" > "$d/want" 2>&1; wrc=$?
"$RUST" direct --root v3 --facts "$d/literal.facts" "$F" > "$d/got" 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "plain_test: the literal example's run failed (the loader's exit $wrc, the reader's $grc)"; head -3 "$d/got"; failed=$((failed+1))
elif cmp -s "$d/want" "$d/got" && [ "$(wc -l < "$d/got")" = 6 ]; then echo "plain_test: the literal example on the closure the reader read: the loader's run, 6 lines"
else echo "plain_test: the literal example's run differs"; diff "$d/want" "$d/got" | head -6; failed=$((failed+1)); fi

# the bytes example's run: the reader's program writes what the loader's does
checks=$((checks+1))
F=v3/examples/bytes/bytes_main.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.bytes.bytes_main.main "$F" > "$d/want" 2>&1; wrc=$?
"$RUST" direct --root v3 --facts "$d/bytes.facts" "$F" > "$d/got" 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "plain_test: the bytes example's run failed (the loader's exit $wrc, the reader's $grc)"; head -3 "$d/got"; failed=$((failed+1))
elif cmp -s "$d/want" "$d/got" && [ "$(wc -l < "$d/got")" = 10 ]; then echo "plain_test: the bytes example on the closure the reader read: the loader's run, 10 lines"
else echo "plain_test: the bytes example's run differs"; diff "$d/want" "$d/got" | head -6; failed=$((failed+1)); fi

# the list example's run: the reader's program writes what the loader's does
checks=$((checks+1))
F=v3/examples/list/list_main.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.list.list_main.main "$F" > "$d/want" 2>&1; wrc=$?
"$RUST" direct --root v3 --facts "$d/list.facts" "$F" > "$d/got" 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "plain_test: the list example's run failed (the loader's exit $wrc, the reader's $grc)"; head -3 "$d/got"; failed=$((failed+1))
elif cmp -s "$d/want" "$d/got" && [ "$(wc -l < "$d/got")" = 12 ]; then echo "plain_test: the list example on the closure the reader read: the loader's run, 12 lines"
else echo "plain_test: the list example's run differs"; diff "$d/want" "$d/got" | head -6; failed=$((failed+1)); fi

# the run of the program whose root holds no library: one line, the same from both
checks=$((checks+1))
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT --std-root v3 --run main.main $FAR/main.shard > "$d/want" 2>&1; wrc=$?
"$RUST" direct --root $FAR --facts "$d/far.facts" --std-root v3 $FAR/main.shard > "$d/got" 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "plain_test: the run under a library's root failed (the loader's exit $wrc, the reader's $grc)"; head -3 "$d/got"; failed=$((failed+1))
elif cmp -s "$d/want" "$d/got" && [ "$(cat "$d/got")" = "hello from afar" ]; then echo "plain_test: a program whose root holds no library, on the closure the reader read under the library's root: the loader's line"
else echo "plain_test: the run under a library's root differs"; diff "$d/want" "$d/got" | head -6; failed=$((failed+1)); fi

# the structure pin's run: every check's line, the same from both
checks=$((checks+1))
F=v3/pins/readings/structure.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run pins.readings.structure.main "$F" > "$d/want" 2>&1; wrc=$?
"$RUST" direct --root v3 --facts "$d/structure.facts" "$F" > "$d/got" 2>&1; grc=$?
if [ "$wrc" -ne 0 ] || [ "$grc" -ne 0 ]; then echo "plain_test: the structure pin's run failed (the loader's exit $wrc, the reader's $grc)"; head -3 "$d/got"; failed=$((failed+1))
elif ! cmp -s "$d/want" "$d/got"; then echo "plain_test: the structure pin's run differs"; diff "$d/want" "$d/got" | head -6; failed=$((failed+1))
elif [ "$(grep -c ': ok$' "$d/got")" -ne 11 ] || [ "$(wc -l < "$d/got")" -ne 11 ]; then echo "plain_test: the structure pin's run does not print its 11 lines ok"; head -12 "$d/got"; failed=$((failed+1))
else echo "plain_test: the structure pin's main on the closure the reader read: the loader's 11 lines, each ok"; fi

e=$(date +%s)
echo "plain_test: $checks checks, $failed failed, in $((e-s)) s"
exit $failed
