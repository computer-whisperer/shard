#!/usr/bin/env bash
# v3/compile/test/compile_greet_test.sh — a COMPILED program that writes (v3/compile/examples/greet/greet_src.shard):
# `greet`, a function on a World (v3/std/world.shard), whose intermediate code calls the
# platform's `write_all` as an outside function (v3/compile/put.shard, x86/put.shard) and goes
# through the pass. That its code is tied and that its file ends as `greet` says — on the
# World its process starts with, for every stack and EVERY list of the kernel's answers — are
# CLAIMED (v3/compile/examples/greet/greet_claim.shard `greet_at_tie`, `greet_file_ends`), and `greet`'s own
# build program proves both at each build and writes the file: they, the file's cases and the
# processor's runs are checked where that program runs (v3/compile/test/claim_build.sh,
# native only; docs/LAW.md §6 ruling 35) and by no load here.
# Held here, on whichever engine runs it: the LIBRARIES of the chain accepted on Lean's axioms
# and on no parameter — the run of intermediate code with what is outside a process, the
# pass's theorem and the link over it, `write_all`'s code at a seam, the rules that tie a
# function that writes (v3/compile/tie.shard, put.shard) and the same at a World with the
# lemmas the claim's proof cites (tie_at.shard, rep.shard) —, and the program's meaning and
# code as definitions.
# Exit code = the number of checks that failed.
NAME=compile_greet_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile

# the files `greet`'s claim imports, without the claim: its proofs are its build's
"${LOAD[@]}" $C/lib/rep.shard $C/put.shard $C/x86/file.shard $C/start_rep.shard $C/examples/greet/greet_ir.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in std.world.took std.world.put std.world.after_put std.world.write_all compile.put.put_out compile.put.put_ext compile.put.put_wx compile.examples.greet.greet_src.greet models.x86.world.world_res models.x86.linux.exit_of; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in takes its program as a function: accepted, a template with its equations
for f in models.x86.world.plain_res; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
# the run with the outside is a definition by its recursion: accepted, with its equations
checks=$((checks+1)); grep -q "^ACCEPT compile.ir.wrun " "$OUT/load.txt" && grep -q "^TEMPLATE compile.ir.wrun .*equations=." "$OUT/load.txt" || bad "compile.ir.wrun is not accepted with its equations"
for t in compile.ir_laws.wlift_is compile.ir_laws.wrun_more compile.ir_laws.wends_call_ext compile.ir_laws.wends_call_ext_end compile.x86.seam.arrives_comes compile.x86.seam.realizes_lift compile.x86.call.call_law compile.x86.tail.tail_law compile.x86.function.sim_all compile.x86.function.cfn_ok compile.x86.module.wmodule_realizes compile.x86.module.lift_ext compile.x86.module.unlift_fn compile.x86.module.module_realizes compile.x86.link.exit_ends compile.x86.link.start_ends_top compile.x86.link.start_exits_top compile.x86.link.start_ends models.x86.world.send_put models.x86.world.tied_exit std.world.write_all_stopped models.x86.bytes.le64_bytes models.x86.bytes.held_bytes compile.put.put_ext_inv compile.put.put_all compile.put.put_fail compile.put.put_kill compile.put.put_tied compile.put.tie_put compile.tie.tie_fn compile.tie.tie_ret compile.tie.tie_let compile.tie.tie_ext compile.x86.put.put_arrives compile.x86.put.put_realizes compile.x86.put.put_wx_realizes compile.x86.module.one_out_realizes compile.put.put_wx_is compile.lib.rep.args_rs_readable compile.lib.rep.bytes_put_map compile.lib.rep.bytes_put_top compile.lib.rep.bytes_put_bytes compile.tie_at.fn_ties_at_use compile.tie_at.unchanged_refl compile.tie_at.pair_world compile.tie_at.at_fn compile.tie_at.at_ret compile.tie_at.at_let compile.put.at_put; do
  checks=$((checks+1)); grep -q "^ACCEPT $t " "$OUT/load.txt" || bad "$t is not accepted"
  axs=$(grep "^ACCEPT $t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT $t " "$OUT/load.txt" | grep -q ' params= ' || bad "$t rests on a parameter"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
