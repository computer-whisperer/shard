# `under`

- KIND OF TASK: a list made in a buffer the caller gives.
- WHAT IT DOES: writes each argument with an underscore for each dash, the line made whole in a buffer and written in one write where the argument is shorter than 64 characters: the buffer's room is shown by a test of a length.
- WHAT A CLIENT WROTE: the meaning (`under_src.shard`, 50 lines); its code in the intermediate
  language (`under_ir.shard`, 91 lines); the claim (`under_claim.shard`, 222 lines: 7 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`under_build.shard`, 90 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh under` (the gate, native only) and `../../claim_check.sh under`
  (a producer's loop, two to five minutes).
