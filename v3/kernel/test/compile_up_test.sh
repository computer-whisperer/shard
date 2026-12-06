#!/usr/bin/env bash
# v3/kernel/test/compile_up_test.sh — a COMPILED program whose code STORES
# (v3/compile/up_src.shard): `up`, a function of its command-line arguments on a World
# (v3/std/world.shard) that writes each argument after the name with every character replaced
# by the one after it (`up HAL` writes IBM), one write a character, a line's end after each.
# The character to write is computed, so its code keeps it somewhere: four functions
# (v3/compile/up_ir.shard), the first of which stores the character's word in a scratch word
# of the file's data and writes one byte from there. Each is tied in the one form of a tie
# (v3/compile/tie.shard): a word, a World, and a CONDITION on the memory left — here that it is
# the memory given but for the scratch word —, by one rule a statement and the lemmas of the
# values' representations (v3/compile/rep.shard): a value that outlives a store is carried
# over by its `_keep` lemma, on the evidence that its region is apart from the scratch word's.
# That each function's code is tied and that the file ends as `up` says — on the World its
# process starts with, for every stack, EVERY list of arguments the kernel leaves and EVERY
# list of the kernel's answers — are CLAIMED (v3/compile/up_claim.shard, `up_file_ends` the
# last), and `up`'s own build program proves them at each build and writes the file: they,
# the file's cases and the processor's runs are checked where that program runs
# (v3/compile/test/claim_build.sh, native only; docs/LAW.md §6 ruling 35) and by no load here.
# Held here, on whichever engine runs it: the LIBRARIES of the chain accepted on Lean's axioms
# and on no parameter — the rule of a run for a store, the rules of a tie with a condition,
# the representations' lemmas the ties cite, the same rules stated at a World with the lemmas
# in the form a rule applied by name asks for (v3/compile/tie_at.shard), the module's theorem
# and the link the file's theorem is made from —, and the program's meaning and code as
# definitions. And the library of a value code MAKES by its stores, a list in a buffer its
# caller gives (v3/compile/fill.shard; and, of two more ways to allot memory,
# v3/compile/region.shard — a region with a mark and a chain of cells in it — and
# v3/compile/pool.shard — a pool of blocks with a free list, standing on a region's mark, with
# the one lemma by hand of the meaning of the program on it, v3/compile/thrice_len.shard —:
# their layout functions definitions with their equations and their lemmas accepted as the
# others are): the address after its bytes a definition with its
# equations, its lemmas accepted so, those among them that give a list room in a buffer of
# several words from a length tested — the ties that cite them are test/tie_shapes.sh's and
# test/claim_build.sh's (`fills`, `under`). And the library of a TREE of a meaning's own type
# (v3/compile/sx.shard: the type, the depth of its brackets and the depth's three descents;
# v3/compile/tree.shard: a node a block of four words, followed): the depth and the
# representation definitions with their equations, the lemmas accepted as the others are —
# the tie that cites them is test/tie_shapes.sh's.
# Exit code = the number of checks that failed.
NAME=compile_up_test; . "$(dirname "$0")/x86_common.sh"
C=v3/compile

# the files `up`'s claim imports, without the claim: its proofs are its build's
"${LOAD[@]}" $C/rep.shard $C/put.shard $C/fill.shard $C/region.shard $C/pool.shard $C/thrice_len.shard $C/sx.shard $C/tree.shard $C/x86/file.shard $C/start_rep.shard $C/up_ir.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in std.world.write_all compile.put.put_ext compile.put.put_wx compile.fill.end_of compile.region.pushed compile.region.marked compile.pool.adr_head compile.pool.adr_rest compile.pool.palloc_adr compile.pool.palloc_top compile.pool.pbuilt compile.pool.ptop compile.pool.pfl compile.pool.pcells compile.pool.pfreed compile.sx.top compile.sx.ht compile.tree.sx_at compile.up_src.up_char compile.up_src.up_each compile.up_src.up_line compile.up_src.up_all compile.up_src.up models.x86.world.world_res; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in takes its program as a function: accepted, a template with its equations
for f in models.x86.world.prog_res; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
for t in compile.pool.le64_put_other compile.pool.off_narrow compile.pool.off_rest compile.pool.off_first compile.pool.off_back compile.pool.free_at_keep compile.pool.free_at_top compile.pool.free_at_low compile.pool.free_at_high compile.pool.cell_ok_keep compile.pool.cell_ok_top compile.pool.pchain_keep compile.pool.pchain_top compile.pool.pchain_fl_rest compile.pool.pchain_fl_push compile.pool.pchain_low compile.pool.pchain_high compile.pool.pchain_cross compile.pool.ps_lo compile.pool.ps_reg compile.pool.ps_hd compile.pool.ps_base compile.pool.ps_btop compile.pool.ps_free compile.pool.ps_chain compile.pool.ps_tophi compile.pool.pool_head_load compile.pool.pool_nil_test compile.pool.pool_cons_test compile.pool.pool_mark_load compile.pool.pool_mark_store compile.pool.pool_next_load compile.pool.pool_head_store compile.pool.pool_took_same compile.pool.pool_took_changed compile.pool.pooled_st compile.pool.pooled_same compile.pool.pooled_changed compile.pool.pooled_refl compile.pool.pooled_trans compile.pool.pooled_gives_changed compile.pool.pooled_done compile.pool.pst_nil_test compile.pool.pst_cons_test compile.pool.pst_cell_load compile.pool.pst_cons_head compile.pool.pst_next_load compile.pool.pst_cell_store compile.pool.pool_room_first compile.pool.pool_room_step compile.pool.pool_room_tail compile.pool.hold_frame compile.pool.hold_link compile.pool.pool_blk_store0 compile.pool.pool_blk_store1 compile.pool.pool_link_frame compile.pool.pst_link compile.pool.pooled_step compile.pool.pst_free_frame compile.pool.pst_free compile.pool.pooled_free_step compile.pool.pool_take_pop compile.pool.pool_take_fresh compile.pool.buf_word1_store compile.pool.pool_init_frame compile.pool.pool_init_changed compile.pool.pool_init compile.pool.pfreed_len compile.pool.ptop_step compile.pool.ptop_len compile.pool.pool_room_again compile.pool.buf_cell1 compile.pool.reg_init_at compile.pool.pool_make compile.pool.marked_val compile.pool.pool_fits_region compile.pool.pool_fits_pool compile.thrice_len.thrice_onto_len0 compile.thrice_len.thrice_onto_len compile.sx.top_left compile.sx.top_right compile.sx.ht_sub_child compile.sx.ht_sub_tail compile.sx.ht_word_tail compile.tree.sx_nil_test compile.tree.sx_word_test compile.tree.sx_sub_test compile.tree.sx_word_tag compile.tree.sx_sub_tag compile.tree.sx_word_tag_test compile.tree.sx_sub_tag_test compile.tree.sx_word_block compile.tree.sx_sub_block compile.tree.blk_val compile.tree.blk_load compile.tree.sx_word_load8 compile.tree.sx_word_load16 compile.tree.sx_word_load24 compile.tree.sx_sub_load8 compile.tree.sx_sub_load16 compile.tree.sx_word_bytes compile.tree.sx_word_tail compile.tree.sx_sub_child compile.tree.sx_sub_tail compile.region.chained_reg compile.region.put_frame compile.region.chain_at_keep compile.region.chain_at_widen compile.region.reg_load compile.region.reg_mark_store compile.region.reg_init compile.region.chain_room_fits compile.region.chain_room_tail compile.region.cell_store0 compile.region.cell_store1 compile.region.reg_bump compile.region.cell_alloc_frame compile.region.chain_push compile.region.chained_refl compile.region.chained_step compile.region.chain_nil_in compile.region.chained_chain compile.region.chained_same compile.region.chained_changed compile.region.chain_nil_test compile.region.chain_cons_test compile.region.chain_cons_load compile.region.chain_cons_head compile.region.chain_next_load compile.region.chain_cons_tail compile.tie_at.unchanged_gives models.x86.laws.mem_put64_low compile.rep.str_cons_low compile.rep.buf_cell compile.fill.room_fits compile.fill.room_fits1 compile.fill.buf_apart_on compile.fill.changed_put64_in compile.fill.end_val compile.fill.room_store compile.fill.room_tail compile.fill.room_skip compile.fill.room_apart compile.fill.room_apart_on compile.fill.wrote_nil compile.fill.wrote_cons compile.fill.wrote_step compile.fill.wrote_same compile.fill.wrote_changed compile.fill.wrote_len compile.fill.wrote_put_map compile.fill.wrote_put_top compile.fill.wrote_put_bytes compile.ir_laws.wends_store models.x86.world.tied_weaken models.x86.world.tied_exit compile.tie.tie_fn compile.tie.tie_weaken compile.tie.tie_ret compile.tie.tie_let compile.tie.tie_store compile.tie.tie_if_true compile.tie.tie_if_false compile.tie.tie_tail compile.tie.tie_call compile.tie.tie_ext compile.put.put_tied compile.put.tie_put compile.rep.readable_in compile.rep.writable_in compile.rep.args_rs_readable compile.rep.args_rs_writable compile.rep.chr_add_low compile.rep.str_keep compile.rep.str_load compile.rep.str_nil_test compile.rep.str_cons_test compile.rep.str_cons_chr compile.rep.str_cons_tail compile.rep.bytes_keep compile.rep.bytes_put compile.rep.cell_store compile.rep.cell_frame compile.rep.cell_apart compile.rep.cell_put1 compile.rep.argv_keep compile.rep.argv_nil_test compile.rep.argv_cons_test compile.rep.argv_cons_load compile.rep.argv_cons_head compile.rep.argv_cons_tail compile.rep.args_load compile.rep.args_nil_test compile.rep.args_cons_test compile.rep.args_cons_tail compile.x86.put.put_wx_realizes compile.x86.module.wmodule_realizes compile.x86.module.one_out_realizes compile.x86.link.start_ends_top compile.up_src.sample_up compile.tie_at.fn_ties_at_use compile.tie_at.cond_gives_refl compile.tie_at.changed_refl compile.tie_at.changed_put64 compile.tie_at.changed_same compile.tie_at.changed_gives compile.tie_at.at_fn compile.tie_at.at_ret compile.tie_at.at_let compile.tie_at.at_store compile.tie_at.at_if_true compile.tie_at.at_if_false compile.tie_at.at_tail compile.tie_at.at_call compile.tie_at.at_call_kept compile.tie_at.at_call_pure compile.tie_at.unchanged_refl compile.tie_at.pair_world compile.put.at_put compile.rep.cell_put1_map compile.rep.cell_put1_top compile.rep.cell_put1_byte compile.rep.bytes_put_map compile.rep.bytes_put_top compile.rep.bytes_put_bytes; do
  checks=$((checks+1)); grep -q "^ACCEPT $t " "$OUT/load.txt" || bad "$t is not accepted"
  axs=$(grep "^ACCEPT $t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT $t " "$OUT/load.txt" | grep -q ' params= ' || bad "$t rests on a parameter"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
