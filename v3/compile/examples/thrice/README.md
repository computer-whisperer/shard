# `thrice`

- KIND OF TASK: memory given back and used again (a pool).
- WHAT IT DOES: writes the arguments the last first, three times over: once by a chain a region allots, twice by a chain of cells a pool allots, each cell given back as the chain is followed and used again.
- WHAT A CLIENT WROTE: the meaning (`thrice_src.shard`, 47 lines); its code in the intermediate
  language (`thrice_ir.shard`, 147 lines); the claim (`thrice_claim.shard`, 577 lines: 14 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`thrice_build.shard`, 145 lines).
- PROOF WRITTEN: none for the code; one lemma of the meaning by hand (`thrice_len.shard`, 29 lines). The build makes every proof and K checks each; the executable is written after K accepted that the theorem's file is the bytes written.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/fill.shard`, `../../lib/len.shard`, `../../lib/pool.shard`, `../../lib/region.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh thrice` (the gate, native only) and `../../claim_check.sh thrice`
  (a producer's loop, a minute or two).
