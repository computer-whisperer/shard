# scratch

A program that ASKS THE KERNEL FOR MEMORY, uses it and gives it back, proven to its file with
no proof written (`docs/LAW.md` §6 rulings 48 to 50; `../../README.md`, "Memory from the
kernel"). Its meaning never asks for memory: `scratch` is a function on a World that writes
nothing and whose status is 42. What its file's theorem says beside that is what a kernel may
do to a request: the process ends with 42; or with the declared status 75, where the kernel
has no memory or fails the return of it; or ended by the kernel.

| file | what it is | by |
|---|---|---|
| `scratch_src.shard` | the meaning: `(scratch w)` is the status 42 and the World given | hand |
| `scratch_ir.shard` | the code. 0: a word doubled by way of a page of the kernel's — `mmap` of 4096 bytes, the word stored there and loaded again, `munmap`, the word added to itself; an error's word from either call is an `exit` with 75. 1: a caller of 0 that reads a word of its own before the call and after it. 2: the entry, 0 called on 21 | hand |
| `scratch_claim.shard` | the three ties and the file's theorem, each `auto walk`. A tie says the code answers its word, leaves the ranges mapped as it was entered with and the memory as it was ON ALL THAT WAS MAPPED (`../../map.shard` `kept_on`) — or the process has stopped on the way (`../../tie_f.shard`). The kernel's call is the code's outside function at EVERY ranges (`hx`): the code calls it at more than one. The file's theorem is in the form of a program that may end early (`../../x86/file_or.shard` `file_ends_plain_or … 75`) | hand |
| `scratch_build.shard` | the build program: the rules of a tie that may end early, the rules of a request for memory and of a return of it (`../../map.shard`), the lemmas of a granted range and of memory kept on all that was mapped, and the meaning | hand |

What it shows:

- 0's tie is entered at the ranges `rs` and must leave them: after the `mmap` its statements
  run at one range more, and are tied by a tie whose relation is of the ranges too
  (`../../tie_g.shard`). The page it wrote is no longer mapped when it returns, and what it
  leaves of memory is `kept_on rs`: the memory given on every address `rs` holds.
- 1's tie is proven from 0's tie alone. What it read before the call it has after it: the
  word stands in a range it was handed, and `kept_on` carries it (`../../lib/own_map.shard`
  `own_kept`). A callee that came to use memory of the kernel's changed nothing its caller
  says — but that it may end early, which is in the caller's tie as it is in the callee's.
- The file: the system call's code and the program, no module between. On the processor it
  exits with 42; under a limit on its address space that leaves the kernel no page to grant,
  with 75. On the model, a kernel's answers to requests for memory are an input of a run
  beside its answers to the other calls (`../../../models/x86/run_main.shard`: after a `:`).

Run: `v3/compile/test/claim_build.sh scratch` (the build, the four questions and the fact of
the meaning filled and accepted by K, the link, the file written at 701 bytes, the model's
run on thirteen kernels, and the processor's runs).

Not here: memory asked for and KEPT — an allocator over the kernel's ranges, whose caller is
entered at other ranges than it leaves —; a size the program computed; the granted page
handed to a callee; a meaning of the program's own in the World of a tie that may end early.
