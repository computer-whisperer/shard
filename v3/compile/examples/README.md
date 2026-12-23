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
| a loop whose mapped ranges change from round to round | `hop` | a page held, a new one asked for and the held one given back, n times: a function that returns at other ranges than it was entered with, tied by induction on its count (`../plat/ma.shard`, `../tie_f.shard` `fn_ties_gin`, `fat_tail_g`); no file |
| memory asked of the platform, used and given back | `scratch` | the ranges a process may touch as state: the platform's memory module behind a view (`../plat/mem`), its `get` and `put` called by the code and tied from what the module publishes, a caller's proof from the callee's tie alone, a file's theorem that says the declared status beside the meaning's (`../plat/ma.shard`, `../tie_g.shard`, `../x86/file_or.shard`) |
| a function that calls itself and goes on | `nest`, `mirror` (m) | a run's depth, shown by one check at the entry |
| data that is a tree, read from the input | `tree`, `mend` (m) | blocks allotted at a mark by a function that calls itself twice; a second result through a cursor; room asked of the input (`../lib/grow.shard`, `../lib/scan.shard`, `../lib/tree.shard`) |
| values of the meaning's own types, laid out as a C program has them, nothing made or proven for a type; a file of any size read, and what was made of it written; memory asked of the platform and kept to the process's end | `lex` | the formatter's lexer, its source unchanged, as a program: the file read whole by the platform's reader (`../plat/whole`), a span of bytes in a region of its own (`../lib/span.shard`), and lexed BY THE LEXER'S MODULE, behind a view (`lex/lexer`: ONE loop whose state is its own words, the tokens records in an array open at the allotting library's mark and nothing allotted a byte read — `../lib/recs.shard`, `../lib/heap.shard` —, its tie split several times in a row), in a part of ONE range the entry asks the memory module for by the count of bytes read and carves (`../plat/mem`, `../plat/carve.shard`); the tokens read back by the layout the view publishes, their lines pushed at the mark of the text's own library and handed to `write_all` in one call, the status saying how it went; ties whose answer is a relation (`../tie_r.shard`); an entry tied in the form that may end early, by the word it returns alone — nothing is given back (`../tie_f.shard` `word_only`, `../start_kit.shard` `start_keeps`); the range's bound in the input's length, what is written by hand |
| a program of several modules of its own, each behind a view; a value of the meaning's own type crossing a seam; one range asked of the platform and carved | `flat` | the formatter's lexer, parser and flat printer, their source unchanged, as one program: the lexer's code and the parser's each a module behind a view that publishes what it leaves with its layout (`lex/lexer`, `lex/toks.shard`; `flat/parser`, `flat/cst_at.shard`) and is handed the range it writes; the tree built in place on memory said as pieces (`../lib/own.shard`), printed by two functions that call each other; every allotment past the lexer's tested; the session that links checks six directories (`../plat/carve.shard`, `../lib/heap_at.shard`, `../lib_build.shard` `link_build_by`) |

## A program that reads a file

| kind of task | programs | what is new in it |
|---|---|---|
| a file of any size opened, read whole and written | `show` | the kernel's `open` called by the program itself, in a tie that may end early; the platform's reader called across its view — it leaves a buffer in memory it asked the platform for, a new range before the caller's —, the bytes written from the buffer and the buffer given back; and what is written proven from the calls' laws alone |

## A program and a library behind a view, each built on its own, linked

| kind of task | programs | what is new in it |
|---|---|---|
| a call of a function of another module, across its view | `tell` (with its library `tell/strlen/`) | the library publishes what a caller is given and proves a law of its code in its own build; the caller's proofs have one hypothesis about it and no proof written; one file has both modules; in the caller's own build its theorem rests on the library's law and no file is written; the session that links the two closes the theorem on no parameter and writes the file |

## Proven by hand at every step

Not an example of a client's work, and so under `../test/`: `calls` (every shape of a call
through the pass) and `argsum` (the command line read in the older form).
