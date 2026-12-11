# `mirror`

- KIND OF TASK: a function that calls itself and goes on.
- WHAT IT DOES: writes each argument's line, then the rest there and back, then that line again (of `a b c`: a b c c b a): a function that calls itself and goes on.
- WHAT A CLIENT WROTE: the meaning (`mirror_src.shard`, 38 lines); its code in the intermediate
  language (`mirror_ir.shard`, 66 lines); the claim (`mirror_claim.shard`, 150 lines: 5 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`mirror_build.shard`, 61 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; HELD OUT; proven at the first run with no proof written.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh mirror` (the gate, native only) and `../../claim_check.sh mirror`
  (a producer's loop, two to five minutes).
