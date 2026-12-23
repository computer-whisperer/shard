#!/usr/bin/env bash
# v3/search/test/find_test.sh — the search's gate: `find` (v3/meta/prog/find.shard) over the
# problems of problems.txt, one run and one load of the seven task files, on the engine under
# test; its records are expected.txt byte for byte. What that holds:
#   (1) UNKNOWN VALUES: a function inverted at a point (a list by its reversal; a stack
#       machine's program by its result, and with its start), every answer of a size, an
#       integer under zero from a list of `--ints` in which two words do not read, a goal
#       with no answer under a size bound (`bounded`) and one with none at all (`none`).
#   (2) UNKNOWN CODE: a sketch's hole functions found from examples (reverse with an
#       accumulator, append, a constant), as source text.
#   (2b) HOLES IN PLACE: the same sketches with `(hole NAME)` written where a part is left out
#       (tasks/holes.shard) and nothing named on the command line — each filling printed as
#       the expression for the hole's place, in the names in scope there, with the owner's
#       `MEASURE`; a whole body as one hole, from a property; and insertion into a sorted list
#       with its case analysis written and three holes — found at a few hundredths of the
#       work the whole function takes in (3).
#   (2c) WHAT IS FOUND IS A SOURCE TREE THAT READS BACK: every `HOLE` and `FN` record is a
#       tree the search's library answered, read back in the scope of the file it is to stand
#       in as the program that was replayed (meta/code.shard). Where it reads otherwise the
#       record says so and gives no code: tasks/clash.shard opens a constructor named as the
#       writer names a row's variable — one `has no source` record, the problem still found.
#   (3) WHOLE FUNCTIONS FROM PROPERTIES (`--spec`): each function an `extern` and one line that
#       must hold on every small argument — the inverse of reverse, of a map and of a tree's
#       mirror; reverse and a tree's flattening with an accumulator, stated against the plain
#       ones; insertion into a sorted list, from what it must keep. The bodies found match on
#       a parameter — the insertion also on what a comparison answers —, call themselves on a
#       proper part, and are printed with their `(measure (struct x))`. And what too few tests are worth: on
#       trees of 7 units or less a swap that does not recurse passes as the mirror's inverse.
#   (3b) A PROOF AS THE UNKNOWN: a checker written in shard (v3/search/proof/check.shard) the
#       goal, a theorem stated by hand as plain data its problem (tasks/proof.shard), the
#       proof tree found — chains over a relation, a lemma of a kit, an equation by matching,
#       a quantified premise proven under a hypothesis of its own, a function run by its
#       equations, a comparison by arithmetic —, and `none` where there is no proof. The checker is subject code, so the
#       machine
#       under test runs it as it runs any program here; what asks it of real theorems is
#       findproof (test/findproof.sh).
#   (4) THE TWO WALKS: the same problems by generate and test (`--enum`) give the same
#       answers; the work of both is in the records, so a change of either walk shows here.
#   (5) THE CLAIMS: every answer printed was replayed under `ev` (task.shard); a budget that
#       ends first is `gave_up`; a problem that does not read is one FIND-ERROR line and the
#       run's exit is 2.
#   (6) THE MACHINE IS `ev` WHERE NOTHING IS UNKNOWN (`--closed`): ten closed functions —
#       recursion, `let`, rows, a tree, `Nat.sub`, a negative integer, a run out of fuel, an
#       extern — end alike under both: ten SAME lines, no DIFFER.
#   (7) WHAT IS FOUND GOES TO THE SIDECAR (`--write`, write.txt): over a copy of
#       tasks/holes.shard under v3/.cache/find_test, the code found for the holes of two
#       functions is written to the copy's sidecar — expected_sidecar.txt byte for byte: one
#       `fill-for` a function, the fingerprint of its form, each hole's code, its measure —;
#       a hole without a name is `NOT-WRITTEN` and the run's exit 2. Then the file is loaded
#       again (filled.txt): the loader reads both functions with the code in the holes' places
#       — no hole of theirs is left to search for — and each goal holds of the program as it
#       now stands. No source file is written.
# After a change that moves the records on purpose: V3_FIND_WRITE=1 writes expected.txt,
# expected_write.txt and expected_sidecar.txt anew (review the difference). Exit = the checks
# that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read -r EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "find_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
T=v3/search/test
out=$(mktemp); trap 'rm -f "$out"' EXIT
fail=0; checks=0
bad() { echo "find_test: $*"; fail=$((fail+1)); }
s=$(date +%s)
"$EVAL" direct v3/meta/prog/find.shard --root v3 --init "$EXPORT" --init-index "$INDEX" \
  --batch $T/problems.txt $T/tasks/inv.shard $T/tasks/sketch.shard $T/tasks/closed.shard $T/tasks/whole.shard $T/tasks/holes.shard $T/tasks/clash.shard $T/tasks/proof.shard > "$out" 2>&1; rc=$?
[ "${V3_FIND_WRITE:-0}" = 1 ] && { cp "$out" $T/expected.txt; echo "find_test: $T/expected.txt written"; }
checks=$((checks+1)); [ "$rc" = 2 ] || bad "the run exits $rc, not 2 (the batch ends in problems that do not read)"
checks=$((checks+1)); cmp -s "$out" $T/expected.txt || { bad "the records are not $T/expected.txt:"; diff $T/expected.txt "$out" | head -12 | cut -c1-200; }
checks=$((checks+1)); n=$(grep -c '^SAME ' "$out"); [ "$n" = 10 ] || bad "$n SAME lines, not 10"
checks=$((checks+1)); ! grep -q '^DIFFER ' "$out" || bad "the narrowing machine and ev differ: $(grep -m1 '^DIFFER ' "$out" | cut -c1-200)"
checks=$((checks+1)); n=$(grep -c '^FIND-ERROR ' "$out"); [ "$n" = 5 ] || bad "$n FIND-ERROR lines, not 5"
checks=$((checks+1)); n=$(grep -c '^FIND: found ' "$out"); [ "$n" = 38 ] || bad "$n problems found, not 38"
checks=$((checks+1)); n=$(grep -c '^  \(HOLE\|FN\) .* has no source: ' "$out"); [ "$n" = 1 ] || bad "$n records of code with no source, not 1 (tasks/clash.shard)"
# the two walks answer alike on a goal: each --enum goal's FOUND block is its lazy twin's (a
# property has many bodies that pass, and the two walks order them differently: sizes there,
# depths here)
checks=$((checks+1))
blocks() { awk -v want="$1" '/^FIND goal=/ { on = (($0 ~ / enum$/) == want) && !($0 ~ / tests=/); next } /^FIND: / { on = 0 } on' "$out"; }
[ -z "$(blocks 1 | sort -u | comm -23 - <(blocks 0 | sort -u))" ] || bad "generate and test printed an answer the lazy walk did not"
# (7) the sidecar: written, then read
W=v3/.cache/find_test
mkdir -p $W; cp $T/tasks/holes.shard $W/holes.shard; rm -f v3/.cache/find_test/holes.auto.shard
"$EVAL" direct v3/meta/prog/find.shard --root $W --init "$EXPORT" --init-index "$INDEX" \
  --batch $T/write.txt $W/holes.shard > "$out" 2>&1; rc=$?
"$EVAL" direct v3/meta/prog/find.shard --root $W --init "$EXPORT" --init-index "$INDEX" \
  --batch $T/filled.txt $W/holes.shard >> "$out" 2>&1; rc2=$?
[ "${V3_FIND_WRITE:-0}" = 1 ] && { cp "$out" $T/expected_write.txt; cp $W/holes.auto.shard $T/expected_sidecar.txt; echo "find_test: $T/expected_write.txt and $T/expected_sidecar.txt written"; }
checks=$((checks+1)); [ "$rc" = 2 ] || bad "the --write run exits $rc, not 2 (its last problem's hole has no name to be written under)"
checks=$((checks+1)); [ "$rc2" = 0 ] || bad "the run over the filled file exits $rc2, not 0"
checks=$((checks+1)); cmp -s "$out" $T/expected_write.txt || { bad "the records of the two runs are not $T/expected_write.txt:"; diff $T/expected_write.txt "$out" | head -12 | cut -c1-200; }
checks=$((checks+1)); cmp -s $W/holes.auto.shard $T/expected_sidecar.txt || { bad "the sidecar written is not $T/expected_sidecar.txt:"; diff $T/expected_sidecar.txt $W/holes.auto.shard | head -8 | cut -c1-200; }
checks=$((checks+1)); n=$(grep -c '^WROTE ' "$out"); [ "$n" = 2 ] || bad "$n WROTE lines, not 2"
checks=$((checks+1)); n=$(grep -c '^NOT-WRITTEN ' "$out"); [ "$n" = 1 ] || bad "$n NOT-WRITTEN lines, not 1"
checks=$((checks+1)); n=$(grep -c '^FIND goal=.* holes=0 ' "$out"); [ "$n" = 2 ] || bad "$n goals over the filled file with no hole left, not 2"
checks=$((checks+1)); cmp -s $W/holes.shard $T/tasks/holes.shard || bad "the source file was written"
echo "find_test: $checks checks, $fail failed, in $(( $(date +%s) - s )) s"
exit $fail
