# The shape of shard

What the system is today, what is solid in it, and what is weak or missing. Read this first; the
rules are in `LAW.md`, the reference in `LANGUAGE.md` and `KERNEL.md`.

## 1. In one page

shard is a language for programs and for proofs about them, and the toolchain that checks both.
A source file declares types, functions and theorems. Every declaration is turned into a term of
Lean 4's type theory and checked by a small checker, K. A function is at once a definition in that
logic, which theorems can talk about, and a program, which runs.

```
 source text (.shard, s-expressions)
    │  reader, elaborator, proof steps                     untrusted
    ▼
 declarations ─────────► K, the checker ─────────► accepted, with what it rests on
    │                       ▲
    │                       └─ Lean's Init library, read from Lean's own export
    │  erasure: drop proofs and types                      trusted, for binaries
    ▼
 programs ───► the evaluator                               defines what "run" means
          └──► lowering → C → the C compiler ──► native binaries       unproven, compared with the evaluator
```

Three things carry the design:

- **The logic is Lean's, exactly.** K re-implements Lean 4's kernel and is tested against all of
  Lean's library `Init`. shard gets Lean's standing as an oracle, and Lean's library as the
  reference its own library is proven against, and adds no axioms of its own.
- **Only K is trusted to judge.** Everything that builds terms — the reader, the proof steps, the
  automation — may be wrong; K refuses what does not check.
- **Programs are definitions.** There is no second language for specifications. A function's
  meaning in the logic and the program that runs are derived from one source text.

The toolchain is written in shard and runs two ways: on a small Rust evaluator (the bootstrap) and
as native binaries it compiles from itself. What a program computes is defined by a third, the
evaluator the toolchain contains (`ev.shard`); the two engines stand in for it and must agree
with it and with each other.

## 2. The parts

**K, the checker** (`v3/kernel/k/`, about 6,900 lines). It takes an environment and one declaration
and answers accepted, rejected with a reason, or exhausted (a budget ran out; neither a yes nor a
no). It sits behind one interface of 64 operations, so no other code can build an environment
except by having K check each declaration. Evidence that it is right: it accepts all 57,977
declarations of Lean's `Init` export with Lean's own axiom lists, and passes a battery of 78 cases
built to break it. It is not proven.

**The standard library** (`v3/std/`). It owns the definitions the toolchain and a program run,
and is to own all of them in time (`LAW.md` §1, "The library owns what runs"). Text and bytes
are the library's today, three modules behind views: its text (`string/`) and, under it, its
byte and its run of bytes (`uint/`, `bytearray/`), which a text's bytes are. A string literal is
that text in every file; Lean's `String` is the type of no literal, and no program of the tree
runs on it, nor on Lean's `UInt8` and `ByteArray`, but the pins that hold the engines' rows for
them and the files that prove the library's types Lean's. The library's list is built
(`list/`): a module behind a view that states the type
in full — a consumer builds a list, matches on it and recurses on it — and with it the six
functions that take a function, and holds eight functions that take none behind signatures
with their laws, none keeping a frame of the stack for an element; a file apart proves the
type and every function Lean's (`tie/list.shard`). The text's and the byte array's views are
stated over it — every list a function of theirs takes or answers, and the bytes a string
literal is written out as —, and their implementations are its consumers. The toolchain
and K are on it, and so is every program written on the toolchain's view: the two commands,
the libraries and build programs of the compile system that a build runs, the search's, a
tactic library. The host file, the formatter, `calc`, the tree's other programs and pins,
and what the compile system proves of and compiles — claims, meanings, the models — are on
Init's lists, a list function they call one of the list file's programs
(`v3/std/init_list.shard`), and are to move.
Where such a file calls a function of the text's or the byte array's view that takes or
answers a list it writes the crossing at the call, `(List.toInit (ByteArray.toList b))`,
`(ByteArray.ofList (List.ofInit l))`: the two conversions are the crossing's
(`v3/std/list_init.shard`), each a definition K computes and a loop where it runs, and a
call goes when its file moves to the library's list. A file on the library's list crosses
where it meets the host's: a command's arguments, the evaluator's driver where it performs
a host call, and the text a tactic library is handed and answers, which the evaluator
supplies as Init's list. The rest is still
Init's. All of the library's work is to stand in modules behind views (`LAW.md` §6, 64), and
most of the directory is plain files still: the list file, the crossing, a map, a byte memory, facts on division and
bits, and the file of the host calls (below, "Effects and contracts"). No declaration takes the
identity of a declaration of Init: a function of the library's own carries Lean's word for the
same idea under the library's module (`std.string.String.append`), a file opens the one or the
other, and a name that two visible things answer is refused. A `realize` that attaches a program
to one of Init's own functions is the older route: the list file (`v3/std/init_list.shard`) uses it,
for everything that runs on Init's lists, and so do the files beside the ties (`v3/std/tie/init_*.shard`). K's
own sources call the library: for lists, the list module's functions (`List.append`,
`List.reverse`, `List.map`, `List.length`, `List.take`, `List.drop`, `List.get?`); for
text, which is the library's — a name's, and what K prints of a name, a term and a verdict
—, the text module's functions (a text made of bytes and read as them, decided from bytes,
joined, a number's digits, two compared and ordered), which run the byte array's and the
byte's; and a list goes between K's files and those functions as it is, the two views
being stated over the same list. The helper file imports the list module's view, and it
and the symbol file the text module's, so the four modules are in every toolchain
program's closure; the list file is in none of them.

**Init, Lean's library, as the reference.** `v3/export.sh` builds Lean v4.33.1 and exports its
`Init` library as text. It is a reference: the library's types, and each of its functions that
is Lean's by name and meaning, are proven to be Lean's in files no program loads
(`v3/std/tie/`), CI replays the whole export to test K, and a file may cite a name of it, in
full, `Init.NAME`, or bare under a `use` of `Init` that opens it, a line every source writes for
exactly the names it cites (`LAW.md` §6, 58 and 66). Today every load still reads the export:
the language's own forms — numerals, `if`, `match`, `=`, recursion by a measure — and the areas
not yet ported stand on Init's constants. That core is the last to move, and how is not
designed. A load gives K only the part of Init the file cites. Where the full replay of Init has
left its record beside the export — on a development machine once it has run the replay, in a CI
job from an earlier job's replay of the same export — a theorem enters by its statement and its
proof is not checked again; with no record every declaration is checked in every load. A build's
read, which passes proofs over, takes every theorem by its statement.

**The loader** (`v3/meta/loader.shard`, driven by `v3/tools/load.shard`). It reads a root file and
what it imports, one module per file, and prints one record per declaration: `ACCEPT` for a
checked declaration, `DEFINE` for a function that became a definition, `RUNNABLE` for one that is
only a program, `REFUSE`, `PENDING`, and so on. The records are the system's output; the tests
compare them. Before a root is checked the loader reads it as a build reads it, every function
a program alone, and a function the checker would admit that is another program there is
refused: one accepted function is one program to the check and to a build (`LANGUAGE.md`,
"One function, one program").

**From a function to a definition.** `(fn NAME …)` yields a definition, its equations as theorems,
and a program. Recursion on a smaller piece of an argument is accepted as written. Any other
recursion states a measure, a number that must get smaller, and owes one proof per recursive call
(`NAME.dec_N`). Functions that call each other become one definition the same way. A function that
cannot be given a meaning stays a program, with the reason on its record.

**Proofs.** A proof is `(by STEP…)` with sixteen steps (introduce, apply, rewrite, case-split,
induction, arithmetic, …). Replaying a proof searches nothing. `auto` replays a proof that a
separate tool found and stored in a file beside the source. Arithmetic is linear arithmetic with a
checked certificate.

**Views.** A directory with an interface file (`mod.req.shard`) is a module, and that file, the
view, is the module's spec: the types, signatures and requirements it declares, and what it
states in full — a type with its constructors, a definition, a structure, a function with
its program. A consumer knows the
module by its view alone. The implementation is hidden from a consumer's proofs and may change
freely; a change of the view reaches its consumers. A function the view states in full runs
as stated, and one that takes a function stands there so, each consumer making
its own instance from the text. The implementation is checked against
the view separately, and linked into a program that reaches the view by the loader itself:
nobody names its directory to run or to build one. That check reads the view's text a second
time, beside the implementation's names, and what the view states in full must be there the
declaration the consumers hold, or the check fails (`impl_view_reading`). K itself sits
behind a view; so do the two
halves of the formatter, the library's text, its byte, its run of bytes and its list.

**Effects and contracts.** A program touches the outside through a `World` value it may use at
most once: one caller's conversation with what is outside its process. The kernel stands
behind a view at the level of system calls (`v3/os/world`): the World is opaque, the calls are
`sys_write`, `sys_read`, `sys_open` and `sys_exit`, and what a call does is a law of the view,
proven of the machine's model with no axiom. The platform's functions are ordinary libraries
over the calls (`v3/os/write.shard`, `read.shard`, `whole.shard`). Compiled programs
(`v3/compile/examples`) stand on it today (`LAW.md` rule 10 and §6, 42 and 70).

The older path is host calls (`extern`) that are opaque to the logic: seven, declared in
one file of the library that the toolchain's own programs import as any program does
(`v3/std/host.shard`), each handing and taking plain data — a run of bytes a list of numbers,
the list Init's —, with the same calls beside them over the library's text and its run of
bytes, each making a run of the host's list, or the host's list of a run, across the
crossing (`v3/std/list_init.shard`). A `bin` declaration
names a program's entry point, its host calls, the axioms about those calls it trusts, and the
theorems that make up its contract. The load fails if a contract theorem is missing. The
toolchain's own programs, `calc` and `shardfmt` still stand on this path. It is frozen — no
host function is added, and no contract is added on axioms — and it goes in an arc of its own.
An engine does not yet run a program on the kernel's view: that the host becomes a second
implementation of the view is the direction, and is not designed. The `extern` form has other
users — a hole's constant, a function `find` is to find, the search's tasks —, and what
becomes of it, of `bin` and of the check that a World is used once is decided in that arc.

**Running.** The evaluator runs a program inside the loader (`--run`). `v3/build.sh` compiles one to
a native binary through C. The compiler is unproven: its output is compared with the evaluator's on
every test, and nothing more. Numbers are big integers (a native binary stops at 2^3840); bytes
and strings are lists.

**Two kinds of source.** The toolchain's own files (under `v3/kernel/`, `v3/ast/` and `v3/meta/`)
are ordinary files on
the library's types and, where not yet ported, Init's, and the checker reads them: of the
10,717 functions the loader's binary is made of
— its command, K, everything behind the toolchain's view, the search's library with it, and
the library's text module —,
10,599 are definitions in the logic — 4,792 of them the rows of one generated table, 5,807
written, all of K's among them —, and the other 118
are type-checked and run as programs, all of the search's library and five calls of the
view over it — the four that start a search and go on with one, and the one that gives a
function's value over what it reaches —: six
functions call themselves with no measure, 32 call each other with none, and the rest call
those. What is proven about a toolchain function is that its recursion ends, for 828 of
them (2,080 proofs
beside them, over the facts of `kernel/descent.shard`, a term's derived size and a list's length), and of the JSON parser that a parsed value leaves less input than it was given and that its answer does not turn on the fuel it is defined by (`kernel/json.shard`); nothing else is stated. One check loads the
toolchain's sources this way and checks those proofs (`toolchain_check.sh`); a build and every
test read them as programs alone and pass the proofs over. The files elsewhere carry the theorems. This split is the largest irregularity in the
system.

**Build and gates.** 78 test entrypoints run on both engines and their outputs are compared byte for
byte. With the full replay of Init and the layout check, the whole gate takes about an hour and
a quarter in CI where no job waits for a place, its jobs side by side (pipeline 1001, other jobs
beside them on the runner; not measured on an idle one): `v3` and `native` are each a little over
seventy minutes. `native`'s longest chain is the check of the toolchain's sources, 57 minutes
after an 11 minute build; the compile step's build programs, which replay the proofs kept for
them (§6), are 37 minutes beside it, the lexer's run 9 of them — 81 to 89 while each searched
for its proofs, the lexer's 55 to 67. Where a push changed the toolchain, the walk or its
prover, the same programs are then asked to find their proofs again, that search's time on
top: two hours and four minutes for `native` (pipeline 1012), 59 minutes of them the sweep
asked to find. The gate is not run whole on the development machine.

## 3. What is in the tree

| where | size | what |
|---|---|---|
| `v3/kernel/` | 17,200 lines | the trust core: K (`k/`, 12,800 lines behind a view) and the data it is written over |
| `v3/ast/` | 1,500 lines | the public data: the source tree and its reader, the program trees and the registry of operators, the base definitions |
| `v3/meta/` | 53,300 lines | the rest of the toolchain, one module behind a view (`mod.req.shard`): elaborator, proof steps, loader, evaluator, compiler, search; two commands inside it in `prog/` (`find`, `initindex`) |
| `v3/kernel/test/`, `v3/ast/test/`, `v3/meta/test/` | 72 files | the test scripts (all in `v3/kernel/test/`) and the test programs, each beside what it tests |
| `v3/pins/` | 812 files | small sources, each stating the outcome it expects; 464 cases for the loader |
| `v3/std/` | 8,900 lines | the library: in plain files still, the list file (the programs of Init's list functions, which the tree's programs on Init's lists run), the crossing between the library's list and Lean's (`list_init.shard`: the two conversions, each a definition K computes and a loop where it runs, written at each call where a file on Lean's lists reaches a function of the text's or the byte array's view over a list, and where a file on the library's list meets the host's), a map, a byte memory, facts on division and bits; the host file of the older path of effects (§2) — the World, the seven host calls on plain data, and the same calls over the library's text and run of bytes —; the library's own text, which every string literal and every name of the toolchain is, a module behind a view (`string/`): what well-formed UTF-8 is, as rules of the library's own, a decision for it proven sound and complete, an opaque type whose values hold that evidence, a run of the library's bytes, and functions on it — from bytes, joined, a list of them joined with a separator and with none, compared and ordered, a number's digits and a number read from digits, a prefix and a suffix tested and dropped, a text found in another, a cut at a byte offset that answers nothing inside a character, a split at a separator and a separator replaced —, each stated by a requirement over the view's definitions and its other functions; a character, a type stated in full — a Unicode scalar value with the evidence that it is one —, with its decision and the classes of the ASCII range; and a text as its characters — the list of a text's characters and the text of a list, each proven the other's inverse, over a definition of a character's bytes, and a character a number of times —; the file that ties that module to Lean's text (`tie/string.shard`), read by no program — the definition is Lean's `ByteArray.IsValidUTF8`, the library's `String` is Lean's `String` and back, and each function that is Lean's by name and meaning is proven so: not the cuts, the digits read, the order —, with the programs Lean's own text functions run as beside it (`tie/init_string.shard`, `tie/init_utf8.shard`), which its proofs stand on; the file that ties the character and a text's characters to Lean's `Char` (`tie/char.shard`) — the definition is Lean's `Nat.isValidChar`, a character is a `Char` of Lean's and back, the classes, a character's bytes and a text's list of characters are Lean's —; the library's own byte and run of bytes, two modules behind views on which the text stands (`uint/`, `bytearray/`): a byte, `UInt8`, stated in full — a number with the evidence that it is below 256 —, made of a number modulo 256 and of one decided, compared and ordered; a run of bytes, `ByteArray`, an opaque type known by the list of its bytes, the library's list, with functions on it — made of a list and of numbers, measured, a byte put after, two joined, a byte at an index, a piece cut out, compared and ordered —, each stated by a requirement over that list, with what a run's numbers are; and the file that ties the two to Lean's `UInt8` and `ByteArray` (`tie/bytes.shard`), read by no program — each type is Lean's and back, and each function that is Lean's by name and meaning is proven so —, with Lean's two types as the tie's files need them beside it (`tie/init_bytes.shard`); and the library's own list, a module behind a view that the text's and the byte array's views are stated over (`list/`): the type `List` stated in full, the six functions that take a function stated in full with it — `map`, `filter`, `foldl`, `foldr`, `any`, `all`, each consumer's program its own instance of the view's text —, and eight that take none behind signatures — measured, joined, turned, a prefix and what is left after it, an element at an index, the first, an element a number of times —, each stated by its defining equations and the facts about it as requirements under Lean's names, and none keeping a frame of the stack for an element; with the file that ties it to Lean's `List` (`tie/list.shard`), read by no program — the type is Lean's and back, and each of the fourteen functions Lean's of its name |
| `v3/os/` | 2,700 lines | the kernel as a program has it: the World behind a view at the level of system calls (`world/`) — the calls `sys_write`, `sys_read`, `sys_open` and `sys_exit` with their laws, and the model that is the view's implementation, of which every law is proven —; and the platform's functions, ordinary libraries over the view — `write_all`, `read_all` and a whole file read whatever its size (`write.shard`, `read.shard`, `whole.shard`) —, what each comes to proven from the view's laws alone. The compiled programs' meanings are functions over it (§6) |
| `v3/models/x86/` | 12,300 lines | a model of the x86-64 processor under Linux, begun: a program is bytes, decoded and executed a step at a time; the ranges of memory a process may touch are its state, and the kernel's `mmap` and `munmap` change them; an assembler checked by the model's decoder; the model held to the processor on programs assembled by hand; what is outside a process — the kernel's answers to its calls, an input of a run, and the bytes it has written —, and a file that writes, proven for every list of answers; laws of the model, one rule for each instruction among them, and of a function's stack frame; one demonstration from shard functions to a file that runs, and a trial of low-level code as shard: functions over buffers of machine words, a listing compiled by hand, for each of them the contract of its code, and by those the theorem that the listing's file exits with what the functions compute (§6) |
| `v3/compile/` | 81,600 lines | the compile system (its top level, 16,400 lines, and its pass to x86-64 with the proof, `x86/`, 18,600), libraries of how values stand in memory (`lib/`, 14,000), the platform's modules — input and output, memory, a whole file read into memory that doubles, and one range carved into parts — (`plat/`, 4,500), one directory a program (`examples/`, 32 build programs of programs and 3 of modules behind views, 25,000) and its tests (`test/`); beside each claim and each view's implementation the proofs its build found, kept as text (38 files, 249 proofs, 31 MB, a line a proof). Its first pieces (§6): an intermediate machine and its laws, the statement that crosses a module's seam, a pass from intermediate code to x86-64 instructions with its theorem, a link theorem, a program of six functions over words and one of its command-line arguments, each proven by hand from its definition to the exit status of its file, and twenty-eight programs whose proofs a build program of their own makes from a claim — programs that write in a loop over their arguments, store what they computed, test and count; one that opens a file and reads it; lists made in a buffer, chains of cells in a region and a pool, a tree read from a text; the formatter's lexer, its source unchanged, as a program that reads a file of any size and writes its tokens, on memory it asks the platform for and keeps to its end — its lexing the call of a module behind a view; one that asks the kernel for memory, uses it and gives it back; and one that reads a file of any size into memory that doubles and writes it out —, each proven to end as its value on a World says, and each with its file made by that build but one set of functions — the lexer's of bytes that are the evaluator's word, its file longer than K reads (§6); and seven functions that write in place — a pool's blocks taken and given back, a chain of cells built and given back —, on memory said as pieces that lie apart, tied the same way; the program with a pool stands on that library; and the formatter's lexer, parser and flat printer joined in ONE PROGRAM OF THREE MODULES, `flat`: the lexer's code and the parser's each a module behind a view that publishes what it leaves with its layout, each handed its memory by its caller and proven by its own build; the printer — two functions that call each other over a tree of a type that holds a list of itself, a byte of the text pushed only where there is room — the program's own, with an entry that reads a file whole and carves one range asked of the platform; its file's theorem, of a run within a depth that may end early, linked on no parameter over six views, and its file run on the processor |
| `v3/examples/` | 4,500 lines | `calc`, a calculator with 100 proven claims and a proven contract for its binary; small worked examples of each feature |
| `v3/tools/` | 900 lines | `load` and `prove`, two commands written on the toolchain's view (`load.shard`, `prove.shard`) |
| `v3/tools/shardfmt/` | 1,300 lines | the source formatter, with a proven contract and a gate over every source file |
| `v3/search/` | a README, 2,640 lines and tests | search over programs with unknowns, begun (its 2,900 lines are in `v3/meta/`): `find` asks for which values of a goal's parameters, which fillings of the holes a goal reaches (`(hole NAME)` in a function's body) and which bodies of the functions a program names and does not define, the goal answers yes — a narrowing machine beside `ev` (the same linked program, values that may be unknown), the ways to settle an unknown read off the program's types and, for a hole, off the function it stands in, every answer replayed under `ev` before it is reported; a library (`finder.shard`) with the command over it, and what is found for a function's holes written to the file's sidecar, where a load reads it in the holes' places (its README); and, a trial beside the compile step's prover, a search for a PROOF whose goal is a checker written in ordinary shard that the search's machine interprets (`proof/`, 1,530 lines; `checker.shard`, which hands it a theorem as plain data and has what is found run again by the toolchain's steps): five actions, arithmetic among them, over premises that may be quantified, a function run by its own equations where two terms do not fit as written, the compile step's judge matched term for term where both find a proof, 38 of the 46 written proofs that judge finds again (`LAW.md` §6, 65) |
| `rust_bootstrap/` | 9,000 lines of Rust | the bootstrap evaluator: its reader of shard sources, the toolchain's and any program's, from a file's bytes on (6,000), the engine (1,700), its tests (1,300) |
| `tools/zed-shard/` | | an editor grammar |

Two programs have a contract on the older path of effects (§2): `calc` and `shardfmt` each have
a native binary, built through the unproven C chain, and a contract proven about their entry
point. In both, the contract rests on nine stated axioms about host calls. The programs proven
down to the file that runs, on the kernel's view and with no axiom about a call, are the
compile system's (§6).

## 4. Where it stands

### Solid

- **Parity with Lean is measured.** All of `Init` checks, with Lean's axioms, in the pipeline
  of every change to the toolchain.
- **Three axioms.** Everything else a result rests on is listed on its record.
- **The untrusted layers really are untrusted.** K rebuilds every term it is handed; the proof steps
  and the automation cannot make a false theorem accepted. Each soundness hole found so far has a
  test that fails without its fix.
- **Proofs do not rot silently.** A stored proof is keyed by the statement and everything it cites;
  when any of those changes it is reported stale, not reused.
- **Views hold.** A consumer cannot see through an interface, by construction and not by a
  check: the environment K checks its proofs in never holds an implementation, and neither
  does the table its programs are read against, whatever the order of a load's roots. And a
  program is linked by what it reaches: the implementation behind each view it calls is
  checked on its own, from a fresh start, so a run turns on no order and names no directory;
  and where the programs of a consumer and of such a check are joined, what the two hold
  under one identity is one program, or the load is refused. And what a view states in full
  is one declaration to both sides: a consumer's proofs are of the view's text as the
  consumer's line reads it, the implementation's proofs and programs of that text read again
  beside the implementation's names, and where the two readings are not one declaration by
  structure the check fails, nothing of it is linked and nothing runs (`impl_view_reading`).
- **The toolchain builds itself** to 33 native binaries in about five minutes, and the binaries
  agree with the bootstrap on every test.

### Weak or missing

*Trust.*
- The compiler to native code is unproven. Agreement with the evaluator on the tests is the only
  evidence, and it has been wrong outside them: a binary took the wrong branch of every `if` whose
  condition was not a `Bool` until a program outside the tests showed it (`CHECKS.md`, soundness
  lessons). What is known to differ today is in `OPEN.md` §1.
- The step from a function's definition to its program (the erasure) is trusted by review. The
  program a build reads of a function is held to the erasure by every load that checks; the
  Rust bootstrap's reading is held to it only on the toolchain's own sources and the fixtures
  (`OPEN.md` §1).
- On the older path of effects (§2), which is frozen and is to go: the host-call axioms a
  contract trusts are checked against nothing; a native build performs an extern by its name
  whatever type it is declared at (`OPEN.md` §1); and the checks behind a contract — its
  roster, the World used once — are reviewed and pinned, not proven (`CHECKS.md`, soundness
  lessons).
- K is reviewed and tested, not proven. The export of Lean's library is fetched and built, and
  nothing in the repository fixes its bytes.

*The language.*
- Nearly all of the toolchain's own code is definitions in the logic, but nothing is stated of
  it beyond that its recursion ends and two facts of the JSON parser (§2, "Two kinds of
  source"), so a tool's contract does not reach into the reader or the loader. The formatter's
  contract stops at "the reader is some function".
- Bytes and strings are lists: a text is a run of the library's bytes and a run is opaque
  in its view, but an engine holds a run as a list of cells, a cell a byte. There are no
  packed buffers and no machine-word types that run as machine words.
- No instance search and no user notation: an operation at a type outside a fixed table must be
  written out in full.
- Each recursive call of a measured function needs a proof of decrease, written by hand wherever
  the proof search (`(fulfills NAME auto)`) does not find one — it does not find `n - 1 < n` from
  `¬ n < 2`. The formatter's printer needed 44.

*Proofs.*
- K's own evaluation is slow through measured functions: a closed call gives out at a depth between
  40 and 200. A test at program size cannot be stated as a theorem; it is run against the binary.
- Automation is thin: linear arithmetic, rewriting by named lemmas, a search tool that closes about
  half of calc's 100 claims unaided.
- An unfinished proof never fails a load by itself. Only a binary's contract does.

*Cost.*
- Checking is slow where proofs are long: the x86 trial's proofs load in about 20 seconds
  natively (`v3/models/x86/buffers_run.shard`, 1,772 declarations with what they rest on); the
  full replay of Init takes 7 minutes natively and 76 on the bootstrap.
- A library's own proofs are checked again by every load that reads it, unless the load is
  asked to take them as checked: four fifths of the load of a program's claim, whose
  libraries are files behind no view. A load given `--proved` keeps a record of each plain
  file's check — which bytes, by SHA-256, and which theorems K accepted — and a later load
  of the same bytes passes those proofs over: the library loads in three fifths of the
  work, the x86 trial's proofs in three tenths (`LANGUAGE.md`, "A file's proofs taken as
  checked"; `LAW.md` §6, 60). No build and no gate loads so yet, and a file that sees a
  view has no record (`OPEN.md` §3).
- Every load reads Init today. A file that declares one type loads in about 2.6
  seconds on the loader's
  binary where the load checks, and in 1.2 read as a build reads it — a load that checks
  makes that reading first (§2, the loader), and so reads the index twice —, most of it the
  loader's own
  reading and search of an index of all 57,977 records: the index, 19 MB, is read as a run of
  bytes, and
  from the host's list to the list the loader scans there are four passes over the bytes (the
  host's list made the library's, and that made a run, whose list the loader scans)
  —, and all the tree's loads together take about
  1,200 of those records, 2 MB of the export's 348, which is seven eighths proofs
  (`DECISIONS.md`, Measured). The library is to own the definitions the system runs, and
  Init to stand as a reference it is proven against (`LAW.md` §6, 58): of that the text is
  built, a type of the library's own in a module behind a view (`v3/std/string`; `LAW.md`
  §6, 61 and 64), proven to be Lean's text in a file no program's load reads
  (`v3/std/tie/string.shard`) — a string literal is that type in every load, and the
  toolchain's own sources stand on it, K's names among them (`LANGUAGE.md`, "A string
  literal is the library's text"); the table of Init's facts the Rust reader goes by
  names nothing of Lean's text —; a byte and a run of bytes are built under
  it, types of the library's own in two modules behind views (`v3/std/uint`,
  `v3/std/bytearray`; `LAW.md` §6, 68 and 69), proven Lean's `UInt8` and `ByteArray` in a
  file apart, and a text's bytes are such a run, and the toolchain's raw input is one — a source file, a
  line of Lean's export, the Init index, the records of checks, a run's arguments —, and
  the tree's ordinary programs stand on them, the two contracts among them, the host's
  calls handing plain numbers that the library makes its types of; a list is built, a type
  of the library's own in a module behind a view (`v3/std/list`; `LAW.md` §6, 64), proven
  Lean's `List` in a file apart, and the text's and the byte array's views are stated over
  it, and the toolchain and the programs on its view stand on it: the lists of the host
  file and of the tree's other programs are Init's, a program's run by the list file's
  programs (`v3/std/init_list.shard`), and such a file crosses to the library's list by a call
  wherever it reaches those two views over a list, as a file on the library's list does
  where it meets the host's (`v3/std/list_init.shard`; `OPEN.md` §3 counts the calls); and a library is distributed as
  its source alone, its proofs passed over under records (`LAW.md` §6, 60; `OPEN.md` §3).
- The full gate is an hour and a quarter in CI, and two hours where the
  toolchain or the compile step's prover changed and every kept proof is searched for again
  (§2). A change to
  the toolchain is pushed after the checks it can move, minutes on the development machine, and
  the pipeline's verdict on the whole follows it.

## 5. Decisions most likely to be proposed again

Each of these was considered and turned down, with a reason that still holds. The full list, by
area, is `DECISIONS.md`.

- **Finding proofs of decrease automatically while loading.** A build never searches (`LAW.md`
  rule 14), so a later change to the search cannot change what loads. Decrease proofs are written out.
- **Lean's `mutual` blocks.** Functions that call each other are found by the loader when the last
  one is read; a `mutual` form would state the same fact a second time.
- **Structural recursion across a group of functions.** Not built: it refuses a call that passes
  its argument on unchanged, which most of the formatter's renderers do.
- **Type classes and instance search.** Refused. Instances come from a fixed table, and an interface
  with laws is a structure passed explicitly.
- **Init's functions that cut a text, under Init's names** (`String.startsWith`, `drop`,
  `split`). They take an instance of a pattern class or answer an iterator, and their loops
  are private names of Init's: built once as a trial and set aside. A text is cut by the
  library's own functions (`v3/std/string`; `LAW.md` §6, 58).
- **`sorry` as an axiom.** A theorem with `sorry` is not admitted at all, so nothing can depend on it.
- **`simp` with a lemma database, `omega`.** Rewriting takes its lemmas by name, and arithmetic is a
  certificate, so that a proof replays the same way forever.
- **Proving a test by evaluation inside K.** Too slow (see above). Tests run against the binary.
- **Trusting a hash.** A hash is a fingerprint for reports. Identity is by structure or by a number
  the system minted. Two records name a file's bytes by their SHA-256, each by the owner's
  assent and each a belief `LAW.md` §4 states: the replay's record between two jobs of a
  pipeline, and the record of a file's check.
- **Packed byte buffers before the compile system reaches them.** How a value stands in memory
  is a library's, not the compiler's (`LAW.md` §6, 37): a module's own for a type opaque in its
  view, each dependent build's choice for a type stated in full. Designed before the compile
  system reaches the library's bytes, it would be designed twice.

## 6. Toward the trusted compile system

The goal (`LAW.md` §1) is a compiler from programs to machine code that comes with a proof. This is
what exists towards it and what does not. The design is not written; the statement it is to
be built to is `COMPILE.md`.

**Exists** (`v3/models/x86/`, its README):
- the machine's model: a program is bytes, a step decodes one instruction at the program counter
  and executes it; an assembler whose bytes the model's decoder reads back; the model held to the
  processor;
- laws proven once of the model (`laws.shard`): for each instruction a rule — where the processor
  decodes it at the program counter and the state after it comes to a state, the state before
  does —, what a store leaves as it was, a stored word read back, code unmoved by a store
  elsewhere; and of a function's stack frame (`frame.shard`): the words that stand from the stack
  pointer up to the return address, and what a push, a pop, a callee's return and the function's
  own return make of them;
- a trial of low-level code as ordinary shard (`buffers.shard`, `COMPILE.md` §4): functions over
  buffers of machine words that take the evidence of each access's range, a listing for them
  compiled by hand, and the contract of each one's code, proven against the functions'
  definitions: a sum of products, which writes nothing; a sum written into the buffer it was
  given, which changes no byte outside that buffer's words; and a caller of the two, which
  changes no byte outside that buffer's words and three words of its own stack;
- the step from a listing to the processor (`loaded.shard`): the code of any listing the
  assembler answers for is in place when its file is loaded, proven once from the assembler's
  check; and by it and the caller's contract, that the trial's file exits with the low byte of
  what its functions compute (`buffers_exits`), started with its stack anywhere the model's
  start allows (`stack_ok`); and the same of the demonstration's file, by a contract of each
  of its two functions' code (`demo_run.shard` `demo_exits`);
- a tactic library (`derive.shard`) that writes the proof of a run of a listing's instructions
  from the listing's table; nine of the trial's lemmas are proven by it;
- what is outside a process (`linux.shard`, `write.shard`, `read.shard`): a run takes the
  answers the kernel will give the process's calls — it took some of the bytes offered, it
  failed, it ended the process — and the kernel's files as an input, and ends with a status
  and the bytes written, or ended by the kernel; the system calls `write` to descriptor 1,
  `open` of a path to read and `read` of an open descriptor, each with a rule for each kind
  of answer. A loop that writes or reads all of something is no code of the model's: it is
  compiled (`v3/compile/plat`). Every other
  file's theorem (`exits`) says, in the same words as before, that it writes nothing whatever
  the kernel would answer;
- memory from the kernel (`x86.shard`, `linux.shard`, `mmap.shard`, `maps.shard`): the ranges
  a process may touch are the processor's state, in two lists — those it was started with,
  which nothing changes, and those the kernel has granted since —; `mmap` of new memory adds
  a range of zeros and `munmap` takes a whole granted range away, each by the kernel's next
  answer to such a call — granted, failed, or the process ended —, a list of answers of its
  own that a program's World does not show; no step of the processor changes either list;
- a program's World against what is outside a process (`world.shard`): the model's loop is the
  platform's `write_all` (`send_put`), how a file ends by a program's value on a World
  (`world_res`), and when the outcome of code — a return, or the process's end
  (`linux.shard` `Outcome`) — is a program's value, under a condition on the memory the code
  left (`tied`); and the bytes of a word that
  stands in memory (`bytes.shard` `held_bytes`).

**Exists** (`v3/compile/`, its README; the form is `COMPILE.md` §5):
- an intermediate machine a little above x86 (`ir.shard`): local words, word operations, loads
  of a word and of a byte, stores, `if`, calls, and a return or a tail call at the end of every
  path; and its laws
  (`ir_laws.shard`), among them that a run given more fuel answers the same, and by it a rule
  for a call that returns: a function that calls another is tied to its definition from the
  callee's tie alone;
- the intermediate machine's run has what is outside a process (`ir.shard` `wrun`): an outside
  function's answer may change it or end the process, and a run in which a callee ends the
  process has ended. It is the machine's one run: the answer of code that names nothing
  outside is defined over it, for every outside;
- the one statement about a function's code that crosses a module's seam (`x86/seam.shard`),
  the same for compiled and for hand-written code, stated at the ranges of the moment — what
  the kernel has granted the process so far, and the file's data ranges — and of the ranges
  the code leaves (`COMPILE.md` §5), in two forms: of an answer that names
  nothing outside the process (`realizes`), and of one given on the outside as well, an
  outcome (`wrealizes`);
- a pass, a function from a module's intermediate code to instructions of the model
  (`x86/pass.shard`), and its theorem, proven once (`x86/module.shard` `wmodule_realizes`, and
  `module_realizes` its corollary for answers that name nothing outside): where
  each function the module calls from outside meets the seam's statement, each function of the
  compiled module meets it. Its fragment: a function of at most six parameters and any number
  of locals — the first six in registers, the rest words of the function's frame —,
  expressions of word operations and loads, stores, `if` on a comparison of two words, calls,
  tail calls;
- a link theorem (`x86/link.shard` `start_exits`): a file of a start-up and any lines exits as
  the answer of the function it calls says, where that function meets the statement. The
  start-up is data: a count of words it leaves as a room, the words it pushes, and at most six
  arguments, each a word or the address of one of those words. The theorem is for every start with the stack anywhere: its range and
  the stack pointer are unknowns, held to `stack_ok` (`models/x86/linux.shard`) — the range
  above the code, room under the pointer for the words the file needs. The function's data
  range may reach above the data to what the kernel left there (`start_exits_top`), and the
  memory it is entered with is the start's from the stack pointer up;
- a program of its command-line arguments, proven for every list of them
  (`test/argsum/argsum_run.shard` `argsum_file_exits`): the model states what a kernel leaves at the
  stack pointer (`models/x86/linux.shard` `args_at` — the count, an address for each argument,
  each argument's bytes with a 0 after them), and the file, started with its stack anywhere
  and with any arguments, exits with the low byte of the sum of the decimal numbers given
  after its name. Its intermediate code, by hand, is tied straight to its meaning over a list
  of byte lists;
- a compiled program that writes (`greet_src.shard`, `greet_claim.shard` `greet_file_ends`):
  `greet` is a function on a World — the kernel behind a view at the level of system calls
  (`v3/os/world`) — that writes a text in two pieces with the platform's `write_all`, a
  function over those calls. Its intermediate code, by hand, calls `write_all` as an outside
  function; that function is compiled too, a loop over the one piece of code written by hand
  for every system call (`v3/compile/plat`, `x86/sys.shard`), and stands in a module behind a
  view of its own; the code is tied to the function by the rule for a call that writes
  (`at_put2`); and the file, started with its stack anywhere and on EVERY list of
  the kernel's answers, ends as the function's value on the World a process starts with says:
  the text and status 0, a failed write's status 74 with the bytes taken before it, or ended
  by the kernel. The link for such a file is `start_ends`; `start_exits` is its corollary.
  The tie and the file's theorem are a CLAIM the program's own build proves, and the file is
  that build's product (`v3/compile/README.md`, "A program's file, made by its build") — of
  this program and of the two after it;
- a compiled program that writes in a loop (`say_src.shard`, `say_claim.shard`
  `say_file_ends`): `say` writes each argument after its name on a line of its own, a
  recursion over the arguments on a World. Its intermediate code, by hand, is four functions
  — a string's length, one line, the loop, the entry —, each tied by the rules of a tie
  (`tie.shard`): a rule for each statement form, and for a call of what is itself tied one
  that asks, where the process stopped in the callee, that the caller's World be the
  callee's. In the code a write that stops the process ends the loop; in the meaning the
  arguments after it write nothing — a fact of each of the meaning's functions that the
  program's build states and proves (`stop_walk.shard`) —; the loop's tie joins the two by
  induction on the arguments. The file, started with its stack anywhere, with ANY arguments
  and on EVERY list of the kernel's answers, ends as the function's value says. On the
  processor its test has the kernel take a write in part;
- a compiled program whose code stores (`up_src.shard`, `up_claim.shard` `up_file_ends`):
  `up` writes each argument with every character replaced by the one after it, one write a
  character. The character is computed, so the code stores its word in a scratch word of the
  file's data and writes one byte from there. A tie states a CONDITION on the memory the code
  left (`tie.shard`: `unchanged`, `changed_in`), here that it is the memory given but for
  the scratch word, and has a rule for a store; what a function reads is stated by
  representations with a region (`rep.shard`: a string, a list of strings, the argument
  block, bytes, a scratch word), each with the lemmas a match gives and one that carries it
  over a change of memory elsewhere. The four ties are a rule a statement and those lemmas by
  name;
- the platform's memory module behind a view (`plat/mem_ir.shard`, `plat/ma.shard`,
  `plat/mem`): two compiled functions over the kernel's `mmap` and `munmap`, publishing
  what a call does to the mapped ranges and the memory — a new range of whole pages, zeros
  in it, before the ranges there were, or 0 and nothing changed; a granted range gone, or 1
  and nothing changed —, its laws proven by its own build with no proof written;
- a compiled program that asks the platform for memory (`scratch_src.shard`,
  `scratch_claim.shard` `scratch_file_ends`): a function calls the module's `get` for a
  page, stores a word in it, reads it back and calls `put`; its tie, proven from what the
  module publishes, says the word it answers, the ranges
  left as it was entered with and the memory as it was on all that was mapped — or the
  process stopped on the way with a status the code declares (`tie_f.shard`, `tie_g.shard`,
  `plat/ma.shard`); a caller's tie is proven from that tie alone; and the file ends as the
  meaning says, with 42, or with the declared 75, or ended by the kernel
  (`x86/file_or.shard`). The intermediate machine carries the ranges as state and knows
  neither call. On the processor the file exits with 42, and with 75 under a limit on its
  address space;
- a file of any size read into memory that doubles (`v3/os/whole.shard`,
  `plat/whole_ir.shard`, `plat/wh.shard`, `plat/whole`; `LAW.md` §6, 53): a platform
  function reads an open descriptor in rounds of 65536 bytes until a round gives fewer, and
  the module that realizes it keeps the bytes in a range of the memory module's — where a
  round has no room a range of twice the count is asked for, the words copied, the old
  range given back —, exits with 75 where the kernel has no memory, and publishes the
  buffer it leaves: a new range before the ranges it was called at, with all the file in
  it. Its one law is proven by its own build with no proof written, a loop whose mapped
  ranges change from round to round among its four ties. `show`
  (`v3/compile/examples/show`) stands on it: its file writes out a file of any size — 40
  megabytes on the processor, byte for byte — and ends with 75 under a limit on its
  address space;
- the formatter's lexer on that reader (`v3/compile/examples/lex`): a program over THE
  LEXER'S MODULE (`examples/lex/lexer`, below). Its input is a span of bytes in a region of
  its own, the reader's buffer (`v3/compile/lib/span.shard`); its entry asks the memory
  module ONCE, by the count of bytes read, carves the range for the tokens and the text,
  hands the tokens' part to the module, and writes a line a token from the records the
  module leaves there, read by the layout its view publishes (`examples/lex/toks.shard`;
  `v3/compile/lib/recs.shard` `recs_at`); it gives nothing back — a file's theorem asks
  of an entry's tie only that it fixes the word returned (`v3/compile/x86/file_or.shard`
  `fn_gives_or`). Its file's theorem is linked on no parameter over five views, and its
  file — 9,030 bytes, the first program past what K's evaluation reads — is written of
  the EVALUATOR's value of the file function's term, the build saying that the bytes are
  that engine's word and not K's (`LAW.md` §4 and §6, 55). On the processor it lexes
  every source of the tree as its meaning says, and a file of five megabytes;
- the formatter's lexer, parser and flat printer as ONE PROGRAM OF THREE MODULES
  (`v3/compile/examples/flat`; `LAW.md` §6, 56, 57 and 63): `flat FILE` reads a file whole,
  lexes it, parses the tokens into the formatter's tree and writes each node at the top on
  a line, the three functions' text unchanged. THE LEXER'S CODE AND THE PARSER'S ARE EACH A
  MODULE BEHIND A VIEW (`examples/lex/lexer`, `examples/flat/parser`), proven by a build of
  its own. What crosses a seam is published WITH ITS LAYOUT: the tokens, records of three
  words, by a file both modules import (`examples/lex/toks.shard`), the tree, a node a
  block of five words and a list linked through its nodes, by the file the printer is tied
  on (`cst_at.shard`). A module is handed the range it writes by its caller and leaves
  the rest of memory as it was: the lexer starts its allotting library there and cannot
  fail; the parser builds the tree where it will stand — a block taken at a mark, each
  taking tested, a frame opened only under a limit of a thousand open at once, the
  process ended with 75 where either fails —, the tree and the frames said as pieces that
  lie apart while they are written (`cst_own.shard`, on `v3/compile/lib/own.shard`), and
  by hand the tree so left is the one the printer is tied on, no deeper than the limit
  (`cst_stand.shard`). The printer is the program's own module: its two functions call
  each other and are tied within a depth, the one from the other's tie as a hypothesis,
  and the text is made a byte at a time with NO hypothesis of room (`LAW.md` §6, 57;
  `v3/compile/lib/heap_f.shard` `made`). The entry asks the platform ONCE for memory sized
  by the bytes read and carves it for the tokens, the tree and the text
  (`v3/compile/plat/carve.shard`). Sixteen ties and the file's theorem with no proof
  written; the session that links checks six directories and holds the file's theorem on
  no parameter; the file's 14,568 bytes are the evaluator's word. On the processor what
  it writes of every source of the tree is what the meaning gives run by an engine
  (`v3/compile/test/flat_ref.shard`), and it ends with 75 at a thousand brackets open at
  once. The lexer's module is called by two programs, this one and `lex`;
- a file's theorem that asks K to evaluate nothing of the file (`v3/compile/x86/file.shard`
  `pf_ok`, `pf_out`; `LAW.md` §6, 55): the facts of the assembled file — the pass answers,
  the assembler answers, every listing stands in the table of the loaded instructions —
  are one check the file function makes, the function answers the file's bytes where it
  passes, and a claim's statement is of whatever bytes it answers. K runs the check only
  where a build asks it that the function answers the bytes read; and a build asks the
  toolchain's evaluator for the same term's value (`v3/meta` `program_value`), which it
  compares with K's bytes or, of a file K cannot read, writes — saying whose word the
  bytes are (`v3/compile/claim_build.shard`);
- one program through every layer by hand, from its definition to the exit status of an
  executable file: six functions over words with calls, a test and a loop
  (`test/calls/calls_run.shard` `calls_file_exits`). Its intermediate code and the proofs
  above the pass are written out;
- a function of another module behind a view (`examples/tell/strlen/`, `plat/io/`): the view
  states what a caller is given — where the arguments stand in memory as a representation
  says, the call answers what the meaning gives — and, as a law, that the module's code is
  tied so; the law's proof is the module's own build's. A caller's proofs and a file's
  theorem are checked against views, and K lists what each rests on: a caller's on the view
  of what it calls and on nothing below it;
- the link (`LANGUAGE.md`, "The link"): what was proven against views is accepted by K once
  more in an environment where each parameter is its implementation's constant — in the
  session that writes a program's file (`claim_build.shard`, `lib_build.shard`), whose
  theorem rests there on no parameter and on Lean's three axioms.
- the proofs a build finds, kept (`v3/compile/claim_build.shard`, "the proofs kept for a
  module"; `LAW.md` §6, 62): what a walk found for a claim's questions and for a view's laws
  stands beside the claim and beside the view's implementation as text in the sidecar's
  form, an entry a question under the key of an `auto`; a build runs each entry and K checks
  it, searching nothing, and fails where one is missing or no longer runs; a run asked to
  find searches as before; and a file of kept proofs is written only by a run asked to fill
  it (`v3/compile/fill.sh`).

**Does not exist:**
- the step from a definition to intermediate code: no tool reads a definition; intermediate
  code is written by hand or by a producer, and the proofs above the pass are found by a
  program's own build for thirty-two programs and two modules behind views — kept beside
  each claim and each view's implementation, as an
  `auto`'s are, and run again by every build (`v3/compile/README.md`, "The proofs a build
  keeps"; `LAW.md` §6, 62) — and written by hand, a function at a time, for `calls` and
  `argsum`;
- a compiled file's data beyond what its start-up pushes or leaves as a room. A program's
  file and its theorem are made by a build program the project writes, from a claim
  (`LAW.md` §6, 32); no such build reads a `bin` form, and what becomes of that form is open
  (`LAW.md` §6, 70);
- of a process's start, beyond its arguments: the environment and the auxiliary vector; memory
  whose size the arguments decide, and the size check at the entry that goes with it;
- of what is outside a process: standard input, a file written, a descriptor closed, any
  system call but `exit`, `write`, `open`, `read`, `mmap` of new memory and `munmap` of a
  whole range; an allocator over memory the kernel granted that asks for more as it fills
  or gives a block back — the lexer's tokens stand in a part of one range, asked for by a
  proven bound and kept to the process's end —; a
  range grown, given back in part or mapped from a file; a World split between two threads of
  control; a program that fills a buffer and writes it in one call — the one program that
  writes what it computed writes a character a call, and a World has how each write went;
  two programs, `under` and `nums`, make a list in a buffer of their file's data and write it whole,
  its room shown by a test of a length (`v3/compile/lib/fill.shard`) —; a
  tool that drops a definition's World parameter — the twenty-four programs that write have
  their intermediate code written by hand or by a producer, and their ties claimed and
  proven by their builds;
- in the pass: more than six parameters;
- at the seam, hand-written code other than the system call's: a function an author proved
  against a contract of its own — the trial's three contracts are the model's, in their own
  form —, and one that writes memory or keeps a frame; and a module that keeps a low form
  (`LAW.md` §6, 41 and 51);
- a compiled module of a type that is opaque in its view: its layout and the code that touches
  a value are to be the module's own, a caller given an opaque statement of how a value
  stands, with laws, and the access code by the module's build library, by which a
  dependent's build provisions what compiles the module's hidden parts — expected, and not
  designed (`COMPILE.md` §8). Its first consumer is the first compiled program on the
  library's `ByteArray` or `String`;
- any link between the machine's model and what the present compiler emits;
- K's word on a large computed result (megabytes of compiled output): a file's theorem no
  longer needs one, and the bytes of a file past some eight thousand are the evaluator's
  word; nothing shorter of belief is built for them — a module's bytes checked by K apart,
  or the file function compiled by the compile system itself;
- a program an engine runs on the kernel's view (`v3/os/world`): the host as a second
  implementation of the view is the direction, and is not designed (`LAW.md` §6, 42 and 70;
  `OPEN.md` §2).

The previous generation finished two parts of its compile proof in its own logic (the theorem from
its intermediate machine to x86, and its runtime's laws) and left its plan and its machine model
at a tag: `V2.md` §5 and §6.
