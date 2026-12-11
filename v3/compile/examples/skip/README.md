# `skip`

- KIND OF TASK: a test on the data.
- WHAT IT DOES: writes each argument on a line, but nothing of one that begins with a dash: a test on a byte of the data.
- WHAT A CLIENT WROTE: the meaning (`skip_src.shard`, 32 lines); its code in the intermediate
  language (`skip_ir.shard`, 67 lines); the claim (`skip_claim.shard`, 177 lines: 7 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`skip_build.shard`, 56 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh skip` (the gate, native only) and `../../claim_check.sh skip`
  (a producer's loop, two to five minutes).
