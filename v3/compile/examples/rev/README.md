# `rev`

- KIND OF TASK: a value of linked parts, built in a region.
- WHAT IT DOES: writes the arguments the last first: its code builds a chain of cells in a region and then follows it. With sixteen arguments or more — more cells than the region has room for — it exits with the status 75 and writes nothing, which its file's theorem says.
- WHAT A CLIENT WROTE: the meaning (`rev_src.shard`, 42 lines); its code in the intermediate
  language (`rev_ir.shard`, 87 lines); the claim (`rev_claim.shard`, 303 lines: 8 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`rev_build.shard`, 96 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/len.shard`, `../../lib/region.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh rev` (the gate, native only) and `../../claim_check.sh rev`
  (a producer's loop, two to five minutes).
