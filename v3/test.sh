#!/usr/bin/env bash
# v3/test.sh — run every V3 test entrypoint on an engine; exit = the entrypoints that failed.
# The Rust bootstrap (`eval direct` reads each test's import closure and runs its main; the
# exit code is its failure count) is the default engine — V3_ENGINE=bootstrap.
# V3_ENGINE=native runs the same entrypoints on the native binaries: the shim v3/bin/eval
# answers `direct` with v3/bin/NAME when its stamp is current and fails loudly otherwise,
# never a silent fallback. The bootstrap reads and refuses nothing — no seal, no view's
# privacy — so the V3 loader is the gate for that, through parity (parity_test.sh) and, for
# K's tests, through k_clients_test.sh, which loads and runs them under the V3 loader.
#
# The entrypoints: every *_test.shard of kernel/test/, ast/test/, meta/test/ and k/test/, the
# client of the facilities' view (examples/prover/),
# every *_test.sh of kernel/test/ (the shell tests of all three directories), the compile
# system's under compile/test/, each tool's own under tools/NAME/test/ (the formatter's), and
# the search's under search/test/.
#
# The entrypoints are independent processes over read-only sources (each shell test keeps
# its scratch in directories of its own, under the system's temporary directory or as
# v3/NAME_XXXXXX), so they run V3_TEST_JOBS at a time (default 8). Each one's output is held
# and printed in the list's order with its seconds, so the log's order does not depend on
# the job count or on which started first. The entrypoints that take longest on the bootstrap
# START first (`first` below, by their seconds on CI's runner): the run is then as long as
# its longest entrypoint, where in the list's order one of an hour that started twenty
# minutes in ended last. The list is a hint — a name it lacks or one that is gone costs
# time and changes no result. V3_TEST_OUT=DIR keeps every entrypoint's output, exit status and seconds
# (DIR/NAME.out, .rc, .secs; DIR/engine, DIR/wall) for kernel/test/suite_tie.sh, which
# compares a bootstrap run and a native run entrypoint by entrypoint and prints the seconds
# of both — CI's suite_tie job over the v3 and native jobs' runs.
#
# Five entrypoints more under V3_NATIVE=1, after `v3/build.sh --all`, each on the loader's
# binary whatever the engine: the native toolchain's byte-tie gate
# (kernel/test/native_tie_test.sh), which needs every binary of the inventory present and
# current and fails otherwise, and four that build a program on the toolchain's view and run
# it: the compile step's three, each a project's own build program checked against the view
# (compile/test/claim_build.sh, stop_facts.sh, tie_shapes.sh), and the search's over its
# test theorems (search/test/findproof.sh). Those four are not of the pool: such a build is a load of the view's
# implementation checked — on the kept checks of the view when they stand (v3/build.sh, KEPT
# CHECKS), in minutes when they do not — at 4 GB, and the program's run after it holds from 1
# to 20 GB by the program — a minute or two where it replays the proofs kept for it, as long
# as its search where it is asked to find (claim_build.sh's header has them) —, so they
# run in a lane of their own beside it, one after the other (claim_build.sh starts
# V3_CLAIM_JOBS of its builds at a time).
# Without V3_NATIVE they are not run and the last line says so; CI's `native` job runs them
# beside this suite.
set -u
cd "$(dirname "$0")/.."
ENGINE=${V3_ENGINE:-bootstrap}
case $ENGINE in
  bootstrap) export EVAL=${EVAL:-./rust_bootstrap/target/release/eval};;
  native) [ -x v3/bin/eval ] || { echo "v3/test.sh: V3_ENGINE=native, but v3/bin/eval is missing (v3/build.sh --all)"; exit 1; }; export EVAL=v3/bin/eval;;
  *) echo "v3/test.sh: V3_ENGINE=$ENGINE; bootstrap (the default) or native"; exit 1;;
esac
# the Init index once (kernel/test/init_index.sh): the drivers below load
# Init on demand from the pinned export through it
read _ _ < <(v3/kernel/test/init_index.sh) || { echo "v3/test.sh: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
JOBS=${V3_TEST_JOBS:-8}
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
KEEP=${V3_TEST_OUT:-}
if [ -n "$KEEP" ]; then
  mkdir -p "$KEEP"; find "$KEEP" -maxdepth 1 -type f \( -name '*.out' -o -name '*.rc' -o -name '*.secs' -o -name engine -o -name wall \) -delete
  echo "$ENGINE" > "$KEEP/engine"
fi
s0=$(date +%s)
run_one() {   # ENTRYPOINT INDEX: its output, exit code and seconds under $OUT
  local t=$1 i=$2 s rc
  s=$(date +%s)
  case $t in
    *.shard) "$EVAL" direct "$t" > "$OUT/$i.out" 2>&1; rc=$? ;;
    *)       "$t" > "$OUT/$i.out" 2>&1; rc=$? ;;
  esac
  echo "$rc $(( $(date +%s) - s ))" > "$OUT/$i.rc"
}
export -f run_one
export OUT
tests=(v3/kernel/test/*_test.shard v3/ast/test/*_test.shard v3/meta/test/*_test.shard v3/kernel/k/test/*_test.shard v3/examples/prover/*_test.shard $(ls v3/kernel/test/*_test.sh | grep -v native_tie_test.sh) v3/compile/test/*_test.sh v3/tools/*/test/*_test.sh v3/search/test/*_test.sh)
[ "${V3_NATIVE:-0}" = 1 ] && tests+=(v3/kernel/test/native_tie_test.sh v3/compile/test/claim_build.sh v3/compile/test/stop_facts.sh v3/compile/test/tie_shapes.sh v3/search/test/findproof.sh)
heavy() { case $1 in v3/compile/test/claim_build.sh|v3/compile/test/stop_facts.sh|v3/compile/test/tie_shapes.sh|v3/search/test/findproof.sh) return 0;; esac; return 1; }   # a lane of their own, one at a time
first=(v3/meta/test/loader_pins_test.shard v3/compile/test/compile_file_test.sh v3/compile/test/compile_argsum_file_test.sh v3/compile/test/compile_calls_test.sh v3/compile/test/compile_up_test.sh v3/kernel/test/tactic_lib_test.sh v3/kernel/test/x86_trial_test.sh v3/compile/test/compile_argsum_test.sh)
starts() {   # the pool's lines "ENTRYPOINT INDEX": those of `first` in its order, then the others in the list's
  local i f
  for f in "${first[@]}"; do for i in "${!tests[@]}"; do [ "${tests[$i]}" != "$f" ] || printf '%s %s\n' "$f" "$i"; done; done
  for i in "${!tests[@]}"; do
    heavy "${tests[$i]}" && continue
    case " ${first[*]} " in *" ${tests[$i]} "*) continue;; esac
    printf '%s %s\n' "${tests[$i]}" "$i"
  done
}
( for i in "${!tests[@]}"; do if heavy "${tests[$i]}"; then run_one "${tests[$i]}" "$i"; fi; done ) &
starts | xargs -P "$JOBS" -L 1 bash -c 'run_one "$0" "$1"'
wait
total=0; failed=0
for i in "${!tests[@]}"; do
  t=${tests[$i]}; total=$((total+1))
  if [ -s "$OUT/$i.rc" ]; then read -r rc secs < "$OUT/$i.rc"; else rc=255; secs=0; fi
  case $t in
    *.shard) if [ "$rc" -ne 0 ]; then failed=$((failed+1)); echo "== $t: exit $rc (${secs} s)"; grep -v '^PASS' "$OUT/$i.out" | tail -20; fi ;;
    *)       cat "$OUT/$i.out"; if [ "$rc" -ne 0 ]; then failed=$((failed+1)); echo "== $t FAILED (${secs} s)"; fi ;;
  esac
  [ "$secs" -ge 30 ] && echo "   ($t: ${secs} s)"
  if [ -n "$KEEP" ]; then
    b=$(basename "$t"); b=${b%.*}
    [ ! -e "$KEEP/$b.out" ] || { echo "v3/test.sh: two entrypoints keep the name $b"; failed=$((failed+1)); }
    cp "$OUT/$i.out" "$KEEP/$b.out" 2>/dev/null || : > "$KEEP/$b.out"
    echo "$rc" > "$KEEP/$b.rc"; echo "$secs" > "$KEEP/$b.secs"
  fi
done
[ -z "$KEEP" ] || echo $(( $(date +%s) - s0 )) > "$KEEP/wall"
if [ "${V3_NATIVE:-0}" = 1 ]; then echo "v3 tests on the $ENGINE: $total entrypoints, $failed failed (the native tie, the compile step's build programs and the search's proofs among them)"
else echo "v3 tests on the $ENGINE: $total entrypoints, $failed failed; the native tie, the compile step's build programs and the search's proofs not run (V3_NATIVE=1 after v3/build.sh --all; CI's native job)"; fi
exit $failed
