# v3/compile/examples

One directory a program: what a client of the compile system writes for each kind of task,
kept as the tree's standing evidence — each is built, proven and run by a test. A directory's
own README says what the program does, what was written for it and how much of that is proof.
`(m)` marks a program a small model wrote from its meaning, the brief (`../PRODUCER.md`) and
the check; the others are by hand.

## Programs that write, proven with no proof written

The client writes the meaning (functions on a World), its code in the intermediate language,
a claim — one statement a function, each proof `auto walk` — and a kit of lemma names. The
build makes every proof, K checks each, and the executable is written from the theorem.

| kind of task | programs | what is new in it |
|---|---|---|
| a program that writes | `greet`, `say`, `twice` (m), `echo` (m), `shout` (m), `wrap` (m) | writes, a loop over the arguments |
| code that stores what it computed | `up` | a store to a scratch word, a memory that changes |
| a test on the data | `skip`, `digits` (m), `flags` (m) | a branch nothing settles beforehand, walked both ways |
| a loop that counts | `tally`, `bars` (m) | induction on a number the code's word stands for |
| a list made in a buffer the caller gives | `under`, `nums` (m), `fills` (m) | room shown by a test of a length (`../lib/fill.shard`) |
| a value of linked parts, built in a region | `rev`, `back` (m), `sift` (m) | cells allotted at a mark, a reserved status where they do not fit (`../lib/region.shard`) |
| memory given back and used again | `thrice` | a pool with a free list beside a region, its memory said as pieces that lie apart (`../lib/blocks.shard`, `../lib/blocks_reg.shard`) |
| code that writes in place, each function's statement for any rest of the memory | `own` (functions, no file) | memory said as pieces that lie apart, one lemma for a store, a callee's statement met with the pieces it names (`../lib/own.shard`, `../lib/blocks.shard`) |
| code that may end early in a failure it declares, with no hypothesis of room | `ownf` (functions, no file) | a tie whose run answers, or has stopped with a declared status on the way to the meaning's World (`../tie_f.shard`); a pool's `alloc` that tests its room |
| memory asked of the kernel, used and given back | `scratch` | the ranges a process may touch as state: `mmap` and `munmap` called by the code, a caller's proof from the callee's tie alone, a file's theorem that says the declared status beside the meaning's (`../map.shard`, `../tie_g.shard`, `../x86/file_or.shard`) |
| a function that calls itself and goes on | `nest`, `mirror` (m) | a run's depth, shown by one check at the entry |
| data that is a tree, read from the input | `tree`, `mend` (m) | blocks allotted at a mark by a function that calls itself twice; a second result through a cursor; room asked of the input (`../lib/grow.shard`, `../lib/scan.shard`, `../lib/tree.shard`) |
| values of the meaning's own types, laid out as a C program has them, nothing made or proven for a type; a file read, and what was made of it written | `lex` | the formatter's lexer, its source unchanged, as a program: the file read into a room as a span of bytes (`../lib/span.shard`) and lexed by ONE loop whose state is its own words, the tokens records in an array open at the allotting library's mark and nothing allotted a byte read (`../lib/recs.shard`, `../lib/heap.shard`), the tokens' lines pushed at the mark and handed to `write_all` in one call, the status saying how it went; a tie split several times in a row; ties whose answer is a relation (`../tie_r.shard`); the room's bound in the input's length, what is written by hand |

## A program that reads a file

| kind of task | programs | what is new in it |
|---|---|---|
| a file opened and read into a room of the program's own, then written | `show` | the kernel's `open` called by the program itself, `read_all` called across the platform module's view — a function that writes memory and the World —, a room shown by one test of a count, and what is written proven from the calls' laws alone |

## A program and a library behind a view, each built on its own, linked

| kind of task | programs | what is new in it |
|---|---|---|
| a call of a function of another module, across its view | `tell` (with its library `tell/strlen/`) | the library publishes what a caller is given and proves a law of its code in its own build; the caller's proofs have one hypothesis about it and no proof written; one file has both modules; in the caller's own build its theorem rests on the library's law and no file is written; the session that links the two closes the theorem on no parameter and writes the file |

## Functions that answer a number, every step proven by hand; modules; hand-written x86

The older line: no World, and the low form, its fact, the tie and the file's run are written
out by hand — what the builds above now make. They stay for what only they show. The six
modules behind views among them publish a low form, the form of a seam before the owner's
ruling that a low form is a module's own (`docs/LAW.md` §6, 41).

| kind of task | programs | what only it shows |
|---|---|---|
| a function proven by hand at every step, and the same function as hand-written x86 behind one interface | `dot` | ten instructions with a contract proven on the processor's model, interchangeable with the compiled module |
| a caller across a module boundary | `sqdiff`, `gap` | a proof that rests on the callee's interface alone; one executable with the hand-written callee, one with the compiled; three modules deep |
| a function that writes into its caller's buffer, and its callers | `addto`, `both`, `total` | an interface that states what is left alone; four modules in one file |

Not an example of a client's work, and so under `../test/`: `calls` (every shape of a call
through the pass) and `argsum` (the command line read in the older form).
