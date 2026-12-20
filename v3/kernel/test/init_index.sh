#!/usr/bin/env bash
# v3/kernel/test/init_index.sh — the Init index current, its paths printed:
# v3/.cache/init.index, the record table, the name table and the declaration table
# over the export (V3_EXPORT_DIR/init.ndjson, v3/export.sh's) in one file, each
# theorem's row with the closure Lean's oracle lists for it (init.axioms beside the
# export), rebuilt by initindex.shard when the export's pin or size, the oracle's size
# or the index's sources changed since it was written (the stamp beside it),
# never committed (v3/.cache/ is ignored). The index is a property of the export's
# and the oracle's text, not of K: a kernel edit does not stale it; another export
# does, and the loader refuses an index whose header names another byte count.
# THE REPLAY'S RECORD (init.ndjson.replayed, written by v3/t0_full.sh when the full
# replay passed): a load that checks takes Init's theorems by statement on it, and
# compares the byte counts it names with the index's. The HASHES it names are compared
# here, where a hash costs a fifth of a second — once for each state of the export,
# the oracle and the record (their sizes and times: v3/.cache/init.replayed.ok) —, and a
# record that names other bytes is set aside (`.stale`), so that no load finds it.
#   read EXPORT INDEX < <(v3/kernel/test/init_index.sh)
#   v3/kernel/test/init_index.sh --current   the paths when the index is current, exit 1 otherwise;
#       never a build (v3/build.sh's per-root lookup; the build makes the index current once,
#       before its first emit)
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
DIR=${V3_EXPORT_DIR:-.shard-cache/v3-export}
EXPORT=$DIR/init.ndjson
[ -s "$EXPORT" ] || { echo "init_index.sh: no export at $EXPORT (v3/export.sh)" >&2; exit 1; }
ORACLE=$DIR/init.axioms; [ -s "$ORACLE" ] || ORACLE=
REC=$EXPORT.replayed
if [ -s "$REC" ]; then
  st=$(stat -c '%n %s %Y' "$EXPORT" ${ORACLE:+"$ORACLE"} "$REC" | sha256sum | cut -c1-16)
  if [ "$(cat v3/.cache/init.replayed.ok 2>/dev/null)" != "$st" ]; then
    e="export $(stat -c %s "$EXPORT") $(sha256sum < "$EXPORT" | cut -d' ' -f1)"
    a="axioms $(stat -c %s "${ORACLE:-/dev/null}") $(sha256sum < "${ORACLE:-/dev/null}" | cut -d' ' -f1)"
    if [ -n "$ORACLE" ] && grep -qxF "$e" "$REC" && grep -qxF "$a" "$REC"; then
      mkdir -p v3/.cache; echo "$st" > v3/.cache/init.replayed.ok
    else
      mv "$REC" "$REC.stale" 2>/dev/null
      echo "init_index.sh: $REC names other bytes than the export's and the oracle's: set aside as $REC.stale (v3/t0_full.sh writes it)" >&2
    fi
  fi
fi
IDX=v3/.cache/init.index; STAMP=v3/.cache/init.index.stamp
x=$( { cat "$DIR/init.ndjson.pin" 2>/dev/null; stat -c %s "$EXPORT"; stat -c %s "${ORACLE:-/dev/null}"; cat v3/meta/index.shard v3/meta/prog/initindex.shard; } | sha256sum | cut -c1-16)
if [ -s "$IDX" ] && [ "$(cat "$STAMP" 2>/dev/null)" = "$x" ]; then echo "$EXPORT $IDX"; exit 0; fi
[ "${1:-}" != "--current" ] || { echo "init_index.sh: the index is not current, and --current never builds it" >&2; exit 1; }
mkdir -p v3/.cache
tmp=$(mktemp "v3/.cache/init.index.XXXXXX")
# the compiled driver (v3/bin/initindex) when it is newer than the index's sources; the
# bootstrap otherwise — about a quarter of an hour over the export. The driver is a toolchain
# program and the loader needs the index to load it, so a tree with no current index starts here.
BIN=v3/bin/initindex
if [ -x "$BIN" ] && [ "$BIN" -nt v3/meta/index.shard ] && [ "$BIN" -nt v3/meta/prog/initindex.shard ]; then
  RUN=("$BIN")
else
  # the driver's walk of the export goes deeper than the bootstrap's default stack reserve
  RUN=(env SHARD_STACK_MIB=${SHARD_STACK_MIB:-32768} "$EVAL" direct v3/meta/prog/initindex.shard)
fi
if "${RUN[@]}" "$EXPORT" "$tmp" ${ORACLE:+"$ORACLE"} > "$tmp.log" 2>&1 && [ -s "$tmp" ]; then
  mv "$tmp" "$IDX" && echo "$x" > "$STAMP"; rm -f "$tmp.log"
  echo "$EXPORT $IDX"
else
  echo "init_index.sh: the index was not built" >&2; tail -3 "$tmp.log" >&2; rm -f "$tmp" "$tmp.log"; exit 1
fi
