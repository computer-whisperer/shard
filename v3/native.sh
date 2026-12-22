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
#   claim build, stop facts, tie shapes, found proofs
#                     compile/test/claim_build.sh, stop_facts.sh, tie_shapes.sh and
#                     search/test/findproof.sh, the four started together when the records
#                     stand
# and, those four ended:
#   find sweep        compile/test/claim_build.sh once more, asked to FIND (V3_CLAIM_WAY=find):
#                     every program's proofs searched for again and none kept — the claim
#                     build before it replays the proofs kept beside each claim (docs/LAW.md
#                     §6, 62) and so does not show that the walk still finds them. After it
#                     and not beside it: the two start their programs by the same bound of
#                     memory.
# A PASS ON RECORD (bin/ci_record.sh). In a CI job each of these asks first whether it has
# passed on these very files before, and steps aside where a record says so — its lines in
# the log are then the record's, which names the job that ran it:
#   the build and the emit tie   one pass, `toolchain`. Where it is on record and the toolchain
#                     that job built was kept for this commit's files, v3/bin is that
#                     toolchain: the build then finds every binary at its stamp and builds
#                     none, the records are found standing, and the tie is not run again (the
#                     text it compares was the build's own).
#   toolchain check, native tie   a pass each
#   suite             `suites`, the record the comparison of the two suites writes
#                     (kernel/test/suite_tie.sh, CI's suite_tie job): on record, no output is
#                     kept, and that job steps aside by the same record
#   claim build, stop facts, tie shapes, found proofs   one pass, `claims`
#   find sweep        a pass of its own, `finds`, under a stamp of its own: the toolchain's
#                     files and those of the compile step that decide what every walk finds.
#                     A push that changes a program, a library or a document runs none
# What passed here is written when all have ended — a step's pass is a fact whatever
# another's result —, and a toolchain built and tied here is kept for the next pipeline.
# Outside a CI job nothing is asked and nothing written: every step runs.
#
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
# build and a run of one process, waiting its turn for memory —, and where the find sweep
# runs, as that sweep after them; so the records, the compile step's three, the search's
# proofs and the find sweep run at the ordinary priority and the four others under `nice`:
# where two share a processor, theirs goes first.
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
# The record (A PASS ON RECORD): asked and written in a CI job alone.
REC=bin/ci_record.sh
ci=0; [ -n "${CI_JOB_ID:-}" ] && [ -x "$REC" ] && ci=1
# on_record PASS: 0 when PASS passed on these files before; the record's line under $OUT/rec.PASS
on_record() { [ "$ci" = 1 ] && "$REC" --stands "$1" > "$OUT/rec.$1" 2>&1; }
# aside KEY PASS: the step KEY is not run — its output is the record's line, its status 0
aside() {
  { cat "$OUT/rec.$2"; echo "ON RECORD: $1 passed on these files in the job named above and is not run again (bin/ci_record.sh)"; } > "$OUT/$1.out"
  echo "0 0" > "$OUT/$1.rc"; : > "$OUT/$1.aside"
  echo "== at $(now) s: $1 is on record, not run"
}
# ran_ok KEY: the step ran here and passed
ran_ok() { local rc; [ ! -e "$OUT/$1.aside" ] && [ -s "$OUT/$1.rc" ] && read -r rc _ < "$OUT/$1.rc" && [ "$rc" = 0 ]; }

# ---- the toolchain an earlier pipeline built and tied on these files, where one was kept
kept=0
if [ "$ci" = 1 ]; then
  if "$REC" --toolchain use > "$OUT/rec.toolchain" 2>&1; then kept=1; fi
  cat "$OUT/rec.toolchain"
fi

# ---- the build, and beside it the records once the loader's binary stands
( until loader_stands || [ -e "$OUT/build.rc" ]; do sleep 5; done
  if loader_stands; then run records v3/build.sh --keep
  else echo "the loader's binary does not stand: no record is made" > "$OUT/records.out"; echo "1 0" > "$OUT/records.rc"; fi ) &
if [ "$kept" = 1 ]; then echo "== v3/native.sh: the kept toolchain held to its stamps (v3/build.sh --all --bootstrap builds what is not at its stamp)"
else echo "== v3/native.sh: the build (v3/build.sh --all --bootstrap)"; fi
v3/build.sh --all --bootstrap; rc=$?
echo "$rc $(now)" > "$OUT/build.rc"
echo "== at $(now) s: the build ended, exit $rc"
if [ "$rc" != 0 ]; then
  wait
  echo "v3/native.sh: the build failed: no gate is run"
  exit 1
fi

# ---- the gates, side by side; one that is on record for these files is not run
if [ "$kept" = 1 ]; then aside emit_tie toolchain
else run emit_tie        nice -n 10 env V3_BUILD_JOBS="${V3_TIE_JOBS:-8}" v3/build.sh --tie & fi
if on_record toolchain_check; then aside toolchain_check toolchain_check
else run toolchain_check nice -n 10 v3/kernel/test/toolchain_check.sh & fi
if on_record native_tie; then aside native_tie native_tie
else run native_tie      nice -n 10 v3/kernel/test/native_tie_test.sh & fi
if on_record suites; then aside suite suites
else run suite           nice -n 10 env V3_ENGINE=native V3_TEST_OUT=v3/bin/suite/native bash v3/test.sh & fi
( until [ -s "$OUT/records.rc" ]; do sleep 5; done
  if on_record claims; then aside claim_build claims; aside stop_facts claims; aside tie_shapes claims; aside findproof claims
  else
    run claim_build v3/compile/test/claim_build.sh &
    run stop_facts  v3/compile/test/stop_facts.sh &
    run tie_shapes  v3/compile/test/tie_shapes.sh &
    run findproof   v3/search/test/findproof.sh &
    wait
  fi
  if on_record finds; then aside find_sweep finds
  else run find_sweep env V3_CLAIM_WAY=find v3/compile/test/claim_build.sh; fi ) &
wait

steps=(records emit_tie toolchain_check native_tie suite claim_build stop_facts tie_shapes findproof find_sweep)
failed=0; aside=0
for k in "${steps[@]}"; do
  if [ -s "$OUT/$k.rc" ]; then read -r rc secs < "$OUT/$k.rc"; else rc=255; secs=0; fi
  echo "== $k: exit $rc, $secs s"
  cat "$OUT/$k.out" 2>/dev/null
  [ "$rc" = 0 ] || failed=$((failed+1))
  [ -e "$OUT/$k.aside" ] && aside=$((aside+1))
done

# ---- what passed here, written (A PASS ON RECORD). The build's and the tie's first, and the
# toolchain kept where that line was written; a record that is refused — a pass read a file
# its stamp leaves out — fails the job: the list in bin/ci_record.sh is then wrong
if [ "$ci" = 1 ]; then
  if [ "$kept" = 0 ] && ran_ok emit_tie; then
    if "$REC" --passed toolchain; then "$REC" --toolchain keep
    else echo "v3/native.sh: the record of the build and its tie was refused"; failed=$((failed+1)); fi
  fi
  passes=()
  ran_ok toolchain_check && passes+=(toolchain_check)
  ran_ok native_tie && passes+=(native_tie)
  ran_ok claim_build && ran_ok stop_facts && ran_ok tie_shapes && ran_ok findproof && passes+=(claims)
  ran_ok find_sweep && passes+=(finds)
  if [ ${#passes[@]} -gt 0 ]; then
    "$REC" --passed "${passes[@]}" || { echo "v3/native.sh: a record was refused"; failed=$((failed+1)); }
  fi
fi
echo "v3/native.sh: the build and ${#steps[@]} steps, $failed failed, $aside on record and not run, in $(now) s"
exit $failed
