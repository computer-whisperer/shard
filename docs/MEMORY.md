# Memory between modules: a proposal

**Status: a proposal, 2026-12-22. Not ratified, and nothing of it is built.** The owner asked
for it ("Go ahead and write your initial proposal for memory between modules", §10), having
said that this "needs a solid plan". §2 is what the tree holds, read that day. §4 is the
proposal, the agent's. Where a claim is a conjecture it says so and names the test that would
refute it. §7 is what it asks of the owner. It proposes libraries and a recipe an author
follows; no tool makes anything (`FRONT.md`, the owner's answer), and a project may ignore
all of it (`LAW.md` §6, 32, 36 and 37).

## 1. In one page

**Terms.** A *view* is a module's interface: what its consumers' proofs may rest on. A *tie*
is the theorem that a function's code, run on memory that holds its arguments as stated,
answers what the source function gives. An *allotter* is an allocator: a library that hands
out pieces of a range it holds (the tree's "allotting library"); its *handle* is the one
word a function is passed to use it, and its *mark* is where the next piece will be taken.

**The question.** Two modules are compiled apart and proven apart (`COMPILE.md` §5). Where one
calls the other and a value made of memory crosses — a list of tokens, a tree, a text —, four
things are agreed between them, and each side's proof rests on the agreement and on nothing
inside the other (`LAW.md` §6, 22):

1. how the value stands in memory;
2. whose memory it stands in, and what each side may write;
3. what happens when there is not enough;
4. how long it stays, and what else must stay for it to be read.

**Today.** Three seams of the tree carry such a value: the reader of a whole file, the
formatter's lexer and its parser. Each answered the four in its own files, by hand, and
differently (§2.1). The lexer and the parser are each handed a range by their caller, in
fixed shares of one request: a share that fills ends the process though another has room.
Nothing is given back and nothing grows. What is the same at each seam is written out at
each: some 1,650 lines of the 13,006 an author wrote for the formatter's three modules, and
ten of the twelve statements there that follow no rule (`FRONT.md` §2). Every choice in it
is a checkpoint: the owner's "as the pathfinder" and "fine for now" (`LAW.md` §6, 63), and
choices of the agent that no word answered.

**The proposal** (§4):

1. **Three words, in one library**: a *region* — a range a run may read and write; a value
   that *stands* by a layout, which says which ranges it reads; and what a call *left alone*.
2. **Three contracts for how a function gets the memory it builds in**, each stated once
   with its rule of a call: a range handed over (what the lexer and the parser have); AN
   ALLOTTER HANDED OVER, the recommended default; and a range of the module's own asking
   (what the reader of a whole file has).
3. **A layout is a library's**, stated for any type. Which form a seam has follows from the
   type. Of a PUBLIC type the two sides share one small file, the type's functions. Of a
   PRIVATE type, opaque in its module's view, the view publishes the statement's NAME with the
   laws a reader needs, and no definition.
4. **Not enough memory**: by default an allotment is tested and the process ends with one
   declared status. "Cannot fail" is a stronger promise a view may make, and its price is a
   bound proven by hand.
5. **Lifetime**: memory is given back a region at a time; a value names every range it
   reads, so what borrows cannot be carried past what it borrows from.

**What an author would then write for a seam** (§4.7): the type's functions, if a new type
crosses; one requirement in the view, in the contract's form; the entry's statement, by rule.
No lemma of the seam itself.

**Asked of the owner** (§7): what a function that builds data is handed; what a caller may
do with what it gets back; hidden layouts, as a direction; the default when memory runs
out; and whether growth is designed in now.

## 2. What the tree holds

### 2.1 The seams

| module | how it gets memory | what its view says it leaves | not enough memory | by hand, for the seam |
|---|---|---|---|---|
| the reader of a whole file (`v3/compile/plat/whole`) | asks the platform itself, for a larger range as the file grows — the bytes copied, the old range given back | a NEW RANGE before the ranges it was called at, with the file's bytes in it (`plat/wh.shard` `whole_got`); its caller may give it back | the process ends with 75 | within `wh.shard` (1,691 lines, its loop's lemmas among them) |
| the lexer (`examples/lex/lexer`) | a range its caller hands it, as two words; it starts an allotting library there | the tokens, records from the range's first address, by a layout both sides import (`toks_got`); all other memory as it was | cannot happen: its caller shows 48 bytes a byte of input and 32 (`lx_need`) | `lexer_at.shard` 223, `lexer_in.shard` 325 |
| the parser (`examples/flat/parser`) | a range its caller hands it; it makes a place to take blocks there | the tree, blocks of five words, by a layout both sides import, no deeper than 1,000 (`tree_got`); all other memory as it was | each block is tested, and the process ends with 75 | `parser_at.shard` 238, `parser_in.shard` 358 |

Beside them: the platform's `read_all` fills a buffer its caller names (`plat/io`), and the
platform's memory module hands out whole ranges and takes them back, a failure ANSWERED to
the caller as the word 0 (`plat/mem`; `LAW.md` §6, 53).

The two programs over them each ask the platform ONCE, by the count of bytes read, and carve
the range in fixed shares (`plat/carve.shard`, 301 lines, a library): `lex` seven units of
`8n + 4096` bytes; `flat` ten units of `16n + 4096`, three to the tokens, six to the tree,
one to the text. Their own lemmas of that are `lex_kit.shard` (190) and `flat_kit.shard`
(184).

### 2.2 The same thing, written each time

- **Four layers a module.** What the answer is where there is no value (`toks_or`,
  `tree_or`: "0, or the address", "1, or the address", with the tests of the word); what the
  call leaves (`toks_got`, `tree_got`); what it is for an outside function to be this one
  (`lexes_at`, `parses_at`); and the rule a caller's proof takes the call by (`fat_lex_by`,
  `fat_parse_by`: sixty lines each, one proof, which applies the same lemma,
  `ext_f.shard` `fat_ext_g`). Then the view: a law of the entry's code under eighteen
  hypotheses that place the module's functions, and a link that proves them one by one
  (`parser/mod.req.shard`, 194 lines).
- **A library started in a range.** The lexer's entry and the parser's each store a mark in
  the last word of the range handed over, and each proves what stands after that store
  (`lxm_heap_made`, `lxm_room_made`, `lxm_span_made`; `psm_mark_map`, `arena_make`,
  `psm_toks_made`).
- **A range, said in numbers.** A statement names a range by its two ends and then says, one
  hypothesis each, that the run may read it, may write it, that it lies under the top of a
  process's addresses and above a low bound, that it has room, and that it lies apart from
  each other range. The entry's statement after the lexer's call (`flat_claim.shard`
  `fx_lexed_tie`) has twenty such hypotheses about four ranges, the four that tie an end's
  word to its number among them.
- **The entry's chain.** In each program: the bytes counted, one range asked for, the range
  carved, the lexer's answer taken, the parser's answer taken — a function and a statement
  each, because a proof search does not split on what a call answered (`OPEN.md` §1). These
  are the ten statements of `FRONT.md`'s trial that follow no rule.

### 2.3 What is general already, and stands at no seam

- **An allotting library behind shared names** (`lib/heap.shard`): `heap` — the library is in
  order, its handle one word a function is passed —, `grown` — a later memory: in order,
  and all that was handed out before untouched —, and `built … P x v` — grown, and the value
  `x` stands at the word `v` BY A STATEMENT `P` THAT IS A PARAMETER. Functions inside one
  module are tied so; no view publishes it.
- **One lemma for a call of any outside function by what it leaves** (`ext_f.shard`
  `fat_ext_g`), under the two rules above.
- **Ranges that change in a call**: a form of a tie for a function that returns at other
  ranges than it was entered with (`tie_f.shard` `fn_ties_gin`), which the reader's
  functions and the two programs' entries are tied in.
- **Memory said as pieces that lie apart** (`lib/own.shard`; `LAW.md` §6, 47), for code that
  overwrites: the parser inside itself. At its seam the parser gives the weaker statement a
  reader wants (`cst_stand.shard`).

### 2.4 What was never chosen with the owner, or does not work

- A module handed a RANGE, one request carved in FIXED shares, and the sizes: the agent's,
  reported and answered by no word (`DECISIONS.md`, Programs and the back end, "A compiled module is HANDED ITS MEMORY").
- A layout published by a definition both sides import: the owner's for the tokens "as the
  pathfinder", for the tree "fine for now" (`LAW.md` §6, 63).
- A share that fills ends the process though another has room; nothing is given back; no
  allotter asks for more (`OPEN.md` §2, "an allocator over memory the platform granted").
- Not tried (`COMPILE.md` §8): a function that is handed memory and calls another module
  that needs memory; a caller above a function that writes, itself called across a seam; a
  view that hides a layout.

## 3. The patterns a plan has to hold

| | pattern | as a C program has it | across a seam in the tree | under the proposal |
|---|---|---|---|---|
| 1 | the caller's buffer, filled | `read(fd, buf, n)` | yes: `read_all`; the lexer, the parser | contract R |
| 2 | an allocator handed down | an arena or allocator parameter | no: inside a module only | contract H, the default |
| 3 | the callee allocates and returns; the caller frees | `strdup`, `getline` | yes: the reader of a whole file | contract N |
| 4 | a view into the caller's data | a slice; a token that points into the source | yes: tokens and nodes point into the input | a value names the ranges it reads (§4.5) |
| 5 | scratch for the length of a call | a temporary arena | no: scratch stands with the result | a second handle (§4.2) |
| 6 | memory given back whole | an arena dropped or reset | `show` returns the reader's buffer | a region reset to a mark, or its range returned (§4.5) |
| 7 | a caller's structure changed in place | `qsort`; a list reversed | no: inside the parser only | a value published as OWNED, when a consumer comes (§4.3) |
| 8 | a buffer that grows | a vector that reallocates | no: inside the reader only | an allotting library over the platform; statements change form then (§4.4) |
| 9 | one object freed | `free(p)`; a pool | no: inside one program (`thrice`) | a library inside a module; not in the standard for a seam |
| 10 | a hidden type with functions | `FILE *` | no | a statement named and not defined, with laws (§4.3) |
| 11 | a module's own lasting state | a static table, a cache | no: a module has no data of its own | not answered (§6) |
| 12 | a buffer in the caller's stack frame | `char buf[256]` | no | not answered (§6) |
| 13 | memory shared with a process or a device, a file mapped | | no | not answered (`LAW.md` §6, 49) |

## 4. The proposal

### 4.1 Three words, in one library

- **A region** is a range of addresses a run may read and write, under the top of a
  process's addresses and above the lowest address a block stands at. One definition, with a
  lemma for each thing it holds, where a statement has four to six hypotheses today.
- **A value stands**: a layout's statement, of a memory, the word that names the value, and
  the value. It says in which ranges it READS memory — its footprint, the lender's range
  among them where it holds addresses into another's data. Each layout brings one lemma: the
  statement holds on in any memory that is the same on its footprint. `lib/heap.shard`
  already takes such a statement as a parameter, and every layout of the tree has such a
  lemma under a name of its own (`toks_keep`, `recs_as_same`).
- **What a call left alone**: the memory after is the memory before outside one range
  (`tie.shard` `changed_in`). Nothing new.

CONJECTURE: with a region as one definition a proof search still finds the proofs it finds
today; it looks three steps deep, and a definition opened is one of them. What would refute
it: step 1's test (§5).

### 4.2 How a function gets the memory it builds in: three contracts

A function that builds a value needs memory that no argument of its meaning names. A
contract says what it is handed for that, what it asks, and what it leaves.

**R — a range handed over.** Handed: the range's two ends. Asks: that the range is a
region; each input's statement, its footprint apart from the range; room, if the function
promises not to fail. Leaves: the value standing in the range; all other memory as it was;
the ranges as they were. The lexer and the parser are so today.

**H — an allotter handed over. The recommended default.** Handed: the handle of an allotting
library that is already started. Asks: the library in order; each input's statement, apart
from what the library has not yet handed out; room, if the function promises not to fail.
Leaves: the library in order and further on; everything it had handed out BEFORE the call
untouched; the value standing in what was handed out DURING the call. This is the library's
own relation, `built`, published at a view.

- No fixed shares. A lexer, a parser and a printer take from one range in turn, and none
  can fill while another has room.
- The caller chooses how long a value lives, by which handle it passes: values dropped
  together go to one allotter; a second handle is scratch for the call.
- A function that is handed memory and calls another that needs memory hands the handle on.
- A module no longer starts a library: the first halves of `lexer_in.shard` and
  `parser_in.shard` go. The parser, which says its memory as pieces, takes its place to
  build from the handle by one lemma of the library — the two say one layout, a mark's word
  above memory not handed out —, which is to be written.
- What it costs. Both sides import the allotting library, as they import a layout. A module
  that wants another discipline inside takes ONE block from the handle and starts its own
  there: contract R, met inside H. And an array that grows at the mark needs the allotter to
  itself while it grows, so a function that grows two things at once is handed two handles.

**N — a range of its own asking.** For a module at the level of the platform: the reader of
a whole file, an allotter that grows. Handed: nothing for memory. Leaves: the ranges after,
the new one first, and the value in it; the caller owns the range and may give it back. It
exists (`plat/whole`).

**Stated once for each contract**, in a library's file — R names no allotter, H is the
allotting library's own, N the platform's —: what it is for an outside function to be such
a function; the step from the module's own proof of its entry to that; the rule a caller's
proof takes the call by; and an answer that is "no value, or the address", with its tests.

| layer | today, a module | proposed |
|---|---|---|
| no value, or the address | `toks_or`, `tree_or` and their tests | the library's, once |
| what the call leaves | `toks_got`, `tree_got` | the contract's, the module's statement a parameter |
| what a caller is given | `lexes_at`, `parses_at` | the library's definition, applied to the module's parts |
| the rule of a call | `fat_lex_by`, `fat_parse_by` | the library's, once |
| the view | a law of the code under a hypothesis a function, and a link | ONE requirement, in the form a caller uses |

A module's view then states, for a function it exports: the words it is handed; what it
asks of its inputs; what stands after; and whether it may end the process.

CONJECTURE: the rule of a call can be ONE lemma for every module, the module's parts its
parameters. The search settles a rule's premises in the order written, and the two rules of
today differ in that order on purpose. What would refute it: step 1's test. The fallback
costs little: the rule stays a statement a module writes, by rule, and its proof is one line
that cites the library's.

### 4.3 How a value stands: a layout is a library's

- **The layout is a library's statement, for any type**, and the type brings its functions
  (`lib/recs_as.shard`, a list of any type as records, is the first; `FRONT.md` §2.3). The
  two sides of a seam import ONE small file that holds those functions, and the view names
  the library's statement applied to them. A change of layout changes the view's statement,
  so every reader's kept proof is stale and is proven again: that is in the tree already
  (`LAW.md` §6, 62).
- **Which form a seam has follows from the type.** Of a PUBLIC type, stated in full in a view,
  how a value stands is each dependent build's own choice, through a layout library; where two
  compiled modules pass such a value, its layout is published, in the file both import. Of a
  PRIVATE type the layout is hidden (below).
- **A published value is given to be read, by default.** A value that STANDS can be read by any
  holder of the
  statement, and the memory is its caller's to drop whole. The stronger form is a value
  published as OWNED — pieces that lie apart (`lib/own.shard`), which the receiver may
  overwrite and free one by one —; a layout's library brings, once, that what is owned
  stands. No seam publishes a value as owned today, and none of the formatter's needs it.
- **A hidden layout**, for a private type. A view may declare the statement's NAME with no
  definition, and as
  requirements the laws a reader needs: that it holds on where its footprint is untouched;
  and either what a load at an offset answers — a reader still loads in place, and the
  module may change everything those laws do not fix — or the ties of functions that read
  for it, a call a field. How the code of the hidden functions reaches a dependent's build is
  the module's BUILD LIBRARY's matter — APIs by which that build provisions what compiles the
  module's hidden parts —, which is expected and not designed (`COMPILE.md` §8). The consumer of
  this form is a module of the standard library whose private types a compiled program uses:
  the first on its `ByteArray` or `String`.

CONJECTURE: a view can declare a proposition's name as a signature, and a proof search can
use a view's requirements as its lemmas. Neither is tried. What would refute it: step 4.

### 4.4 Not enough memory

- **The default: each allotment is tested, and the process ends with one status** that the
  standard's libraries share, named once (75 today, a number in each view). A file's
  theorem then says "or ends with 75" (`LAW.md` §6, 57; and 49, the lean assented to there:
  "may end early" by default, "never fails" the stronger promise).
- **"Cannot fail" is a promise a view may make.** The room is then something its caller
  shows, a formula in the sizes of the inputs (`LAW.md` §6, 24), and the module proves a
  bound by hand: the lexer's 48 bytes a byte; `lex`'s 399 lines for what it writes.
- **A failure answered to the caller** is the platform's memory module's form. A library
  meant for a caller that goes on after a failure publishes that; a project's own modules
  need not.
- **Growth is not in the first build.** An allotter that asks the platform for more changes
  the mapped ranges inside a call. The form of a tie for that exists (§2.3), but a statement
  over it is another statement: each is written again when a library changes to one that
  grows, and its proofs are found again (`LAW.md` §6, 57 said so). See decision 5.

### 4.5 How long a value stays

- **Memory is given back a region at a time**: an allotter is set back to an earlier mark,
  and all it handed out since is gone; or its range is returned to the platform. One object
  freed is a library's matter inside a module (`lib/blocks.shard`).
- **A value names every range it reads.** A fact names the ranges it is about (`LAW.md` §6,
  49), so once a range is returned, or an allotter set back below a value, no proof carries
  that value further — nor any value that reads it: the tree's nodes read the input's
  bytes, and cannot be carried past the input. Borrowing needs nothing more than that every
  layout says its footprint, which each in the tree does.
- **The caller decides** (§4.2): what must outlive a call is built by the handle of an
  allotter that does.

### 4.6 A program's memory: its entry

The entry reads its input, asks the platform once for memory sized by it, starts ONE
allotter in the range by the library's one store (`lib/heap_at.shard`) and hands its handle
to each module in turn. A program that wants parts of different lifetimes starts an allotter
a lifetime; `plat/carve.shard` stays for that.

The entry's chain of functions stays as long as a proof search cuts at a call's answer
(§6). Each statement of the chain is then by rule: the allotter in order, and for each
value that is live its statement. CONJECTURE: such a statement has fewer than half the
hypotheses of today's (`fx_lexed_tie`: twenty about four ranges), since the values stand in
one region and lie apart by the order of the allotter's marks. Not tried: a caller's proof
carrying a footprint that is stated by a mark, a word read from memory, across the next
call. What would refute it: step 2.

### 4.7 What an author writes for a seam

1. If a new type crosses: its functions into a library's layout, in a file both sides
   import.
2. In the view, one requirement a function: the words handed, what is asked, what stands
   after, whether it may end the process.
3. The statement of the module's entry, by rule from that requirement.
4. In the build program's list of names: the contract's library.

Still by hand after this, and not a matter of the seam: that what a module holds at its end
is what it publishes (`toks_end_some`; `cst_stand.shard`, 537 lines). That is the layout's,
and goes to a library when layouts with addresses in them are stated for any type
(`FRONT.md` §3.2).

Where the standard is written down: the libraries; a section of the brief a small model is
handed (`v3/compile/PRODUCER.md`); and `v3/compile/README.md`.

## 5. Order, each step with what refutes it

1. **The three words and contract R, stated once; the lexer's and the parser's views on
   them.** No code changes. Test: both modules' proofs are found again, each module's build
   asked to find, the search's work reported beside today's (49.2 and 59.1 thousand million
   function entries); `lex` and `flat` link on no parameter; the lines by hand before and
   after. It tests the two conjectures of §4.1 and §4.2.
2. **Contract H: the lexer and the parser take a handle, and `flat` runs on one allotter.**
   The two entries' code changes, and the program's. Test: `flat`'s theorem linked on no
   parameter; on the processor, the same bytes for every source of the tree; with the one
   request made smaller, inputs that the fixed shares refuse — a share filled — and the one
   allotter serves; the hypotheses of the entry's statements counted (§4.6).
3. **The printer's memory**, when the printer is built: its text an array at an allotter's
   mark. If its size wants growth, decision 5 is met there.
4. **A hidden layout**, when the first module of the standard library is compiled: one
   statement published by name and laws, a reader proven on the laws alone, and the layout
   then changed without touching the reader.
5. **A value published as owned; an allotter that grows; a range returned**: each when a
   program needs it.

## 6. What this does not answer

- **The cut at a call's answer.** An entry stays five or six functions, a statement each.
  That is the proof search's limit (`OPEN.md` §1), and the search session's.
- **A module's own state and constants** (pattern 11). A module has no data (`COMPILE.md`
  §8); the handle of an allotter that every module knows would be one such word.
- **A buffer in a stack frame** (pattern 12), and a result of more than one word: a
  function answers one word, so a value's extent is read from the allotter's mark or stands
  with the value.
- **Memory that changes without the program**, a fault used as control, threads that share
  memory (`LAW.md` §6, 49).
- **The stack**: one number a function, as it is (`LAW.md` §6, 38).
- **One object freed across a seam; counting** (`LAW.md` §6, 46: "counting later").
- **Layouts with addresses, for any type**: `FRONT.md` §3.2, step 2. This plan does not
  wait on it.

## 7. Decisions this asks of the owner

1. **What is a function that builds data handed?** (a) The handle of an allotter its caller
   started — recommended: no fixed shares, the caller chooses lifetimes, nesting is free.
   (b) A range, as today. (c) Nothing: each module asks the platform, which hides from a
   caller how much is asked and makes every view speak of ranges that change. If (a), three
   choices of the agent's are replaced: a module handed a range, one request carved in
   fixed shares, and the sizes (§2.4).
2. **What may a caller do with what it is handed back?** (a) Read it, and drop the memory
   whole — recommended as the default: it is all the formatter needs. (b) Own it piece by
   piece, to overwrite and free: the stronger form, built when a program rewrites another
   module's structure in place.
3. **A hidden layout**, as a direction: the form follows from the type. A public type's layout
   is published in a shared file where two compiled modules pass its value (your ruling 63); a
   private type's view publishes a name and laws (§4.3), tried when the standard library's
   first module is compiled, with the build library that brings its code. Confirm, or say if
   it should come sooner.
4. **Not enough memory.** (a) Tested, the process ends with one status, and "cannot fail" is
   a module's choice — recommended. (b) Every module answers a failure to its caller, which
   costs a test after every call and lets a caller go on.
5. **Growth.** (a) Later, as an allotting library, when a program needs it; the statements
   over it are written again then — recommended: nothing in the tree needs it yet, and your
   ruling 57 took that price knowingly. (b) Every contract is written now so that ranges may
   change: every statement then speaks of the ranges after a call, and every caller carries
   each of its facts over each call, whether or not anything grows.

## 8. Considered and not proposed

- **Memory said as pieces at every seam.** A reader would take pieces to read, and every
  proof would run the search's machinery for them. A statement that stands, with its one
  lemma, is enough to read by and is what the tree's readers are proven on. Pieces stay the
  stronger form (§4.3).
- **One allocator every module knows**, as C's `malloc`. It wants a module's own state (§6),
  and it takes the choice of a value's lifetime from the caller.
- **Fixed shares, mended**: a part moved when another fills. Contract H has no shares.
- **A large range reserved and paid for as it is touched.** It needs a rule of the kernel's
  model, and a theorem that says "or ended by the kernel" of any store (`LAW.md` §6, 48 and
  49).
- **A layout as a structure of its statement and its laws**, passed to lemmas stated once
  (`LAW.md` §3, rule 17). The unifier does not solve for a function that stands applied
  (`OPEN.md` §1); a statement passed as a parameter is the form the tree has proven by use.
- **A build that makes a seam's files.** The owner's answer to `FRONT.md`: what a file
  depends on is written down.

## 9. Law touched

Read 2026-12-22. Rests on: rule 18 and rulings 2, 22 and 41 (a view is the boundary; a
caller's proof rests on what is published, stated against the meaning under a layout); 20
(one statement at a seam: unchanged — a contract is a form of the ANSWER a view states, not
of the seam's statement); 24 (a region is an argument, and the interface states the need);
36 (no one layout and no one scheme: three contracts, each a library, and a project may
write a fourth); 37 and 47 (how memory is allotted, and how overwritten memory is described,
are libraries': each contract stands in a library and the compile system's own files name
none); 46 (regions are the way memory is given back, several at once); 48 to 50 and 53
(ranges are the processor's state; the platform's memory module: contract N restates
nothing); 57 (tested allotments, "or ends with 75"); 62 (kept proofs go stale by their
statement's key); 21 and 44, and §5 "explicit over automatic" (everything here is written
by an author; nothing is made). It proposes a design for what `COMPILE.md` §8 leaves open:
"what crosses a seam for a type", the form for a private type among it. It
reopens no ruling given with reasons. It would replace three unanswered choices of the
agent's under ruling 63 (§7, decision 1), keeps ruling 63's public layout for public
types, and puts ruling 57's question of memory that grows as decision 5.
`LIBRARIES.md` §5 and `FRONT.md` are the agent's earlier proposals and are cited as such.

## 10. The owner's words

2026-12-22, on `FRONT.md`: "Establishing memory layouts between modules is something that
needs a solid plan however, and may be something to focus on soon." … "For establishing the
standards of the process we recommend users to follow, having standalone shard files that
depend on autogenerated definitions that aren't written down anywhere is something of an
antipattern I don't think we should require. A project should be free to do what it wishes
and ignore our standards when it needs, but we should work to enable a clean approach that
can work in most cases." And then: "Go ahead and write your initial proposal for memory
between modules."
