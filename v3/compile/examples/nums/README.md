# `nums`

- KIND OF TASK: a list made in a buffer the caller gives.
- WHAT IT DOES: writes the digits of each argument on a line, the line made in a buffer where the argument is shorter than 24 characters.
- WHAT A CLIENT WROTE: the meaning (`nums_src.shard`, 47 lines); its code in the intermediate
  language (`nums_ir.shard`, 74 lines); the claim (`nums_claim.shard`, 194 lines: 6 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`nums_build.shard`, 83 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven to its file with no lemma added.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh nums` (the gate, native only) and `../../claim_check.sh nums`
  (a producer's loop, two to five minutes).
