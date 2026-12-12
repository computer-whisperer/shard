# `fills`

- KIND OF TASK: a list made in a buffer the caller gives.
- WHAT IT DOES: five functions that make a list of bytes from a string in a buffer their caller gives (its digits; an underscore for each dash; the string and a line's end) and write it in one write — functions, with no program and no file.
- WHAT A CLIENT WROTE: the meaning (`fills_src.shard`, 38 lines); its code in the intermediate
  language (`fills_ir.shard`, 71 lines); the claim (`fills_claim.shard`, 155 lines: 5 statements —
  the tie of each function's code — each proof `auto walk`); and
  the build program with its kit of lemma names (`fills_build.shard`, 68 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; all five proven at its first turn.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh fills` (the gate, native only) and `../../claim_check.sh fills`
  (a producer's loop, two to five minutes).
