# `thrice`

- KIND OF TASK: memory given back and used again (a pool), its ties stated for any rest of the memory the pool stands in.
- WHAT IT DOES: writes the arguments the last first, three times over: once by a chain a region allots, twice by a chain of cells a pool allots, each cell given back as the chain is followed and used again.
- WHAT A CLIENT WROTE: the meaning (`thrice_src.shard`, 47 lines); its code in the intermediate
  language (`thrice_ir.shard`, 147 lines); the claim (`thrice_claim.shard`, 578 lines: 14 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`thrice_build.shard`, 120 lines).
- PROOF WRITTEN: none for the code; one lemma of the meaning by hand (`thrice_len.shard`, 29 lines). The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/len.shard`, `../../lib/region.shard`, `../../lib/rep.shard`, and for the pool `../../lib/own.shard`, `../../lib/own_at.shard`, `../../lib/blocks.shard`, `../../lib/blocks_reg.shard` (memory said as pieces that lie apart), with their names for a kit, `../../lib/own_kit.shard`.
- CHECKED BY: `../../test/claim_build.sh thrice` (the gate, native only) and `../../claim_check.sh thrice`
  (a producer's loop, two to five minutes).
