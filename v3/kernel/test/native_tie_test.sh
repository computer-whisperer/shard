#!/usr/bin/env bash
# v3/kernel/test/native_tie_test.sh — the byte-tie gate of the native toolchain: a fixed
# set of the suite's workloads run under both engines — the Rust bootstrap (`eval direct`)
# and the binaries v3/build.sh built (meta/lower.shard, meta/cgen.shard) —
# and compared on four things: stdout, stderr, the exit status and every artifact written
# (a sidecar, the back end's C text, an index), byte for byte. Both runs use the same scratch
# paths (the first engine's artifacts are set aside before the second runs), so a path
# printed is the same text in both logs. A divergence is a miscompile or a semantic gap
# between the bootstrap and the back end and fails the gate: the binary is never patched —
# the back end is fixed and the build rerun.
#
# THE NORMALIZATION, in full: none. No workload below prints a time or a size; a
# scratch root is the same path for both engines. A verdict, an assumption closure, a
# fingerprint, a record are never normalized.
#
# THE WORKLOADS: (0) the gate's own test — an altered verdict, a missing binary, each
# detected, and the suite comparison's (suite_tie.sh) likewise; (1) every binary of the
# inventory present with a current stamp (a missing or stale binary fails: never a silent
# fallback to the bootstrap), and the shim v3/bin/eval present, running a current binary as
# the bootstrap does and failing loudly on a missing binary and a stale stamp; (2) the discriminating
# cases v3/pins/emit/* built fresh and tied, the refused_* cases refused with their first
# line's message, an ordinary case (at its root, no kernel/ directory) tied against the V3
# driver's run, a toolchain case against the bootstrap's own; (2b) calc's main, a program over
# Init's types, built and tied to the driver's run over the differential's inputs; (2c)
# the back end's own text — the loader's emit of one closure under both engines, every file
# of it byte for byte; (3) the loader over pins' cases (a clean load, a refusal, a read error, a
# view), a dump, an example, a program run under ev with and without fuel; (4) prove
# regenerating two examples' sidecars and a measure run; (5) t0 over the export's first 3,000
# lines with -v -a -p, the usage line, the wrong-pin fixture; (6) initindex building and
# verifying an index over the same lines; (7) the tree's authored files byte-identical before
# and after. Exit = the checks that failed. Run after `v3/build.sh --all`; v3/test.sh runs it
# under V3_NATIVE=1.
# A test program of the inventory is no workload here (the shim's check runs one): each is an
# entrypoint of the suite, and the suite's two runs are compared entrypoint by entrypoint
# (suite_tie.sh; CI's suite_tie job).
#
# The workloads of (2) to (6) are independent of each other and run V3_TIE_JOBS at a time
# (default 8), each under both engines in turn; the log's order is fixed (below, THE WORKLOADS).
cd "$(dirname "$0")/../../.."
# the bootstrap side, never the shim: v3/test.sh exports EVAL=v3/bin/eval under V3_ENGINE=native
BOOT=${RUST_EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "native_tie_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"
DIR=${V3_EXPORT_DIR:-.shard-cache/v3-export}
OUT=$(mktemp -d)
SCRATCH=$(mktemp -d -p v3 native_tie_XXXXXX)
trap 'rm -rf "$OUT" "$SCRATCH"' EXIT
fail=0; checks=0; s0=$(date +%s)
bad() { echo "native_tie_test: $*"; fail=$((fail+1)); }
# the authored tree: every tracked file under v3 unmodified, and no new file under the authored
# directories (the suite's other entrypoints keep their scratch roots directly under v3/)
tree_state() { { git status --porcelain --untracked-files=no -- v3; git status --porcelain --untracked-files=all -- v3/kernel v3/ast v3/meta v3/pins v3/examples v3/std v3/tools v3/models; } 2>/dev/null | grep -v "native_tie_" | sort -u; }
before=$(tree_state)

# ---- the comparison: two result directories (out, err, rc, artifacts/…) byte for byte
compare() {   # LABEL DIR_A DIR_B -> 0 identical
  local l=$1 a=$2 b=$3 d
  for f in rc out err; do [ -f "$a/$f" ] && [ -f "$b/$f" ] || { echo "   $l: no $f on one side"; return 1; }; done
  [ "$(cat "$a/rc")" = "$(cat "$b/rc")" ] || { echo "   $l: exit $(cat "$a/rc") against $(cat "$b/rc")"; return 1; }
  cmp -s "$a/out" "$b/out" || { echo "   $l: stdout differs"; diff "$a/out" "$b/out" | head -4 | cut -c1-200; return 1; }
  cmp -s "$a/err" "$b/err" || { echo "   $l: stderr differs"; diff "$a/err" "$b/err" | head -4 | cut -c1-200; return 1; }
  if [ -d "$a/artifacts" ] || [ -d "$b/artifacts" ]; then
    d=$(diff -r "$a/artifacts" "$b/artifacts" 2>&1 | head -3) || true
    [ -z "$d" ] || { echo "   $l: artifacts differ"; echo "$d" | cut -c1-200; return 1; }
  fi
  return 0
}
# set_aside DIR: the artifact ARTIFACT names moved under DIR/artifacts and its place left as the
# run found it (a directory artifact, the emit's, recreated empty for the next engine)
set_aside() {
  [ -n "${ARTIFACT:-}" ] || return 0
  mkdir -p "$1/artifacts"; cp -r "$ARTIFACT" "$1/artifacts/" 2>/dev/null
  if [ -d "$ARTIFACT" ]; then rm -rf "$ARTIFACT"; mkdir -p "$ARTIFACT"; else rm -f "$ARTIFACT"; fi
}
# run_into DIR CMD…: the command's streams and status under DIR
run_into() { local d=$1; shift; mkdir -p "$d"; "$@" > "$d/out" 2> "$d/err"; echo $? > "$d/rc"; }
# tie LABEL NAME ARGS…: the inventory's source of NAME (v3/build.sh --list) under the bootstrap
# and v3/bin/NAME over ARGS, compared; a verdict line required on both sides when VERDICT is set
tie() {
  local l=$1 n=$2 bin src ta tb; shift 2
  bin=v3/bin/$n
  src=$(v3/build.sh --list | awk -v n="$n" '$1 == n { print $2 }')
  checks=$((checks+1))
  [ -n "$src" ] || { bad "$l: $n is not a root of the build's inventory (v3/build.sh --list)"; return; }
  ta=$(date +%s); run_into "$OUT/$l/a" "$BOOT" direct "$src" "$@"; ta=$(( $(date +%s) - ta ))
  set_aside "$OUT/$l/a"
  [ -x "$bin" ] || { bad "$l: $bin is missing (v3/build.sh --all)"; return; }
  tb=$(date +%s); run_into "$OUT/$l/b" "$bin" "$@"; tb=$(( $(date +%s) - tb ))
  set_aside "$OUT/$l/b"
  if [ -n "${VERDICT:-}" ]; then
    for side in a b; do grep -q "$VERDICT" "$OUT/$l/$side/out" || { bad "$l: no verdict line ($VERDICT) on side $side"; return; }; done
  fi
  # the seconds of both sides, per driver, from every run of the gate
  compare "$l" "$OUT/$l/a" "$OUT/$l/b" && echo "   tie $l: exit $(cat "$OUT/$l/b/rc"), $(wc -l < "$OUT/$l/b/out") lines (bootstrap $ta s, native $tb s)" || bad "$l differs"
}

# ---- THE WORKLOADS, V3_TIE_JOBS at a time (default 8). Each is a unit: a function run in a
# subshell of its own, its lines and its counts kept under $OUT/units. A unit shares nothing
# another writes — its result directories are named by its label, its scratch paths are its
# own — and inside a unit the two engines still run one after the other on the same paths.
# The lines are printed below in one fixed order, whatever the job count and whichever unit
# ended first; a unit that left no count is a failed check.
JOBS=${V3_TIE_JOBS:-8}
mkdir -p "$OUT/units"
unit() {   # KEY CMD…: CMD started as a unit, once fewer than JOBS are running
  local k=$1; shift
  while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do wait -n; done
  ( checks=0; fail=0; "$@" > "$OUT/units/$k.out" 2>&1; echo "$checks $fail" > "$OUT/units/$k.cnt" ) &
}
collect() {   # KEY…: the units' lines in this order, their counts added to the gate's
  local k c f
  for k in "$@"; do
    cat "$OUT/units/$k.out" 2>/dev/null
    if [ -s "$OUT/units/$k.cnt" ] && read -r c f < "$OUT/units/$k.cnt"; then checks=$((checks+c)); fail=$((fail+f))
    else checks=$((checks+1)); bad "the workload $k did not end"; fi
  done
}

# ---- (0) the gate's own test (t0_gate_test.sh's shape): the compare must detect an altered
# verdict and a binary that is not there
mkdir -p "$OUT/self/a" "$OUT/self/b"
printf 'T0: accepted 1  rejected 0\n' > "$OUT/self/a/out"; : > "$OUT/self/a/err"; echo 0 > "$OUT/self/a/rc"; cp "$OUT/self/a/"* "$OUT/self/b/"
checks=$((checks+1)); compare self-identical "$OUT/self/a" "$OUT/self/b" > /dev/null || bad "the gate rejects identical results"
printf 'T0: accepted 1  rejected 1\n' > "$OUT/self/b/out"
checks=$((checks+1)); compare self-altered "$OUT/self/a" "$OUT/self/b" > /dev/null && bad "the gate accepts an altered verdict"
cp "$OUT/self/a/out" "$OUT/self/b/out"; echo 1 > "$OUT/self/b/rc"
checks=$((checks+1)); compare self-exit "$OUT/self/a" "$OUT/self/b" > /dev/null && bad "the gate accepts a differing exit status"
mkdir -p "$OUT/self/a/artifacts" "$OUT/self/b/artifacts"; echo x > "$OUT/self/a/artifacts/f"; echo y > "$OUT/self/b/artifacts/f"; echo 0 > "$OUT/self/b/rc"
checks=$((checks+1)); compare self-artifact "$OUT/self/a" "$OUT/self/b" > /dev/null && bad "the gate accepts a differing artifact"
checks=$((checks+1)); f0=$fail; ( fail=0; tie self-missing no_such_binary_for_the_tie > /dev/null 2>&1; exit $fail ) && bad "a missing binary passes the tie"
# the units' own: a check failed inside a unit reaches the gate's count, and a unit that ends
# without leaving its count is a failed check
checks=$((checks+1)); ( fail=0; unit self_bad bad "a failed check"; unit self_dead exit 3; wait; collect self_bad self_dead > /dev/null; [ "$fail" = 2 ] ) || bad "a workload that failed or did not end passes the gate"
echo "native_tie_test: the gate detects an altered verdict, a differing exit, a differing artifact, a missing binary, a workload that failed and one that did not end"
# the suite comparison's own test: two kept runs identical up to a count of seconds pass; a verdict
# altered, an exit altered and an entrypoint missing on one side each fail
mkdir -p "$OUT/sa" "$OUT/sb"
printf 'x_test: 3 checks, 0 failed, in 12 s\n' > "$OUT/sa/x_test.out"; echo 0 > "$OUT/sa/x_test.rc"; echo 12 > "$OUT/sa/x_test.secs"; echo bootstrap > "$OUT/sa/engine"; echo 12 > "$OUT/sa/wall"
printf 'x_test: 3 checks, 0 failed, in 4 s\n' > "$OUT/sb/x_test.out"; echo 0 > "$OUT/sb/x_test.rc"; echo 4 > "$OUT/sb/x_test.secs"; echo native > "$OUT/sb/engine"; echo 4 > "$OUT/sb/wall"
checks=$((checks+1)); v3/kernel/test/suite_tie.sh "$OUT/sa" "$OUT/sb" > /dev/null || bad "suite_tie.sh rejects two runs identical up to their seconds"
printf 'x_test: 3 checks, 1 failed, in 4 s\n' > "$OUT/sb/x_test.out"
checks=$((checks+1)); v3/kernel/test/suite_tie.sh "$OUT/sa" "$OUT/sb" > /dev/null && bad "suite_tie.sh accepts an altered verdict"
cp "$OUT/sa/x_test.out" "$OUT/sb/x_test.out"; echo 1 > "$OUT/sb/x_test.rc"
checks=$((checks+1)); v3/kernel/test/suite_tie.sh "$OUT/sa" "$OUT/sb" > /dev/null && bad "suite_tie.sh accepts a differing exit status"
echo 0 > "$OUT/sb/x_test.rc"; cp "$OUT/sa/x_test.out" "$OUT/sa/y_test.out"; cp "$OUT/sa/x_test.rc" "$OUT/sa/y_test.rc"; cp "$OUT/sa/x_test.secs" "$OUT/sa/y_test.secs"
checks=$((checks+1)); v3/kernel/test/suite_tie.sh "$OUT/sa" "$OUT/sb" > /dev/null && bad "suite_tie.sh accepts an entrypoint missing on one side"
echo "native_tie_test: the suite comparison detects an altered verdict, a differing exit and a missing entrypoint"

# ---- (1) every binary of the inventory present and current
n_inv=0
while read -r name src; do
  n_inv=$((n_inv+1)); checks=$((checks+1))
  st=$(v3/build.sh --stamp "$name")
  if [ ! -x "v3/bin/$name" ]; then bad "v3/bin/$name is missing (v3/build.sh --all)"
  elif [ -z "$st" ] || [ "$(cat "v3/bin/$name.stamp" 2>/dev/null)" != "$st" ]; then bad "v3/bin/$name is stale (v3/build.sh --all)"; fi
done < <(v3/build.sh --list)
echo "native_tie_test: $n_inv binaries of the inventory present and current"
# the shim: present; a current binary run as the bootstrap runs it; a missing binary and a
# stale stamp each refused with exit 70 and a message — never a silent fallback
checks=$((checks+1)); [ -x v3/bin/eval ] || bad "v3/bin/eval is missing (v3/build.sh --all)"
checks=$((checks+1)); v3/bin/eval direct v3/kernel/no_such_binary_for_the_tie.shard > "$OUT/shim_missing.txt" 2>&1; rc=$?
[ "$rc" = 70 ] && grep -q "no native binary" "$OUT/shim_missing.txt" || bad "the shim does not fail loudly on a missing binary (exit $rc)"
cp v3/bin/json_test "v3/bin/tie_stale_$$"   # a binary without a stamp of its own: never emitted, so stale
v3/bin/eval direct "v3/kernel/tie_stale_$$.shard" > "$OUT/shim_stale.txt" 2>&1; rc=$?; rm -f "v3/bin/tie_stale_$$"
checks=$((checks+1)); [ "$rc" = 70 ] && grep -q "stale" "$OUT/shim_stale.txt" || bad "the shim does not fail loudly on a stale stamp (exit $rc)"
run_into "$OUT/shim/a" "$BOOT" direct v3/kernel/test/json_test.shard; run_into "$OUT/shim/b" v3/bin/eval direct v3/kernel/test/json_test.shard
checks=$((checks+1)); compare "shim json_test" "$OUT/shim/a" "$OUT/shim/b" || bad "the shim's run of json_test differs from the bootstrap's"
echo "native_tie_test: the shim runs a current binary and refuses a missing binary and a stale stamp"

# ---- the workloads (THE WORKLOADS, above the gate's own test)
# (2) one discriminating case: built fresh by v3/build.sh, run under both engines
pin_case() {   # DIR
  local d=$1 c extra f law msg
  c=$(basename "$d"); extra=""; [ -d "$d/kernel/lib" ] && extra="$d/kernel/lib"
  f="$d/kernel/main.shard"; law=0; [ -e "$f" ] || { f="$d/main.shard"; law=1; }   # an ordinary case lives at the root, a toolchain case under kernel/
  checks=$((checks+1))
  if v3/build.sh "$f" "$OUT/bin_$c" --root "$d" $extra > "$OUT/build_$c.txt" 2>&1; then
    case $c in refused_*) bad "$c: built, but the case expects the emit refused"; return;; esac
    # an ordinary case's reference is the V3 driver's run (the bootstrap reads what a file cites
    # of Init by a table of facts the loader prints: the loader stands in that reference either
    # way); a toolchain case's is the bootstrap's own, read by the tree's table of the
    # toolchain's facts, the case's directory its root. A case's root holds no library: each
    # reads the tree's (--std-root), and the loader's run is given the text module's
    # directory, which links the text of the case's literals (the build is given both by
    # v3/build.sh, and the bootstrap links every view it reads)
    if [ "$law" = 1 ]; then run_into "$OUT/pin_$c/a" "$BOOT" direct v3/tools/load.shard --root "$d" --std-root v3 $INIT --run main.main "$f" v3/std/text; else run_into "$OUT/pin_$c/a" "$BOOT" direct --root "$d" --facts v3/kernel/init.facts --std-root v3 "$f"; fi
    run_into "$OUT/pin_$c/b" "$OUT/bin_$c"
    compare "pin $c" "$OUT/pin_$c/a" "$OUT/pin_$c/b" || bad "pin $c differs"
  else
    case $c in
      refused_*) msg=$(sed -n '1s/^;; emit refused: //p' "$f"); grep -qF "EMIT: $msg" "$OUT/build_$c.txt" || { bad "$c: not refused with its message"; grep -E 'EMIT|FAIL' "$OUT/build_$c.txt" | head -2 | cut -c1-200; };;
      *) bad "$c: the build failed"; grep -E 'EMIT|FAIL|REFUSE' "$OUT/build_$c.txt" | head -2 | cut -c1-200;;
    esac
  fi
}
# (2b) the binary of a program over Init's types: calc's main, tied to the V3 driver's run
# over the differential's inputs — stdout, stderr and the exit status
lines=(); while IFS= read -r line || [ -n "$line" ]; do lines+=("$line"); done < v3/kernel/test/fixtures/calc_inputs.txt
calc_binary() {
  local ta tb
  checks=$((checks+1))
  if v3/build.sh v3/examples/calc/calc_main.shard "$OUT/bin_calc_main" --root v3 > "$OUT/build_calc_main.txt" 2>&1; then
    ta=$(date +%s); run_into "$OUT/calc/a" "$BOOT" direct v3/tools/load.shard --root v3 $INIT --run examples.calc.calc_main.main v3/examples/calc/calc_main.shard -- "${lines[@]}"; ta=$(( $(date +%s) - ta ))
    tb=$(date +%s); run_into "$OUT/calc/b" "$OUT/bin_calc_main" "${lines[@]}"; tb=$(( $(date +%s) - tb ))
    if compare "calc binary" "$OUT/calc/a" "$OUT/calc/b"; then echo "   tie calc binary: exit $(cat "$OUT/calc/a/rc"), $(wc -l < "$OUT/calc/a/out") lines (bootstrap $ta s, native $tb s)"; else bad "calc's binary differs from the driver's run"; fi
  else bad "calc's main did not build"; grep -E 'EMIT|FAIL' "$OUT/build_calc_main.txt" | head -2 | cut -c1-200; fi
}
# (6) initindex: the index built, the built index verified, the usage line — one unit, the
# second run reads what the first wrote
initindex_ties() {
  ARTIFACT=$SCRATCH/fix.index VERDICT='^index: ' tie "initindex build" initindex "$SCRATCH/fix.ndjson" "$SCRATCH/fix.index"
  cp "$OUT/initindex build/a/artifacts/fix.index" "$SCRATCH/fix.index"
  VERDICT='^index: ' tie "initindex verify" initindex --verify "$SCRATCH/fix.ndjson" "$SCRATCH/fix.index"
  tie "initindex usage" initindex
}

# what the units read, made before any starts: the export's first 300 and 3,000 lines, the
# two examples copied without their sidecars, the emit's directory
mkdir -p "$SCRATCH/emit"
head -n 300 "$DIR/init.ndjson" > "$SCRATCH/fix300.ndjson"
head -n 3000 "$DIR/init.ndjson" > "$SCRATCH/fix.ndjson"
for ex in auto tactic; do
  mkdir -p "$SCRATCH/$ex"; for f in v3/examples/$ex/*.shard; do case $f in *.auto.shard) ;; *) cp "$f" "$SCRATCH/$ex/";; esac; done
done

# started longest first — the two runs of t0 under ev, calc's binary — so that the last to end
# is not one that waited for a place
VERDICT='^T0: ' unit load_run_t0 tie "load run t0" load --root v3 $INIT --unchecked --run kernel.t0.main v3/kernel/t0.shard v3/std/text v3/kernel/k -- -a "$SCRATCH/fix300.ndjson"
VERDICT='^RUN: out of fuel' unit load_run_fuel tie "load run fuel" load --root v3 $INIT --unchecked --fuel 20000 --run kernel.t0.main v3/kernel/t0.shard v3/std/text v3/kernel/k -- -a "$SCRATCH/fix300.ndjson"
unit calc calc_binary
VERDICT='^PROVE: \|^LOAD: ' unit prove_measure tie "prove measure" prove --root v3 $INIT --measure v3/examples/calc/calc_ndigit.shard
unit load_calc_spec tie "load calc_spec" load --root v3 $INIT v3/examples/calc/calc_spec.shard
# (2c) the back end's own text: one closure emitted by the loader under both engines —
# main.c, its parts, the map and the sources byte for byte, the line too
ARTIFACT=$SCRATCH/emit VERDICT='^EMIT: ' unit load_emit tie "load emit" load --root v3 $INIT --unchecked --emit "$SCRATCH/emit" v3/kernel/test/json_test.shard v3/std/text
# (3) the loader
for c in basic refused read_error; do unit "load_pin_$c" tie "load pin $c" load --root v3/pins/loader/$c $INIT v3/pins/loader/$c/main.shard; done
unit load_view tie "load view" load --root v3/pins/loader/view_basic $INIT v3/pins/loader/view_basic/main.shard v3/pins/loader/view_basic/lib
unit load_dump tie "load dump" load --root v3 $INIT --dump v3/examples/auto/auto.shard
# (4) prove: the sidecars of the two copied examples regenerated
ARTIFACT=$SCRATCH/auto/auto.auto.shard VERDICT='^PROVE: ' unit prove_auto tie "prove auto" prove --root v3 $INIT "$SCRATCH/auto/auto.shard"
ARTIFACT=$SCRATCH/tactic/use_split.auto.shard VERDICT='^PROVE: ' unit prove_use_split tie "prove use_split" prove --root v3 $INIT "$SCRATCH/tactic/use_split.shard"
# (5) t0 over the export's first 3,000 lines; (6) initindex over the same
VERDICT='^T0: ' unit t0_fixture tie "t0 fixture" t0 -v -a -p "$SCRATCH/fix.ndjson"
unit t0_usage tie "t0 usage" t0
VERDICT='^T0: ' unit t0_wrong_pin tie "t0 wrong pin" t0 -a v3/kernel/test/fixtures/init_wrong_pin.ndjson
unit initindex initindex_ties
pins=()
for d in v3/pins/emit/*/; do pins+=("pin_$(basename "$d")"); unit "pin_$(basename "$d")" pin_case "$d"; done
wait

collect "${pins[@]}"
echo "native_tie_test: the discriminating cases of v3/pins/emit tied, the refused ones refused"
collect calc
echo "native_tie_test: the binary of a program over Init's types tied — calc's main over ${#lines[@]} inputs"
collect load_emit
echo "native_tie_test: the back end's C text tied — the loader's emit of one closure under both engines"
collect load_pin_basic load_pin_refused load_pin_read_error load_view load_dump load_calc_spec load_run_t0 load_run_fuel
echo "native_tie_test: the loader tied over four pins, a dump, an example, a run with and without fuel"
collect prove_auto prove_use_split prove_measure
echo "native_tie_test: prove tied over two sidecars regenerated and a measure run"
collect t0_fixture t0_usage t0_wrong_pin initindex
echo "native_tie_test: t0 and initindex tied over the export's first 3,000 lines and their usage lines"

# ---- (7) the authored tree untouched
checks=$((checks+1)); [ "$(tree_state)" = "$before" ] || { bad "the tree's authored files changed under the tie"; diff <(echo "$before") <(tree_state) | head -5; }

echo "native_tie_test: $checks checks, $fail failed, in $(( $(date +%s) - s0 )) s"
[ "$fail" -eq 0 ] && echo "native_tie_test: byte-identical under both engines on every workload"
exit $fail
