# `say`

- KIND OF TASK: a program that writes.
- WHAT IT DOES: writes each argument after its name on a line of its own: a loop over the arguments.
- WHAT A CLIENT WROTE: the meaning (`say_src.shard`, 36 lines); its code in the intermediate
  language (`say_ir.shard`, 63 lines); the claim (`say_claim.shard`, 136 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`say_build.shard`, 60 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the executable is written after K accepted that the theorem's file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh say` (the gate, native only) and `../../claim_check.sh say`
  (a producer's loop, a minute or two).
