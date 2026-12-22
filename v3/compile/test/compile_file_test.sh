#!/usr/bin/env bash
# v3/compile/test/compile_file_test.sh — A PROGRAM'S FILE, made by no hand: the two libraries
# from which a World program's build proves that its executable ends as its meaning says.
# v3/compile/x86/file.shard has the file as a FUNCTION of what a program says of its start —
# the data words pushed, the addresses handed to the entry —, of its module and of the
# entry's index (`pf_file`); the facts a file's theorem needs of the assembled file as ONE
# CHECK that function makes, and what it answers — the bytes where the check passes, nothing
# otherwise (`pf_ok`, `pf_out`; `pf_ok_facts`, `pf_out_some`: docs/LAW.md §6 ruling 55); what
# it is for bytes to be a file that ends as the program's meaning says, for a program of its
# arguments and for one of none (`file_runs_deep`, `file_runs_plain`), and the statement a
# claim makes, of WHATEVER BYTES THE FILE FUNCTION ANSWERS (`file_ends_as`,
# `file_ends_plain`); the theorems that give the first from the facts of the assembled file
# and the entry's tie in any memory the start leaves, to the status and the World the
# meaning gives of that start — a status may differ with the arguments — (`file_ends_core`,
# `file_runs_deep_facts`, `file_runs_plain_facts`), and those a build applies, which take the
# entry's index and its tie and no fact of the assembled file (`file_ends_intro`,
# `file_ends_plain_intro`; `fn_gives_word` for a tie that says its word otherwise).
# v3/compile/x86/file_or.shard has the form of a program that MAY END EARLY in a failure its
# code declares: its file ends as the meaning's status says on some World on the way to the
# meaning's (`file_ends_plain_or`, `file_ends_plain_or_intro`; of a program of its arguments
# `file_ends_deep_or`, its run within a depth, and `file_ends_as_or`, the depth 0), restated
# the same way.
# v3/compile/test/file_check.shard has the check answering BOTH WAYS on a small program: bytes
# for `up`'s file as its claim states it, nothing where the start is handed seven words.
# v3/compile/short.shard has the meaning of a file that refuses the inputs its code has no
# room for, with a status of its own (`or_short`).
# v3/compile/start_rep.shard has what a start hands an entry as the representations a tie's
# hypotheses are written in (v3/compile/lib/rep.shard): bytes of a data word, the argument block,
# a scratch word, and a region's facts — readable, writable, under the top, apart.
# v3/compile/ext_at.shard has an outside function tied at a World, the rule of a call of one,
# and the answer of a compiled function called from outside its module (`run_ext`, with
# `ext_of_tie`).
# A program states its file's theorem in one line of its claim; the step that proves it
# (v3/compile/file_walk.shard) and the programs it is used for are checked where their build
# programs run (v3/compile/test/claim_build.sh, native only; docs/LAW.md §6 ruling 35).
# Held here, on whichever engine runs it: the libraries load with nothing refused and
# nothing pending; the file's functions and what a program's process ends in are definitions
# with their equations; the statements are accepted; and each theorem is accepted on Lean's
# axioms and on no parameter. And THE LINE between the compile system and a library of
# representations is held by reading the files (the last checks; docs/LAW.md §6 ruling 37).
# Exit code = the number of checks that failed.
NAME=compile_file_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
C=v3/compile
. $C/test/held.sh

"${LOAD[@]}" $C/x86/file.shard $C/x86/file_or.shard $C/test/file_check.shard $C/start_rep.shard $C/short.shard $C/ext_f.shard $C/sys_f.shard $C/plat/ma.shard > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in compile.x86.file.lk_place compile.x86.file.pf_parts compile.x86.file.pf_base compile.x86.file.pf_xs compile.x86.file.pf_listing compile.x86.file.pf_entries compile.x86.file.pf_at compile.x86.file.pf_need compile.x86.file.pf_bw compile.x86.file.pf_lines compile.x86.file.pf_d compile.x86.file.pf_xt compile.x86.file.pf_tbl compile.x86.file.pf_chi compile.x86.file.pf_image compile.x86.file.pf_instrs compile.x86.file.pf_file compile.x86.file.is_some compile.x86.file.nat_eqb compile.x86.file.nat_leb compile.x86.file.all_true compile.x86.file.rows_eq compile.x86.file.pf_ok compile.x86.file.pf_out models.x86.world.world_res; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# what a process ends in, and a meaning wrapped, take a program as a function: accepted, a
# template with its equations
for f in models.x86.world.prog_res models.x86.world.plain_res compile.short.or_short; do
  checks=$((checks+1)); grep -q "^ACCEPT $f " "$OUT/load.txt" && grep -q "^TEMPLATE $f .*equations=." "$OUT/load.txt" || bad "$f is not accepted with its equations"
done
for d in compile.x86.file.file_runs_deep compile.x86.file.file_runs_plain compile.x86.file_or.file_runs_plain_or compile.x86.file_or.file_runs_deep_or compile.x86.file.file_ends_deep compile.x86.file.file_ends_as compile.x86.file.file_ends_plain compile.x86.file.fn_gives_at compile.x86.file.fn_gives_in compile.x86.file_or.fn_gives_or compile.tie_f.word_only compile.x86.file_or.file_ends_plain_or compile.x86.file_or.file_ends_deep_or compile.x86.file_or.file_ends_as_or compile.ext_at.ext_ties_at compile.ext_at.run_ext compile.tie_f.fn_ties_fg compile.tie_f.fn_ties_gin compile.ext_f.ext_ties_gat compile.plat.ma.pages compile.plat.ma.mem_gave compile.plat.ma.mem_gone compile.plat.ma.gets_at compile.plat.ma.puts_at compile.tie_f.gives_g; do
  checks=$((checks+1)); grep -q "^ACCEPT $d " "$OUT/load.txt" || bad "the statement $d is not accepted"
done
for t in compile.x86.file.if_true_and compile.x86.file.all_true_cons compile.x86.file.nat_eqb_true compile.x86.file.nat_leb_true compile.x86.file.w64_val_eq compile.x86.file.rows_eq_true compile.x86.file.pf_parts_some compile.x86.file.pf_xs_some compile.x86.file.pf_listing_some compile.x86.file.pf_at_some compile.x86.file.pf_image_some compile.x86.file.pf_instrs_some compile.x86.file.pf_ok_facts compile.x86.file.pf_out_some compile.x86.file.file_runs_deep_facts compile.x86.file.file_runs_plain_facts compile.x86.file_or.file_runs_plain_or_facts compile.x86.file_or.file_runs_deep_or_facts compile.test.file_check.up_file_answers compile.test.file_check.up_seven_words_no_file compile.x86.file.fn_gives_in_intro compile.x86.file.fn_gives_in_word compile.x86.file.file_ends_deep_intro compile.x86.file.fn_gives_intro compile.x86.file.fn_gives_word compile.x86.file.file_ends_some compile.x86.link.start_ends_some compile.x86.file_or.tied_g_exit compile.x86.file_or.fn_gives_or_intro compile.x86.file_or.fn_gives_or_kept compile.x86.file_or.fn_gives_or_word compile.tie_f.word_only_intro compile.x86.file_or.file_ends_plain_or_intro compile.x86.file_or.file_ends_deep_or_intro compile.x86.file_or.file_ends_as_or_intro compile.tie_f.fat_call_g compile.tie_f.fat_rec_same compile.ext_f.fat_ext_gw compile.sys_f.opens_ext compile.sys_f.fat_sys_open_by compile.sys_f.fat_sys_exit compile.x86.file.file_ends_core compile.x86.file.file_ends_intro compile.x86.file.file_ends_plain_intro compile.start_rep.start_buf compile.start_rep.start_buf_top compile.start_rep.start_buf_readable compile.start_rep.start_buf_writable compile.start_rep.start_buf_apart compile.start_rep.start_buf_apart_r compile.start_rep.start_buf_under_args compile.start_rep.start_bytes compile.start_rep.start_bytes_in compile.start_rep.start_bytes_next compile.start_rep.start_args compile.start_rep.start_cell compile.start_rep.start_word_top compile.start_rep.start_word_readable compile.start_rep.start_word_writable compile.start_rep.start_args_readable compile.start_rep.start_data_readable compile.start_rep.start_words_apart compile.start_rep.start_words_apart_r compile.start_rep.start_word_under_args compile.ext_at.at_ext_pure compile.ext_at.wends_one compile.ext_at.wfn_ans_one compile.ext_at.run_ext_is compile.ext_at.run_ext_inv compile.ext_at.ext_of_tie compile.x86.file.ext_realizes compile.x86.file.lk_outs_realize compile.x86.file.lk_inv_then compile.x86.file.lk_parts_realize compile.x86.file.lk_mod_deep compile.lnk.lk_ans_here compile.lnk.lk_wx_next compile.tie_f.gin_fn compile.tie_f.gin_of_fin compile.tie_f.fat_ret_g compile.ext_f.ext_of_tie_g compile.ext_f.fat_ext_g compile.plat.ma.pages_ge compile.plat.ma.pages_page compile.plat.ma.pages_pos compile.plat.ma.get_guard compile.plat.ma.pages_word compile.plat.ma.get_got_test compile.plat.ma.fat_get_by compile.plat.ma.fat_put_by compile.tie_f.gives_g_refl compile.tie_f.fat_tail_g compile.ext_f.fat_ext_at compile.plat.ma.grantable_under compile.plat.ma.seg_out_second compile.plat.ma.kept_trans compile.plat.ma.kept_zero_under; do
  held $t "$OUT/load.txt"
done

# THE LINE (docs/LAW.md §6 ruling 37): how a value stands in memory, and how memory is allotted,
# is a library's, and reaches a build by its kit alone. Held by reading the files. The
# compile system's own — a file's data as one range of words, the intermediate language, the statement
# of a tie and its rules (of the tie whose answer is a relation too, tie_r.shard, of the tie whose relation is of the mapped ranges too, tie_g.shard, and of the tie that may end early in a declared failure, tie_f.shard, built on it, with the kernel's `open` in it, sys_f.shard), the pass with its proof, the file's theorem — and its form for a program that may end early, x86/file_or.shard — and the start, the steps
# of a build — import nothing but each other, the machine's model, the kernel's view with the
# platform's functions over it (v3/os) and the toolchain; and the
# steps of a build name no constant of v3/compile but a tie's rules, the numbers' lemmas and
# the file's theorem, and no representation by its bare name. A file is added to CORE by
# someone who means it to be part of how shard is compiled.
CORE="stretch ir ir_laws tie tie_at tie_r tie_g tie_f ext_at ext_f sys sys_f lnk num outline keys pieces judge walk file_walk stop_walk claim_build lib_build x86/pass x86/file x86/file_or x86/startup x86/code x86/module x86/link x86/sys x86/lists x86/mem x86/regs x86/inv x86/expr x86/entry x86/stmt x86/stmt_store x86/call x86/stmt_call x86/stmt_if x86/tail x86/function x86/seam x86/seam_laws"
names=" $(for c in $CORE; do basename "$c"; done | tr '\n' ' ')"
for f in $CORE; do
  checks=$((checks+1))
  [ -f "$C/$f.shard" ] || { bad "the line: no file $C/$f.shard"; continue; }
  for i in $(grep -o '^(import "[^"]*")' "$C/$f.shard" | sed 's/(import "//; s/")//'); do
    case "$i" in
      */models/x86/*|*/kernel/*|*/ast/*|*/meta|*/std/*|*/os/*) ;;
      *) case "$names" in
           *" $(basename "$i" .shard) "*) ;;
           *) bad "the line: $f.shard imports $i, which is not the compile system's own";;
         esac;;
    esac
  done
done
for f in keys pieces judge walk file_walk stop_walk claim_build lib_build; do
  checks=$((checks+1))
  other=$(sed 's/;.*//' "$C/$f.shard" | grep -o '(sym "[^"]*")' | sed 's/(sym "//; s/")//' | grep -E '^compile\.|_rep$' | grep -v -E '^compile\.(tie_at|tie_r|tie_f|num|x86\.file|x86\.file_or)\.' | sort -u | tr '\n' ' ')
  [ -z "${other// /}" ] || bad "the line: $f.shard names $other— a library's, which a kit hands over"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
