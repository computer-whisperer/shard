# `tally`

- KIND OF TASK: a loop that counts.
- WHAT IT DOES: writes a star for each argument, then a line's end: a loop that counts a number down.
- WHAT A CLIENT WROTE: the meaning (`tally_src.shard`, 27 lines); its code in the intermediate
  language (`tally_ir.shard`, 33 lines); the claim (`tally_claim.shard`, 94 lines: 3 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`tally_build.shard`, 42 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND. The meaning's function counts under a measure; the one-line proof that the measure falls stands beside it in the meaning.
- LIBRARIES: `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh tally` (the gate, native only) and `../../claim_check.sh tally`
  (a producer's loop, two to five minutes).
