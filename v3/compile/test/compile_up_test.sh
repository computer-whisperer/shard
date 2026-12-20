#!/usr/bin/env bash
# v3/compile/test/compile_up_test.sh — a COMPILED program whose code STORES
# (v3/compile/examples/up/up_src.shard): `up`, a function of its command-line arguments on a World
# (v3/os/world) that writes each argument after the name with every character replaced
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
# caller gives (v3/compile/lib/fill.shard; and, of another way to allot memory,
# v3/compile/lib/region.shard — a region with a mark and a chain of cells in it —, with the
# one lemma by hand of the meaning of the program that has a pool beside such a region,
# v3/compile/examples/thrice/thrice_len.shard — the pool's own library is compile_rel_test.sh's —:
# their layout functions definitions with their equations and their lemmas accepted as the
# others are): the address after its bytes a definition with its
# equations, its lemmas accepted so, those among them that give a list room in a buffer of
# several words from a length tested — the ties that cite them are test/tie_shapes.sh's and
# test/claim_build.sh's (`fills`, `under`). And the library of a TREE of a meaning's own type
# (v3/compile/lib/sx.shard: the type, the depth of its brackets and the depth's three descents;
# v3/compile/lib/tree.shard: a node a block of four words, followed): the depth and the
# representation definitions with their equations, the lemmas accepted as the others are —
# the tie that cites them is test/tie_shapes.sh's. And of a tree BUILT and READ FROM A TEXT
# (v3/compile/lib/text.shard: a text's first byte and the text after it; grow.shard: blocks
# allotted at a mark whose word stands above them, and what a builder leaves; scan.shard: a
# cursor on the text, room asked of the text, and what a reader leaves): the count of a tree's
# items, the two views of a text and the two layout functions definitions with their
# equations, the lemmas accepted as the others are — the ties that cite them are
# test/claim_build.sh's (`tree`).
# Exit code = the number of checks that failed.
NAME=compile_up_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile
. $C/test/held.sh

# the files `up`'s claim imports, without the claim: its proofs are its build's
"${LOAD[@]}" $C/lib/rep.shard $C/plat/wa.shard $C/lib/fill.shard $C/lib/region.shard $C/examples/thrice/thrice_len.shard $C/lib/sx.shard $C/lib/tree.shard $C/lib/text.shard $C/lib/grow.shard $C/lib/scan.shard $C/x86/file.shard $C/start_rep.shard $C/examples/up/up_ir.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in os.write.write_all compile.sys.sys_ext compile.lib.fill.end_of compile.lib.region.pushed compile.lib.region.marked compile.lib.sx.top compile.lib.sx.ht compile.lib.sx.cnt compile.lib.tree.sx_at compile.lib.text.hd compile.lib.text.tl compile.lib.grow.sx_mark compile.lib.grow.sx_root compile.examples.up.up_src.up_char compile.examples.up.up_src.up_each compile.examples.up.up_src.up_line compile.examples.up.up_src.up_all compile.examples.up.up_src.up models.x86.world.world_res; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in takes its program as a function: accepted, a template with its equations
for f in models.x86.world.prog_res; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
for t in compile.examples.thrice.thrice_len.thrice_onto_len0 compile.examples.thrice.thrice_len.thrice_onto_len compile.lib.sx.top_left compile.lib.sx.top_right compile.lib.sx.ht_sub_child compile.lib.sx.ht_sub_tail compile.lib.sx.ht_word_tail compile.lib.tree.sx_nil_test compile.lib.tree.sx_word_test compile.lib.tree.sx_sub_test compile.lib.tree.sx_word_tag compile.lib.tree.sx_sub_tag compile.lib.tree.sx_word_tag_test compile.lib.tree.sx_sub_tag_test compile.lib.tree.sx_word_block compile.lib.tree.sx_sub_block compile.lib.tree.blk_val compile.lib.tree.blk_load compile.lib.tree.sx_word_load8 compile.lib.tree.sx_word_load16 compile.lib.tree.sx_word_load24 compile.lib.tree.sx_sub_load8 compile.lib.tree.sx_sub_load16 compile.lib.tree.sx_word_bytes compile.lib.tree.sx_word_tail compile.lib.tree.sx_sub_child compile.lib.tree.sx_sub_tail compile.lib.region.chained_reg compile.lib.region.put_frame compile.lib.region.chain_at_keep compile.lib.region.chain_at_widen compile.lib.region.reg_load compile.lib.region.reg_mark_store compile.lib.region.reg_init compile.lib.region.chain_room_fits compile.lib.region.chain_room_tail compile.lib.region.cell_store0 compile.lib.region.cell_store1 compile.lib.region.reg_bump compile.lib.region.cell_alloc_frame compile.lib.region.chain_push compile.lib.region.chained_refl compile.lib.region.chained_step compile.lib.region.chain_nil_in compile.lib.region.chained_chain compile.lib.region.chained_same compile.lib.region.chained_changed compile.lib.region.chain_nil_test compile.lib.region.chain_cons_test compile.lib.region.chain_cons_load compile.lib.region.chain_cons_head compile.lib.region.chain_next_load compile.lib.region.chain_cons_tail compile.tie_at.unchanged_gives models.x86.laws.mem_put64_low compile.lib.rep.str_cons_low compile.lib.rep.buf_cell compile.lib.fill.room_fits compile.lib.fill.room_fits1 compile.lib.fill.buf_apart_on compile.lib.fill.changed_put64_in compile.lib.fill.end_val compile.lib.fill.room_store compile.lib.fill.room_tail compile.lib.fill.room_skip compile.lib.fill.room_apart compile.lib.fill.room_apart_on compile.lib.fill.wrote_nil compile.lib.fill.wrote_cons compile.lib.fill.wrote_step compile.lib.fill.wrote_same compile.lib.fill.wrote_changed compile.lib.fill.wrote_len compile.lib.fill.wrote_put_map compile.lib.fill.wrote_put_top compile.lib.fill.wrote_put_bytes compile.ir_laws.wends_store models.x86.world.tied_weaken models.x86.world.tied_exit compile.tie.tie_fn compile.tie.tie_weaken compile.tie.tie_ret compile.tie.tie_let compile.tie.tie_store compile.tie.tie_if_true compile.tie.tie_if_false compile.tie.tie_tail compile.tie.tie_call compile.tie.tie_ext compile.sys.sys_ext_inv compile.sys.at_sys_write_by compile.sys.at_sys_exit compile.plat.wa.at_put2 compile.x86.sys.sys_ans_realizes compile.lib.rep.readable_in compile.lib.rep.writable_in compile.lib.rep.args_rs_readable compile.lib.rep.args_rs_writable compile.lib.rep.chr_add_low compile.lib.rep.str_keep compile.lib.rep.str_load compile.lib.rep.str_nil_test compile.lib.rep.str_cons_test compile.lib.rep.str_cons_chr compile.lib.rep.str_cons_tail compile.lib.rep.bytes_keep compile.lib.rep.bytes_put compile.lib.rep.cell_store compile.lib.rep.cell_frame compile.lib.rep.cell_apart compile.lib.rep.cell_put1 compile.lib.rep.argv_keep compile.lib.rep.argv_nil_test compile.lib.rep.argv_cons_test compile.lib.rep.argv_cons_load compile.lib.rep.argv_cons_head compile.lib.rep.argv_cons_tail compile.lib.rep.args_load compile.lib.rep.args_nil_test compile.lib.rep.args_cons_test compile.lib.rep.args_cons_tail compile.x86.module.wmodule_realizes compile.x86.link.start_ends_top compile.tie_at.fn_ties_at_use compile.tie_at.cond_gives_refl compile.tie_at.changed_refl compile.tie_at.changed_put64 compile.tie_at.changed_same compile.tie_at.changed_gives compile.tie_at.at_fn compile.tie_at.at_ret compile.tie_at.at_let compile.tie_at.at_store compile.tie_at.at_if_true compile.tie_at.at_if_false compile.tie_at.at_tail compile.tie_at.at_call compile.tie_at.at_call_kept compile.tie_at.at_call_pure compile.tie_at.unchanged_refl compile.tie_at.pair_world compile.lib.rep.cell_put1_map compile.lib.rep.cell_put1_top compile.lib.rep.cell_put1_byte compile.lib.rep.bytes_put_map compile.lib.rep.bytes_put_top compile.lib.rep.bytes_put_bytes compile.lib.sx.top_le compile.lib.sx.ht_le_cnt compile.lib.text.tl_len compile.lib.text.tl_len_lt compile.lib.grow.sx_at_widen compile.lib.grow.sx_at_keep compile.lib.grow.sx_mark_val compile.lib.grow.sx_word_blk compile.lib.grow.sx_sub_blk compile.lib.grow.top_load compile.lib.grow.top_store compile.lib.grow.blk_store0 compile.lib.grow.blk_store8 compile.lib.grow.blk_store16 compile.lib.grow.blk_store24 compile.lib.grow.sx_sub_free compile.lib.grow.sx_word_free compile.lib.grow.put_here compile.lib.grow.put_other compile.lib.grow.put_out compile.lib.grow.blk_made compile.lib.grow.sx_word_made compile.lib.grow.sx_sub_made compile.lib.grow.sx_push_word compile.lib.grow.sx_push_sub compile.lib.grow.sx_built_nil compile.lib.grow.sx_built_top compile.lib.grow.sx_built_same compile.lib.grow.sx_built_changed compile.lib.grow.sx_built_tree compile.lib.grow.blk_frame_w compile.lib.grow.sx_built_from compile.lib.rep.buf_word compile.lib.grow.top_made compile.lib.grow.top_made_changed compile.lib.scan.str_hd0 compile.lib.scan.str_step0 compile.lib.scan.str_first0 compile.lib.scan.cur_load compile.lib.scan.cur_store compile.lib.scan.cur_str compile.lib.scan.cur_hd_val compile.lib.scan.cur_off compile.lib.scan.top_keep compile.lib.scan.cur_over compile.lib.scan.cur_apart compile.lib.scan.cur_step compile.lib.scan.cur_frame compile.lib.scan.txt_room_tl compile.lib.scan.txt_room_next compile.lib.scan.txt_built_top compile.lib.scan.txt_built_cur compile.lib.scan.txt_nil compile.lib.scan.txt_close compile.lib.scan.txt_skip compile.lib.scan.txt_word_room compile.lib.scan.txt_sub_room compile.lib.scan.txt_sub_free compile.lib.scan.txt_word_free compile.lib.scan.txt_push_word compile.lib.scan.txt_push_sub compile.lib.scan.cur_fits compile.lib.scan.cur_made compile.lib.scan.txt_room_fits compile.lib.scan.txt_built_tree compile.lib.scan.txt_built_same compile.lib.scan.txt_built_changed compile.lib.scan.txt_built_ht; do
  held $t "$OUT/load.txt"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
