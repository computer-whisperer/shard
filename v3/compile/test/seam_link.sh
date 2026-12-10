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
#  (2) the three programs load checked against the toolchain's view and build;
#  (3) THE LIBRARY'S BUILD (strlen_build.shard, v3/compile/lib_build.shard): its directory
#      checked against its view, the law's proof found by the walk, K's accept on Lean's axioms
#      and no parameter, the law discharged;
#  (4) a library whose code is WRONG (test/badlen/, counting two a byte) under the same law:
#      its build leaves the law open and fails;
#  (5) THE PROGRAM'S BUILD (tell_build.shard): the facts of the meaning, each tie on no
#      parameter — of the library a tie has a hypothesis, not a parameter —, and the theorem of
#      the LINKED file (v3/compile/x86/file2.shard) accepted on Lean's axioms and ONE
#      parameter, the library's law; the file's bytes accepted and written;
#  (6) the file's cases: `tell`'s meaning is `say`'s, so `say`'s cases (cases.sh) and its
#      theorem's right side (says.shard) — on the model and (7) on the processor;
#  (8) THE LINK IN THE LOGIC (tell_link.shard): one session with the program's build and the
#      library's check, and K's check of the file's theorem once more where the law is its
#      proof: accepted on Lean's axioms and NO parameter.
# A dependent's build passes whatever the library's code is — its theorem is conditional on
# the law —, so a gate holds the library's build, or the link, beside it: here both.
# NATIVE ONLY, after `v3/build.sh --all`; run by claim_build.sh as its program `tell` (so by
# v3/test.sh under V3_NATIVE=1 and CI's `native` job). Three builds, half a minute each on
# the kept checks of the toolchain's two views; the runs 10 s, 10 s, 50 s and a minute; the
# largest holds 5 GB. Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
NAME=tell_build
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
SAYS=("${LOAD[@]}" --run compile.test.says.main $C/test/says.shard -- say)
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

# ---- (1) the claim and the library's directory alone
"${LOAD[@]}" $E/tell_claim.shard $E/strlen > "$OUT/claim.txt" 2>&1
checks=$((checks+1)); grep -q "^LOAD: .* refused 0  pending 5 .* errors 0\$" "$OUT/claim.txt" || { bad "the claim and the library alone are not 0 refused, 5 pending, 0 errors"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/claim.txt" | head -5 | cut -c1-300; }
for t in $TIES tell_file_ends; do
  checks=$((checks+1)); grep -q "^PENDING $M.tell_claim.$t auto_missing" "$OUT/claim.txt" || bad "$t is not pending in the claim alone"
done
checks=$((checks+1)); grep -q "^IMPL PENDING $L.count_tied auto_missing" "$OUT/claim.txt" || bad "the library's law is not pending in a load of its directory: a proof of it is written"
checks=$((checks+1)); grep -qx "DISCHARGE $L.count_tied pending" "$OUT/claim.txt" || bad "the library's law is not recorded pending"
checks=$((checks+1)); grep "^ACCEPT $L.count_linked " "$OUT/claim.txt" | grep -q " params=$L.count_tied " || bad "what the view proves of the library's code linked does not rest on the law alone"
checks=$((checks+1)); [ "$(cat $E/tell_ir.shard $E/tell_claim.shard $E/tell_build.shard | grep -c 'strlen_code0\|strlen/strlen')" = 0 ] || bad "a file of the program names the library's code or its implementation"

# ---- (2) the three programs: loaded checked against the view, built natively
s=$(date +%s)
for b in strlen_build tell_build tell_link; do
  v3/build.sh $E/$b.shard "$OUT/${b}_prog" --native --root v3 > "$OUT/$b.build.txt" 2>&1; rc=$?
  checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$OUT/${b}_prog" ]; } || { bad "$b did not build (exit $rc)"; tail -5 "$OUT/$b.build.txt" | cut -c1-300; }
done
b=$(( $(date +%s) - s ))

# ---- (3) the library's build
s=$(date +%s)
"$OUT/strlen_build_prog" v3 "$EXPORT" "$INDEX" $E/strlen > "$OUT/lib.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the library's build failed (exit $rc)"; grep -E 'LEFT OPEN|PENDING|REFUSE|ERROR|^library|stopped' "$OUT/lib.txt" | head -8 | cut -c1-300; }
checks=$((checks+1)); grep -qx "question 0: filled by the walk" "$OUT/lib.txt" || bad "the law's proof is not filled by the walk"
checks=$((checks+1)); grep "^IMPL ACCEPT $L.count_tied " "$OUT/lib.txt" | grep -q ' params= ' || bad "K did not accept the library's law on no parameter"
checks=$((checks+1)); lean_only "$(grep "^IMPL ACCEPT $L.count_tied " "$OUT/lib.txt")" || bad "the library's law rests on more than Lean's axioms"
checks=$((checks+1)); grep -qx "DISCHARGE $L.count_tied proved" "$OUT/lib.txt" || bad "the library's law is not discharged"
checks=$((checks+1)); grep -qx "library $L: failures of the session: 0; laws left pending: 0" "$OUT/lib.txt" || bad "the library's build does not end with no failure and no law pending"

# ---- (4) a library whose code is wrong, under the same law: its own build finds it
"$OUT/strlen_build_prog" v3 "$EXPORT" "$INDEX" $C/test/badlen > "$OUT/badlib.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 1 ] || bad "the build of a library whose code is wrong exits $rc, not 1"
checks=$((checks+1)); grep -qx "question 0: LEFT OPEN" "$OUT/badlib.txt" || bad "the wrong library's law is not left open"
checks=$((checks+1)); grep -qx "DISCHARGE compile.test.badlen.count_tied pending" "$OUT/badlib.txt" || bad "the wrong library's law is not recorded pending"
checks=$((checks+1)); [ "$(grep -c "^IMPL ACCEPT compile.test.badlen.count_tied " "$OUT/badlib.txt")" = 0 ] || bad "K accepted the law of a library whose code is wrong"

# ---- (5) the program's build
ok() { # NAME: accepted, on Lean's axioms alone, on no parameter
  local t=$1
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$OUT/run.txt" || bad "K did not accept $t"
  checks=$((checks+1)); lean_only "$(grep "^K: ACCEPT $t " "$OUT/run.txt")" || bad "$t rests on more than Lean's axioms"
  checks=$((checks+1)); grep "^K: ACCEPT $t " "$OUT/run.txt" | grep -q ' params=$' || bad "$t rests on a parameter"
}
F="$OUT/tell"
"$OUT/tell_build_prog" v3 "$EXPORT" "$INDEX" $E/tell_claim.shard --write "$F" > "$OUT/run.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the program's run failed (exit $rc)"; grep -v -E '^question|^  note|^K: ACCEPT' "$OUT/run.txt" | head -12 | cut -c1-400; }
checks=$((checks+1)); [ "$(grep -c '^fact: ' "$OUT/run.txt")" = "$(echo $FACTS | wc -w)" ] || { bad "the facts stated are not $FACTS"; grep '^fact: ' "$OUT/run.txt" | cut -c1-120; }
k=0
for t in $FACTS $TIES; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k ($t) is not filled by the walk"
  ok $M.tell_claim.$t
  k=$((k+1))
done
# the file's theorem: filled, accepted, and resting on the library's law and on nothing else
T=$M.tell_claim.tell_file_ends
checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k (tell_file_ends) is not filled by the walk"
checks=$((checks+1)); grep -q "^K: ACCEPT $T " "$OUT/run.txt" || bad "K did not accept tell_file_ends"
checks=$((checks+1)); lean_only "$(grep "^K: ACCEPT $T " "$OUT/run.txt")" "$L.count_tied" || bad "tell_file_ends rests on more than Lean's axioms and the library's law"
checks=$((checks+1)); grep "^K: ACCEPT $T " "$OUT/run.txt" | grep -q " params=$L.count_tied\$" || bad "tell_file_ends does not rest on the library's law alone, as a parameter"
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN|NO FACT MADE|^no fact stated' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal, an error, a question left or a fact not made"; grep -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN|NO FACT MADE|^no fact stated' "$OUT/run.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -qx "module $M.tell_claim: closed; failures of the session: 0" "$OUT/run.txt" || bad "the module $M.tell_claim did not close in a session with no failure"
. $C/test/cases.sh
checks=$((checks+1)); grep -qx "file of $T: $SIZE bytes" "$OUT/run.txt" || { bad "the file read off the theorem is not $SIZE bytes, the bytes of say's"; grep '^file of' "$OUT/run.txt"; }
ok $M.tell_claim_file.written
checks=$((checks+1)); grep "^K: ACCEPT $M.tell_claim_file.written " "$OUT/run.txt" | grep -q ' axioms= params=$' || bad "the equation of the file's bytes rests on an axiom"
checks=$((checks+1)); grep -qx "written: $F" "$OUT/run.txt" && [ "$(stat -c %s "$F" 2>/dev/null)" = "$SIZE" ] || bad "the file is not written at its $SIZE bytes"
r=$(( $(date +%s) - s ))

# ---- (6) the cases: what the theorem says of each is what was expected, and is the model's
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

# ---- (7) the processor
if [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ]; then
  chmod +x "$F"
  chip_runs
else
  echo "$NAME: not an x86-64 Linux machine: the processor's runs are skipped"
fi

# ---- (8) the link in the logic: one session, the file's theorem on no parameter
s=$(date +%s)
"$OUT/tell_link_prog" v3 "$EXPORT" "$INDEX" $E/tell_claim.shard $E/strlen > "$OUT/link.txt" 2>&1; rc=$?
k=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the link's session failed (exit $rc)"; grep -E 'LEFT OPEN|PENDING|REFUSE|ERROR|stopped' "$OUT/link.txt" | head -8 | cut -c1-300; }
checks=$((checks+1)); grep -qx "DISCHARGE $L.count_tied proved" "$OUT/link.txt" || bad "the law is not discharged in the link's session"
for t in $T $L.count_linked; do
  checks=$((checks+1)); grep "^LINK $t " "$OUT/link.txt" | grep -q ' params=$' || { bad "the link does not hold $t on no parameter"; grep "^LINK" "$OUT/link.txt" | cut -c1-200; }
  checks=$((checks+1)); lean_only "$(grep "^LINK $t " "$OUT/link.txt")" || bad "linked, $t rests on more than Lean's axioms"
done
checks=$((checks+1)); [ "$(grep -c '^LINK-ERROR' "$OUT/link.txt")" = 0 ] || bad "the link has an error"

echo "   ($NAME: three programs built in $b s; the library's build, the wrong library's and the program's run in $r s; the link in $k s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
