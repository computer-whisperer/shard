# `back`

- KIND OF TASK: a value of linked parts, built in a region.
- WHAT IT DOES: writes the arguments the last first, each in square brackets: a chain of cells built in a region and followed.
- WHAT A CLIENT WROTE: the meaning (`back_src.shard`, 45 lines); its code in the intermediate
  language (`back_ir.shard`, 102 lines); the claim (`back_claim.shard`, 328 lines: 8 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`back_build.shard`, 96 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven at the first run of the check.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/len.shard`, `../../lib/region.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh back` (the gate, native only) and `../../claim_check.sh back`
  (a producer's loop, two to five minutes).
