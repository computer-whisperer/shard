#!/usr/bin/env bash
# v3/kernel/test/x86_write_test.sh — THE KERNEL at the x86-64 model's boundary (v3/models/x86)
# and THE VIEW a program has of it (v3/os/world): the kernel's answers to a process's calls
# and its files as an input of a run, the bytes it has written as part of how the run ends
# (linux.shard); the rules of the system calls `write` (write.shard), `read` and `open`
# (read.shard), each by the kernel's next answer, and of `mmap` and `munmap` (mmap.shard),
# each by its next answer to a request for memory, with the laws of the ranges the two
# change (maps.shard); and the view — a World that is opaque, the
# four calls, their laws — checked against the model, its implementation
# (os/world/world.shard).
# Held here, on whichever engine runs it: the model's rules accepted on Lean's axioms and no
# parameter; EVERY LAW OF THE VIEW DISCHARGED by the model's proof of it — accepted on Lean's
# axioms and no parameter —, none pending, none in error; and what the view proves of its own
# laws accepted on the view alone.
# A file that writes, run from end to end on every list of the kernel's answers, is a
# compiled program's: the files of v3/compile/examples, their cases on the model and on the
# processor (v3/compile/test/claim_build.sh).
# Exit code = the number of checks that failed.
NAME=x86_write_test; . "$(dirname "$0")/x86_common.sh"

"${LOAD[@]}" $M/loaded.shard $M/write.shard $M/read.shard $M/mmap.shard $M/maps.shard $M/world.shard v3/os/world > "$OUT/load.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the files did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|LOAD-ERROR|ERROR|POLICY' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q '^LOAD: .* refused 0  pending 0 .* errors 0$' "$OUT/load.txt" || { bad "the summary is not 0 refused, 0 pending, 0 errors"; grep '^LOAD:' "$OUT/load.txt"; }
for f in os.how.took os.how.gave os.how.as_bytes os.how.file_at models.x86.linux.mem_bytes models.x86.linux.write_to models.x86.linux.on_write models.x86.linux.put_all models.x86.linux.read_to models.x86.linux.on_read models.x86.linux.path_at models.x86.linux.open_to models.x86.linux.on_open models.x86.linux.grantable models.x86.linux.free_at models.x86.linux.map_to models.x86.linux.on_mmap models.x86.linux.seg_given models.x86.linux.seg_out models.x86.linux.unmap_to models.x86.linux.on_munmap models.x86.linux.on_syscall models.x86.linux.os_start models.x86.linux.move models.x86.linux.run; do
  checks=$((checks+1)); grep -q "^DEFINE $f equations=." "$OUT/load.txt" || bad "$f is not a definition with its equations"
done
# the model's rules: on Lean's axioms, on no parameter
for t in laws.run_of_steps laws.comes_trans laws.comes_of_reaches laws.ends_of_comes laws.comes_of_move laws.ends_of_move laws.run_exit laws.mem_bytes_length laws.mem_bytes_take laws.mem_bytes_drop laws.mem_bytes_split laws.mem_bytes_outside loaded.loaded_byte loaded.loaded_bytes write.err_word_big write.write_call write.write_took write.write_err write.write_kill read.put_all_other read.mem_bytes_put_all read.read_call read.read_took read.read_err read.read_kill read.open_call read.open_fd read.open_absent read.open_err read.open_kill laws.reaches_maps laws.reaches_segs mmap.mmap_call mmap.mmap_got mmap.mmap_none mmap.mmap_err mmap.mmap_kill mmap.munmap_call mmap.munmap_took mmap.munmap_err mmap.munmap_kill maps.mapped_held maps.seg_clear_not_has maps.clear_not_held maps.seg_clear_in maps.clear_in maps.grantable_inv maps.mem_zero_zero maps.mem_zero_succ maps.mem_zero_out maps.held_outside maps.mapped_app_left maps.mapped_app_right maps.mapped_app_inv maps.clear_app maps.grantable_app maps.mapped_holds maps.apart_words maps.words_held maps.mem_zero_in maps.grantable_cover maps.seg_out_app maps.seg_out_mapped maps.seg_out_held maps.mapped_cons_out maps.apart_cons maps.shut_clear maps.shut_mapped maps.shut_none maps.seg_given_perm maps.seg_clear_inside maps.clear_head maps.clear_tail; do
  checks=$((checks+1)); grep -q "^ACCEPT models.x86.$t " "$OUT/load.txt" || bad "models.x86.$t is not accepted"
  axs=$(grep "^ACCEPT models.x86.$t " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "models.x86.$t rests on $other"
  checks=$((checks+1)); grep "^ACCEPT models.x86.$t " "$OUT/load.txt" | grep -q ' params= ' || bad "models.x86.$t rests on a parameter"
done

# ---- the view against the model ---------------------------------------------------------------------
# what a program is given: the type and the calls, each a definition of the model's
for s in life output sys_write sys_exit file unread sys_open sys_read os_world; do
  checks=$((checks+1)); grep -qx "DISCHARGE os.world.$s defined" "$OUT/load.txt" || bad "the view's function $s is not defined by the model"
done
checks=$((checks+1)); grep -qx "DISCHARGE os.world.World type" "$OUT/load.txt" || bad "the view's World is not the model's type"
# every law: discharged, by a proof on Lean's axioms and no parameter. The program's part —
# what the four calls do in a process that runs, and that a process that has stopped stays as
# it is —, then the model's part, which ties the World of what is outside to the kernel's rules
LAWS="sys_write_live sys_exit_live sys_open_live sys_read_live sys_read_bytes sys_read_most sys_write_stopped sys_exit_stopped sys_open_stopped sys_read_stopped os_live os_world_mm os_output os_write_took os_write_err os_write_kill os_file os_unread os_open_took os_open_absent os_open_err os_open_kill os_read_took os_read_err os_read_kill"
for l in $LAWS; do
  checks=$((checks+1)); grep -qx "DISCHARGE os.world.$l proved" "$OUT/load.txt" || bad "the law $l is not discharged by the model"
  axs=$(grep "^IMPL ACCEPT os.world.$l " "$OUT/load.txt" | sed -E 's/.*axioms=([^ ]*).*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); grep -q "^IMPL ACCEPT os.world.$l " "$OUT/load.txt" && [ -z "${other// /}" ] || bad "the model's proof of $l rests on $other"
  checks=$((checks+1)); grep "^IMPL ACCEPT os.world.$l " "$OUT/load.txt" | grep -q ' params= ' || bad "the model's proof of $l rests on a parameter"
done
# and no law but these: a law added to the view is added here
checks=$((checks+1)); [ "$(grep -c '^DISCHARGE os\.world\..* proved$' "$OUT/load.txt")" = "$(echo $LAWS | wc -w)" ] || bad "the laws discharged are not the $(echo $LAWS | wc -w) named here: $(grep -c '^DISCHARGE os\.world\..* proved$' "$OUT/load.txt")"
checks=$((checks+1)); [ "$(grep -c -E '^IMPL-ERROR|^DISCHARGE .* pending$|^IMPL PENDING' "$OUT/load.txt")" = 0 ] || { bad "a law of the view is pending or in error"; grep -E '^IMPL-ERROR|^DISCHARGE .* pending$|^IMPL PENDING' "$OUT/load.txt" | head -3 | cut -c1-240; }
# what the view proves of its own laws: on the view alone
for t in stop_if stop_dif sys_exit_dead sys_open_dead; do
  l=$(grep "^ACCEPT os.world.$t " "$OUT/load.txt")
  checks=$((checks+1)); [ -n "$l" ] || { bad "os.world.$t is not accepted"; continue; }
  other=$(echo "$l" | sed -E 's/.* axioms=([^ ]*) params=([^ ]*).*/\1,\2/' | tr ',' '\n' | grep -v '^os\.world\.' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "os.world.$t rests on $other"
done

echo "$NAME: $checks checks, $fail failed"
exit $fail
