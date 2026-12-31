#!/usr/bin/env bash
# v3/kernel/test/proved_test.sh — a file's proofs taken as checked (docs/LANGUAGE.md "A file's
# proofs taken as checked"; meta/proved.shard, meta/loader.shard `pv_try`, `load_proved`,
# `pv_keep`): a load given `--proved DIR` writes, of each plain file it checked whole, a record
# under DIR — the files that check read, each by its size and SHA-256, and the theorems K
# accepted — and a later load of the same bytes takes those theorems by their statements. The
# fixture is v3/pins/proved, copied to a scratch root: `lemmas` (theorems on each of Lean's
# axioms, one whose proof is its sidecar's, one that rests on an axiom the file trusts),
# `uses`, which imports it, `bits`, on a base operator, and `plain`, with no theorem.
#
# What must hold:
#   the first load writes a record of `lemmas`, `uses` and `bits` and none of `plain`, and
#     prints what a load without the flag prints; the second takes twelve theorems of three
#     files by statement, says so once (`FILES: …`), and prints the same records, the lines
#     that say what was taken by statement apart;
#   a record names each file its check read by the size and the digest `sha256sum` gives, a
#     sidecar that was not there as absent, and the base by its path; it names the theorems
#     accepted on Lean's three axioms alone, each with the axioms it rests on, and not the one
#     that rests on the file's own axiom; and after a theorem whose proof cites a lemma its
#     statement does not, that lemma;
#   a record is not used, the file is read whole and its record written again, after: a byte
#     added to the file, or to a file it imports; a sidecar created where the check found none;
#     the record cut short; another instance budget — and the files nothing reached are still
#     read by their records, the load's records the same throughout;
#   a proof broken in a recorded file is refused, by that load and by the next: a load that
#     failed in a file writes no record of it, and the record that stood there names other
#     bytes;
#   no record is written of a file that sees a view, nor of a file inside a sealed directory;
#   the link of a load that took a theorem by a record is refused (`link_proved`) and makes no
#     LINK record, where the same load without the flag links;
#   a library file with files under it (v3/std/tie/init_string.shard: std/init_list.shard and
#     std/tie/init_bytes.shard) loads by its records to the records of the load that checked every
#     proof;
#   a file that holds a string literal, which is the library's text (`texts`, the fixture's
#     root given the tree's library by `--std-root`), is given the text module's view, and so
#     sees a view: no record is written of it, the next load takes
#     nothing of it by statement, and both check its theorem;
#   `--proved` beside `--kept` or `--unchecked` is refused by the command.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "proved_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"
T=$(mktemp -d v3/proved_test_XXXXXX)
trap 'rm -rf "$T"' EXIT
n=0; fail=0
load() { "$EVAL" direct v3/tools/load.shard "$@" 2>&1; }
# check WHAT COND…: one check; COND is a command whose success is the check's
check() { local what=$1; shift; n=$((n+1)); "$@" || { fail=$((fail+1)); echo "proved_test: $what"; }; }
has() { grep -qxF -- "$2" <<< "$1"; }          # the output holds the line
hasnt() { ! grep -q -- "$2" <<< "$1"; }        # the output holds no line with the pattern
same() { [ "$1" = "$2" ]; }
records() { grep -v -e '^INIT: ' -e '^FILES: ' <<< "$1"; }   # the output, what was taken by statement apart
files_line() { grep '^FILES: ' <<< "$1"; }
took() { echo "FILES: $1 theorems of $2 files by statement, their proofs checked when the files' records were written"; }
named() { echo "file $(stat -c %s "$1") $(sha256sum "$1" | cut -d' ' -f1) $2"; }   # a record's line for a file
thms() { grep '^thm ' "$1" | awk '{print $5}' | LC_ALL=C sort | paste -sd' '; }      # the theorems a record names
mask() { grep "^thm .* $2\$" "$1" | awk '{print $3}'; }                             # which axioms, of one

# ---- the fixture: checked and recorded, then read by its records ------------------------------
R=$T/r; cp -r v3/pins/proved "$R"
K=$T/k; mkdir "$K"
roots="$R/uses.shard $R/bits.shard $R/plain.shard"
plain=$(load --root "$R" $INIT $roots); rc=$?
check "the fixture does not load without --proved (exit $rc)" [ "$rc" = 0 ]
first=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "the first load with --proved exits $rc" [ "$rc" = 0 ]
check "the first load prints other records than a load without --proved" same "$(records "$first")" "$(records "$plain")"
check "the first load says it took theorems by statement: $(files_line "$first")" hasnt "$first" '^FILES: '
for m in lemmas uses bits; do check "the first load wrote no record of $m" [ -s "$K/$m.checked" ]; done
check "a record of plain, a file with no theorem, was written" [ ! -e "$K/plain.checked" ]
second=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "the second load with --proved exits $rc" [ "$rc" = 0 ]
check "the second load does not say it took twelve theorems of three files: $(files_line "$second")" has "$second" "$(took 12 3)"
check "the load by records prints other records than the load that checks every proof: $(diff <(records "$second") <(records "$plain") | head -3 | cut -c1-200)" same "$(records "$second")" "$(records "$plain")"

# ---- what a record holds ------------------------------------------------------------------------
check "the record of lemmas does not begin 'shard-proved 1', 'module lemmas'" same "$(head -2 "$K/lemmas.checked" | paste -sd'|')" "shard-proved 1|module lemmas"
check "the record of lemmas does not name its file by sha256sum's digest" grep -qxF "$(named "$R/lemmas.shard" lemmas.shard)" "$K/lemmas.checked"
check "the record of lemmas does not name its sidecar by sha256sum's digest" grep -qxF "$(named "$R/lemmas.auto.shard" lemmas.auto.shard)" "$K/lemmas.checked"
for f in lemmas.shard lemmas.auto.shard uses.shard; do
  check "the record of uses does not name $f by sha256sum's digest" grep -qxF "$(named "$R/$f" $f)" "$K/uses.checked"
done
check "the record of uses does not say its sidecar was absent" grep -qxF "absent uses.auto.shard" "$K/uses.checked"
check "the record of bits does not name the base by its path and a digest" grep -qE '^file [0-9]+ [0-9a-f]{64} ast/base\.shard$' "$K/bits.checked"
check "the record of lemmas names other theorems than the eight accepted on Lean's axioms alone: $(thms "$K/lemmas.checked")" same "$(thms "$K/lemmas.checked")" "lemmas.down_two lemmas.em_again lemmas.ext_again lemmas.le_again lemmas.le_help lemmas.le_trans3 lemmas.one_lt_two lemmas.true_again"
check "the record of uses names other theorems than its three: $(thms "$K/uses.checked")" same "$(thms "$K/uses.checked")" "uses.cites_def uses.em_twice uses.le_twice"
check "the axioms the record states for le_help, true_again, ext_again, em_again are not none, propext, Quot.sound, all three" same "$(mask "$K/lemmas.checked" lemmas.le_help) $(mask "$K/lemmas.checked" lemmas.true_again) $(mask "$K/lemmas.checked" lemmas.ext_again) $(mask "$K/lemmas.checked" lemmas.em_again)" "0 1 2 7"
check "the record does not state, after le_again, the lemma its proof cites" same "$(grep -A1 '^thm .* lemmas\.le_again$' "$K/lemmas.checked" | tail -1)" "uses lemmas.le_help"

# ---- a record that no longer stands: the file read whole, its record written again ------------
echo ";; a comment more" >> "$R/lemmas.shard"
out=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "after a byte added to lemmas the load exits $rc, or prints other records" [ "$rc" = 0 -a "$(records "$out")" = "$(records "$plain")" ]
check "after a byte added to lemmas, lemmas and its importer are not read whole and bits by its record: $(files_line "$out")" has "$out" "$(took 1 1)"
check "the record of lemmas does not name the file as it is now" grep -qxF "$(named "$R/lemmas.shard" lemmas.shard)" "$K/lemmas.checked"
printf '%s\n' "(sidecar 3 2)" > "$R/bits.auto.shard"
out=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "after a sidecar created for bits the load exits $rc, or prints other records" [ "$rc" = 0 -a "$(records "$out")" = "$(records "$plain")" ]
check "after a sidecar created for bits, bits is not read whole and the other two by their records: $(files_line "$out")" has "$out" "$(took 11 2)"
head -n -1 "$K/uses.checked" > "$K/cut" && mv "$K/cut" "$K/uses.checked"
out=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "on a record of uses cut short the load exits $rc, or prints other records" [ "$rc" = 0 -a "$(records "$out")" = "$(records "$plain")" ]
check "on a record of uses cut short, uses is not read whole and the other two by their records: $(files_line "$out")" has "$out" "$(took 9 2)"
check "the record of uses was not written again whole" grep -q '^end [0-9]*$' "$K/uses.checked"

# ---- a proof broken in a recorded file ----------------------------------------------------------
cp "$R/uses.shard" "$T/uses.good"
sed -i 's/(exact (le_again a b h))/(exact (le_again b a h))/' "$R/uses.shard"
out=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "a proof broken in uses: the load exits 0" [ "$rc" != 0 ]
check "a proof broken in uses: le_twice is accepted" hasnt "$out" '^ACCEPT uses\.le_twice '
check "a proof broken in uses: the two files under it are not read by their records: $(files_line "$out")" has "$out" "$(took 9 2)"
check "the load that failed in uses wrote a record of the broken file" hasnt "$(cat "$K/uses.checked")" "$(named "$R/uses.shard" uses.shard)"
out=$(load --root "$R" $INIT --proved "$K" $roots); rc=$?
check "the load after it exits 0" [ "$rc" != 0 ]
check "the load after it accepts le_twice" hasnt "$out" '^ACCEPT uses\.le_twice '
check "the load after it does not read uses whole again: $(files_line "$out")" has "$out" "$(took 9 2)"
cp "$T/uses.good" "$R/uses.shard"

# ---- another instance budget: no record stands --------------------------------------------------
out=$(load --root "$R" $INIT --instance-budget 512 --proved "$K" $roots); rc=$?
check "under another instance budget the load exits $rc, or prints other records" [ "$rc" = 0 -a "$(records "$out")" = "$(records "$plain")" ]
check "under another instance budget a record stood: $(files_line "$out")" hasnt "$out" '^FILES: '

# ---- a file that sees a view, a sealed directory, and the link ----------------------------------
V=$T/v; cp -r v3/pins/kept "$V"; KV=$T/kv; mkdir "$KV"
printf '%s\n' '(use Init Nat)' '(theorem le_plain ((a Nat) (b Nat) (h (< a b))) (<= a b) (exact (Nat.le_of_lt h)))' > "$V/facts.shard"
printf '%s\n' '(import "facts.shard")' '(import "lib")' '(use Init Eq Nat)' '(use lib)' '(theorem seen ((a Nat) (b Nat) (h (< a b))) (<= a b) (exact (Nat.le_of_lt h)))' '(theorem t ((s Stack)) (Eq s s) (exact (stack_refl s)))' > "$V/seer.shard"
linked=$(load --root "$V" $INIT --link "$V/seer.shard" "$V/lib"); rc=$?
check "a file that sees a view does not link beside the view's directory (exit $rc)" [ "$rc" = 0 ]
check "the link without --proved makes no LINK record of the theorem that rests on the view" grep -q '^LINK seer\.t ' <<< "$linked"
out=$(load --root "$V" $INIT --proved "$KV" --link "$V/seer.shard" "$V/lib"); rc=$?
check "the first load with --proved and --link, which takes nothing by a record, exits $rc or prints other records" [ "$rc" = 0 -a "$(records "$out")" = "$(records "$linked")" ]
check "a record was written of a file that sees a view, or of a file inside a sealed directory, or none of the plain file under them: $(ls "$KV" | paste -sd' ')" same "$(ls "$KV" | paste -sd' ')" "facts.checked"
out=$(load --root "$V" $INIT --proved "$KV" --link "$V/seer.shard" "$V/lib"); rc=$?
check "the link of a load that took a theorem by a record exits 0" [ "$rc" != 0 ]
check "the link of a load that took a theorem by a record is not refused link_proved" grep -q "^LOAD-ERROR $KV link_proved: " <<< "$out"
check "the link of a load that took a theorem by a record made a LINK record" hasnt "$out" '^LINK '
check "the load took nothing by a record before that link: $(files_line "$out")" has "$out" "$(took 1 1)"

# ---- a library file by its records --------------------------------------------------------------
KS=$T/ks; mkdir "$KS"
whole=$(load --root v3 $INIT --proved "$KS" v3/std/tie/init_string.shard); rw=$?
by=$(load --root v3 $INIT --proved "$KS" v3/std/tie/init_string.shard); rb=$?
check "v3/std/tie/init_string.shard: the load that records exits $rw, the load by records $rb" [ "$rw" = 0 -a "$rb" = 0 ]
check "v3/std/tie/init_string.shard: the load by records does not take theorems of three files: $(files_line "$by")" grep -qx "FILES: [1-9][0-9]* theorems of 3 files by statement, their proofs checked when the files' records were written" <<< "$(files_line "$by")"
check "v3/std/tie/init_string.shard: the two loads' records differ: $(diff <(records "$by") <(records "$whole") | head -3 | cut -c1-200)" same "$(records "$by")" "$(records "$whole")"

# ---- a file that holds a string literal, the library's text -------------------------------------
KT=$T/kt; mkdir "$KT"
TX="--std-root v3"
first=$(load --root "$R" $INIT $TX --proved "$KT" "$R/texts.shard"); r1=$?
second=$(load --root "$R" $INIT $TX --proved "$KT" "$R/texts.shard"); r2=$?
check "a file that holds a literal as the library's text: the load that records exits $r1, the next $r2: $(grep -m2 -E '^(REFUSE|ERROR|READ-ERROR|LOAD-ERROR|PENDING) ' <<< "$first" | cut -c1-200)" [ "$r1" = 0 -a "$r2" = 0 ]
check "a file that holds a literal as the library's text: a record is written of a file that sees a view: $(ls "$KT")" [ -z "$(ls "$KT")" ]
check "a file that holds a literal as the library's text: the next load takes a theorem by statement: $(files_line "$second")" hasnt "$second" '^FILES: '
check "a file that holds a literal as the library's text: its theorem is not checked by both loads" [ "$(grep -c '^ACCEPT texts.hi_size ' <<< "$first")" = 1 -a "$(grep -c '^ACCEPT texts.hi_size ' <<< "$second")" = 1 ]

# ---- beside a flag that asks for what a record does not hold ------------------------------------
for flag in "--kept $T/kk" "--unchecked"; do
  out=$(load --root "$R" $INIT --proved "$K" $flag $roots); rc=$?
  check "--proved beside $flag is not refused by the command (exit $rc): $(head -1 <<< "$out" | cut -c1-120)" [ "$rc" = 2 -a "$(grep -c '^load: --proved is a plain checked load' <<< "$out")" = 1 ]
done
echo "proved_test: $n checks, $fail failed"
exit $fail
