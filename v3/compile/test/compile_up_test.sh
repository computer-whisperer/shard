#!/usr/bin/env bash
# v3/compile/test/compile_up_test.sh — a COMPILED program whose code STORES
# (v3/compile/examples/up/up_src.shard): `up`, a function of its command-line arguments on a World
# (v3/std/world.shard) that writes each argument after the name with every character replaced
# by the one after it (`up HAL` writes IBM), one write a character, a line's end after each.
# The character to write is computed, so its code keeps it somewhere: four functions
# (v3/compile/examples/up/up_ir.shard), the first of which stores the character's word in a scratch word
# of the file's data and writes one byte from there. Each is tied in the one form of a tie
# (v3/compile/tie.shard): a word, a World, and a CONDITION on the memory left — here that it is
# the memory given but for the scratch word —, by one rule a statement and the lemmas of the
# values' representations (v3/compile/lib/rep.shard): a value that outlives a store is carried
# over by its `_keep` lemma, on the evidence that its region is apart from the scratch word's.
# That each function's code is tied and that the file ends as `up` says — on the World its
# process starts with, for every stack, EVERY list of arguments the kernel leaves and EVERY
# list of the kernel's answers — are CLAIMED (v3/compile/examples/up/up_claim.shard, `up_file_ends` the
# last), and `up`'s own build program proves them at each build and writes the file: they,
# the file's cases and the processor's runs are checked where that program runs
# (v3/compile/test/claim_build.sh, native only; docs/LAW.md §6 ruling 35) and by no load here.
# Held here, on whichever engine runs it: the LIBRARIES of the chain accepted on Lean's axioms
# and on no parameter — the rule of a run for a store, the rules of a tie with a condition,
# the representations' lemmas the ties cite, the same rules stated at a World with the lemmas
# in the form a rule applied by name asks for (v3/compile/tie_at.shard), the module's theorem
# and the link the file's theorem is made from —, and the program's meaning and code as
# definitions. And the library of a value code MAKES by its stores, a list in a buffer its
# caller gives (v3/compile/lib/fill.shard; and, of two more ways to allot memory,
# v3/compile/lib/region.shard — a region with a mark and a chain of cells in it — and
# v3/compile/lib/pool.shard — a pool of blocks with a free list, standing on a region's mark, with
# the one lemma by hand of the meaning of the program on it, v3/compile/examples/thrice/thrice_len.shard —:
# their layout functions definitions with their equations and their lemmas accepted as the
# others are): the address after its bytes a definition with its
# equations, its lemmas accepted so, those among them that give a list room in a buffer of
# several words from a length tested — the ties that cite them are test/tie_shapes.sh's and
# test/claim_build.sh's (`fills`, `under`). And the library of a TREE of a meaning's own type
# (v3/compile/lib/sx.shard: the type, the depth of its brackets and the depth's three descents;
# v3/compile/lib/tree.shard: a node a block of four words, followed): the depth and the
# representation definitions with their equations, the lemmas accepted as the others are —
# the tie that cites them is test/tie_shapes.sh's.
# Exit code = the number of checks that failed.
NAME=compile_up_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile

# the files `up`'s claim imports, without the claim: its proofs are its build's
"${LOAD[@]}" $C/lib/rep.shard $C/put.shard $C/lib/fill.shard $C/lib/region.shard $C/lib/pool.shard $C/examples/thrice/thrice_len.shard $C/lib/sx.shard $C/lib/tree.shard $C/x86/file.shard $C/start_rep.shard $C/examples/up/up_ir.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in std.world.write_all compile.put.put_ext compile.put.put_wx compile.lib.fill.end_of compile.lib.region.pushed compile.lib.region.marked compile.lib.pool.adr_head compile.lib.pool.adr_rest compile.lib.pool.palloc_adr compile.lib.pool.palloc_top compile.lib.pool.pbuilt compile.lib.pool.ptop compile.lib.pool.pfl compile.lib.pool.pcells compile.lib.pool.pfreed compile.lib.sx.top compile.lib.sx.ht compile.lib.tree.sx_at compile.examples.up.up_src.up_char compile.examples.up.up_src.up_each compile.examples.up.up_src.up_line compile.examples.up.up_src.up_all compile.examples.up.up_src.up models.x86.world.world_res; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in takes its program as a function: accepted, a template with its equations
for f in models.x86.world.prog_res; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
for t in compile.lib.pool.le64_put_other compile.lib.pool.off_narrow compile.lib.pool.off_rest compile.lib.pool.off_first compile.lib.pool.off_back compile.lib.pool.free_at_keep compile.lib.pool.free_at_top compile.lib.pool.free_at_low compile.lib.pool.free_at_high compile.lib.pool.cell_ok_keep compile.lib.pool.cell_ok_top compile.lib.pool.pchain_keep compile.lib.pool.pchain_top compile.lib.pool.pchain_fl_rest compile.lib.pool.pchain_fl_push compile.lib.pool.pchain_low compile.lib.pool.pchain_high compile.lib.pool.pchain_cross compile.lib.pool.ps_lo compile.lib.pool.ps_reg compile.lib.pool.ps_hd compile.lib.pool.ps_base compile.lib.pool.ps_btop compile.lib.pool.ps_free compile.lib.pool.ps_chain compile.lib.pool.ps_tophi compile.lib.pool.pool_head_load compile.lib.pool.pool_nil_test compile.lib.pool.pool_cons_test compile.lib.pool.pool_mark_load compile.lib.pool.pool_mark_store compile.lib.pool.pool_next_load compile.lib.pool.pool_head_store compile.lib.pool.pool_took_same compile.lib.pool.pool_took_changed compile.lib.pool.pooled_st compile.lib.pool.pooled_same compile.lib.pool.pooled_changed compile.lib.pool.pooled_refl compile.lib.pool.pooled_trans compile.lib.pool.pooled_gives_changed compile.lib.pool.pooled_done compile.lib.pool.pst_nil_test compile.lib.pool.pst_cons_test compile.lib.pool.pst_cell_load compile.lib.pool.pst_cons_head compile.lib.pool.pst_next_load compile.lib.pool.pst_cell_store compile.lib.pool.pool_room_first compile.lib.pool.pool_room_step compile.lib.pool.pool_room_tail compile.lib.pool.hold_frame compile.lib.pool.hold_link compile.lib.pool.pool_blk_store0 compile.lib.pool.pool_blk_store1 compile.lib.pool.pool_link_frame compile.lib.pool.pst_link compile.lib.pool.pooled_step compile.lib.pool.pst_free_frame compile.lib.pool.pst_free compile.lib.pool.pooled_free_step compile.lib.pool.pool_take_pop compile.lib.pool.pool_take_fresh compile.lib.pool.buf_word1_store compile.lib.pool.pool_init_frame compile.lib.pool.pool_init_changed compile.lib.pool.pool_init compile.lib.pool.pfreed_len compile.lib.pool.ptop_step compile.lib.pool.ptop_len compile.lib.pool.pool_room_again compile.lib.pool.buf_cell1 compile.lib.pool.reg_init_at compile.lib.pool.pool_make compile.lib.pool.marked_val compile.lib.pool.pool_fits_region compile.lib.pool.pool_fits_pool compile.examples.thrice.thrice_len.thrice_onto_len0 compile.examples.thrice.thrice_len.thrice_onto_len compile.lib.sx.top_left compile.lib.sx.top_right compile.lib.sx.ht_sub_child compile.lib.sx.ht_sub_tail compile.lib.sx.ht_word_tail compile.lib.tree.sx_nil_test compile.lib.tree.sx_word_test compile.lib.tree.sx_sub_test compile.lib.tree.sx_word_tag compile.lib.tree.sx_sub_tag compile.lib.tree.sx_word_tag_test compile.lib.tree.sx_sub_tag_test compile.lib.tree.sx_word_block compile.lib.tree.sx_sub_block compile.lib.tree.blk_val compile.lib.tree.blk_load compile.lib.tree.sx_word_load8 compile.lib.tree.sx_word_load16 compile.lib.tree.sx_word_load24 compile.lib.tree.sx_sub_load8 compile.lib.tree.sx_sub_load16 compile.lib.tree.sx_word_bytes compile.lib.tree.sx_word_tail compile.lib.tree.sx_sub_child compile.lib.tree.sx_sub_tail compile.lib.region.chained_reg compile.lib.region.put_frame compile.lib.region.chain_at_keep compile.lib.region.chain_at_widen compile.lib.region.reg_load compile.lib.region.reg_mark_store compile.lib.region.reg_init compile.lib.region.chain_room_fits compile.lib.region.chain_room_tail compile.lib.region.cell_store0 compile.lib.region.cell_store1 compile.lib.region.reg_bump compile.lib.region.cell_alloc_frame compile.lib.region.chain_push compile.lib.region.chained_refl compile.lib.region.chained_step compile.lib.region.chain_nil_in compile.lib.region.chained_chain compile.lib.region.chained_same compile.lib.region.chained_changed compile.lib.region.chain_nil_test compile.lib.region.chain_cons_test compile.lib.region.chain_cons_load compile.lib.region.chain_cons_head compile.lib.region.chain_next_load compile.lib.region.chain_cons_tail compile.tie_at.unchanged_gives models.x86.laws.mem_put64_low compile.lib.rep.str_cons_low compile.lib.rep.buf_cell compile.lib.fill.room_fits compile.lib.fill.room_fits1 compile.lib.fill.buf_apart_on compile.lib.fill.changed_put64_in compile.lib.fill.end_val compile.lib.fill.room_store compile.lib.fill.room_tail compile.lib.fill.room_skip compile.lib.fill.room_apart compile.lib.fill.room_apart_on compile.lib.fill.wrote_nil compile.lib.fill.wrote_cons compile.lib.fill.wrote_step compile.lib.fill.wrote_same compile.lib.fill.wrote_changed compile.lib.fill.wrote_len compile.lib.fill.wrote_put_map compile.lib.fill.wrote_put_top compile.lib.fill.wrote_put_bytes compile.ir_laws.wends_store models.x86.world.tied_weaken models.x86.world.tied_exit compile.tie.tie_fn compile.tie.tie_weaken compile.tie.tie_ret compile.tie.tie_let compile.tie.tie_store compile.tie.tie_if_true compile.tie.tie_if_false compile.tie.tie_tail compile.tie.tie_call compile.tie.tie_ext compile.put.put_tied compile.put.tie_put compile.lib.rep.readable_in compile.lib.rep.writable_in compile.lib.rep.args_rs_readable compile.lib.rep.args_rs_writable compile.lib.rep.chr_add_low compile.lib.rep.str_keep compile.lib.rep.str_load compile.lib.rep.str_nil_test compile.lib.rep.str_cons_test compile.lib.rep.str_cons_chr compile.lib.rep.str_cons_tail compile.lib.rep.bytes_keep compile.lib.rep.bytes_put compile.lib.rep.cell_store compile.lib.rep.cell_frame compile.lib.rep.cell_apart compile.lib.rep.cell_put1 compile.lib.rep.argv_keep compile.lib.rep.argv_nil_test compile.lib.rep.argv_cons_test compile.lib.rep.argv_cons_load compile.lib.rep.argv_cons_head compile.lib.rep.argv_cons_tail compile.lib.rep.args_load compile.lib.rep.args_nil_test compile.lib.rep.args_cons_test compile.lib.rep.args_cons_tail compile.x86.put.put_wx_realizes compile.x86.module.wmodule_realizes compile.x86.module.one_out_realizes compile.x86.link.start_ends_top compile.examples.up.up_src.sample_up compile.tie_at.fn_ties_at_use compile.tie_at.cond_gives_refl compile.tie_at.changed_refl compile.tie_at.changed_put64 compile.tie_at.changed_same compile.tie_at.changed_gives compile.tie_at.at_fn compile.tie_at.at_ret compile.tie_at.at_let compile.tie_at.at_store compile.tie_at.at_if_true compile.tie_at.at_if_false compile.tie_at.at_tail compile.tie_at.at_call compile.tie_at.at_call_kept compile.tie_at.at_call_pure compile.tie_at.unchanged_refl compile.tie_at.pair_world compile.put.at_put compile.lib.rep.cell_put1_map compile.lib.rep.cell_put1_top compile.lib.rep.cell_put1_byte compile.lib.rep.bytes_put_map compile.lib.rep.bytes_put_top compile.lib.rep.bytes_put_bytes; do
  checks=$((checks+1)); grep -q "^ACCEPT $t " "$OUT/load.txt" || bad "$t is not accepted"
  axs=$(grep "^ACCEPT $t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT $t " "$OUT/load.txt" | grep -q ' params= ' || bad "$t rests on a parameter"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
