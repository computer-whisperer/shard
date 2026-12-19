# own

Seven functions that WRITE IN PLACE, with no file: the standing evidence for memory said as
pieces that lie apart (`../../lib/own.shard`; `docs/LAW.md` §6 rulings 46 and 47; `../../README.md`,
"Memory a program overwrites").

| file | what it is | by |
|---|---|---|
| `own_src.shard` | the one function of a meaning a tie names: a list put onto another, the last first (`own_onto`) | hand |
| `own_ir.shard` | the code: 0 a cell's word made one more; 1 a block's two words set; 2 `alloc` — the first free block of a pool, or a fresh one at its mark; 3 `free` — a block given back; 4 a cell made, a caller of `alloc`; 5 a chain of cells given back, a loop; 6 the builder, a loop that calls `alloc` for each argument and links the cell in | hand |
| `own_claim.shard` | the seven ties, each `auto walk`: what the range [lo, hi) holds as pieces AND ANY REST `R`, and what the function leaves of it | hand |
| `own_build.shard` | the build program: its kit hands the walk the library's names (`../../lib/own_kit.shard` `own_pieces`), its rules of a call and of a tail call, and its lemmas | hand |

No proof of a tie is written. The library is by hand, once: `own.shard` (43 theorems),
`own_at.shard` (14), `blocks.shard` (31). The program on it is `../thrice`.

Run: `v3/compile/test/claim_build.sh own` (the seven ties filled and accepted by K where the
build runs; a quarter of a minute after the build).
