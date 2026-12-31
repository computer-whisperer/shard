# Compiled libraries: what a module hands a program that depends on it

**Status: a proposal, 2026-12-06. Not ratified.** Its first test (§8, A) was built
2026-12-10 and passed: `v3/compile/examples/tell/`, with `ext_at.shard`, `x86/file.shard`
and `lib_build.shard` (`v3/compile/README.md`, "A library behind a view"); what that test
chose is in `DECISIONS.md` as the builder's, and it ratifies nothing here. One thing the
owner has ruled since, on that test's report: an executable is written only where K holds
its theorem on no parameter (§4.6, §9); and a low form is a module's own, what crosses a seam
being stated against the meaning under a representation (`LAW.md` §6, 41; §9). The owner asked
for it as "a theoretical 'how we think this should work' article -- not ratified yet, but
something to pin the idea and ground future discussion." §2 is what the tree holds, read from
the files. §4 is the proposal, the agent's. §5 is what the proposal does not answer. Where a
claim is a conjecture it says so and names the test that would refute it (§8). The owner's
words that opened it are in §9.

## 1. In one page

**The question.** A library has an interface, its view (`mod.req.shard`), and an
implementation the view hides. A program that depends on it needs the library's machine code
in its own file, with a proof, and cannot be asked to write or prove that code. The library
must contribute it — before the program's build has decided where any code stands.

**The answer proposed.**

1. One thing is fixed between a library and whatever links it: the statement a piece of code
   must meet at a function's entry (`COMPILE.md` §5, "One statement at the seam"; ruling 20).
   It exists and is built. No format of bytes is fixed: no sections, no symbols, no relocation
   records.
2. A library hands a build an **object** (§4.1): a function from "where this code is to stand
   and where the functions it calls stand" to the code, with a theorem that, wherever it is
   put, the code meets the seam's statement. A theorem that holds for every address is what a
   relocation record is elsewhere.
3. An object is made in one of three ways (§4.2), and a consumer cannot tell which: from
   intermediate code by the pass, whose theorem already has this form; from instructions
   written by hand and proven for every address; or by a function of the library that runs
   inside the dependent's build — the library's **build interface**, for code that must be
   made for the dependent's own types.
4. One link step, proven once, takes a start-up and a list of objects to a file and its
   theorem (§4.3). Where code stands, and which code is left out, is the root program's
   choice.
5. How a library *makes* an object is its own matter and needs no specification: what it
   returns is checked. What it *returns* is the one statement, for every library.

**Where this departs from the owner's framing** (§9): the owner set a loose build interface
for each library against an object file with a common structure, and said of the second that
it cannot be designed before there are examples. The proposal is that the common structure
needed is far smaller than an object file's and is already agreed; and that what cannot yet
be designed is elsewhere — what a view must say about a library's data and memory (§5).

**Who needs it.** Every program of `v3/compile/examples` that uses a library of `lib/`: such a
library holds definitions, lemmas and the code of a few operations, each program's module
holds the code that uses it, and its build ties all of that code itself (§2). And the first program
larger than those.

## 2. What the tree holds

Read from the files.

| | where | what it is |
|---|---|---|
| the seam's statement | `v3/compile/x86/seam.shard` `realizes`, `wrealizes` | the code of a table realizes an answer at an entry with a stack need of k words, over given data ranges |
| the pass | `x86/pass.shard` `compile xs p base` | from a module's intermediate code `p`, the entry and stack need of each function it calls from outside (`xs`) and an address (`base`): a listing, and each function's entry and need |
| the module's theorem | `x86/module.shard` `wmodule_realizes`, `wmodule_deep` | for EVERY table, base and `xs`: if the listing stands in the table at `base` and each outside function realizes its answer where `xs` says, each function of the module realizes its own |
| moving a proof | `x86/seam_laws.shard` `realizes_sub`, `realizes_part` | code that realizes an answer realizes any answer that says no more, and in any table that has its rows at their addresses |
| the link for one entered function | `x86/link.shard` `start_ends_top` | a file with a start-up and any lines after it, where the function the start-up calls realizes an answer, ends as the answer says |
| a file made by a build | `x86/file.shard` | that theorem for a program's module after a LIST of modules, each with its imports |
| a view, and the link in the logic | `LANGUAGE.md`, "Views" | a consumer is checked against the view; an implementation in its own fork; `--link` has K check the consumer once more with each parameter its implementation |

What follows from the table:

- **Compiled code can already be put anywhere, proof included.** The pass takes the address
  as an argument and its theorem holds for every address. Nothing about a compiled module is
  proven at an address.
- **Nobody proves machine code for a compiled function.** What a module's author proves, or
  its build makes — the intermediate code answers the meaning — names no address and no
  machine. The pass's theorem,
  proven once, is the rest.
- **Hand-written instructions are the exception**, and the tree has one piece: the system
  call's code, proven for any address a table has its rows at (`x86/sys.shard`). The six
  modules that stood behind views in the form before ruling 41, one of them with
  instructions written by hand, are retired (`LAW.md` §6, 51).
- **Most programs whose proofs a build makes are one module of their own**, and
  every file is linked with the platform's module (below). A build program proves the
  module's ties and its file. The tie's rules cover a call of a function
  of the same module (`tie_at.shard` `at_call`, `at_rec`), of `write_all` (`plat/wa.shard`
  `at_put2`) and of any outside function tied at a World (`ext_at.shard` `at_ext`).
- **`tell` has a library of its own** (`examples/tell`, test A of §8): its string-length loop
  stands in a
  library behind a view, proven by the library's own build; the caller's ties close a call
  across the view by one rule (`ext_at.shard` `at_ext_pure`) with no proof written; one file
  has both, its theorem resting on the library's law in the caller's own build, and the link
  in the logic closes it. The session that links is the one that writes the file: the
  caller's build alone is refused one. The file is of a LIST of modules, and the link of as
  many views as the session names: §4.3 is built for compiled modules (§8).
- **A library of `lib/` is not compiled on its own.** `v3/compile/lib/` is definitions of how
  values stand in memory, lemmas, pieces of a kit, and the intermediate code of a few
  operations (`heap.shard` `heap_alloc`, `shape.shard` `blk_mk2` and `blk_mk3`, `recs.shard`
  `byte_push`). A program's module includes that code beside the code that uses the library —
  the loop that counts a string's bytes stands in most of them —, and each program's build
  ties all of it again.
- **Six libraries are compiled modules behind views**, each proven by its own build: the
  platform's three — `plat/io/`, `write_all` and `read_all`, its laws the two loops' ties,
  which every program's file has; `plat/mem/`, memory asked of the kernel; `plat/whole/`, the
  reader of a whole file —, `examples/tell/strlen/`, the formatter's lexer
  (`examples/lex/lexer/`, called by `lex` and by `flat`) and its parser
  (`examples/flat/parser/`). The session that links a program checks the directory of each it
  uses, with the kernel's view's.

So a library and its callers are each proven by a build, and a file of several modules is
made by a build.

## 3. Constraints

The owner's (§9):

1. A dependent sees a view; the implementation is hidden from its proofs.
2. The dependent cannot be the author or the prover of the library's machine code.
3. The library contributes before addresses are decided.
4. Where code stands, and optimisation across modules, belong to the root program's build.
5. A common structure should not be designed ahead of examples.

The agent's, from the tree:

6. **What a build computes with cannot, today, be behind a view.** K cannot compute through a
   function a view declares (`view_rfl`); the facts of a file — the pass answers this
   listing, it stands at these addresses — are closed by computation. So code as data stands
   public, in a plain file, and only laws about it are behind the view. That is a limit of how
   a file's facts are closed and not a principle: code is build material and no part of a
   module's spec (`COMPILE.md` §5), and how a dependent's build has the code of what a view
   hides is the first thing a module's build library has to solve.
7. **A library's proofs should be checked in the library's build.** A build program's run
   holds 4 to 38 GB (`OPEN.md` §1), and its checked build checks the implementations of the
   toolchain's two views first: about three minutes, half a minute where those checks are
   kept (`LANGUAGE.md`, "A kept check"). What a dependent's build proves again grows with
   everything below it.
8. **Code for the dependent's own types cannot be made ahead** at the bar of ruling 36: a
   sort of the dependent's records, a container of them. It is made in the dependent's build
   or it is boxed.
9. **A second machine.** What is stated on intermediate code holds for any target with a
   pass; what is stated on x86 instructions holds for x86.
10. **A library's interface says more than its functions' values**: how its data stands in
    memory, what its functions touch, how much memory and stack they need (rulings 24, 38).
    This is where the hiding is hard (§5), and it is not a matter of machine code.

## 4. The proposal

### 4.1 An object

An object is what a build is handed for a module, whatever made it. For a module whose
functions have the answers `ins` and which calls outside functions with the answers `outs`:

    place   the entry and stack need of each outside function, a base address
            -> the rows of code and data, and the entry and stack need of each function
    meets   for every table, every base and every placing of the outside functions:
            if the rows `place` gives stand in the table at the base,
            and each outside function realizes its answer in `outs` where it was placed,
            then each function realizes its answer in `ins` at the entry `place` gave

`meets` is the module's theorem (§2) with the pass taken out of its statement: `place` is
`compile xs p` there, and may be any function here. The answers are what the seam's
statement is stated with. As built for one compiled library (§8, A) a function's answer is
the outcome of its intermediate code's run (`ext_at.shard` `run_ext`), which the module's law
ties to the meaning under a representation (ruling 41): the library's intermediate code is
named in what the LINK uses of it and in nothing a caller's proof uses. So an object made
another way — written by hand, generated — needs an answer of its own, which is not built
(the system call has one written by hand, `sys.shard` `sys_ext`). In the six
earlier modules the answer is a low form's value where its evidence exists. A stack need is a
number, or a number a level of a run's depth, as the pass's theorem has it (ruling 38).

By constraint 6, `place` and what it computes with are, today, ordinary public definitions, and
`meets` is a law of the module's view: a dependent's file theorem rests on it as on any
parameter, and the link in the logic closes it.

Not in an object: a name table, a section, a relocation. A linker elsewhere needs them
because it patches bytes it cannot run and cannot question. This one calls `place` after it
has chosen the addresses, and holds a theorem for whatever it chose.

### 4.2 Three ways to make one

| made | from | `meets` comes from | when |
|---|---|---|---|
| **compiled** — the default | intermediate code and its ties | the pass's theorem, and a law of the seam that the code realizes its run's outcome (`x86/file.shard` `ext_realizes`); nothing new is proven on the machine | ahead, in the library's build |
| **written by hand** — ruling 36's compute kernel | instructions that run at any address | the author's proof on the machine's model, for every base | ahead |
| **generated** | a function of the library, run in the dependent's build with what the dependent chose: an element's type and how it stands in memory, a way to allot memory (ruling 37) | made in that run and checked there by K | at the dependent's build |

A compiled object is the same for a second target. Its intermediate code is build material,
public data today (constraint 6), so the root's build may read it (§4.5).

A generator is a library's **build interface**: the same kind of program as an example's
`NAME_build.shard`, offered to be called by a dependent's build program in place of being
run on its own. It carries the library's claims and its kit, and proves the ties of the
code it makes. It needs no specification and no trust: K checks what it returns, and the
verdict is the word of the build that ran it (ruling 35). This is ruling 32 — "'generate and
prove x' should be something done as a library contract" — taken from the compile system to
every library.

### 4.3 The link

Proven once: for a start-up and a list of objects, each placed after the one before and
given the entries of those before it that it calls, every function of every object realizes
its answer in the file's table; so the file ends as the entered function's answer says
(`start_ends_top`). A file's own facts are premises closed by computation in the build's
run, as `x86/file.shard`'s are for one module, and no file states its own.

An object is placed after what it calls, since their entries are arguments of `place`. Two
modules that call each other are one module; the link in the logic refuses such a pair
already (`link_cycle`). The root program chooses the order among what that leaves, and
leaves out what nothing calls.

### 4.4 What the author of a dependent program writes

- an import of the library's view. The program's meaning calls the library's functions as
  functions; the source names no memory;
- in the program's code, a call of an outside function for each library function called —
  by name: today an outside function is a number (`CExt 0`);
- in its build program, one request to each library for its objects, and one call of the
  link.

And does not write: any code of the library's, any lemma about what is inside it, any fact
of where code stands. A caller's tie is closed at such a call by one rule of a tie, from
the law the callee's view states: `ext_at.shard` `at_ext_pure` where the callee leaves the
memory and the World as they were (§8, test A), `ext_f.shard` `fat_ext_g` where it leaves
others.

### 4.5 Optimisation across modules

On intermediate code, before the pass; not on instructions. A call of a module whose
object is compiled may be replaced by the callee's body, by a theorem about intermediate
code proven once; the result is justified by that theorem and the callee's tie, a law of
its view. CONJECTURED, not built: no such theorem is in the tree.

Hiding, in shard, is about what a PROOF may rest on, and not about what a build may read.
A module can be closed to its callers' proofs and open to their build. An object written by
hand, or one whose library keeps its intermediate code to itself, is not opened: it is
called.

Not proposed: an optimiser over instructions already emitted from several modules. It is
the one thing here that would need a common structure at the machine's level. The owner's
earlier words stand against needing it: "modules being their own compilation units with
almost no inlining across modules" (ruling 20).

### 4.6 What is checked, and when

- A library's own proofs — its laws, the ties of its compiled code, a kernel's proof — are
  checked by the library's build. A dependent is checked against the view and rests on its
  laws as parameters (`params=`).
- What a generator makes is checked in the dependent's build.
- The link in the logic (`--link`) checks the dependent's theorems once more with every
  parameter its implementation. Of a theorem, whether a project runs it over its libraries
  or takes the word of each library's own build is the project's choice of level (ruling 35).
- Of an EXECUTABLE it is not a choice (the owner, 2026-12-10, §9): a file is written only of
  a theorem K holds on no parameter, so by a session that linked, after the link. A theorem
  on a library's law says what the file does IF the law holds of the library's code, and K
  accepts it whatever that code is. Built for one library (`v3/compile/lib_build.shard`
  `link_build`); the link's session runs the library's kept proofs again, K checking each, and
  the toolchain's link takes no kept check in their place (`link_kept`) — what spares that for
  a large library is not designed.

The check of a library's directory is kept. A load that is asked to (`--kept`) checks a
directory behind its view on its own, keeps the outcome, and a later load that reads the
same bytes uses it; a build that rests on a kept check counts as checked (`LANGUAGE.md`,
"A kept check"; `DECISIONS.md`: "if normal daily use of shard in a project involves running
the same heavy pass multiple times, then a cache of some kind seems necessary"). So a
library's own proofs, where they are text in its directory, are checked once and not by
each dependent. A directory with a proof inside a function's body has no record
(`OPEN.md` §3).

The proofs a library's BUILD PROGRAM found are text in its directory too: kept beside the
implementation (`DIR/DIR.kept.auto.shard`; `LAW.md` §6, 62) and run again, with nothing
searched, by the library's build and by a session that links it. OPEN: sparing that replay in
the session that links. `COMPILE.md` §8 has it open ("how results are stored and reused
between builds").

## 5. What this does not answer: what a view must come to say

The proposal settles how code and its proof travel. It does not settle what an interface
says, and for a library with data of its own that is the larger part. Each of these is open
in `COMPILE.md` §8 and wants examples before a design — here the owner's caution applies in
full.

- **A type across a seam.** What a view states of a function names how its arguments stand in
  memory (ruling 41). A dependent that holds a library's value holds an address. Two forms, by
  the type. Of a PUBLIC type, stated in full in the view, the layout is the dependent build's
  own choice, through a layout library; where two compiled modules pass a value of it the layout
  is PUBLISHED, as a struct is in a C header, the dependent reads a field with its own
  instruction, and a change of layout breaks it. This form is built (the lexer's tokens, the
  parser's tree). Of a PRIVATE type, opaque in the view, the representation is HIDDEN: the view
  states "a tree stands at this address" as a predicate no consumer can open, with laws, and the
  code that touches the value comes from the module's build library. This form is expected and
  not designed; its first consumer is the first compiled program on the standard library's
  `ByteArray` or `String`. Whether a view can hold a predicate as a parameter has not been
  tried.
- **What a function touches.** A view says what its function leaves alone, so a function deep in
  a chain that comes to write another buffer changes the view of every function above it that
  said that buffer was left. Through several libraries that is the growth ruling 22 was given to
  stop. Wanted:
  a view that says "this changes the library's own state, which a consumer cannot see into,
  and nothing else".
- **Needs reach the entry.** Memory is shown by one comparison at the entry (ruling 24) and
  so is a recursion's stack (ruling 38). Where a view states a need as something the root's
  entry computes from sizes it has, the need is part of the spec. A library that keeps its need
  to itself has two ways: the need the value of a hidden function the view declares, which the
  entry calls (not tried); or the module asks for its memory itself and may end with the
  declared status, as the reader of a whole file does (`plat/whole`).
- **One statement of an answer for any signature**, where there is one a shape.
- **A module's own constants and state.** A module has no place for constants (`COMPILE.md`
  §8); an object's rows may hold data, and what the statement says of it is not designed. A
  function that writes what no argument names is not tried.
- **Keeping proofs off code as data.** Code is build material, and today it is public
  (constraint 6), so nothing stops a dependent's proof from opening a library's intermediate
  code; a record does not show that it did. Hidden by convention only.

## 6. Considered and not proposed

| | why not |
|---|---|
| each library returns code and proofs in a shape of its own, with nothing fixed between libraries | two libraries by different authors could not call each other without code written for the pair, and every dependent would carry code for each library it links. One statement at the seam is what lets modules compose whatever made them (ruling 20), and it is built. It stands beside a free-form build library ("libraries just build and call what they need for now", §9): which APIs a library offers a dependent's build, and how it makes an object, are its own matter |
| an object file: bytes, symbols, relocation records | designs ahead of examples, which the owner declines; and is not needed where the linker can run the library's function and hold its theorem |
| the dependent's build proves the library's code again | constraint 7; it is what the tree does today with the code of a `lib/` library |
| every library as machine code only | loses the second target and optimisation across modules, and asks a proof on the machine of every author |
| every library as intermediate code only | no hand-written kernel (ruling 36) and no library with a lowering of its own (ruling 20: "clean ways to escalate overrides and custom lowering approaches") |

## 7. Decisions this would ask of the owner

None is asked now. If the proposal goes on, these are what it turns on:

1. That the one fixed thing a library returns is the seam's statement, packaged as §4.1 has
   it, and that how a library makes it is free.
2. That compiled-from-intermediate-code is the default and a proof on the machine the
   exception.
3. That no format of bytes is designed.
4. That optimisation across modules is on intermediate code only.
5. How the replay of a library's kept proofs is spared in the session that links (§4.6).
6. For each matter of §5, its form — each when an example needs it.

## 8. Tests that would refute it

Each is small. A was run (below).

| | test | what it measures | the proposal fails if |
|---|---|---|---|
| A | the loop that counts a string's bytes as a module behind a view, built once; `say` calls it as an outside function; the file by a link over a list of objects | whether the walk closes a caller's tie from a callee's view with no proof written; what the general link theorem costs beside `x86/file.shard`'s | a caller's tie needs a lemma about the callee's inside, or a proof written for each call |
| B | `dot`'s ten instructions proven for every base | what a proof on the machine's model costs when no address is a number | it costs several times the proof at one address, so kernels would be pinned in practice |
| C | the tree library behind a view with its representation hidden, and a dependent that only calls it | whether a view can state a predicate nobody opens, and whether a dependent's ties close without opening it | the dependent's proofs need the representation |
| D | one function over an element whose representation the dependent gives, made by a generator in the dependent's build | what a build interface is in practice, and its cost a use | the generator needs the dependent's kit as well as its own, so the two builds cannot be written apart |
| E | whether the size of what `place` gives depends on the addresses it is given | whether the root can lay code out in one step | it does, and layout must repeat until sizes settle (a cost, not a refutation) |

A is first: it joins the two lines of §2, and B to D each stand on its link.

**A was run, 2026-12-10, and the proposal did not fail it**: the caller's three ties closed
at the first run with one hypothesis about the callee and no lemma about its inside, no
proof written for the call, no change to the walk. It did not measure a link over a list:
the file's theorem is for one library (200 lines of proof beside `x86/file.shard`'s, the
module's theorem used twice). What it showed that §4 did not say: K accepts a dependent's
theorem on a library whose code is wrong — the theorem is conditional on the library's law —
and the build as first made wrote the file of it; the owner ruled that out (§4.6, §9), and a
file is written by the session that links. And the fact a caller is given was stated against
the meaning under a representation, with no low form — which the owner has since ruled the
form of a seam (§9; `LAW.md` §6, 41).

**§4.3 was built, 2026-12-10, for compiled modules — outside the tree first, then in it**
(`DECISIONS.md`, "A linked file is a list of modules"): a file of the system call's code, a list of
library modules and the program's, each naming its imports, its theorem proven once by
induction on what stands before a module (850 lines, the module's theorem used once a
module). Every program of `v3/compile/examples` stands on it, each linked with the platform's
two functions as one module behind a view, one of them calling both. What it showed that §4 did not say: what an outside function IS in a file computes, so a build is
handed nothing of the link but each imported function's own lemma; and a call's rule is one
for any library function only where the words passed tell every argument of the meaning. It
did not test an object made another way (`place` is the pass's for every part but the system
call's code) or a function that may nest.

## 9. The owner's words

The question, 2026-12-06:

> "a given library will have a surface interface in mod.req.shard, with actual implementation
> details obscured. These details will leak into the x86 that needs to be generated for a
> dependent project. It won't be practical for the dependent project to be responsible for
> authoring and proving all of that x86, so we need a way for the library to contribute. Said
> contribution probably needs to occur before actual code address layouts are confirmed,
> meaning it may not be able to emit the full raw x86 for its contributions. One possible
> part of a solution is to lean into the "your project includes a project for building it"
> scheme, and have part of the library be an api to be used by the dependent build
> execution. A "generate me a pile of x86 data and proofs according to this spec" api, that
> could even be partially unrigerous and be part of that libraries API definition (meaning
> one fewer spec we need to nail down before things start working -- libraries just build
> and call what they need for now). On the other hand, LTO-like optimizations and code
> location decisions would need to be accomplished by the root binary assembling project,
> implying the returned "here is x86 for my library" data needs to be more like an object
> file with some amount of predetermined common structure. That predetermined common
> structure is the kind of thing I have been avoiding defining since it is impracticle to
> fully design it before we have significant examples of shard systems in practice."

And: "Don't blindly agree with my concepts here: review the shape of shard overall and come
back with what constraints you see and what kind of a scheme you think would work well and
you would appreciate using." On the answer, the request for this document (the status line
above). Nothing in it is agreed, but what follows.

Ruled, 2026-12-10, on test A's report that a program built against a library whose code is
wrong was accepted and its file written: "The fact that 2 happened tells me we have a
disconnect. How did we build a full binary where it's end-to-end check passed while a
subcomponent of it did not have closing proofs? Why is it not a full end-to-end check?" —
and, to the change put to them, that an executable is written only by a run in which K
holds the file's theorem with no assumption left: "Yes, go ahead and make that change"
(§4.6; `DECISIONS.md`; `LAW.md` §6, 40).

Ruled the same day, on what test A published at its seam: "Thinking though it, is there any
real reason to use the low form at the interface? It's intended to be a step on the way to
the full lowering, and any place that has it will also have a fully lowered version." — and,
of the ruling put to them, that the low form is optional and internal and the fact published
at a module's boundary is stated against the meaning under a memory layout: "Yes, let's rule
that and update the docs" (`LAW.md` §6, 41).

The rulings it rests on are in `LAW.md` §6: 20 (one statement at the seam, whatever made the
code), 22 and 41 (a caller's proof is given what the callee publishes, stated against its
meaning, and nothing below), 23 (a
function as a module, and the link), 24 and 38 (needs shown at the entry), 32 (a project
owns its build; the compile system is libraries it calls), 62 (the proofs a build finds are
kept and run again), 35 (a verdict is the word of whoever ran the check), 36 (the bar;
hand-written proofs for key lowerings), 37 (how memory is allotted is a library's).
