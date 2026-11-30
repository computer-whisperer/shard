#!/usr/bin/env bash
# v3/compile/test/up_build.sh — `up`'s BUILD PROGRAM (v3/compile/up_build.shard): a project's
# own program that links the toolchain's view (v3/meta) and the walk (v3/compile/walk.shard)
# and builds, as modules in memory in one session, a claim — the ties of `up`'s four functions'
# code, each stated at a World with its proof `auto` (v3/compile/up_claim.shard), each `auto`
# answered with the proof state the walk filled the goal in — and then the file's theorem
# (v3/compile/x86/up_run.shard), which rests on that claim; K decides each.
# Held here: the claim alone loads with nothing refused and its four theorems pending — only
# the claim is in the tree, no proof of it —, and the file's theorem alone does not load: it
# cites a pending theorem; the program loads checked against the view and builds; run, each
# of the four questions is filled by the walk, K accepts each of the claim's theorems and
# each theorem of the file's module — that the file ends as `up` says among them
# (`up_file_ends`, `up_file_says`) — on Lean's three axioms and on no parameter, and both
# modules close in a session with no failure.
# K's records are read from the program's own printing of what the view handed it: a build
# program is a project's, and its report is the level of verdict this project chose
# (docs/LAW.md §6 ruling 35). So `up`'s proofs are checked here, on the native engine alone;
# the libraries they rest on are checked on both by kernel/test/compile_up_test.sh.
#
# NATIVE ONLY, and not an entrypoint of v3/test.sh's glob (it is not a *_test.sh of
# v3/kernel/test/): the program is built by the native loader (`v3/build.sh SRC OUT --native`,
# a checked load of the view's implementation: minutes; its run is a minute or two) — the
# suite runs it under V3_NATIVE=1 as it does kernel/test/native_tie_test.sh, after
# `v3/build.sh --all`.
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
# the file's theorem alone: it cites the claim's pending theorems, so no plain load accepts it
v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX" $C/x86/up_run.shard > "$OUT/run_alone.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" != 0 ] && grep -q 'pending_obligation' "$OUT/run_alone.txt"; } || { bad "the file's theorem alone is not stopped at a pending theorem of the claim (exit $rc)"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/run_alone.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); [ "$(grep -c -E '^ACCEPT compile\.x86\.up_run\.up_file_(ends|says) ' "$OUT/run_alone.txt")" = 0 ] || bad "a plain load accepts the file's theorem"

# ---- (2) the program: loaded checked against the view, built natively
s=$(date +%s)
v3/build.sh $C/up_build.shard "$OUT/up_build_prog" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$OUT/up_build_prog" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- (3) the run: each question filled, K's record of each theorem, the two modules closed
ok() { # NAME: accepted, on Lean's axioms alone, on no parameter
  local t=$1 axs other
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$OUT/run.txt" || bad "K did not accept $t"
  axs=$(grep "^K: ACCEPT $t " "$OUT/run.txt" | sed -E 's/.* axioms=([^ ]*) params=.*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^K: ACCEPT $t " "$OUT/run.txt" | grep -q ' params=$' || bad "$t rests on a parameter"
}
s=$(date +%s)
"$OUT/up_build_prog" v3 "$EXPORT" "$INDEX" $C/up_claim.shard $C/x86/up_run.shard > "$OUT/run.txt" 2>&1; rc=$?
r=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the program's run failed (exit $rc)"; grep -v -E '^question|^  note|^K: ACCEPT' "$OUT/run.txt" | head -12 | cut -c1-400; }
for k in 0 1 2 3; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k is not filled by the walk"
  ok compile.up_claim.up_at_tie$k
done
for t in up_prog_tie up_code_is up_code_realizes up_answer up_file_ends up_file_says; do ok compile.x86.up_run.$t; done
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal, an error or a question left"; grep -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt" | head -5 | cut -c1-300; }
for m in compile.up_claim compile.x86.up_run; do
  checks=$((checks+1)); grep -qx "module $m: closed; failures of the session: 0" "$OUT/run.txt" || bad "the module $m did not close in a session with no failure"
done

echo "   ($NAME: built in $b s, run in $r s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
