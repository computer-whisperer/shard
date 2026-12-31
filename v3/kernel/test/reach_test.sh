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
#   - in a load that keeps checks the check is the kept one, made once and used after;
#   - ONE IDENTITY, ONE PROGRAM (v3/pins/reach/ident): two files that construct one identity,
#     one read by the consumer and the other only by an implementation's check, are refused
#     where their programs would be joined — a run, a dump, a load that names the directory
#     in either order —, and nothing runs; the load of the consumer alone, which joins
#     nothing, is clean; and what IS one program is not refused: a file both lines read, an
#     instance of a template such a file took, a constant of Lean's library each gave a
#     program. A function stands under a view's sig only from the check of that view: not
#     from a file whose path spells the view's module (ident/fd), not from a file of the
#     view's directory read as a root (ident/in) or by another directory's check
#     (ident/nest). A constructor's identity is held like a function's (ident/ct). And two
#     views that state one sig identity are two sigs (ident/two).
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
  checks=$((checks+1)); [ "$r1" = 0 ] && [ "$r2" = 0 ] && cmp -s "$OUT/d1.txt" "$OUT/d2.txt" && grep -q '^fn pins\.reach\.inner\.plus ' "$OUT/d1.txt" && grep -q '^fn pins\.reach\.good\.twice ' "$OUT/d1.txt" && ! grep -q '^sig ' "$OUT/d1.txt" || { bad "dump ${u:-checked}: not the text of the load with the directories named (exit $r1, $r2)"; diff "$OUT/d1.txt" "$OUT/d2.txt" | head -4 | cut -c1-200; }
done
mkdir -p "$OUT/emit" "$OUT/emit1" "$OUT/emit2"
load --emit "$OUT/emit" "$P/clean.shard" > "$OUT/emit.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && [ "$(grep '^REACH ' "$OUT/emit.txt" | tr '\n' ' ')" = "REACH std/uint REACH std/list REACH std/bytearray REACH std/string REACH pins/reach/good REACH pins/reach/inner " ] && grep -q '^EMIT: ' "$OUT/emit.txt" || { bad "the emit does not say the directories it linked — the library's four under the host file's functions, then the pin's two, the consumed one after (exit $rc)"; grep -E '^(REACH|EMIT|LOAD)' "$OUT/emit.txt" | head -5 | cut -c1-240; }
# ---- a load that keeps checks: the kept check, made once and used after ------------------------
load --kept "$KEPT" --emit "$OUT/emit1" "$P/clean.shard" > "$OUT/k1.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q '^KEPT pins/reach/good checked: no record' "$OUT/k1.txt" && grep -q '^KEPT pins/reach/inner checked: no record' "$OUT/k1.txt" || { bad "the first load that keeps checks did not check and keep the two (exit $rc)"; grep -E '^(REACH|KEPT|EMIT|LOAD)' "$OUT/k1.txt" | head -6 | cut -c1-240; }
checks=$((checks+1)); [ -s "$KEPT/pins.reach.good.kept" ] && [ -s "$KEPT/pins.reach.inner.kept" ] || { bad "the kept records are not those of the two directories reached"; ls "$KEPT"; }
load --kept "$KEPT" --emit "$OUT/emit2" "$P/clean.shard" > "$OUT/k2.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -qx 'KEPT pins/reach/good used' "$OUT/k2.txt" && grep -qx 'KEPT pins/reach/inner used' "$OUT/k2.txt" || { bad "the second load that keeps checks did not use the records (exit $rc)"; grep -E '^(REACH|KEPT|EMIT|LOAD)' "$OUT/k2.txt" | head -6 | cut -c1-240; }
checks=$((checks+1)); diff -r "$OUT/emit" "$OUT/emit1" > /dev/null && diff -r "$OUT/emit1" "$OUT/emit2" > /dev/null || bad "the C text is not the same with a kept check, made or used, as without"
load --kept "$KEPT" --run $ENTRY "$P/main.shard" > "$OUT/k3.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 42 ] && [ ! -e "$KEPT/pins.reach.bad.kept" ] || bad "a run that keeps checks: exit $rc, or the view it does not reach was checked"
# ---- one identity, one program -------------------------------------------------------------------
I=$P/ident
DUP='duplicate_name: pins\.reach\.ident\.a\.b\.f'
for u in "" --unchecked; do
  load $u --run pins.reach.ident.main.main "$I/main.shard" > "$OUT/id_run.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 2 ] && grep -q "^LOAD-ERROR .* $DUP" "$OUT/id_run.txt" || { bad "run ${u:-checked}: two files that construct one identity, one read by the implementation alone, were linked (exit $rc)"; grep -E '^(REACH|LOAD)' "$OUT/id_run.txt" | head -4 | cut -c1-240; }
  load $u --dump "$I/main.shard" > "$OUT/id_dump.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 2 ] && grep -q "^LOAD-ERROR .* $DUP" "$OUT/id_dump.txt" && ! grep -q '^fn ' "$OUT/id_dump.txt" || { bad "dump ${u:-checked}: the two were linked and printed (exit $rc)"; grep -E '^(REACH|LOAD)' "$OUT/id_dump.txt" | head -4 | cut -c1-240; }
  for roots in "$I/main.shard $I/w" "$I/w $I/main.shard"; do
    load $u $roots > "$OUT/id_named.txt" 2>&1; rc=$?
    checks=$((checks+1)); [ "$rc" != 0 ] && grep -q "LOAD-ERROR .* $DUP" "$OUT/id_named.txt" || { bad "load ${u:-checked} of [$roots]: the two were not refused (exit $rc)"; grep -E 'ERROR|^LOAD' "$OUT/id_named.txt" | head -4 | cut -c1-240; }
  done
  for t in "ok 11" "real 12" "inst 25"; do
    set -- $t
    load $u --run pins.reach.ident.$1.main "$I/$1.shard" > "$OUT/id_$1.txt" 2>&1; rc=$?
    checks=$((checks+1)); [ "$rc" = "$2" ] || { bad "run ${u:-checked} of ident/$1.shard: exit $rc, not $2"; grep -E 'ERROR|^LOAD' "$OUT/id_$1.txt" | head -4 | cut -c1-240; }
  done
done
# each of these five has a root of its own, the library under v3
loadr() { local root=$1; shift; "$EVAL" direct v3/tools/load.shard --root "$root" --std-root v3 $INIT "$@"; }
for u in "" --unchecked; do
  for c in "fd m.main w\.w_n fd/m.shard" "in w.main w\.w_n in/w/tool.shard" "nest m.main w\.w_n nest/w/inner nest/m.shard" "ct m.main a\.b\.T\.A ct/m.shard" "two m.main w\.inner\.g two/m.shard"; do
    set -- $c; r=$1; e=$2; id=$3; shift 3; roots=""; for f in "$@"; do roots="$roots $I/$f"; done
    loadr "$I/$r" $u --run $e $roots > "$OUT/id_$r.txt" 2>&1; rc=$?
    checks=$((checks+1)); [ "$rc" = 2 ] && grep -q "LOAD-ERROR .* duplicate_name: $id" "$OUT/id_$r.txt" || { bad "run ${u:-checked} of ident/$r: two declarations under one identity were linked (exit $rc)"; grep -E 'ERROR|^LOAD' "$OUT/id_$r.txt" | head -4 | cut -c1-240; }
  done
  loadr "$I/nest" $u --run m.main "$I/nest/m.shard" > "$OUT/id_nest1.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 41 ] || { bad "run ${u:-checked} of ident/nest/m.shard alone: exit $rc, not 41"; grep -E 'ERROR|^LOAD' "$OUT/id_nest1.txt" | head -4 | cut -c1-240; }
done
load "$I/main.shard" > "$OUT/id_plain.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q 'refused 0 .*errors 0$' "$OUT/id_plain.txt" || bad "the load of the consumer alone, which joins nothing, is not clean (exit $rc)"
echo "reach_test: $checks checks, $fail failed"
exit $fail
