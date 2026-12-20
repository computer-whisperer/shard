#!/usr/bin/env bash
# v3/kernel/test/kept_test.sh — kept checks (docs/LANGUAGE.md "A kept check"): a load given
# `--kept DIR` checks a directory on its own, writes what that check read and printed under
# DIR, and a later load uses the record where every file it names is unchanged. The fixture is
# v3/pins/kept: a consumer, a sealed directory `lib` — a private file in which a function calls
# one written below it, an import from outside the directory, a proof left to its sidecar —,
# a second, `proofy`, whose implementation writes a proof inside a body, and a third, `shapes`,
# whose implementation the reading of programs alone has no reading of: it passes a package, a
# structure of functions, to a function that takes one.
#
# What must hold:
#   the first load checks and writes (`KEPT lib checked: no record`), the second uses the
#     record (`KEPT lib used`), and both print what a load without the flag prints, the KEPT
#     lines apart;
#   the record's lines are the lines a load of the directory alone prints for its check;
#   the C text of a load on a used record is the C text of a load that checked, every file of
#     it (--emit) — the declarations in the check's order, which is not the files' where a
#     function calls one written below it, and which the record keeps;
#   `proofy` is kept like `lib`: the reading of programs alone passes the proof over and gives
#     the check's program;
#   no record is written for `shapes` (`KEPT shapes unkept`), and its check stands each time;
#   a record is not used, and the directory is checked again, after: a byte changed in a
#     private source; in the sidecar; in the view; in a file outside the directory; the
#     sidecar removed; a sidecar created where the check found none; a view created in the
#     other place one may stand; the record cut short; a line of the record altered; another
#     instance budget — and an unchanged directory in the same load still uses its record;
#   a type error planted in a private source is refused (`KEPT err failed`, the load's exit
#     code above 0) and the record that stood there is left as it was;
#   a load that names the directory before a consumer of it, where the consumer imports a file
#     the directory's check read, prints what the same load without the flag prints;
#   `--kept` beside `--link` is refused by the command.
# The cases after the first are copies of `lib` under other names in a scratch root, each with
# its own record, all read by one load: a load starts once whatever the count of its checks.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "kept_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"
F=v3/pins/kept
T=$(mktemp -d v3/kept_test_XXXXXX)
trap 'rm -rf "$T"' EXIT
n=0; fail=0
load() { "$EVAL" direct v3/tools/load.shard "$@" 2>&1; }
# check WHAT COND…: one check; COND is a command whose success is the check's
check() { local what=$1; shift; n=$((n+1)); "$@" || { fail=$((fail+1)); echo "kept_test: $what"; }; }
has() { grep -qxF -- "$2" <<< "$1"; }          # the output holds the line
hasnt() { ! grep -q -- "$2" <<< "$1"; }        # the output holds no line with the pattern
unkept() { grep -v '^KEPT ' <<< "$1"; }        # the output, its KEPT lines apart
same() { [ "$1" = "$2" ]; }
same_tree() { diff -rq "$1" "$2" > /dev/null; }
unsorted() { [ -n "$1" ] && [ "$1" != "$(tr ' ' '\n' <<< "$1" | sort -n | paste -sd' ')" ]; }

# ---- the fixture: checked, kept, used -------------------------------------------------------
K=$T/k; mkdir "$K"
roots="$F/main.shard $F/lib $F/proofy $F/shapes"
plain=$(load --root $F $INIT $roots); rc=$?
check "the fixture does not load without --kept (exit $rc)" [ "$rc" = 0 ]
first=$(load --root $F $INIT --kept "$K" $roots); rc=$?
check "the first load with --kept exits $rc" [ "$rc" = 0 ]
check "the first load does not say 'KEPT lib checked: no record': $(grep '^KEPT lib' <<< "$first")" has "$first" "KEPT lib checked: no record"
check "the first load wrote no record of lib" [ -s "$K/lib.kept" ]
check "the first load prints other records than a load without --kept" same "$(unkept "$first")" "$plain"
second=$(load --root $F $INIT --kept "$K" $roots); rc=$?
check "the second load with --kept exits $rc" [ "$rc" = 0 ]
check "the second load does not say 'KEPT lib used': $(grep '^KEPT lib' <<< "$second")" has "$second" "KEPT lib used"
check "the load on a used record prints other records than a load without --kept" same "$(unkept "$second")" "$plain"
# the directory with a proof inside a body: kept and used as lib is
check "the first load does not say 'KEPT proofy checked: no record': $(grep '^KEPT proofy' <<< "$first")" has "$first" "KEPT proofy checked: no record"
check "the first load wrote no record of proofy" [ -s "$K/proofy.kept" ]
check "the second load does not say 'KEPT proofy used': $(grep '^KEPT proofy' <<< "$second")" has "$second" "KEPT proofy used"
# the directory that does not read as programs alone: checked each time, never written
for o in first second; do
  check "the $o load does not say shapes is unkept: $(grep '^KEPT shapes' <<< "${!o}")" has "${!o}" "KEPT shapes unkept: the files it read do not read as programs without the check"
done
check "a record of shapes was written" [ ! -e "$K/shapes.kept" ]
# the record's lines are the directory's own check
alone=$(load --root $F $INIT $F/lib); rc=$?
check "lib does not load alone (exit $rc)" [ "$rc" = 0 ]
# (the check's lines are what the load prints after its view's MODULE line, the counts apart —
# and the line that says what the load took of Init by statement, where it took any)
check "the record's lines are not the lines lib's check prints when lib is loaded alone" same "$(sed -n 's/^rec [0-9] //p' "$K/lib.kept")" "$(sed -n '/^MODULE lib file=/,$p' <<< "$alone" | grep -v '^INIT: ' | sed '1d;$d')"
check "the record holds no line of a check" [ "$(grep -c '^rec ' "$K/lib.kept")" -gt 5 ]
# the C text on a used record is the checked load's
mkdir "$T/c0" "$T/c1"
load --root $F $INIT --emit "$T/c0" $roots > /dev/null; rc0=$?
e1=$(load --root $F $INIT --kept "$K" --emit "$T/c1" $roots); rc1=$?
check "--emit exits $rc0 without --kept and $rc1 with it" [ "$rc0$rc1" = 00 ]
check "--emit on a used record does not say 'KEPT lib used'" has "$e1" "KEPT lib used"
check "the C text on a used record is not the checked load's" same_tree "$T/c0" "$T/c1"
check "the C text has no function of the private file" grep -q 's_lib_x2edeeper' "$T/c1/p0000.c"
check "the record's order is the files' own: no function was declared before its caller" unsorted "$(sed -n 's/^order //p' "$K/lib.kept")"
# the directory before a consumer that imports a file the directory's check read: the load
# reads that file itself, after it took the check's programs, and prints what a load without
# --kept prints in that order
late0=$(load --root $F $INIT $F/lib $F/late.shard); rc0=$?
late1=$(load --root $F $INIT --kept "$K" $F/lib $F/late.shard); rc1=$?
check "the directory before its consumer: exit $rc0 without --kept, $rc1 with it" [ "$rc0$rc1" = 00 ]
check "the directory before its consumer does not use the record: $(grep '^KEPT lib' <<< "$late1")" has "$late1" "KEPT lib used"
check "the directory before its consumer prints other records than a load without --kept" same "$(unkept "$late1")" "$late0"
check "the consumer did not read the outside file itself" grep -q '^MODULE outside file=outside.shard ' <<< "$late1"
# the command refuses what a kept check does not hold
out=$(load --root $F $INIT --kept "$K" --link $roots); rc=$?
check "--kept beside --link is not refused (exit $rc)" [ "$rc" = 2 ]
check "--kept beside --link: no message" grep -q '^load: --kept is a plain checked load' <<< "$out"

# ---- what must not use a record -------------------------------------------------------------
R=$T/r; KM=$T/km; mkdir "$R" "$KM"
cases="same src err side noside newside view dirview out cut edit"
cp $F/outside.shard "$R/"; cp $F/outside.shard "$R/outside2.shard"
dirs=""
for c in $cases; do
  cp -r $F/lib "$R/$c"; mv "$R/$c/lib.shard" "$R/$c/$c.shard"; mv "$R/$c/lib.auto.shard" "$R/$c/$c.auto.shard"
  dirs="$dirs $R/$c"
done
sed -i 's|"../outside.shard"|"../outside2.shard"|; s|(use outside)|(use outside2)|' "$R/out/out.shard"
made=$(load --root "$R" $INIT --kept "$KM" $dirs); rc=$?
check "the copies do not load (exit $rc): $(grep -E 'REFUSE|ERROR' <<< "$made" | head -2)" [ "$rc" = 0 ]
for c in $cases; do
  check "no record of the copy $c: $(grep "^KEPT $c " <<< "$made")" has "$made" "KEPT $c checked: no record"
done
echo ';; changed' >> "$R/src/depth.shard"
printf '(fn deeper ((k Nat)) Nat (Eq.refl k))\n(fn one () Nat 1)\n' > "$R/err/depth.shard"
echo ';; changed' >> "$R/side/side.auto.shard"
rm "$R/noside/noside.auto.shard"
echo '(sidecar 3 2)' > "$R/newside/depth.auto.shard"
echo ';; changed' >> "$R/view/mod.req.shard"
mkdir "$R/dirview/mod.req"; cp "$R/dirview/mod.req.shard" "$R/dirview/mod.req/mod.req.shard"
echo ';; changed' >> "$R/outside2.shard"
head -n -3 "$KM/cut.kept" > "$T/x" && mv "$T/x" "$KM/cut.kept"
sed -i '0,/^rec 1 IMPL ACCEPT /s//rec 1 IMPL ACCEPX /' "$KM/edit.kept"
cp "$KM/err.kept" "$T/err.before"
again=$(load --root "$R" $INIT --kept "$KM" $dirs); rc=$?
expect() { check "the copy $1: '$(grep "^KEPT $1 " <<< "$again")', not '$2'" has "$again" "$2"; }
expect same    "KEPT same used"
expect src     "KEPT src checked: src/depth.shard is not what the record holds"
expect side    "KEPT side checked: side/side.auto.shard is not what the record holds"
expect noside  "KEPT noside checked: noside/noside.auto.shard is not what the record holds"
expect newside "KEPT newside checked: newside/depth.auto.shard is not what the record holds"
expect view    "KEPT view checked: view/mod.req.shard is not what the record holds"
expect dirview "KEPT dirview checked: dirview/mod.req/mod.req.shard is not what the record holds"
expect out     "KEPT out checked: outside2.shard is not what the record holds"
expect cut     "KEPT cut checked: the record does not read"
expect edit    "KEPT edit checked: the record does not read"
expect err     "KEPT err failed"
check "the planted type error is not refused: exit $rc" [ "$rc" -gt 0 ]
check "the planted type error has no record naming err.deeper" grep -q '^IMPL REFUSE err\.deeper ' <<< "$again"
check "a failed check rewrote the record that stood there" cmp -s "$KM/err.kept" "$T/err.before"
check "the proof whose sidecar is gone is not pending" grep -q '^IMPL PENDING noside\.le_trans3 ' <<< "$again"
check "a record that was cut short was not written again" grep -q '^end ' "$KM/cut.kept"
# another instance budget: the record is of another check
budget=$(load --root "$R" $INIT --kept "$KM" --instance-budget 7 "$R/same"); rc=$?
check "under another budget: '$(grep '^KEPT same ' <<< "$budget")' (exit $rc)" has "$budget" "KEPT same checked: the record is of another directory, export or budget"

echo "kept_test: $n checks, $fail failed"
exit "$fail"
