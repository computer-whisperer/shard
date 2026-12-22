# scratch

A program that ASKS THE PLATFORM FOR MEMORY, uses it and gives it back, proven to its file
with no proof written (`docs/LAW.md` §6 rulings 48 to 50 and 53; `../../README.md`, "Code
that may end early, and memory from the kernel"). Its meaning never asks for memory:
`scratch` is a function on a World that writes nothing and whose status is 42. What its
file's theorem says beside that is what a kernel may do to a request: the process ends with
42; or with the declared status 75, where the kernel has no memory or does not take it back;
or ended by the kernel.

| file | what it is | by |
|---|---|---|
| `scratch_src.shard` | the meaning: `(scratch w)` is the status 42 and the World given | hand |
| `scratch_ir.shard` | the code. 0: a word doubled by way of a page of the platform's — `get` of 4096 bytes (the memory module, `../../plat/mem_ir.shard`), the word stored there and loaded again, `put`, the word added to itself; where `get` answers 0 or `put` does not answer 0, `exit` with 75. 1: its caller, which reads a word of its own before the call and after it. 2: the entry, 21 doubled | hand |
| `scratch_claim.shard` | the three ties and the file's theorem, each `auto walk`. A tie says the code answers its word, leaves the ranges mapped as it was entered with and the memory as it was ON ALL THAT WAS MAPPED (`../../map.shard` `kept_on`) — or the process stopped on the way. What it knows of the memory module is two hypotheses, `(gets_at wx 1)` and `(puts_at wx 2)` (`../../plat/ma.shard`), each at every ranges | hand |
| `scratch_build.shard` | the build program: the rules of a tie that may end early, the rules of a call of the memory module taken by what it answered (`../../plat/ma.shard` `fat_get_by`, `fat_put_by`), the lemmas of a granted range and of memory kept on all that was mapped, the module's links for the file; the session that links checks the kernel's view and the module's | hand |

What it shows:

- 0's tie is entered at the ranges `rs` and must leave them: after the `get` its statements
  run at one range more — the module says which: a new range of 4096 bytes at the address
  answered, zeros in it, clear of all that was mapped —, and are tied by a tie whose
  relation is of the ranges too (`../../tie_g.shard`). Nothing of the module's code is
  known to it: the tie is proven from what the module publishes. The page it wrote is no
  longer mapped when it returns, and what it leaves of memory is `kept_on rs`: the memory
  given on every address `rs` holds.
- 1's tie is proven from 0's tie alone. What it read before the call it has after it: the
  word stands in a range it was handed, and `kept_on` carries it (`../../lib/own_map.shard`
  `own_kept`). A callee that came to use memory of the platform's changed nothing its
  caller says — but that it may end early, which is in the caller's tie as it is in the
  callee's.
- The file: the system call's code, the memory module, the program. On the processor it
  exits with 42; under a limit on its address space that leaves the kernel no page to
  grant, with 75. On the model, a kernel's answers to requests for memory are an input of a
  run beside its answers to the other calls (`../../../models/x86/run_main.shard`: after a
  `:`).

Run: `v3/compile/test/claim_build.sh scratch` (the build, the four questions and the fact of
the meaning filled and accepted by K, the link over the kernel's view and the memory
module's, the file written at 1141 bytes, the model's run on thirteen kernels, and the
processor's runs).

Not here: memory asked for and KEPT past a function's return; a size the program computed;
the granted page handed to a callee; a meaning of the program's own in the World of a tie
that may end early.
