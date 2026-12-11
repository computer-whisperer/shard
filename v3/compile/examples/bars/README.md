# `bars`

- KIND OF TASK: a loop that counts.
- WHAT IT DOES: writes, for each argument, a row of as many stars as it has bytes: a count taken from a string's length.
- WHAT A CLIENT WROTE: the meaning (`bars_src.shard`, 32 lines); its code in the intermediate
  language (`bars_ir.shard`, 60 lines); the claim (`bars_claim.shard`, 145 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`bars_build.shard`, 56 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven at the second turn.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh bars` (the gate, native only) and `../../claim_check.sh bars`
  (a producer's loop, two to five minutes).
