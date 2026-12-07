# `greet`

- KIND OF TASK: a program that writes.
- WHAT IT DOES: writes "hello, world" and a line's end, in two writes.
- WHAT A CLIENT WROTE: the meaning (`greet_src.shard`, 16 lines); its code in the intermediate
  language (`greet_ir.shard`, 29 lines); the claim (`greet_claim.shard`, 61 lines: 2 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`greet_build.shard`, 38 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the executable is written after K accepted that the theorem's file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh greet` (the gate, native only) and `../../claim_check.sh greet`
  (a producer's loop, a minute or two).
