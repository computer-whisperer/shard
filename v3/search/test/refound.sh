#!/usr/bin/env bash
# v3/search/test/refound.sh [--out DIR] [--checker|--both] [FILE…] — WHAT OF THE TREE'S WRITTEN PROOFS THE SEARCH
# FINDS AGAIN: a measurement, not a gate. Nothing runs it but a person or an agent who wants
# to know how far a search that chains facts reaches into proofs written by hand — before a
# file's theorems are left to `auto`, or after a change of what a search tries.
# `findproof --measure` (v3/search/findproof.shard) on each FILE: every theorem's statement is
# asked of the search with the theorems of the same file before it as its lemmas, at the
# walk's depth and count of steps; the written proofs stand, and nothing is closed by what is
# found. A process a file — a file that an earlier one imported would be read as its import
# and ask nothing —, V3_REFOUND_JOBS at a time (4).
#   FILE        a source file with written proofs. With none named: the compile system's
#               libraries and its own files of lemmas (v3/compile/lib/*.shard and the files
#               of v3/compile/ listed below)
#   --out DIR   each file's run is kept there, its `MEASURED NAME found|none …` lines among
#               it: which theorems, and the judge's counts for each
#   --checker   the statements asked of the checker the search runs (v3/search/proof), in
#               the judge's place; a line's counts are then that search's own
#   --both      asked of both: the count is the checker's, and a kept line says the judge's
#               verdict too and what the judge's proof was made with (`uses=`)
# Printed: a line a file — found again F of N, the run's seconds — and their sum.
# After `v3/build.sh --all`. Exit: the files whose run did not end with a count.
set -u
cd "$(dirname "$0")/../../.."
NAME=refound
OUTD=; BY=; files=()
while [ $# -gt 0 ]; do
  case $1 in
    --out) OUTD=$2; shift 2;;
    --checker) BY=--checker; shift;;
    --both) BY=--both; shift;;
    --*) echo "$NAME: usage: refound.sh [--out DIR] [--checker|--both] [FILE…]"; exit 2;;
    *) files+=("$1"); shift;;
  esac
done
if [ ${#files[@]} -eq 0 ]; then
  files=(v3/compile/lib/*.shard)
  for f in num tie tie_at tie_r tie_f tie_g ir_laws start_rep ext_at ext_f sys sys_f short stretch map lnk; do files+=("v3/compile/$f.shard"); done
fi
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
TMP=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
# what the build leaves under v3/bin by the output's name goes with the scratch directory
tidy() { rm -rf v3/bin/emit/refound_prog v3/bin/refound_prog.build.log "$TMP"; }
trap tidy EXIT
[ -n "$OUTD" ] || OUTD=$TMP/out
mkdir -p "$OUTD"
PROG="$TMP/refound_prog"
v3/build.sh v3/search/findproof.shard "$PROG" --native --root v3 > "$TMP/build.txt" 2>&1 \
  || { echo "$NAME: findproof did not build"; tail -3 "$TMP/build.txt" | cut -c1-300; exit 1; }

# one FILE: its run kept under its path's name, and its line
one() {
  local f=$1 o s rc
  o="$OUTD/$(echo "${f%.shard}" | tr '/' '_').txt"
  s=$(date +%s)
  "$PROG" --root v3 --init "$EXPORT" --init-index "$INDEX" $BY --measure "$f" > "$o" 2>&1; rc=$?
  echo "$f $(grep -m 1 '^FINDPROOF: found again ' "$o" | cut -d' ' -f2- || true) exit $rc $(( $(date +%s) - s )) s"
}
running=0
for f in "${files[@]}"; do
  one "$f" >> "$TMP/lines" &
  running=$((running+1))
  if [ "$running" -ge "${V3_REFOUND_JOBS:-4}" ]; then wait -n; running=$((running-1)); fi
done
wait
LC_ALL=C sort "$TMP/lines" | awk '
  $2 == "found" && $3 == "again" { printf "   %-40s found again %3d of %3d   %4d s\n", $1, $4, $6, $(NF-1); f += $4; n += $6; next }
  { printf "   %-40s NO COUNT: %s\n", $1, $0; bad++ }
  END { printf "%s: found again %d of %d written theorems, %d files\n", "refound", f, n, NR; exit bad + 0 }'
