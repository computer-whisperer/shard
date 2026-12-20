#!/usr/bin/env bash
# v3/t0_full.sh [LOG] — the replay gate: the whole Init export on compiled K (v3/bin/t0,
# v3/build.sh), gated four times; LOG (default v3_t0_full.log) holds the replay's output.
#  (1) the tie: on the export's first 100,000 lines the bootstrap (`eval direct`) and the
#      binary must each EXIT 0 and print a verdict line, and then their verbose
#      per-declaration outputs must be byte-identical — two engines can agree on a failure,
#      and a truncated log is not a replay (kernel/test/t0_gate_test.sh drives this script
#      with stub engines);
#  (2) the verdict line of the full replay equals the pinned line in v3/t0_expected.txt;
#  (3) every admitted constant's axiom closure (the driver's -a lines) is identical to the
#      oracle's (init.axioms, v3/axioms.lean; v3/t0_axioms_cmp.sh);
#  (4) every accelerator candidate present is pinned (the driver's -p line; all 20 on the
#      full export).
# The replay is one process over the 20,000-line chunks; its peak resident set is reported
# (the export tables hold every referenced node: 28 GB; 540 s on the dev box, near four times
# that on CI's runner) and capped by V3_T0_RSS_CAP_KB (default 400 GB). V3_T0_SKIP_FULL=1 stops after the
# tie, with (3) and (4) checked on its 100,000 lines (the local smoke).
# THE RECORD. When the full replay passed all four, the script writes init.ndjson.replayed
# beside the export: that K accepted every declaration of THIS export — the verdict line,
# the export's and the oracle's byte counts and sha256, the pin, and who wrote it. A load
# that checks takes a theorem of Init by its statement where that record stands for the
# export it reads (meta/initload.shard od_licence compares the byte counts with the index's;
# kernel/test/init_index.sh compares the hashes and sets a record that names other bytes
# aside; v3/export.sh removes it with the export). Not written under V3_T0_SKIP_FULL=1, nor
# where a stand-in engine ran (K or RUST_EVAL given: kernel/test/t0_gate_test.sh).
set -euo pipefail
cd "$(dirname "$0")/.."
DIR=${V3_EXPORT_DIR:-.shard-cache/v3-export}
STANDIN=0; [ -z "${K:-}" ] && [ -z "${RUST_EVAL:-}" ] || STANDIN=1
K=${K:-v3/bin/t0}
RUST_EVAL=${RUST_EVAL:-./rust_bootstrap/target/release/eval}
LOG=${1:-v3_t0_full.log}
CAP_KB=${V3_T0_RSS_CAP_KB:-$((400 * 1024 * 1024))}
[ -x "$K" ] || { echo "missing $K (v3/build.sh)"; exit 1; }
[ -x "$RUST_EVAL" ] || { echo "missing $RUST_EVAL (cargo build --release in rust_bootstrap/)"; exit 1; }
[ -s "$DIR/init.ndjson" ] || { echo "missing $DIR/init.ndjson (v3/export.sh)"; exit 1; }
[ -s "$DIR/init.axioms" ] || { echo "missing $DIR/init.axioms (v3/export.sh)"; exit 1; }
DIR=$(cd "$DIR" && pwd)
K=$(cd "$(dirname "$K")" && pwd)/$(basename "$K")
CH=$DIR/chunks
# the chunks are the export's bytes, split: a split left by another export is made again
if [ ! -d "$CH" ] || [ -z "$(ls "$CH" 2>/dev/null)" ] || ! cat "$CH"/probe_* | cmp -s - "$DIR/init.ndjson"; then
  rm -rf "$CH"; mkdir -p "$CH"
  (cd "$CH" && split -l 20000 -d -a 4 "$DIR/init.ndjson" probe_)
fi

# the driver's -p line: every candidate present in the environment pinned (its
# identity closure matched accel_pins.shard's reference rows); with a count,
# that many pinned
pins_ok() {
  local line; line=$(grep '^PINS ' "$1" | tail -1)
  [ -n "$line" ] || { echo "NO PINS LINE in $1"; return 1; }
  echo "   $line"
  case "$line" in *"| unpinned:") ;; *) echo "UNPINNED ACCELERATOR CANDIDATES: $line"; return 1;; esac
  if [ -n "${2:-}" ]; then
    local n; n=$(echo "$line" | sed 's/ | unpinned:.*//; s/^PINS pinned://' | wc -w)
    [ "$n" -eq "$2" ] || { echo "EXPECTED $2 PINNED CANDIDATES, GOT $n: $line"; return 1; }
  fi
}

# tie LABEL ARGS…: both engines over ARGS; each must exit 0 and print a verdict
# line (`T0: …`), then the logs must be byte-identical
tie() {
  local label=$1; shift
  local si=0 sn=0
  "$RUST_EVAL" direct v3/kernel/t0.shard "$@" > "$LOG.tie_interp" 2>&1 || si=$?
  "$K" "$@" > "$LOG.tie_native" 2>&1 || sn=$?
  if [ "$si" -ne 0 ] || [ "$sn" -ne 0 ]; then
    echo "BYTE-TIE FAILED ($label): interpreter exit $si, native exit $sn"
    echo "-- interpreter:"; tail -20 "$LOG.tie_interp"; echo "-- native:"; tail -20 "$LOG.tie_native"
    return 1
  fi
  for side in interp native; do
    grep -q '^T0: ' "$LOG.tie_$side" || { echo "BYTE-TIE FAILED ($label): no verdict line in the $side log"; tail -5 "$LOG.tie_$side"; return 1; }
  done
  cmp "$LOG.tie_interp" "$LOG.tie_native" || { echo "BYTE-TIE FAILED ($label)"; diff "$LOG.tie_interp" "$LOG.tie_native" | head -20; return 1; }
  echo "   $label: identical ($(wc -l < "$LOG.tie_native") lines)"
}
echo "== byte-tie: chunks 0-4 (100,000 lines)"
PRE=$(ls "$CH"/probe_000[0-4])
tie "chunks 0-4" -v -a -p $PRE || exit 1
tail -1 "$LOG.tie_native"
pins_ok "$LOG.tie_native" || exit 1
v3/t0_axioms_cmp.sh "$LOG.tie_native" "$DIR/init.axioms" || { echo "AXIOM CLOSURES DIFFER FROM THE ORACLE (chunks 0-4)"; exit 1; }
if [ "${V3_T0_SKIP_FULL:-0}" = 1 ]; then
  echo "V3_T0_SKIP_FULL=1: byte-ties only, the full replay skipped"
  exit 0
fi

echo "== full export: $(ls "$CH" | wc -l) chunks, compiled K"
start=$(date +%s)
"$K" -a -p "$CH"/probe_* > "$LOG" 2>&1 &
ENG=$!
PEAK=0
while kill -0 "$ENG" 2>/dev/null; do
  RSS=$(awk '/VmRSS/ {print $2}' /proc/$ENG/status 2>/dev/null)
  [ "${RSS:-0}" -gt "$PEAK" ] && PEAK=$RSS
  if [ "${RSS:-0}" -gt "$CAP_KB" ]; then
    echo "WATCHDOG: RSS ${RSS} kB over the ${CAP_KB} kB cap -- killing the replay"
    kill -9 "$ENG"
    break
  fi
  sleep 5
done
wait "$ENG" && STATUS=0 || STATUS=$?
echo "   replay exit $STATUS, $(( $(date +%s) - start )) s, peak RSS ${PEAK} kB"
[ "$STATUS" -eq 0 ] || { tail -20 "$LOG"; exit 1; }
tail -1 "$LOG"
grep -qxF "$(cat v3/t0_expected.txt)" "$LOG" || { echo "VERDICT LINE DIFFERS FROM v3/t0_expected.txt: $(cat v3/t0_expected.txt)"; exit 1; }
v3/t0_axioms_cmp.sh "$LOG" "$DIR/init.axioms" || { echo "AXIOM CLOSURES DIFFER FROM THE ORACLE"; exit 1; }
pins_ok "$LOG" 20 || exit 1
echo "T0 FULL == PINNED, closures identical, all 20 accelerator candidates pinned"
if [ "$STANDIN" = 0 ]; then
  REC=$DIR/init.ndjson.replayed
  {
    echo "shard init replay 1"
    echo "verdict $(cat v3/t0_expected.txt)"
    echo "export $(stat -c %s "$DIR/init.ndjson") $(sha256sum < "$DIR/init.ndjson" | cut -d' ' -f1)"
    echo "axioms $(stat -c %s "$DIR/init.axioms") $(sha256sum < "$DIR/init.axioms" | cut -d' ' -f1)"
    echo "pin $(cat "$DIR/init.ndjson.pin" 2>/dev/null)"
    echo "by $(git rev-parse --short HEAD 2>/dev/null || echo unknown) $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  } > "$REC.tmp" && mv "$REC.tmp" "$REC"
  echo "the record: $REC"
fi
