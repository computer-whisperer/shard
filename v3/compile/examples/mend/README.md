# `mend`

- KIND OF TASK: data that is a tree, read from the input — a producer's program, held out.
- WHAT IT DOES: `mend 'a [b, c] d'` writes `a[bc]d` and a line's end: the items of a small bracket language written back on one line, mended. What parts two items — a space, a comma — is dropped; a list left open is closed (`mend '[a [b'` writes `[a[b]]`); nothing is written of what follows a `]` that closes no list (`mend 'a] b'` writes `a`). The text is read into a tree of blocks in a region of the file's data, and the tree is written by a function that writes a `[`, calls itself for the list's items, writes a `]` and goes round for the items after. A word is one byte long. With a text of twelve bytes or more it exits with 75 before anything is done: a block for each byte would not fit the region.
- WHAT A CLIENT WROTE: the meaning (`mend_src.shard`, 88 lines); its code in the intermediate
  language (`mend_ir.shard`, 146 lines); the claim (`mend_claim.shard`, 474 lines: 9 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`mend_build.shard`, 119 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY: the meaning by hand; the code, the claim and the build program by ONE SESSION OF
  A SMALL MODEL handed the meaning, the brief (`../../PRODUCER.md`, "A tree read from a text
  and built in a region"), the check, and the bound — twelve bytes — with "the smallest
  region". It had seen no run of this meaning. The check passed at its third run: the first
  met a name of the meaning that a `use` line of the claim also brings (`wr`, written with
  its module since), the second a count of the data's words ten short.
- HOW IT DIFFERS FROM `tree`, the example it was written after: other brackets; two bytes
  passed over, so one more test in the reader; a walker that writes before and after its
  call that nests and takes no depth; a write after the walk; three data words; a region of
  47 words for a bound of twelve.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`, `../../lib/sx.shard`, `../../lib/text.shard`, `../../lib/tree.shard`, `../../lib/grow.shard`, `../../lib/scan.shard`. No lemma was added for it.
- CHECKED BY: `../../test/claim_build.sh mend` (the gate, native only) and `../../claim_check.sh mend`
  (a producer's loop, about seven minutes).
