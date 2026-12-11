# `up`

- KIND OF TASK: code that stores what it computed.
- WHAT IT DOES: writes each argument with every character replaced by the one after it (`up HAL` writes IBM), one character a write: its code stores the word it computed and writes it from there.
- WHAT A CLIENT WROTE: the meaning (`up_src.shard`, 43 lines); its code in the intermediate
  language (`up_ir.shard`, 59 lines); the claim (`up_claim.shard`, 177 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`up_build.shard`, 70 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh up` (the gate, native only) and `../../claim_check.sh up`
  (a producer's loop, two to five minutes).
