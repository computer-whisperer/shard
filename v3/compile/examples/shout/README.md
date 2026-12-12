# `shout`

- KIND OF TASK: a program that writes.
- WHAT IT DOES: writes each argument, then a mark and a line's end in one write.
- WHAT A CLIENT WROTE: the meaning (`shout_src.shard`, 26 lines); its code in the intermediate
  language (`shout_ir.shard`, 58 lines); the claim (`shout_claim.shard`, 133 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`shout_build.shard`, 60 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session, from the meaning to the executable (it wrote its file's start too); proven at the first turn.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh shout` (the gate, native only) and `../../claim_check.sh shout`
  (a producer's loop, two to five minutes).
