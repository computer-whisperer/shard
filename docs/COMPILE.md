# The compile system: the statement

Status: the owner agreed to it as the statement to build to (`LAW.md` §6, 18), and to §5 as the
form a function has between the two ends (`LAW.md` §6, 20). Of it the tree holds a machine's model
and a trial of low-level code (§4, `v3/models/x86`), and of §5 the pass with its theorem, the
first program of §8 through every layer, and programs whose proofs a build program of their
own makes (`v3/compile`). It fixes one
statement, the two ends of the first chain and what crosses from one module to another, and leaves
the rest of the middle open on purpose (§8).

## 1. What it is for

A shard program is to be something programs transform: differentiated, fused, given another
representation, lowered to a machine. K checks each result, so a transformation may be written
quickly, by anyone, and be wrong without consequence. A native binary is the last such step on one
target, not the purpose. The owner: "the verified compute project is wanted much less for 'here is
an x86 program that we have verified has no malicious behavior or buffer overflows', but for the
greater vision of what it means to have a program language that can be manipulated and compiled in
a symbolic fashion."

## 2. The fact

Every transformation, a compile step included, yields one kind of theorem.

A **system** is a relation between inputs and outcomes: started on input `i` it may end with
outcome `o`. A function is a system (on `x` it ends with `f x`). So is a program under an
evaluator, and so is machine code on a machine. A run that never ends, or that stops where the
evaluator has no rule, has no outcome.

```
(def refined_by (p q ri ro) Prop           ; p the specification, q the implementation
  (forall (i j o) (-> (ri i j) (p i o) (exists (o2) (and (q j o2) (ro o o2))))))
```

In words: whenever the specification ends, the implementation, started on any related input, also
ends, and with a related outcome. `ri` relates inputs and `ro` outcomes. They carry everything
particular to a step:

- **representation**: how a value of the specification sits in the implementation's state — a list
  as a chain of cells, or as a flat buffer;
- **preconditions**: an input the step does not cover is related to nothing;
- **events**: what the outside observes (host calls, system calls), as part of an outcome;
- **failures**: an implementation may end early in a failure it declares — memory, stack, an
  integer too large.

What the form settles: the implementation ends (there is no "if it returns, then"); where the
specification has no outcome nothing is claimed; no step count appears in a statement — an
evaluator's fuel is quantified away inside its system.

Three laws, each a theorem:

- **Composition.** `p` refined by `q` and `q` refined by `s` give `p` refined by `s`, under the
  two pairs of relations one after the other.
- **Failures.** Two steps that may each stop early compose to one that may stop early, with the
  failures the last step declares: an earlier step's failure arrives as one of those.
- **Functions.** Between two functions the fact is `∀ x x', ri x x' → ro (f x) (g x')`, the usual
  statement of a change of representation.

K accepts the definitions and the three laws, their binders written out, on no axiom. That was
checked once by hand; no test in the tree holds it.

## 3. Two ways to a fact, one record

- **A pass proven once.** A function `t` from code to code, with a theorem: whenever `t c` is `d`,
  the run of `c` is refined by the run of `d`. For one program the fact then needs `t c = d`. K
  states that where it can compute it. Where it cannot — a large program — an engine runs `t`, and
  the record names the run.
- **A certificate.** Any tool, trusted or not, produces `d` and a proof that `c` is refined by `d`,
  and K checks the proof. This is the route for a transformation whose author proves nothing in
  general. It is cheap where the program is small and its data large: K reads the program, never
  the data.

Both give the same theorem, so both stand in one chain.

An **artifact** is its bytes or its program, the fact about them, and a **record**: each step's two
ends and relations, how its fact was obtained, and what the whole rests on — axioms, models
believed, engine runs (`LAW.md` rule 20, for artifacts).

## 4. Machines

A machine is a library, and K knows none. Its model is a program: one text that theorems are
stated about, that runs — natively, for tests and for search — and that is held to the real
machine by running both on the same input. Machine code is data in the language, so the tools that
search and transform programs reach it as they reach any value.

**The floor is what the processor does.** For x86-64: the registers, the stack pointer and the
program counter among them, the flags, a memory of bytes, and the ranges of it that are mapped
— a process's view of paging, not the page tables. One step reads the bytes at the
program counter, decodes one instruction and executes it. A program is bytes, so every program has
a representation. The model covers the instructions a consumer has needed and no others. Bytes it
does not decode, and an access outside what is mapped, have no rule: a run that reaches one has no
outcome, and no fact can be stated of it. A partial model is sound for that reason, and it grows
by an instruction when a consumer needs one. A machine word is today one of Init's bit vectors and
a buffer's contents one of Init's lists, so a word's range is its type and Init's lemmas apply: the
compile system is not ported to the standard library's types (`LAW.md` §6, 68).

**Notations stand above the floor: several, none universal.** A list of instructions with labels,
a structured form, low-level shard. Each is tied to the bytes by a step with its fact; for the
first, an assembler: labels to offsets, instructions to bytes, and the decoding of an encoding
giving back the instruction. Code that fits no notation is given as bytes, with a proof of its own.

**K reasons about a model in general; engines run it in particular.** The route to a fact about
machine code is §3's, a pass proven once or a certificate. Stepping the model through one program
inside K is for a fragment of a few instructions, a system call's stub.

For each piece of code a machine supplies a system (§2): the inputs — the outside's answers among
them, so that a run has at most one outcome — and the outcomes with their events; and a rule for
linking: code that calls a function may be joined with anything the callee is refined by.

| machine | its code | today |
|---|---|---|
| the logic | a function | a `fn`'s definition |
| shard run | a program as data (`ast/prog.shard`) under `ev.shard`, what it asks of the outside answered from the input | `ev`'s machine is a definition, by its fuel (`ev_term`); the toolchain's own loop (`run_loop`) performs the host calls, the older path (`LAW.md` §6, 70), and is a definition by a count of the calls a run may make. An engine that performs the calls of the kernel's view (`v3/os/world`) is the direction and is not designed |
| x86-64 under Linux | the bytes of an executable file, run on the answers the kernel gives its calls | `v3/models/x86`, begun: sixteen instructions, laws for them, what a kernel leaves at a process's stack pointer — its arguments —, the system calls `write`, `read` and `open` under every answer a kernel may give them, `mmap` and `munmap`, by which the ranges a process may touch change — those it was started with and those granted since are two lists of the state —, a kernel's files, three contracts of code written by hand and one file proven by them to exit as its functions compute; files of compiled code proven so, each of those that deal with the kernel through one piece of hand-written code that the compiled code calls (§5), and two files of compiled code that write — one in a loop over its arguments —, each proven to end as its program's value on a World says (§6) |
| others | a shader language, another processor | when a consumer comes; its floor may be a stated model above the bytes |

No general form of a machine is designed before a second, different machine exists.

**Low-level code** — machine words, buffers, loops — is a subset of shard and not a second
language (the owner's ruling after a trial, `LAW.md` §6, 19). The evaluator, K and every tool work
at every level, and hand-written fast code is ordinary shard. The owner's requirement of it: the
specificity and the performance of C or Rust, no runtime and no evaluator in what runs, and facts
about a piece of machine code — what it does not write — stated and proven. Its form, as the trial
has it (`v3/models/x86/buffers.shard`):

- A function over machine words is the processor's own arithmetic: the model executes an
  instruction by the function the source calls.
- A buffer is a value. In the logic it is its contents, a list of words, and no address appears
  in what a function means. A read or a write takes the evidence that its index is in range — a
  proof, erased like every proof — so the function is total and its code checks no index.
- A function that returns a changed buffer may be compiled to code that writes into the buffer
  it was given. Nothing in the language says a buffer is used once: the code's contract is
  proven or it is not, and where the old contents are still needed it is not.
- What is proven of a piece of code is its *contract*: from a state that holds the function's
  arguments the processor comes to a state that holds its value — in a register, or in the
  buffer's memory — with what the code has left as it was: memory outside a stated range, the
  registers a caller keeps. A contract is §2's fact, its specification "end where you began" (K
  accepts both directions; checked once by hand, held by no test).

Proven there, by hand, from laws of the model stated once (`laws.shard`): the contracts of a sum
of products over two buffers, which writes nothing; of a sum into the first of two buffers,
which changes no byte outside that buffer's words; and of a function that calls the two and
saves two registers on the stack, which changes no byte outside that buffer's words and three
words of its stack. The caller's proof takes each callee's contract as it is stated, and its
frame is laws stated once (`frame.shard`): a state inside a function is described by the words
that stand from its stack pointer up to the return address, and a push, a pop and a return
each take one description to the next. A contract
assumes its code in place; that is proven once, of the first state of the file of any listing
the assembler answers for (`loaded.shard`), and with it the system's statement of the trial's
file: started with its stack anywhere the model's start allows, the file exits with the low
byte of what the functions compute (`buffers_run.shard` `buffers_exits`) — every hypothesis of
the caller's contract met in the state the file's first instructions reach. The proof of a run of
instructions between two branch points is derived from the listing by a tactic library
(`derive.shard`), a certificate in §3's sense; everything else is written by hand. Not shown:
a compiler that derives a contract; a frame that holds variables of its own; a caller of a
function that keeps a frame; a start whose
stack is elsewhere; and anything for
code not of this kind — lists, constructors, integers of any size.

## 5. A function at a module's seam

The owner agreed to this form after it was tried outside the tree (`LAW.md` §6, 20), and
revised one part of it after a library was built behind a view (`LAW.md` §6, 41): a low form is
a module's own, and what crosses a seam is stated against the meaning. What the trial proved
and what it cost is in `DECISIONS.md` ("Measured"). Of the form the tree holds
(`v3/compile`, its README): the intermediate; the seam's statement on the x86 model; the pass and
its theorem, for a function's first six locals in registers and the rest in its frame, expressions
of word operations and loads of a word and of a byte, stores,
`if`, calls and tail calls; the link theorem, for a start-up given as data; a program of its
command-line arguments, proven to its file's exit status for every list of them; and six
functions over words with calls, a test and a loop, proven to the exit status of their file.
Of these two programs the intermediate code and the proofs above the pass are written by hand
(`v3/compile/test/calls`, `v3/compile/test/argsum`). Beside them stand the programs whose proofs a build makes (thirty-two
build programs and two modules behind views, `v3/compile/README.md`): each function's code is tied to its meaning with no
low form between and no proof written (`LAW.md` §6, 33 and 34), and one of them calls a
library behind a view that publishes its function as the form now has it. Every one of them
calls the platform's functions across a seam: `write_all` and `read_all` are a compiled
module behind a view (`v3/compile/plat/io`), a function of it writes memory and the World,
and a program's file is a list of modules, each naming what it imports
(`v3/compile/README.md`, "A file of several modules"). One is the formatter's lexer, its
source unchanged, as a program that reads a file and writes its tokens: its values are of the
meaning's own types and stand as a C program lays them out — the state the loop's own
words, an open token a stretch of the input, the tokens an array of records —, and what
builds is tied by a tie whose answer is a relation — some word, and a memory in
which the value stands — where every other's answers a word
(`v3/compile/tie_r.shard`, `v3/compile/lib/recs.shard`). And one asks the platform for
memory, uses it and gives it back, `scratch`: the platform's memory module is a compiled
module behind a view that publishes what a call does to the mapped ranges and the memory
(`v3/compile/plat/mem`; `LAW.md` §6, 53), the program's functions are tied from that in a
form that may end early in a failure the code declares, a caller's tie proven from its
callee's alone, and its file's theorem says the declared status beside the meaning's
(`v3/compile/tie_f.shard`, `v3/compile/plat/ma.shard`, `v3/compile/x86/file_or.shard`). And
one reads a file of any size, `show`: a module above the memory module reads an open
descriptor in rounds of a fixed count into a buffer that doubles — a range of twice the
count asked for, the words copied, the old range given back — and publishes the buffer it
leaves, a new range before the ranges it was called at, with all the file in it
(`v3/os/whole.shard`, `v3/compile/plat/whole`; `LAW.md` §6, 53). The lexer stands on that
reader too: its input is a span of bytes in the reader's range, a region of its own beside
the allotting library's (`v3/compile/lib/span.shard`), its tokens and the text it writes
stand in the parts of a second range that its entry asks the memory module for by the
count of bytes read, and it keeps both ranges to the process's end — a file's theorem asks
of an entry's tie only that it fixes the word returned (`v3/compile/x86/file_or.shard`
`fn_gives_or`). Its lexing is the call of THE LEXER'S MODULE, behind a view: the program
reads the tokens that call leaves by the layout the view publishes, and holds no code of
the lexer's. And one is the formatter's lexer,
parser and flat printer joined, `flat` (`v3/compile/examples/flat`): A PROGRAM OF THREE
MODULES OF COMPILED CODE, two of them behind views of their own. The lexer's module and the
parser's each publish what they leave WITH ITS LAYOUT — the tokens as records of three
words, the tree as blocks of five (`LAW.md` §6, 63: the owner's ruling for the tokens, "as
the pathfinder") —, are each handed the range they write by their caller, and are each
proven by a build of their own; the parser's code builds the tree where it will stand, of
blocks taken at a mark — each taking tested, a frame opened only under a limit of a
thousand open at once —, on memory said as pieces that lie apart, and by hand a tree so
left stands as the printer reads it, no deeper than the limit. The printer is the
program's own module: two functions that call each other over the formatter's tree, a
type that holds a list of itself, in the form that may end early — a byte of its text is
pushed only where the push's own test found room (`LAW.md` §6, 57). Its entry reads a file
whole, asks the platform once for memory sized by the bytes read and carves it for the
three, and its file's theorem, of a run within a depth that may end early, is linked on
no parameter over six views (`v3/compile/README.md`, "Three modules, one program"). The
tree does not hold:
hand-written code at a seam — but the system call's nine instructions —, a library's
function whose run opens a call that may nest, and a module that keeps a low form (below):
the six modules first written in this form, each publishing a low form, are retired
(`LAW.md` §6, 51).

A module is the unit that is compiled, and a function is what crosses from one module to another.

**A function as a module.** What a module publishes of a function it exports is a view
(`LANGUAGE.md`, "Views"; the owner's direction, `LAW.md` §6, 22, 23 and 41). It states WHAT A
CALLER IS GIVEN: where the arguments stand in memory as a representation says, a call answers
the word the meaning gives, with what the view says of the memory and the World after. The
representation is a published definition of how a value is laid out, a library's (`LAW.md` §6,
37), where the type is public; for a type the view keeps opaque it is to be an opaque statement
of the module's own, which is not designed (§8). That statement is of an
outside function and names no code and no low form; a caller's proof has it as a hypothesis.
And it states, as a LAW, that the module's code is tied so; the law's proof is the module's
own, made by its build. A caller, the author of hand-written instructions for the function,
and a file that links the code are checked against the view: the checker holds the view's laws
as constants with a type and no value, so no proof step reaches what is behind it, and each
proof is listed with what it rests on. A caller's proofs rest on the view of what it calls and
on nothing below it: the callee's callee is the callee's own matter. The meaning
is public: a file's theorem is stated with it. The code as data is BUILD MATERIAL and no part
of the spec: a dependent's build may read it, and a dependent's proof may not rest on it. Today
it is ordinary public definitions in a plain file, which the law names, the pass reads and a
dependent's build imports by name; nothing enforces that no proof opens it. A file's theorem,
proven against the views, is closed by the link: the checker
accepts it once more in an environment where each parameter is the implementation's constant,
and there it rests on no parameter. An executable is written only of a theorem so closed
(`LAW.md` §6, 40): one that rests on a view's law says what the file does if the law holds of
the code behind the view, and it is refused a file. What passes up a chain of calls is what a
view states and no more: how the values that cross stand in memory; the stack need, one number
a function, which the pass adds; and — for a function that writes — what it leaves of memory.

**A function that writes.** A view of a function that writes memory states what stands there
after and what was left alone. The platform's `read_all` is one
(`v3/compile/plat/io`): on a descriptor that is open and a room mapped to write, the call
answers the address after the last byte read, the memory with the bytes stored and nothing
else changed, and the World the library's function gives. A program's own library behind a
view that leaves the memory as it was is called by the rule of such a callee
(`v3/compile/ext_at.shard`). And a view states A VALUE ITS FUNCTION BUILDS, in a range its
caller names: the lexer's module and the parser's, each handed a range as two words, answer
a word and leave a memory that is the call's but for that range, in which the value
stands as a definition both sides of the seam import says — the tokens' records
(`v3/compile/examples/lex/toks.shard`), the tree's blocks
(`v3/compile/examples/flat/cst_at.shard`) —; the layout is so part of the view (§8).

**A meaning and its code; a low form where a module keeps one.** Each function a module
exports has:

1. a *meaning*: the function as its author writes it. A buffer is a list, and no address appears
   (§4);
2. *code*: bytes on a machine.

Between the two a module may keep a *low form*: a shard function over machine words and a memory
of bytes, in which addresses appear and each read and each write carries the evidence that it
lies in the ranges the function was given. It is the module's own (`LAW.md` §6, 41): no view
states it and no caller's proof names it. No module of the tree keeps one. For compiled code the step between a meaning and the
machine is the intermediate code (below), and a build proves the meaning of it directly.

**The fact, and its two parts where a low form stands.** What a module proves of a function it
exports is one fact: where memory holds the arguments as the representation says, the code
answers what the meaning gives. A module that keeps a low form proves it in two parts. From the
meaning to the low form the fact is between two functions, a change of representation (§2's
third law); what is particular to a piece of low-level code is proven here — a loop's
invariant, that two buffers lie apart —, once, whatever code the low form is given. From the
low form to the code the fact is about the machine: the pass's theorem where the code is
compiled, a proof on the machine's model where it is written by hand. Another implementation
proves the second part again and leaves the first: that is what a low form is for, and a
module of one implementation whose proofs a build makes has no use for one. A property of a
function is proven of its meaning, or inside its module of its low form, never of code; what
its code leaves of memory is part of what its view states.

**One statement at the seam.** A caller is given one statement about a function's code, the same
whatever produced the code. It is stated with the function's *answer*: a relation from the
ranges of memory it is entered with, the argument words and a memory to the result word, the
memory after and the ranges after (`LAW.md` §6, 49 and 50: the wording is the owner's).

> The code at this entry is called by the convention, with room for k words of stack. Its
> ranges are the data ranges and whatever the kernel has granted the process so far. Take any
> memory that the machine's memory agrees with on those ranges. Whenever the answer — on the
> arguments, that memory and those ranges — is a word, a memory and ranges: the code returns
> with that word; what the kernel has then granted the process is as the answer's ranges say;
> the machine's memory agrees with the answer's memory on the answer's ranges; every byte of
> the process's own ranges outside the data ranges and outside the k words is as it was; and
> the registers a caller keeps are as they were.

This is §4's contract in one form for every function. What is assumed of a function that is
called and what is proven of a function are the same statement, so a function that calls others
is proven from the statement of each callee and from nothing else about it. The answer is taken
on any memory the machine's agrees with, and not on the machine's own: a compiled caller knows
its callee's answer on the memory of its own run, and the machine's memory differs from that one
in the caller's stack frame.

**The ranges.** What a process may touch is the processor's state: the ranges it was started
with, which nothing changes, and the ranges the kernel has granted it since, which the kernel's
`mmap` adds to and its `munmap` takes from (`v3/models/x86`: `Cpu.segs`, `Cpu.maps`). The
intermediate machine carries the ranges as state — a call of an outside function may leave
others, and it knows neither call —, and what a function does to them is part of what it
publishes: the forms of a tie that say nothing of them mean "left as they were". The *data
ranges* of the statement are fixed for a file: the part of what the process was started with
that the code may read and write, and the rest of it at no permission, so that they cover what
the process's own ranges cover — a kernel then grants a range by the intermediate machine's
ranges exactly where it grants one by the processor's. Of a byte in a range granted and given
back inside a call the statement says nothing.

What a caller's proof is given of a function outside its module is stated against that
function's meaning (`LAW.md` §6, 41; before it, the callee's low form: ruling 22): where the
arguments stand in memory as the view's representation says — a published definition, or a
statement of the module's own —, the call returns the word the meaning gives and leaves the memory
and the World as the view says. Whether the arguments stand
so is a question in the logic, which no program decides. The *answer* the seam's statement is
stated with depends on what made the code. Of a compiled function it is the outcome of its
intermediate code's run, where the run has one (`v3/compile/ext_at.shard` `run_ext`): no
program computes it — it is taken by classical choice, the agent's choice and not ruled
(`DECISIONS.md`) —, the pass's theorem gives that the code realizes it, and the module's law
that it is what the meaning gives. Of the kernel it is the system call's, a function written
over words, a memory and what is outside (`v3/compile/sys.shard` `sys_ext`), whose code is
the one piece written by hand (`v3/compile/x86/sys.shard`); the platform's `write_all` and
`read_all` are compiled functions over it. The author of any other hand-written function
would state a contract from the meaning, under the way memory holds its arguments, and bring
it to the answer a caller runs with by a law of the statement — code that realizes an answer
realizes every answer that says no more (`v3/compile/x86/seam_laws.shard` `realizes_sub`);
the tree has no such function.

**The intermediate.** Between a meaning and its code stands a language a little above the
machine and common to targets: local words, the word operations, loads and stores, `if`, calls,
and at the end of every path a return or a tail call. It has no loop: a loop is a function that
calls itself last. A call takes the callee's answer and runs no body, so a callee may be code
that has no intermediate form. By default nobody proves on it by hand. Two steps cross it:

- the *tie*, from a meaning to intermediate code: where memory holds the arguments as a
  representation says, the code's run answers what the meaning gives, stated at a World
  (`LAW.md` §6, 33). Its proof follows the code's shape — the induction its claim names, a case
  at each test, a rule for each statement —, so a program finds it: a project's build program
  walks the code, K checks what it found, and the proof is KEPT beside the claim, as an
  `auto`'s is, for every later build to run again (`LAW.md` §6, 32 and 62;
  `v3/compile/README.md`, "The proofs a build keeps"). For the two programs of
  `v3/compile/test` it is written by hand;
- the *pass*, from intermediate code to a listing, proven once (§3) and for a module at a time:
  if each function the module calls from outside meets the seam's statement for its answer, each
  function of the compiled module meets it for its own.

**Linking.** A file is a start-up and listings one after another. The start-up is data: a count of words it leaves as a room without writing them, the words it pushes under the room, and what it hands the function it calls. Proven once: a file that holds,
among any other lines, a function that meets the seam's statement exits as that function's answer
says — started with its stack anywhere: the stack's range and the stack pointer are unknowns of
the theorem, held to what the model takes a kernel to promise (`stack_ok`,
`v3/models/x86/linux.shard`), so no address of a buffer is a number in a proof. A file that reads
what its kernel left — its arguments — is linked by the same theorem with the function's data
range reaching above the data: the memory the function is entered with is the start's from the
stack pointer up, and the model states what stands there (`args_at`). What is particular
to one file — that the pass answers this listing, that the listing lies
at these addresses — is closed computation. For a file its build makes it is a check the
file function runs, and the file's theorem is of whatever bytes that function answers
(`v3/compile/x86/file.shard` `pf_out`; `LAW.md` §6, 55): K proves the theorem without
evaluating the file, and runs the check only where a build asks it that the function
answers the bytes read — which it can of a file of up to some eight thousand bytes; of a
longer one the bytes are the evaluator's value of the same term, and the build says so. Hand-written code and compiled code
meet through the seam's statement and through nothing else.

**What a tool writes.** A compile step writes shard: intermediate code, the proofs of ties,
the lemmas those proofs need. One rule holds for it (`LAW.md` §6, 21 and 44): a source file
states everything that is claimed, and nothing an author writes names what a tool made — in a
file a tool wrote beside it, or anywhere else. To delete such a file loses proofs and no
statement's meaning; what stands in it needs no trust, K checking each piece, and no lasting
name. A tool makes shard as source trees and checked terms, never as text read back (31, 44). (Since `LAW.md` §6, 30 a sidecar may also
hold the code of a function's holes; to delete it then makes those holes holes again, and a
theorem about the function pending. No compile step writes such code today.) A statement that an author's text does cite
— a function's equations, the seam's statement of a function — comes from a form in the source
with a fixed shape and name, as a `fn`'s `F.eq_N` and a `derive`'s functions do. The proofs a
walk finds for a claim are KEPT, as the proof of an `auto` is (`LAW.md` §3 rule 14; §6, 62,
which ended the leave ruling 34 gave to make them again at each build): the tree holds the
claim, its proofs `auto`, and beside it the file of what was found, in the sidecar's form. A
build runs those proofs and searches nothing; a run of the project's build program that is
ASKED to fill writes the file, and nothing else does. What a build states of a MEANING — a
function's facts in a process that has stopped — is still made at every build, in its own
session, and no file holds it. Not decided: the name under which a seam's statement cites
generated code; how a tool is handed a definition to read (§8).

## 6. The first instance: a binary

For a program's entry `main`, a function on a World — the kernel's view at the level of system
calls (`v3/os/world`; `LAW.md` §6, 42) —, and the bytes `b` of an executable file:

> `main` is refined by the run of `b` on x86-64 under Linux. On the same arguments and the same
> answers of the kernel, `b` ends as the value of `main` on the World the process starts with
> says: with its status and what it has written, or ended by the kernel; or it stops early with
> a declared failure and a reserved exit code, having written a beginning of what that value
> writes.

What is required of a program is theorems about `main`. None is restated for the binary: each
holds of what the binary did, up to the point of a declared failure. What becomes of the `bin`
form, by which the toolchain's own programs state theirs, is not decided (`LAW.md` §6, 70).

Only the two ends are fixed. The chain between them is assembled from §5's facts: definition →
intermediate code (the tie) → instructions (the pass) → bytes (the link). It starts at the
definition and passes through no program and no erasure. It reaches a function that returns, and
twenty functions that write, three of them
told here (the seventeen more — loops over arguments, a test of a byte, a count, a line made in a buffer, a chain of cells built in a region, cells of a pool freed and used again, a function that calls itself and goes on — are
`v3/compile/README.md`'s). `greet`
(`v3/compile/examples/greet/greet_src.shard`) is a function on a World — the kernel behind a view at the level of system calls (`v3/os/world`; `LAW.md` §6, 42) — whose file is proven to end as its value
on the World a process starts with says, for every list of the kernel's answers — the text
written and status 0, or a failed write's reserved status with the bytes taken before it, or
the process ended by the kernel. `say` (`v3/compile/examples/say/say_src.shard`) writes each of its
arguments on a line of its own in a loop, and its file is proven so for every list of
arguments and every list of answers: a write that stops the process ends the loop in the
code, and in the function the arguments after it write nothing. `up`
(`v3/compile/examples/up/up_src.shard`) writes each argument with every character replaced by the one
after it: the character is computed, so its code stores — in a scratch word of the file's
data — and its file is proven so too. What code says of the memory it leaves is a condition
on it, and what it reads is stated by representations that say where a value stands
(`v3/compile/README.md`, "A program whose code stores"). The statement's last clause — "or
it stops early with a declared failure and a reserved exit code" — has an instance beside a
failed write's in `scratch` (`v3/compile/examples/scratch`), whose meaning's status is 42 and
whose code asks the platform's memory module for a page: its file is proven to end with 42, or with the
declared status 75 where the kernel has no memory or fails the return of it, or ended by the
kernel — which of them by the kernel's answers to requests for memory, an input of a run
that a World does not show (`LAW.md` §6, 49). `show` (`v3/compile/examples/show`) is the
second: it reads the file its argument names, whatever its size, and writes it out, and its
file is proven so for every list of arguments and of answers — or stopped with 75 where the
kernel had no memory for the file. `lex` (`v3/compile/examples/lex`) is the third: the
formatter's lexer on a file of any size, which gives nothing back — its file's theorem
proven and linked, and ITS FILE'S BYTES THE EVALUATOR'S: K's evaluation of what the file
function answers gives out past some eight thousand bytes, so the build has the
toolchain's evaluator run the same term and says that the bytes are its word and not K's
(§3 and §7's engine run; `LAW.md` §6, 55). Of every shorter file K accepts that the
function answers the bytes, and the evaluator's value is compared with them. `flat`
(`v3/compile/examples/flat`) is the fourth, the formatter's lexer, parser and flat printer
as one program of three modules, and it has the clause three ways: the kernel had no
memory, a part of the one range it asked for does not hold the tree or the text, or the
tree would stand more than a thousand frames deep — where its meaning, which has no
limit, goes on. What writes there is the
platform's `write_all`, an ordinary function over the system calls of the kernel's view
(`v3/os/world`, `v3/os/write.shard`) and no extern (`LAW.md` §3, 10; §6, 42).

## 7. Trust, before and after

| | today | for a binary with this fact |
|---|---|---|
| K, Lean's theory, the three axioms | believed | the same |
| definition → program (the erasure) | believed | the same; later a fact per function |
| the lowering, the C generator, `rt.h`, `cc`, libc | believed, compared by test | gone |
| the machine's model and the Linux boundary | none | believed; tested against the processor and the kernel |
| an engine's run of a proven pass | none | believed where K did not compute it, named in the record, repeatable under `ev.shard`; the engines are today's, C-built ones included, until the compiler compiles itself |
| what a call of the outside does | the axioms about the host calls, believed, per `bin` | no axiom: a law of the kernel's view (`v3/os/world`), proven of the machine's model; the host calls and their axioms are to go (`LAW.md` §6, 70) |

## 8. The first build, and what stays open

Two programs go through every layer before any layer is widened:

1. integers that fit a machine word, calls, `if`, an exit code computed;
2. a sum of products over two flat buffers, stated first over lists: one change of representation
   with its fact, then the same chain.

Done means: each binary runs on the owner's machine; K accepts its fact, and the record lists what
it rests on; the build is the project's own shard program, run on its claim; and a fault planted at
each
joint — a wrong byte, a wrong instruction, a pass that drops a branch, an undeclared failure — is
refused. After that the chain widens by what `calc`, `shardfmt` and the loader refuse; a refusal
is a defect of the compiler.

The first stands in the tree from its definition to its file's exit status, the fault at
each joint refused when planted by hand (`v3/compile/README.md`): six functions over words,
the front step by hand. What its file enters is called by the
start-up of the tree's one sample, on that sample's three words. A function that calls
another is tied to its definition from the callee's tie alone, by a rule of the intermediate
machine for a call that returns.

The second is not in the tree as it is stated here. It stood there by hand, in the form §5
first had, with a caller across a seam and a function that writes, and was retired with that
form (`LAW.md` §6, 51). Its one change of representation — a list as words in memory — is
made in the programs whose proofs a build makes, each for data of its own: bytes in a buffer,
cells in a region, blocks of a pool, records in an array (`v3/compile/README.md`). No program
of the tree is a sum over two buffers of words, and none is in a low form.

Across a seam the tree has a program and a library behind a view, each built on its own and
linked, with its faults planted as programs a test runs: a library whose code is wrong under
the same law is left open by its own build, the program's build alone is refused a file,
and a program that links the wrong library has its theorem accepted on the law and no file
written (`v3/compile/test/seam_link.sh`).

Open on purpose: how integers of any size, constructors and reclaimed memory are represented
(§4's form of low-level code does not reach them); the calling convention and the linking rule's
exact form; events and their prefixes at the Linux boundary above the machine's model — the model
has a process's writes and the kernel's answers to them (§4's table), and the platform's
`write_all` is tied to them —; registers; floats; a second target;
how results are stored and reused between builds; names and directories.

Open in §5's form, each found by the trial or by the review before it:

- an outcome other than a return is in the form for the kernel's calls: the intermediate
  machine's run with what is outside a process, the pass's theorem and the link have a call's
  outcome — a return, or the process's end — and the system call is the one function with an
  answer on the outside that is written by hand; `write_all` and `read_all` are compiled over
  it, and one program opens a file and reads it (`v3/compile/README.md`, "A program that
  writes", "A file of several modules"). Not in the form: a file written other than the
  standard output; `close`; a room of a file's own whose size the input decides — a room is a count of words fixed in the file, which the start leaves under the stack pointer (`v3/compile/x86/startup.shard`); memory whose size the input decides is asked of the platform, by the reader of a whole file and by the lexer's entry —; a program that fills a buffer
  and writes it in one call (one that writes a computed character a call is in the tree, and
  a World has how each write went: the two are different functions of it; two programs fill
  a buffer of their file's data and write it, `under` and `nums`, showing the buffer's room by a test of
  a length — `v3/compile/lib/fill.shard` —, three build a chain of cells at a mark in a region of that data and follow it, `rev` and two producers' programs, `back` and `sift` — `v3/compile/lib/region.shard` —, one frees cells one at a time and uses them again, `thrice`, on a pool of blocks beside a region — `v3/compile/lib/blocks.shard` —, one asks the platform's memory module for a page and gives it back, `scratch`, one reads a whole file into memory that doubles, `show` — the reader under it asks for a size it computed and keeps what it was granted from round to round —, and the lexer's tokens stand in a range so asked for, an allotting library started in it, which its entry keeps to the process's end; no library asks for more as it fills, and none gives a block back to the platform); a World a program
  splits or
  hands to a second thread of control; and how a definition's World parameter,
  which no code holds, is dropped by a tool: the tie is by hand and nothing in the language
  marks such a parameter;
- the order of a module's functions: the pass compiles a call, and a tail call, only of a
  function before the caller, or of the caller itself, last, and a call's arguments are
  locals and numerals (`v3/compile/x86/pass.shard`). A walk splits a tie on its locals —
  several, one after another — and never on what a call answered: a function that matches
  on a call's result is cut where it tests. Functions that call each other in a cycle are
  compiled where the call of the later one is a call that may nest, and tied by an
  induction on a bound, the one's tie from the other's as a hypothesis (`duo`,
  `v3/compile/README.md`, "Functions that call each other"); not a cycle through a TAIL
  call of a later function, and not a group in which no one function stands on every
  cycle. The lexer's loop is one function, `lex_bytes` whole, its
  state its locals (`v3/compile/README.md`); a function still answers one word and takes
  six; and a module's code meets the pass only at its file's theorem, after every tie;
- a stack need that depends on the arguments, beyond what is built: a function that calls
  itself and goes on is compiled, its need the words a level for each level of a run's depth
  and the depth a term its tie states (`v3/compile/README.md`, "A function that calls itself
  and goes on"; `LAW.md` §6 ruling 38) — not a tail call of a later function, not a depth
  the fixed step cannot show to fall by arithmetic, and the stack is the process's own, its
  size an assumption a file's theorem states;
- a meaning's own types, beyond what is built: a function that WALKS a tree of a type the
  meaning declares is tied with no proof, by an induction whose cases the fixed step reads
  from the type, the tree standing as a library has it; and two programs READ a text into
  such a tree, built in a region by a function that calls itself twice, and show it or write
  it back, each proven to its file — the second a producer's, from the brief
  (`v3/compile/README.md`, "A tree: a split on any type of the meaning", "A tree
  built, and read from a text") — not a word of more than a byte, not a
  reader whose meaning matches on its text, and the lemmas of how that type stands in
  memory and is built are written by hand for it. A NESTED type — the formatter's tree, a
  node that holds a list of nodes — is READ: its flat printer's two functions are tied
  over it as it stands in blocks of five words, the lemmas by hand
  (`v3/compile/README.md`, "A tree of a type that holds a list of itself"); and BUILT: the
  formatter's parser is tied as code that builds it in place, its nodes and its open frames
  said as pieces that lie apart while they are written, the lemmas by hand
  (`v3/compile/README.md`, "A tree built in place by a loop over tokens"). For a type laid out by a DESCRIPTION — a
  number, or a block of fields — the lemmas are proven once for every type, and a type
  brings one function from its values to descriptions (`v3/compile/lib/shape.shard`; no
  program of the tree stands on its blocks). And for LISTS AS LINEAR MEMORY the lemmas are
  proven once too (`v3/compile/lib/recs.shard`): a list that grows as bytes are read is a
  stretch of the input, one that grows as records are made an array open at the allotting
  library's mark; and a list of ANY type READ as records in a range of its own has its
  lemmas stated once, the type bringing one function from a value to its record
  (`v3/compile/lib/recs_as.shard`: the parser's loop over the lexer's tokens stands on
  it). The formatter's lexer is tied so, seven types and no lemma of any, and
  stands as a program that reads a file of any size, lexes it and writes the tokens a line
  each: its state is its loop's own words, nothing is allotted a byte read, a token is
  three words, and the input is a span in a region of its own — the reader's buffer —
  beside the allotting library's (`v3/compile/README.md`, "Types of a meaning's own").
  Not built there: memory given back — the buffer, the
  records and the lines stay until the process ends —, an array that grows, a store of one
  byte and a value narrower than a word. And for CODE THAT WRITES IN
  PLACE there is a library that says a range of memory as pieces that lie apart, with one
  lemma for a store whatever the rest is (`v3/compile/lib/own.shard`; `LAW.md` §6 rulings
  46 and 47): a function's tie is stated for any rest of the range, a callee's tie is met
  with the pieces it names, and a pool's `alloc` and `free`, a chain of cells built by a
  loop that calls `alloc` and one given back are tied so with no proof written
  (`v3/compile/README.md`, "Memory a program overwrites"); one program's file stands on it,
  `thrice`'s, beside a region whose facts are of the whole memory;
- what crosses a seam for a type: how memory holds a value of it, its size, the ranges it stands
  in. A view's statement names the value and its representation (`LAW.md` §6, 41), in one of two
  forms, by the type. Of a PUBLIC type, stated in full, how a value stands is each dependent
  build's own choice, through a layout library (`LAW.md` §6, 37); where two compiled modules
  pass such a value its layout is published, in a file both import, and a module that changes it
  changes its view. Of a PRIVATE type, opaque in its view, the layout and the code that touches
  it are the module's own: a caller is to be given an opaque statement of how a value stands,
  with laws, and the code that reaches a value by the module's BUILD LIBRARY, by which a
  dependent's build provisions what compiles the module's hidden parts. Neither choice is the
  compile system's. The second form is expected and not designed (`LIBRARIES.md` §5); its first
  consumer is the first compiled program on the library's `ByteArray` or `String`. The first is
  what is built: three functions are so
  published: one of a string of bytes, and two of values of types the meaning declares — the
  lexer's tokens and the parser's tree, each layout a file both modules import (`LAW.md` §6,
  63: the owner's ruling for the tokens, as the pathfinder; the tree's by the same reading,
  which the owner called fine for now);
- placement: a module has no place for constants; the one piece of hand-written code, the
  system call's, is proven for any address a table has its rows at;
- an answer at a seam that a program can compute: the outcome of a compiled callee's run is
  taken by choice, so a caller's intermediate code is not run against it by evaluation;
- what a view states of a function that writes memory: the tree has it for the platform's
  `read_all` and for two modules that build a value in a range their caller names (§5, "A
  function that writes"), their caller the program's entry, which states nothing of itself
  but the word it returns. Not tried: a caller above such a function that is itself called
  across a seam, with what it must then state of the buffer; a function that writes what
  no argument names; a second implementation of such a view;
- hand-written code at a seam other than the system call's: a function over buffers that an
  author proved against a contract of its own, met through the statement, and one that
  writes memory or keeps a frame;
- values narrower than a word; the processor's features; the stack's alignment;
- a witness, for each statement at a seam, that its hypotheses can be met;
- what a tool writes: the name under which a seam's statement cites generated code; a tool's
  reading of a definition, and its stating of a lemma (the proofs of a claim's ties are
  found by a walk over the code, kept, and run again by each build — `v3/compile/README.md`
  — and the verdict on them is the word of the project's own program that runs them, at the
  level the project chooses: `LAW.md` §6, 35).
  The owner expects a compile step to write shard, wants metaprogramming a first-class part of
  the language with no form chosen for it yet, and leans to "a pile of flexible tools rather
  than a fixed process" (`LAW.md` §6, 21).

Also open: a program that does not run to an end — a server, a desktop application. The fact does
not ask that a program be refined whole. Its parts carry their own facts, and the loop around them
may be built by other means (the owner's words: `LAW.md` §6, 18).

## 9. What the owner agreed to

1. §2's fact is the one statement every transformation and every compile step yields.
2. An engine's run may stand where K cannot compute a proven pass's result, named in the record
   (§3, §7).
3. The first trust removed is the back end; the erasure stays believed until a later step.
4. A binary may stop early with a declared failure, and no requirement is restated for it (§6).
5. Low-level code is ordinary shard, in §4's form: a buffer a value, evidence at each access, a
   piece of code's contract with what it leaves unwritten (`LAW.md` §6, 19).
6. A module is the unit that is compiled, and one statement crosses its seam, the same for
   compiled and for hand-written code (§5; `LAW.md` §6, 20). What a module publishes of a
   function is stated against the function's meaning, under the way memory holds its arguments;
   a low form between a meaning and its code is the module's own, to keep or not (§5; `LAW.md`
   §6, 41, which revised the three levels and two facts first agreed).
7. A source file states everything that is claimed: nothing an author writes names anything in a
   file a tool wrote beside it (§5; `LAW.md` §6, 21).
8. How a value stands in memory, and how memory is allotted, is a library a lowering chooses —
   regions, boxes on a heap, another — and no part of the compile system: a project is locked
   to none (`LAW.md` §6, 37; `v3/compile/README.md`, "The compile system and its libraries").
9. An executable is written only of a theorem K holds on no parameter: a tool that writes one
   is the end-to-end check of it (§5; `LAW.md` §6, 40).
