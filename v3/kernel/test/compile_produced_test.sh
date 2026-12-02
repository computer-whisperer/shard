#!/usr/bin/env bash
# v3/kernel/test/compile_produced_test.sh — the MEANINGS of the programs whose intermediate
# code and claim a PRODUCER wrote (v3/compile/PRODUCER.md): `twice`, which writes each of its
# arguments twice and a line's end (v3/compile/twice_src.shard), `echo`, which writes them
# with a space between each two and one line's end (v3/compile/echo_src.shard), and `shout`,
# which writes each with a mark and a line's end after it (v3/compile/shout_src.shard). A producer is
# handed a meaning and writes no proof; what is proven by hand of a meaning is the status it
# gives whatever the arguments (`…_status`, for the file's theorem) and that nothing is
# written in a process that has stopped, in the two forms a kit names — on a stopped World,
# and over anything that is one (`…_stopped`, `…_dead`; of a write, v3/std/world.shard
# `write_all_dead`).
# Held here, on whichever engine runs it: the three meanings load, their functions are
# definitions with their equations, and those lemmas are accepted on Lean's axioms and on no
# parameter. That the produced code is tied to these meanings and that the programs' files end
# as the meanings say is claimed (v3/compile/twice_claim.shard, echo_claim.shard,
# shout_claim.shard) and checked
# where the programs' builds run (v3/compile/test/claim_build.sh, native only; docs/LAW.md §6
# ruling 35), not here.
# Exit code = the number of checks that failed.
NAME=compile_produced_test; . "$(dirname "$0")/x86_common.sh"
C=v3/compile

"${LOAD[@]}" $C/twice_src.shard $C/echo_src.shard $C/shout_src.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in std.world.write_all compile.twice_src.twice_line compile.twice_src.twice_each compile.twice_src.twice compile.echo_src.echo_more compile.echo_src.echo_first compile.echo_src.echo compile.shout_src.shout_line compile.shout_src.shout_each compile.shout_src.shout; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
for t in std.world.write_all_stopped std.world.write_all_dead compile.twice_src.twice_status compile.echo_src.echo_status compile.twice_src.twice_line_stopped compile.twice_src.twice_each_stopped compile.twice_src.twice_each_dead compile.echo_src.echo_more_stopped compile.echo_src.echo_more_dead compile.shout_src.shout_status compile.shout_src.shout_line_stopped compile.shout_src.shout_each_stopped compile.shout_src.shout_each_dead; do
  checks=$((checks+1)); grep -q "^ACCEPT $t " "$OUT/load.txt" || bad "$t is not accepted"
  axs=$(grep "^ACCEPT $t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT $t " "$OUT/load.txt" | grep -q ' params= ' || bad "$t rests on a parameter"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
