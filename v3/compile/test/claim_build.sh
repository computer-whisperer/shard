#!/usr/bin/env bash
# v3/compile/test/claim_build.sh [PROGRAM…] — the BUILD PROGRAMS of the example programs whose
# ties are claimed, not written: `greet`, `say`, `up`, and `twice` and `echo`, whose code and
# claim a producer wrote (v3/compile/PRODUCER.md) (v3/compile/NAME_build.shard). Each is a
# project's own program: it links the toolchain's view (v3/meta) and the library that builds a
# claim (v3/compile/claim_build.shard, over the walk, v3/compile/walk.shard), hands it the
# program's kit, and builds, as modules in memory in one session, the claim — the tie of each
# function's code, stated at a World with its proof `auto` (v3/compile/NAME_claim.shard), each
# `auto` answered with the proof state the walk filled the goal in — and then the file's
# theorem (v3/compile/x86/NAME_run.shard), which rests on that claim; K decides each.
# Held here, of each program: the claim alone loads with nothing refused and its theorems
# pending — only the claim is in the tree, no proof of it —, and the file's theorem alone does
# not load: it cites a pending theorem; the build program loads checked against the view and
# builds; run, each question is filled by the walk, K accepts each of the claim's theorems and
# each theorem of the file's module — that the file ends as the program says among them — on
# Lean's three axioms and on no parameter, and each module closes in a session with no failure.
# K's records are read from the program's own printing of what the view handed it: a build
# program is a project's, and its report is the level of verdict these projects chose
# (docs/LAW.md §6 ruling 35). So these programs' proofs are checked here, on the native engine
# alone; the libraries they rest on are checked on both by kernel/test/compile_NAME_test.sh.
# `twice` and `echo` have no file yet: of them the claim is held, pending alone and proven in
# the run; their meanings' lemmas are kernel/test/compile_produced_test.sh's.
#
# With no argument the five are checked side by side. NATIVE ONLY, and not an entrypoint of
# v3/test.sh's glob (it is not a *_test.sh of v3/kernel/test/): each program is built by the
# native loader (`v3/build.sh SRC OUT --native`, a checked load of the view's implementation:
# minutes; its run is a minute or two) — after `v3/build.sh --all`.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
ME=v3/compile/test/claim_build.sh
if [ $# != 1 ]; then
  # each program by a run of this script, side by side; their lines in the order given
  [ $# = 0 ] && set -- greet say up twice echo
  mkdir -p v3/.cache
  ALL=$(mktemp -d "v3/.cache/claim_build.XXXXXX")
  trap 'rm -rf "$ALL"' EXIT
  for p in "$@"; do "$ME" "$p" > "$ALL/$p.txt" 2>&1 & done
  wait
  total=0; failed=0
  for p in "$@"; do
    cat "$ALL/$p.txt"
    line=$(grep -E "^${p}_build: [0-9]+ checks, [0-9]+ failed$" "$ALL/$p.txt" | tail -1)
    if [ -z "$line" ]; then echo "claim_build: no summary of $p"; failed=$((failed+1)); continue; fi
    total=$((total + $(echo "$line" | sed -E 's/.*: ([0-9]+) checks.*/\1/')))
    failed=$((failed + $(echo "$line" | sed -E 's/.* ([0-9]+) failed$/\1/')))
  done
  echo "claim_build: $total checks, $failed failed"
  exit $failed
fi

P=$1
case $P in
  greet) CLAIMS="greet_at_tie"; RUN="greet_prog_tie greet_code_is greet_code_realizes greet_answer greet_file_ends greet_file_writes"; ENDS='greet_file_(ends|writes)';;
  say)   CLAIMS="say_at_tie0 say_at_tie1 say_at_tie2 say_at_tie3"; RUN="say_prog_tie say_code_is say_code_realizes say_answer say_file_ends say_file_says"; ENDS='say_file_(ends|says)';;
  up)    CLAIMS="up_at_tie0 up_at_tie1 up_at_tie2 up_at_tie3"; RUN="up_prog_tie up_code_is up_code_realizes up_answer up_file_ends up_file_says"; ENDS='up_file_(ends|says)';;
  twice) CLAIMS="twice_at_tie0 twice_at_tie1 twice_at_tie2 twice_at_tie3"; RUN=""; ENDS="";;
  echo)  CLAIMS="echo_at_tie0 echo_at_tie1 echo_at_tie2 echo_at_tie3 echo_at_tie4 echo_at_tie5 echo_at_tie6"; RUN=""; ENDS="";;
  *) echo "$ME: no program $P (greet, say, up, twice, echo)"; exit 1;;
esac
NAME=${P}_build
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
C=v3/compile
n=$(echo $CLAIMS | wc -w)

# ---- (1) the claim alone: read, nothing refused, its theorems pending
v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX" $C/${P}_claim.shard > "$OUT/claim.txt" 2>&1
checks=$((checks+1)); grep -q "^LOAD: .* refused 0  pending $n .* errors 0\$" "$OUT/claim.txt" || { bad "the claim alone is not 0 refused, $n pending, 0 errors"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/claim.txt" | head -5 | cut -c1-300; }
for t in $CLAIMS; do
  checks=$((checks+1)); grep -q "^PENDING compile.${P}_claim.$t auto_missing" "$OUT/claim.txt" || bad "$t is not pending in the claim alone"
done
# the file's theorem alone: it cites the claim's pending theorems, so no plain load accepts it
FILES=($C/${P}_claim.shard); MODS=(compile.${P}_claim)
if [ -n "$RUN" ]; then
  FILES+=($C/x86/${P}_run.shard); MODS+=(compile.x86.${P}_run)
  v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX" $C/x86/${P}_run.shard > "$OUT/run_alone.txt" 2>&1; rc=$?
  checks=$((checks+1)); { [ "$rc" != 0 ] && grep -q 'pending_obligation' "$OUT/run_alone.txt"; } || { bad "the file's theorem alone is not stopped at a pending theorem of the claim (exit $rc)"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/run_alone.txt" | head -5 | cut -c1-300; }
  checks=$((checks+1)); [ "$(grep -c -E "^ACCEPT compile\.x86\.${P}_run\.$ENDS " "$OUT/run_alone.txt")" = 0 ] || bad "a plain load accepts the file's theorem"
fi

# ---- (2) the program: loaded checked against the view, built natively. The build keeps its
# text under the binary's name (v3/bin/emit/), so each program's binary has a name of its own
PROG="$OUT/${NAME}_prog"
s=$(date +%s)
v3/build.sh $C/$NAME.shard "$PROG" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$PROG" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- (3) the run: each question filled, K's record of each theorem, each module closed
ok() { # NAME: accepted, on Lean's axioms alone, on no parameter
  local t=$1 axs other
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$OUT/run.txt" || bad "K did not accept $t"
  axs=$(grep "^K: ACCEPT $t " "$OUT/run.txt" | sed -E 's/.* axioms=([^ ]*) params=.*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^K: ACCEPT $t " "$OUT/run.txt" | grep -q ' params=$' || bad "$t rests on a parameter"
}
s=$(date +%s)
"$PROG" v3 "$EXPORT" "$INDEX" "${FILES[@]}" > "$OUT/run.txt" 2>&1; rc=$?
r=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the program's run failed (exit $rc)"; grep -v -E '^question|^  note|^K: ACCEPT' "$OUT/run.txt" | head -12 | cut -c1-400; }
k=0
for t in $CLAIMS; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k is not filled by the walk"
  ok compile.${P}_claim.$t
  k=$((k+1))
done
for t in $RUN; do ok compile.x86.${P}_run.$t; done
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal, an error or a question left"; grep -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN' "$OUT/run.txt" | head -5 | cut -c1-300; }
for m in "${MODS[@]}"; do
  checks=$((checks+1)); grep -qx "module $m: closed; failures of the session: 0" "$OUT/run.txt" || bad "the module $m did not close in a session with no failure"
done

echo "   ($NAME: built in $b s, run in $r s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
