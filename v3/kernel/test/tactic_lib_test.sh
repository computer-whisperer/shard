#!/usr/bin/env bash
# v3/kernel/test/tactic_lib_test.sh — the tactic library over v3/examples/tactic:
# bool_split.shard, an ordinary
# E library whose `solve` reads a goal as text and answers a block of I, and use_split.shard,
# six theorems delegated `(auto (tactic examples.tactic.bool_split.solve))` with their committed
# sidecar. (1) The replay: the build accepts every theorem from the sidecar, loads the library
# as any E module and runs no producer. (2) The regeneration: a scratch copy under v3 (the
# loader reads repository-relative paths; the delegation renamed to the copy's module) without
# its sidecar, prove.shard running the library — the sidecar it writes is byte-identical to the
# committed one (the statements name Init's constants only, so the fingerprints are the same).
# (3) One solution checked identically: the engine solves the same statements in a
# second copy delegated `auto`; the two sidecars differ, both replay to the same ACCEPT records
# but for the axiom closure (the proof's: the engine's arith rests on propext and Quot.sound,
# the library's exact term on nothing).
# (4) The copy's sidecar without its schema
# form replays as schema 1, reported, never refused. (5) The delegation with a hint
# added replays unchanged. (6) --measure runs both producers on every statement. (7) A library's
# block that cites a lemma of Lean's library no file of the load names: its replay is refused
# for the constant, the constant is fetched, the delegation is asked again, and the theorem is
# proved once — the file's own demand does not hold the lemma, the sidecar's does. (8) A library
# whose answer is bytes that are no UTF-8: the refusal shows them as escapes, and what `prove`
# writes is text.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "tactic_lib_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"
OUT=$(mktemp -d)
A=$(mktemp -d -p v3 tactic_scratch_XXXXXX)   # the library's copy
B=$(mktemp -d -p v3 tactic_scratch_XXXXXX)   # the engine's copy
C=$(mktemp -d -p v3 tactic_scratch_XXXXXX)   # the library that cites a lemma (7)
trap 'rm -rf "$OUT" "$A" "$B" "$C"' EXIT
fail=0; checks=0
bad() { echo "tactic_lib_test: $*"; fail=$((fail+1)); }
# the tactic library holds string literals, which are the library's text: its code runs where
# the text module is linked, so the module's directory is the FIRST root of every load here —
# checked before the file whose proofs run the library
load() { "$EVAL" direct v3/tools/load.shard --root v3 $INIT "$@"; }
prove() { local m=(); [ "${1:-}" = --measure ] && { m=(--measure); shift; }; "$EVAL" direct v3/tools/prove.shard --root v3 $INIT "${m[@]}" "$@"; }
NAMES="and_comm and_assoc de_morgan excluded le_self eq_self"
MA=$(basename "$A"); MB=$(basename "$B")

# ---- (1) the replay
load v3/examples/tactic/use_split.shard > "$OUT/replay.txt" 2>&1
checks=$((checks+1)); grep -q 'refused 0 .*pending 0 .*errors 0$' "$OUT/replay.txt" || { bad "the example does not load clean"; grep -E 'ERROR|REFUSE|PENDING|^LOAD:' "$OUT/replay.txt" | head -4 | cut -c1-300; }
for t in $NAMES; do checks=$((checks+1)); grep -q "^ACCEPT examples.tactic.use_split.$t " "$OUT/replay.txt" || bad "$t not accepted from the sidecar"; done
checks=$((checks+1)); grep -q '^PROVED\|^TACTIC\|^ENGINE' "$OUT/replay.txt" && bad "the build ran a producer (a PROVED, TACTIC or ENGINE record under load.shard)"
checks=$((checks+1)); grep -q '^SIDECAR' "$OUT/replay.txt" && bad "the committed sidecar is not at the current schema"
checks=$((checks+1)); grep -q '^DEFINE examples.tactic.bool_split.solve ' "$OUT/replay.txt" || bad "the library is not loaded as an ordinary E module (its solve, which stands on the s-expression reader, is a definition)"
echo "tactic_lib_test: the build replays 6 theorems from the sidecar with the library loaded and never run"

# ---- (2) the regeneration through the library
lib() { sed 's#"\.\./\.\./\(ast\|std\)/#"../\1/#' v3/examples/tactic/bool_split.shard > "$1/bool_split.shard"; }   # the copy is one level under v3, the example two: its three imports (the reader, the library's list, the crossing)
lib "$A"
sed "s/examples\.tactic\.bool_split\.solve/$MA.bool_split.solve/" v3/examples/tactic/use_split.shard > "$A/use_split.shard"
prove "$A/use_split.shard" > "$OUT/proveA.txt" 2>&1
checks=$((checks+1)); grep -q 'proved 6  unsolved 0  sidecars written 1$' "$OUT/proveA.txt" || { bad "prove did not solve 6 of 6 through the library"; grep -E 'PROVE:|PENDING|ERROR' "$OUT/proveA.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); cmp -s "$A/use_split.auto.shard" v3/examples/tactic/use_split.auto.shard || { bad "the regenerated sidecar differs from the committed one"; diff "$A/use_split.auto.shard" v3/examples/tactic/use_split.auto.shard | head -6 | cut -c1-300; }
checks=$((checks+1)); cmp -s <(sed 's#"\.\./\(ast\|std\)/#"../../\1/#' "$A/bool_split.shard") v3/examples/tactic/bool_split.shard || bad "prove wrote into the library's source"
echo "tactic_lib_test: prove regenerates the sidecar through the library, byte-identical"

# ---- (3) the engine's solution for the same statements, checked identically
lib "$B"
sed 's/(auto (tactic [^)]*))/auto/' v3/examples/tactic/use_split.shard > "$B/use_split.shard"
prove "$B/use_split.shard" > "$OUT/proveB.txt" 2>&1
checks=$((checks+1)); grep -q 'proved 6  unsolved 0  sidecars written 1$' "$OUT/proveB.txt" || { bad "the engine did not solve 6 of 6"; grep -E 'PROVE:|PENDING|ERROR' "$OUT/proveB.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); cmp -s "$A/use_split.auto.shard" "$B/use_split.auto.shard" && bad "the engine's sidecar equals the library's (two producers, one solution each)"
load "$A/use_split.shard" > "$OUT/replayA.txt" 2>&1
load "$B/use_split.shard" > "$OUT/replayB.txt" 2>&1
acc() { grep "^ACCEPT $2.use_split\." "$1" | sed "s/$2/M/g" | sed 's/ axioms=[^ ]* / axioms=- /'; }   # the axiom closure is the proof's, not the statement's: the engine's arith rests on propext and Quot.sound, the library's exact on nothing
checks=$((checks+1)); [ "$(acc "$OUT/replayA.txt" "$MA" | wc -l)" = 6 ] || { bad "the library's copy does not replay 6 theorems"; grep -E 'PENDING|ERROR|^LOAD:' "$OUT/replayA.txt" | head -3 | cut -c1-300; }
checks=$((checks+1)); cmp -s <(acc "$OUT/replayA.txt" "$MA") <(acc "$OUT/replayB.txt" "$MB") || { bad "the two sidecars do not replay to the same ACCEPT records (but for the axiom closure)"; diff <(acc "$OUT/replayA.txt" "$MA") <(acc "$OUT/replayB.txt" "$MB") | head -6 | cut -c1-300; }
checks=$((checks+1)); grep -q "^ACCEPT $MB.use_split.le_self .* axioms=Quot.sound,propext " "$OUT/replayB.txt" && grep -q "^ACCEPT $MA.use_split.le_self .* axioms= " "$OUT/replayA.txt" || bad "le_self's axiom closures are not the proofs' (arith: propext and Quot.sound; exact: none)"
checks=$((checks+1)); grep -q '^PROVED\|^TACTIC' "$OUT/replayA.txt" "$OUT/replayB.txt" && bad "a replay ran a producer"
echo "tactic_lib_test: the engine's and the library's sidecars differ and replay to the same ACCEPT records"

# ---- (4) the schema-1 copy reported
sed -i '/^(sidecar 3 2)$/d' "$A/use_split.auto.shard"
load "$A/use_split.shard" > "$OUT/replayA1.txt" 2>&1
checks=$((checks+1)); grep -q "^SIDECAR .*use_split.shard schema=1 current=3$" "$OUT/replayA1.txt" || bad "the schema-1 sidecar is not reported"
checks=$((checks+1)); [ "$(acc "$OUT/replayA1.txt" "$MA" | wc -l)" = 6 ] || bad "the schema-1 sidecar does not replay 6 theorems"
checks=$((checks+1)); grep -q 'pending 0 .*errors 0$' "$OUT/replayA1.txt" || bad "the schema-1 sidecar is refused"
# ---- (5) the delegation with a hint added replays unchanged
sed -i "s/(auto (tactic \([^)]*\)))/(auto (tactic \1) (budget 1))/" "$A/use_split.shard"
load "$A/use_split.shard" > "$OUT/replayA2.txt" 2>&1
checks=$((checks+1)); [ "$(acc "$OUT/replayA2.txt" "$MA" | wc -l)" = 6 ] || { bad "the hints-changed copy does not replay 6 theorems"; grep -E 'PENDING|ERROR' "$OUT/replayA2.txt" | head -3 | cut -c1-300; }
echo "tactic_lib_test: an older schema is reported and replays; changed hints replay unchanged"

# ---- (6) --measure: both producers on every statement. The example's six are counted: its
# closure holds the toolchain's own proofs too (kernel/descent.shard), which no producer closes
prove --measure v3/examples/tactic/use_split.shard > "$OUT/measure.txt" 2>&1
checks=$((checks+1)); [ "$(grep -c '^ENGINE examples.tactic.use_split.[a-z_]* solved$' "$OUT/measure.txt")" = 6 ] || bad "the engine does not close the example's 6 under --measure"
checks=$((checks+1)); [ "$(grep -c '^TACTIC examples.tactic.use_split.[a-z_]* examples.tactic.bool_split.solve solved$' "$OUT/measure.txt")" = 6 ] || bad "the tactic does not close 6 of 6 under --measure"

# ---- (7) a block citing a lemma no file names. The library builds the name from a string, so
# no form of the load holds it as a token and the file's demand of Lean's library leaves it out
# (a lemma on numbers, which no file of the library's closure names). The library's own lists
# are the library's, as the reader's trees are; its text is Init's list of numbers, which the
# evaluator supplies, so it crosses at its answer (std/list_init.shard)
MC=$(basename "$C")
cat > "$C/cite_lib.shard" <<'EOF'
(import "../ast/sexpr.shard")
(import "../std/list")
(import "../std/list_init.shard")
(use Init Int)
(use std.list)
(use std.list.List cons nil)
(use std.list_init)
(use ast.sexpr)
(use kernel.sym)
(use kernel.util)
(use ast.sexpr.SExpr)
(fn solve ((goal (Init.List Int)) (hints (Init.List Int))) (Init.List Int)
  (List.toInit
    (ints_of_run
      (std.string.String.toUTF8
        (show_sexpr
          (SList
            (list
              (SList
                (list (SSym (sym "exact"))
                  (SList (list (SSym (sym "Nat.mul_one")) (SSym (sym "n")))))))))))))
EOF
printf '%s\n' '(import "cite_lib.shard")' '(use Init Nat)' "(theorem back ((n Nat)) (= (* n 1) n) (auto (tactic $MC.cite_lib.solve)))" > "$C/cite_use.shard"
load --facts "$OUT/facts_before.txt" "$C/cite_use.shard" > "$OUT/citeC0.txt" 2>&1
checks=$((checks+1)); { [ -s "$OUT/facts_before.txt" ] && ! grep -q 'Nat.mul_one' "$OUT/facts_before.txt"; } || bad "the file's own demand holds the lemma its library cites: step (7) tests nothing"
prove "$C/cite_use.shard" > "$OUT/proveC.txt" 2>&1
checks=$((checks+1)); grep -q 'proved 1  unsolved 0  sidecars written 1$' "$OUT/proveC.txt" || { bad "prove did not prove the theorem whose block cites a lemma fetched after the first reading"; grep -E 'PROVE:|PENDING|ERROR' "$OUT/proveC.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); [ "$(grep -c "^PROVED $MC.cite_use.back " "$OUT/proveC.txt")" = 1 ] || bad "the theorem read twice is not recorded PROVED once"
load --facts "$OUT/facts_after.txt" "$C/cite_use.shard" > "$OUT/citeC1.txt" 2>&1
checks=$((checks+1)); { grep -q "^ACCEPT $MC.cite_use.back " "$OUT/citeC1.txt" && grep -q 'pending 0 .*errors 0$' "$OUT/citeC1.txt" && grep -q '^(thm Nat.mul_one ' "$OUT/facts_after.txt"; } || bad "the build does not replay the block, the lemma fetched for the sidecar's token"
echo "tactic_lib_test: a block citing a lemma no file names is replayed after the lemma is fetched, and proved once"

# ---- (8) an answer that is no text: a message is a text, and shows such bytes as escapes
cat > "$C/raw_lib.shard" <<'EOF'
(use Init Int List)
(use Init.List cons nil)
(fn solve ((goal (List Int)) (hints (List Int))) (List Int) (list 40 255 41))
EOF
printf '%s\n' '(import "raw_lib.shard")' '(use Init Nat)' "(theorem back ((n Nat)) (= (* n 1) n) (auto (tactic $MC.raw_lib.solve)))" > "$C/raw_use.shard"
prove "$C/raw_use.shard" > "$OUT/proveR.txt" 2>&1
checks=$((checks+1)); grep -qF ': the answer does not read: bad_symbol at byte 1 of \x28\xff\x29' "$OUT/proveR.txt" || { bad "an answer that is no UTF-8 is not shown as escapes"; grep -a '^PENDING' "$OUT/proveR.txt" | head -2 | cut -c1-300; }
checks=$((checks+1)); LC_ALL=C grep -q $'\xff' "$OUT/proveR.txt" && bad "prove wrote the answer's byte 255 as it stood"
echo "tactic_lib_test: an answer that is no UTF-8 is shown as escapes, in a line that is text"
echo "tactic_lib_test: $checks checks, $fail failed"
exit $fail
