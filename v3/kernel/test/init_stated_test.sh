#!/usr/bin/env bash
# v3/kernel/test/init_stated_test.sh — Init's theorems by statement in a load that CHECKS
# (docs/KERNEL.md "How Init gets in"; meta/initload.shard od_licence, meta/loader.shard
# init_fetch and stated_out). Where the replay's record stands beside the export
# (init.ndjson.replayed, v3/t0_full.sh), such a load hands K the axiom of a theorem's name and
# type and states the theorem's own axioms in its place; `--init-whole` checks every proof.
#
# What must hold:
#   the records of the load by statement are the records of the load that checks every proof,
#     byte for byte, on a fixture of theorems that rest on each of Lean's axioms through a
#     theorem of Init (v3/pins/readings/by_statement_axioms.shard) and on a library file whose
#     function, defined by a measure, K computes at a closed argument (v3/os/read.shard);
#   the load by statement says so once — `INIT: N theorems by statement …`, N above 0, with
#     the record's path — and the load under `--init-whole` does not;
#   each of the fixture's theorems is accepted on the axioms the theorem of Init rests on,
#     in the order of their names, and the measured function's value at 2 by computation;
#   no record, a record of another export's byte count, of another oracle's, or with another
#     first line: the load checks every proof — no `INIT:` line, the same records.
# The record this test goes by is a STAND-IN it writes itself, beside a link to the export in
# a scratch directory, with the true byte counts: that the two loads give the same records
# does not turn on whether the replay ran, and so the test is the same on a machine that
# holds the replay's record and on one that does not (a CI job holds one where an earlier
# job's replay was kept for the export it built: bin/ci_record.sh). What a record is believed
# for is LAW.md §4's.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "init_stated_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
ORACLE=$(dirname "$EXPORT")/init.axioms
[ -s "$ORACLE" ] || { echo "init_stated_test: no oracle at $ORACLE (v3/export.sh)"; exit 1; }
T=$(mktemp -d v3/init_stated_test_XXXXXX)
trap 'rm -rf "$T"' EXIT
n=0; fail=0
load() { "$EVAL" direct v3/tools/load.shard "$@" 2>&1; }
check() { local what=$1; shift; n=$((n+1)); "$@" || { fail=$((fail+1)); echo "init_stated_test: $what"; }; }
same() { [ "$1" = "$2" ]; }
has() { grep -q -- "$2" <<< "$1"; }
hasnt() { ! grep -q -- "$2" <<< "$1"; }
records() { grep -v '^INIT: ' <<< "$1"; }

# a scratch export directory: the export by a link, and the record given
# stand_in DIR LINE… : DIR/init.ndjson -> the export, DIR/init.ndjson.replayed the lines
E=$(stat -c %s "$EXPORT"); A=$(stat -c %s "$ORACLE")
stand_in() { local d=$1; shift; mkdir -p "$d"; ln -sf "$(realpath "$EXPORT")" "$d/init.ndjson"; [ $# -eq 0 ] || printf '%s\n' "$@" > "$d/init.ndjson.replayed"; }
stand_in "$T/ok" "shard init replay 1" "verdict a stand-in: this test wrote it" "export $E 0" "axioms $A 0"
BY="--init $T/ok/init.ndjson --init-index $INDEX"

F=v3/pins/readings/by_statement_axioms.shard
M=pins.readings.by_statement_axioms
for root in $F v3/os/read.shard; do
  by=$(load --root v3 $BY $root); rb=$?
  whole=$(load --root v3 $BY --init-whole $root); rw=$?
  check "$root: the load by statement exits $rb, the load that checks every proof $rw" [ "$rb" = 0 -a "$rw" = 0 ]
  check "$root: the two loads' records differ: $(diff <(records "$by") <(echo "$whole") | head -3 | cut -c1-200)" same "$(records "$by")" "$whole"
  line=$(grep '^INIT: ' <<< "$by")
  check "$root: the load by statement does not say so once, with the record's path: $line" grep -qx "INIT: [1-9][0-9]* theorems by statement, their proofs checked by the replay ($T/ok/init.ndjson.replayed)" <<< "$line"
  check "$root: the load under --init-whole says it took theorems by statement" hasnt "$whole" '^INIT: '
  [ "$root" = "$F" ] && fx=$by
done
check "em_again is not accepted on the three axioms Classical.em rests on, in the order of their names" has "$fx" "^ACCEPT $M.em_again .* axioms=Classical.choice,Quot.sound,propext params= "
check "ext_again is not accepted on Quot.sound alone, as funext is" has "$fx" "^ACCEPT $M.ext_again .* axioms=Quot.sound params= "
check "true_again is not accepted on propext alone, as eq_true is" has "$fx" "^ACCEPT $M.true_again .* axioms=propext params= "
check "le_again is not accepted on no axiom, as Nat.le_of_lt is" has "$fx" "^ACCEPT $M.le_again .* axioms= params= "
check "down_two, a measured function's value at a closed argument, is not accepted" has "$fx" "^ACCEPT $M.down_two .* axioms= params= "

# no record, and three records that do not stand: every proof checked, the same records
whole=$(load --root v3 $BY --init-whole $F)
stand_in "$T/none"
stand_in "$T/export" "shard init replay 1" "export $((E + 1)) 0" "axioms $A 0"
stand_in "$T/oracle" "shard init replay 1" "export $E 0" "axioms $((A + 1)) 0"
stand_in "$T/first" "shard init replay 2" "export $E 0" "axioms $A 0"
for c in none export oracle first; do
  out=$(load --root v3 --init "$T/$c/init.ndjson" --init-index $INDEX $F); rc=$?
  check "a record that does not stand ($c): the load exits $rc, takes theorems by statement, or gives other records" [ "$rc" = 0 -a "$out" = "$whole" ]
done
echo "init_stated_test: $n checks, $fail failed"
exit $fail
