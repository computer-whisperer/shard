# The front of the compile system: what an author writes for a compiled function

**Status: a proposal, 2026-12-22. Not ratified.** The owner asked where the next missing
affordance of the build system is, and released two trials of the agent's answer ("Agreed, run
the two trials and send the entry gap to main"). **The owner has answered its first decision
(§8): a module's statements made by its build (§3.1) is NOT the recommended form — a build is
free to make what it wishes, and the process recommended to a project keeps what a file
depends on written down. §3.1, §3.3 and §5 stand here as they were put, until the page is
written again on that answer.** §2 is what the trials found, read and measured
in the tree. §3 is the proposal, the agent's. §4 is what it does not answer, §5 what it asks of
the owner. Where a claim is a conjecture it says so and names the test that would refute it.
The owner's words that opened it are in §8.

## 1. In one page

**Terms.** A *tie* is the theorem that a function's intermediate code, run on memory that holds
its arguments in a stated layout, answers what the source function gives. A project's build
program finds each tie's proof by a search over the code's shape and keeps it beside the
statement (`LAW.md` §6, 62). An author writes everything else.

**What that is today.** The formatter's lexer, parser and flat printer are 336 lines of source.
Compiled, with their two programs' entries, they stand on 13,006 hand-written lines in
`v3/compile/examples/lex` and `examples/flat`. By kind (§2.1; counted by a script, a file or a
declaration at a time):

| what the lines are | lines | share |
|---|---|---|
| facts of how ONE type stands in memory, a lemma a fact | 3,875 | 30 % |
| the statements of the ties | 2,327 | 18 % |
| a module handed its memory by its caller, and a program's one request carved | 1,654 | 13 % |
| room, cost and depth: quantities a statement assumes | 1,027 | 8 % |
| a library's own lemmas, standing in a program's directory | 895 | 7 % |
| the intermediate code | 735 | 6 % |
| build programs and their lists of lemma names | 735 | 6 % |
| the source and the programs' meanings | 499 | 4 % |
| a meaning restated because the search cannot take it as written | 345 | 3 % |
| what a type SAYS of how it stands: the functions a layout is given | 318 | 2 % |
| the two modules' views | 312 | 2 % |
| imports, comments, small algebra | 284 | 2 % |

The lines an author must write because only they know them — the code, what a type says of how
it stands, the quantities — are a sixth. The rest restates what a library or a rule could hold.

**Trial 1: are the statements by rule?** Mostly. Of the 55 ties, 12 restate a library's own
operation in each module that includes it. Of the other 43, 23 are the image of the source
function's signature under a table (a type, how it stands) and one fixed form a module; 8 more
are, once two known limits of the search are lifted; 12 are invented, and 10 of those are one
pattern written twice, the entry that asks the platform for one range and carves it. By lines, 57 %
of the four statement files is the fixed binders of the tie form, written out in every tie.
What is NOT by rule is the code: the lexer's loop is a design, six source functions fused.

**Trial 2: can a type's layout facts be stated once?** Yes for the one layout tried. The
lexer's tokens are read by the parser as records of three words. The tokens had their own
family of thirteen lemmas; it is now a library's, stated once for a list of any type
(`v3/compile/lib/recs_as.shard`), and the tokens bring one function, a token's record. The
parser's 21 proofs are all found again on it, for 3 % more search. Not shown: a second type on
it (the library is as long as what it replaced for one), and a layout with addresses in it.

**The proposal**, in order (§3):

1. **A module's statements are made by its build, from a table.** An author writes how each
   type stands, once a module, and a row a function: its code, its meaning, and what no table
   gives. The build states the ties. First on the parser's module: its proofs must be found
   again at today's cost, and a made statement that is today's replays its kept proof.
2. **A library ships its lowering**: how a value stands, generic in the type; the lemmas of
   it, once; the names its search is handed; and the ties of its own operations, stated once
   and not again by each module. The record library of trial 2 is the first in that form.
3. **The printer is written in that form**, as the consumer of both.

**Asked of the owner** (§5): whether a build may make a module's statements — it changes what
a person reads in the tree —; the order, this before the printer; and two small points.

## 2. What the trials found

### 2.1 The count

The table of §1 is of the tree at `5cd1936f`, the 39 files an author wrote in the two
directories, kept proofs apart. A file is counted whole where it is of one kind; five files are
split by declaration (`toks.shard`, `lex_rec.shard`, `lex_out.shard`, `cst_at.shard`,
`cst_own.shard`). The assignment of a declaration to a kind is by its
name and was read, not proven: the largest kind, the facts of one type, is everything in the
layout files that is not a definition, not a quantity and not a library's. The script is
kept with the arc's ledger, outside the tree. Two corrections of what the agent told the owner before the trials: the
ties are 55, not "about 45"; and "half is how two types stand" was the layout FILES, a quarter
of which is quantities and a library's lemmas.

Three of the kinds, said longer:

- **Facts of one type.** For the tree: that a node's first word is its kind's number, that a
  list's first node is at its address, that a node closed is a node, each for eight kinds of
  node and three of frame, while the tree is being written (`cst_own.shard`, 2,040 lines of
  them) and once it stands (`cst_at.shard`, 854), and that the one is the other
  (`cst_stand.shard`, 537).
- **A module handed its memory.** Each of the two modules starts an allotting library in a
  range its caller hands it and publishes what it left; each program asks the platform once
  and carves the range. The lemmas of that are written per module and per program
  (`lexer_at`, `lexer_in`, `parser_at`, `parser_in`, the two programs' kits), and an option's
  value is said three times as "0, or the address of what stands" (`toks_or`, `tree_or`, the
  parser's own).
- **Quantities.** `lex` keeps a bound proven by hand of what it writes, four bytes a byte
  read: 399 lines of room for the functions that write its text. `flat`'s same functions test their room and
  have none; its theorem says "or ends with 75" where `lex`'s says that only of the kernel.
  The choice is ruled (`LAW.md` §6, 53 and 57); the count is its price.

### 2.2 Trial 1: the 55 statements

The rule was written down after the lexer's module's five statements had been read and before
the other fifty. A statement is BY TABLE where it is the image of the source function's
signature under

- a table, a type → how its value stands (one fact a parameter; the result's built form);
- the module's one discipline: which form of a tie, with its fixed binders and facts;
- the code's own calls, for the facts of the function table;

and its hints are read off the meaning: an induction where it recurses, a split where it
matches, the ties of the functions its code calls.

| grade | count | which |
|---|---|---|
| a library's operation, restated in the module | 12 | `heap_alloc` ×3, `byte_push` ×2, a record pushed, the tested push, a block taken ×2, a node's block, a string's length ×2 |
| by table | 15 | the parser's `drop_blanks`, `in_levels`, `rev_nodes`, `push_blank`, `close_list`, `close_levels`, `finish`, a frame opened ×3; the printer's copy; the two programs' argument functions ×4 |
| by table, with a stated quantity | 8 | the lexer's loop and its law, the parser's law and `push_node`, the lexer's copy, the printer's three (a depth) |
| by table, of a meaning restated for the search | 5 | a comment pushed ×2, the parser's loop, a token's line ×2 |
| a source function cut at a constructor or a stage of memory | 3 | the two programs' print step, the parser's start |
| invented | 12 | ten are one chain: in each program's entry the bytes counted, one range asked, carved, and a module's answer taken, and the lexer's module's own end; a count of open frames; one cut the search forced |

What it shows and does not:

- The statement is by table even where the code is a design. The lexer's loop holds its state
  in three words and its tokens in an array where the source has two lists; its statement is
  still one fact a parameter, once the state's layout is said (three functions, 25 lines).
- The parser's twelve functions follow their source functions one for one, a list turned
  round in place among them. The representation change is in the layout and the discipline,
  and the statement does not change shape for it.
- The five of a restated meaning cost 345 lines beside their statements. They exist because
  the search takes a test of the meaning only where the code tested, and never splits on what
  a call answered (`OPEN.md` §1). That is the search session's, and is passed to it.
- Ten of the invented are the same chain, written for each program.

### 2.3 Trial 2: the tokens on a generic family

`v3/compile/lib/recs_as.shard`: `(recs_as T f … xs)` says the values `xs` of any type `T`
stand as the records `(f x)`, one after another. Ten lemmas, each taking `T` and `f`: the test
for the end, a record's three words loaded, the values after the first, the list over a store
elsewhere. Each is stated of a list written by its constructors, which is what a tie holds
after its induction on the meaning's own list.

| | before | after |
|---|---|---|
| the tokens' layout file (`toks.shard`) | 308 lines, 11 theorems | 136, 5 |
| a token's bytes as a node's text (`tok_at.shard`) | 192, 5 theorems, one a kind of token | 110, 1 for any type |
| the library, once | — | 253, 10 theorems |
| the parser's module, every proof searched | 57.20 thousand million function entries | 59.13 |

All 21 questions of the parser's module are found. The search does 3 % more work, and no lemma
had to be restated for it.

What it does not show:

- One type stands on the library, so for this tree it is 253 lines for 254. It pays at the
  second type that stands as records.
- The views still publish the old definition (`toks_at`), and the parser's entry crosses to
  the library by one lemma. Restating the views would remove `recs_of` and `toks_at`; it
  means filling four files of kept proofs and is not done.
- A layout with addresses in it is not tried: the tree's blocks, a list linked through its
  nodes, memory still being written. That is where 3,400 of the 3,875 lines are. CONJECTURE:
  the same form holds there — a predicate generic in the type's functions (a node's kind, its
  bytes, its parts), the family once. What would refute it: a tie of the printer's that the
  search loses, or pays several times for, on a family stated over a function for a node's
  parts. The unifier does not solve for a function that stands applied (`OPEN.md` §1), and
  a recursive type wants its size passed as a structure.

## 3. The proposal

### 3.1 A module's statements are made by its build

Today a claim file holds each tie as a theorem written out. Of its lines the tie form fixes
57 %, a table would give most of the rest, and the author's own part is a few lines a tie.

**What an author would write**, in one file a module:

- a table: for each type the module's code handles, the library predicate that says how it
  stands and the type's functions it is given — `(List Tok)` as records by `tok_rec`; a list
  of frames as owned pieces; a truth value as a word;
- the discipline: which form of tie the module's functions have (a relation of an allotting
  library; owned memory that may end early; an entry's word alone);
- a row a function: its code, its meaning, and what no table gives — a quantity (`push_ok`,
  a depth), a split the meaning does not show, a hypothesis in full;
- for a statement that is not by table, the row holds the statement written out.

**What the build makes**: each tie's statement, as a source tree in its session — the fixed
binders, a fact of the function table for each function the code calls, a fact a parameter
from the table, the conclusion, the hints. From there on nothing changes: the search, K, the
kept proofs under the statement's key.

**Who names what is made** (`LAW.md` §6, 21 and 44). Nothing an author writes names a made
tie. A row names code and a meaning, both written by hand. Which ties a tie cites is read off
its code's calls. A file's theorem and a view's law name the entry's CODE. This is ruling
44's second place, a span a build makes whole, and the precedent is in the tree: the facts a
build states of a meaning are made so, and no claim names them (`stop_walk.shard`).

**What is kept.** Only proofs, as today, keyed by the statement they prove. A made statement
is in no file. A person who wants to read it asks the build to show it.

**The test.** The parser's module, 21 ties: 10 by table, 2 with a quantity, 3 a library's, 6
written out. Made from rows, its 21 proofs must be found again for the work they take today
(57 thousand million function entries, §2.3). The sharper check is free where it applies: a
made statement that is today's, term for term, has today's key, and its kept proof replays
with nothing searched. The hand-written statements are not uniform in the order of their
hypotheses, so some will differ there and be searched for.

**Not proposed in its place**: one definition a module that holds the fixed facts, each tie
taking it as a single hypothesis. It needs no tool and cuts as many lines. But the facts of
the function table are a tie's dependencies, and today each tie names only the functions its
code calls; bundled, a change of any function's code would make every kept proof of the
module stale.

### 3.2 A library ships its lowering

The owner's aim is that a library can "establish its own partial compilation system". Read
against the tree, that is four things, each of which exists once by hand and none as a rule:

1. **How a value stands, generic in the type.** A predicate that takes the type's functions.
   `recs_as` is one; `lib/shape.shard` is one for a word and a block of fields.
2. **The lemmas of it, stated once.** Trial 2.
3. **The names a search is handed**: the lemmas, those that carry a fact over a store, the
   rules of a call. One library has them as a function a build program calls
   (`lib/own_kit.shard`); the others are copied into each program's list.
4. **The ties of its own operations, stated once.** Today a module that includes the
   allotting library's code restates that library's ties: 12 of 55. With §3.1 a library's
   rows are included with its code.

A project's type then brings what only it knows: functions from its values to what the
layout holds. That is the 318 lines of the table, against 3,875.

This is also what a module of the standard library would ship beside its view, if its values
are to be compiled into a caller's memory (§4).

### 3.3 Order, each step with what refutes it

0. **No decision needed.** The 895 lines of the owned-memory library's lemmas move from the
   parser's directory to `lib/`. The open row of the printer's recursion is corrected.
1. **Rows, on the parser's module.** The test of §3.1.
2. **The printer, written as rows**: its 32 functions over a tree whose layout is already
   stated. It needs two things whatever the form: one induction for a group of functions
   with no function on every cycle (`OPEN.md` §3), and a result of more than one word. It
   is the measure of the whole: hand-written lines a function, against 37 for a source line
   so far.
3. **Blocks and linked lists as a generic layout**, when a second type of that shape is
   compiled — the reader's tree, for the formatter's gate — and the formatter's tree restated
   on it then. Two types make "generic" honest; one does not (§2.3).
4. **Memory at a seam** when the printer's memory is decided (`LAW.md` §6, 57): the entry's
   chain and the modules' "started in a range handed over" stated once, or an allocator
   behind a view.

## 4. What this does not answer

- **The code.** Nothing here writes intermediate code. It is 6 % of the lines, and where it
  is a design — the lexer's loop — it is the part an author or a model should be choosing.
- **A hidden layout.** A library ships how its values stand, so a caller's code reads them in
  place and the layout is part of the view (`LAW.md` §6, 63, "as the pathfinder"). The
  standard library's modules are to keep their types opaque (`LAW.md` §6, 64). What a module
  with an opaque type ships so that calls into it compile is not designed, here or anywhere.
- **The entry.** A compiled program's entry is written on the kernel's view and the
  formatter's own `main` on the host's; the two are not joined (`OPEN.md` §2). Passed to the
  main session as a need.
- **The search.** A statement wrong in one hypothesis is refused no sooner than a right one
  is proven, and several shapes above are the search's habits. Made statements do not change
  that; they make a wrong one rarer.
- **What a row looks like.** The form of the file is not designed. It is read by the common
  reader into source trees and never made as text (`META.md` §3).

## 5. Decisions this asks of the owner

1. **May a build make a module's statements?** It is within ruling 44 as the agent reads it,
   but it changes what stands in the tree: a person opening a module would read a table and
   rows, and see a statement only by asking the build. Options: (a) yes, tried first on the
   parser's module by the test of §3.1 — recommended; (b) statements stay written out, and are
   shortened by ordinary definitions where that costs no precision; (c) as they are.
2. **The order**: rows before the printer (recommended: the printer is 32 functions, and at
   today's price some ten thousand lines — the agent's guess from the price so far), or the printer by hand now.
3. **The tokens' views restated on the record library** (four kept files to fill), or left
   with the one lemma that crosses.
4. **`lex`'s proven bound**: kept, at 399 lines, or the tested form `flat` has. No
   recommendation: it is the trade ruled in 53 and 57, shown with its price.

## 6. Considered and not proposed

- A tool that reads a definition and writes its code and statement whole. The statement half
  is §3.1; the code half has no rule that keeps the bar of ruling 36.
- A generic layout for blocks now, with the formatter's tree as its one type (§3.3, step 3).
- Lifting the search's two limits here: the search session's.

## 7. Law touched

Read 2026-12-22. Rests on: rules 14, 16 and 17 (a build searches nothing; what a tool finds
stands beside the source; no new surface form — a row is a project's data, not a form of the
language); rulings 20 and 41 (one statement at a seam, stated against the meaning), 21 and 44
(what a tool makes, and who names it), 32 (a project owns its build), 36 (no one layout, no
bound on the system), 37 and 47 (layout and discipline are libraries'), 62 (proofs kept under
the statement's key), 63 (a layout published, as the pathfinder), 64 (the standard library in
modules). `COMPILE.md` §8 leaves "a tool's stating of a lemma" open on purpose: §3.1 proposes
to close that half. Reopens nothing ruled with reasons. It reorders the agent's own list of
ruling 56, where a tool at the front was "not next"; the owner's word for the trials did that.

## 8. The owner's words

2026-12-22, on being told the slice was landed: "The root focus is to compile shardfmt, and by
doing so develop the necessary tools to make future compilations easier. Part of this is by
establishing systems that help us perform the lowering and representation changes with less
case-by-case burden. Another part of this is by establishing what abstraction layers and
modularity surfaces we need in order to reuse this work between projects, and allow libraries
to establish their own partial compilation system." And on the answer: "Agreed, run the two
trials and send the entry gap to main".

2026-12-22, on this page: "In terms of what parts of this are problematic, my hope has been
that we will be able to use claude haiku or similar for bulk lowering effort rather than
needing to automate that section from day one. Establishing memory layouts between modules is
something that needs a solid plan however, and may be something to focus on soon. On your
proposal: the build-time execution (a module's build library, or an executable's build
executable) is free to synthesize the needed materials however it wishes. For establishing the
standards of the process we recommend users to follow, having standalone shard files that
depend on autogenerated definitions that aren't written down anywhere is something of an
antipattern I don't think we should require. A project should be free to do what it wishes and
ignore our standards when it needs, but we should work to enable a clean approach that can work
in most cases."
