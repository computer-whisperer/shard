#!/usr/bin/env bash
# v3/compile/test/compile_produced_test.sh — the MEANINGS of the programs whose intermediate
# code and claim a PRODUCER wrote (v3/compile/PRODUCER.md): `twice`, which writes each of its
# arguments twice and a line's end (v3/compile/examples/twice/twice_src.shard), `echo`, which writes them
# with a space between each two and one line's end (v3/compile/examples/echo/echo_src.shard), `shout`,
# which writes each with a mark and a line's end after it (v3/compile/examples/shout/shout_src.shard),
# `wrap`, which writes each in square brackets on a line (v3/compile/examples/wrap/wrap_src.shard),
# `digits`, which writes each that begins with a digit (v3/compile/examples/digits/digits_src.shard),
# `bars`, which writes for each a row of stars as long as it is (v3/compile/examples/bars/bars_src.shard),
# and `flags`, which writes what follows the dash of each that begins with one
# (v3/compile/examples/flags/flags_src.shard); and of FUNCTIONS with no file, `fills`: three lists made of a
# string in a buffer the caller gives, and two functions that write one whole
# (v3/compile/examples/fills/fills_src.shard, over v3/compile/lib/fill.shard) —
# and of the two examples those last three were produced after: `skip`, which tests a byte of each
# argument (v3/compile/examples/skip/skip_src.shard), and `tally`, which counts them
# (v3/compile/examples/tally/tally_src.shard); and of `under`, the example of a program that makes a list in
# a buffer (v3/compile/examples/under/under_src.shard), with `nums`, the program on a buffer a producer was
# handed after it (v3/compile/examples/nums/nums_src.shard); and of `rev`, the example of a program that
# builds a chain of cells in a region (v3/compile/examples/rev/rev_src.shard), with `back` and `sift`, the
# two programs on a region producers were handed after it (v3/compile/examples/back/back_src.shard,
# v3/compile/examples/sift/sift_src.shard), `thrice`, the example of a program on a pool beside a region
# (v3/compile/examples/thrice/thrice_src.shard), and `nest`, the example of a program with a function that
# calls itself and goes on (v3/compile/examples/nest/nest_src.shard), with `mirror`, the program with such a
# function a producer was handed after it (v3/compile/examples/mirror/mirror_src.shard), and `tree`, the
# example of a program that reads a text into a tree (v3/compile/examples/tree/tree_src.shard), with
# `mend`, the program on such a tree a producer was handed after it
# (v3/compile/examples/mend/mend_src.shard). A
# producer is handed a meaning and writes no proof, and a meaning is its functions alone: what
# its ties and its file's theorem want of them — the status it gives whatever the arguments,
# and that a function of it leaves the World of a process that has stopped as it is — is
# stated and proven by the program's build (v3/compile/stop_walk.shard), from the functions'
# equations and the outside's own facts of a write and of a test (v3/std/world.shard
# `write_all_dead`, `stop_if`, `stop_dif`). A function that counts calls itself under a
# measure; that it ends is proven beside it, the one thing a meaning proves.
# Held here, on whichever engine runs it: the twenty meanings load, their functions are
# definitions with their equations — what the build reads —, and the write's two facts and
# the test's two are
# accepted on Lean's axioms and on no parameter. That the produced code is tied to these
# meanings and that the programs' files end as the meanings say is claimed
# (v3/compile/NAME_claim.shard) and checked, with the
# facts the build makes, where the programs' builds run (v3/compile/test/claim_build.sh,
# native only; docs/LAW.md §6 ruling 35), not here.
# Exit code = the number of checks that failed.
NAME=compile_produced_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile

"${LOAD[@]}" $C/examples/twice/twice_src.shard $C/examples/echo/echo_src.shard $C/examples/shout/shout_src.shard $C/examples/wrap/wrap_src.shard $C/examples/digits/digits_src.shard $C/examples/bars/bars_src.shard $C/examples/flags/flags_src.shard $C/examples/fills/fills_src.shard $C/examples/under/under_src.shard $C/examples/nums/nums_src.shard $C/examples/rev/rev_src.shard $C/examples/thrice/thrice_src.shard $C/examples/nest/nest_src.shard $C/examples/mirror/mirror_src.shard $C/examples/back/back_src.shard $C/examples/sift/sift_src.shard $C/examples/skip/skip_src.shard $C/examples/tally/tally_src.shard $C/examples/tree/tree_src.shard $C/examples/mend/mend_src.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in std.world.write_all compile.examples.tree.tree_src.rd_r compile.examples.tree.tree_src.rd_t compile.examples.tree.tree_src.pad compile.examples.tree.tree_src.show compile.examples.tree.tree_src.tree_first compile.examples.tree.tree_src.tree compile.examples.mend.mend_src.rd_r compile.examples.mend.mend_src.rd_t compile.examples.mend.mend_src.wr compile.examples.mend.mend_src.mend_first compile.examples.mend.mend_src.mend compile.examples.mirror.mirror_src.mirror_line compile.examples.mirror.mirror_src.mirror_each compile.examples.mirror.mirror_src.mirror compile.examples.nest.nest_src.nest_line compile.examples.nest.nest_src.nest_each compile.examples.nest.nest_src.nest compile.examples.thrice.thrice_src.thrice_onto compile.examples.thrice.thrice_src.thrice_line compile.examples.thrice.thrice_src.thrice_each compile.examples.thrice.thrice_src.thrice compile.examples.back.back_src.back_onto compile.examples.back.back_src.back_item compile.examples.back.back_src.back_each compile.examples.back.back_src.back compile.examples.sift.sift_src.sift_onto compile.examples.sift.sift_src.sift_line compile.examples.sift.sift_src.sift_each compile.examples.sift.sift_src.sift compile.examples.rev.rev_src.rev_onto compile.examples.rev.rev_src.rev_line compile.examples.rev.rev_src.rev_each compile.examples.rev.rev_src.rev compile.examples.nums.nums_src.nums_of compile.examples.nums.nums_src.nums_line compile.examples.nums.nums_src.nums_all compile.examples.nums.nums_src.nums compile.examples.under.under_src.under_of compile.examples.under.under_src.under_each compile.examples.under.under_src.under_line compile.examples.under.under_src.under_all compile.examples.under.under_src.under compile.examples.fills.fills_src.digits_of compile.examples.fills.fills_src.undashed compile.examples.fills.fills_src.line_of compile.examples.fills.fills_src.digits_out compile.examples.fills.fills_src.whole_line compile.examples.twice.twice_src.twice_line compile.examples.twice.twice_src.twice_each compile.examples.twice.twice_src.twice compile.examples.echo.echo_src.echo_more compile.examples.echo.echo_src.echo_first compile.examples.echo.echo_src.echo compile.examples.shout.shout_src.shout_line compile.examples.shout.shout_src.shout_each compile.examples.shout.shout_src.shout compile.examples.wrap.wrap_src.wrap_line compile.examples.wrap.wrap_src.wrap_each compile.examples.wrap.wrap_src.wrap compile.examples.digits.digits_src.digits_line compile.examples.digits.digits_src.digits_each compile.examples.digits.digits_src.digits compile.examples.bars.bars_src.bar compile.examples.bars.bars_src.bars_each compile.examples.bars.bars_src.bars compile.examples.flags.flags_src.flags_line compile.examples.flags.flags_src.flags_each compile.examples.flags.flags_src.flags compile.examples.skip.skip_src.skip_line compile.examples.skip.skip_src.skip_each compile.examples.skip.skip_src.skip compile.examples.tally.tally_src.tally_go compile.examples.tally.tally_src.tally; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
for t in std.world.write_all_stopped std.world.write_all_dead std.world.stop_if std.world.stop_dif; do
  checks=$((checks+1)); grep -q "^ACCEPT $t " "$OUT/load.txt" || bad "$t is not accepted"
  axs=$(grep "^ACCEPT $t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT $t " "$OUT/load.txt" | grep -q ' params= ' || bad "$t rests on a parameter"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
