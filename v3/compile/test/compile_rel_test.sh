#!/usr/bin/env bash
# v3/compile/test/compile_rel_test.sh — A TIE WHOSE ANSWER IS A RELATION, and the two libraries
# that stand on it: what a function that BUILDS a value is tied with, and how a value of any
# type of a meaning stands in memory, with nothing made for a type.
# v3/compile/tie_r.shard has the relational tie: a function's code returned SOME word and left
# a memory that a relation holds of together (`tied_r`, `ties_r`, `fn_ties_r`; at a World,
# `ties_rat`, `fn_ties_rin`) — tie.shard's tie is the case of one word and a condition —, a
# rule for each statement form, proven from the intermediate machine's laws, and the calls
# between the two ties. It is the compile system's own and names no representation
# (compile_file_test.sh holds the line).
# v3/compile/lib/heap.shard has AN ALLOTTING LIBRARY BEHIND SHARED NAMES (`heap`, `used`,
# `cap`, `grown`, `fresh`, `built`): what a claim says of memory allotted, by names another
# way of allotting can give too; its one function of code (`heap_alloc`); the lemmas of a
# block filled word by word; and its own rules of a call and of a tail call, which hand what
# a builder left as facts and read a tail call's value from the caller's relation.
# v3/compile/lib/shape.shard has A LAYOUT AS DATA: a description of how a value stands (`Sh`:
# a number, a block of fields), what it is for a word to stand so (`sh_in`, `sh_at`), the
# lemmas of a number's test, a block's load and a block built — proven once, for every type
# —, and two builders' code. A type brings one function from its values to descriptions,
# written in source.
# v3/compile/lib/span.shard has A SPAN OF BYTES in memory handed out, its count a word: what
# a file read into a buffer is to code that reads it a byte at a time, with the lemmas of a
# loop over one and of the allotting library's start above one.
# v3/compile/lib/guard.shard has an equation said at a head of its own, for the premise of a
# lemma that a search is to refuse at once.
# v3/compile/examples/lex/ is the first program on them, the lexer of the formatter: its
# descriptions (`lex_sh.shard`), what its ties ask of the meaning beside the source
# (`lex_cut.shard`: the loop as one function that hands a move on, proven to be the lexer's;
# what each step uses of memory; its room, and the room's bound in the input's length, by
# hand) and the lemmas of its program's kit (`lex_kit.shard`: its room, the bytes read as a
# span, what the lexer gave). Its ties are its build's (test/claim_build.sh `lex`, native
# only; docs/LAW.md §6 ruling 35).
# Held here, on whichever engine runs it: the files load with nothing refused and nothing
# pending; the functions are definitions with their equations; the statements are accepted;
# each theorem is accepted on Lean's axioms and the kernel's view alone.
# Exit code = the number of checks that failed.
NAME=compile_rel_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile
. $C/test/held.sh

"${LOAD[@]}" $C/tie_r.shard $C/lib/heap.shard $C/lib/shape.shard $C/lib/span.shard $C/lib/guard.shard $C/examples/lex/lex_sh.shard $C/examples/lex/lex_cut.shard $C/examples/lex/lex_kit.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in compile.lib.heap.was_mem compile.lib.heap.heap_alloc compile.lib.shape.blk_mk2 compile.lib.shape.blk_mk3 compile.examples.lex.lex_sh.bytes_sh compile.examples.lex.lex_sh.tok_sh compile.examples.lex.lex_sh.toks_sh compile.examples.lex.lex_sh.bool_sh compile.examples.lex.lex_sh.lexst_sh compile.examples.lex.lex_sh.step_sh compile.examples.lex.lex_sh.opt_sh compile.examples.lex.lex_cut.lex_go compile.examples.lex.lex_cut.step_on compile.examples.lex.lex_cut.run_end compile.examples.lex.lex_cut.lex_run compile.examples.lex.lex_cut.st_len compile.examples.lex.lex_cut.atom_cost compile.examples.lex.lex_cut.str_cost compile.examples.lex.lex_cut.com_cost compile.examples.lex.lex_cut.step_cost compile.examples.lex.lex_cut.go_st compile.examples.lex.lex_cut.go_acc compile.examples.lex.lex_cut.lex_room compile.examples.lex.lex_cut.loop_room compile.examples.lex.lex_cut.go_room compile.examples.lex.lex_cut.go_len compile.examples.lex.lex_cut.move_need compile.examples.lex.lex_cut.move_cost compile.examples.lex.lex_cut.end_need compile.examples.lex.lex_cut.go_n; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
for d in compile.tie_r.tied_r compile.tie_r.ties_r compile.tie_r.fn_ties_r compile.tie_r.ties_rat compile.tie_r.fn_ties_rin compile.tie_r.rel_gives compile.lib.heap.used compile.lib.heap.cap compile.lib.heap.heap compile.lib.heap.grown compile.lib.heap.fresh compile.lib.heap.built compile.lib.heap.filling compile.lib.shape.sh_in compile.lib.shape.sh_at compile.lib.span.bytes_on compile.lib.span.span_at compile.lib.span.span_in compile.lib.guard.num_is compile.lib.guard.word_is compile.examples.lex.lex_cut.room_for compile.examples.lex.lex_cut.go_for compile.examples.lex.lex_cut.pays compile.examples.lex.lex_kit.opt_at; do
  checks=$((checks+1)); grep -q "^ACCEPT $d " "$OUT/load.txt" || bad "the statement $d is not accepted"
done
for t in compile.tie_r.tied_r_end compile.tie_r.tied_end_r compile.tie_r.tr_fn compile.tie_r.tr_ret compile.tie_r.tr_let compile.tie_r.tr_store compile.tie_r.tr_if_true compile.tie_r.tr_if_false compile.tie_r.tr_weaken compile.tie_r.tr_tail compile.tie_r.fn_ties_r_deeper compile.tie_r.tr_call compile.tie_r.tie_call_r compile.tie_r.rin_fn compile.tie_r.rat_ret compile.tie_r.rat_let compile.tie_r.rat_store compile.tie_r.rat_if_true compile.tie_r.rat_if_false compile.tie_r.rat_if compile.tie_r.rel_gives_refl compile.tie_r.rat_tail_in compile.tie_r.rat_call_in compile.tie_r.at_call_rin compile.tie_r.rat_call_same compile.tie_r.at_call_r_same compile.lib.heap.heap_load compile.lib.heap.heap_store compile.lib.heap.alloc_fresh compile.lib.heap.fresh_store0 compile.lib.heap.fresh_store compile.lib.heap.grown_keep compile.lib.heap.grown_changed compile.lib.heap.built_intro compile.lib.heap.rat_call_built compile.lib.heap.at_call_built compile.lib.heap.put_read compile.lib.heap.put_skip compile.lib.heap.fill_start compile.lib.heap.fresh_off compile.lib.heap.fill_put compile.lib.heap.fill_put0 compile.lib.heap.fill_grown compile.lib.heap.heap_top compile.lib.heap.heap_fits compile.lib.heap.grown_frame compile.lib.heap.grown_le compile.lib.heap.fill_in compile.lib.heap.fill_used compile.lib.heap.grown_refl compile.lib.heap.built_gives compile.lib.heap.rat_tail_built compile.lib.heap.len_step compile.lib.heap.len_room_head compile.lib.heap.len_room_tail compile.lib.heap.len_use_cons compile.lib.heap.used_made compile.lib.heap.cap_made compile.lib.heap.heap_made compile.lib.shape.sh_in_move compile.lib.shape.sh_keep compile.lib.shape.sh_num_lit compile.lib.shape.sh_num_as compile.lib.shape.sh_num_val compile.lib.shape.sh_num_eq compile.lib.shape.sh_num_ne compile.lib.shape.sh_num_small compile.lib.shape.sh_blk_big compile.lib.shape.sh_load0 compile.lib.shape.sh_part0 compile.lib.shape.sh_load1 compile.lib.shape.sh_part1 compile.lib.shape.sh_load2 compile.lib.shape.sh_part2 compile.lib.shape.sh_built2 compile.lib.shape.sh_built3 compile.lib.span.bytes_on_keep compile.lib.span.span_keep compile.lib.span.span_nil_test compile.lib.span.span_cons_test compile.lib.span.span_load8 compile.lib.span.span_head compile.lib.span.span_tail compile.lib.span.bytes_on_mem compile.lib.span.bytes_on_of compile.lib.span.span_made compile.lib.span.span_made_on compile.lib.guard.num_is_refl compile.lib.guard.word_is_refl compile.examples.lex.lex_cut.lex_run_bad compile.examples.lex.lex_cut.lex_run_step compile.examples.lex.lex_cut.lex_run_go compile.examples.lex.lex_cut.go_len_ite compile.examples.lex.lex_cut.step_none_len compile.examples.lex.lex_cut.step_len compile.examples.lex.lex_cut.go_room_le compile.examples.lex.lex_cut.room_step compile.examples.lex.lex_cut.room_end compile.examples.lex.lex_cut.go_fits compile.examples.lex.lex_cut.go_room_of compile.examples.lex.lex_cut.go_use compile.examples.lex.lex_cut.run_stop_aux compile.examples.lex.lex_cut.run_stop_fits compile.examples.lex.lex_cut.run_move_aux compile.examples.lex.lex_cut.run_move_fits compile.examples.lex.lex_cut.run_next_aux compile.examples.lex.lex_cut.run_next_fits compile.examples.lex.lex_cut.run_use_aux compile.examples.lex.lex_cut.run_use compile.examples.lex.lex_cut.pays_cost compile.examples.lex.lex_cut.pays_move compile.examples.lex.lex_cut.step_none_pays compile.examples.lex.lex_cut.not_ws compile.examples.lex.lex_cut.not_delim compile.examples.lex.lex_cut.atom_delim_pays compile.examples.lex.lex_cut.step_pays compile.examples.lex.lex_cut.go_n_ite compile.examples.lex.lex_cut.step_none_n compile.examples.lex.lex_cut.step_n compile.examples.lex.lex_cut.lex_room_le compile.examples.lex.lex_cut.loop_room_le compile.examples.lex.lex_kit.lex_room_w compile.examples.lex.lex_kit.lex_room_top compile.examples.lex.lex_kit.lex_count_val compile.examples.lex.lex_kit.lex_count_is compile.examples.lex.lex_kit.path_len_is compile.examples.lex.lex_kit.lex_read_span compile.examples.lex.lex_kit.lex_first_room compile.examples.lex.lex_kit.lex_room_made compile.examples.lex.lex_kit.opt_none_test compile.examples.lex.lex_kit.opt_some_word compile.examples.lex.lex_kit.opt_some_test compile.examples.lex.lex_kit.opt_at_run compile.examples.lex.lex_kit.state_word compile.examples.lex.lex_kit.state_not_one; do
  held $t "$OUT/load.txt"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
