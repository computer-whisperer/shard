# Working in shard

shard is not built like the systems your habits come from. Most mistakes made here were a
C, Rust or Lean habit applied where shard has a rule against it, by an agent that had read
its own notes and not the project's law. This file says what to read and which habits to
distrust. It states no rule of its own: each line points at one in `docs/LAW.md`.

## Read before you design

At the start of a session AND after every compaction, before any proposal or design step.
A summary or a memory note that names a ruling by its number is a pointer to it, not the
ruling.

| when | read |
|---|---|
| always | `docs/SHAPE.md`, then `docs/LAW.md` whole: it is short on purpose, and §6 holds the owner's rulings in their words |
| the compile system (`v3/compile`, `v3/models/x86`, `v3/os`) | `docs/COMPILE.md`; `v3/compile/README.md`, "The compile system and its libraries" and "Not here". `docs/LIBRARIES.md`, `docs/FRONT.md` and `docs/MEMORY.md` are proposals the owner has not agreed to; each ends with the owner's words that opened it |
| a program that makes, reads, proves or searches shard: a build step, a generator, a prover | `docs/META.md` §1 to §5 and §8; the view's calls, `v3/meta/mod.req.shard`; how it is done, `v3/compile/walk.shard`, `v3/compile/stop_walk.shard`, `v3/examples/prover/` |
| the toolchain (`v3/kernel`, `v3/ast`, `v3/meta`) | `docs/KERNEL.md`, `docs/CHECKS.md` |
| the library (`v3/std`), or anything that cites Lean's `Init` | `docs/LAW.md` §1, "The library owns what runs", and §6 rulings 58, 61, 64 and 66; `v3/std/README.md` |
| writing shard | `docs/AUTHORING.md`; `docs/LANGUAGE.md` for reference; `docs/LEAN.md` if Lean is what you know |
| before proposing anything | the area's section of `docs/DECISIONS.md` (what was turned down, and why) and `docs/OPEN.md` |

## Habits to distrust

1. **"Generate the definitions, then write code against them."** Dependency goes one way: a
   source file states everything that is claimed, and nothing an author writes names what a
   tool made (rulings 21 and 44; `COMPILE.md` §5, "What a tool writes"). Tool-made shard
   has three places and no fourth: an answer to a blank the source states (`auto`, `hole`),
   kept in the sidecar or beside a claim, and replayed (rules 14 and 16, rulings 30 and 62); a
   span a build makes whole in its own session, which no author's text names; a name from a
   source form of fixed shape, as a `fn`'s equations and a `derive`'s functions are. Before
   a build makes a definition, ask who names it.
2. **"Emit source text and parse it back."** A program that acts on shard imports the
   toolchain's view and passes its values: source trees to state, checked terms to reason
   on. Text is for files and for people. No file or text hop between two parts of one run
   (ruling 31; `META.md` §3).
3. **"Add a macro, a notation, a type class."** The surface is fixed, and instances come
   from a fixed table: an interface with laws is a structure passed explicitly (rule 17;
   `SHAPE.md` §5).
4. **"Let the build find the proof."** A build never searches. A proof in source is a
   certificate; what a tool finds is stored and replayed, or made again by a project's own
   build program (rule 14, ruling 62). `sorry` admits nothing (rule 15).
5. **"One compiler driver with a configuration file."** A project owns its build; the
   compile system is libraries its build program calls (ruling 32). Whose word a verdict
   is, is the project's choice (ruling 35).
6. **"Pick the memory layout and the allocator in the compiler."** How a value stands in
   memory and how memory is allotted are libraries. The statement of a tie, the
   intermediate language, the pass and the build's steps name none (ruling 37); the same
   holds for the form a meaning is written in and for how memory that code
   overwrites is described (ruling 47).
7. **"Box every value; add a runtime."** The bar is no regrets against C or Rust: no
   runtime and no evaluator in what runs, and no one layout for every value (rulings 19
   and 36).
8. **"Look inside the module to prove the caller."** A consumer knows a module by its view
   alone, and a caller's proof rests on what the callee publishes and on nothing below it
   (rule 18, rulings 2, 22 and 41). If the view lacks something, extend the view.
9. **"Model the operating system as a record the program reads."** The kernel stands behind
   an opaque view at the level of system calls; a platform function is a library over it;
   a program's meaning is never a function on a concrete World (rule 10, ruling 42). The
   seven host calls and the axioms about them are the older path, and nothing new is built
   on them (ruling 70).
10. **"Trust the tool; it is well tested."** Only K judges. The reader, the elaborator, the
    proof steps, the automation and every generator may be wrong, and nothing they make
    counts until K accepts it (rules 1 and 12). K holds Lean's kernel rules and nothing
    else, and the axioms are Lean's three (rules 1 and 2).
11. **"Ship the binary; the last proof is nearly done."** An executable is written only of
    a theorem that rests on no assumption (ruling 40).
12. **"Design it now; a consumer will come."** No design without a consumer. Delete the old
    before building the new. Where an automatic step could later change what is found, the
    choice is written down and only verified (`LAW.md` §5).
13. **"Keep the history in the document."** Documents describe the present; history is the
    commit log (`LAW.md` §5).
14. **"Cite Lean's function and give it a program."** The standard library owns the
    definitions the system runs, in modules behind views, each proven Lean's in a file no
    program loads; Lean's `Init` is the reference, not the library. A view is a module's
    spec: what it states is what its consumers are held to, and the rest may change freely
    (`LAW.md` §1 and rule 18; rulings 58, 61 and 64).
15. **"The owner said it, so it is law."** A thought offered in a discussion is not a
    ruling. `LAW.md` §6 gets an entry when the owner decides, and stays short (`LAW.md` §5).

## Proposals and decisions

- A proposal or a design page carries a section **Law touched**: the rules and rulings it
  rests on and any it reopens, by number, read that day. A page without it was written
  without the law open.
- The owner decides the law, the trust base, and every choice no test would catch. Such a
  choice is put to them in plain language with its options and a recommendation, and a
  ruling is recorded in `LAW.md` §6 in their words. One given as bare assent is a
  checkpoint; one given with reasons stands until the owner reopens it (`LAW.md` §5).
- A departure of your own from what was agreed is the first line of a report, not a detail
  of it.

## Practice

- After editing a `.shard` file under `v3/`: `v3/fmt.sh --fix FILE`, then the tests that
  cover it. Build and gate commands are in `README.md`.
- No tool edits a source file an author wrote, and a generated file is never patched by
  hand (rule 16; `LAW.md` §5).
