#!/usr/bin/env bash
# v3/kernel/test/rt_heap_end_test.sh — the runtime's region at its end (v3/kernel/rt.h). A
# program whose cells reach the last byte of the region goes on: the request no freed cell
# serves collects in full, and the run ends only where that leaves no cell of the size asked,
# by name (`rt trap: heap exhausted`, exit 3). The region of a build is 64 GB and its end is
# an hour's run away, so the unit under test is the runtime compiled as a build compiles it
# (`cc -O2`, v3/build.sh) over a region of 1 MiB: test/rt_heap_end.c, which says what each of
# its two runs does. Its first run's lines are checks, one each; exit code = the number of
# checks that failed.
set -u
cd "$(dirname "$0")/../../.."
OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "rt_heap_end_test: $*"; fail=$((fail+1)); }

checks=$((checks+1))
cc -O2 -o "$OUT/rt_heap_end" v3/kernel/test/rt_heap_end.c -I v3/kernel > "$OUT/cc.txt" 2>&1 || { bad "the unit does not compile"; head -5 "$OUT/cc.txt" | cut -c1-300; echo "rt_heap_end_test: $checks checks, $fail failed"; exit $fail; }

# ---- the region filled to its last byte, and the run after it ---------------------------------
"$OUT/rt_heap_end" fill > "$OUT/fill.txt" 2> "$OUT/fill.err"; rc=$?
n=$(grep -c '^ok ' "$OUT/fill.txt"); f=$(grep -c '^FAIL ' "$OUT/fill.txt")
checks=$((checks+n+f)); fail=$((fail+f))
grep '^FAIL ' "$OUT/fill.txt" | sed 's/^FAIL /rt_heap_end_test: /'
checks=$((checks+1)); [ "$rc" = 0 ] && [ "$n" = 8 ] && [ ! -s "$OUT/fill.err" ] || { bad "the run at the region's end: exit $rc, $n of 8 checks hold"; head -3 "$OUT/fill.err" | cut -c1-300; }

# ---- the region full of what the program keeps: the end, by name ------------------------------
"$OUT/rt_heap_end" exhaust > "$OUT/ex.txt" 2> "$OUT/ex.err"; rc=$?
checks=$((checks+1)); [ "$rc" = 3 ] && [ "$(cat "$OUT/ex.err")" = "rt trap: heap exhausted" ] && [ ! -s "$OUT/ex.txt" ] || { bad "a region full of kept cells does not end as heap exhausted (exit $rc)"; head -3 "$OUT/ex.err" | cut -c1-300; }

echo "rt_heap_end_test: $checks checks, $fail failed"
exit $fail
