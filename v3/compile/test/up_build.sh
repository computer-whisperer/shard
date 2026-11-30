#!/usr/bin/env bash
# v3/compile/test/up_build.sh — `up`'s BUILD PROGRAM (v3/compile/up_build.shard): a project's
# own program that links the toolchain's view (v3/meta) and the walk (v3/compile/walk.shard),
# reads a claim — the ties of `up`'s four functions' code, each stated at a World with its
# proof `auto` (v3/compile/up_claim.shard) —, builds it as a module in memory, answers each
# `auto` with the proof state the walk filled the goal in, and has K decide.
# Held here: the claim alone loads with nothing refused and its four theorems pending — only
# the claim is in the tree, no proof of it; the program loads checked against the view and
# builds; run, each of the four questions is filled by the walk, K accepts each theorem on
# Lean's three axioms and on no parameter, and the module closes in a session with no failure.
# K's records are read from the program's own printing of what the view handed it: a build
# program is a project's, and its report is the level of verdict this project chose
# (docs/LAW.md §6 ruling 35).
#
# NATIVE ONLY, and not an entrypoint of v3/test.sh's glob (it is not a *_test.sh of
# v3/kernel/test/): the program is built by the native loader (`v3/build.sh SRC OUT --native`,
# a checked load of the view's implementation) and its run is minutes — the suite runs it
# under V3_NATIVE=1 as it does kernel/test/native_tie_test.sh, after `v3/build.sh --all`.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
NAME=up_build
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
C=v3/compile

# ---- (1) the claim alone: read, nothing refused, its four theorems pending
v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX" $C/up_claim.shard > "$OUT/claim.txt" 2>&1
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 4 .* errors 0$' "$OUT/claim.txt" || { bad "the claim alone is not 0 refused, 4 pending, 0 errors"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/claim.txt" | head -5 | cut -c1-300; }
for k in 0 1 2 3; do
  checks=$((checks+1)); grep -q "^PENDING compile.up_claim.up_at_tie$k auto_missing" "$OUT/claim.txt" || bad "up_at_tie$k is not pending in the claim alone"
done

# ---- (2) the program: loaded checked against the view, built natively
s=$(date +%s)
v3/build.sh $C/up_build.shard "$OUT/up_build_prog" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$OUT/up_build_prog" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- (3) the run: each question filled, K's record of each theorem, the module closed
s=$(date +%s)
"$OUT/up_build_prog" v3 "$EXPORT" "$INDEX" $C/up_claim.shard > "$OUT/run.txt" 2>&1; rc=$?
r=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the program's run failed (exit $rc)"; grep -v -E '^question|^  note|^K: ACCEPT' "$OUT/run.txt" | head -12 | cut -c1-400; }
for k in 0 1 2 3; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k is not filled by the walk"
  t=compile.up_claim.up_at_tie$k
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$OUT/run.txt" || bad "K did not accept $t"
  axs=$(grep "^K: ACCEPT $t " "$OUT/run.txt" | sed -E 's/.* axioms=([^ ]*) params=.*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^K: ACCEPT $t " "$OUT/run.txt" | grep -q ' params=$' || bad "$t rests on a parameter"
done
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal, an error or a question left"; grep -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -qx "the module is closed; failures of the session: 0" "$OUT/run.txt" || bad "the module did not close in a session with no failure"

echo "   ($NAME: built in $b s, run in $r s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
