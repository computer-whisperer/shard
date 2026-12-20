# ownf

Five functions, with no file, whose code may END EARLY IN A FAILURE IT DECLARES
(`docs/COMPILE.md` §2, "failures"), each tied with no proof written. No file is made.

- `ownf_ir.shard` — the code. 0: the pool's `alloc`, CHECKED: it is handed the last address a
  block may begin at, and where the mark is above it the process exits with the status 75
  (the kernel's call, an outside function). 1: a cell made, its caller. 2: a line's end
  written by the platform's `write_all`. 3: a line's end written, a cell made, two more
  written. 4: the builder, a loop that makes a cell for each string of a list.
- `ownf_claim.shard` — the ties. Those of 0, 1, 3 and 4 are stated in the tie that may fail
  (`../../tie_f.shard` `fn_ties_fin … 75`), with NO hypothesis of room: the code answers what
  the pool's `alloc` does (`../../lib/blocks.shard`), or the process has exited with 75 from a
  World that had written a beginning of what the meaning writes. The builder's is by
  induction on the list, as it is where room is a hypothesis. The tie of 2 is the older
  one: it cannot fail.
- `ownf_build.shard` — the build program: `own`'s kit with the rules of the tie that may fail
  (`walk.shard` `tie_rules_fail`), the library's rules of a call of a function tied so
  (`../../lib/own_f.shard`), the room read off the code's own test (`room_tested`) and the
  growth of the platform's `write_all` (`v3/os/grows.shard`).

Run: `v3/compile/test/claim_build.sh ownf` (the five ties filled and accepted by K where the
build runs).

A program tied so, with its file, is `../scratch` (`../../x86/file_or.shard`). Not here: a
meaning's own functions in the World of such a tie — the growth of each would be a fact its
build makes, as it makes the facts of a stop.
