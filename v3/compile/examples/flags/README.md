# `flags`

- KIND OF TASK: a test on the data.
- WHAT IT DOES: writes, of each argument that begins with a dash, what follows the dash: a test, then the rest of the string.
- WHAT A CLIENT WROTE: the meaning (`flags_src.shard`, 31 lines); its code in the intermediate
  language (`flags_ir.shard`, 71 lines); the claim (`flags_claim.shard`, 177 lines: 7 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`flags_build.shard`, 56 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the executable is written after K accepted that the theorem's file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven to its file at the second turn.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh flags` (the gate, native only) and `../../claim_check.sh flags`
  (a producer's loop, a minute or two).
