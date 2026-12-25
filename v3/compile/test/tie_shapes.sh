#!/usr/bin/env bash
# v3/compile/test/tie_shapes.sh — WHAT A WALK TIES (v3/compile/walk.shard, with the facts of a
# meaning made by v3/compile/stop_walk.shard, called by the library that builds a claim,
# claim_build.shard): ties of code in shapes no example program has
# (v3/compile/test/shapes_ir.shard), to meanings that count and that test
# (shapes_src.shard), built by a build program of their own (shapes_build.shard) over a claim
# (shapes_claim.shard).
# Held here: the build program loads checked against the view and builds; run, IT FINISHES —
# a meaning that calls itself under a measure has an equation that rewrites its own result,
# and a normal form by it has no end —, and
#  - a fact of the meaning is STATED AND PROVEN of: a function that counts on a word, one
#    that counts a number down, one that counts up to a bound — each by induction on what its
#    measure counts on, read from the function's own definition, the argument that stays
#    beside it —; a function that tests a number; a pair of a word and five writes;
#  - NO FACT IS STATED, and a line says why, of a function whose measure counts on two
#    arguments;
#  - a TIE is filled by the walk and accepted by K of: five writes in a row; a loop counting
#    a word down, against a meaning written with words and against one written with a number
#    the word stands for; a loop up to a bound, whose step does not wrap by the test it
#    passed; a loop counting down whose test is one for the same as zero, and a test of a
#    number that is one for not the same; that code against a meaning with a SECOND TEST
#    NO INSTRUCTION MAKES, which a hypothesis of the tie decides by arithmetic in a branch
#    that learned no equation — a bound that holds, a bound that does not, an equation a
#    bound denies —; a sum, with its bound a hypothesis; a test of the code that the meaning
#    does not make — each test nothing settled beforehand walked both ways;
#  - a tie is filled and accepted of code that MAKES A LIST IN A BUFFER its caller gives
#    (v3/compile/lib/fill.shard): a string copied, copied with each character changed, copied
#    without its dashes — each function's word the address after its bytes, its condition
#    that they stand from the address given —, and a caller that writes the bytes in one
#    write, their count the difference of the two words;
#  - a tie is filled and accepted of code that WALKS A TREE (v3/compile/lib/tree.shard, of the
#    meaning's own type, sx.shard): a function that calls itself for a sub-list — a call that
#    may nest, within the depth of the tree's brackets — and again, by a tail call, for the
#    items after; by induction on the tree, its cases read from the type; and the fact of the
#    meaning's function in a stopped process is made by the same induction;
#  - the sum WITH NO BOUND is LEFT OPEN — it is not so —, and so are the copy with NO ROOM
#    promised and the copy said to leave OTHER BYTES than it stores: nothing accepted of the
#    three, and the build's exit code says a tie is left.
# NATIVE ONLY — an entrypoint of v3/test.sh under V3_NATIVE=1 and a step of CI's `native`
# job —: the program is built by the native loader
# (`v3/build.sh SRC OUT --native`: half a minute on the kept checks of the toolchain's two views, about three where the load makes them, about 4 GB while it lasts; its run a minute and a half) — after `v3/build.sh --all`. K's records are read from the program's own printing (docs/LAW.md §6
# ruling 35).
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
NAME=tie_shapes
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
T=v3/compile/test
M=compile.test.shapes_claim
S=compile.test.shapes_src

# ---- the program: loaded checked against the view, built natively
PROG="$OUT/shapes_build_prog"
s=$(date +%s)
v3/build.sh $T/shapes_build.shard "$PROG" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$PROG" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- the run: it ends, within a bound many times what it takes — a minute and a half on the
# dev box (one process, 1.2 GB), seven minutes on CI's runner alone, and fifteen there beside
# the other steps of the `native` job, which together are over the job's cores (v3/native.sh)
s=$(date +%s)
# asked to find: this is a test of what a walk ties, and its claim keeps no proof
timeout 6000 "$PROG" v3 "$EXPORT" "$INDEX" $T/shapes_claim.shard --find > "$OUT/run.txt" 2>&1; rc=$?
r=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" != 124 ] || bad "the build did not finish in 6000 s"
checks=$((checks+1)); [ "$rc" = 1 ] || { bad "the build's exit code is $rc, not 1: three ties are to be left, and nothing else is to fail"; grep -v -E '^question|^fact:|^K: ACCEPT|^  note' "$OUT/run.txt" | head -12 | cut -c1-300; }
checks=$((checks+1)); grep -qx "module $M: closed; failures of the session: 0" "$OUT/run.txt" || bad "the module did not close in a session with no failure"

ok() { # NAME: accepted; beyond Lean's axioms it rests on the kernel's view alone (v3/os/world:
        # the names os.world.…, as axioms and as parameters) — this build links nothing
  local t=$1 names other
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$OUT/run.txt" || bad "K did not accept $t"
  names=$(grep "^K: ACCEPT $t " "$OUT/run.txt" | sed -E 's/.* axioms=([^ ]*) params=([^ ]*).*/\1,\2/')
  other=$(echo "$names" | tr ',' '\n' | grep -v '^os\.world\.' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
}
# the facts of the meaning: stated, each a question filled, K's record
FACTS="five_lines_status down_w_stops down_stops up_to_stops dash_or_stops dash_low_stops dash_top_stops dash_nz_stops kept_line_stops tree_lines_stops"
TIES="shapes_five shapes_down_w shapes_down shapes_up shapes_down_eq shapes_dash shapes_dash_low shapes_dash_top shapes_dash_nz shapes_sum"
k=0
for f in $FACTS; do
  checks=$((checks+1)); grep -q "^fact: (theorem $f " "$OUT/run.txt" || bad "the fact $f is not stated"
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k ($f) is not filled by the walk"
  ok $M.$f
  k=$((k+1))
done
# the forms: a count's fact has for its parameters what the measure speaks of — the argument
# counted on, and beside it the one that stays —, every other argument under the `forall`
checks=$((checks+1)); grep -q "^fact: (theorem down_w_stops ((a0 (Init.BitVec 64))) (forall ((x os.world.World) (w os.world.World)) .* (auto walk (stops) (count a0)))\$" "$OUT/run.txt" || bad "down_w's fact is not by induction on its count"
checks=$((checks+1)); grep -q "^fact: (theorem up_to_stops ((a0 Init.Nat) (a1 Init.Nat)) (forall ((x os.world.World) (w os.world.World)) .* (auto walk (stops) (count a0)))\$" "$OUT/run.txt" || bad "up_to's fact does not count on its index with its bound beside it"
checks=$((checks+1)); grep -q "^fact: (theorem dash_or_stops () (forall ((a0 Init.Nat) (x os.world.World) (w os.world.World)) .* (auto walk (stops)))\$" "$OUT/run.txt" || bad "dash_or's fact is not stated with no split"
# no fact stated of the function whose measure counts on two arguments
checks=$((checks+1)); grep -qx "no fact stated of $S.zig: its measure does not count on one argument alone" "$OUT/run.txt" || bad "no line says why zig has no fact"
checks=$((checks+1)); [ "$(grep -c '^no fact stated of ' "$OUT/run.txt")" = 1 ] || bad "the functions no fact is stated of are not one"
checks=$((checks+1)); [ "$(grep -c 'NO FACT MADE' "$OUT/run.txt")" = 0 ] || bad "a stated fact was not made"
# the ties
for t in $TIES; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k ($t) is not filled by the walk"
  ok $M.$t
  k=$((k+1))
done
# the sum with no bound: left, with what is open shown; nothing accepted
checks=$((checks+1)); grep -qx "question $k: LEFT OPEN" "$OUT/run.txt" || bad "question $k (shapes_sum_unbounded) is not left open"
checks=$((checks+1)); [ "$(grep -c "^K: ACCEPT $M.shapes_sum_unbounded " "$OUT/run.txt")" = 0 ] || bad "K accepted the sum with no bound"
checks=$((checks+1)); grep -q "^PENDING $M.shapes_sum_unbounded " "$OUT/run.txt" || bad "the sum with no bound is not pending"
k=$((k+1))
checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k (shapes_same) is not filled by the walk"
ok $M.shapes_same
k=$((k+1))
# a list made in a buffer: the three functions that fill, and the caller that writes
for t in shapes_fill shapes_fill_next shapes_fill_undash shapes_fill_line; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k ($t) is not filled by the walk"
  ok $M.$t
  k=$((k+1))
done
# with no room promised, and of bytes it does not store: left, nothing accepted
for t in shapes_fill_no_room shapes_fill_wrong; do
  checks=$((checks+1)); grep -qx "question $k: LEFT OPEN" "$OUT/run.txt" || bad "question $k ($t) is not left open"
  checks=$((checks+1)); [ "$(grep -c "^K: ACCEPT $M.$t " "$OUT/run.txt")" = 0 ] || bad "K accepted $t"
  checks=$((checks+1)); grep -q "^PENDING $M.$t " "$OUT/run.txt" || bad "$t is not pending"
  k=$((k+1))
done
# where each is open: the copy with no room at its store, the wrong bytes at what the tail
# call's condition is to give — a tail call has two rules (its callee tied with no depth, or
# within one: tie_at.shard), so the report names the statement's form and under it each
# rule with the premise of it that stayed open
checks=$((checks+1)); grep -A3 -x "question $((k-2)): LEFT OPEN" "$OUT/run.txt" | grep -q "OPEN premise 1 of compile.tie_at.at_ret" || bad "the copy with no room is not open at what it returns"
checks=$((checks+1)); grep -A1 -x "question $((k-1)): LEFT OPEN" "$OUT/run.txt" | grep -q "OPEN premise -1 of STail.CFn " || bad "the copy of other bytes is not open at its tail call"
checks=$((checks+1)); grep -A3 -x "question $((k-1)): LEFT OPEN" "$OUT/run.txt" | grep -qx "    rule compile.tie_at.at_tail: its premise 4" || bad "the copy of other bytes is not open at its tail call's condition"
# a test nothing settled is walked both ways: in the four loops, the test of a number — once,
# and once for each of the three meanings that test it a second time —, the test the meaning
# does not make and the test for a dash of the copy without them
checks=$((checks+1)); [ "$(grep -c 'compile.tie_at.at_if: no rule settled the test; each way walked$' "$OUT/run.txt")" = 10 ] || bad "the tests walked both ways are not ten"
# a walk of a tree: the last question. The fact of its meaning is by induction on the tree,
# the split's cases read from the type; the tie is filled with the call for a sub-list (a
# call that may nest) and the tail call for the items after, each by a hypothesis of the
# induction
checks=$((checks+1)); grep -q "^fact: (theorem tree_lines_stops ((a0 compile.lib.sx.Sx)) (forall ((x os.world.World) (w os.world.World)) .* (auto walk (stops) (induct a0)))\$" "$OUT/run.txt" || bad "tree_lines' fact is not by induction on its tree"
checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k (shapes_tree) is not filled by the walk"
ok $M.shapes_tree
checks=$((checks+1)); grep -A4 -x "question $k: filled by the walk" "$OUT/run.txt" | grep -q "note: compile.tie_at.at_rec_kept: its premises closed" || bad "the tree's walk is not tied through its call that nests"
checks=$((checks+1)); [ "$(grep -A4 -x "question $k: filled by the walk" "$OUT/run.txt" | grep -c 'note: compile.tie_at.at_tail_in: its premises closed')" = 2 ] || bad "the tree's walk is not tied through its two tail calls of itself"
checks=$((checks+1)); [ "$(grep -c 'filled by the walk$' "$OUT/run.txt")" = 26 ] || bad "the questions filled are not twenty-six"
checks=$((checks+1)); [ "$(grep -c 'LEFT OPEN$' "$OUT/run.txt")" = 3 ] || bad "the questions left open are not three"
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^READ-ERROR|^LOAD-ERROR' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal or an error"; grep -E '^K: REFUSE|^READ-ERROR|^LOAD-ERROR' "$OUT/run.txt" | head -3 | cut -c1-300; }
checks=$((checks+1)); [ "$(grep -c '^PENDING ' "$OUT/run.txt")" = 3 ] || bad "the pending records are not three"

echo "   ($NAME: built in $b s, run in $r s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
