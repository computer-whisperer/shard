# `tell`

- KIND OF TASK: a call of a function of another module, across its view; a program and a
  library, each built on its own and linked into one file.
- WHAT IT DOES: what `say` does — each argument after its name on a line of its own. Its
  meaning is `say`'s (`../say/say_src.shard`); its code has no loop for a string's length: it
  calls the string-length library's function, its second outside function.
- THE LIBRARY (`strlen/`, a directory behind a view; `strlen_ir.shard`; `strlen_build.shard`):
  the view (`strlen/mod.req.shard`) states what a caller is given — `count_at`, with the fact
  a call is tied by, `count_at_use`; neither names the library's code —, the law of its code,
  `count_tied`, and what its code linked is, `count_linked`. The implementation
  (`strlen/strlen.shard`) is one form: the law's proof left `auto`. The code is public as
  data, beside the directory (`strlen_ir.shard`): a build that links it compiles it. The
  library's build program checks the directory against the view and the walk finds the law's
  proof (`../../lib_build.shard`).
- WHAT A CLIENT OF THE LIBRARY WROTE: its code (`tell_ir.shard`, three functions); the claim
  (`tell_claim.shard`: 4 statements — a tie a function, each with ONE hypothesis about the
  library, `(hlen (count_at wx 1 rs))`, then the theorem of the linked file — each proof
  `auto walk`); and the build program with its kit (`tell_build.shard`: `say`'s kit with
  `count_at_use`, two rules for a call of an outside function, and for the file's step
  `count_linked`). No file of the client's names the library's code.
- PROOF WRITTEN: none, by the client or by the library. Each build makes its proofs and K
  checks each. In the client's own build the file's theorem rests on parameters — the
  library's law, beside the kernel's view and the platform module's law —: it says what the
  file does IF the laws hold, and that build writes no file (asked for one, it exits 1).
- THE FILE: written by `tell_link.shard`, the session that holds the program and checks
  three views' directories — the kernel's (`v3/os/world`), the platform module's
  (`../../plat/io`) and the library's — (`../../lib_build.shard` `link_build`), after the link
  in the logic left the file's theorem on NO parameter. 1288 bytes: the system call's code,
  the platform's module, the library's module, the program's (`../../x86/file.shard`).
- WRITTEN BY HAND.
- LIBRARIES: `strlen/` (this example's own), `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/seam_link.sh` (the gate, native only; `../../test/claim_build.sh
  tell` runs it): the library's build; a wrong library's build failing; the program's build
  alone, refused a file; the link, which writes it; `say`'s cases on the model and the
  processor; and the program linked with the wrong library, which gets no file.
- NOT SHOWN: more than one library in a file; a library that calls another; a library's
  function that writes memory or the World, or that calls itself and goes on; a value of the
  library's whose representation the view hides (`docs/LIBRARIES.md` §5).
