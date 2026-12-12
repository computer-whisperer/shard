# `nest`

- KIND OF TASK: a function that calls itself and goes on.
- WHAT IT DOES: writes the arguments the last first by a recursion that is not a loop: what is still to be written is kept on the stack. With a thousand arguments or more it exits with 75: its file's theorem is stated within a depth, which the entry checks once.
- WHAT A CLIENT WROTE: the meaning (`nest_src.shard`, 36 lines); its code in the intermediate
  language (`nest_ir.shard`, 63 lines); the claim (`nest_claim.shard`, 147 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`nest_build.shard`, 61 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh nest` (the gate, native only) and `../../claim_check.sh nest`
  (a producer's loop, two to five minutes).
