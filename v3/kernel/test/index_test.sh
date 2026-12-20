#!/usr/bin/env bash
# v3/kernel/test/index_test.sh — the Init index
# over the export's first 20,000 lines and the oracle of its closures: built by
# initindex.shard, read back by its --verify (every record at its row with its kind, its
# first ids and its closure byte, every name at its ordinal and by its name id, the name
# table sorted without a duplicate, the sizes the header's), the record and name counts,
# a declaration's row, an inductive block's type and recursor, the closure byte of every
# theorem's row and of three by name, and six tampered inputs refused: a name row's
# ordinal changed, a record row's length changed, a declaration row's ordinal changed,
# the export a byte longer than the header says, a theorem's closure byte changed, the
# oracle a byte longer; and built with no oracle, no row has a closure.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
DIR=${V3_EXPORT_DIR:-.shard-cache/v3-export}
[ -s "$DIR/init.ndjson" ] || { echo "index_test: no export at $DIR/init.ndjson (v3/export.sh)"; exit 1; }
[ -s "$DIR/init.axioms" ] || { echo "index_test: no oracle at $DIR/init.axioms (v3/export.sh)"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
head -n 20000 "$DIR/init.ndjson" > "$T/export.ndjson"
fail=0
check() { if [ "$1" -eq 0 ]; then echo "PASS $2"; else echo "FAIL $2"; fail=1; fi; }
s=$(date +%s)
cp "$DIR/init.axioms" "$T/init.axioms"; AX=$(stat -c %s "$T/init.axioms")
out=$("$EVAL" direct v3/meta/prog/initindex.shard "$T/export.ndjson" "$T/init.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-80) ($(( $(date +%s) - s )) s)"
check $rc "the index builds"
hdr=$(head -c 106 "$T/init.index")
[ "$hdr" = "#INDEX records=00000519 bytes=000001143143 meta=00000173 names=00000691 decls=00003153 axioms=$(printf '%012d' "$AX")" ]; check $? "the header: 519 records, 691 names, 3153 name ids over 1,143,143 bytes, the oracle's byte count"
R=519; N=691
rows() { tail -c +129 "$1" | head -c $((64*R)); }
names() { tail -c +$((128 + 64*R + 1)) "$T/init.index" | head -c $((218*N)); }
# the closure byte of the row at a name's ordinal
closure() { local o; o=$(names | grep "^$1  *[0-9]*\$" | awk '{print $2}'); rows "$T/init.index" | awk -v o="$o" '$1 == o {print $2 $NF}'; }
names | grep -q "^Nat\.add  *00000[0-9]*\$"; check $? "Nat.add has its name row"
names | grep -q "^Nat  *00000[0-9]*\$"; check $? "Nat, an inductive block's type, has its name row"
names | grep -q "^Nat\.rec  *00000[0-9]*\$"; check $? "Nat.rec, the block's recursor, has its name row"
s=$(date +%s)
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/init.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-100) ($(( $(date +%s) - s )) s)"
check $rc "the tables verify against the export"
# closures: every theorem's row has the oracle's — a digit, the three standard axioms its bits
[ "$(rows "$T/init.index" | awk '$2 == "t" && $NF ~ /^[0-7]$/' | wc -l)" = 128 ] && [ "$(rows "$T/init.index" | awk '$2 != "t" && $NF != "-"' | wc -l)" = 0 ] && [ "$(rows "$T/init.index" | awk '$2 == "t" && $NF != "0"' | wc -l)" = 23 ]; check $? "128 theorems' rows have a closure, 23 of them an axiom, and no other row has one"
[ "$(closure funext)" = t2 ] && [ "$(closure 'Classical\.em')" = t7 ] && [ "$(closure 'iff_iff_eq')" = t1 ] && [ "$(closure 'Nat\.add')" = d- ]; check $? "funext rests on Quot.sound, Classical.em on the three, iff_iff_eq on propext; Nat.add, a definition, has no closure byte"
tamper() { cp "$T/init.index" "$T/bad.index"; printf '%s' "$1" | dd of="$T/bad.index" bs=1 seek="$2" conv=notrunc 2>/dev/null; }
# a name row's ordinal changed (row 1's ordinal field: bytes 209..216 of the row)
tamper 00009999 $((128 + 64*R + 218 + 209))
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/bad.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-100)"
[ $rc -ne 0 ] && echo "$out" | grep -q "is at ordinal 9999, the export says"; check $? "a name row's ordinal changed: refused by name"
# a record row's length changed (row 0's length field: bytes 24..33 of the row)
tamper 0000003454 $((128 + 24))
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/bad.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-100)"
[ $rc -ne 0 ] && echo "$out" | grep -q "row differs at ordinal 0"; check $? "a record row's length changed: refused with both rows"
# a declaration row's ordinal changed: Subtype is name id 1, the first inductive block's type
tamper 00000077 $((128 + 64*R + 218*N + 9))
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/bad.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-100)"
[ $rc -ne 0 ] && echo "$out" | grep -q "Subtype declares ordinal 77 by its name id, the export says 0"; check $? "a declaration row's ordinal changed: refused by name and id"
# the export a byte longer
cp "$T/export.ndjson" "$T/bad.ndjson"; printf '\n' >> "$T/bad.ndjson"
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/bad.ndjson" "$T/init.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-100)"
[ $rc -ne 0 ] && echo "$out" | grep -q "the export is not 1143143 bytes"; check $? "another export: refused by its byte count"
# a theorem's closure byte changed: funext's row said to rest on nothing (byte 62 of its row)
o=$(names | grep '^funext  *[0-9]*$' | awk '{print $2 + 0}')
tamper 0 $((128 + 64*o + 62))
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/bad.index" "$T/init.axioms" 2>&1); rc=$?
echo "  $(echo "$out" | cut -c1-100)"
[ $rc -ne 0 ] && echo "$out" | grep -q "row differs at ordinal $o"; check $? "a theorem's closure byte changed: refused with both rows"
# the oracle a byte longer, and none given where the index was built over one
cp "$T/init.axioms" "$T/bad.axioms"; printf '\n' >> "$T/bad.axioms"
out=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/init.index" "$T/bad.axioms" 2>&1); rc=$?
out2=$("$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/init.index" 2>&1); rc2=$?
echo "  $(echo "$out" | cut -c1-100)"
[ $rc -ne 0 ] && [ $rc2 -ne 0 ] && echo "$out" | grep -q "the oracle is not $AX bytes" && echo "$out2" | grep -q "the oracle is not $AX bytes"; check $? "another oracle, and none: refused by its byte count"
# built with no oracle: the header says 0 and no row has a closure
out=$("$EVAL" direct v3/meta/prog/initindex.shard "$T/export.ndjson" "$T/none.index" 2>&1); rc=$?
[ $rc -eq 0 ] && [ "$(head -c 106 "$T/none.index" | tail -c 19)" = "axioms=000000000000" ] && [ "$(rows "$T/none.index" | awk '$NF != "-"' | wc -l)" = 0 ] && "$EVAL" direct v3/meta/prog/initindex.shard --verify "$T/export.ndjson" "$T/none.index" > /dev/null 2>&1; check $? "built with no oracle: the header says so, no row has a closure, and it verifies"
exit $fail
