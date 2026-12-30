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
    axioms, and a binary's contract names the axioms it trusts.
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

18. A consumer knows a module only through its view: signatures and requirements. No definition and
    no defining equation crosses a view, so a module may change inside without touching its
    consumers. What a consumer proved against a view and what an implementation proved in its
    own check are joined by K and by nothing else: the link checks the consumer's declarations
    in an environment where each parameter is the implementation's constant.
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
- K (`v3/kernel/k/`, about 6,900 lines, the data types it is written over, and the programs
  of the library's functions it calls: `v3/std/list.shard` — `List.append`, `List.reverse`,
  `List.length`, `List.take`, `List.drop`, `List.get?Internal`, and `List.map` at two
  accessors —, and for text, which is the library's own (`v3/std/string`), that
  module's programs, and under them those of the run of bytes a text is and of a byte
  (`v3/std/bytearray`, `v3/std/uint`): a text made of the bytes a literal writes — the run
  of those numbers, each a byte by its remainder modulo 256, which the literal's evidence
  bounds — and a text's bytes read as numbers, its decision of well-formed UTF-8 on a run's
  numbers where the import reads a string of the export as a text — a name's component, a
  record's kind, the word of a binder, of a hint and of a definition's safety —, joining,
  which is two runs joined, and a number's digits for the names K composes itself and for
  what it prints — a name, a level, a term, a verdict's line, the counts, which no check
  reads —, its comparison and its decision of equality, which are the run's, a byte at a
  time by its number, where two names are compared and where the import tells a record's
  kind, and its order of two texts, the run's, where a level's normal form orders two
  parameters by their names; and the run of bytes itself where K holds bytes — the
  export's lines as the import reads them, a run asked for the list of its bytes once, a
  byte tested by its number, a string's bytes made a run and decided to be a text where
  the string ends; and a string literal of Lean's, whose bytes are a run: its numbers where
  the literal is hashed and where it is expanded to its characters, and the run's decision
  of equality where two literals are compared; and where K's import and the replay's
  command print a line, the library's host file (`v3/std/host.shard`), which hands the
  host a text's bytes as their numbers — what no check reads. That these are Lean's `String.fromUTF8?`, `String.append`,
  `Nat.repr`, `Int.repr` and equality is proven in `v3/std/tie/string.shard`, and that the
  run of bytes and the byte are Lean's `ByteArray` and `UInt8` in `v3/std/tie/bytes.shard`,
  which no program reads and CI checks — the order is the library's own, stated over a
  run's bytes, and has no tie —; K's run rests on the programs, not on those proofs: rulings
  43, 61, 67 and 69). It is reviewed
  source, not proven. The evidence is the replay of all of `Init` against Lean's own verdicts and a
  battery of hostile declarations that must be refused.
- The engine that runs K: the Rust bootstrap (about 7,700 lines and the Rust compiler; 6,000
  of them are the reader, which reads K's sources as it reads any program's — a function that
  takes a function among them, each instance read from the function's source), and the table of
  facts about Init's constants it reads them by (`v3/kernel/init.facts`, 76 lines, printed by
  the loader from K and compared with K's by a test). When K runs
  as a native binary, also the unproven compiler, its runtime and the C compiler; the binaries are
  compared with the bootstrap, not proven equal to it.
- That the imported library is Lean's genuine `Init`. The export is fetched and built, not stored in
  the repository; the replay compares it with Lean's verdicts and axioms.
- The loader's bookkeeping above K: which axioms a file permits, and the replacement of a discharged
  obligation by what its proof rests on.
- That the statement means what its author intended. K checks the term the elaborator built; a
  mistake in the reader or the elaborator yields a true theorem about something else.
- Where a load rests on a kept check (`--kept`, `LANGUAGE.md` "A kept check"), for what that
  check accepted: that the record under the directory given is what this loader wrote when it
  ran the check on the files the record holds, and that nothing altered it since — the
  directory is believed as a build's outputs are —; and the loader's comparison of those
  files with the tree's, byte for byte. K ran, in another process. CI's check of the
  toolchain's own sources rests on none.
- Where a load that checks takes a theorem of Init by its statement (`KERNEL.md`, "How Init
  gets in"), for that theorem's proof: that the record beside the export is what the replay
  wrote when K accepted every declaration of that export and found every constant's closure
  of axioms to be Lean's own, and that nothing altered the export, Lean's list of those
  closures or the record since — the export's directory is believed as a build's outputs
  are. A load compares the byte counts the record names with those its index was built
  over; the hashes the record names are compared by the script that keeps the index, not
  by a load. And that the index holds, for each theorem, the closure Lean's list gives it,
  which a record states in the theorem's place. K ran, in another process. In CI the record
  is an earlier job's, carried by the runner's cache to a job that built the export again:
  the two exports are held to be one by the byte counts and the sha256 the record names,
  and the cache is believed as it is for a pass on record. CI's check of the toolchain's
  own sources takes no theorem so.
- Where a load takes a theorem of a FILE by its statement (`--proved`, `LANGUAGE.md` "A
  file's proofs taken as checked"), for that theorem's proof: that the record under the
  directory given is what this loader wrote when a load checked the file whole, on the files
  the record names, and that nothing altered it since — the directory is believed as a
  build's outputs are —; that a file of the size and the SHA-256 a record names is the bytes
  that were checked: a digest stands for the bytes here, and no copy is kept or compared
  (ruling 60); and the loader's bookkeeping for it — the comparison of what a record names
  with what the load read, the statement read again from the source and held to the
  record's key, and the axioms a record states in the theorem's place. K ran, in another
  process. A load without the flag rests on none of this; no build and no gate of the tree
  loads so but the test of it, and the link refuses a load that did (ruling 40).
- That the check of the toolchain's own sources is the check of what was built. A build reads
  those sources as programs alone and passes every proof over (ruling 43) — Init's among
  them: a theorem of Init enters a build's environment by its statement, as an axiom K
  admits and names on what rests on it, and its proof is checked by the replay and by the
  check of those sources, which takes none by its statement —; the load that checks them
  runs on the binary built from them, and
  holds the checked reading's program to the reader's text. The checker that checks K's
  source is K as built from that source.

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
  with reasons stands until the owner reopens it.
- **One line of work on `main`.** Before a push the dev box runs the checks the change can
  move; the full gate runs on the pipeline behind every push, and what it finds is mended next
  (ruling 17). Generated files are never patched by hand.

## 6. The owner's rulings

1. *The bar.* "the existing kernel has some properties that reflect the early MVP nature" … "parity
   with Lean … in a few years we won't find our system fundamentally incapable of the kinds of
   reasoning LM agents may wish to exploit". (Rule 1 and §1.)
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
8. *What is carried forward.* "All the milestones behind what we have have limited value now, since
   they are probably an order of magnitude greater than your full context window. v3 is a chance
   for us to do things over cleanly, and IMO the best information to carry forward is the basic
   shape we ended up with and what pros and cons remained at that state." (§5, "Documents describe
   the present".)
9. *This file and `SHAPE.md`.* "I read through and can ratify that those match what we built so far.
   There are some details there that I think are worth reviewing and potentially reworking now".
   (Ratified as a description of what exists; the details stay open to rework.)
10. *One language.* "The main incentive I am following here is the desire to have the full v3
    shard source code be itself first-class shard. A shard application should be able to import K
    as a module and use it natively, with the whole system compiled in the same fashion. Given how
    small K itself is, the extra complexity of promoting the rust bootstrap to be capable of the
    same things seems worthwhile if it means K itself can be standard." (Rule 24 is the means: a
    program the Rust evaluator can read without the elaborator.)
11. *No precedence among names.* "collisions should be refused overall." (Rule 13: a citation
    that two visible names answer is refused, a file's own name against Init's included.)
12. *No type special by its name.* "I want to avoid types that gain special treatment in the
    language overall by their name" … "The kernel's builtin evaluator taking an optimization
    shortcut on Symbol that preserves all behavior an unprivileged version would seems fair to
    me." (Rule 26. `Symbol` is an ordinary declaration, `v3/kernel/sym.shard`, and no engine
    stores it in a form of its own: `DECISIONS.md`.)
13. *A program before its proofs.* "I lean towards keeping an unaccepted function as a program
    with a reason. I am thinking of what prototyping or rough sketch workflows may want here --
    where we may want to run or test shard programs before the full due diligence for proof
    assembly is paid for. Some minimum bar is reasonable, but it shouldn't take a whole research
    program to throw together some small mvp with almost no proof structures." And the bar:
    "Type errors should result in refused programs." (Rule 25.)

14. *A binary may build a binary.* "My main objective here is speeding up development. We
    still have lots of ways to run slow integrity checks in CI where things are interpreted to
    reduce complexities when evaluating trust, but for day to day change tests we can get away
    with a lot less." … "I am willing to completely remove the standing 'no binary builds
    another' guideline so long as we have an alternate trust path that can be run on CI
    occasionally, and we otherwise trust our compile and rust eval processes to be at least
    roughly correct." (The build: `DECISIONS.md`, Build and gates.)

15. *The canonical evaluator.* "I would say that the written-in-shard evaluator is the canonical
    authority here. Alternatively, the rust evaluator and the result of running the c compile
    chain should also be acceptable in almost all cases, and we are speeding up development by
    relying on them. All three paths should agree, but the written-in-shard kernel evaluator
    should be considered the canonical focus." (Rule 21, which named the Rust bootstrap
    evaluator the authority until this ruling.)

16. *Operators beyond Init.* Of the bit-level primitives the engines run and the logic has
    no form for: "The main point is that these bitwise operations will be things we want to
    use in normal shard code, beyond what types and functions Lean's Init happens to have. I
    don't mean that we should cheat and axiomize everything, but we will need to expand our
    operator and logical proof base over time beyond what Lean happened to implement for
    us." (An operator's meaning is a definition K checks and its facts are proven from it;
    what is believed is that an engine's operation computes that definition: §4. Built for
    the bit-level five: `DECISIONS.md`, Programs and the back end.)
17. *The dev box checks what a change can move; the pipeline checks all of it.* "let's try to
    speed things up by limiting local gate sweeps to areas relevant with the changes made. CI
    can run async and tell us when low-rate mistakes are made." (§5. What is run for which
    change: `DECISIONS.md`, Build and gates.)

18. *The compile system's statement.* Of `COMPILE.md`, the first four points of its §9 among
    them: "I
    read through it, and I agree with it." And of programs that do not run once to an end: "I
    do hope for us to use shard in open-ended applications that aren't one-shot (http server,
    desktop app, etc), but the beauty of this approach is that we aren't locking all consumers
    into one particular paradigm. You could verify that all the encode and decode operations
    in your server meet formal requirements, while the overall loop that cannot be proven
    refined as easily can be constructed with other means." What it is for, in §1 there: the
    owner's words. How a machine is represented (its §4) was left open in the same reply — "I
    have less confidence that we have the right approach" — and settled on the next: the
    processor's own state and bytes as the floor, notations above it, K reasoning about a
    model in general and engines running it. "That matches my thinking, rewrite §4 and start
    there".
19. *Low-level code: as C or Rust, and its machine code's facts provable.* Of the form low-level
    code is to have (`COMPILE.md` §4), against a proposal that gave it its meaning through the
    evaluator: "One root requirement here is that programs written in shard should reach the
    specificity and performance of those written in c or rust. A permanent runtime or evaluator
    is out of the question to begin with, and facts like 'this chunk of x86 machine code, under
    these circumstances, does not write memory outside of these addresses' should ideally be
    statable and provable." The form then put to the owner — a buffer a value, evidence at each
    access, the contract of a piece of code — went to a trial first: "I think we were on the
    right page, but let's get another thought cycle to review the problem and any predicted
    consequences of the approach. If everything looks good, then we can proceed with the test
    you proposed." On the trial's report — two functions' contracts proven, that of a third,
    which calls them, not: "I would call the frame ruled".
20. *A function at a module's seam.* On what stands between a program and its machine code:
    "IMP was intended to be the imperative intermediate point that let us compile to something
    a bit higher level than x86 in v2, and I still expect something to take up that role in v3.
    Past that, I would be optimizing for a system of components that can be used in different
    scenarios. We do want a completely automated pipeline for basic projects, but we also need
    clean ways to escalate overrides and custom lowering approaches for a given project." …
    "we need to avoid locking ourselves into a fixed gcc-like paradigm." … "The challenge will
    be making the spectrum from custom to auto functional, and particularly with composing
    different levels". On the unit: "I think that modules being their own compilation units
    with almost no inlining across modules could help this." … "Between modules we can have
    the same interface regardless of what degree of automation they use for their systems."
    Asking for a review of the form before any of it was tried: "I think this may be one of the
    most important paradigms to set in shard, so it is worth getting it right." On the report
    of its trial, of the form in `COMPILE.md` §5 — three levels of shard for a function a
    module exports, two facts, one statement at the seam whatever produced the code, the
    intermediate inside the second fact: "Good -- this looks good to be the paradigm."
    (Ruling 41 revised the middle of the three levels: a low form is a module's own, to keep
    or not, and no longer something a module shows. The rest stands — a module is the unit,
    and one statement crosses the seam whatever produced the code.)
21. *What a tool writes.* On a compile step that writes lemmas: "I think we should answer that
    carefully. I do want metaprogramming to be a first-class entity in shard, but don't have a
    clear vision for how to enable that yet. In any case, the compilation process emitting some
    amount of shard (in-memory IR or AST only, or as a file -- up in the air which) is an
    expected outcome. We don't have a clear story for how the build process works overall, but
    as before I would lean towards a pile of flexible tools rather than a fixed process. What
    we have so far are sidecar files -- intended to take up autogenerated shard rather than
    requiring the kernel or build process to search for proofs." Of the rule then put to them
    — a source file states everything that is claimed, and nothing an author writes names
    anything in a file a tool wrote beside it — as the intent of those files: "yes, this
    matches my intent." (Rule 16 has the file beside the source; the rule is stated in
    `COMPILE.md` §5 and is in no rule's text here. What else a tool may write there is
    answered for code by ruling 30; whether it is kept or made again by each build, for the
    proofs a tool derives from a claim, by ruling 34 and then by ruling 62: kept.)
22. *The answer at a seam.* On what a caller's proof is given of a function outside its
    module, first what it must not become: "my main thought is how this will scale with
    program complexity. The hope has been for modules to establish their own proofs on their
    own, relying on published facts of modules they call, rather than having to rederive
    detailed consequences of the exact implementations used downstream. I see that some of
    this is unavoidable (the execution of the callee is part of the execution of the caller),
    but we need to do whatever we can to stop this from propogating (do we then need to
    investigate the callee's callee?) and limit the complexity of cross-module reasoning."
    Then, asking "What exactly am I ratifying?", of the sentence put to them — when a compiled
    function calls a function outside its module, the caller's proof is given this about the
    call: it returns the value of the callee's low form, and leaves memory as the low form
    says, whenever the arguments meet what the low form demands; whether they meet it is a
    question in the logic, not a check any program runs —: "Ratify it". (That sentence held
    until ruling 41, which replaced it: what a caller's proof is given is stated against the
    callee's meaning, under the way memory holds its arguments, and no low form is named.
    What it had left open — a low form whose demands name values no code holds — is answered
    there: the published fact names the value and how it stands. The concern above stands
    and is what the form is held to: a caller's proof rests on what a callee publishes and on
    nothing below it. Stated in `COMPILE.md` §5.)
23. *A function as a module, and the link.* On the report of a trial of the three functions
    behind views — a caller's proof rests on the view of what it calls and on nothing below,
    and the views fell short in two places: a signature could carry no evidence, and nothing
    in K joined a consumer's theorem to the implementations' discharges —: "I would lean
    towards extending the loader in both cases now. The main worktree has not made much
    progress there yet. Take the time to design the changes properly based on what is needed."
    On the design then put to them — a signature's proof parameters read as a function's; a
    discharge checked by K to be of the view's own type, a defect found on the way (an
    implementation recorded as proving a law of which it had proved another reading); and
    after the roots K's check, once more, of what rests on a parameter, in an environment where
    each parameter is its implementation —: "Proceed with building it as designed, including
    the link." (Rule 18; `LANGUAGE.md`, "Views"; `v3/compile/README.md`, "A function as a
    module". That the link is asked for by a flag is the builder's, for the cost to the
    toolchain's own loads.)
24. *Where memory comes from, and a program's entry.* On four questions, each put with a
    lean — where a function gets memory that no argument of it names; what the compiler does
    where the licence to write in place does not close; what happens when memory runs out; and
    the order of the work on a program's entry —: "1: agreed with 1, 2: 1, 3: that sounds fine,
    4: your lean sounds reasonable." The leans as put: (1) such a function is given the memory
    by its caller — a region is an argument like any buffer and the interface states the need;
    the entry receives the regions from the start-up; a heap, later, is a library over a
    region; (2) the compiler copies, and runs the in-place code on the copy — a separate
    destination for a writer is a later optimisation of one function; (3) the need is a formula
    in the arguments' sizes and a proof obligation, with no check inside a function: one
    comparison at the entry when the sizes are known, and a reserved exit code; (4) the
    start-up as data, then command-line arguments, then output and files, the limit of six
    words a function lifted beside the first. (Each a short assent to a stated lean. Built of
    it in the tree: the start-up as data, `DECISIONS.md`, "Programs and the back end".)
25. *The model does not promise where a process's stack is.* On a finding — a start-up that
    passed its buffers' addresses as constants, computed from the one stack pointer the
    model's start fixed, had its theorem accepted by K and its file run by the model, and the
    processor killed the file — the question was put: "should the model stop promising where
    the stack pointer is?", with three options: yes, as part of the command-line-arguments
    stage; "Yes, now, before the six words."; no, relying on the processor's runs. The owner,
    answering this question and one other in one message: "Agreed with 2 for both; proceed
    with the six words" — "2" being here the option "Yes, now, before the six words." (A bare
    assent to a stated option: a checkpoint. Built of it in the tree: `DECISIONS.md`,
    "Programs and the back end", the stack's place not promised.)
26. *A function's locals past the sixth live in its frame; the first six stay in registers.*
    The question was put with a sizing: "where do locals beyond six live?", with two options —
    every local in a stack slot (the smaller proof; every existing function's code changes,
    each read or write of a local a memory access); "The first six stay in registers, the rest
    go to stack slots" (the stated lean: the bar is no regrets against C, and the first would
    later be undone). The owner, in the message of ruling 25: "Agreed with 2 for both; proceed
    with the six words" — "2" being here the second option. (A bare assent to a stated lean: a
    checkpoint. What was asked and built is the limit on a function's LOCALS; a function still
    takes at most six argument words, which was not put to the owner. Built of it in the tree:
    `DECISIONS.md`, "Programs and the back end", a function's locals.)
27. *Command-line arguments; the model's own trial and demonstration for a stack anywhere.* The
    report of rulings 25 and 26 ended: "By your earlier order the next stage is command-line
    arguments. I would fold the trial and demo into that stage, since it restates the process
    start anyway, and take up six argument words when a function first needs a seventh." The
    owner: "Good. Let's proceed with command-line arguments and the additional scope you
    suggested." (An assent to the stage ruling 24 ordered and to the addition as stated. No
    function of the stage needed a seventh argument word, and the limit stands. What the
    stage chose — what the model says of a process's arguments, how a file reads them, a
    byte's read — was not put to the owner one by one: `DECISIONS.md`, "Programs and the
    back end", a process's arguments.)
28. *Output: what the model takes the kernel to promise about `write`.* The report of ruling 27
    put one decision before the stage: "What should the model take the kernel to promise about
    `write`? 1. It always takes every byte. Smallest model and proofs. False on a real kernel
    for pipes, signals and full disks, so a theorem would promise output that a real run can
    cut short. 2. It takes between one byte and all of them, or fails (my lean). The program
    loops, and a failure ends it with a reserved exit status. This is what a kernel actually
    promises, the same stance as your stack ruling. It costs one loop proven once, and every
    output theorem carries the failure branch." The owner: "Let's go for 2 -- proceed." (The
    same report said "I would also fold the size check and a stack region reserved without
    pushing into that stage, since an I/O buffer needs both"; no word answered that, and
    neither is built — nothing in the stage needs memory. Found in building and not in the
    question: a kernel also ENDS a process at a write, by a signal, where a pipe has no
    reader; the model has that as a third answer. What else the stage chose — the answers as
    an input of a run, the status 74, a file written by hand as the one that writes — was not
    put to the owner: `DECISIONS.md`, "Programs and the back end", output. How a COMPILED
    function writes is not ruled and not built.)
29. *What a call of the platform means; threads.* The report of ruling 28 asked how a compiled
    function should write, and offered beside "compiled code has outcomes other than a return"
    a buffer written out when the function has returned. The owner: "Correct me if I
    misunderstand, but if your question is how to bind the results of kernel syscall actions to
    logical results, then we had a method to answer that previously. The kernel interface is
    part of the system we have a model for, and we can evaluate that the modelled kernel plus
    the program we are testing does what we expect. I am a bit confused for what this write
    loop does -- is it just a precompiled snippet of x86 you proved behaves coherently, rather
    than bundling that into an api function you prove about?" (The method is the design of
    2026-07-09, made for the tree before this one: a kernel model written in shard, the
    kernel's answers read from the world, the routines that make system calls proven like any
    code. The buffer was withdrawn.) Then put to them: "what is its meaning stated on? … 1. An
    ordinary shard function on the modelled world (my lean). The world holds the answers still
    to come, the bytes written so far, and whether the process has ended. "What we expect" is
    then `main` evaluated on that world, and the binary's theorem says its run ends exactly so,
    for every list of answers. There is no axiom. The cost is that law 10's sentence changes,
    and the toolchain's own programs keep the old calls until the evaluator can run the new one
    against a real kernel. 2. Keep `write` undefined and state axioms about it." The owner
    first: "I do want to make sure we have a path in mind for multi-threaded kernel access
    eventually. Binding everything to World is convenient for proofs, but what happens to tasks
    where that becomes less practical." Answered with a path that rests on one choice — a
    World is one caller's conversation with the outside, the answers it will still get and
    what it has done, and never the kernel's state — and with the note that the design of
    2026-07-09 had ruled threads that share memory "OUT permanently". The owner: "Agreed.
    Let's withdraw that "OUT permanently" ruling and proceed with 1 in the previous message."
    (Withdrawn is the word "permanently": nothing for threads is built or designed past that
    answer, which is a conjecture. "1 in the previous message" is read as the first option of
    the question quoted here — the message before the last — which the last message's first
    step, "one thread, one conversation", agrees with. That the World is in no compiled code,
    a parameter only a proof has, was named to the owner as a dependency and answered by the
    same "Agreed"; nothing in the language marks such a parameter. The first option — a
    platform function as an ordinary function on a World that is a record — stood until
    ruling 42, which replaced it: the kernel stands behind an opaque interface, and the
    World of the option is the model that implements it. What this ruling says of threads
    and of a World as one caller's conversation stands.)

30. *What a search finds goes to the sidecar; the search is a library.* Asked where a function
    that `find` found should live — the agent leaned toward the tool rewriting the hole in the
    source (which rule 16 already forbade) and named a sidecar as colliding with rule 24 as it
    then read, "a program is fixed by the source text" —: "About 1, I think it's important for
    find to be a module that other things can import and use. As a standalone tool, it makes
    more sense for it to emit to a sidecar. The whole point of the sidecar is to absorbe
    generated shard code that fills in an auto blank set elsewhere -- if we have a rule
    prohibiting that, then we need to revise the rule." (Rules 16 and 24 are reworded for it.
    The wording is the agent's, put to the owner with the result of the build and not yet read
    by them; so are the choices inside the build — an entry a function, keyed by the function's
    text; the blank spelled `(hole NAME)` where the owner said "an auto blank" — which
    `DECISIONS.md` records as checkpoints.)

31. *One parser and one tree for acting on shard; the facilities beside the checker are a
    library.* The agent reported a proof-writing function for the compile system built on the
    tactic-library interface, which hands a function its goal as text and takes text back, and
    said on being asked that it read that text with the common reader but carried a matcher of
    its own over the printed form of terms: "This sounds very fragile. Since we want to make the
    kernel and core shard facilities usable as modules, we should be able to use one consistent
    parser and AST system for reasoning about it and using it. Passing an AST emitted by some
    program (the universal IR design point for shard) to other shard systems that act on shard
    programs should be trivial within the shard tree. For complexities regarding imports and
    environment, I can see how the environment details cause this to be less trivial. That
    shouldn't cause us to regress all the way to string in string out however." And: "I will
    point out that this is where the meta/ folder in the v2 design came in -- common facilities
    for manipulating shard code and contexts, and outside of the trust core. Do you think we
    should bring that back here?" The agent put the principle as "`v3/kernel/` means the trust
    core, and the untrusted facilities become a meta library with stated interfaces", reached
    interface first and from a consumer, no file moved yet: "Yes, adopt the meta principle and
    take it to main". (The principle's wording, "interface first" and the first consumer — the
    compile system's proof step, as a part of the program that holds the environment — are the
    agent's, assented to in one line: checkpoints. What was built from it, and the owner's
    rulings on it in the main session with their words, are `META.md`'s: the facilities stand
    in `v3/meta/` behind a view, the public data in `v3/ast/`, and `v3/kernel/` is K and the
    data it is written over. The compile system's proof step is not on it yet: `META.md` §11
    step 5.)

32. *A project owns its build; the compile system is libraries it calls.* Asked where the
    proof step of the compile system should take the code it walks — one driver for every
    project, reading it out of the goal, or a driver built for each project —: "On the
    decision, I think we need a middle ground option. As I see the problem space today, we
    don't have an immediate roadmap to a compiler system that will handle all shard
    configurations a project may wish to compile. Instead, we make "compile my project"
    something the project owns with the assistance of our growing metaprogramming suite. That
    means "generate and prove x" should be something done as a library contract with
    flexibility to support whatever the project may need to use it for. Some day, we may
    identify enough common approaches to define our own configurable automatic build system,
    but not today. As I understand the question you posed, it is a matter of how automatic and
    fixed-function to make it today. What are your thoughts?" The agent answered that its
    question had been two — who owns the program that runs the compile, which this settles,
    and where the proving reads the code, which is the goal in either case — and put a
    contract: a library call that advances a goal as far as the rules go by the shape of the
    code and hands back what is left, fixed only where the intermediate language fixes it, the
    project's own program deciding the rest; built first for one program, `up`; no general
    compile command and no configuration format. "Agreed, proceed with the walk once main's
    fix lands". (The direction is the owner's, given with its reason. The contract and the
    points of the answer are the agent's, assented to in one line: checkpoints. When this was
    written the walk had proven `up`'s four ties from a claim whose proofs are `auto`, K
    accepting each, in files outside the tree; nothing of it stands in `v3/compile/`.)

33. *A tie is stated at a World.* The agent reported that walk, and that it had restated what
    a tie says: not that the code's outcome is the function's value for this outside, but that
    it is for any outside whose World is a given one — so that the World after a write or a
    call is a term over the World before it, nothing is rewritten by an equation between
    Worlds, and a callee's tie fits a call by matching. It said this changes how every tie
    theorem's statement is spelled, and asked: "Your recommendation for "At a World" sounds
    fine -- we can proceed with that." (An assent to a recommendation: a checkpoint. The two
    statements are one by definition, and a tie at an outside's own World is the tie
    `tie.shard` states. Under ruling 42 the World of an outside is a function of the
    kernel's interface that only the model implements; where it stands is not ruled.)

34. *What is derived from a claim is made again by a build; a function no other module calls
    may skip the middle form.* Given before rulings 31 to 33 and written here after them. The
    agent had said two things were open with the owner — whether the proof steps a tool
    derives from a function's claim are kept in the tree or made again at each build, its
    lean the second; and whether a function no other module calls may go from its meaning to
    its code with no low form between —: "The derived proof steps can be regenerated at
    abuild. A function no other module calls may skip the middle version." (Given without
    reasons: cheap to reopen. That "can be" is leave and not an order is the agent's reading.
    So the tree holds a CLAIM — a function's code and its tie's statement, the proof `auto`
    — and held no proof of it: `v3/compile/examples/up/up_claim.shard` is the first. Ruling
    41 extended the leave to a function other modules call. Ruling 62 ended it for the
    proofs of a claim, which are kept beside it and run again; what a build states of a
    meaning is still made again by each build.)
35. *A verdict is the word of whoever ran the check, and a project chooses how strong a word it
    needs.* The agent had put as open whose word the verdict on a claim is: a claim's proofs
    are made by the project's own build program (32, 34), so K's records of them reach a
    reader through that program's printing. The owner: "the way I see it, a check binary as a
    verified refinement of the kernel sources is the highest trust verifier we can produce
    with the current toolchain design. A hypothetical future project using shard can, of
    course, emit enough payload for said checker binary to produce a verdict over the entire
    program refinement, validating that requirements and refinements all hold as promised.
    Most projects, I suspect, won't need anywhere near that rigor. Allowing the build system
    to be completely managed by the project itself means it is able to establish its own
    requirements on what check tasks are necessary or not." (Given with its reason.) The
    agent answered with the levels it read in that, and the owner: "I think we are on the
    same page for this." The levels, in the agent's words: a build program that runs K and
    reports — a wrong proof is refused by K all the same; what a reader believes is the
    program's report and the native build of K inside it —; the build's checked terms
    written out and checked again by a stock checker, K and a reader of them, nothing of the
    project's; the same payload checked by K compiled with a proof that the binary refines
    K's source. The toolchain owes the means of the upper two — checked terms written out
    and read back — when a project asks for them: not built, and nothing checks a build a
    second time by default. Asked whether `up`'s ties written by hand may then leave the
    tree once `up`'s build program carries the rest of `up`'s proof in the same run — its
    end-to-end theorem then checked on the native engine alone, where both engines check it
    today —: "Yes for example programs, keep both-engine checks for the libraries." (So a
    proof kept in the tree — the rules, the lemmas about representations, the machine's
    model — is checked on both engines, and what an example program's build derives is
    checked where that build runs. Below the second level a document or a tool's output says
    that the build program reports K's acceptance, not that K accepts.)
36. *The compile system ends fully general and at the bar of no regrets against C; a model may
    fill in hard translations and proofs while the system is bootstrapped.* Asked where
    coverage stands and what compiling `shardfmt` takes, the agent described what the claim
    form reaches — twelve programs of about six functions, none of which creates data — and
    recommended, for the bulk, one translation by rule over a uniform layout of every value,
    proven once, with memory never given back. The owner: "I think we need to keep in mind:
    this needs to end in a fully general system that can achieve the 'no regret vs C' bar. An
    LLM is an acceptable tool extension for bootstrapping shard (use you or haiku to fill in
    hard translations or proofs) but the scheme must be applicable to programs far more
    complicated than the scope you described we handle today. That described scope is
    narrower than I had hoped, and I want to make sure you didn't design it to be that way
    indefinitely." (Given with its reason.) What it settles: the recommendation is
    withdrawn — it was the route of boxed values proven once, which the agent had put to the
    owner on 2026-11-24 and which the owner's answer then had put off the path ("my goal here
    is to have no regrets with using shard on a project versus c or rust, extending to
    embedded projects as well" … "Enabling the key representation changes that enable
    performant software is something the C lowering process can't achieve in how it is built
    right now (lists as linear memory is the top one in my mind)"; 19), and which the agent
    raised again without saying so —; and the producer's rule as the agent had proposed it, "a model writes a
    small claim, never proof text" (assented to in one word: a checkpoint), is the goal for the
    bulk and not a bound on the system. The agent had first read the words above as that
    rule's end, and the owner: "One point I want to clarify: 'a model writes code and a
    statement, never a proof' -- I agree that for the bulk of operations where we are simply
    using the llm as an absurdly overkill compiler, allowing it to complete the job without
    writing the proof is a worthy goal. Nevertheless, I expect many situations where a key
    complex lowering or kernel design may require a hand-written proof as part of the design
    to do something the normal pipeline can't." (Given with its reason.) Asked which kernel:
    "I meant 'kernel' as in a compute kernel -- a complex hand-tuned piece of x86 proven to
    match a high level function." So two kinds of work
    meet at a function's statement: a producer's claim, proven by the fixed step with no
    proof written, and a design whose proof is written out because the pipeline does not
    reach it. Not ruled: what marks a function as the second kind, and when a proof written
    out for one design is to become a rule of the pipeline.
37. *How memory is allotted is a library's, not the compile system's.* On a proposal for data
    a program builds — a region with a mark, nothing given back singly, a whole region reused
    by its holder, the need shown by one comparison at the entry — put with four decisions
    (who gives memory back; what is done when there is not enough; where a region comes from
    at the start; the stack of a recursion): "The one major reservation I have here is to
    ensure this is not baked into the core architecture of the compilation system we have
    been building. It looks like an adequate initial allocation scheme to build a library and
    initial proofs around, but it shouldn't lock us into this particular allocation scheme
    indefinitely. It seems reasonable if an agentic compilation process decides 'use the basic
    region allocation library in our lowered version so we don't have to reinvent it' but not
    if it takes up space in the core architecture of how to compile something with shard.
    Your earlier proposal to just use a box and heap system is another approach that may make
    sense in situations, but deciding to build a project in shard should not lock you to one
    or the other." (Given with its reason.) What it settles: a scheme for allotting memory —
    regions, boxes on a heap, another — is a library a lowering may choose, and no part of how
    shard is compiled; 24's answers, which read as what the compiler does, are the first such
    library's; and boxes on a heap, put off the path as THE layout of every value (36), are
    not put off as a library. Not ruled by it: the four decisions themselves, beyond that
    regions are "an adequate initial allocation scheme to build a library and initial proofs
    around"; and where the line between the compile system and a library runs in the files
    (the agent's reading, not the owner's: the statement of a tie, the intermediate language,
    the pass, the walk and the file's step name no representation and no scheme).
    Three questions put after it, each with a lean — mend first the one place where the
    file's step named a library's representations; a zero-filled segment declared in the
    executable as the first source of raw memory; a second way of allotting memory built
    against the same compile system before the tree —: "yes to all three, proceed with the
    file-step fix" (a bare assent: checkpoints; `DECISIONS.md`, "HOW MEMORY IS ALLOTTED IS A
    LIBRARY'S"). After the first library and its programs stood, put where a region's memory
    comes from as three options — a segment declared in the executable, a block the start-up
    reserves on the stack, or leaving it until a program needs a large region —: "We can
    defer the decision for now -- continue with the second allocation scheme." (a checkpoint:
    a region is words the start-up pushes until it is taken up again; the second scheme is
    a pool of blocks, said since ruling 47 as `v3/compile/lib/blocks.shard` has it,
    `DECISIONS.md`, "A POOL OF BLOCKS WITH A FREE LIST").
38. *The stack of a function that calls itself is shown by a proven bound and one check at the
    entry.* Released with "Good. Let's continue with recursion in the pass", and asked how a
    compiled program is to be shown to have enough stack for a function that calls itself and
    then goes on — each nested call takes more —, with three options: a bound that is proven
    for each such function and compared once, at the entry, with the stack the program's
    theorem says it assumes, a reserved status where it is short, no check at a call; a
    comparison the compiler puts at every such call, with no bound proven and the theorem
    weakened to "or exits with the stack's status" for inputs it does not name; or the
    kernel's guard page as for a C program, the theorem saying "or the process is killed".
    The owner chose the first, the option recommended to them: "Proven bound, one entry
    check". (A choice among options put, with no reason given: a checkpoint, cheap to
    reopen.) What it settles: no instruction tests the stack at a call, and a program's
    theorem says for which inputs it runs. Not ruled by it, the agent's choices in building
    it (`DECISIONS.md`, "A FUNCTION THAT CALLS ITSELF"): the stack is the process's own, and
    the theorem states how many words of it a start is assumed — no stack of the program's
    own, which waits on where a region's memory comes from (37); a call that may nest is
    marked in the intermediate code and a run counts only those; the bound is a term the
    claim's author states and the fixed step proves to fall. Put to the owner after it was
    built — the stack the process's own with the amount assumed stated in the theorem, calls
    that may nest marked, one figure of words a level for a module, and that a kernel giving
    less than the theorem assumes ends the process —: "Those choices for the stack option
    look good, and we can continue with the tree segment" (2026-12-06; an assent with no
    reason given: a checkpoint; and the release of the tree by name).
39. *The form a reader's meaning takes is a library's, and a client may write its own.* Asked,
    before the first program on a tree was built, how the meaning of a function that reads a
    text is to be written — through two helpers, the text's first byte and the text after
    it, with numbers compared, the form in which a reader had been proven with no proof
    written; or by a match on the text, which wants a further change of the fixed step, not
    built —, the agent's lean the first: "As long as a client program that needs something
    else is free to implement its own solution, I am good with your lean for how to implement
    the tree program. Proceed." (Given with its condition.) What it settles: `tree` is
    written in the first form, and that form is a LIBRARY's (`v3/compile/lib/text.shard`,
    with the lemmas of `scan.shard` stated for it) and no rule of the compile system —
    nothing in the walk, the statement of a tie or the brief asks for it, and a client that
    reads another way writes lemmas of its own (ruling 37's line, for a meaning's form as
    for a layout of memory). Not ruled by it: the agent's other choices in that program
    (`DECISIONS.md`, "A TREE BUILT AND READ FROM A TEXT").
40. *An executable is written only where its theorem rests on no assumption.* The agent had
    built a program and a library behind a view, each proven by its own build, and reported
    among its choices that a program built against a library whose code was wrong had been
    accepted — its theorem conditional on the library's law, a view's parameter — and its
    file written, so that a gate would have to run the library's build beside it: "The fact
    that 2 happened tells me we have a disconnect. How did we build a full binary where it's
    end-to-end check passed while a subcomponent of it did not have closing proofs? Why is it
    not a full end-to-end check?" And of the change then put to them — an executable is
    written only by a run in which K holds the file's theorem with no assumption left —:
    "Yes, go ahead and make that change". (What it settles: a tool that writes an executable
    is the end-to-end check of it. A build asked for a file of a theorem that rests on a
    view's parameter writes none and fails; the session that links a program and its library
    writes the file, after the link left no parameter — `v3/compile/claim_build.shard`,
    `lib_build.shard`, `DECISIONS.md`. Not settled: what spares a large library's proofs in
    each dependent's link, which makes them again. Whose word a written file's BYTES are,
    where K cannot evaluate the file's term, is ruling 55's.)
41. *A low form is a module's own; what crosses a seam is stated against the meaning.* The
    agent had published, of a library's function, one fact — where a string stands in
    memory, the call answers the count the meaning gives — with no low form, against the
    sentence of ruling 22, and laid out what followed from that. The owner: "Thinking though
    it, is there any real reason to use the low form at the interface? It's intended to be a
    step on the way to the full lowering, and any place that has it will also have a fully
    lowered version." The agent's answer: none it could find. A view hides a low form's
    body, so a caller could only ever chain its two laws into that one fact; of the two
    things a low form did at a seam, standing for the callee as a function is done for
    compiled code by the outcome of the callee's run, and being what a caller's own low form
    calls matters only to a caller that keeps one; and for compiled code the step on the way
    is the intermediate code. Then, of the ruling put to them — the low form is optional and
    internal, and the fact published at a module's boundary is stated against the meaning
    under a memory layout —: "Yes, let's rule that and update the docs". (It replaces the
    sentence ratified in ruling 22 and the middle of ruling 20's three levels as something a
    module shows, and extends ruling 34's leave to a function other modules call. Where a
    low form stays worth keeping is inside a module: a loop's argument made once between two
    functions, for two implementations to share. Said to the owner as NOT tested in this
    form: hand-written machine code as a library's function — `write_all`, the one such
    function of the build-proven programs, has its answer written by hand as a function
    over words and memory —, and a hand-proven caller that keeps a low form of its own and
    calls a library. Not ruled by it: that the answer of a compiled function called from
    outside is its run's outcome, taken by classical choice — the agent's, put to the owner
    with what follows from it (`DECISIONS.md`) —; and what becomes of the six modules
    written in the form before it, `dot`, `sqdiff`, `gap`, `addto`, `both` and `total`,
    which the agent proposed to leave until a build-proven program shows what each shows:
    ruling 51 retired them.)
42. *The kernel stands behind an opaque interface at the level of system calls; a platform
    function is a library over it.* Asked which routes run a program for real, the agent had
    answered that a program on the modelled World of ruling 29 is run by no engine against a
    kernel. The owner: "This makes me think we should rework things somewhat. The whole
    point of the model is to be able to talk about "what this does, assuming the kernel works
    like x". It sounds like, the way it works right now, applications are calling directly
    into the ordinary shard model of the kernel rather than at an opaque kernel interface we
    can assume behavior of. What are your thoughts?" The agent agreed, named its own lean at
    ruling 29 as the fault, and proposed: one kernel interface as a view — a World no
    program sees into, a small set of calls at the level of system calls, and laws that
    state what the kernel is taken to promise, in the form of ruling 28 —, with two
    implementations: the model, which proves the laws and is linked for a binary's theorem,
    so that the theorem still rests on no assumption (ruling 40); and the host in the
    engines, where the laws are the stated trust. `write_all` and its like become ordinary
    library functions over the calls, run by the engines and compiled like any function.
    The owner: "Fresh context to do this right. Agreed with the overall proposal -- I see us
    building our own platform libraries over time, using an opaque syscall interface as
    described. Let's proceed with that test." (Chosen because a theorem about a program then
    names the kernel's laws it rests on; an engine can run the same program against a real
    kernel, where nothing can stand in for a function defined on a record; and a platform
    function is written and proven as any library is. Set aside: ruling 29's first option as
    built. Its "no axiom" is kept — the model proves the laws. BUILT IN THE TREE, after four
    tests outside it, on the owner's "Good. Let's land this and update the tree's programs.":
    the view `v3/os/world` — the calls `sys_write`, `sys_read`, `sys_open` and `sys_exit`,
    and a World that shows what a process has written, what a file holds and what an open
    descriptor has yet to give —, the model its implementation, every law proven of it;
    `write_all` and `read_all` ordinary functions over the calls (`v3/os/write.shard`,
    `v3/os/read.shard`), compiled as loops over ONE piece of code written by hand for every
    system call — six instructions —, each loop's code tied to its library function by a
    build with no proof written, the walk taking a call by what it answered; the two a
    module behind a view of its own (`v3/compile/plat/io`); and every program of
    `v3/compile/examples` a function on that World, its theorems resting on the views' laws
    as parameters until the session that links checks the views' directories and leaves
    none — the session that writes the file (ruling 40). Of two programs what is written is
    proven from the calls' laws with no model named (`say_says.shard`, `show_says.shard`).
    The hand-written loop of ruling 28 and the World record of ruling 29 are gone from the
    tree. What the kernel is taken to promise of `open` and `read`, and the form of a file
    of several modules, were chosen by assent (`DECISIONS.md`: "What the kernel is taken to
    promise of `open` and `read`", "The form of a linked file", "The landing of the kernel's
    view"). Not ruled: how a view comes to have a second implementation, the host's — the
    loader takes one, from the view's directory —; where the model's part of the interface
    lives, the World of an outside, which names the x86 model's state and which a host
    cannot implement. So a program an engine runs is not on this World (`OPEN.md` §2).)

43. *The kernel is written on the library; a build omits what its check checks; the Rust
    reader reads what the loader gives a program.* After a survey of where evaluation time
    goes, on the toolchain's text as lists of integers and K's own helper functions: "This
    is less for performance and more for investing in the core constructs that make up the
    shard project." … "Having the kernel start depending on our standard library is
    something I think we should consider doing now, for that same reason about investing in
    the system. The way I see it, the kernel source is a declaration of what logic is
    required to manipulate, check, and evaluate shard. What that logic is written in only
    matters for how easy it is to maintain and how useful it is -- and having it use our
    standard library is a good dogfooding point if nothing else. Furthermore, defining
    things like String there means we can have both a common definition library to pull
    from as well as natural hooks for if we decide to have some shard evaluation processes
    pull automated representation changes". (Given with its reason.) On three questions put
    with a lean each — whether text is Init's `String` or a type of the library's own; K's
    sizes; whether the Rust reader is to learn functions that take a function, the agent's
    lean being no —: "1: yes, we can use Init's String. 2: I lean that Nat is the natural
    tool for sizes anyway, assuming our various implementations of that are robust (and not
    using peano numbers). … 3: I feel that K should be free to use the full shard program
    syntax. I am happy to continue expanding the rust bootstrap implementation such that it
    can implement that. I don't mean to allow for unrestricted use of lambdas -- we should
    maintain the same first-order requirements there as we have established for ev.shard.
    Anything ev.shard runs is something the rust boostrap should learn to do eventually."
    (The third given with its reason and against the agent's lean; it is ruling 10's.) And
    of a build's load, which passes proofs over (`--unchecked`) and had been built to refuse
    a function with a proof written in its body: "I was under the impression it would be
    implemented such that definitions that used theorems etc would still be imported and
    used, since they still contain a valid program once erased." … "Omitting the checked
    systems when bootstrapping the checker is valid so long as those checks are validated
    elsewhere for that source. My intent was that we could cut the slow validation passes
    when we are suffering from bootstrap inefficiencies, and so long as that source was only
    the content we were already checking in our CI the omission was harmless." (Given with
    its reason.) What it settles: K's sources may call the library (`v3/std`); text is to be
    Init's `String`, the library holding its operations; sizes are to be `Nat`; the Rust
    reader is to read every form the loader gives a program, first-order at run time as
    rule 8 has it; and a build's load passes over whatever the load of the same source
    without the flag checks. Built of it in the tree: K's `append` and `reverse` are Init's
    `List.append` and `List.reverse`, their programs the library's — a pilot the owner
    released by name, "Yes, you have permission to start the pilot" —, K importing the
    library's list file whole; a build's load reads a function that writes a proof as
    its program and a supplied `realize` as its body's; and the Rust reader and a build's
    load read a function that takes a function, each instance from the function's source —
    released as "step 1" of the three then left: "Yes, go ahead with step 1" (a go-ahead
    with no reason given: what was chosen inside it is the agent's, `DECISIONS.md`,
    Programs and the back end) —, with two of K's helpers the library's `List.map` at an
    accessor, so that K itself runs through that reading; and a list's length is Init's
    `List.length` in every toolchain source, the helper file's own gone, the indices and
    counts K's data carries are `Nat`, and K's own files take an element, a prefix and a
    suffix of a list by Init's `List.get?Internal`, `List.take` and `List.drop` — what
    the owner released as "Good. Merge search and let's continue with the list helpers."
    (an assent to a stated plan: a checkpoint), the last for K's files alone at first.
    The facilities' calls of the helper file's `nth`, `take` and `drop` indexed by
    integers of the facilities' own data, and the agent, asked for its lean, would have
    waited; the owner: "Let's proceed with the rest of the toolchain's list indicies
    now." (A direction, given without reasons.) So the indices the facilities hand a
    list are `Nat` at their source, the program trees' among them, every toolchain
    source calls the library's three functions, and the three helpers are gone. Of
    text: the agent had measured that a load which cites one of Init's functions that
    DECODE a text checks Init's UTF-8 theory again, 13 to 15 seconds each time, and
    recommended that the toolchain stay off them, a text from input bytes made by a
    path of the library's own. The owner: "On the expensive half vs a shortcut -- I
    would only accept the shortcut if we expect no regret from doing so. Needing to add
    the proof complexity of the verifier to the kernel module check is cost that is
    amortized by our cache system, and if it ends up with a system that is more easily
    refined and proven to performant low level implementations, then that is what I
    expect matters." (Given with its reason; the agent withdrew the shortcut — its
    meaning of a text from bytes is not what code that validates in place refines, and
    Init's is.) So the toolchain's text is to go by Init's own functions on both
    sides; and of how Init's loops, which index a byte array, are to run where a byte
    array is a list — as written, a `String` made only of the pieces a scanner cuts
    out and never of a whole file; a linear program proven equal to the loop; or a
    buffer in the engines —, the first, the agent's lean: "Agreed with your lean on the
    choice -- proceed with stage 1 on that basis." (An assent to a stated lean: a
    checkpoint.) Built of it: the library's programs for Init's text functions, those
    that build (`v3/std/string.shard`) and those that decode (`v3/std/utf8.shard`:
    a text from bytes by Init's validator, a text's characters, its length), each held
    equal to Init's definition by K; and `(= s t)` at two texts read as Init's decision
    by the load that checks, a build's reading and the Rust reader, a character and a
    32-bit word each its number at run time. The Rust reader, which is trusted, was
    edited in two places for that — a row type's name added to a list, and `=` at two
    texts read as the call of `String.decEq` —, where the agent had described a change
    of the elaborator and the erasure alone; reported as a departure, and the owner:
    "Good -- the rust change is fine." (An assent with no reason given: a checkpoint.) Of
    what a load pays for Init's proofs: the agent then found that the reading of programs
    alone, which a build reads the toolchain by, checked Init's UTF-8 theory as the load
    that checks does — what a file names of Init was fetched through K, proofs and all,
    whatever the flag —, and put three options: a build's read takes a theorem of Init by
    its statement and passes its proof over, the load that checks checking everything as
    before; a record kept of the declarations of Init a load has checked; or leave it and
    pay at each load. The owner: "Skip Lean's proofs in a build's read, and start the
    printer pilot". (A choice among options put, with no reason given: a checkpoint.)
    Built of it: under the flag a theorem of Init reaches K as the axiom of its name and
    type — a declaration K admits by its own rule for an axiom; nothing of K changed —,
    K's closure of axioms names it on whatever rests on it, and the loader's policy
    permits it in a load that reads programs alone and in no other; the constants K
    computes on directly are fetched whole there too, K comparing a pinned closure kind
    for kind (`KERNEL.md`, "How Init gets in"). That mechanism is the agent's, reported
    to the owner with the build. Of the load that CHECKS: the agent then proposed to put
    Init's validator of a text behind a view, so that a kept check would hold its proofs,
    and the owner: "Putting it behind a view sounds like a narrow patch over a more general
    issue" — that a proof is checked again by every load that can see it —, and, releasing
    a survey of that: "The Lean Init may make sense to be a special case due to the lack
    of view points in it specifically, but I will also entertain options that place the
    cache at different points. The design where we cache at module boundaries was driven
    by initial investigation pushing us away from more comprehensive options." Measured
    for them: proofs are four fifths of a library's checked load; Init's are most of a
    small file's and a seventh of a program's. Put with it, for Init: a load that checks
    takes a theorem of Init by its statement, as a build's read does, and its records
    state the theorem's own axioms in its place; under one of two licences — none beyond
    the belief in the export a load already holds, or a record that the replay passed on
    this export, the agent's lean. The owner: "L2 -- proceed." (A choice among options
    put, with no reason given: a checkpoint.) Built of it: `v3/t0_full.sh` writes the
    record beside the export; where it stands a load that checks hands K the axiom of a
    theorem's name and type and states, in the theorem's place, the axioms Lean's own
    closure lists for it, so that its records are those of the load that checks every
    proof; `--init-whole` is that load, and CI's check of the toolchain's sources runs
    under it (§4). The agent's, in building it, and reported as departures from what it
    had put: what a load reads whole whatever it takes by statement is a fixed set
    fetched first — the constants K computes on directly, the definer's kit, the three
    axioms — and not every theorem that concludes in accessibility, which would have made
    what K computes turn on the order of a load's files; a record's axioms stand in the
    order of their names, where they stood in the order K met them; and a load compares
    the byte counts the record names, the hashes being compared by a script before it.
    Reported with them: each of CI's jobs builds its own export and held no record, so
    every load of a pipeline still checked every proof; and asked, whether the replay's
    record is to be carried to the jobs that run the suites through the runner's cache.
    The owner: "yes the CI's jobs can go by statement too, and the three departures are
    fine." (An assent with no reason given: checkpoints, the departures with it.) Built
    of it: the `replay` job keeps its record, and a suite job puts it beside the export
    it built where the record names that export's and that oracle's byte counts and
    sha256 (§4; `KERNEL.md`, "Build and gates"). Put to the owner with the build: in CI
    a hash then stands for the identity of the export between two jobs, where `SHAPE.md`
    §5 turns down a hash as an authority — keep it, the agent's lean, or carry the export
    itself by the cache, so that a suite reads the very file the replay read. The owner:
    "We can keep the sha256 as the link." (An assent to a stated lean: a checkpoint.) The
    agent's, not put as a choice: that a pipeline which is not a push's uses no record.
    Of symbols as text, the first of the toolchain's sources to go: with Init's theorems
    by statement a checked load that holds symbols so costs half a second more, where it
    cost eighteen, and the view of the validator was dropped. Put to the owner as three
    points with a lean each — the symbol file calls Init's validator of a text directly,
    with no view of its own; K's sources then call that validator through the library,
    and `String.append` and `Nat.repr` for the names K composes itself, so that §4's list
    of the library's programs K calls and the table of facts the Rust reader goes by grow
    with them; and a name whose bytes are no UTF-8 is a read error in a source file and a
    malformed record in Lean's export, with nothing standing in for it —: "Your leans on
    those three points look good, let's proceed." (An assent to stated leans:
    checkpoints.) Found in building, and put to the owner before a symbol's field was
    changed: 27 places (25 by a later count) hand the maker of a symbol bytes that one
    of the toolchain's own printers built — the source a `derive` writes, a printed name
    cut or joined, a
    search's message —, in code that has no way to fail, so that "nothing standing in"
    cannot hold there until those printers give text. Three options: a spelling that
    reads back — bytes that are UTF-8 are the text they spell, any others a mark and
    their numbers, so that no two byte lists make one symbol —, kept until the printers
    are converted, the agent's lean; every printer converted in the same landing; or a
    way to fail threaded through each of the places. The owner: "This works -- land with
    the reversible spelling." (An assent to a stated lean: a checkpoint.) Built of it: a
    symbol is its text, a `String` (`v3/kernel/sym.shard`), made of other symbols' texts
    and, of bytes from outside, by Init's validator, at which the reader and K's import
    refuse; the names K's pinned references carry are literals; and the spelling for
    bytes a printer built stood in the public data, in a file that no file of K's
    imports, until the facilities' printers gave text: it is gone (ruling 68).
    Of how a text is cut — a suffix dropped, a prefix tested, a name split —, which the
    rest of the facilities' text waited on: the agent surveyed Init and put three options
    — only Init's functions of a plain signature over positions and slices, each given a
    program by the library, its lean; those and Init's functions over a pattern class
    (`startsWith`, `endsWith`, `split`), by rows for the pattern classes in the fixed
    table of instances and in both readers of programs, the Rust reader, which is trusted,
    among them; or no function of Init's, a text decoded, cut as a list and encoded
    again —, and with them two more, a lean each: digits read by a fold of the toolchain's
    own and not by Init's `String.toNat?`, which takes `1_000`; and a command-line
    argument as text, one that is no UTF-8 a usage error. The owner: "1: Also Init's
    pattern functions. Otherwise: agreed with your leans. Let's continue." (The first a
    choice among options put, against the agent's lean and with no reason given: that
    toolchain code calls Init's pattern functions by their names is the owner's; how such
    a function comes to have a program, and what the trusted reader learns for it, is the
    agent's design and is put to the owner before it lands. The other two assents to
    stated leans: checkpoints.) The first was set aside when its design was put: a text
    is cut by functions of the library's own (ruling 58). The other two are built: a
    command's arguments are texts where its entry takes them, one that is no UTF-8 a usage
    error (`v3/std/host.shard` `args_text`), and a flag's number is read by the
    library's `String.toNat?`, a digit or more and nothing else.
    Not ruled: what spares the libraries' own proofs, the four fifths (`OPEN.md` §3). Not
    built: a package, a structure of functions passed to a function; a literal's value
    as a `Nat` (no size, by the agent's reading of "sizes": put to the owner as a step
    of its own, not ruled); the rest of the helper file's functions in the library;
    K's own files on `String` beyond the symbol file: of the facilities (`v3/meta`) the
    text that no bytes reach is — one printer first as a pilot (the canonical text of a
    program, `v3/meta/dump.shard`), in the order the agent said with those points, then
    every place found by following values —, and so are a command's arguments and every
    path, bytes made text at a boundary that refuses and a path cut by the library's
    functions (`DECISIONS.md`, Programs and the back end); and K's own printers and the
    source tree's writer give text (ruling 67); and a refusal's message, a record's and
    the lines of the facilities' view are text, a symbol's text is cut by the library's
    functions and the import reads a string of the export as a text (ruling 68); whatever is
    raw input is on bytes (`OPEN.md` §3). Said to
    the owner with
    the last answer and left as the trust it is: the check a build omits is run by the
    checker built from the same source (§4).

44. *What a tool makes is named by nothing an author writes, and it is made as trees, not as
    text.* The agent had built the step that makes the lemmas of a type's layout as a program
    that wrote a file of source text, and a claim written by hand cited the lemmas and called
    the functions that file held. The owner, on reading it: "I don't like that the generator
    seems to be emitting strings. I should have been checking earlier steps for this, but why
    isn't this using the standard metaprogramming approach of using the shard kernel as a
    module?" (Ruling 31's, held to a generator.) And of what a tool may make at all: "exactly
    what we are generating, if and how we are persisting it, and what its role is in a
    compiled program is something that we really have to get right. One principle we have
    been working with so far is how written shard files never depend on a definition written
    in a sidecar file, that way the engineering only goes one way. The agent sketches the
    structure and the scene, and the missing definitions get filled in the blanks. This
    generator goes the other way, but for reasons that seem valid on the surface. The other
    approach that I can see working well in shard is when structures are completely
    autogenerated, and you never need to reference a generated structure with hand-written
    code. We can also have spans that are entirely defined by the build program execution --
    synthesizing and structuring shard definitions to complete the build process." (Given
    with its reason.) What it settles: ruling 21's rule holds for whatever a tool makes and
    wherever it is kept, not for a sidecar alone; what a tool makes is an answer to a blank
    the source states, or a structure made whole that no hand-written code names, or a span
    a build program makes in its own run; and a program that makes shard passes source trees
    and checked terms, never text read back. The generator is not in the tree; in its place
    a layout is said as data, with nothing made for a type (`DECISIONS.md`, "Types of a
    meaning's own"). The agent's reading and not the owner's words: that a name which follows
    from a source form of fixed shape — a `fn`'s equations, a `derive`'s functions — is the
    source's and no tool's choice, and so may be cited (`CLAUDE.md`, the first habit).

45. *A lambda passed as a function states its result; a call is typed by what its arguments
    state.* The agent had built the reading of a function that takes a function (43) with the
    type arguments of such a call, and the result of a lambda passed to it, worked out in the
    order the type-checker reads a call's arguments in — an order then written three times, in
    the type-checker, the loader's reader and the Rust reader —, and put two options to the
    owner: that order kept, which it then recommended, or the language changed so that the
    order cannot matter. The owner: "On the open question, I lean towards the second if you
    think that would lead to a cleaner language overall. As the agent who will be using this
    language, do you think it matters which way we end up?" The agent answered that for
    writing it hardly matters and for the language it does — what a program means would be
    stated with no mention of the type-checker; the Rust reader, which is trusted, would no
    longer be held to the habit of a component that is not; that habit had been changed twice
    the month before; and "explicit over automatic" is §5's —, and changed its recommendation
    to the second: a lambda passed to a function in a program states its result type, as a
    `fn` does, and both readers drop the type-checker's order; the short form stays for
    proofs, where nothing reads it without type-checking. The owner: "Agreed, let's do it."
    (A lean given with its condition, then an assent to the recommendation made on it: the
    direction is the owner's; the design inside it is the agent's, `DECISIONS.md`, Programs
    and the back end.) What it settles: in the body of a `fn` or a `realize` a lambda that is
    a function at run time is written `(fun (BINDER…) RESULT BODY)` and refused without its
    result; a template's call is at the type arguments its arguments STATE, in no order, and
    what states none — a numeral, a comparison — is read at them (rule 24: a lambda's result
    is among the types a source states). Said to the owner with the recommendation and left
    as it is: a numeral still takes its type from where it stands; that this rule reads every
    accepted program as the type-checker does is argued, and held by the comparison of the
    programs, not proven. Not put to the owner one by one: that a `def`'s value and a lambda
    that binds a proof keep the short form; that the type-checker keeps an order of its own
    for everything else, and can refuse a call the rule reads (`OPEN.md` §1).

46. *What scaling memory takes: code that does not allot comes first, and a limit of the
    system that forces a program's shape is lifted, the worst first.* The proven lexer took
    six mebibytes of room for a file of sixteen kilobytes, and the agent had put two ways to
    report running out. The owner: "For the memory issues, let's focus on what we expect
    this to need long term. What will it take to scale this to actually useful programs?
    The workarounds you listed sound like they would work for the immediate problem, but not
    that much further." And, a week on: "Take a fresh look and lay out your opinions on the
    subject." The agent measured — the unproven formatter allots 460 bytes a byte of input
    and the checker eighty parts for each it holds live; the proven lexer 150 a byte read —
    and put a ranking: (1) the lever is code that does not allot: each of the lexer's
    allocations a byte was forced by a limit of the compile system; (2) a rule for proving
    WRITES IN PLACE is what the rest hangs on, and v3 has none; (3) regions stay the default
    way to give memory back, several at once, with what is live copied out — counting later,
    no tracing collector; (4) running out as a declared failure is the default, a proven
    bound the upgrade; (5) where memory comes from is plumbing every one of these needs —
    and an order: the lexer rewritten as a C program has it; the rule for writes in place
    tried on the pool's program before the parser; memory from the kernel and the failure
    outcome when the parser needs them. The owner: "This matches my notions, and I agree
    with rewriting the lexer first. I expect it was forced into the shape it has now by
    limitations in the system, and it is reasonable to focus on the worst of those first."
    (The ranking by an assent with no reason of its own: a checkpoint, cheap to reopen. The
    first step given with its reason.) What it settles: the lexer's code is rewritten dense,
    and where a limit of the compile system forces a program into a shape, the limit is
    lifted — the worst first — and not worked around in the program. Built of it: a tie
    split several times in a row, a test of the meaning that the code did not make settled
    by what the branch knows, lists as linear memory, and the lexer on them with nothing
    allotted a byte read (`DECISIONS.md`, "The lexer as a C program has it";
    `v3/compile/README.md`). Not released by it: the rule for writes in place, memory from
    the kernel, a failure in a tie's outcome — each a step of the order, to be released when
    it is come to —; and what the agent chose inside the first step was not put to the
    owner one by one. The second step, the rule for writes in place tried on the pool's
    program, was released on the first's report: "Good, let's start with step 2" (a bare
    assent: a checkpoint); its form and its place are ruling 47's.

47. *A discipline for memory that code overwrites is a library's; the proof step names
    none.* As the second step of ruling 46 the agent had built a rule for writes in place in
    the form of separation logic — a range of memory described as pieces that lie apart, and
    one lemma for a store whatever the rest is —, had the pool's two operations, a block
    taken and a block given back, proven by it with no proof written, and had put it as a
    file of the compile system that the proof step named; the test that holds ruling 37's
    line failed on it, and the agent asked whether to admit the file there. It put three
    forms: that one; facts about the whole memory with a stated footprint each; each library
    for itself, as before. The owner, of the form: "Form A sounds good." (An assent with no
    reason given: a checkpoint.) And of the place: "For where it lives, I would ask for due
    consideration on the shape of what we want to build, and where this makes the most
    sense. Like the earlier ruling on memory layout libraries, my default position is that
    stuff like this should not be built as an assumption in the compiler when it can be
    reworked to be one of many libraries that do the same. As always, I am one step removed
    from what you have built, so I lean on your judgement for what makes the most sense."
    (Given with its reason; the judgement left to the agent.) What it settles: how memory
    that code overwrites is described, the lemmas of it and what is built on them are a
    LIBRARY (`v3/compile/lib/own.shard`, `own_at.shard`, `blocks.shard`), one of any number
    a project may choose among, as a layout and a way of allotting are (37); the proof step
    names no such library and the test of the line stands unedited. The agent's judgement,
    not the owner's words: what stays in the proof step is a mechanism of its own that names
    nothing — a fact made of pieces is read and not searched, a piece is opened before a
    statement, the fact goes over a store by one lemma —, taking a library's names from a
    project's kit as it takes a library's own rules of a call (`walk.shard` `tie_pieces`;
    `lib/own_kit.shard`), and doing what it did where no names are handed over; and that a
    second library "that does the same" is one whose facts have that shape — a range, a
    memory, pieces under a connective, a piece's last argument its address — and which
    brings the lemmas of those shapes. Not ruled: the agent's choices inside the form
    (`DECISIONS.md`); a library whose facts have another shape, which this mechanism does
    not serve and no consumer has asked for.

48. *Memory from the kernel: what the kernel is taken to promise of `mmap`, and that the
    request is to be compiled code's, of a size it computes.* The third step of ruling 46 was
    released on the second's report: "Let's keep going with 3." The agent split it in two —
    running out of room as a failure the code declares, which it read as agreed by
    `COMPILE.md` §6 and built as a trial without asking; and memory from the kernel — and
    put two decisions of the second. Of what the model takes the kernel to promise of `mmap`
    — it fails with an error, or returns the address of a new range of the size asked,
    readable and writable, that overlaps nothing the process has, or ends the process;
    nothing said of what the new memory holds; and the model not covering a kernel that
    grants a range and ends the process when a page of it is first touched —: "1 sounds
    fine." (An assent to a stated lean: a checkpoint.) Of where the request is made — in the
    start-up, with a size fixed in the file, the agent's lean for now; or from compiled
    code, with a size the program computed, which the agent said needs the proven core to
    allow ranges that appear during a run —: "For where the request lives, having the mmap
    size fixed sounds very temporary and it would be better to aim for the latter approach
    from the beginning. Where are the major complexities?" (Given with its reason, against
    the agent's lean.) What it settles: the request is not built into the start-up with a
    fixed size as a stage; the form is the one in which compiled code asks, for a size it
    computed. Not ruled: the way a range granted during a run becomes one that proven code
    may use; nothing of it is built.

49. *The mapped ranges are the processor's state, the kernel's calls change them, and the
    intermediate machine carries them as state.* On the point ruling 48 left open the agent
    had put stages in which the ranges a process may touch were recorded a second time, with
    what is outside the process, and a proof saw only that at least a given set was mapped.
    The owner: "Let's keep discussing this, because it is a critical point to get right.
    Virtual memory is a core part of x86 and other modern architectures, and whether or not a
    given memory access is valid is anchored in the machine model we are using. That mmap
    interacts with it is one of the axioms tied into the x86 and Linux models used together.
    I admit that there are viable shortcuts that would let us build shardfmt with much less
    groundwork, but I would rather focus on the system we need beyond that. Given the overall
    project goals, what are your thoughts on the best way to arrange this?" (Given with its
    reason.) The agent withdrew the stages — a form into which memory given back could never
    fit — and put an arrangement: the processor's model holds the mapped ranges and their
    permissions as it does, a process's view of paging and not the page tables; in the
    kernel's model `mmap` adds a range to them and `munmap` removes one, the kernel's answers
    to such calls an input of a run that a program's World does not show, since a program's
    meaning never asks for memory; the intermediate machine carries memory and the mapping
    as state, a call of the outside may change both, and it knows nothing of `mmap` — a
    target whose memory map is fixed is the same core —; what a function does to the mapping
    is part of what it publishes, as with memory and the World, the forms of a tie that
    exist meaning "left as it was"; a fact names the mapping it is about, so none outlives a
    range given back; and memory from the platform is a library behind a view, with the
    libraries that allot over it. With it three decisions, a recommendation each: new memory
    holds zeros — where ruling 48's promise said nothing of what it holds, which a model
    cannot leave unsaid once a range can be given back and granted again —; the sentence of
    the seam's statement (`COMPILE.md` §5; ruling 20) changes from fixed data ranges to the
    ranges a call is entered with and those it leaves, its wording to be put to the owner
    before it replaces the agreed text; and `munmap` is in the first build, for a test — a
    function that maps memory, uses it and gives it back, its caller's proof unchanged —
    though no program needs it. The owner: "I think I agree with this, but one more
    verification pass: are there any common memory use patterns that would be impractical
    with this arrangement?" The agent's answer: none of the common patterns of code with one
    thread of control; three kinds want a design of their own — behaviour a specification
    ties to memory running out, memory that changes without the program or whose access has
    an effect (memory shared with another process or thread, a device's registers), and a
    fault used as control flow —; growth in place, part of a range given back, a range
    reserved and committed as it fills and a file mapped to read each want one more rule of
    the kernel's model, built when a program needs it; and a correction of its own claim — a
    function that comes to allot can fail, so its published fact changes with its callers',
    whatever is said of memory —, with a lean: that a module publishes "may end early with
    the declared status" by default and "never fails" as a stronger promise. The owner:
    "Agreed, go ahead and start the first test". (The arrangement stands on the reason given
    first. The three decisions and the lean were recommendations assented to in that word:
    checkpoints.) Not ruled: anything for the three kinds of use named. The wording of the
    seam's sentence, and how the processor's state holds a range the kernel granted, are
    ruling 50's.

50. *The processor's state holds the ranges the kernel granted in a list of their own; the
    seam's sentence.* The second test of ruling 49 had passed with one list — `mmap` added
    to the ranges the process was started with —, and the agent reported that the
    processor's proofs rest, in about 130 places, on the mapped ranges being the same before
    and after a function's code, which fails once a compiled caller uses an allocator that
    maps memory and keeps it. It put two options: A, one list, the proofs' invariant
    restated as "the ranges not granted on request are the same" and the frame laws and
    hand-proven contracts redone; B, its recommendation, two lists — the ranges the process
    was started with, which never change, and the ranges the kernel has granted since; an
    access must lie in one range of either, and code is fetched only from the first —, said
    with its cost first: B changes the processor's record, which the arrangement of ruling
    49 had said stays as it is. And the sentence of the seam's statement, as ruling 49 asked
    before it replaces the agreed text: "The code at this entry is called by the convention,
    with room for k words of stack. Its ranges are the data ranges and whatever the kernel
    has granted the process so far. Take any memory that the machine's memory agrees with on
    those ranges. Whenever the answer — on the arguments, that memory and those ranges — is
    a word, a memory and ranges: the code returns with that word; what the kernel has then
    granted the process is as the answer's ranges say; the machine's memory agrees with the
    answer's memory on the answer's ranges; every byte of the process's own ranges outside
    the data ranges and outside the k words is as it was; and the registers a caller keeps
    are as they were." The owner: "B, and the setence seems right. Let's proceed." (An
    assent to a recommendation and to a wording, with no reason given: checkpoints.) What
    it settles: the processor's state is `segs` and `maps` (`v3/models/x86/x86.shard`), and
    the sentence above is `COMPILE.md` §5's. Not ruled by it, the agent's choices in the
    kernel's model, listed in the same report with "say if any should change" and answered
    by no word then (ruling 52's assent is to them): that `munmap` may fail or end the
    process; that an answer which names no range a kernel may grant counts as "no memory";
    that the model has a rule only for whole pages of new memory to read and write and for
    the whole of a range it granted; and that a program which asks for memory may be ended
    by the kernel, which its file's theorem then says (`DECISIONS.md`).

51. *The six modules of the earlier form are retired.* The seam's statement of ruling 50
    was built and the pass proven to it; every program whose proofs a build makes went
    through with its claim as it stood, and the two older programs proven by hand, `calls`
    and `argsum`, were ported. The six modules written before ruling 41 — `dot`, `sqdiff`,
    `gap`, `addto`, `both` and `total`, each publishing a low form — did not load on it,
    and the agent put two options: port them — hours of proof by hand over some
    twenty-five files, and a choice with it, the hand-written `dot`'s contract in the
    machine's model asking that its buffers lie in the ranges a process was started with,
    where the seam now lets a caller hand it a buffer in memory the kernel granted —; or
    retire them with their seven test scripts, its recommendation, said with what goes:
    a hand-written function other than the system call's code at a seam, and the law of
    what a writer leaves alone in the earlier form. The owner: "Retire the six older
    modules and their tests". (A direction with no reason given: a checkpoint.) What it
    settles: the six directories and the seven tests are gone from the tree, and with
    them what nothing else used. Said by the agent only after the answer, and so not
    weighed by the owner: `dot` was also the second program of `COMPILE.md` §8's first
    build — a sum of products over two buffers, from its definition over lists to its
    file's exit status —, and the tree holds no program in a low form after it; and the
    two tests of the modules were the largest consumers of the loader's link from the
    command line and of a view's signature that takes evidence, which the loader's own
    pins hold.

52. *What the agent chose in building memory from the kernel stands, and the branch is
    merged.* With the report that the branch's pipeline had passed, the agent listed what
    waited on the owner's word, numbered: (1) the merge of `compiler` into `main`; (2) that
    the second program of `COMPILE.md` §8's first build is no longer in the tree as that
    section states it, with "say if you want one rebuilt in the current form"; (3) three
    choices of its own — `tie_g.shard` and `x86/file_or.shard` counted among the compile
    system's own files in the test that holds ruling 37's line, which it had edited for
    them; the test of `scratch` requiring that a real kernel refuse the page under some
    limit on a process's address space; and `ownf` among the programs of the sweep —; (4)
    the model's `fresh` renamed `grantable`, for a collision with the heap library's name
    (ruling 11), and the choices in the kernel's model that ruling 50 lists as not ruled.
    The owner: "Agreed with 1 through 4." (A bare assent: checkpoints, each cheap to
    reopen.) The agent's reading of the assent to (2), which had put a question and no
    option: that the section stands as it is written now; whether a program of that shape
    is built again is not ruled.

53. *A file of unknown size is read by fixed requests into memory that doubles; what the
    platform's memory module publishes.* The step after ruling 51's was put as "kernel
    memory's first real user": the formatter's lexer reading a file of any size, where its
    meaning had read at most 118,000 bytes into a room fixed in its file. The agent
    reported that how a file is read is part of a program's meaning — a meaning is a
    function over the system calls, and each `read`'s count is in it, so the code makes the
    calls the meaning makes — and put two decisions. A, how a file is read whose size is
    not known ahead: (1) a fixed count a request until the file ends, into a buffer that
    doubles — a new range asked of the kernel, the bytes copied, the old range given back
    —, its recommendation: no new promise of the kernel, a byte copied about once more at
    most, good later for standard input and pipes; (2) the size asked of the kernel first
    — a new promise in the model, by `fstat`, which writes a record of 144 bytes into
    memory, or by a seek to the end and back, for which the model's open file would
    remember its place — and wrong for a pipe; (3) both, in that order. B, the sentence of
    what the platform's memory module publishes, ruling 49 having said that memory from
    the platform is a library behind a view and a meaning never asking for memory:
    "Asking for n bytes, at any ranges, one of three: the call returns an address. The
    process's ranges are then one new range at that address (n rounded up to whole pages,
    to read and write), followed by the ranges it had. The new range holds zeros and
    shares no address with what was mapped. All other memory and the World are as they
    were; it returns 0 and nothing has changed; the kernel has ended the process. Giving
    back a range the module granted, one of three: the ranges are then without it and
    everything else is as it was; the call reports failure and nothing has changed; the
    kernel has ended the process." — with two choices named inside it: a failure is
    returned to the caller, which decides to exit, where the module could exit itself;
    and the ranges are named exactly, where "at least what you had" is the form ruling 49
    turned down. The owner: "A: agreed with option 1, B: that looks fine -- Let's
    proceed." (Assents to a recommendation and to a wording, with no reason given:
    checkpoints.) Said with it as the agent's scoping and answered by no word: the
    lexer's tokens and lines in one request of the size its proven bound gives, a growing
    allocator left until the parser needs one; a form of a tie for a function that leaves
    other ranges than it was entered with; and a fact a build makes of each function of a
    meaning, that it only adds to what is written.

54. *The agent's choices in the memory module stand, and the reader is built on them.* With
    the report that the memory module and a test of the reader's loop had landed, the agent
    listed its choices — `ext_f.shard`, what a caller is given of another module's function
    that changes the mapped ranges, counted among the compile system's own files, the test
    that holds ruling 37's line edited for it; inside ruling 53's sentence, that "ask" answers
    0 for a count of 0 or above 2^47, that "give back" takes the count the "ask" was given,
    and that it answers 1 where it is not done; `scratch` converted to the module, not
    duplicated; `hop`, the loop's test, a thirtieth program of the sweep; a fix of the proof
    step in one function beyond its tables — and three things it intended for the reader:
    each round a call of the platform's read loop for 65536 bytes, a short round the last;
    the reader exits with 75 itself where memory is refused; and "the first copy on growth
    is a byte at a time, using lemmas the tree already has". The owner: "Good. Let's
    continue with the reader." (A bare assent: checkpoints.) Built otherwise than said, and
    reported so: the copy is a WORD at a time — the intermediate language has no store of
    one byte, and the agent's sentence was wrong. What the agent chose in building the
    reader was not put to the owner one by one (`DECISIONS.md`, "A WHOLE FILE READ INTO
    MEMORY THAT DOUBLES"): among them that `sys_f.shard`, the kernel's `open` in a tie that
    may end early, is counted among the compile system's own files — the test edited once
    more —, that the status 75 is fixed in what a caller of the reader is given, and that
    `show` was converted to the reader, its room of a mebibyte and its status 3 gone.

55. *Where K cannot evaluate a file's term, an engine computes the bytes and the build says so;
    the file's theorem is restated so that no step of K grows with the output.* The lexer on the
    reader had its file's theorem proven and linked on no parameter and no executable, the
    first file past some eight thousand bytes. The owner: "Let's focus on that 8000 bytes
    issue. I want to understand exactly what is happening there and what the best long-term
    solution is." The agent reported what happens — a file's theorem is about a term, the
    bytes that the pass, the assembler and the wrapper of an executable give for the code;
    for its proof K evaluates some fifteen closed facts of that term, then the build reads
    the term's value through K and asks K that the term is the list of bytes read; K's
    evaluation of a list nests as deep as the list is long, its depth is 8,192, the default
    of Lean's kernel, and a list of that many bytes cannot be written out to it either; K's
    work on the lexer's file took 42 seconds, where the same functions run as a program give
    its 8,481 bytes in 8 milliseconds, the bytes K had written of two smaller programs among
    them — and put four options. (1) Its recommendation, in three parts: "An engine computes
    the file. Every function in the file's expression is already an ordinary runnable
    function. The build takes the expression from the accepted theorem, as it does now, has
    the toolchain's evaluator run it, writes the bytes, and says in its output that they are
    an engine's value of that expression."; "The theorem stops needing K to evaluate the
    output. The fifteen facts become checks the file function makes itself, answering "no
    file" where one fails. The theorem, proven once for every program, becomes: "whatever
    bytes the file function answers for this code, a process started from them ends as the
    meaning says"." — K holding it on no assumption still —; and "K's own check stays where
    it can be made", compared with the engine's bytes on every run. (2) K only, patched place
    by place. (3) K only, each module's bytes checked by K and the file assembled by proven
    lemmas. (4) A deeper K. Said with the first: what would be believed of a long file that
    is not believed today — "that the engine computed the file function correctly. That is
    the step from a definition to its program, and the engine itself", both on §4's list for
    today's binaries and in `COMPILE.md` §7 —; that ruling 40's sentence holds as worded,
    the theorem resting on no assumption, while the tool that writes a long file no longer
    checks its bytes end to end; and a measurement: of three single-bit faults planted in the
    lexer's file, its 54 cases on the processor caught one. Asked whether to build the first,
    "with ruling 40 in `docs/LAW.md` amended in your words", and whether the restated theorem
    follows at once or waits for a program that needs it: "Agreed with option 1, and restate
    the theorem right after". (An assent to a recommendation, with no reason given: a
    checkpoint, cheap to reopen. The order is the owner's.) What it settles: a build may
    write an executable whose bytes K did not evaluate, of a theorem K holds on no parameter
    and of no other (ruling 40), and it says whose word the bytes are; and no step of K is to
    grow with the size of a file. Not ruled by it, the agent's to choose and to report: by
    which call of the toolchain the term is run and what is done where the run gives out;
    that the engine's bytes are taken where K's reading gives out and not by a flag; the form
    of the restated statement. Built of it, both parts: a file's theorem is of whatever bytes
    `pf_out` answers, the facts of the assembled file that function's own check
    (`v3/compile/x86/file.shard`); and a build asks the toolchain's evaluator for the value
    of that function's term (the view's `program_value`), compares it with the bytes K
    accepted where K read them — a difference writes nothing —, writes it where K's
    reduction gave out, and says in either case whose word the bytes are
    (`v3/compile/claim_build.shard`; `DECISIONS.md`, "A FILE'S THEOREM IS OF WHAT THE FILE
    FUNCTION ANSWERS"). The lexer's file is the first written so. What is then believed
    is §4's.

56. *The next slice toward the formatter: read, lex, parse, print flat — the parser a second
    module over the lexer.* With ruling 55 built, the owner: "What do you think is the next
    reasonable chunk for getting shardfmt compiled?" The agent answered with where the work
    stands — the lexer 8 of roughly 100 functions of the formatter, its 105 lines of source
    about 3,000 lines of statements, layout lemmas and lemma lists in its own directory on
    libraries written once, its build 20 minutes and 44 GB at its peak — and recommended "a
    thin end-to-end slice next: read a file, lex it, parse it into the formatter's tree,
    print the tree with the formatter's own flat printer, and write it out", the parser "a
    second compiled module on top of the lexer, not more functions added to the lexer's
    build": about 15 of the formatter's functions, source unchanged. Its reasons as put: the
    slice forces the limits the later parts share — a type that holds a list of itself, and
    functions that call each other in a cycle, which the pass refuses —; it tests
    composition, the lexer's tokens crossing a module's boundary as a value of the program's
    own type, which no module of the tree does; and it keeps each module's lemma list small,
    proof time growing with the list. Named as decisions inside it, the owner's, each to be
    put when it is come to: memory for the tree and the text — one request sized by a
    hand-proven bound, as the lexer's, or memory that asks for more as it fills and may end
    with status 75, the agent's lean the second —; and what a module publishes of a value of
    the program's own type. Named as not next: a tool that reads a definition and writes
    the intermediate code and the statements; the gate's reader, whose source the
    toolchain's text work is about to change; and the driver's kernel interface — a second
    implementation of the kernel's view, which ruling 42 left unruled, the owner's and the
    main session's. The owner: "Agreed, let's proceed with this slice." (A bare assent to a
    recommendation: a checkpoint, cheap to reopen. Neither decision named inside it is ruled
    by it, and neither is the agent's lean on the first. One of the reasons was put wrongly,
    found on the first day of the work: the pass does compile functions that call each
    other in a cycle, where the call of the later function is marked as one that may nest
    and is no tail call (`v3/compile/x86/pass.shard`, ruling 38's build); what it refuses is
    a TAIL call of a later function, and what was not built for a cycle is the proof of its
    ties.)

57. *Memory for the slice's tree and text: sized from the input, every allotment checked.*
    With the first step of ruling 56 built — two functions that call each other, proven to
    their file — the agent put the first decision ruling 56 names as three options. "1.
    Hand-proven bound (what the lexer does). The program never fails for memory, but the
    bound is a proof by hand per program; for the lexer it was about a tenth of its text. 2.
    Sized from the input, every allocation checked (my recommendation for this slice). The
    program asks for memory in proportion to the file and exits with 75 if an allocation
    does not fit. No bound is proven; the theorem says "or ends with 75". 3. Grows as it
    fills. Same theorem as 2, but the program asks the kernel for more instead of stopping."
    Said with them: the third recommended for when the real printer comes; that moving from
    the second to the third later means restating each affected function's statement to
    allow memory ranges to change; that the owner had once turned down a fixed size as
    "very temporary" (48); and that the third from the start would roughly double the
    slice. The owner: "Sized from their input, every allocation checked looks like the
    right approach. Proceed." (A choice among options put, with no reason given beyond
    those words: a checkpoint, cheap to reopen.) What it settles: in this slice the tree's
    blocks and the text's bytes are taken from ranges whose sizes the code computes from
    the count of bytes read, each allotment a test, and the ties of what allots are in the
    form that may end early with the declared status. Not ruled by it, the agent's
    choices, said in the same report as made "unless you object" and answered by no word:
    that the parser counts its open frames and ends with 75 past a limit — so that a tree
    it leaves is no deeper than the depth the printer's ties are proven within, ruling
    38's one check standing where the tree is built and not at the program's entry —;
    and that a module publishes a value of the program's own type by naming the value and
    how it stands, the agent's reading of ruling 41. The limit, a thousand frames open at
    once, is the agent's. One reason the agent gave for the third option was put too
    strongly: the real printer's text is not proportional to the input by a SMALL factor
    — a line's indent grows with its depth —, but under the limit on depth it is bounded
    by a multiple of it; whether that printer wants memory that grows is open, and the
    owner's when it is come to.

58. *Lean's Init is a reference the library is proven against; the definitions the system
    runs are the library's own.* Under ruling 43's "Also Init's pattern functions" the agent
    had built, as a trial outside the tree's history, Init's `String.startsWith` and `String.endsWith` as
    programs called by Init's names — a form of `realize` for a call of a function that takes
    an instance, one more rule of reading in the three readers of programs, the Rust reader
    among them, a general rule for a type's parameters that are values, and 322 lines of
    library that follow Init's positions, slices and byte loop and cite private names of
    Init's; Init's `split` answers an iterator and cannot run at all —, and put it to the
    owner before landing. The owner: "The problem you identified and worked around in the
    last session is pushing me further into the belief that Lean's Init may be the wrong
    shape for us in the long run. We can't change its material, can't add module surfaces to
    it, can't use its definitions as programs, and now we start to see where the shape of its
    definitions don't fit as scaffolding for the implementations we write in shard. What are
    your thoughts?" The agent: Init is the right base for the logic and the wrong source for
    a programming library, and the library's own function should be primary where Lean's
    shape is Lean's compiler's and runtime's. The owner: "One of the interesting points in
    shard in my view is how standards can be established formally." … "In C projects trying
    to do this, I was always frustrated with the waste, where any attempt to centralize a
    definition like the header layout would irreducably encode with it implementation
    details that would force any user into a certain shape." … "Shard allows a different
    shape, where a given shape of library that coherently defines "this is what an HTTP 1
    header must look like" doesn't force its standards on the final implementation
    execution. So long as the libraries own use of shard remains valid, it can be used as a
    central, durable reference that implementation libraries can be proven against. I
    suspect this will be such a common pattern that we may even decide to build language
    features to make it cleaner, but I don't know what those might be at this point. I see
    the correct role of Lean's init here similarly -- we may want to offer a "Lean v4.33.1"
    library as a suite of definitions that any shard code may reference to establish complex
    behavior requirements. We don't have to privelage it in our kernel or standard library to
    do that (outside of machinery necessary to load definitions from it without going through
    .shard files). We could then grow our own stdlib to take over the load of all definitions
    that we currently pull from Init directly, and establish stdlib's correctness by
    requirements and theorems against Init." And of what a load pays: "One additional wart to
    our current Init usage that I am interested in improving here is how we must load
    significant parts of Init (that we cannot rework for efficiency or organization gains)
    for most shard operations. If we refactor things such that our toolchain fully relies on
    stdlib instead, and the Lean Init only enters as part of checking our own toolchain and
    stdlib, we have a path to remove that pain entirely. We still would want to pull Init in
    our CI for proving correctness, but an end consumer of shard that doesn't have steep
    trust requirements may simply use the distributed shard assets and stdlib." The agent
    put an order — the cuts of a text as the library's own; a measurement of what the tree
    needs of Init once proofs are left out; then a design, to be put to the owner, of a
    library distributed already checked; later Init behind a prefix, names moved area by
    area — and asked whether numbers and lists are to be taken over too, its lean only
    where Lean's shape is wrong. The owner: "I am happy to keep lean definitions mirrored
    into the stdlib and the core assumptions and design of the toolchain, but as definitions
    we own and are able to organize and rework as needed. I expect many of the definitions in
    stdlib will be fine as fairly 1:1 ports of Lean Init with appropriate attribution. Let's
    proceed with steps 1 and 2 as you outlined." (Given with its reasons; against the
    agent's lean on what is taken over.) What it settles: the standard library is to own
    the definitions the toolchain and a program run — a port of Lean's where Lean's shape
    serves, with attribution, the library's own where it does not —, and Lean's Init is to
    be a reference that the library is proven against and that a consumer of distributed
    assets need not load; a text is cut by functions of the library's own
    (`v3/std/string`), which sets aside the first choice of ruling 43's last passage,
    and the trial is not in the tree; and the measurement is released. Not ruled, the
    agent's and said to the owner in that exchange: that what Lean's kernel rules name —
    the types of number and text literals, the constants K computes on, quotients, the
    three axioms — is the logic and stays Lean's by identity (rule 1); that a type a caller
    takes apart is shared vocabulary and cannot stand behind a view; that a library in
    source form loads slower than Init's export does, so a form of a library distributed
    already checked is owed before a load can leave Init out, and is not designed; how a
    port is held to be Lean's — by identity, or by a theorem —, and in what order areas
    move; whether Init stands behind a prefix; and what feature of the language, if any,
    serves a library proven against a reference. Rule 17's "Lean's name wherever Lean has
    one" stands as written and is read so: the library's function takes Lean's word for the
    same idea (`startsWith`, `dropPrefix?`, `splitOn`) under the library's prefix.

59. *The pieces of a description are moved by one lemma for any place, and proof text a
    script expanded is rewritten by hand.* With the parser's ties built (ruling 56's third
    step) the agent reported, as a departure of its own, that it had expanded 4,281 lines
    of proofs from a pattern by scripts in its session — a lemma for each place a piece of
    a description can stand at, the ninth to the twentieth, and the lemmas of the parser's
    frames and nodes —, against the owner's word of 2026-07-12, given for the tree before
    this one, on proof text made by one-off scripts; it said that the means in the tree
    was missing, and put two options: keep the text, marked, or lift the limit before the
    next step, by a small trial first of each of two candidate means — a record of
    several words said as one piece; the build proving such lemmas itself —, its
    recommendation. The owner: "Agreed, trial both ways of lifting the limit first". (An
    assent to a recommendation: a checkpoint.) The trial was reported the same day, with
    what the agent had departed in — a test added that was not asked for, one long proof
    restated tersely; and one candidate tried in another form than it had described —:
    the proofs were long by how they were written, the library's lemmas taking each
    description as an argument written out, and by no missing means (206 lines of proof
    to 16, the checker accepting it, nothing of the system changed); a lemma for each
    place is one lemma over a list of the pieces that stand before the place, 25 lines,
    on which the walk does 1.3 % less work; a record held as one piece through its stores
    is left open by the walk at one store, and would buy speed alone; a claim's lemma
    that is no tie is left open at once, and nothing asks for a prover of such. Three
    options put: the walk on the one lemma, the lemmas by place that it alone used
    deleted, and the twenty-seven proofs rewritten by hand — the agent's recommendation
    —; the walk's change alone; or everything left as marked. The owner: "Proceed with
    option 1". (A choice among options put, with no reason given: a checkpoint.) What it
    settles: a kit's row for memory said as pieces names ONE lemma that brings a piece at
    any place to the front (`v3/compile/lib/own.shard` `own_pick_at`,
    `v3/compile/pieces.shard`), and no place of a description is past a walk's reach; the
    text a script expanded is gone from the tree, written again by hand. Not ruled by
    it, the agent's choices in the rewriting (`DECISIONS.md`, "A PIECE AT ANY PLACE IS
    BROUGHT TO THE FRONT BY ONE LEMMA"): that the library's lemmas a proof composes take
    their descriptions as implicit binders; and that the record as one piece and the
    prover of a claim's lemma are not built.

60. *A file's proofs are taken as checked under a record of its check; the source is the one
    artifact.* Ruling 58 left owed "a form of a library distributed already checked", and the
    agent had sketched one: the library's terms and statements written out beside a record
    of the check, the form Lean's export has. The owner: "My hesitation in "distribute the
    library already checked" is that I would rather not maintain a duplicate copy of the
    source, or worry yet about the burden of removing material from library elements
    distributed to a user. The additional runtime tax of parsing a shard file that contains
    proof work you are not interested in should not be a significant tax in the long run. I do
    agree that libraries should be distributed with the expectation that they are checked with
    CI and may optionally be checked at the point of use if the need requires that level of
    paranoia. What are your thoughts, and was your concept something slightly different from
    what I am pointing at?" (Given with its reasons.) The agent answered that its concept had
    been a second artifact and that the owner's is the better one — the source the only
    artifact, a load passing over proofs that a record says were checked, a flag that checks
    everything —, that such a load still needs a small record beside the source: which bytes
    were checked, and what each theorem rests on; and asked whether to build that as a trial
    for `v3/std` and bring the design and its measurements before anything was pushed. The
    owner: "Yes, build the trial for v3/std first". The trial was reported with what it
    measured (`DECISIONS.md`, Measured) and four decisions, a lean each: a file named by its
    size and SHA-256, with no copy kept, where a kept check compares bytes; the records in a
    directory that any checking load fills, and not beside the source written by a release
    step; the key of a statement left walking through proofs, a record carrying for it what
    each proof cites; and plain files only, a file that sees a view to be designed
    separately. The owner: "This looks good. Let's land the trial on main as built, merge
    search, and push." (An assent to four stated leans with no reason given: checkpoints,
    each cheap to reopen.) What it settles: a library is distributed as its source and
    nothing else; a load given `--proved` takes a theorem of a plain file by its statement
    where a record of the file's check names the bytes it read, and the load without the
    flag checks every proof (`LANGUAGE.md`, "A file's proofs taken as checked"; §4); the
    second artifact is set aside. Rule 19 and `SHAPE.md` §5 stand as written: a digest is no
    identity of a declaration, and stands for a file's bytes in this record by the belief §4
    states, as the replay's record does between two jobs of a pipeline (ruling 43). The
    agent's, found in building and reported with the trial: a record names, for each theorem,
    the load's own declarations its proof cites, since the key of a statement reaches
    through proofs; the base every file sees is the loader's own text, named in a record by
    the digest of that text; a load that failed in a file writes no record of it. The
    agent's, added after the assent and not put to the owner: the link of a load that took a
    theorem so is refused (`link_proved`), so that the file of an executable is still written
    only where K checked, in that run, everything its theorem rests on (ruling 40), and a
    session that keeps checks or is not a plain checking load takes no record. Not ruled:
    records for a file that sees a view — a program's claim — and for a sealed directory;
    whether records are ever written by CI or a release and carried with a library, and what
    a consumer then believes; any build or gate that loads so; and what of ruling 40 a link
    over records would keep.

61. *The library owns the text type, and a string literal is the library's text.* Ruling 58
    made the library the owner of the definitions the system runs; the owner then agreed
    text as the first subject, "and the direction of having the Lean tie proofs in separate
    files that consumers may avoid loading". The agent reported what stands in that
    direction's way: Lean's `String` is a byte array with a proof, in Lean's terms, that its
    bytes are UTF-8, so a function of the library's that MAKES a text hands Lean's
    constructor a proof about Lean's definition, in the library's own file and on the path
    of every file that imports it; only a proof that a function of the library's is Lean's
    can stand in a file apart. With it, measured: Lean's text realized is a third of the
    check of the kernel's symbol file; 82 of the 178 rows of the table the Rust reader goes
    by name it; every load fetches Lean's `String` whatever a file writes, K's rule for a
    string literal naming it; a literal of Lean's `String` costs a load that checks nothing,
    and one of a type of the library's own a fortieth more of the toolchain's own check as a
    list of bytes, nearly a fifth more where K evaluates a proof for each literal. Three options
    for whose TYPE text is: A, Lean's `String` kept and the functions the library's; B, a
    type of the library's own — bytes with the evidence that a one-pass checker accepts
    them —, one file apart proving that the checker decides Lean's UTF-8 and that each
    function is Lean's, the agent's lean, after a trial outside the tree; C, the library's
    type as bytes alone, validity stated where it is wanted. And with B four points, a lean
    each: `"…"` is the library's text in every file; CI checks the tie file, a test holds
    the library's own files to fetching nothing of Lean's beyond what every load fetches,
    and the files that run Lean's functions are deleted only once the tie stands; K's names
    stand on the library's text, the trust base's sentence put to the owner before it
    lands; and an order — the trial, the text core with its tie and tests, K's symbol file
    and the toolchain's calls with the old files deleted, then the remaining cuts, a
    command's arguments and the reading of digits. The owner: "On the decision point: B, the
    library should own the type. That is one of the fundamental changes that comes with
    reworking how we use Init, and I think it's worthwhile. The ".." literal becoming the
    library's text also seems appropriate. Everything else about your proposal looks
    correct, so we can proceed with the suggested order." (The type given with its reason;
    the literal an assent with a word of reason; the rest a bare assent to stated leans:
    checkpoints, each cheap to reopen.) What it settles: text is to be a type of the
    library's own, and a string literal that type in every file — which sets aside the
    first answer of ruling 43, "yes, we can use Init's String", and the decision that a
    literal is a `String` in every file (`DECISIONS.md`, Surface syntax) —; Lean's `String`
    is then named by no source but the files that tie the library to Lean, and K keeps
    Lean's rule for a string literal for the replay of Lean's library. Not ruled, the
    agent's to choose by the trial and to report: what a byte of a text is; how a literal's
    validity is shown to K at a cost that does not grow with every byte; whether a text is
    one more cell at run time, and what the erasure is taught for it; the trust base's
    sentence (§4), which waits for its wording. Of what the type's assertion SAYS, put to
    the owner after the trial as two wordings — rules of the library's own for what
    well-formed UTF-8 is, with the checker a separate function proven to answer yes exactly
    on such bytes, the agent's lean; or "the checker answers yes", the assertion naming the
    checker itself —, the owner, who had said the notion is a text that holds its validity as
    an invariant, a byte array carrying an assertion the checker vets: "On validity, agreed
    with the first wording." (An assent to a stated lean: a checkpoint.) Built of it: the
    text core, as the library's first module (`v3/std/string`; ruling 64) — the definition of
    well-formed UTF-8, a decision for it proven sound and complete, the opaque type and its
    functions, the cuts among them, on bytes that are `Nat`s. The agent's, reported with it:
    that a byte is a `Nat`; the functions' names; that a cut is the piece decided again; and
    what the view's requirements state (`DECISIONS.md`, Files, modules and views). And the
    file that ties it to Lean's (`v3/std/tie/string.shard`): Lean's validator of a byte array
    is the module's decision of its bytes, so the definition is Lean's
    `ByteArray.IsValidUTF8`; a text is Lean's `String` and back; and each function the module then had but the cuts,
    which are the library's own (ruling 58), is Lean's. CI checks it with the library's
    files, and a test holds the module's own files to citing nothing of Lean's text. The
    agent's, reported with it as six choices: that the tie is a plain file and a consumer
    of the module, where ruling 64 has the library's work in modules — no program's file
    imports it —; that it cites the equations `utf8.shard` and `string.shard` prove of
    Lean's functions until those files go; that the seven cuts have no tie; three
    requirements the view gained for it; that the test of what the module fetches is a test
    of what its files cite; and that a fact of a byte's bits is tried on every such number,
    K running the test. The owner: "Those choices are fine, bring the literal design". (A
    bare assent: checkpoints, each cheap to reopen.) The literal's design was put as four
    decisions, a lean each. (1) How a literal's validity is shown: K checks each literal —
    the module's function from bytes, at the bytes and at evidence K evaluates, built by the
    elaborator, the decision written as K evaluates fastest (a stand-in measured about a
    million instructions a literal byte, a twentieth more of the toolchain's own check; the
    form written out by hand costs five million, a quarter more) —, the lean; or a total
    function of the bytes with no evidence, a binary's literal then resting on each
    reader's own validator. (2) How a file reaches the module: a file that holds a literal
    is given the module's view on demand, found at `std/string` under the load's root, as the
    base is given for a bit operator, the lean; or an import line in each of 212 files.
    (3) Whether `(= s t)` at two texts stays: yes, the row by name that the three readers
    of programs hold moved from Lean's `String.decEq` to the module's decision, the lean;
    or the module's `beq` written out. (4) §4's sentence on K: "…and for a name's text, which is
    the library's own (`v3/std/text`), that module's programs: its decision of well-formed
    UTF-8 where a name of the export is read, joining and a number's digits for the names K
    composes itself, and its comparison where two names are compared. That these are Lean's
    `String.fromUTF8?`, `String.append`, `Nat.repr`, `Int.repr` and equality is proven in
    `v3/std/tie/text.shard`, which no program reads and CI checks; K's run rests on the
    programs, not on that proof." The owner: "1: your lean is fine, 2: your lean is fine,
    3: why does this need a special case at all? How does = work in the language spec
    today? We should discuss this. 4: that should be fine" (the first, second and fourth
    bare assents: checkpoints; the sentence replaces §4's when K's symbol file stands on
    the module). Of the third the agent answered that it needs none and withdrew its lean:
    a test of two values is the call of a decision, found by a row by name at `Nat`, `Int`,
    `Bool` and `String` and at every other type by a registration (`derive`), which reaches
    a view's opaque type already; text had its row because the Rust reader reads no
    registration and a view can hold none. Three options: A, the row renamed, against rule
    26; B, a view publishes a registration for a type of its own, the Rust reader learns to
    read one, and the row for `String` goes from all three readers when the literal
    changes, the lean; C, no `=` at two texts. The owner: "B is the direction that looks
    most reasonable, and if the view cannot hold the registration then that is one of the
    things to be fixed first. You can proceed with building this." (A choice among options
    put, with a word of reason; the order is the owner's.) Built of it: a view holds a
    registration and the Rust reader reads one; the text module registers its decision;
    and, behind a flag that no build and no gate of the toolchain's own sources gives
    (`--text-literal`), a literal as the library's text in the three readings, a file that
    holds one given the module's view (`DECISIONS.md`, Files, modules and views). Measured
    there: 1.25 to 1.37 million instructions a literal byte in a load that checks, some 7 %
    on the toolchain's own check, where a twentieth was said. Put with that report as two
    decisions, a lean each: whether the literal's cost is paid down before the switch or
    after it, measured then on the toolchain itself, the lean; and where the text module is
    found for a load whose root holds none — an option of the loader that names the
    library's root and defaults to the load's root, the lean; or the 46 pins that hold a
    literal moved under the tree's root. The owner: "Don't worry about the time increases
    from this. The main point is to outline the correct behavior and clean logic, then use
    compile-time refinement and eval-time tricks to buy back speed when it matters. For
    now, focus on building api surfaces that let consumers define their algorithms cleanly.
    For how to find the text module, your lean looks reasonable." (The first given with its
    reason, and wider than what was asked: the cost is no reason to shape the literal or
    the module by, speed is bought back later by refinement at compile time and by the
    engines, and the work now is surfaces on which a consumer writes its algorithm
    cleanly. The second an assent to a stated lean: a checkpoint.) Built of it, behind the
    same flag where it concerns a literal: the library's root (`--std-root`; `LANGUAGE.md`,
    `import`), and a module a program makes in memory given the text module as a file is,
    no program asked for it (`DECISIONS.md`, Files, modules and views). Left as it was, and
    said to the owner: a file's check under `--proved` writes no record of a file that sees
    a view, which a file that holds a literal then does (ruling 60's open point). The switch
    was then put with the mend of a defect in the order of a load's roots, as a sequence —
    the mend, the merges of two branches, the switch as one commit shown before it is
    pushed —, and the owner: "go ahead with option 1 for the fix, then merge, then build the
    switch." (A bare assent to a stated sequence: a checkpoint.) Built of it: the flag gone,
    a literal the library's text in every load and to the Rust reader; K's symbol file and
    every toolchain source on the library's text; no row for `=` at a type by its name in
    any reader; the table of Init's facts the Rust reader goes by printed again, 68 rows
    where it had 178, none of Lean's text; and §4's sentence, with two of the module's
    programs that the wording put to the owner had left out and K runs — a text made of the
    bytes a literal writes, a text's bytes read —, said to the owner with the build. The
    agent's, reported with it as departures: `string.shard` and `utf8.shard` are not gone
    but moved whole beside the tie (`v3/std/tie/`), which cites their equations; a proof
    that had computed a literal's bytes cites a lemma over the view's requirement; and what
    the lean of point (2) did not say — the module's VIEW is given, its implementation is
    linked only where its directory is among a load's roots, so that every command which
    runs a program names it, before a file whose proofs run a tactic library — put to the
    owner as a decision with the build, with the defect it uncovered: a module's check
    stood on what its consumer's line had read. The owner, of that shape: "Let's take a
    moment to double-check we have the right shape for this overall. A custom flag to point
    the interpreter at the string module specifically is a bit odd, and the best comparison
    I have off the cuff is rust's `core`. Shard does have a degree of freedom past that, but
    we don't want to make everyday use unnecessarily clunky." The agent answered that the
    oddity was older than text — an implementation was linked only where its directory was
    named, a build guessing the names — and put one rule for every view: proving needs only
    the view; a program that leaves a load is linked by what it reaches, the implementation
    behind each such view checked on its own; naming a directory is an override and no
    obligation, the freedom past `core` being that another implementation may stand behind
    a view. The owner: "agreed, let's push this to both remotes and build it" (a bare
    assent to a recommendation: a checkpoint, cheap to reopen). Built of it: no command
    names a directory to run, to dump, to emit or to build a program, the text module's
    least of all (`LANGUAGE.md`, "Linked by reach"). The agent's, reported with the build:
    that the linking is one call of the toolchain's view which the commands make, and not
    the loader's at each place a program leaves; that reach is read off the program, a
    view the entry does not call left unchecked; and that K's join of a consumer's
    theorems still names its directories, a directory so named still checked on its
    consumer's line (`DECISIONS.md`, Files, modules and views; `OPEN.md` §1).

62. *The proofs a compile-step build finds are kept and run again, as an `auto`'s are; a
    file of them is written only by a run asked to fill it.* The next step of ruling 56 puts
    the lexer and the parser behind views with a program over them, and the session that
    writes an executable proves again every law of the views it links (ruling 40), which had
    meant searching again. The agent measured it — the lexer's build 874 s, 533 of them one
    search; a program on the lexer and the parser some twenty minutes, eighteen of them
    proofs another build had found — and put three options: search again as before, its
    recommendation for the step; found proofs kept and replayed, rule 14's form, which
    ruling 34 had given leave to skip; a link over a record of a module's own build, ruling
    60's open question. The owner: "Keeping found proofs sounds like a good idea overall
    here, and was the intended shape for these kinds of things in shard. Let's work out how
    to arrange that for builds like we do for auto placeholders." (Given with its reason,
    and against the agent's recommendation.) The agent measured two forms of a kept proof —
    the filled term handed back to K, seconds for the lexer's whole build; the same term as
    text, the sidecar's form, slower to run than its search had been — and recommended the
    first, a term written out as data, against `META.md` §3. The owner: "Why is the text so
    much slower? If it's just the tax from poorly optimized compilation of the build
    program, then I would not base core design decisions assuming that penalty." (Given
    with its reason.) The agent found the cost in two passes of the elaborator over every
    unknown a state had made — nine tenths of a replay's time, the stock loader paying
    the same: a text of 0.7 MB run in 1.9 s with both passes off where it had taken 20 —,
    withdrew its recommendation, and put: found proofs kept as text in each claim's
    `auto` sidecar, written by a run of the build program asked to find, replayed by every
    build, CI replaying only, built once the toolchain was mended. The owner: "Agreed,
    build it once the main session's fix is in. My only steer is that the auto emission
    should not be automagic, but something the build process and dev workflow has control
    over. Filling one or more auto files should be deliberate rather than an accident of a
    build." (An assent to a recommendation: a checkpoint. The steer is the owner's own and
    stands.) What it settles: rule 14 holds for a claim's proofs — the walk is the tool
    that searches, what it finds is stored beside the source, and a build replays it —, and
    ruling 34's leave to make them again at each build is ended for them; no build, no test
    and no job of CI writes a file of kept proofs; and nothing new is believed, K checking
    every kept proof in the session that writes a file (ruling 40). Built of it
    (`v3/compile/claim_build.shard`, "the proofs kept for a module"; `v3/compile/README.md`,
    "The proofs a build keeps"): an entry a question in the sidecar's own form, the walk's
    term written by the view's `term_source` and run by `theorem_by`; three ways to run a
    build program — a replay with no flag, `--find`, `--fill` —; `v3/compile/fill.sh`, the
    one command that fills; and the toolchain's mend of the two passes (`v3/meta/unify.shard`,
    the main session's). Not ruled by it, the agent's choices, reported with the build:
    that the file stands beside the claim under a name of its own,
    `NAME_claim.kept.auto.shard`, and NOT at the claim's sidecar path, where the
    recommendation the owner assented to had put it — a kept proof cites the facts only the
    build states of a meaning, and a plain load of the claim would there be a read error
    where its theorems are pending —; that the facts a build states of a meaning are still made
    at every build; that a link's session fills no library's proofs; that an entry is found
    by the key of an `auto` and a BUILD tries none where the key differs — a run asked to
    fill runs the entry kept for the same statement under another key before it searches,
    since the key's form was mended (below) —; and `--kept`, which
    says where a test's kept file stands. Reported with the build: CI's sweep, replaying,
    no longer shows that the walk still FINDS these proofs — a run asked to find does.
    Answered since: the search's session put a pass of CI that runs that sweep where the
    prover's files or the toolchain change, the first of three pieces in an order, and the
    owner: "Agreed, let's take those in that order." (a bare assent to a recommendation: a
    checkpoint; `DECISIONS.md`, Build and gates, "THE SWEEP ASKED TO FIND"). And answered
    by no word: the kept text holds nothing shared: 231 proofs are 28 MB of text in the
    tree, the lexer's and the parser's 21 of them. Of the KEY a stored proof is found by,
    kept proofs and sidecars alike: it had counted the name of every parameter a file
    could SEE, so that one more function in a view staled every stored proof of every
    file in sight of it, and the main session put its mend to the owner before the rest of
    the text port — the key names only what the statement rests on; every stored key
    changes once, the kept proofs re-keyed by a replay and not searched for again —:
    "Agreed, start with the stored-prood key mend and missing text functions." (A bare
    assent to a recommendation: a checkpoint.) Built of it (`DECISIONS.md`, Proofs and
    automation, the key's policy part): the key's policy part is the axioms a file trusts;
    and a tool asked to write proofs runs the proof it holds under another key before it
    searches. The agent's, in building it and said to the owner with the build: that the
    re-key is a part of `--fill` and of `prove` for good, and not a step made once.

63. *What the lexer's module publishes of its tokens is their layout, named in a library both
    modules import — as the pathfinder.* Ruling 56 named as the owner's, to be put when it is
    come to, what a module publishes of a value of the program's own type, and ruling 57
    records the agent's reading of ruling 41 for it as answered by no word. With the proofs
    kept (62) the agent put it for the lexer's tokens, which the parser, a second module,
    reads, as two options. "(a) The layout is public (my recommendation). The lexer's view
    says its tokens stand in memory as an array of three-word records. That layout is stated
    once, in a library file both modules import, like a shared header in C. The parser's code
    reads token fields straight from memory. The cost is that changing the token layout later
    means changing the shared file and re-proving both modules. (b) The layout is hidden. The
    view publishes only functions, and the parser makes a call across the module boundary for
    each field it reads. The layout could then change without touching the parser. But a call
    per field is a cost C would not pay, and I have not designed this route." The owner: "On
    the layout, I agree with (a) here as the pathfinder. Let's proceed." (An assent to a
    recommendation, with a word of its own: a checkpoint, cheap to reopen. "As the
    pathfinder" is the owner's: (a) is the road tried first, and no rule for every seam.)
    What it settles: the lexer's view names the tokens and how they stand, by a definition in
    a file that the lexer's module and the parser's both import; and the slice's next step —
    the two as modules behind views, and the program over them — is released. Built of it
    (`v3/compile/examples/lex/toks.shard`, `lexer/`; `examples/flat/parser/`, `flat_main.shard`;
    `v3/compile/README.md`, "Three modules, one program"): the lexer's module and the
    parser's, each proven by its own build, and the program `flat` over them — a file read,
    lexed, parsed and printed a line a node —, its file's theorem linked on no parameter
    and its executable run on the processor. The report of that build put two questions:
    "Do you accept the tree being published by its layout, as the tokens are? And should I
    convert `lex` to use the lexer module next?" — the first because THE TREE the parser's
    module leaves is published the same way, by the layout a printer in another module
    reads, the same reading for a second type and until then the agent's alone; the second
    because `lex` held a second copy of the lexer's code and of the proof of its loop. The
    owner: "Go ahead with converting lex to use the lexer module, and the tree publishing
    by its layout is fine for now." (An assent; "for now" is the owner's: a checkpoint,
    cheap to reopen. Built of the first part: `lex` calls the module and holds no code of
    the lexer's, `DECISIONS.md`, "`lex` OVER THE LEXER'S MODULE".) Not ruled, the agent's
    choices in building it, reported with the
    build (`DECISIONS.md`, "THREE MODULES, ONE PROGRAM"): that a module is handed its
    memory by its caller, a range it does not ask for; that the program asks the platform
    once and carves the range; the sizes; and the line a node at the top, which is no
    function of the formatter's. Not ruled by it either: a view that hides a layout, which
    is not designed (`COMPILE.md` §8); and what the same report put again and no word
    answered — the limit of a thousand open frames (57), and of ruling 62 the kept file's
    name and the agent's additions to that build.

64. *The library's work stands in modules behind views, and a consumer's proof rests on a
    view's requirements.* With
    the owner's leave — "For List.length we can use the accumulating loop." — the agent had
    made the library's program for `List.length` Lean's own loop for a count. K accepted the
    equation, and proofs outside the toolchain stopped: the `reduce` step had stepped a count
    at a `cons` by the equations of the library's PROGRAM, which were gone
    (`v3/models/x86/words.shard`, `v3/examples/calc/calc_spec.shard`). The agent took the
    change back and put three ways on. The owner: "The List.length thing seems to point at a
    deeper defect we need to figure out first -- the module and view system is designed to
    give us exactly that modularity. Is there a good reason why we can't make List a module?"
    The agent tried one — a count behind a view, its loop inside, tied to Lean's definition
    by a requirement, a consumer's proofs accepted and linked on no parameter —, named what
    a real one meets, and recommended that `reduce` be taught the equations a module
    publishes. The owner: "That is a disconnect then, since I had expected all of the work
    in std to be in modules. Having consumers use (reduce) step into the implementation of
    std is generically a mistake that was always going to bite, and was exactly why we
    designed the module system. I don't see why we would want (reduce) to cross over a
    module's boundary either -- that's what the requirement surface is for. The module can
    establish requirements that the implementation of the system must fulfill, and a proof
    that needs that data can rely on said definitions. I do accept that there is more work
    to be done on modules and views in general". (Given with its reason.) The agent withdrew
    the step for `reduce` and put an order — the text core of ruling 61 as the library's
    first module, lists after it with the count's loop inside, the rest an area a landing —:
    "Yes, build the text core as the first std module". (An assent to a stated order: a
    checkpoint.) What it settles: `v3/std`, thirteen plain files that day, whose bodies
    every consumer's proof could step into, is to be directory modules — a function a
    `sig`, a fact a `requirement`, the proofs inside —; a consumer's proof cites a view's
    requirements, and no proof step reaches past a view (rule 18). Not ruled, the agent's:
    that a text's type is OPAQUE in its view, its invariant a field of the structure that
    implements it; and what the views were mended for that — a structure implements a `sig
    type`, a load that reads programs alone passes a requirement's proof over, and the Rust
    reader, which is trusted, reads a view function's call by the signature's binders and
    lets a structure take a `sig type`'s place (`LANGUAGE.md`, "Views"; `DECISIONS.md`,
    Files, modules and views). Open, each with who needs it in `OPEN.md` §1: a view's
    function with a type parameter, and a function that takes a function, neither of which
    stands behind a view today. Built of it: the library's text (`v3/std/string`; ruling 61).
    The other files are plain files still.

65. *A proof is searched for by the engine running a checker written in shard; the judge held
    outside the engine is a stopgap, and each finder of proofs stays until the checker beats
    it.* On the owner's "Yes, commit and start on the outline search with the compiled
    judge" the search's session had built a search of a proof whose machine picks numbered
    actions of an outline while a judge compiled into the asking program does the proof
    work (`v3/compile/keys.shard`, `pieces.shard`, `judge.shard`) — chosen by it because the
    search's machine ran a judge two to three hundred times slower than the judge compiled.
    Asked why the one engine does not serve every finder of proofs, the owner, of what they
    had meant it for: "My hope was that this common engine could be focused on and beat all
    the specific one-off systems with just different configurations -- kind of like a
    general SAT solver for shard problems." And of the judge outside: "The compiled judge
    sounds like it was a mistake. Having the process that runs the whole task be compiled
    sounds like something I would have approved -- so I may have misunderstood the
    proposal. That evaluation being originally slow is part of the general shard execution
    tax we pay everywhere right now, and is something that we can expect to get better."
    (Given with its reason.) The agent then proposed that the code searched run compiled,
    and the owner: "The program that runs the search process should be compiled, but
    obviously the code it evaluates at runtime is interpreted in some form by that process.
    I don't think I ever described the subject code that we explore in a white-box manner
    as compiled." Of two forms then put for the judge as subject code — A, "Proof actions
    written in shard for the search (apply a lemma, rewrite, split a case), which the
    engine explores white-box. The real elaborator and checker then replay whatever it
    finds."; B, the toolchain's own elaborator loaded as subject code —: "A is the intent I
    have been trying to push for the whole time. Go ahead with the proposal." (Given with
    its reason.) The proposal put two decisions, a recommendation each: which consumer
    comes first — small proofs and `auto`, the compile step last —; and that the two
    finders of proofs that exist stay until the checker passes a stated test for each,
    against "delete first, rebuild after" (§5) — `prove`'s ladder (`v3/meta/engine.shard`)
    until the checker, as `prove`'s configuration, closes everything the ladder closes; the
    judge outside the engine and its protocol until the compile step's sweep asked to find
    fills every question on the checker. The owner: "Agreed with both decisions, let's
    begin." (A bare assent to two recommendations: checkpoints, each cheap to reopen.) What
    it settles: a proof problem is subject code of the search's engine — a checker written
    in ordinary shard, the theorem as data, the proof the unknown —, and what is found is
    run again by the toolchain's proof steps and checked by K, so nothing new is believed
    (rules 12 and 14); a slowness measured of the engine's interpreter is a cost to report
    and no reason for a design; and the first stage, a trial that adds files, is released.
    Said to the owner with it: the first stage is slower and no smarter; two of the
    hand-written cuts — a goal that failed is not searched again, a goal that shares
    nothing undecided with the others is proven once — cannot be written in a checker,
    which keeps nothing from a branch the search has left, and are the engine's or lost;
    and one call is added to the toolchain's view, a search with some of its goal's
    arguments given. Not ruled, the agent's to design and to put before it is built: the
    wider actions, the cuts in the engine, and the compile step's move. Answered since, of
    the wider actions, put in two parts with the first recommended — what brings the
    checker to the reach of the judge outside the engine, on an exact test (premises that
    may be quantified, computing by a function's own equations, arithmetic), then the
    moves neither finder that chains has (rewriting, a case split, induction) —: "Let's
    proceed with 2a" (a bare assent to a recommended order: a checkpoint; what each
    action is, is the builder's, `DECISIONS.md`, Proofs and automation). The second part,
    the cuts in the engine and the compile step's move are still to be put.

66. *Lean's library is open in no file but by its lines; the library's text is to be `String`,
    with a character type.* The agent had named the library's text `Text`, and proposed
    `Rune` for a character type, because every file saw all of Lean's library unprefixed
    and a name two visible things answer is refused (ruling 11). The owner: "The name
    collision problem is worth getting a better answer to. Text really should be String, and
    we already plan to remove Lean Init from default scope soon. I don't want odd artifacts
    from this migration to make the long-term shard design uglier." (Given with its reason.)
    The agent put two changes, a lean each: that the nearest scope win — a file's own module
    and what it opens before Lean's library, which would be the outermost level —, and that
    the library's `String` and `Char` be visible in every file with no `use` line, a level
    between a file's opens and Lean's. The owner: "I would lean towards explicit behavior
    here. Let's remove Lean's library from default scope and add the necessary import and use
    lines. The other work trees and agents are paused for the time being, and we can do this
    right. You can use opus or sonnet subagents or scripts for the bulk." (Against both
    leans, with a word of reason: ruling 11 stands, there is no precedence among names and
    no prelude.) Of what each file is to write and of what a tool writes, put as two choices
    — exact lists, `(use Init Nat List …)`, the names a file cites and no others, against one
    whole `(use Init)` a file; and source a tool makes naming Lean's library in full —, and
    of the literal form of a character put with the character type's design: "Exact lists
    per file, and the generated source naming Lean's library in full both look correct.
    (char "x") also looks reasonable." Of three more put with a lean each — the two other
    branches merged into `main` before every file's first lines change; the character type
    stated in full in its module's view, a number with its evidence, or hidden as the text
    is; its tie to Lean's `Char` attempted in a file apart and reported if long —: "1: merge
    first, 2: stated in full, 3: attempt in a separate file like the string one". And
    earlier, of the text module's missing functions and of a character type, which the
    agent had leaned against: "The function set expansion looks reasonable. Adding a
    character type now also seems reasonable -- let's design it." (Assents to stated leans
    but for the two the owner turned: checkpoints, each cheap to reopen.) What it settles:
    a name of Lean's library is in a file's scope only where a line of the file opens it,
    and is otherwise cited in full under `Init.`; the lines are exact; what a tool writes
    cites Lean's library in full; ruling 58's open point, whether Init stands behind a
    prefix, is answered — its names are `Init.…` wherever no line opens them —; the
    library's text is to be named `String` and to have a character type `Char`, stated in
    full, written `(char "x")`, tied to Lean's in a file apart; and the function set put
    for the text module is agreed in outline. Built of it (`LANGUAGE.md`, "`Init`";
    `DECISIONS.md`, Files, modules and views): the rule, in the loader's three readings and
    in the Rust reader, for every file — the reading every file had before, all of Lean's
    library open, stood beside it for a file with no line while the sources were converted,
    and is gone —; and the line itself in every source of the tree, exact, written by a
    script and held by the loader's records of every file before and after, and from now on
    by its report of an item nothing needs.
    THE AGENT'S DEPARTURE, said to the owner with the build: there is NO IMPORT LINE for
    Lean's library. The owner's words name "import and use lines", and the agent had said
    it would spell the import `(import Init)`; built, the library is visible from every
    file and `(import Init)` is refused — it is no file, the language's own forms are
    defined on it, and source a tool writes must be able to name it in a file that opens
    nothing. A file writes one line, the `use`. Put to the owner with a second question —
    `(use Nat)`, with no `Init.` before it, opens Lean's namespace `Nat` exactly as
    `(use Init.Nat)` does, a Lean name having no prefix in K: leave it, or refuse it and
    require the `Init.` spelling, the agent's lean —: "We can skip the (import Init), and
    (use Nat) is fine for now." (The first an assent to what was built; the second against
    the agent's lean, and "for now" is the owner's: checkpoints, each cheap to reopen.)
    The agent's, reported with the lines: a claim's line names what the claim cites and
    NOTHING for the proofs kept beside it — every file of kept proofs was filled again in
    its claim as the line reads it, a name of Lean's library the line does not open
    written in full. BUILT SINCE of the names: the library's text is `String`, its module
    `std.string` (`v3/std/string`); `Char` is a structure that view states in full, a
    scalar value with its evidence; and `(char "x")` is that character in the loader's
    three readings and to the Rust reader (`LANGUAGE.md`, "A character literal is the
    library's character"). The agent's in building it, reported and answered by no word:
    one module for both types; the evidence a proposition of the library's own in Lean's
    shape (`Char.isScalar`) with a decision proven of it, `Char.ok_sound` a requirement
    of the view; every function on a character a signature with a requirement; `char` the
    head of the literal's form and of nothing else; the tie's two maps named
    `String.toInit` and `String.ofInit`, the helpers of the files beside it under `Tie.`;
    and two places of the toolchain that still went by a name's spelling made to go by
    the file's lines (`DECISIONS.md`, "A SPELLING ALONE REACHES NOTHING OF LEAN'S
    LIBRARY"). And a text is its characters: `String.toList` and `String.ofList`, each
    proven the other's inverse over a definition of a character's bytes, with
    `String.singleton`, `String.push` and `String.front?`. And the character is tied to
    Lean's in a file apart, as the owner said to attempt (`v3/std/tie/char.shard`): the
    definition of a scalar value is Lean's `Nat.isValidChar`, a `Char` is Lean's `Char`
    and back, the classes, a character's bytes and a text's characters are Lean's. On the
    report of that build the owner: "Good. Let's continue with the rest of the string
    functions." (The release of what the set's outline had agreed; the statements are the
    agent's.) BUILT OF IT: a list of texts as one, with a separator and with none
    (`String.join`, `String.intercalate`), each proven Lean's of its name; a number and
    an integer read from a text's digits — a digit or more and nothing else, where
    Lean's reading takes `_` between digits (ruling 43) —, proven to read back what
    `String.ofNat` and `String.ofInt` write (`String.toNat?`, `String.toInt?`); the order
    of two texts in the view with its registration (`String.compare`, moved from
    `v3/std/derive.shard`); `String.contains`; `String.replace`; and of `String.splitOn`,
    that its pieces with the separator between each two are the text. The agent's,
    reported and answered by no word: `String.replicate` is a CHARACTER a number of
    times, where the set put to the owner had a text a number of times, and it is the
    library's own function — Lean's text has none of that name, its own being
    `String.pushn`; the agent had told the owner it was Lean's signature, corrected that,
    and put the name to them, to keep or to take Lean's `pushn` in its place or beside it
    —; there is no `Bool` test `String.lt`, the order being the one function that answers
    an `Ordering`; and the law of `splitOn` as agreed does not fix where it cuts, which
    no requirement states (`OPEN.md` §3). The owner, of the name and of what comes next:
    "Let's keep String.replicate, and continue with the Rust reader's string escapes
    next". (The name stands; given without reasons: a checkpoint. The other two are
    answered by no word.) OF THE RUST READER, which is trusted (§4): it had read a
    string by the escapes of a parser it borrowed, a Scheme reader's, and not by the
    language's. BUILT OF THE RELEASE, and wider than its words, the agent's and reported
    so: the reader reads a file's bytes by a reader of its own, written to follow the
    language's function for function (`rust_bootstrap/src/plain/sexpr.rs`), and the
    borrowed parser is gone from what is believed (`DECISIONS.md`, Files, modules and
    views, "THE RUST READER READS SOURCE TEXT BY A READER OF ITS OWN").

67. *K's own files use the library's types and functions freely; one byte type, by types of
    the library's own, is the direction and its form is under discussion.* With the report of
    the port's first stage — a command's arguments and every path the library's text — the
    agent put two questions. Of the first — "May K's own files build their messages and
    printed terms with the library's text functions?", K running those functions for names
    already and the trust base's sentence (§4) to gain "and for the messages and printed
    terms it reports"; against it, K keeping lists of bytes and every message copied at K's
    edge for good; the agent's lean yes —: "yes, K's own files should use std types and
    methods freely to become cleaner code." (Given with a word of reason, and wider than
    what was asked: not messages and printed terms alone.) Of the second — whether the arc
    ends with one byte type, the library's byte being a `Nat` and the toolchain's and the
    host's an `Int`; the agent's lean yes, as the last stage —: "yes, but the clean way to
    do it is probably by defining types equivalent to Byte and ByteString. Let's discuss the
    details of that, and I am definitely open to any arguments you have why we should not do
    that, or that we should do something else." (A direction, put up for discussion in the
    same words: nothing of it is ruled.) What it settles: K's sources call the library's
    types and functions wherever that makes K's code cleaner — ruling 43's, no longer held
    to a name's text —, and §4's list of the library's programs K runs grows with what K
    calls, its wording the agent's and reported with each landing. Built of it: K's
    printers give text — a name, a level, a term, a verdict's line, the counts — and so
    does the source tree's writer, with the replay's command on texts (`DECISIONS.md`,
    Programs and the back end, "K's printers and the source tree's writer give text"). The
    agent's, reported with the build: that a printer shows raw bytes which are no UTF-8
    as escapes, where a boundary refuses them; that a level's normal form now orders two
    names by the library's order of two texts, which K therefore runs (§4); and that the
    import's JSON keys stay bytes. Of a byte type it built nothing: the tree then held four
    forms of a byte — the toolchain's `Int`, the text module's `Nat`, Lean's `UInt8` and
    `ByteArray` in the programs that were no toolchain's, and the compile system's `Nat`.
    (The names of the two types and what the arc leaves alone are ruling 68's; their shape
    and what is built of them, ruling 69's.)

68. *The byte types are to be `UInt8` and `ByteArray`, other fixed-width integers to follow;
    the compile system is not ported with them; the work is the library, with the toolchain
    as its first user.* With the report of the port's second stage the agent put three
    decisions, a lean each. Of the first — a level's normal form now orders two parameters'
    names by the library's order of two texts, an edit of the agent's instrument that the
    agent kept, so that K runs one more function of the library on a checking path (§4):
    keep it, the lean, or take that line back —: "1: keep it". Of the names of the two types
    ruling 67 left under discussion — Lean's `UInt8` and `ByteArray`, the lean, as `String`
    and `Char` took Lean's names (rule 17), or `Byte` and `ByteString` —: "2: let's plan for
    UInt8 and ByteArray, with an expectation of expanding to other fixed-width integer types
    eventually." Of the scope — the compile system, the platform's libraries and the machine's
    model, which hold a byte as a `Nat` and a run of bytes as a list, left as they are in
    this arc, the lean, or the kernel's view moved now —: "3: we can limit porting the
    compiler world now. Focus on establishing a good std library and the toolchain as
    dogfooder with only enough compiler updates to not break it completely when core things
    change. Let's proceed with the next stage." (The first a bare assent to a stated lean: a
    checkpoint. The second an assent with a direction of the owner's own added, the other
    fixed-width integers. The third given with its direction, and wider than what was asked:
    it says what the work is.) What it settles: the library's byte is to be a type named
    `UInt8` and a run of bytes `ByteArray`, types of the library's own as `String` and `Char`
    are, in a shape that `UInt16` to `UInt64` can follow; the work is a good standard library
    and the toolchain written on it; the compile system's files are edited only as far as a
    change of the library or the toolchain would otherwise break them; and the port's third
    stage — messages, records and lines — is released. Not ruled, the agent's to design and
    to put before it is built: the shape put with the discussion, which no word answered — a
    byte stated in full in its view, a number with the evidence that it is below 256; a byte
    array opaque behind a view, each function with a law over the list of its bytes;
    `String` rebuilt on it; one host file where there are two; the engines still handing
    lists of numbers (rule 26); a tie to Lean's in a file apart —; what arithmetic a `UInt8`
    has; and the order, the agent's as said with the discussion: the text port's third and
    fourth stages, then the two modules, then the toolchain's raw input and its host calls.
    The agent's reading of "not break it completely": the compile system's gates are kept
    passing by the smallest edit, and nothing of it is rebuilt on the new types. Built of
    it, the port's third stage: a message is a text — the answer of a call that can refuse
    (`Tried`), a gap's mark, the messages of a load's records and a kept check's lines of
    them —; the facilities' printer of a term and a goal gives text; the view's
    `record_line`, `facts_text` and `search_lines` are texts; and the spelling that stood
    in for bytes a printer built (ruling 43) is gone with its last caller
    (`DECISIONS.md`, Programs and the back end, "A message and a record's line are
    text"). The agent's, reported with the build: that raw bytes shown in a message — a
    term's string literal, a tactic library's answer that did not read, a string of the
    export's header — go through the printer's rule of ruling 67; that a message cut to a
    length is cut at characters, where it was cut at bytes; that a kept check's record
    with a line that is no UTF-8 is no record; and that the files of the compile step and
    of the search were edited where a call they make changed its type, and no further.
    With that report two decisions, a lean each: a text's first n characters as a function
    of the library — left written out at its one site, the lean, since Lean's word for it,
    `String.take`, would stand beside the module's `String.take?`, which cuts at a byte
    offset; or added, the pair that cuts at bytes renamed —; and what comes next — the rest
    of the text port, the lean, or the byte types now. The owner: "Good. 1: leave written
    out, 2: finish the text port -- proceed." (Two bare assents to stated leans:
    checkpoints, each cheap to reopen.) Built of it, the port's fourth stage: no function
    takes a symbol's text apart as bytes — a prefix and a suffix are tested, a number after
    a prefix read and a name split by the text module's functions, and the copy of a
    symbol's bytes (`chars_of_sym`) is gone —; the C text of a program is text from the
    name it mangles to the file it is written to; and K's import reads a string of the
    export as a text — a key is asked for as one, a record's kind and a name's component
    are texts, a string that is no UTF-8 is no such string (`DECISIONS.md`, Programs and
    the back end, "A symbol's text is cut by the library; the C text and a string of the
    export read are text"). The agent's, reported with the build: that the JSON reader's
    TREE still holds a string as its bytes, as a source tree holds a string token, and the
    accessors are the boundary that refuses — the parser's own functions and the proofs of
    them are restated once, with the byte types —; that a number literal's digits and a
    string literal's bytes are taken raw, as before; that a record whose kind is no UTF-8
    is malformed as "kind", where its message showed the bytes; that an argument of a run
    which did not read is shown as a printer shows bytes; and what is still bytes after it,
    each until the byte types (`OPEN.md` §3). (The shape this ruling left to be put is
    ruling 69's.)

69. *The byte types' shape: a byte stated in full with no arithmetic until something needs
    it, a run of bytes opaque, and the host handing plain data that the library converts.*
    With the text port finished the owner: "Let's proceed with the byte types' design". The
    agent put the design ruling 68 had left to be put — a byte, `UInt8`, a number with the
    evidence that it is below 256, stated in full in its module's view as `Char` is, the
    other widths to follow as types of the same shape in the same module; a run of bytes,
    `ByteArray`, an opaque type in a second module, known by the list of its bytes and by
    one stated law a function; `String` rebuilt on it, what well-formed UTF-8 is and a
    literal's form as they are; one host file where there are two; a file apart, which no
    program loads, proving the two types Lean's — with what is to move onto the two types
    (the toolchain's raw input, K's own data for a string literal of Lean's, the some sixty
    ordinary programs and pins that use Lean's two types, the compile system by the
    smallest edit), and with a trial it had not been asked for, said first: the two modules
    and a program that scans host bytes, outside the tree, accepted by the checker and run
    alike by the evaluator, the Rust engine and a native binary with nothing of an engine,
    the erasure or the Rust reader changed, at 3.3 times the time and 2.6 times the memory
    of the same program on plain lists of integers — "I did not design around it". Three
    decisions, a lean each. (1) "Does `UInt8` get arithmetic now?" — not yet, the lean:
    conversions, equality and order only, since nothing in the toolchain does arithmetic on
    a byte, the rule fixed now, that each operation will be Lean's of that name, computed
    on the numbers and wrapped modulo two to the width, the first user in sight SHA-256's
    words as `UInt32`; or Lean's wrapping set now, with no user. (2) "Is `ByteArray`
    opaque?" — opaque, the lean: its representation can later change, to a packed buffer
    say, without touching a consumer or its proofs, and code that scans asks for the list
    of bytes once and recurses on it; or stated in full as a list of bytes, on which every
    consumer's proofs then depend as today. (3) "Who makes a `ByteArray` from what the
    host hands over?" — the library, the lean: the host hands plain lists of numbers, as
    now, and an ordinary library function converts, so that no engine learns the type
    (rule 26) and the shape is ruling 42's kernel interface, at the cost of one pass over
    the bytes a host call; or the engines, host calls declared at the library's types and
    building them, with no pass, the engines reaching through a view and the host trusted
    for the type's invariant. With them the agent's own choices, "say if any should
    change": a byte a number with its bound and not Lean's bit vector, the tie proving them
    the same; no operator and no numeral at a byte, `(UInt8.ofNat 65)` and `(UInt8.toNat
    b)` written out; one module for the fixed-width integers and one for the byte array;
    and "No packed buffers before the compiler exists" (`SHAPE.md` §5) standing, these
    being types of the logic while the engines still hold lists. And an order of four
    landings — A, the two modules, their tests and the tie file, additions only; B,
    `String` on `ByteArray`; C, the host file, the toolchain's raw input and K's literal
    bytes, with the full replay; D, the ordinary programs and pins, the old byte file and
    the second host file deleted —, the page ending: "Do you agree with the three leans,
    and shall I build landing A: the two modules, their tests and the tie file, with no
    existing file changed?" The owner: "Agreed with the three leans: proceed". (Three bare
    assents to stated leans: checkpoints, each cheap to reopen. The agent's own choices
    put with them are answered by the same word and no other. "proceed" answers the
    question the page ended on: landing A is released; the agent's reading, that each
    later landing is released when it is come to.) What it settles: a byte has conversions,
    equality and order, and its arithmetic waits for something that needs it, by the rule
    stated; a run of bytes is opaque in its view; a host call hands plain data and the
    library makes its types of it, no engine learning them; and landing A is to be built.
    Built of it (`DECISIONS.md`, Files, modules and views, "The library's byte and its
    run of bytes are two modules behind views"): the byte's module (`v3/std/uint`) and
    the byte array's (`v3/std/bytearray`), their example run on the three engines
    (`v3/examples/bytes`), the file that proves the two types Lean's
    (`v3/std/tie/bytes.shard`), and the library's gate over them; no existing source was
    changed, and nothing but the example stands on the two types yet. The agent's, in
    building it and reported with the build: the names inside the two views — among them
    `UInt8.ext` where Lean's word is `UInt8.toNat.inj`, `ByteArray.ofList` for Lean's
    `List.toByteArray`, and `ByteArray.get?`, the byte at an index or nothing, where Lean's
    `ByteArray.get` takes evidence —; a second way
    to make a byte, `UInt8.ofNat?`, which answers nothing from 256 up; the two functions
    between a run of bytes and a list of numbers; and what each requirement states. On that
    report, which asked whether to build landing B, put the three names up to be changed
    and said the reading of "proceed" above: "Go ahead with B". (The release of landing B;
    no word on the names, which stand, nor on the reading, which stands: C and D are each
    asked for when come to.) BUILT OF IT: a text is a run of the library's bytes —
    `String.toUTF8` answers a `ByteArray`, `String.fromUTF8` and `String.fromUTF8?` take
    one, and what well-formed UTF-8 is stays a definition over numbers, held of a run's
    numbers —; a string literal is the text module's function from bytes written out as
    numbers, `String.fromUTF8Nats`, the same term but for that name, in the loader's three
    readings and to the Rust reader, which is trusted (§4) and was edited in that one name;
    K's symbol file and the toolchain's sources read a text's bytes through one function
    of the helper file; and the text's tie is restated through the bytes'
    (`DECISIONS.md`, Files, modules and views, "A text is a run of the library's bytes").
    §4's sentence on K names the two modules' programs K now runs. The agent's, in
    building it and reported with the build: the literal's function and its name — Lean's
    word `String.fromUTF8` is the function from a byte array with its evidence (rule 17),
    so the function from numbers written out is the library's own —; that a requirement
    of the text's view is stated over the byte array's own function where it has the one
    meant — two runs joined, a size, a piece cut out, the order — and over the numbers of
    a text's bytes everywhere else; six laws added to the byte array's view of what a
    run's numbers are; `String.compareBytes` gone from the text's view, the byte array's
    order saying it; and, a departure from the page's list for this landing, NO
    `Char.ofUInt8`: nothing calls it until the toolchain's raw input is on bytes (§5, no
    design without a consumer). FOUND IN BUILDING IT, mended and pinned, in the loader's
    account above K (§4): the link had K check again, where the views' calls are their
    implementations, only the descent proofs the main line wrote; one an implementation
    wrote from another view's laws — the text's split, whose descent is the byte
    array's — was reported by its account in the implementation's own check, so a
    consumer's linked theorem kept parameters that were none. The link checks such a
    proof in the linked environment too (`KERNEL.md`, the account above K; pin
    `view_link_measured_impl`). The fault refused to call closed what was closed, and
    never the reverse. AND FOUND BY THE PROBE of the Rust reader's edit, which found no
    disagreement of that edit, a hole older than this landing and not mended in it: two
    files that construct one identity are not refused where an implementation linked by
    reach reads one of them, and the program that runs is then not the one proven. The
    report of that build said the hole would be mended next and asked whether landing C is
    then to be built: "Let's continue with C". (The release of landing C; the agent's
    reading, said in the report it answers: the mend first, §5.) THE HOLE IS MENDED AND
    PINNED: where the programs of two lines of a load are joined, what they hold under one
    identity is one program term for term, or the load is refused and nothing is linked of
    it (`LANGUAGE.md`, "One identity, one program"; `v3/pins/reach/ident`). It sets aside a
    grade the owner had assented to in 2026-11 for a file read twice — the modules' hashes
    compared and not the programs, "as long as it doesn't introduce a soundness issue" —:
    the hashes stay and the programs are compared too. The agent's, reported with it: that
    a constant of Lean's library which two files each realize is no clash, and that the
    Rust reader, which is trusted, is left as it was — it refuses nothing the loader
    refuses (`DECISIONS.md`, Files, modules and views; `OPEN.md` §1). BUILT OF LANDING C, its
    first stage: the host file's functions give and take a run of the library's bytes, and
    the source reader scans one, a string token a `ByteArray` (`DECISIONS.md`, Files,
    modules and views, "The source reader scans the library's bytes"). The agent's, in
    building it and reported with it: that landing C is built in stages, each a commit —
    the host file and the source reader; the JSON reader, the Init index and K's literal
    bytes, with the full replay; the records, a run's arguments and trace —; that the
    reader recurses on the list of bytes and not on their numbers; that the externs hand a
    list of integers still, the run made of it at one edge; and the temporary functions
    over the host's own list, each to go with its last caller. §4's sentence on K is as it
    was: K's own files call nothing new in this stage. ITS SECOND STAGE: the JSON reader
    scans a run of the library's bytes and its tree holds text — a string, a key, a
    number's characters —, every theorem of it restated and proven; K's import reads the
    export so; and a string literal of Lean's is a run in K's terms (`LitStr`) and in the
    program trees (`LStr`), the full replay passing. §4's sentence on K names what K now
    runs of the byte array's module on a checking path. The agent's, in building it and
    reported with it: that K's VIEW changed in one signature — `process_lines` takes a
    `ByteArray` —; that a line of the export whose string is no UTF-8 is no JSON, so K's
    read of that chunk ends there (`MALFORMED json`), where the record alone was malformed
    and the read went on (ruling 43's third point said "a malformed record"; the pinned
    export has no such line); and the test cases restated for it. ITS THIRD STAGE, AND
    LANDING C WITH IT: the Init index and the on-demand loader, the records of kept and
    proved checks, SHA-256's input and a run's arguments are runs of the library's bytes,
    a run's trace is text, and the helper file's ways through a list of integers are
    deleted with their last callers. The Init index and the two records are the same
    bytes as before. The agent's, reported with it: that the evaluator's driver still
    hands the host a plain list for a subject program's calls, as ruling 69's third point
    has the host; that the view of `v3/meta` changed in one signature (`program_run`'s
    arguments); the three places that became stricter on input nothing in the tree makes
    (`DECISIONS.md`, Files, modules and views); and that the compile step's drivers keep
    their own lists and convert at the edge (ruling 68). The report of landing C put
    landing D with two choices inside it, a lean each — where the one host file lives:
    `v3/std/host.shard`, the toolchain importing it and `v3/kernel/host.shard` deleted,
    which takes a file out of the trust core's directory, the lean; or the kernel's file
    kept and the library's deleted —; and what a host call hands over: lists of naturals,
    a byte's number being a natural, so that the library converts with no pass through
    integers, at one more row in the evaluator's table of plain types, the lean; or
    integers as before — and asked: "Shall I build landing D with those two leans: move
    the ordinary programs and pins onto the library's byte types, make `v3/std/host.shard`
    the one host file with calls that hand naturals, and delete `v3/std/bytes.shard` and
    `v3/kernel/host.shard`?" The owner: "Go ahead with landing D and your leans". (The
    release of landing D, and two bare assents to stated leans: checkpoints, each cheap to
    reopen. The file's move out of `v3/kernel/` is by this word.) BUILT OF LANDING D
    (`DECISIONS.md`, Files, modules and views, "One host file on plain data; the ordinary
    programs on the library's bytes"): the library's host file is the one host file — the
    World, seven externs declared on plain data, a run of bytes a list of naturals, and the
    same calls over the library's text and run of bytes —, every toolchain source imports
    it, and the kernel's is gone; the tree's ordinary programs, the pins and the two
    contracts stand on the library's `UInt8` and `ByteArray`, each contract's nine axioms
    stated over the externs as declared; a derived rendering answers the library's run of
    bytes; and the evaluator's driver supplies no type of Lean's at an extern. §4's
    sentence on K names the host file by which K's import prints. The agent's, in building
    it and reported with it: that `v3/std/bytes.shard` is not deleted outright — what the
    tie's files cite of Lean's two types stands beside the tie
    (`v3/std/tie/init_bytes.shard`), which no program imports, as the files of ruling 61
    do —; that rule 10's sentence counts SEVEN externs where it said six, the toolchain's
    own file having had a seventh (`read_range`) that the sentence had not counted; that
    the byte array's two functions between a run and a list of numbers are loops inside
    the module that keep no frame a byte, proven the view's; that the driver takes a run
    of bytes at an extern as `(List Int)` beside `(List Nat)`, pins and the search's tasks
    declaring externs of their own so, keeps its own lists as integers, hands the host
    each number by its remainder modulo 256, and performs the seventh extern, which it
    had left stuck; that a contract's proof opens the host file's functions by their
    equations, the host file being a plain file still (ruling 64; `OPEN.md` §3); two
    functions added to the host file for the programs; the smallest edits of the compile
    step's files (ruling 68); and, older than the landing and met by every program once
    there was one host file, that a run of a program's lowered form was linked only by
    what its entry reaches, mended. FOUND BY THE PROBE of that build, which found no
    defect in what the landing wrote, mended and pinned, in the loader's account above K
    and the check that the World is used once (§4): three ways a `bin` was accepted of a
    program its checks had not judged, each older than the landing — the walk of the
    entry's closure stopped after a fixed count of calls and answered the part it had
    walked; the types that box a World were a fixpoint cut off after a fixed count of
    passes; and an extern declared with no World, which the host performs by its name all
    the same, was a pure function to the check. A bin's checks judge the whole closure or
    refuse it, and its roster holds threaded externs alone (`DECISIONS.md`, Programs and
    the back end, "The checks behind a `bin` judge the whole program or refuse it").

70. *The host calls are to go, the kernel's view and the platform's library in their place, as
    an arc of its own; the library's lists come first.* The report of landing D leaned, for
    what comes next, to a mend of how a native build takes a program's own declaration of a
    host function, and offered beside it "the host file as a module behind a view". The owner:
    "For host calls, let's review the current state of affairs. My intent has been to push us
    towards the syscall and platform library interface the compiler workspace has been working
    from -- is the host call refusal task you mentioned in the last overview for this new
    approach, or part of one of the legacy approaches?" The agent: the legacy one — the seven
    externs of rule 10's last sentence, performed by their names in three engines, what a call
    does the axioms a contract trusts —; it withdrew the mend as a lean and the view over the
    host file, which would have stood as a second interface beside the kernel's (ruling 42);
    said that landing D had consolidated the old path, and what of it carries over — every
    program reaches the outside through one file's functions, and what crosses is lists of
    naturals, as at the kernel's view —; and laid out what stands between the toolchain's
    programs and that view (`OPEN.md` §2). The owner: "I think deleting the host calls system,
    expanding the syscall and platform functions necessarily, and reworking the other shard
    execution routes to support the syscall system is an arc of its own to work through at some
    point. I can see starting that now, but I can also see continuing with the overall efforts
    to migrate us off of Init and onto our own library facilities. Which do you think would be
    better to focus on now?" (The direction, in the owner's own words: what the arc is.) The
    agent recommended the library first, lists next — the view's laws and every platform
    function are stated over lists, whose design decides which list functions a statement
    names; the host file is the one library file that cannot become a module in place, so the
    migration ends at this arc; and most of the arc's work lies in the compile system's files,
    which ruling 68 leaves alone —, with the old path frozen meanwhile: no host function added,
    no contract added on axioms, no mend there short of a soundness hole. The owner: "Agreed,
    bring the design for lists as a library module". (An assent to a recommended order: a
    checkpoint, cheap to reopen. The design of lists is to be put before anything of it is
    built.) What it settles: the externs and the axioms about them are not where the system is
    going, and nothing new is built on them; a program that is run and a program that is proven
    of are to stand on one interface, the kernel's view, with the platform's functions libraries
    over it (ruling 42); that work is an arc of its own and follows the library's lists. Not
    ruled, and to be put before it is built: how a view comes to have the host as a second
    implementation and where the model's side of the view stands (ruling 42's open points,
    which ruling 56 named the owner's and the main session's); which calls the view gains and
    in what order; which program moves first; and what becomes of the `bin` form and of the
    check that a World is used once.

71. *The library's `List` is stated in full; a container whose layout and code are its
    module's own is a second, opaque type; what opaque and stated-in-full each mean for a
    dependent's build.* The design of the list module was put with two decisions, the first
    whose type `List` is — the library's own, stated in full in its view with `nil` and
    `cons`, the agent's lean, "callers take lists apart, so the type cannot be hidden"; or
    Lean's kept. The owner: "This is going to be important to get right. What cases currently
    need to take apart a list? My initial position would be to make it opaque, since this is
    a natural type to be used in many places where a program would want to be able to
    representation change at build-time easily." The agent counted — outside the compile
    system 2,496 functions match on a list's constructors, 1,555 recursions end by a list's
    structure with no proof written, and 30 types hold a list of themselves: the source
    tree, the program trees, the evaluator's values, the formatter's tree —, tried a list
    opaque in its view on the toolchain as it stands — a consumer's recursion through a
    function that splits off the first item, under a measure with a proof of decrease a
    function, and its induction through a requirement, accepted; a type that holds an opaque
    list of itself refused by K, by Lean's rule for a type that occurs under another
    (rule 1) —, said that the compile system already lays a list stated in full out as
    linear memory (ruling 46), and put two roles under the one name: the structure — a
    tree's children, a shape matched, recursion and induction —, which must be stated in
    full, and the container — data indexed, added to and handed on —, which bytes have in
    `ByteArray` (ruling 69) and no other type has. Three options: `List` stated in full and
    a second type, Lean's `Array`, the opaque container, built when a program needs it, the
    lean; `List` the opaque container and the type stated in full under a name of the
    library's own; one opaque type and each tree a list of its own. The owner: "I think I
    agree with your position mostly. One distinction to pin down: the difference between
    opaque and transparent here is that opaque allows the module to implement itself
    efficiently such that implementation can be easily used by a dependent build process,
    while transparent requires the dependent to re-implement (and potentially inline) the
    contents as part of its lowering." (An assent in the main — "mostly", and what it leaves
    out was not said: a checkpoint. The distinction is the owner's own, given as what is to
    be pinned down, and stands.) What it settles: the library's `List` is a type of the
    library's own stated in full, which a consumer matches on, recurses over and nests a
    type of its own under; a container is a second type, opaque in its view; and the
    difference between the two for a build that depends on the module — an opaque type's
    layout and code are the module's, made once and used as they are; what is stated in
    full is lowered by each dependent in its own build. It answers ruling 58's unruled line,
    "a type a caller takes apart is shared vocabulary and cannot stand behind a view", for
    this type: it stands in a view, in full, as `Char` and `UInt8` do. The agent's, said to
    the owner in answer and answered by no word yet: that the distinction is one of TYPES —
    whose code touches a value's contents —, and that a FUNCTION stated in full for proofs
    still has its module's code used as it is by a dependent, as the lexer's module has
    (its view names the lexer's source as the meaning and publishes that its code computes
    it), but a function that takes a function, which is made again in each dependent
    (rule 8); that where a value of a type stated in full crosses a seam of compiled code
    its layout is part of the interface (ruling 63); and that the opaque half is not built
    for compiled code — a view that hides how a value stands is not designed (`COMPILE.md`
    §8), and a call an access is its price (ruling 20) —, the three engines running both
    alike. Not ruled: the second decision of the design, what a list function is in the
    view; the container's design, its name and when it is built; a view that hides a
    layout; and nothing of the list module is released to be built.

The text of rules 25 and 26, written from rulings 12 and 13: "LAW 25 and 26 look good to ratify."

Rule 10's sentence on a compiled binary's World is written from rulings 29 and 42; its wording
after ruling 42 is the agent's and has not been read by the owner.

§4's clauses on Init's proofs — in a build's read, and in a load that checks by statement —
and its list of the library's programs K calls are written from ruling 43; their wording is
the agent's and has not been read by the owner.

§4's list for an executable a build of the compile system wrote is written from rulings 35,
40 and 55; its wording is the agent's and has not been read by the owner.

§4's clause on a file's proofs taken as checked is written from ruling 60; its wording is the
agent's and has not been read by the owner.

Rule 21's text is written from ruling 15, which the owner gave as "One minor adjustment to Rule
21" on reading the rule; its second slow check is written from their go-ahead for the ordinary
`Symbol`, whose first step, as put to them, moved the toolchain's check onto the binaries: "Good.
Proceed with the symbol change (full 1-4 scope)". The text as adjusted: "That matches my intent,
and we can consider it ratified."

Design choices the owner approved by bare assent, and the alternatives they were chosen over, are in
`DECISIONS.md`.
