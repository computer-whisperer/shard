# hop

A LOOP WHOSE MAPPED RANGES CHANGE FROM ROUND TO ROUND, tied by induction with no proof
written (`docs/LAW.md` §6 rulings 49 and 53; `../../README.md`, "Code that may end early, and
memory from the kernel"). One function, no file: it holds a page of the platform's and, n
times, asks for a new one and gives the one it held back; it returns the page it ends with.
It is entered at one set of ranges and returns at another.

| file | what it is | by |
|---|---|---|
| `hop_src.shard` | the meaning: `(idle n w)`, a count taken down to zero on a World it leaves as it is — of the pages there is nothing in a meaning —, with the lemma that a World it is run on grows from whatever that one grows from | hand |
| `hop_ir.shard` | the code: where the count is 0, the page; else `get` of 4096 bytes (`../../plat/mem_ir.shard`) — none: `exit` with 75 —, `put` of the page held — not done: `exit` with 75 —, and itself with the count less one and the new page | hand |
| `hop_rel.shard` | what it leaves, as a relation of the word, the memory and the ranges it returns at (`hopped`): SOME range that may be granted beside the ranges `R0`, its address the word answered, standing before `R0`, and the memory as it was on all that `R0` holds; with the relation's two lemmas | hand |
| `hop_claim.shard` | the tie, `(auto walk (count n))`: entered holding a range that may be granted beside `R0`, with any count, the code returns as `hopped` says at the World `(idle n w0)` — or the process stopped on the way | hand |
| `hop_build.shard` | the build program: the rules of a tie that may end early, the rules of a call of the memory module taken by what it answered, the lemmas of a range taken beside another and of the older given back (`../../plat/ma.shard`) | hand |

What it shows:

- THE HYPOTHESIS OF A ROUND IS OF THE RANGE HELD AND THE REST: the range may be granted beside
  `R0`, and the function is entered at that range and then `R0`. After `get` the ranges are
  the new range, the held one, `R0`; the new one may be granted beside the other two, so it
  may beside `R0` alone (`grantable_under`); `put` of the held one — the SECOND of the
  ranges — leaves the new one and `R0` (`seg_out_second`): the hypothesis of the next
  round, at the count less one.
- THE CALL OF ITSELF is a tail call of a function tied by a relation of the ranges
  (`../../tie_f.shard` `fat_tail_g`): what the next round leaves of the memory it was
  entered with gives what this one leaves of its own (`hopped_gives`, the memory kept
  through the zeros of the new page).
- THE MEANING'S TEST of the count is settled in the World of a tie whose answer is a
  relation: the walk reads a tie's tests off its World whatever its head.

Run: `v3/compile/test/claim_build.sh hop` (the build, the tie and the fact of the meaning
filled and accepted by K, the link over the kernel's view and the memory module's).

Not here: a word carried from the page held to the new one; a round that reads or writes; a
file.
