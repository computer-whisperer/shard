#!/usr/bin/env bash
# v3/compile/test/stop_facts.sh — WHAT A BUILD MAKES OF A MEANING (v3/compile/stop_walk.shard,
# called by the library that builds a claim, claim_build.shard): of functions of a World in
# shapes no example program has (v3/compile/test/stops_src.shard), named by the kit of a build
# program of their own (stops_build.shard) and built over a file that ties no code
# (stops_claim.shard).
# Held here: the build program loads checked against the view and builds; run,
#  - a fact is STATED AND PROVEN, K accepting it on the kernel's view alone (v3/os/world), of: a function
#    that writes after the call of itself; one with an argument that is another at each call;
#    one whose World stands before its other argument; five writes one inside another; a
#    function over two that call themselves, which the kit names before them; a match that is
#    no recursion; a function that gives a word and a World, the word the same in each case;
#  - NO FACT IS STATED, and a line says why, of a function that matches on two arguments and
#    of one whose word is not the same in each case; a function that is not one of a World is
#    passed over;
#  - a fact is STATED AND NOT PROVEN, its record pending with the cause `no_fact_made` and
#    what stayed open shown, of a function that calls the kernel by a call whose law the kit
#    does not name — the fact is so, and the build has nothing to make it of —, and of the
#    function that calls it;
#  - THE TWO WAYS ROUND: the fact of a function over the one that matches on two arguments is
#    made from that one's fact proven by hand, which the kit names; and a fact an author
#    states in the file, with the hint `(stops)`, is proven as a made one is;
#  - and the build GOES ON: the module closes, the session holds no failure, the exit code is 0.
# NATIVE ONLY, an entrypoint of v3/test.sh under V3_NATIVE=1 and a step of CI's `native` job,
# as test/claim_build.sh is: the
# program is built by the native loader (`v3/build.sh SRC OUT --native`: half a minute on the kept checks of the toolchain's two
# views, about three where the load makes them) — after
# `v3/build.sh --all`. K's records are read from the program's own printing (docs/LAW.md §6
# ruling 35).
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
NAME=stop_facts
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
T=v3/compile/test
M=compile.test.stops_claim
S=compile.test.stops_src

# ---- the program: loaded checked against the view, built natively
PROG="$OUT/stops_build_prog"
s=$(date +%s)
v3/build.sh $T/stops_build.shard "$PROG" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$PROG" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- the run
# asked to find: this is a test of what a build states and proves, and its claim keeps no proof
"$PROG" v3 "$EXPORT" "$INDEX" $T/stops_claim.shard --find > "$OUT/run.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the build did not go on (exit $rc)"; grep -v -E '^question|^fact:|^K: ACCEPT' "$OUT/run.txt" | head -12 | cut -c1-300; }
checks=$((checks+1)); grep -qx "module $M: closed; failures of the session: 0" "$OUT/run.txt" || bad "the module did not close in a session with no failure"

# on the kernel's view alone: of a record's line, every axiom and every parameter is a name of
# the view (os.world.…) — no axiom of Lean's, no law of another library
view_only() { local l=$1; [ -n "$l" ] && [ -z "$(echo "$l" | sed -E 's/.* axioms=([^ ]*) params=([^ ]*).*/\1,\2/' | tr ',' '\n' | grep -v '^os\.world\.' | tr -d '\n')" ]; }
# stated and proven: K's record, on the kernel's view alone
MADE="back_each_stops sep_each_stops pre_stops five_stops both_stops head_or_stops over_pairs_stops ends_status"
for f in $MADE; do
  checks=$((checks+1)); grep -q "^fact: (theorem $f " "$OUT/run.txt" || bad "the fact $f is not stated"
  checks=$((checks+1)); view_only "$(grep "^K: ACCEPT $M.$f " "$OUT/run.txt")" || { bad "K did not accept $f on the kernel's view alone"; grep " $M.$f\( \|\$\)" "$OUT/run.txt" | head -2 | cut -c1-200; }
done
# the forms: a recursion's fact is split by induction on its list, every other argument under
# the `forall`; a match's by cases; the kit's first function stated after the ones it calls
checks=$((checks+1)); grep -q "^fact: (theorem sep_each_stops ((a1 (Init.List (Init.List Init.Nat)))) (forall ((a0 (Init.List Init.Nat)) (x os.world.World) (w os.world.World)) .* (auto walk (stops) (induct a1)))\$" "$OUT/run.txt" || bad "sep_each's fact is not an induction on its list with its other argument under the forall"
checks=$((checks+1)); grep -q "^fact: (theorem head_or_stops .* (auto walk (stops) (cases a0)))\$" "$OUT/run.txt" || bad "head_or's fact is not split by cases"
checks=$((checks+1)); grep -q "^fact: (theorem pre_stops () (forall ((x os.world.World) (a1 (Init.List Init.Nat)) (w os.world.World)) .*(= ($S.pre x a1) w))) (auto walk (stops)))\$" "$OUT/run.txt" || bad "pre's fact does not take the World first"
checks=$((checks+1)); [ "$(grep -n '^fact: (theorem both_stops ' "$OUT/run.txt" | cut -d: -f1)" -gt "$(grep -n '^fact: (theorem sep_each_stops ' "$OUT/run.txt" | cut -d: -f1)" ] 2>/dev/null || bad "both's fact is not stated after the facts of the functions it calls"
checks=$((checks+1)); grep -q "^fact: (theorem ends_status ((a0 (Init.List (Init.List Init.Nat)))) (forall ((x os.world.World)) (= (Init.Prod.fst ($S.ends a0 x)) (models.x86.word.w64 3))) (auto walk (stops) (cases a0)))\$" "$OUT/run.txt" || bad "the status fact of ends is not the word 3 by cases"

# no fact stated, with the reason; a function that is not one of a World, and one whose
# status is not one closed word, passed over
checks=$((checks+1)); grep -qx "no fact stated of $S.pairs: it matches on more than one argument" "$OUT/run.txt" || bad "no line says why pairs has no fact"
checks=$((checks+1)); [ "$(grep -c "no fact stated of $S.ends_two" "$OUT/run.txt")" = 0 ] || bad "a line says ends_two has no fact: a status that is not one closed word wants none"
checks=$((checks+1)); [ "$(grep -c -E '\(theorem (pairs_stops|ends_two_status|plain_)|claim\.(pairs_stops|ends_two_status|plain_)' "$OUT/run.txt")" = 0 ] || bad "a fact is stated of pairs, ends_two or plain"
checks=$((checks+1)); [ "$(grep -c '^no fact stated of ' "$OUT/run.txt")" = 1 ] || bad "the functions no fact is stated of are not one"

# stated and not proven: pending with its cause, the open goal shown, nothing accepted
for f in peek_stops after_peek_stops; do
  checks=$((checks+1)); grep -q "^fact: (theorem $f " "$OUT/run.txt" || bad "the fact $f is not stated"
  checks=$((checks+1)); grep -qx "PENDING $M.$f no_fact_made" "$OUT/run.txt" || bad "$f is not pending with the cause no_fact_made"
  checks=$((checks+1)); [ "$(grep -c "^K: ACCEPT $M.$f " "$OUT/run.txt")" = 0 ] || bad "K accepted $f"
done
checks=$((checks+1)); [ "$(grep -c 'NO FACT MADE, the build goes on$' "$OUT/run.txt")" = 2 ] || bad "the questions with no fact made are not two"
checks=$((checks+1)); grep -q '^    |- (= (Init.Prod.snd (sys_open List.nil ' "$OUT/run.txt" || bad "what stayed open of peek's fact is not shown"

# the author's own, by the hint; and nothing else left or refused
checks=$((checks+1)); view_only "$(grep "^K: ACCEPT $M.written_here " "$OUT/run.txt")" || bad "K did not accept the fact its author stated on the kernel's view alone"
checks=$((checks+1)); [ "$(grep -c 'filled by the walk$' "$OUT/run.txt")" = 9 ] || bad "the questions filled are not nine"
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal, an error or a tie left"; grep -E '^K: REFUSE|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); [ "$(grep -c '^PENDING ' "$OUT/run.txt")" = 2 ] || bad "the pending records are not two"

echo "   ($NAME: built in $b s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
