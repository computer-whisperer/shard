# The law

This file holds the rules the system and the work are held to. It is short on purpose: the owner
reads it and ratifies it. Every other document describes what exists; this one prescribes. A change
here is the owner's decision, recorded in §6 in their words.

## 1. What shard is for, and the bar

shard is a system for writing programs whose behaviour is proven, down to the code that runs.

**The bar for the logic is parity with Lean.** The checker, K, implements the rules of Lean 4's
kernel exactly (the pinned version is v4.33.1). Parity is tested, not claimed: every declaration of
Lean's `Init` library, as Lean exports it, checks in K with Lean's verdict and Lean's axioms. A
departure from Lean's rules is a decision that names what it gives up: the comparison with Lean,
Lean's library, and what authors already know.

**The goal now is the trusted compile system**: a compiler from programs to machine code that comes
with a proof. Today's compiler is unproven and is to be replaced by it. The statement it is built
to is `COMPILE.md`.

**The library owns what runs.** The standard library (`v3/std`) is to own the definitions the
toolchain and a program run, in modules behind views. Lean's `Init` is the reference those
definitions are proven against, and a library a project may import. Text and bytes are the
library's today; the rest is still Init's and moves in time (rulings 58, 61 and 64).

## 2. The layers

| layer | what it is | who checks it |
|---|---|---|
| L, the logic | Lean's type theory: terms, types, propositions, proofs | K |
| E, programs | the definitions that are programs: what a `fn` is and what runs | K as definitions; the loader's checks on the program |
| I, proof scripts | the steps written in `(by …)`, turned into proof terms | nothing: the proof term they produce is checked by K |
| S, the surface | the s-expression source text | nothing: what it elaborates to is checked by K |

## 3. Rules of the system

**The checker**

1. K implements Lean's kernel rules and nothing else. It holds no elaboration, no unification, no
   proof steps, no arithmetic procedure, no file access and no global state.
2. The standard axioms are Lean's three: `propext`, `Quot.sound`, `Classical.choice`. Any other
   assumption is named on every result that rests on it.
3. A checked environment is made only by K admitting declarations one at a time. K rebuilds
   whatever a caller hands it and believes none of the caller's annotations. No operation of K
   takes two environments.
4. A shortcut inside K (computing on number and string literals) is enabled only for a declaration
   that equals its pinned reference by structure, never by name.
5. K answers accepted, rejected with a reason, or exhausted. Exhausted is neither of the others,
   and "could not show these equal" is never read as "these differ".

**Programs**

6. One name, one object. A `fn` is one definition in the logic and one program, and the bridge
   between them is equations K checks.
7. A function with a meaning in the logic is total. Its recursion is structural, or justified by a
   measure with a proof for each recursive call that the measure decreases. An open proof of
   decrease is reported on everything that depends on it.
8. A running program holds no function values. Higher-order code is specialised before it runs,
   within a budget; past the budget is a refusal.
9. Proofs and types are erased. Nothing that exists only by a non-constructive choice becomes a
   run-time value.
10. Effects go through the World. Each World value is used at most once on every path. A World is
    one caller's conversation with the outside — the answers it will still be given, and what it
    has done — and never the state of a kernel. For a compiled binary the World stands behind
    a view at the level of system calls (`v3/os/world`): what a call does is a law, proven of
    the machine's model, with no axiom; a platform function is an ordinary function over the
    calls (`v3/os/write.shard`); and the binary's theorem is for every list of answers
    (rulings 29 and 42). The toolchain's own programs still call seven
    externs that have no definition (`v3/std/host.shard`): what such a call does is stated as
    axioms, and a binary's contract names the axioms it trusts. That path is to go, and
    nothing new is built on it (ruling 70).
11. The evaluator defines what "run" means. Every other way of running is compared with it.
24. What runs is written. A program is fixed by the source text, by the code its sidecar holds
    for the holes the source marks, and by the types its binders state: elaboration fills in types
    and proofs, never an argument that exists at run time. A program can therefore be read
    without elaboration, and the reading that elaborates gives the same program. A sidecar's code
    stands in a hole's place and nowhere else, and belongs to one text of its function.
25. A function that reads and whose types check has a program. Where it cannot be given a
    definition — its recursion is not justified, a function it calls has none, an operation it
    uses has no meaning in the logic — it is a program alone and carries the reason. A function
    that does not read, or whose types do not check, is refused.
26. No type is special in the language by its name. An engine may store a type in a form of its
    own; that is a shortcut: the type is an ordinary declaration with ordinary operations, and a
    program run with the shortcut gives what it gives run as declared.

**Elaboration and proofs**

12. Everything above K is untrusted: the reader, the elaborator, the code that turns functions into
    definitions, the proof steps, the automation. What they produce is accepted only as K checks it.
13. Elaboration fills in what its inputs determine and never chooses. What is left undetermined is
    refused, with a pointer to what to write.
14. A proof in source is a certificate: replaying it searches nothing. Search happens in a tool, its
    result is stored beside the source, and a build only replays it. A stored proof that is missing
    or out of date is reported pending, never searched for during a build.
15. `sorry` admits nothing. It is reported, and citing a result that rests on it is refused.
16. No tool edits a source file an author wrote, except the layout fix an author runs on it. What
    a tool finds for a blank the source leaves — a proof (`auto`), a value in a function's body
    (`hole`) — goes to a file beside the source, the sidecar.
17. The surface is fixed: no user notation, macros or syntax extensions. One spelling per concept,
    and Lean's name wherever Lean has one.

**Modules and acceptance**

18. A consumer knows a module only through its view, which is its spec: the types, signatures
    and requirements it declares, and what it states in full. Nothing of the implementation
    crosses a view, so a module may change inside without touching its consumers; what the
    view states is what they are held to, and a change of it reaches them. What a consumer
    proved against a view and what an implementation proved in its own check are joined by K
    and by nothing else: the link checks the consumer's declarations in an environment where
    each parameter is the implementation's constant.
19. Identity is the qualified name together with the content. A hash is a fingerprint for reports
    and never an authority. Types never merge because they look or are spelled alike.
20. The assumption policy is checked at every acceptance. Each accepted result lists what it rests
    on: axioms, view parameters, open obligations.

**Engines and gates**

21. The evaluator written in shard (`v3/meta/ev.shard`, rule 11's) is the canonical authority
    on what a program computes. The Rust bootstrap evaluator and a binary from the C compile
    chain stand in for it in almost every case, and development relies on them for their speed.
    All three agree: a difference between any two is a defect (the known ones: `OPEN.md` §1),
    and the written evaluator's answer is the one that stands. It is itself a shard program, and
    runs on one of the other two. The gates compare the Rust evaluator and the binaries byte for
    byte on every test, and the written evaluator with both on the programs the tests run under
    it. Two checks are too slow for the bootstrap: the full replay of Lean's library (76 minutes
    against 7), and the checked load of the toolchain's own sources, where the bootstrap
    interprets the loader checking the sources it is written in. In each the two are compared on
    a part and the binary runs the rest alone.
22. A missing or stale binary fails loudly. It never falls back silently to another engine.
23. Every source file an author writes is kept in the canonical layout by a gate that refuses and
    does not rewrite. The layout serves agents reading and editing, not a human in an editor.

## 4. The trust base

What has to be believed, because nothing inside the system checks it. Tests are evidence, not proof.
The detail, file by file, is in `KERNEL.md`.

**For an accepted theorem to be true:**

- Lean 4's type theory, and the consistency of the axioms the result lists.
- K: its source (`v3/kernel/k/`, about 6,900 lines), the data types it is written over, and
  the programs of the library's functions it calls — the list file's for K's own lists,
  which are Init's; and for text, which is the library's own, the text module's with the byte
  array's, the byte's and the list module's under it, and the two functions that make a list
  of the one type of a list of the other (`KERNEL.md`, "The trust base, file by file", names
  each). K's run rests on those programs,
  not on the proofs that they are Lean's (`v3/std/tie/`), which no program reads and CI
  checks. K is reviewed source, not proven. The evidence is the replay of all of `Init`
  against Lean's own verdicts and a battery of hostile declarations that must be refused.
- The engine that runs K: the Rust bootstrap (about 7,700 lines and the Rust compiler; 6,000
  of them are the reader, which reads K's sources as it reads any program's), and the table of
  facts about Init's constants it reads them by (`v3/kernel/init.facts`, printed by the loader
  from K and compared with K's by a test). When K runs as a native binary, also the unproven
  compiler, its runtime and the C compiler; the binaries are compared with the bootstrap, not
  proven equal to it.
- That the imported library is Lean's genuine `Init`. The export is fetched and built, not stored in
  the repository; the replay compares it with Lean's verdicts and axioms.
- The loader's bookkeeping above K: which axioms a file permits, and the replacement of a discharged
  obligation by what its proof rests on.
- That the statement means what its author intended. K checks the term the elaborator built; a
  mistake in the reader or the elaborator yields a true theorem about something else.
- Where a load rests on a record of an earlier check, that the record is what this loader
  wrote when it ran the check, and that nothing altered it since. There are three: a kept
  check of a directory (`--kept`), its files compared with the tree's byte for byte; a
  theorem of Init taken by its statement under the replay's record, the export held to the
  record by its byte counts and, between two jobs of CI, by its SHA-256; and a file's
  theorems taken by their statements (`--proved`), the file named by its size and SHA-256
  with no copy kept (ruling 60). In each K ran, in another process. CI's check of the
  toolchain's own sources rests on none of them; no build and no gate loads `--proved`, and
  the link refuses a load that did (`LANGUAGE.md`, "A kept check", "A file's proofs taken as
  checked"; `KERNEL.md`, "How Init gets in").
- That the check of the toolchain's own sources is the check of what was built. A build reads
  those sources as programs alone and passes every proof over, Init's among them (ruling 43);
  the load that checks them takes no theorem by its statement and runs on the binary built
  from them. The checker that checks K's source is K as built from that source.

**For a compiled binary to behave as its contract says**, all of the above for each requirement, and:

- the axioms about host calls that the contract trusts, and the host calls themselves;
- that the program derived from a function computes what the function's definition denotes
  (the erasure: reviewed, tested, not proven) — and in it, that an engine's operation computes
  the definition a row of the registry runs it for (`ast/prog.shard`): Init's arithmetic on
  `Nat` and `Int`, its two shifts on `Int`, and the `and`, `or`, `xor` on `Int` that the
  system defines itself (`ast/base.shard`). A wrong row makes a program compute what its
  definition does not; it proves nothing, K reading the definition alone;
- the check that the World is used once;
- for the programs of a directory whose check was a kept one, that the reading of programs
  alone gives the program the check gave: compared when the record is written, declaration
  for declaration, by the text `--dump` prints (a projection: `v3/meta/dump.shard`);
- the compiler, its runtime, the C compiler, libc and the operating system.

The contract says nothing about memory or time.

**For an executable a build of the compile system wrote to end as its file's theorem says**
(`COMPILE.md` §6 and §7), all of the first list for that theorem, and:

- the machine's model and the kernel's, which the theorem is stated on: believed, and held
  to the processor by tests;
- that the file on the disk holds the bytes the build's session held: the build program is
  the project's own, and its report is its word (ruling 35);
- where the build says the bytes are the evaluator's — a file of more than some eight
  thousand bytes, which K's reduction does not reach — that the evaluator computed what the
  file function answers: the step from that function's definitions to their programs (the
  erasure) and the engine that ran them (ruling 55). Where the build says the bytes are
  K's, K accepted that the function answers them, and nothing of this line is believed.

**Not trusted**: the reader, the elaborator, the unifier, the proof steps, the automation and its
stored proofs, and the code that turns functions into definitions. A mistake there can refuse good
input, fail to prove, or prove a different statement than intended; it cannot get a declaration
admitted that the logic does not derive.

## 5. How the work is done

- **Soundness first.** A suspicion that something false can be accepted outranks all other work.
  Every such bug is fixed and pinned by a test that fails without the fix.
- **No design without a consumer.** A capability is designed when something in the tree needs it,
  not because a plan lists it next. An open item names who needs it, or says nobody does.
- **Delete first, rebuild after.** The old implementation goes before its replacement is built.
- **Explicit over automatic.** Where a later update could silently change what an automatic step
  finds, the choice is written down and only verified: measures are written in source, found proofs
  are stored and replayed.
- **Documents describe the present.** History is the commit log and the tags. No dated narratives,
  no records of gate runs in documents.
- **The owner decides** the law, the trust base, and choices no test would catch. Such a choice is
  put to the owner in plain language with its options and a recommendation. A ruling is recorded in
  §6 in the owner's words. One given as bare assent is a checkpoint and cheap to reopen; one given
  with reasons stands until the owner reopens it. A thought offered in a discussion is not a
  ruling.
- **One line of work on `main`.** Before a push the dev box runs the checks the change can
  move; the full gate runs on the pipeline behind every push, and what it finds is mended next
  (ruling 17). Generated files are never patched by hand.

## 6. The owner's rulings

Each entry holds the owner's words, what they settle, and how firmly. *Given with reasons* stands
until the owner reopens it; *a checkpoint* was a short assent to a stated recommendation and is
cheap to reopen. A thought offered in a discussion is not a ruling and is not here. What was
built of a ruling is described by the documents of the present (`SHAPE.md`, `LANGUAGE.md`,
`KERNEL.md`, `COMPILE.md`); the choices the agent made inside one, and what was turned down, are
in `DECISIONS.md`; how each came about is the commit log. The numbers are stable: other
documents cite them.

By subject. The logic and trust: 1, 12, 14, 15, 35, 40, 55. The language and its programs: 10,
11, 13, 30. Modules and views: 2, 22, 41, 64. The library and Lean's Init: 43, 58, 60, 61, 66,
67, 68. Effects and the kernel: 29, 42, 70. The compile system: 5, 7, 18, 19, 20, 32, 36, 37, 46,
47, 49. What a tool makes, and where proofs are found: 21, 31, 44, 62, 65. How the work is done:
3, 4, 6, 8, 17.

1. *The bar.* "the existing kernel has some properties that reflect the early MVP nature" …
   "parity with Lean … in a few years we won't find our system fundamentally incapable of the
   kinds of reasoning LM agents may wish to exploit". (Rule 1 and §1.)
2. *A view's requirements are the boundary.* "the requirements holding the opaque boundary of the
   module is an important boundary to keep so that internal mutations that preserve requirements
   are safe without rippling to all consumers". (Rule 18.)
3. *No design without a consumer.* "I think the biggest risk here is instilling bad architectural
   details. I am only able to provide scattered attention here in the evenings, and have been
   probably leaning too much on the roadmap." (§5.)
4. *Delete first.* "As always, I am in favor of ripping out the old first and rebuilding the new
   once we know what we need". (§5.)
5. *The compiler.* "The compiler should be the same idea as the v2 one, with proven lowering
   replacing it later." (§1, and the trust base's last line.)
6. *Layout is for agents.* "The exact layout rules are up for mutation, since humans looking at it
   in an ide is not a critical measure anymore." (Rule 23.)
7. *The critical path.* "In my current expectation, the critical path in general is getting the
   trusted compile system working, and I am tempted to just wipe the slate clean of everything v2
   and just focus on that." (§1.)
8. *What is carried forward.* "All the milestones behind what we have have limited value now,
   since they are probably an order of magnitude greater than your full context window. v3 is a
   chance for us to do things over cleanly, and IMO the best information to carry forward is the
   basic shape we ended up with and what pros and cons remained at that state." (§5, "Documents
   describe the present".)
10. *One language.* "The main incentive I am following here is the desire to have the full v3
    shard source code be itself first-class shard. A shard application should be able to import K
    as a module and use it natively, with the whole system compiled in the same fashion. Given how
    small K itself is, the extra complexity of promoting the rust bootstrap to be capable of the
    same things seems worthwhile if it means K itself can be standard." (Rule 24 is the means: a
    program the Rust evaluator can read without the elaborator.)
11. *No precedence among names.* "collisions should be refused overall." (A citation that two
    visible names answer is refused, a file's own name against Init's included.)
12. *No type special by its name.* "I want to avoid types that gain special treatment in the
    language overall by their name" … "The kernel's builtin evaluator taking an optimization
    shortcut on Symbol that preserves all behavior an unprivileged version would seems fair to
    me." (Rule 26.)
13. *A program before its proofs.* "I lean towards keeping an unaccepted function as a program
    with a reason. I am thinking of what prototyping or rough sketch workflows may want here --
    where we may want to run or test shard programs before the full due diligence for proof
    assembly is paid for. Some minimum bar is reasonable, but it shouldn't take a whole research
    program to throw together some small mvp with almost no proof structures." And the bar: "Type
    errors should result in refused programs." (Rule 25.)
14. *A binary may build a binary.* "My main objective here is speeding up development. We still
    have lots of ways to run slow integrity checks in CI where things are interpreted to reduce
    complexities when evaluating trust, but for day to day change tests we can get away with a lot
    less." … "I am willing to completely remove the standing 'no binary builds another' guideline
    so long as we have an alternate trust path that can be run on CI occasionally, and we
    otherwise trust our compile and rust eval processes to be at least roughly correct."
15. *The canonical evaluator.* "I would say that the written-in-shard evaluator is the canonical
    authority here. Alternatively, the rust evaluator and the result of running the c compile
    chain should also be acceptable in almost all cases, and we are speeding up development by
    relying on them. All three paths should agree, but the written-in-shard kernel evaluator
    should be considered the canonical focus." (Rule 21.)
17. *The dev box checks what a change can move; the pipeline checks all of it.* "let's try to
    speed things up by limiting local gate sweeps to areas relevant with the changes made. CI can
    run async and tell us when low-rate mistakes are made." (§5.)
18. *The compile system's statement.* Of `COMPILE.md`: "I read through it, and I agree with it."
    Of programs that do not run once to an end: "I do hope for us to use shard in open-ended
    applications that aren't one-shot (http server, desktop app, etc), but the beauty of this
    approach is that we aren't locking all consumers into one particular paradigm. You could
    verify that all the encode and decode operations in your server meet formal requirements,
    while the overall loop that cannot be proven refined as easily can be constructed with other
    means." Of how a machine is represented (its §4), first "I have less confidence that we have
    the right approach", then, of the processor's own state and bytes as the floor with notations
    above it: "That matches my thinking, rewrite §4 and start there".
19. *Low-level code: as C or Rust, and its machine code's facts provable.* "One root requirement
    here is that programs written in shard should reach the specificity and performance of those
    written in c or rust. A permanent runtime or evaluator is out of the question to begin with,
    and facts like 'this chunk of x86 machine code, under these circumstances, does not write
    memory outside of these addresses' should ideally be statable and provable." (Given with
    reasons.) Of the form then tried — a buffer a value, evidence at each access, the contract of
    a piece of code (`COMPILE.md` §4) —: "I would call the frame ruled".
20. *A function at a module's seam.* "IMP was intended to be the imperative intermediate point
    that let us compile to something a bit higher level than x86 in v2, and I still expect
    something to take up that role in v3. Past that, I would be optimizing for a system of
    components that can be used in different scenarios. We do want a completely automated pipeline
    for basic projects, but we also need clean ways to escalate overrides and custom lowering
    approaches for a given project." … "we need to avoid locking ourselves into a fixed gcc-like
    paradigm." … "I think that modules being their own compilation units with almost no inlining
    across modules could help this." … "Between modules we can have the same interface regardless
    of what degree of automation they use for their systems." And of the form in `COMPILE.md` §5:
    "Good -- this looks good to be the paradigm." (Given with reasons.) Settles: a module is the
    unit of compilation, and one statement crosses a seam whatever produced the code. What a
    module shows of its inside was revised by 41.
21. *What a tool writes.* "I do want metaprogramming to be a first-class entity in shard, but
    don't have a clear vision for how to enable that yet. In any case, the compilation process
    emitting some amount of shard (in-memory IR or AST only, or as a file -- up in the air which)
    is an expected outcome. We don't have a clear story for how the build process works overall,
    but as before I would lean towards a pile of flexible tools rather than a fixed process. What
    we have so far are sidecar files -- intended to take up autogenerated shard rather than
    requiring the kernel or build process to search for proofs." Of the rule put to them — a
    source file states everything that is claimed, and nothing an author writes names anything in
    a file a tool wrote beside it —: "yes, this matches my intent." (`COMPILE.md` §5; extended by
    30, 44 and 62.)
22. *A caller's proof rests on what a callee publishes.* "my main thought is how this will scale
    with program complexity. The hope has been for modules to establish their own proofs on their
    own, relying on published facts of modules they call, rather than having to rederive detailed
    consequences of the exact implementations used downstream." (Given with reasons. The sentence
    ratified with it named a low form and was replaced by 41.)
29. *A World is one caller's conversation; threads are not ruled out.* "The kernel interface is
    part of the system we have a model for, and we can evaluate that the modelled kernel plus the
    program we are testing does what we expect." … "I do want to make sure we have a path in mind
    for multi-threaded kernel access eventually. Binding everything to World is convenient for
    proofs, but what happens to tasks where that becomes less practical." … "Agreed. Let's
    withdraw that "OUT permanently" ruling and proceed with 1 in the previous message." Settles:
    what a platform call does rests on no axiom; a World is one caller's conversation with the
    outside — the answers it will still get, and what it has done — and never the state of a
    kernel. (The World as a record a program reads was replaced by 42.)
30. *What a search finds goes to the sidecar; the search is a library.* "About 1, I think it's
    important for find to be a module that other things can import and use. As a standalone tool,
    it makes more sense for it to emit to a sidecar. The whole point of the sidecar is to absorbe
    generated shard code that fills in an auto blank set elsewhere -- if we have a rule
    prohibiting that, then we need to revise the rule." (Rules 16 and 24.)
31. *One parser and one tree for acting on shard; the facilities beside the checker are a
    library.* "This sounds very fragile. Since we want to make the kernel and core shard
    facilities usable as modules, we should be able to use one consistent parser and AST system
    for reasoning about it and using it. Passing an AST emitted by some program (the universal IR
    design point for shard) to other shard systems that act on shard programs should be trivial
    within the shard tree." … "That shouldn't cause us to regress all the way to string in string
    out however." And of the principle — `v3/kernel/` means the trust core, the untrusted
    facilities a meta library with stated interfaces —: "Yes, adopt the meta principle and take it
    to main". (`META.md`.)
32. *A project owns its build; the compile system is libraries it calls.* "we don't have an
    immediate roadmap to a compiler system that will handle all shard configurations a project may
    wish to compile. Instead, we make "compile my project" something the project owns with the
    assistance of our growing metaprogramming suite. That means "generate and prove x" should be
    something done as a library contract with flexibility to support whatever the project may need
    to use it for. Some day, we may identify enough common approaches to define our own
    configurable automatic build system, but not today." (Given with reasons.)
35. *A verdict is the word of whoever ran the check, and a project chooses how strong a word it
    needs.* "the way I see it, a check binary as a verified refinement of the kernel sources is
    the highest trust verifier we can produce with the current toolchain design. A hypothetical
    future project using shard can, of course, emit enough payload for said checker binary to
    produce a verdict over the entire program refinement, validating that requirements and
    refinements all hold as promised. Most projects, I suspect, won't need anywhere near that
    rigor. Allowing the build system to be completely managed by the project itself means it is
    able to establish its own requirements on what check tasks are necessary or not." (Given with
    reasons.) And of a proof kept in the tree against what an example's build derives: "Yes for
    example programs, keep both-engine checks for the libraries."
36. *The compile system ends fully general and at the bar of no regrets against C.* "I think we
    need to keep in mind: this needs to end in a fully general system that can achieve the 'no
    regret vs C' bar. An LLM is an acceptable tool extension for bootstrapping shard (use you or
    haiku to fill in hard translations or proofs) but the scheme must be applicable to programs
    far more complicated than the scope you described we handle today." … "my goal here is to have
    no regrets with using shard on a project versus c or rust, extending to embedded projects as
    well" … "Enabling the key representation changes that enable performant software is something
    the C lowering process can't achieve in how it is built right now (lists as linear memory is
    the top one in my mind)" … "I expect many situations where a key complex lowering or kernel
    design may require a hand-written proof as part of the design to do something the normal
    pipeline can't." … "I meant 'kernel' as in a compute kernel -- a complex hand-tuned piece of
    x86 proven to match a high level function." (Given with reasons. One uniform layout of every
    value is off the path.)
37. *How memory is allotted is a library's, not the compile system's.* "The one major reservation
    I have here is to ensure this is not baked into the core architecture of the compilation
    system we have been building. It looks like an adequate initial allocation scheme to build a
    library and initial proofs around, but it shouldn't lock us into this particular allocation
    scheme indefinitely." … "deciding to build a project in shard should not lock you to one or
    the other." (Given with reasons.)
40. *An executable is written only where its theorem rests on no assumption.* "The fact that 2
    happened tells me we have a disconnect. How did we build a full binary where it's end-to-end
    check passed while a subcomponent of it did not have closing proofs? Why is it not a full
    end-to-end check?" And of the change: "Yes, go ahead and make that change". Settles: a tool
    that writes an executable is the end-to-end check of it. Whose word a long file's bytes are is
    55's.
41. *A low form is a module's own; what crosses a seam is stated against the meaning.* "Thinking
    though it, is there any real reason to use the low form at the interface? It's intended to be
    a step on the way to the full lowering, and any place that has it will also have a fully
    lowered version." And of the ruling — the low form is optional and internal, and the fact
    published at a module's boundary is stated against the meaning under a memory layout —: "Yes,
    let's rule that and update the docs".
42. *The kernel stands behind an opaque interface at the level of system calls; a platform
    function is a library over it.* "This makes me think we should rework things somewhat. The
    whole point of the model is to be able to talk about "what this does, assuming the kernel
    works like x". It sounds like, the way it works right now, applications are calling directly
    into the ordinary shard model of the kernel rather than at an opaque kernel interface we can
    assume behavior of." And of the proposal — one kernel interface as a view, the model one
    implementation and the host in the engines another, the laws the stated trust there —: "Fresh
    context to do this right. Agreed with the overall proposal -- I see us building our own
    platform libraries over time, using an opaque syscall interface as described. Let's proceed
    with that test." (Given with reasons.) Not ruled: how a view comes to have the host as a
    second implementation, and where the model's side of the interface lives (70).
43. *The kernel is written on the library; a build omits what its check checks; the Rust reader
    reads what the loader gives a program.* "This is less for performance and more for investing
    in the core constructs that make up the shard project." … "The way I see it, the kernel source
    is a declaration of what logic is required to manipulate, check, and evaluate shard. What that
    logic is written in only matters for how easy it is to maintain and how useful it is -- and
    having it use our standard library is a good dogfooding point if nothing else. Furthermore,
    defining things like String there means we can have both a common definition library to pull
    from as well as natural hooks for if we decide to have some shard evaluation processes pull
    automated representation changes". (Given with reasons.) Of K's sizes and of the Rust reader:
    "2: I lean that Nat is the natural tool for sizes anyway, assuming our various implementations
    of that are robust (and not using peano numbers). … 3: I feel that K should be free to use the
    full shard program syntax. I am happy to continue expanding the rust bootstrap implementation
    such that it can implement that. I don't mean to allow for unrestricted use of lambdas -- we
    should maintain the same first-order requirements there as we have established for ev.shard.
    Anything ev.shard runs is something the rust boostrap should learn to do eventually." Of a
    build's load: "Omitting the checked systems when bootstrapping the checker is valid so long as
    those checks are validated elsewhere for that source." Of a shortcut for the toolchain's text:
    "I would only accept the shortcut if we expect no regret from doing so." (Its first answer,
    text as Init's `String`, was replaced by 61; its choice of Init's pattern functions was set
    aside by 58.)
44. *What a tool makes is named by nothing an author writes, and it is made as trees, not as
    text.* "I don't like that the generator seems to be emitting strings. I should have been
    checking earlier steps for this, but why isn't this using the standard metaprogramming
    approach of using the shard kernel as a module?" … "exactly what we are generating, if and how
    we are persisting it, and what its role is in a compiled program is something that we really
    have to get right. One principle we have been working with so far is how written shard files
    never depend on a definition written in a sidecar file, that way the engineering only goes one
    way. The agent sketches the structure and the scene, and the missing definitions get filled in
    the blanks. This generator goes the other way, but for reasons that seem valid on the surface.
    The other approach that I can see working well in shard is when structures are completely
    autogenerated, and you never need to reference a generated structure with hand-written code.
    We can also have spans that are entirely defined by the build program execution --
    synthesizing and structuring shard definitions to complete the build process." (Given with
    reasons.)
46. *What scaling memory takes: code that does not allot comes first, and a limit of the system
    that forces a program's shape is lifted, the worst first.* "For the memory issues, let's focus
    on what we expect this to need long term. What will it take to scale this to actually useful
    programs? The workarounds you listed sound like they would work for the immediate problem, but
    not that much further." … "This matches my notions, and I agree with rewriting the lexer
    first. I expect it was forced into the shape it has now by limitations in the system, and it
    is reasonable to focus on the worst of those first."
47. *A discipline for memory that code overwrites is a library's; the proof step names none.*
    "Form A sounds good." (A checkpoint: memory said as pieces that lie apart.) And of where it
    lives: "my default position is that stuff like this should not be built as an assumption in
    the compiler when it can be reworked to be one of many libraries that do the same. As always,
    I am one step removed from what you have built, so I lean on your judgement for what makes the
    most sense." (Given with reasons.)
49. *The mapped ranges are the processor's state, the kernel's calls change them, and the
    intermediate machine carries them as state.* "Let's keep discussing this, because it is a
    critical point to get right. Virtual memory is a core part of x86 and other modern
    architectures, and whether or not a given memory access is valid is anchored in the machine
    model we are using. That mmap interacts with it is one of the axioms tied into the x86 and
    Linux models used together. I admit that there are viable shortcuts that would let us build
    shardfmt with much less groundwork, but I would rather focus on the system we need beyond
    that." (Given with reasons.) Of the arrangement: "Agreed, go ahead and start the first test".
55. *Where K cannot evaluate a file's term, an engine computes the bytes and the build says so.*
    "Let's focus on that 8000 bytes issue. I want to understand exactly what is happening there
    and what the best long-term solution is." And of the option — an engine computes the file, the
    theorem stops needing K to evaluate the output, K's own check stays where it can be made —:
    "Agreed with option 1, and restate the theorem right after". (A checkpoint.) Settles: no step
    of K grows with the size of a file; what is then believed is §4's.
58. *Lean's Init is a reference the library is proven against; the definitions the system runs are
    the library's own.* "The problem you identified and worked around in the last session is
    pushing me further into the belief that Lean's Init may be the wrong shape for us in the long
    run. We can't change its material, can't add module surfaces to it, can't use its definitions
    as programs, and now we start to see where the shape of its definitions don't fit as
    scaffolding for the implementations we write in shard." … "One of the interesting points in
    shard in my view is how standards can be established formally." … "In C projects trying to do
    this, I was always frustrated with the waste, where any attempt to centralize a definition
    like the header layout would irreducably encode with it implementation details that would
    force any user into a certain shape." … "Shard allows a different shape, where a given shape
    of library that coherently defines "this is what an HTTP 1 header must look like" doesn't
    force its standards on the final implementation execution. So long as the libraries own use of
    shard remains valid, it can be used as a central, durable reference that implementation
    libraries can be proven against." … "I see the correct role of Lean's init here similarly --
    we may want to offer a "Lean v4.33.1" library as a suite of definitions that any shard code
    may reference to establish complex behavior requirements. We don't have to privelage it in our
    kernel or standard library to do that (outside of machinery necessary to load definitions from
    it without going through .shard files). We could then grow our own stdlib to take over the
    load of all definitions that we currently pull from Init directly, and establish stdlib's
    correctness by requirements and theorems against Init." … "One additional wart to our current
    Init usage that I am interested in improving here is how we must load significant parts of
    Init (that we cannot rework for efficiency or organization gains) for most shard operations.
    If we refactor things such that our toolchain fully relies on stdlib instead, and the Lean
    Init only enters as part of checking our own toolchain and stdlib, we have a path to remove
    that pain entirely. We still would want to pull Init in our CI for proving correctness, but an
    end consumer of shard that doesn't have steep trust requirements may simply use the
    distributed shard assets and stdlib." … "I am happy to keep lean definitions mirrored into the
    stdlib and the core assumptions and design of the toolchain, but as definitions we own and are
    able to organize and rework as needed. I expect many of the definitions in stdlib will be fine
    as fairly 1:1 ports of Lean Init with appropriate attribution." (Given with reasons.) Rule
    17's "Lean's name wherever Lean has one" is read so: the library's function takes Lean's word
    for the same idea, under the library's prefix.
60. *A file's proofs are taken as checked under a record of its check; the source is the one
    artifact.* "My hesitation in "distribute the library already checked" is that I would rather
    not maintain a duplicate copy of the source, or worry yet about the burden of removing
    material from library elements distributed to a user. The additional runtime tax of parsing a
    shard file that contains proof work you are not interested in should not be a significant tax
    in the long run. I do agree that libraries should be distributed with the expectation that
    they are checked with CI and may optionally be checked at the point of use if the need
    requires that level of paranoia." (Given with reasons.) Settles: a library is distributed as
    its source and nothing else.
61. *The library owns the text type, and a string literal is the library's text.* "On the decision
    point: B, the library should own the type. That is one of the fundamental changes that comes
    with reworking how we use Init, and I think it's worthwhile. The ".." literal becoming the
    library's text also seems appropriate." With "the direction of having the Lean tie proofs in
    separate files that consumers may avoid loading". Of what the type's assertion says, rules of
    the library's own for well-formed UTF-8 with the checker a separate function proven to decide
    them: "On validity, agreed with the first wording." Of `=` at two texts: "3: why does this
    need a special case at all?" … "B is the direction that looks most reasonable, and if the view
    cannot hold the registration then that is one of the things to be fixed first." Of the
    literal's cost: "Don't worry about the time increases from this. The main point is to outline
    the correct behavior and clean logic, then use compile-time refinement and eval-time tricks to
    buy back speed when it matters. For now, focus on building api surfaces that let consumers
    define their algorithms cleanly." Of a flag that named the text module to run a program: "A
    custom flag to point the interpreter at the string module specifically is a bit odd, and the
    best comparison I have off the cuff is rust's `core`. Shard does have a degree of freedom past
    that, but we don't want to make everyday use unnecessarily clunky." (Given with reasons.)
    Settles with them: a view may hold a registration; a program is linked by what it reaches, and
    nobody names a directory to run one.
62. *The proofs a compile-step build finds are kept and run again, as an `auto`'s are; a file of
    them is written only by a run asked to fill it.* "Keeping found proofs sounds like a good idea
    overall here, and was the intended shape for these kinds of things in shard. Let's work out
    how to arrange that for builds like we do for auto placeholders." … "If it's just the tax from
    poorly optimized compilation of the build program, then I would not base core design decisions
    assuming that penalty." … "My only steer is that the auto emission should not be automagic,
    but something the build process and dev workflow has control over. Filling one or more auto
    files should be deliberate rather than an accident of a build." (Given with reasons.)
64. *The library's work stands in modules behind views, and a consumer's proof rests on a view's
    requirements.* "The List.length thing seems to point at a deeper defect we need to figure out
    first -- the module and view system is designed to give us exactly that modularity." … "I had
    expected all of the work in std to be in modules. Having consumers use (reduce) step into the
    implementation of std is generically a mistake that was always going to bite, and was exactly
    why we designed the module system. I don't see why we would want (reduce) to cross over a
    module's boundary either -- that's what the requirement surface is for. The module can
    establish requirements that the implementation of the system must fulfill, and a proof that
    needs that data can rely on said definitions. I do accept that there is more work to be done
    on modules and views in general". (Given with reasons.)
65. *A proof is searched for by the engine running a checker written in shard.* "My hope was that
    this common engine could be focused on and beat all the specific one-off systems with just
    different configurations -- kind of like a general SAT solver for shard problems." … "That
    evaluation being originally slow is part of the general shard execution tax we pay everywhere
    right now, and is something that we can expect to get better." … "The program that runs the
    search process should be compiled, but obviously the code it evaluates at runtime is
    interpreted in some form by that process. I don't think I ever described the subject code that
    we explore in a white-box manner as compiled." And of proof actions written in shard for the
    search, which the engine explores and the real checker replays: "A is the intent I have been
    trying to push for the whole time. Go ahead with the proposal." (Given with reasons.) That
    each finder of proofs stays until the checker beats it: "Agreed with both decisions, let's
    begin." (A checkpoint.)
66. *Lean's library is open in no file but by its lines; the library's text is `String`, with a
    character type.* "The name collision problem is worth getting a better answer to. Text really
    should be String, and we already plan to remove Lean Init from default scope soon. I don't
    want odd artifacts from this migration to make the long-term shard design uglier." … "I would
    lean towards explicit behavior here. Let's remove Lean's library from default scope and add
    the necessary import and use lines." (Given with reasons: there is no precedence among names
    and no prelude.)
67. *K's own files use the library's types and functions freely.* "yes, K's own files should use
    std types and methods freely to become cleaner code." (Given with a word of reason.)
68. *The byte types are `UInt8` and `ByteArray`, other fixed-width integers to follow; the compile
    system is not ported with them; the work is the library, with the toolchain as its first
    user.* "2: let's plan for UInt8 and ByteArray, with an expectation of expanding to other
    fixed-width integer types eventually." … "3: we can limit porting the compiler world now.
    Focus on establishing a good std library and the toolchain as dogfooder with only enough
    compiler updates to not break it completely when core things change."
70. *The host calls are to go, the kernel's view and the platform's library in their place, as an
    arc of its own; the library's lists come first.* "My intent has been to push us towards the
    syscall and platform library interface the compiler workspace has been working from" … "I
    think deleting the host calls system, expanding the syscall and platform functions
    necessarily, and reworking the other shard execution routes to support the syscall system is
    an arc of its own to work through at some point." (The direction, in the owner's words.) The
    order, the library first and lists next: "Agreed, bring the design for lists as a library
    module". (A checkpoint.) Until that arc no host function is added and no contract is added on
    axioms. Not ruled: which calls the view gains, which program moves first, and what becomes of
    the `bin` form and of the check that a World is used once.

Numbers no longer in this file, which other documents and sources may still cite. Overtaken: 9
(the ratification of an earlier text of this file), 16 (operators beyond Init, from before the
library was to own what runs), 34 (replaced by 41 and 62), 51 and 56 (steps of the work, done).
Short assents to a step of the compile system, of the language or of the library that is now
simply how the system is built, kept with the owner's words in `DECISIONS.md` ("The owner's
assents to steps"): 23 to 28, 33, 38, 39, 45, 48, 50, 52 to 54, 57, 59, 63 and 69.

Wording in this file that the owner has not read: rule 10's sentences on a compiled binary's
World; and in §4 what K calls of the library, the bullet on records of earlier checks, the bullet
on the check of the toolchain's own sources, and the list for an executable a build of the compile
system wrote. Rules 25 and 26 were ratified as written ("LAW 25 and 26 look good to ratify."), and
rule 21 as adjusted by ruling 15 ("That matches my intent, and we can consider it ratified.").
