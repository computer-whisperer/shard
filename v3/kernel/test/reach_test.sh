#!/usr/bin/env bash
# v3/kernel/test/reach_test.sh — LINKED BY REACH (docs/LANGUAGE.md, "Views"; loader.shard, LINK
# BY REACH). A program that leaves a load is linked by what it reaches: the implementation
# behind each view a function within reach still stands at is checked on its own and its
# programs taken, and no command line names its directory. On v3/pins/reach:
#   - a run links what the ENTRY reaches — a view's implementation, and the implementation
#     behind the view that one consumes — and nothing else: a view the file imports and the
#     entry does not reach is never checked, though its implementation does not check;
#   - the directories named beside the file, in any order, change nothing;
#   - a load that only checks reads no implementation, and its theorem rests on the view;
#   - a dump and an emit print EVERY program, so every view is asked for: the one that does
#     not check is the load's failure; without it the text is the one a load with the
#     directories named gives, and the emit says what it linked;
#   - an entry that reaches a view whose implementation does not check: nothing runs;
#   - the check is a CHECK: an implementation whose requirement's proof does not hold fails a
#     run by the load that checks, and the reading of programs alone, which passes proofs
#     over, runs it;
#   - in a load that keeps checks the check is the kept one, made once and used after.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "reach_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"
OUT=$(mktemp -d); KEPT=$(mktemp -d)
trap 'rm -rf "$OUT" "$KEPT"' EXIT
fail=0; checks=0
bad() { echo "reach_test: $*"; fail=$((fail+1)); }
load() { "$EVAL" direct v3/tools/load.shard --root v3 $INIT "$@"; }
P=v3/pins/reach
ENTRY=pins.reach.main.main

# ---- a run: what the entry reaches, and no more; the directories named or not, in any order ----
for u in "" --unchecked; do
  for roots in "$P/main.shard" "$P/main.shard $P/good" "$P/good $P/main.shard" "$P/inner $P/main.shard $P/good"; do
    load $u --run $ENTRY $roots > "$OUT/run.txt" 2>&1; rc=$?
    checks=$((checks+1)); [ "$rc" = 42 ] || { bad "run ${u:-checked} of [$roots]: exit $rc, not 42"; head -4 "$OUT/run.txt" | cut -c1-240; }
  done
done
# ---- a load that only checks reads no implementation --------------------------------------------
load "$P/main.shard" > "$OUT/plain.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q 'refused 0 .*errors 0$' "$OUT/plain.txt" || bad "the plain load is not clean (exit $rc)"
checks=$((checks+1)); if grep -qE '^(REACH|IMPL|DISCHARGE|KEPT) ' "$OUT/plain.txt"; then bad "a load that only checks read an implementation"; grep -E '^(REACH|IMPL|DISCHARGE|KEPT) ' "$OUT/plain.txt" | head -3; fi
checks=$((checks+1)); grep -q '^ACCEPT pins\.reach\.main\.answer_is .*params=.*pins\.reach\.good\.twice' "$OUT/plain.txt" || bad "the consumer's theorem does not rest on the view's parameters"
# ---- a dump asks for every view: the one that does not check fails the load --------------------
for u in "" --unchecked; do
  load $u --dump "$P/main.shard" > "$OUT/dump.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 2 ] && grep -qx 'REACH pins/reach/bad' "$OUT/dump.txt" && grep -q 'impl_missing_fn' "$OUT/dump.txt" || { bad "dump ${u:-checked}: not failed on the view whose implementation does not check (exit $rc)"; grep -E '^(REACH|IMPL-ERROR|LOAD:)' "$OUT/dump.txt" | head -5 | cut -c1-240; }
done
# ---- an entry that reaches it: nothing runs ------------------------------------------------------
load --run pins.reach.fails.main "$P/fails.shard" > "$OUT/fails.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 2 ] && grep -qx 'REACH pins/reach/bad' "$OUT/fails.txt" && grep -q 'impl_missing_fn' "$OUT/fails.txt" || { bad "a run that reaches an implementation that does not check: exit $rc"; head -5 "$OUT/fails.txt" | cut -c1-240; }
# ---- the check is a check: a proof of the implementation that does not hold fails the run -------
load --run pins.reach.proof.main "$P/proof.shard" > "$OUT/proof.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 2 ] && grep -qx 'REACH pins/reach/wrong' "$OUT/proof.txt" && grep -q '^IMPL READ-ERROR pins/reach/wrong/wrong.shard rfl_failed' "$OUT/proof.txt" && grep -q '^IMPL-ERROR pins\.reach\.wrong\.off_is ' "$OUT/proof.txt" || { bad "a run that reaches an implementation whose proof does not hold: exit $rc"; grep -E '^(REACH|IMPL|LOAD:)' "$OUT/proof.txt" | head -5 | cut -c1-240; }
load --unchecked --run pins.reach.proof.main "$P/proof.shard" > "$OUT/proof_u.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 42 ] || bad "the reading of programs alone, which passes proofs over: exit $rc, not 42"
# ---- every program linked: the text of a load with the directories named, and what an emit says --
for u in "" --unchecked; do
  load $u --dump "$P/clean.shard" > "$OUT/d1.txt" 2>&1; r1=$?
  load $u --dump "$P/clean.shard" "$P/good" "$P/inner" > "$OUT/d2.txt" 2>&1; r2=$?
  checks=$((checks+1)); [ "$r1" = 0 ] && [ "$r2" = 0 ] && cmp -s "$OUT/d1.txt" "$OUT/d2.txt" && grep -q '^fn plus ' "$OUT/d1.txt" && grep -q '^fn twice ' "$OUT/d1.txt" && ! grep -q '^sig ' "$OUT/d1.txt" || { bad "dump ${u:-checked}: not the text of the load with the directories named (exit $r1, $r2)"; diff "$OUT/d1.txt" "$OUT/d2.txt" | head -4 | cut -c1-200; }
done
mkdir -p "$OUT/emit" "$OUT/emit1" "$OUT/emit2"
load --emit "$OUT/emit" "$P/clean.shard" > "$OUT/emit.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && [ "$(grep '^REACH ' "$OUT/emit.txt" | tr '\n' ' ')" = "REACH pins/reach/good REACH pins/reach/inner " ] && grep -q '^EMIT: ' "$OUT/emit.txt" || { bad "the emit does not say the two directories it linked, the consumed one after (exit $rc)"; grep -E '^(REACH|EMIT|LOAD)' "$OUT/emit.txt" | head -5 | cut -c1-240; }
# ---- a load that keeps checks: the kept check, made once and used after ------------------------
load --kept "$KEPT" --emit "$OUT/emit1" "$P/clean.shard" > "$OUT/k1.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q '^KEPT pins/reach/good checked: no record' "$OUT/k1.txt" && grep -q '^KEPT pins/reach/inner checked: no record' "$OUT/k1.txt" || { bad "the first load that keeps checks did not check and keep the two (exit $rc)"; grep -E '^(REACH|KEPT|EMIT|LOAD)' "$OUT/k1.txt" | head -6 | cut -c1-240; }
checks=$((checks+1)); [ -s "$KEPT/pins.reach.good.kept" ] && [ -s "$KEPT/pins.reach.inner.kept" ] || { bad "the kept records are not those of the two directories reached"; ls "$KEPT"; }
load --kept "$KEPT" --emit "$OUT/emit2" "$P/clean.shard" > "$OUT/k2.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -qx 'KEPT pins/reach/good used' "$OUT/k2.txt" && grep -qx 'KEPT pins/reach/inner used' "$OUT/k2.txt" || { bad "the second load that keeps checks did not use the records (exit $rc)"; grep -E '^(REACH|KEPT|EMIT|LOAD)' "$OUT/k2.txt" | head -6 | cut -c1-240; }
checks=$((checks+1)); diff -r "$OUT/emit" "$OUT/emit1" > /dev/null && diff -r "$OUT/emit1" "$OUT/emit2" > /dev/null || bad "the C text is not the same with a kept check, made or used, as without"
load --kept "$KEPT" --run $ENTRY "$P/main.shard" > "$OUT/k3.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 42 ] && [ ! -e "$KEPT/pins.reach.bad.kept" ] || bad "a run that keeps checks: exit $rc, or the view it does not reach was checked"
echo "reach_test: $checks checks, $fail failed"
exit $fail
