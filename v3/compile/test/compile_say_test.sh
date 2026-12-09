#!/usr/bin/env bash
# v3/compile/test/compile_say_test.sh — a COMPILED program that writes IN A LOOP
# (v3/compile/examples/say/say_src.shard): `say`, a function of its command-line arguments on a World
# (v3/std/world.shard) that writes each argument after the name on a line of its own. Its
# intermediate code is four functions — a string's length, one line, the loop over the
# arguments, the entry — that call the platform's `write_all` as an outside function and go
# through the pass. That each function's code is tied and that its file ends as `say` says —
# on the World its process starts with, for every stack, EVERY list of arguments the kernel
# leaves and EVERY list of the kernel's answers — are CLAIMED (v3/compile/examples/say/say_claim.shard,
# `say_file_ends` the last), and `say`'s own build program proves them at each build and
# writes the file: they, the file's cases and the processor's runs are checked where that
# program runs (v3/compile/test/claim_build.sh, native only; docs/LAW.md §6 ruling 35) and by
# no load here.
# Held here, on whichever engine runs it: the LIBRARIES of the chain accepted on Lean's axioms
# and on no parameter — the rules of a run with what is outside for a branch, a tail call and
# a call of a function of the program, the rules of a tie (v3/compile/tie.shard), the rules at
# a World of a call whose callee leaves the memory as it was (tie_at.shard), and what the
# count the code keeps gives a write (lib/len.shard) —, and the program's meaning and code as
# definitions.
# Exit code = the number of checks that failed.
NAME=compile_say_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile

# the files `say`'s claim imports, without the claim: its proofs are its build's
"${LOAD[@]}" $C/lib/rep.shard $C/put.shard $C/lib/len.shard $C/x86/file.shard $C/start_rep.shard $C/examples/say/say_ir.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in std.world.write_all compile.put.put_ext compile.put.put_wx compile.examples.say.say_src.say_line compile.examples.say.say_src.say_each compile.examples.say.say_src.say compile.lib.len.count_on models.x86.world.world_res; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in takes its program as a function: accepted, a template with its equations
for f in models.x86.world.prog_res; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
for t in compile.tie.fn_ties_deeper compile.tie.tie_rec compile.tie_at.fn_ties_in_use compile.tie_at.in_fn compile.tie_at.at_tail_in compile.tie_at.at_call_in compile.tie_at.at_call_in_kept compile.tie_at.at_call_in_pure compile.tie_at.at_rec compile.tie_at.at_rec_kept compile.tie_at.at_rec_pure compile.tie_at.at_tail compile.tie_at.at_call compile.ir_laws.wends_if_true compile.ir_laws.wends_if_false compile.ir_laws.wends_tail compile.ir_laws.wends_call compile.ir_laws.wends_call_end models.x86.world.tied_exit std.world.write_all_stopped models.x86.args.str_bytes compile.tie.tie_fn compile.tie.tie_ret compile.tie.tie_let compile.tie.tie_if_true compile.tie.tie_if_false compile.tie.tie_tail compile.tie.tie_call_same compile.tie.tied_end compile.tie.tie_call compile.tie.tie_ext compile.put.put_tied compile.put.tie_put compile.put.put_wx_is compile.x86.put.put_realizes compile.x86.put.put_wx_realizes compile.x86.module.wmodule_realizes compile.x86.module.one_out_realizes compile.x86.link.start_ends_top compile.examples.say.say_src.sample_say compile.lib.len.count_on_val compile.lib.len.count_on_len compile.lib.len.count_put_map compile.lib.len.count_put_top compile.lib.len.count_put_bytes compile.tie_at.at_call_pure compile.tie_at.at_call_kept compile.tie_at.unchanged_refl compile.tie_at.pair_world; do
  checks=$((checks+1)); grep -q "^ACCEPT $t " "$OUT/load.txt" || bad "$t is not accepted"
  axs=$(grep "^ACCEPT $t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT $t " "$OUT/load.txt" | grep -q ' params= ' || bad "$t rests on a parameter"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
