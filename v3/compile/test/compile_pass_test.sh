#!/usr/bin/env bash
# v3/compile/test/compile_pass_test.sh — the compile system's first pass (v3/compile;
# docs/COMPILE.md §5): the intermediate machine (ir.shard) and its laws (ir_laws.shard), the
# statement that crosses a module's seam on the x86-64 model (x86/seam.shard), the pass from
# intermediate code to instructions (x86/pass.shard) and its theorem, proven once
# (x86/module.shard `wmodule_realizes`): where each function a module calls from outside realizes
# its answer, each function of the compiled module realizes its own — for the machine's run,
# which has what is outside a process (ir.shard `wrun`), and so, as its corollary
# `module_realizes`, for code that names nothing outside. Held here: the files load
# with nothing refused and nothing pending, the intermediate machine and the pass are
# definitions, and the theorem and the laws it is proven from are accepted on no axiom but
# Lean's three. The theorem's hypotheses met by a module are compile_calls_test.sh's and
# compile_modules_test.sh's.
# Exit code = the number of checks that failed.
NAME=compile_pass_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile

"${LOAD[@]}" $C/x86/module.shard > "$OUT/pass.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the pass did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/pass.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/pass.txt" || { bad "the pass's summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/pass.txt"; }
checks=$((checks+1)); [ "$(grep -c '^RUNNABLE fn ' "$OUT/pass.txt")" = 0 ] || { bad "a function of the compile system is a program without a definition"; grep '^RUNNABLE fn ' "$OUT/pass.txt" | head -5 | cut -c1-200; }
for f in ir.ieval ir.ievals x86.seam.regs_of x86.pass.cexp x86.pass.cargs x86.pass.cstm x86.pass.cfn x86.pass.cmod x86.pass.compile x86.code.placedb x86.code.hit x86.code.placedw x86.pass.call_need x86.pass.srec x86.pass.has_rec x86.pass.blank x86.pass.rsite x86.pass.rwords x86.pass.pairs_eq x86.pass.compile_bw x86.pass.compile_zs x86.inv.call_room x86.inv.tail_room; do
  checks=$((checks+1)); grep -q "^DEFINE compile.$f equations=." "$OUT/pass.txt" || bad "compile.$f is not a definition with its equations"
done
for t in x86.code.hit_true x86.code.placedw_ok x86.code.placedw_placed ir_laws.wcal_rec_zero ir_laws.wcal_rec_pos ir_laws.wrun_deeper ir_laws.wends_deeper ir_laws.wfn_ans_deeper ir_laws.wends_rec ir_laws.wends_rec_end x86.inv.mx_le_plus x86.inv.mul_pred x86.inv.tail_room_le x86.call.call_fits x86.module.env_of x86.module.mod_deep x86.module.pairs_eq_true x86.module.compile_inv x86.module.wmodule_deep ir.wrun ir_laws.wlift_is ir_laws.wrun_call_inv ir_laws.wends_store ir_laws.wrun_more x86.seam.arrives_comes x86.seam.realizes_lift x86.module.wmodule_realizes x86.module.wfn_realizes_ext x86.module.unlift_fn ir_laws.wrun_tail_inv ir_laws.wrun_front ir_laws.iends_ret ir_laws.iends_let ir_laws.iends_if_true ir_laws.iends_if_false ir_laws.iends_tail ir_laws.iends_call ir_laws.iends_call_ext x86.seam_laws.realizes_sub x86.seam_laws.realizes_part x86.code.placedb_ok x86.mem.framed_back_kept x86.call.call_law x86.tail.tail_law x86.expr.cexp_all x86.stmt_store.sim_store x86.function.sim_all x86.function.cfn_ok x86.module.module_realizes x86.module.fn_realizes_ext x86.module.pair_at_one; do
  checks=$((checks+1)); grep -q "^ACCEPT compile.$t " "$OUT/pass.txt" || bad "compile.$t is not accepted"
  axs=$(grep "^ACCEPT compile.$t " "$OUT/pass.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "compile.$t rests on $other"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
