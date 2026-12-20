#!/usr/bin/env bash
# v3/compile/test/compile_say_test.sh — a COMPILED program that writes IN A LOOP
# (v3/compile/examples/say/say_src.shard): `say`, a function of its command-line arguments on a World
# (v3/os/world) that writes each argument after the name on a line of its own. Its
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
# definitions; and WHAT `say` WRITES, and what `show` does, a program that opens a file and
# reads it, proven from the laws of the kernel's calls with no model named
# (examples/say/say_says.shard, examples/show/show_says.shard).
# Exit code = the number of checks that failed.
NAME=compile_say_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile
. $C/test/held.sh

# the files `say`'s claim imports, without the claim: its proofs are its build's
"${LOAD[@]}" $C/lib/rep.shard $C/plat/wa.shard $C/lib/len.shard $C/x86/file.shard $C/start_rep.shard $C/examples/say/say_ir.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in os.write.write_all compile.sys.sys_ext compile.examples.say.say_src.say_line compile.examples.say.say_src.say_each compile.examples.say.say_src.say compile.lib.len.count_on models.x86.world.world_res; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in takes its program as a function: accepted, a template with its equations
for f in models.x86.world.prog_res; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
for t in compile.tie.fn_ties_deeper compile.tie.tie_rec compile.tie_at.fn_ties_in_use compile.tie_at.in_fn compile.tie_at.at_tail_in compile.tie_at.at_call_in compile.tie_at.at_call_in_kept compile.tie_at.at_call_in_pure compile.tie_at.at_rec compile.tie_at.at_rec_kept compile.tie_at.at_rec_pure compile.tie_at.at_tail compile.tie_at.at_call compile.ir_laws.wends_if_true compile.ir_laws.wends_if_false compile.ir_laws.wends_tail compile.ir_laws.wends_call compile.ir_laws.wends_call_end models.x86.world.tied_exit os.write.write_all_stopped models.x86.args.str_bytes compile.tie.tie_fn compile.tie.tie_ret compile.tie.tie_let compile.tie.tie_if_true compile.tie.tie_if_false compile.tie.tie_tail compile.tie.tie_call_same compile.tie.tied_end compile.tie.tie_call compile.tie.tie_ext compile.sys.sys_ext_inv compile.sys.at_sys_write_by compile.sys.at_sys_exit compile.plat.wa.at_put2 compile.x86.sys.sys_ans_realizes compile.x86.module.wmodule_realizes compile.x86.link.start_ends_top compile.lib.len.count_on_val compile.lib.len.count_on_len compile.lib.len.count_put_map compile.lib.len.count_put_top compile.lib.len.count_put_bytes compile.tie_at.at_call_pure compile.tie_at.at_call_kept compile.tie_at.unchanged_refl compile.tie_at.pair_world; do
  held $t "$OUT/load.txt"
done

# ---- what a program writes, from the calls' laws alone -----------------------------------------
# of `say` and of `show` (which opens a file and reads it): the theorems accepted, on the
# kernel's view alone — and on its first part alone: no law of what is outside a process, the
# model's part (`os_…`), is among what they rest on
"${LOAD[@]}" $C/examples/say/say_says.shard $C/examples/show/show_says.shard > "$OUT/says.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the theorems of what is written did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/says.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/says.txt" || { bad "their summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/says.txt"; }
for t in os.write.write_all_writes os.read.read_go_reads os.read.read_go_open os.whole_reads.read_go_takes os.whole_reads.read_rounds_reads compile.examples.say.say_says.say_writes compile.examples.show.show_says.show_shows; do
  held $t "$OUT/says.txt"
  checks=$((checks+1)); [ "$(grep "^ACCEPT $t " "$OUT/says.txt" | grep -c 'os\.world\.os_')" = 0 ] || bad "$t rests on a law of the model's part of the view"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
