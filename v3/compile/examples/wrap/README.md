# `wrap`

- KIND OF TASK: a program that writes.
- WHAT IT DOES: writes each argument in square brackets on a line.
- WHAT A CLIENT WROTE: the meaning (`wrap_src.shard`, 28 lines); its code in the intermediate
  language (`wrap_ir.shard`, 62 lines); the claim (`wrap_claim.shard`, 152 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`wrap_build.shard`, 59 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session, from a meaning that is functions alone; proven at the first turn past the count of parentheses.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh wrap` (the gate, native only) and `../../claim_check.sh wrap`
  (a producer's loop, two to five minutes).
