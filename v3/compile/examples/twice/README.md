# `twice`

- KIND OF TASK: a program that writes.
- WHAT IT DOES: writes each argument twice, then a line's end.
- WHAT A CLIENT WROTE: the meaning (`twice_src.shard`, 25 lines); its code in the intermediate
  language (`twice_ir.shard`, 56 lines); the claim (`twice_claim.shard`, 130 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`twice_build.shard`, 60 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven at the first turn of the check.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh twice` (the gate, native only) and `../../claim_check.sh twice`
  (a producer's loop, two to five minutes).
