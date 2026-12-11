# `tree`

- KIND OF TASK: data that is a tree, read from the input.
- WHAT IT DOES: `tree 'a (b c) d'` writes the items of a small bracket language, a word a line, each after a space for each bracket it stands in. The text is read into a tree of blocks in a region of the file's data by a function that calls itself twice — for a list's items and for the items after it — and the tree is shown by one that calls itself for a list and goes round for the rest. A word is one byte long. With a text of sixteen bytes or more it exits with 75 before anything is done: a block for each byte would not fit the region.
- WHAT A CLIENT WROTE: the meaning (`tree_src.shard`, 87 lines); its code in the intermediate
  language (`tree_ir.shard`, 152 lines); the claim (`tree_claim.shard`, 472 lines: 10 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`tree_build.shard`, 120 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- HOW THE MEANING IS WRITTEN: the reader tests the text's first byte (`hd`, `tl` of
  `../../lib/text.shard`) and does not match on the text, and it counts a FUEL down, as its
  code does. That is the form `../../lib/scan.shard`'s lemmas are stated for — a library's
  choice, not a rule of the compile system: a reader written another way brings lemmas of
  its own.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`, `../../lib/sx.shard`, `../../lib/text.shard`, `../../lib/tree.shard`, `../../lib/grow.shard`, `../../lib/scan.shard`.
- CHECKED BY: `../../test/claim_build.sh tree` (the gate, native only) and `../../claim_check.sh tree`
  (a producer's loop, about seven minutes).
