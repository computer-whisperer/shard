#!/usr/bin/env bash
# v3/search/test/findproof.sh — A PROOF LOOKED FOR BY THE SEARCH, held: `findproof`
# (v3/search/findproof.shard, a program on the toolchain's view over the judge of the compile
# step's prover, v3/compile/judge.shard) on its test theorems, one run and one session:
#   proofs/chain.shard   chains over a relation, tens of ways applied; one statement no way
#                        proves;
#   proofs/wide.shard    the same kinds at hundreds and thousands of ways: the longest chain
#                        three levels reach and one fact past it, facts that lead nowhere, a
#                        rule that fails at its last premise, a statement nothing proves;
#   proofs/quant.shard   facts with a premise that is quantified: a goal with a local and a
#                        hypothesis of its own; one statement no way proves;
#   proofs/run.shard     statements that hold, and facts that fit, once a function is
#                        unfolded: by a `fn`'s equations, and by a `def`'s value, which K
#                        computes and the checker below has no equation for;
#   proofs/sum.shard     comparisons that follow by linear arithmetic, one through a lemma
#                        whose premise arithmetic closes; one that does not follow;
#   proofs/lib/re_*      lemmas of the compile system stated again with the proof left out,
#                        the lemmas of the written proof their hint.
# Held here, of each theorem, as one line of expected_proofs.txt:
#   NAME  proved|left WHY  found|none  asked=A steps=S passed=P states=N
# — K's verdict on the proof found, the search's own, and the judge's counts: the calls it
# answered, the ways it applied, how many went through, the states it made. The counts are
# the search's WORK IN ITS OWN UNITS: they do not move with the machine or with what a
# function entry costs, and they move with every change of what a search tries or of the
# order it tries it in. So a change of the prover (keys.shard, pieces.shard, judge.shard), of
# the search under it (v3/meta/drive.shard) or of a step's verdict shows here as a line.
# And: a proof the search found is one K accepted, and where it found none the theorem is
# left; the exit is the theorems left; no declaration refused, no error.
# And THE MEASURE (`findproof --measure`), a second run of the same program on
#   proofs/written.shard   four theorems with their proofs: a chain the hypotheses close, a
#                          chain the theorem before it closes, a comparison arithmetic closes,
#                          an equation of Init's that the search does not reach;
# held as the lines of expected_measured.txt, `NAME found|none asked=… …` for each and the
# count found again: the search is asked for each statement with the file's theorems before
# it as its lemmas, the written proofs stand — every one accepted, the exit 0 —, and what
# is not found again is said and fails nothing.
# And THE CHECKER THE SEARCH RUNS (`findproof --both`; v3/search/proof/check.shard, asked by
# v3/search/checker.shard; docs/LAW.md §6, 65), a third run of the same program on the same
# thirty-four theorems: each asked of the judge and of a proof checker written in shard that
# the search's machine interprets, the theorem handed over as plain data and the proof the
# unknown. Held as the lines of expected_checked.txt,
#   NAME  found|none  work=W settled=S no=N  picks=P  lacks=K  replay=ok|none  same=yes|-
# — the search's verdict and its work in function entries with the cells it settled and the
# branches that answered no, the actions of the proof found, the lemmas of the hint the
# checker's problem does not hold, whether the toolchain's own steps took the proof when it
# was run again, and whether it is the judge's proof term for term. And whatever the counts: NO PROOF THE STEPS REFUSED (`replay=refused`: the checker
# accepted what the toolchain does not) and none that differs from the judge's (`same=no`);
# every theorem the checker found a proof of is closed BY THAT PROOF and accepted by K; and
# the theorems it leaves that the judge proves are the ones named here — today two, which
# want a `def` unfolded: a `def` has no equations to hand it.
# After a change that moves the lines on purpose: V3_FINDPROOF_WRITE=1 writes
# expected_proofs.txt, expected_measured.txt and expected_checked.txt anew (review the
# difference: it is what the change did to the search).
# A library lemma renamed or restated moves the line of the file that states it again, or
# fails its load: the file is the test's, written to the lemma as it then stood.
# NATIVE ONLY, an entrypoint of v3/test.sh under V3_NATIVE=1 and a step of CI's `native` job,
# as compile/test/stop_facts.sh is — and so named outside the suite's `*_test.sh` —: the
# program is built by the native loader
# (`v3/build.sh SRC OUT --native`: under a minute on the kept checks of the toolchain's two
# views) — after `v3/build.sh --all`; the run is some twenty seconds, nearly all of it the
# loads of the libraries the nine files state lemmas of.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
NAME=findproof
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
T=v3/search/test
P=search.test.proofs

# ---- the program, built natively
PROG="$OUT/findproof_prog"
s=$(date +%s)
v3/build.sh v3/search/findproof.shard "$PROG" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$PROG" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- the run: every file in one session
FILES="$T/proofs/chain.shard $T/proofs/wide.shard $T/proofs/quant.shard $T/proofs/run.shard $T/proofs/sum.shard $(ls $T/proofs/lib/re_*.shard | LC_ALL=C sort | tr '\n' ' ')"
s=$(date +%s)
"$PROG" --root v3 --init "$EXPORT" --init-index "$INDEX" $FILES > "$OUT/run.txt" 2>&1; rc=$?
r=$(( $(date +%s) - s ))

# ---- a line a theorem: its record, the search's ending, the judge's counts — each in the
# order the theorems stand in the files, which is the order the questions are asked in
grep -E "^(ACCEPT|PENDING) $P\." "$OUT/run.txt" | awk '{ if ($1 == "ACCEPT") print $2, "proved"; else print $2, "left", $3 }' > "$OUT/names"
grep '^FIND: ' "$OUT/run.txt" | awk '{ print $2 }' > "$OUT/ends"
grep '^JUDGE ' "$OUT/run.txt" | cut -d' ' -f2- > "$OUT/counts"
n=$(grep -c '' "$OUT/names"); e=$(grep -c '' "$OUT/ends"); c=$(grep -c '' "$OUT/counts")
checks=$((checks+1)); { [ "$n" -gt 0 ] && [ "$n" = "$e" ] && [ "$n" = "$c" ]; } || { bad "$n theorems, $e searches ended, $c lines of the judge's counts: not one of each a theorem"; grep -E 'ERROR|REFUSE' "$OUT/run.txt" | head -5 | cut -c1-300; }
paste -d' ' "$OUT/names" "$OUT/ends" "$OUT/counts" | sed "s/^$P\.//" > "$OUT/got"
[ "${V3_FINDPROOF_WRITE:-0}" = 1 ] && { cp "$OUT/got" $T/expected_proofs.txt; echo "$NAME: $T/expected_proofs.txt written"; }
checks=$((checks+1)); cmp -s "$OUT/got" $T/expected_proofs.txt || { bad "the theorems' lines are not $T/expected_proofs.txt (V3_FINDPROOF_WRITE=1 writes it anew):"; diff $T/expected_proofs.txt "$OUT/got" | head -16 | cut -c1-200; }

# ---- what the lines must say whatever the counts
left=$(grep -c ' left ' "$OUT/got")
checks=$((checks+1)); [ -z "$(awk '($2 == "proved") != ($3 == "found" || $4 == "found")' "$OUT/got")" ] || { bad "a proof found that K did not accept, or a theorem proved with none found:"; awk '($2 == "proved") != ($3 == "found" || $4 == "found")' "$OUT/got" | head -4; }
checks=$((checks+1)); [ "$rc" = "$left" ] || bad "the run exits $rc, not the $left theorems left"
checks=$((checks+1)); grep -q '^FINDPROOF: .* refused 0 .* errors 0$' "$OUT/run.txt" || { bad "the load refused a declaration or met an error:"; grep -E '^FINDPROOF|ERROR|^REFUSE' "$OUT/run.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); [ "$(grep -c -E '^FINDPROOF-ERROR|^READ-ERROR|^LOAD-ERROR' "$OUT/run.txt")" = 0 ] || { bad "the run has an error line:"; grep -E '^FINDPROOF-ERROR|^READ-ERROR|^LOAD-ERROR' "$OUT/run.txt" | head -3 | cut -c1-300; }

# ---- the measure: the written theorems' statements asked of the search, their proofs kept
"$PROG" --root v3 --init "$EXPORT" --init-index "$INDEX" --measure $T/proofs/written.shard > "$OUT/measure.txt" 2>&1; mrc=$?
grep -E '^MEASURED |^FINDPROOF: found again ' "$OUT/measure.txt" | sed -e 's/^MEASURED //' -e "s/^$P\.//" > "$OUT/mgot"
[ "${V3_FINDPROOF_WRITE:-0}" = 1 ] && { cp "$OUT/mgot" $T/expected_measured.txt; echo "$NAME: $T/expected_measured.txt written"; }
checks=$((checks+1)); cmp -s "$OUT/mgot" $T/expected_measured.txt || { bad "the measure's lines are not $T/expected_measured.txt (V3_FINDPROOF_WRITE=1 writes it anew):"; diff $T/expected_measured.txt "$OUT/mgot" | head -12 | cut -c1-200; }
checks=$((checks+1)); { [ "$mrc" = 0 ] && grep -q '^FINDPROOF: .* accepted 4 .* refused 0 .* pending 0 .* errors 0$' "$OUT/measure.txt"; } || { bad "the measure's run exits $mrc, or a written proof did not stand:"; grep -E '^FINDPROOF|ERROR|^REFUSE|^PENDING' "$OUT/measure.txt" | head -5 | cut -c1-200; }

# ---- the checker the search runs, beside the judge: every theorem asked of both, and closed
# by the checker's proof
"$PROG" --root v3 --init "$EXPORT" --init-index "$INDEX" --both $FILES > "$OUT/both.txt" 2>&1; brc=$?
grep -E "^(ACCEPT|PENDING) $P\\." "$OUT/both.txt" | awk '{ print $2, $1 }' | sed "s/^$P\\.//" > "$OUT/bnames"
# of a checker's line: the verdict, work= settled= no=, then picks= lacks= replay=
grep '^CHECKER ' "$OUT/both.txt" | awk '{ print $3, $5, $6, $7, $(NF-2), $(NF-1), $NF }' > "$OUT/cks"
grep '^SAME ' "$OUT/both.txt" | awk '{ print "same=" $2 }' > "$OUT/sames"
bn=$(grep -c '' "$OUT/bnames"); bc=$(grep -c '' "$OUT/cks"); bs=$(grep -c '' "$OUT/sames")
checks=$((checks+1)); { [ "$bn" = "$n" ] && [ "$bn" = "$bc" ] && [ "$bn" = "$bs" ]; } || { bad "the run of both: $bn theorems, $bc lines of the checker, $bs comparisons, not $n of each"; grep -E 'ERROR|REFUSE' "$OUT/both.txt" | head -5 | cut -c1-300; }
# NAME RECORD VERDICT work= settled= no= picks= lacks= replay= same=; held without the record
paste -d' ' "$OUT/bnames" "$OUT/cks" "$OUT/sames" > "$OUT/ball"
cut -d' ' -f1,3- "$OUT/ball" > "$OUT/cgot"
[ "${V3_FINDPROOF_WRITE:-0}" = 1 ] && { cp "$OUT/cgot" $T/expected_checked.txt; echo "$NAME: $T/expected_checked.txt written"; }
checks=$((checks+1)); cmp -s "$OUT/cgot" $T/expected_checked.txt || { bad "the checker's lines are not $T/expected_checked.txt (V3_FINDPROOF_WRITE=1 writes it anew):"; diff $T/expected_checked.txt "$OUT/cgot" | head -16 | cut -c1-200; }
checks=$((checks+1)); ! grep -q 'replay=refused' "$OUT/cgot" || { bad "the checker accepted a proof the toolchain's steps refuse:"; grep 'replay=refused' "$OUT/cgot" | head -4; }
checks=$((checks+1)); ! grep -q 'same=no' "$OUT/cgot" || { bad "a proof of the checker's is not the judge's:"; grep 'same=no' "$OUT/cgot" | head -4; }
checks=$((checks+1)); [ -z "$(awk '($2 == "ACCEPT") != ($3 == "found")' "$OUT/ball")" ] || { bad "a proof of the checker's that K did not accept, or a theorem closed with none found:"; awk '($2 == "ACCEPT") != ($3 == "found")' "$OUT/ball" | head -4; }
# what the judge proves and the checker does not: by name
paste -d' ' "$OUT/got" "$OUT/cgot" | awk '$2 == "proved" && $(NF-7) != "found" { print $1 }' > "$OUT/lacks"
checks=$((checks+1)); [ "$(tr '\n' ' ' < "$OUT/lacks")" = "run.dbl_holds run.both_swap " ] || { bad "the theorems the judge proves and the checker leaves are not the two that want a def unfolded:"; head -5 "$OUT/lacks"; }
cfound=$(grep -c ' found ' "$OUT/cgot")

echo "   ($NAME: built in $b s, run in $r s; $n theorems, $left left; by the checker $cfound found)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
