#!/usr/bin/env bash
# v3/compile/test/seam_link.sh — A PROGRAM AND A LIBRARY BEHIND A VIEW, each built on its own
# with no proof written, and linked: `tell` (v3/compile/examples/tell/), which is `say` with no
# code for a string's length — it calls the string-length library's function as its second
# outside function — and that library, a directory with a view (examples/tell/strlen/).
# Held here:
#  (1) the claim and the library's directory alone: nothing refused; the program's three ties,
#      its file's theorem and the library's law pending — no proof of any is in the tree —;
#      what the view proves of the library's code linked rests on the law, a parameter; and no
#      file of the program names the library's code;
#  (2) the four programs load checked against the toolchain's view and build;
#  (3) THE LIBRARY'S BUILD (strlen_build.shard, v3/compile/lib_build.shard): its directory
#      checked against its view, the law's proof found by the walk, K's accept on Lean's axioms
#      and the kernel's view, the law discharged;
#  (4) a library whose code is WRONG (test/badlen/, counting two a byte) under the same law:
#      its build leaves the law open and fails;
#  (5) THE PROGRAM'S BUILD ALONE (tell_build.shard), the caller's half: the facts of the
#      meaning, each tie on the kernel's view and the platform module's and no more — of the
#      library a tie has a hypothesis, not a parameter —, and the theorem of the LINKED file
#      (v3/compile/x86/file.shard) accepted on Lean's axioms, those two views and the
#      library's law, parameters. ASKED FOR THE FILE IT WRITES NONE and exits 1: its theorem
#      says what the file does IF the laws hold;
#  (6) THE LINK (tell_link.shard), THE SESSION THAT WRITES THE EXECUTABLE: the program's build
#      and the check of three directories in one session — the kernel's view (v3/os/world),
#      the platform module's (v3/compile/plat/io) and the library's —, K's check of every
#      theorem once more where each law is its proof — the file's accepted on Lean's axioms
#      and NO parameter — and, after that record, the file's bytes accepted and written;
#  (7) the file's cases: `tell`'s meaning is `say`'s, so `say`'s cases (cases.sh) and its
#      theorem's right side (says.shard) — on the model and (8) on the processor;
#  (9) THE PROGRAM LINKED WITH THE WRONG LIBRARY (test/badtell_claim.shard,
#      test/badtell_link.shard): K accepts the file's theorem on the library's law — it is
#      true, the law being false of the code —, the library's check leaves the law open, the
#      link leaves the theorem on that law, and NO FILE IS WRITTEN: exit 1.
# An executable exists only where K holds its theorem with no parameter left: (5) and (9) are
# the two ways one could be written of a conditional theorem, and each is refused.
# NATIVE ONLY, after `v3/build.sh --all`; run by claim_build.sh as its program `tell` (so by
# v3/test.sh under V3_NATIVE=1 and CI's `native` job). Four builds, half a minute each on
# the kept checks of the toolchain's two views; the runs 10 s, 10 s, 95 s, 135 s and 140 s; the
# largest, the link's, holds 16 GB. Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
NAME=tell_build
WAY=${V3_CLAIM_WAY:-replay}
case $WAY in
  replay) FLAG=();;
  find) FLAG=(--find);;
  fill) FLAG=(--fill);;
  *) echo "$0: V3_CLAIM_WAY is replay (the default), find or fill, not $WAY"; exit 2;;
esac
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/seam_link.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
C=v3/compile
E=$C/examples/tell
M=compile.examples.tell
L=$M.strlen
LOAD=(v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX")
P=say   # the meaning: cases.sh and says.shard are asked for `say`
MODEL="$OUT/model"
RUN=("$MODEL")
SAYS=("${LOAD[@]}" --run compile.test.says.main $C/test/says.shard v3/os/world v3/std/text -- say)
# the views every session here rests on beside the library's own: the kernel's and the
# platform module's
VIEWS="v3/os/world $C/plat/io"
TIES="tell_at_tie0 tell_at_tie1 tell_at_tie2"
FACTS="say_line_stops say_status say_each_stops"
# of a record's line: its axioms are Lean's three and, where given, the names after it; a
# line that is not there has none
lean_only() { # LINE [ALLOWED…]
  local line=$1 axs other a; shift
  local allowed=(-e propext -e Quot.sound -e Classical.choice)
  for a in "$@"; do allowed+=(-e "$a"); done
  [ -n "$line" ] || return 1
  axs=$(echo "$line" | sed -E 's/.* axioms=([^ ]*) params=.*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x "${allowed[@]}" | tr '\n' ' ')
  [ -z "${other// /}" ]
}
# of a record's line: beyond Lean's three axioms it rests on the views alone, as axioms and as
# parameters — the kernel's (os.world.…), the platform module's two laws — and the names given
views_only() { # LINE [ALLOWED…]
  local line=$1 names other a; shift
  local allowed=(-e propext -e Quot.sound -e Classical.choice -e compile.plat.io.wl_at_tie0 -e compile.plat.io.rl_at_tie)
  for a in "$@"; do allowed+=(-e "$a"); done
  [ -n "$line" ] || return 1
  names=$(echo "$line" | sed -E 's/.* axioms=([^ ]*) params=([^ ]*).*/\1,\2/')
  other=$(echo "$names" | tr ',' '\n' | grep -v '^os\.world\.' | grep -v -x "${allowed[@]}" | tr '\n' ' ')
  [ -z "${other// /}" ]
}
# and one of its parameters is the name given
on_param() { echo "$1" | sed -E 's/.* params=([^ ]*).*/,\1,/' | grep -q ",$2,"; }

# ---- (1) the claim and the library's directory alone
"${LOAD[@]}" $E/tell_claim.shard $E/strlen > "$OUT/claim.txt" 2>&1
checks=$((checks+1)); grep -q "^LOAD: .* refused 0  pending 5 .* errors 0\$" "$OUT/claim.txt" || { bad "the claim and the library alone are not 0 refused, 5 pending, 0 errors"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/claim.txt" | head -5 | cut -c1-300; }
for t in $TIES tell_file_ends; do
  checks=$((checks+1)); grep -q "^PENDING $M.tell_claim.$t auto_missing" "$OUT/claim.txt" || bad "$t is not pending in the claim alone"
done
checks=$((checks+1)); grep -q "^IMPL PENDING $L.count_tied auto_missing" "$OUT/claim.txt" || bad "the library's law is not pending in a load of its directory: a proof of it is written"
checks=$((checks+1)); grep -qx "DISCHARGE $L.count_tied pending" "$OUT/claim.txt" || bad "the library's law is not recorded pending"
l=$(grep "^ACCEPT $L.count_linked " "$OUT/claim.txt")
checks=$((checks+1)); views_only "$l" "$L.count_tied" && on_param "$l" "$L.count_tied" || bad "what the view proves of the library's code linked does not rest on the law, and beside it on the kernel's view alone"
checks=$((checks+1)); [ "$(cat $E/tell_ir.shard $E/tell_claim.shard $E/tell_build.shard | grep -c 'strlen_code0\|strlen/strlen')" = 0 ] || bad "a file of the program names the library's code or its implementation"

# ---- (2) the four programs: loaded checked against the view, built natively
s=$(date +%s)
for src in $E/strlen_build $E/tell_build $E/tell_link $C/test/badtell_link; do
  b=$(basename $src)
  v3/build.sh $src.shard "$OUT/${b}_prog" --native --root v3 > "$OUT/$b.build.txt" 2>&1; rc=$?
  checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$OUT/${b}_prog" ]; } || { bad "$b did not build (exit $rc)"; tail -5 "$OUT/$b.build.txt" | cut -c1-300; }
done
b=$(( $(date +%s) - s ))

# ---- (3) the library's build
s=$(date +%s)
"$OUT/strlen_build_prog" v3 "$EXPORT" "$INDEX" $E/strlen --find > "$OUT/lib.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the library's build failed (exit $rc)"; grep -E 'LEFT OPEN|PENDING|REFUSE|ERROR|^library|stopped' "$OUT/lib.txt" | head -8 | cut -c1-300; }
checks=$((checks+1)); grep -qx "question 0: filled by the walk" "$OUT/lib.txt" || bad "the law's proof is not filled by the walk"
checks=$((checks+1)); grep -q "^IMPL ACCEPT $L.count_tied " "$OUT/lib.txt" || bad "K did not accept the library's law"
checks=$((checks+1)); views_only "$(grep "^IMPL ACCEPT $L.count_tied " "$OUT/lib.txt")" && ! grep "^IMPL ACCEPT $L.count_tied " "$OUT/lib.txt" | grep -q 'compile\.plat\.io' || bad "the library's law rests on more than Lean's axioms and the kernel's view"
checks=$((checks+1)); grep -qx "DISCHARGE $L.count_tied proved" "$OUT/lib.txt" || bad "the library's law is not discharged"
checks=$((checks+1)); grep -qx "library $L: failures of the session: 0; laws left pending: 0" "$OUT/lib.txt" || bad "the library's build does not end with no failure and no law pending"

# ---- (4) a library whose code is wrong, under the same law: its own build finds it
"$OUT/strlen_build_prog" v3 "$EXPORT" "$INDEX" $C/test/badlen --find > "$OUT/badlib.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 1 ] || bad "the build of a library whose code is wrong exits $rc, not 1"
checks=$((checks+1)); grep -qx "question 0: LEFT OPEN" "$OUT/badlib.txt" || bad "the wrong library's law is not left open"
checks=$((checks+1)); grep -qx "DISCHARGE compile.test.badlen.count_tied pending" "$OUT/badlib.txt" || bad "the wrong library's law is not recorded pending"
checks=$((checks+1)); [ "$(grep -c "^IMPL ACCEPT compile.test.badlen.count_tied " "$OUT/badlib.txt")" = 0 ] || bad "K accepted the law of a library whose code is wrong"

# ---- (5) the program's build alone: the caller's half, and no file
ok() { # NAME: accepted, on Lean's axioms and the kernel's and the platform module's views — in $REC
  local t=$1
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$REC" || bad "K did not accept $t"
  checks=$((checks+1)); views_only "$(grep "^K: ACCEPT $t " "$REC")" || bad "$t rests on more than Lean's axioms and the two views"
}
closed() { # NAME: the link's record of it on Lean's axioms alone and no parameter — in $REC
  local t=$1
  checks=$((checks+1)); grep "^LINK $t " "$REC" | grep -q ' params=$' || { bad "the link does not hold $t on no parameter"; grep "^LINK $t " "$REC" | cut -c1-200; }
  checks=$((checks+1)); lean_only "$(grep "^LINK $t " "$REC")" || bad "linked, $t rests on more than Lean's axioms"
}
clean() { # FILE WHAT: no refusal, error, question left or fact not made
  checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|^IMPL-ERROR|LEFT OPEN|NO FACT MADE|^no fact stated' "$1")" = 0 ] || { bad "$2 has a refusal, an error, a question left or a fact not made"; grep -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN|NO FACT MADE|^no fact stated' "$1" | head -5 | cut -c1-300; }
}
T=$M.tell_claim.tell_file_ends
F="$OUT/tell"
REC="$OUT/run.txt"
"$OUT/tell_build_prog" v3 "$EXPORT" "$INDEX" $E/tell_claim.shard --find --write "$OUT/tell_alone" > "$REC" 2>&1; rc=$?
checks=$((checks+1)); [ "$(grep -c '^fact: ' "$REC")" = "$(echo $FACTS | wc -w)" ] || { bad "the facts stated are not $FACTS"; grep '^fact: ' "$REC" | cut -c1-120; }
k=0
for t in $FACTS $TIES; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$REC" || bad "question $k ($t) is not filled by the walk"
  ok $M.tell_claim.$t
  k=$((k+1))
done
# the file's theorem: filled, accepted, and resting on the library's law and on nothing else
checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$REC" || bad "question $k (tell_file_ends) is not filled by the walk"
checks=$((checks+1)); grep -q "^K: ACCEPT $T " "$REC" || bad "K did not accept tell_file_ends"
checks=$((checks+1)); views_only "$(grep "^K: ACCEPT $T " "$REC")" "$L.count_tied" || bad "tell_file_ends rests on more than Lean's axioms, the two views and the library's law"
checks=$((checks+1)); on_param "$(grep "^K: ACCEPT $T " "$REC")" "$L.count_tied" && on_param "$(grep "^K: ACCEPT $T " "$REC")" compile.plat.io.wl_at_tie0 || bad "tell_file_ends does not rest on the library's law and the platform module's, as parameters"
clean "$REC" "the program's build"
checks=$((checks+1)); grep -qx "module $M.tell_claim: closed; failures of the session: 0" "$REC" || bad "the module $M.tell_claim did not close in a session with no failure"
# and no file: the theorem is conditional on the law, which this session has not proven
checks=$((checks+1)); [ "$rc" = 1 ] || bad "the program's build alone, asked for the file, exits $rc, not 1"
checks=$((checks+1)); grep "^no file written: $T rests on a parameter, a library's law (" "$REC" | grep -q "$L.count_tied.*): a file is written where the link leaves none\$" || { bad "the program's build alone does not say why it writes no file"; grep -E '^no file|^written|^file of' "$REC" | cut -c1-300; }
checks=$((checks+1)); [ "$(grep -c -E '^written: |^file of ' "$REC")" = 0 ] || bad "the program's build alone read or wrote a file of a conditional theorem"
checks=$((checks+1)); [ ! -e "$OUT/tell_alone" ] || bad "the program's build alone wrote a file of a conditional theorem"
r=$(( $(date +%s) - s ))

# ---- (6) the link in the logic, the session that writes the file: the theorem on no
# parameter, then the bytes
s=$(date +%s)
REC="$OUT/link.txt"
# THE LINK'S WAY (claim_build.sh, V3_CLAIM_WAY): with nothing said it REPLAYS — the claim's kept
# proofs, the platform module's and the library's, each beside its own source —; asked to find
# it searches as the steps above do; asked to fill (v3/compile/fill.sh tell) it writes the
# claim's kept proofs and no library's. The steps above and (9) are asked to find whatever
# the way: they are the test of what a walk finds, and leaves, at a seam
KEPT=$E/tell_claim.kept.auto.shard
kept0=$(sha256sum $KEPT $E/strlen/strlen.kept.auto.shard $C/plat/io/io.kept.auto.shard 2>&1 | sha256sum)
"$OUT/tell_link_prog" v3 "$EXPORT" "$INDEX" $E/tell_claim.shard $VIEWS $E/strlen ${FLAG[@]+"${FLAG[@]}"} --write "$F" > "$REC" 2>&1; rc=$?
k=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the link's session failed (exit $rc)"; grep -E 'LEFT OPEN|PENDING|REFUSE|ERROR|stopped|^no file|NO KEPT|REFUSED|NOT KEPT' "$REC" | head -8 | cut -c1-300; }
kept1=$(sha256sum $KEPT $E/strlen/strlen.kept.auto.shard $C/plat/io/io.kept.auto.shard 2>&1 | sha256sum)
case $WAY in
  replay)
    # the claim's four theorems and the three laws replayed, nothing searched but the facts
    checks=$((checks+1)); [ "$(grep -c ': replayed from its kept proof$' "$REC")" = 7 ] || bad "the link did not replay the claim's four theorems and the three laws"
    checks=$((checks+1)); [ "$(grep -c ': filled by the walk$' "$REC")" = "$(echo $FACTS | wc -w)" ] || bad "the link, replaying, searched for more than the facts of the meaning"
    checks=$((checks+1)); [ "$(grep -c '^kept: ' "$REC")" = 0 ] && [ "$kept0" = "$kept1" ] || bad "the link, replaying, wrote kept proofs";;
  find)
    checks=$((checks+1)); [ "$(grep -c ': replayed from its kept proof$' "$REC")" = 0 ] || bad "the link, asked to find, replayed a kept proof"
    checks=$((checks+1)); [ "$(grep -c '^kept: ' "$REC")" = 0 ] && [ "$kept0" = "$kept1" ] || bad "the link, asked to find, wrote kept proofs";;
  fill)
    checks=$((checks+1)); [ "$(grep -c '^kept: ' "$REC")" = 1 ] && grep -q "^kept: $KEPT: 4 proofs, " "$REC" || bad "the link, asked to fill, did not write the claim's four proofs and no library's";;
esac
clean "$REC" "the link's session"
for law in $L.count_tied compile.plat.io.wl_at_tie0 compile.plat.io.rl_at_tie; do
  checks=$((checks+1)); grep -qx "DISCHARGE $law proved" "$REC" || bad "the law $law is not discharged in the link's session"
done
for t in $FACTS $TIES; do closed $M.tell_claim.$t; done
for t in $T $L.count_linked compile.plat.io.writes_linked; do closed $t; done
checks=$((checks+1)); [ "$(grep -c '^LINK-ERROR' "$REC")" = 0 ] || bad "the link has an error"
checks=$((checks+1)); [ "$(grep '^LINK ' "$REC" | grep -vc ' params=$')" = 0 ] || { bad "the link left a theorem on a parameter"; grep '^LINK ' "$REC" | grep -v ' params=$' | head -3 | cut -c1-200; }
. $C/test/cases.sh
checks=$((checks+1)); grep -qx "file of $T: $SIZE bytes" "$REC" || { bad "the file read off the theorem is not $SIZE bytes, the bytes of say's"; grep '^file of' "$REC"; }
checks=$((checks+1)); grep "^K: ACCEPT $M.tell_claim_file.written " "$REC" | grep -q ' axioms= params=$' || bad "the equation of the file's bytes rests on an axiom"
checks=$((checks+1)); grep -qx "written: $F" "$REC" && [ "$(stat -c %s "$F" 2>/dev/null)" = "$SIZE" ] || bad "the file is not written at its $SIZE bytes"
# whose word the bytes are: K's, and the evaluator's run of the same term gave the same
# (claim_build.shard "the evaluator's word"; docs/LAW.md §6 ruling 55)
checks=$((checks+1)); grep -qx "the bytes are K's: it accepted that the file function answers them; the evaluator's run of the same term gives the same" "$REC" || { bad "the link does not say that the file's bytes are K's and the evaluator's the same"; grep '^the bytes are \|DIFFER' "$REC" | cut -c1-240; }
# the file is written AFTER the record that closes its theorem
checks=$((checks+1)); [ "$(grep -n -E "^LINK $T .* params=\$|^written: " "$REC" | sed -n '1p' | grep -c "LINK $T ")" = 1 ] || bad "the file is not written after the link's record of its theorem"

# ---- (7) the cases: what the theorem says of each is what was expected, and is the model's
# run of the linked file
v3/build.sh v3/models/x86/run_main.shard "$MODEL" --native --root v3 > "$OUT/model.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$MODEL" ]; } || { bad "the model's runner did not build (exit $rc)"; tail -5 "$OUT/model.txt" | cut -c1-300; }
"${SAYS[@]}" "${CASES[@]}" 2>&1 | tail -${#WANT[@]} > "$OUT/says.txt"
"${RUN[@]}" cases $STEPS "$F" "${CASES[@]}" 2>&1 | tail -${#WANT[@]} > "$OUT/runs.txt"
for i in "${!WANT[@]}"; do
  sy=$(sed -n "$((i+1))p" "$OUT/says.txt"); rn=$(sed -n "$((i+1))p" "$OUT/runs.txt")
  checks=$((checks+1)); [ "$sy" = "${WANT[$i]}" ] || bad "in case $((i+1)) the theorem says: $sy — expected: ${WANT[$i]}"
  checks=$((checks+1)); [ "$rn" = "$sy" ] || bad "in case $((i+1)) the model's run is: $rn — the theorem says: $sy"
done

# ---- (8) the processor
if [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ]; then
  chmod +x "$F"
  chip_runs
else
  echo "$NAME: not an x86-64 Linux machine: the processor's runs are skipped"
fi

# ---- (9) the program linked with the wrong library: K accepts its theorem on the law, the
# library's check leaves the law open, and no file is written
s=$(date +%s)
BT=compile.test.badtell_claim.tell_file_ends
BL=compile.test.badlen.count_tied
REC="$OUT/badlink.txt"
"$OUT/badtell_link_prog" v3 "$EXPORT" "$INDEX" $C/test/badtell_claim.shard $VIEWS $C/test/badlen --find --write "$OUT/badtell" > "$REC" 2>&1; rc=$?
x=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 1 ] || bad "the link with the wrong library exits $rc, not 1"
checks=$((checks+1)); views_only "$(grep "^K: ACCEPT $BT " "$REC")" "$BL" && on_param "$(grep "^K: ACCEPT $BT " "$REC")" "$BL" || { bad "K did not accept the wrong program's file theorem on the library's law: the case is not the one meant"; grep -E "tell_file_ends|REFUSE|ERROR" "$REC" | head -4 | cut -c1-300; }
checks=$((checks+1)); grep -qx "module compile.test.badtell_claim: closed; failures of the session: 0" "$REC" || bad "the wrong program's claim did not close in a session with no failure"
checks=$((checks+1)); grep -qx "question 0: LEFT OPEN" "$REC" || bad "linked, the wrong library's law is not left open"
checks=$((checks+1)); grep -qx "DISCHARGE $BL pending" "$REC" || bad "linked, the wrong library's law is not recorded pending"
checks=$((checks+1)); [ "$(grep "^LINK $BT " "$REC" | grep -c ' params=$')" = 0 ] || bad "the link holds the wrong program's file theorem on no parameter"
checks=$((checks+1)); on_param "$(grep "^LINK $BT " "$REC")" "$BL" || bad "linked, the wrong program's file theorem is not left on the wrong library's law"
checks=$((checks+1)); grep -q "^no file written: " "$REC" || bad "the link with the wrong library does not say it writes no file"
checks=$((checks+1)); [ "$(grep -c -E '^written: |^file of ' "$REC")" = 0 ] || bad "the link with the wrong library read or wrote a file"
checks=$((checks+1)); [ ! -e "$OUT/badtell" ] || bad "the link with the wrong library wrote a file"

echo "   ($NAME: four programs built in $b s; the library's build, the wrong library's and the program's alone in $r s; the link, which writes the file, in $k s; the link with the wrong library in $x s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
