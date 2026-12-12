# `digits`

- KIND OF TASK: a test on the data.
- WHAT IT DOES: writes each argument that begins with a digit on a line: two tests of a byte, one after the other.
- WHAT A CLIENT WROTE: the meaning (`digits_src.shard`, 33 lines); its code in the intermediate
  language (`digits_ir.shard`, 70 lines); the claim (`digits_claim.shard`, 178 lines: 7 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`digits_build.shard`, 56 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven at the first turn.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh digits` (the gate, native only) and `../../claim_check.sh digits`
  (a producer's loop, two to five minutes).
