#!/usr/bin/env bash
# v3/native.sh — CI's `native` job once the Rust evaluator, the export and the Init index stand:
# the toolchain built on the bootstrap, then every gate that stands on its binaries, side by
# side.
#
#   the build         v3/build.sh --all --bootstrap, its lines as they come. Every gate waits
#                     for it, and a build that failed ends the script with no gate run.
#   records           v3/build.sh --keep, started as soon as the loader's binary stands, while
#                     the build is at its other roots: the checks of the toolchain's two views
#                     made once and kept (v3/build.sh, KEPT CHECKS), so that no build program
#                     of the compile step checks the toolchain again.
# and, the build ended, at the same time:
#   emit tie          v3/build.sh --tie
#   toolchain check   kernel/test/toolchain_check.sh
#   native tie        kernel/test/native_tie_test.sh
#   suite             v3/test.sh on the binaries (V3_ENGINE=native), its outputs kept under
#                     v3/bin/suite/native for kernel/test/suite_tie.sh
#   claim build, stop facts, tie shapes
#                     compile/test/claim_build.sh, stop_facts.sh, tie_shapes.sh, the three
#                     started together when the records stand
# No step reads what another writes. Each keeps its scratch in directories of its own (the
# system's temporary directory, v3/NAME_XXXXXX, v3/.cache/, v3/bin/emit/NAME), the emit tie
# writes its second text to scratch, and the native tie's look at the authored tree sees none
# of those places.
#
# THE LOG. A step's output is held and printed when all have ended, in the order above, under
# a line with its exit status and its seconds; one line is printed at once when a step ends.
# Every step runs to its end whatever another's result. Exit = the steps that failed.
#
# HOW MANY AT A TIME. Each step takes its count from the environment: the build V3_BUILD_JOBS
# and V3_CC_JOBS, the toolchain check V3_CHECK_JOBS, the suite V3_TEST_JOBS, the native tie
# and, here, the emit tie V3_TIE_JOBS, the compile step's programs V3_CLAIM_JOBS. CI holds
# the job to a count of processors, and the limit is on all its processes together: asked for
# more, every process of the job is stopped for a part of each moment, whatever its priority
# — `nice` orders the processes that share a processor and exempts none from the limit. So
# the counts of the four steps that start together add up to the job's processors
# (.gitlab-ci.yml gives them); the compile step's programs come on top, as many at a time as
# the memory their runs hold allows (compile/test/claim_build.sh, V3_CLAIM_GB).
# The job is as long as the records and then the compile step's build programs — each a
# build and a run of one process, waiting its turn for memory —, so the records and the
# compile step's three run at the ordinary priority and the four others under `nice`: where
# two share a processor, theirs goes first.
# Sized for the runner, not for a desk: with the runner's counts the toolchain check holds
# 3 GB a root, fourteen roots at a time, beside the compile step's programs, which start
# within seven tenths of the memory free and at most 280 GB.
set -u
cd "$(dirname "$0")/.."
OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
s0=$(date +%s)
now() { echo $(( $(date +%s) - s0 )); }
loader_stands() {
  local st; st=$(v3/build.sh --stamp load)
  [ -x v3/bin/load ] && [ -n "$st" ] && [ "$(cat v3/bin/load.stamp 2>/dev/null)" = "$st" ]
}
# run KEY CMD…: the step's output held under $OUT/KEY.out, its exit status and seconds under
# $OUT/KEY.rc, and a line now that it has ended
run() {
  local k=$1 s rc; shift
  s=$(date +%s); "$@" > "$OUT/$k.out" 2>&1; rc=$?
  echo "$rc $(( $(date +%s) - s ))" > "$OUT/$k.rc"
  echo "== at $(now) s: $k ended, exit $rc, $(( $(date +%s) - s )) s"
}

# ---- the build, and beside it the records once the loader's binary stands
( until loader_stands || [ -e "$OUT/build.rc" ]; do sleep 5; done
  if loader_stands; then run records v3/build.sh --keep
  else echo "the loader's binary does not stand: no record is made" > "$OUT/records.out"; echo "1 0" > "$OUT/records.rc"; fi ) &
echo "== v3/native.sh: the build (v3/build.sh --all --bootstrap)"
v3/build.sh --all --bootstrap; rc=$?
echo "$rc $(now)" > "$OUT/build.rc"
echo "== at $(now) s: the build ended, exit $rc"
if [ "$rc" != 0 ]; then
  wait
  echo "v3/native.sh: the build failed: no gate is run"
  exit 1
fi

# ---- the gates, side by side
run emit_tie        nice -n 10 env V3_BUILD_JOBS="${V3_TIE_JOBS:-8}" v3/build.sh --tie &
run toolchain_check nice -n 10 v3/kernel/test/toolchain_check.sh &
run native_tie      nice -n 10 v3/kernel/test/native_tie_test.sh &
run suite           nice -n 10 env V3_ENGINE=native V3_TEST_OUT=v3/bin/suite/native bash v3/test.sh &
( until [ -s "$OUT/records.rc" ]; do sleep 5; done
  run claim_build v3/compile/test/claim_build.sh &
  run stop_facts  v3/compile/test/stop_facts.sh &
  run tie_shapes  v3/compile/test/tie_shapes.sh &
  wait ) &
wait

steps=(records emit_tie toolchain_check native_tie suite claim_build stop_facts tie_shapes)
failed=0
for k in "${steps[@]}"; do
  if [ -s "$OUT/$k.rc" ]; then read -r rc secs < "$OUT/$k.rc"; else rc=255; secs=0; fi
  echo "== $k: exit $rc, $secs s"
  cat "$OUT/$k.out" 2>/dev/null
  [ "$rc" = 0 ] || failed=$((failed+1))
done
echo "v3/native.sh: the build and ${#steps[@]} steps, $failed failed, in $(now) s"
exit $failed
