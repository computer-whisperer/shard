# Producing a claim

A PRODUCER is given the MEANING of a small program — a shard file `NAME_src.shard` that defines
it as functions on a World — and writes three files beside it. It writes no proof. A fixed
check then proves what was claimed, or shows what it could not prove, and the producer
revises. A producer's output is only as good as what the check accepts.

    NAME_ir.shard      the program in the INTERMEDIATE LANGUAGE: one `IFn` a function, and
                       `NAME_prog`, the list of them
    NAME_claim.shard   the CLAIM: one theorem a function of the code, saying its code is tied
                       to the meaning; then what the program's executable starts with, and
                       one theorem saying the executable ends as the meaning says; each
                       proof is `(auto walk HINTS…)` and nothing else
    NAME_build.shard   the BUILD PROGRAM: the lemma names the check may use (the kit)

This document is the whole of what a producer is told; it is written to be handed to a model
as it stands. The first producers were sessions of a small model given this text and the
check (`twice`, `echo`, `shout`, `wrap`, `digits`, `bars`, `flags`, `nums`, `back`, `sift`, `mend`
below).

WHERE THINGS STAND. All paths are from the repository's top. A program's files stand in a
directory of its own, `v3/compile/examples/NAME/`: the meaning a producer is handed is
`v3/compile/examples/NAME/NAME_src.shard`, and it writes its three files beside it. The
libraries — how a value stands in memory — are in `v3/compile/lib/` (`rep.shard`, `len.shard`,
`fill.shard`, `region.shard`, …), the compile system's own files in `v3/compile/` and
`v3/compile/x86/`. Below, a file of an example is named bare — `say_claim.shard` is
`v3/compile/examples/say/say_claim.shard` — and so is a library's; `test/…` is
`v3/compile/test/…`. An import is written from the importing file's directory: from a
program's directory the compile system's `ir.shard` is `"../../ir.shard"`, a library
`"../../lib/rep.shard"`, another example `"../say/say_ir.shard"`.

Five complete worked examples are there. READ THEM FIRST, all four files of each; a
producer's files have the same shape, line for line (the last lines of a claim: "The start
and the file's theorem" below):

    say_src.shard   say_ir.shard   say_claim.shard   say_build.shard     a loop over arguments that writes
    up_src.shard    up_ir.shard    up_claim.shard    up_build.shard      code that stores a word, then writes it
    greet_src.shard greet_ir.shard greet_claim.shard greet_build.shard   one function, two writes
    skip_src.shard  skip_ir.shard  skip_claim.shard  skip_build.shard    a test on a byte of an argument
    tally_src.shard tally_ir.shard tally_claim.shard tally_build.shard   a loop that counts a number down

and eleven that a producer wrote from this document: `twice_*.shard`, `echo_*.shard`,
`shout_*.shard`, `wrap_*.shard`, `digits_*.shard` (two tests of a byte, one after the other),
`bars_*.shard` (a count taken from a string's length, the loop that counts called from
the loop over the arguments), `flags_*.shard` (a test of a byte, then the rest of the
string written), `nums_*.shard` (a line made in a buffer whose room a test of a length
shows), `back_*.shard` (a chain of cells built in a region and followed, each string in
brackets), `sift_*.shard` (the same, what follows the chain calling a function that tests
a byte) and `mend_*.shard` (a text read into a tree of blocks in a region, and the tree
written back).

Also read the statements (not the proofs) in `lib/rep.shard`: it is the vocabulary a claim's
hypotheses are written in, and the lemmas a kit names.

## The intermediate language (`ir.shard`)

    (MkIFn P L BODY)                  a function: P parameters, L further locals. Locals are
                                      numbered 0 … P+L-1: the parameters first, the rest start at 0
    (SLet x E K)                      local x := E, then K
    (SStore A E K)                    the word E stored at address A, then K
    (SCall x (CFn i) (list ARG…) K)   x := what function i of the program returns, then K:
                                      i is a function BEFORE this one in the program
    (SCall x (CRec i) (list ARG…) K)  the same of ANY function of the program, this one among
                                      them: a call that may nest ("A function that calls
                                      itself and goes on")
    (SCall x (CExt 0) (list A N) K)   the platform's `write_all`: the N bytes at address A are
                                      written; x := 1; then K
    (SIf A CMP B THEN ELSE)           CMP is CLtu (unsigned <), CGeu (unsigned >=), CEq (the
                                      same word) or CNe (not the same); A and B are each
                                      `(EVar x)` or `(ENum (w64 n))`
    (SRet E)                          return E
    (STail (CFn i) (list ARG…))       return what function i returns: i is THIS function (a
                                      loop is a function's tail call of itself) or one
                                      BEFORE it — two functions that tail-call each other
                                      have their ties and no file
    expressions: (ENum (w64 7))  (EVar x)  (EOp OAdd|OSub|OMul|OAnd|OOr|OXor E E)
                 (ELoad E) the word at address E     (ELoad8 E) the byte at address E

A call's arguments are each `(EVar x)` or `(ENum (w64 n))`: compute anything else into a local
first. A function ends in `SRet` or `STail` on every path. No local holds the World.

ONE TEST OF A LIST A FUNCTION, and the test is on the words the function was handed (or just
loaded): a list tested a second time — its count after a step, say — is a parameter of
another function, which makes that test. So a function of the meaning that matches on a list
is a function of the code; expect about as many functions as the meaning has, and one more
for each helper (a string's length, a string written).

## What the code is handed, and the idioms the check knows

The ENTRY (the last function) gets the address the kernel left the stack pointer at, then the
address of each data word the program needs (a line's end, a space, a scratch word). The
check's lemmas are stated in the exact terms code computes, so USE THESE IDIOMS EXACTLY (they
are in the examples):

- the argument block at `q` (`args_rep lo hi m q args`, the name first): load the count
  `(SLet c (ELoad (EVar q)))`; test `(SIf (EVar c) CLtu (ENum (w64 1)) NO-ARGUMENT SOME)`; in
  SOME the arguments after the name are the list at `q + 16` with count `c - 1`:
  `(SLet q (EOp OAdd (EVar q) (ENum (w64 16))))`, `(SLet c (EOp OSub (EVar c) (ENum (w64 1))))`.
- a list of strings at `q` with count `n` (`argv_rep lo hi m q n ss`): test
  `(SIf (EVar n) CLtu (ENum (w64 1)) EMPTY NONEMPTY)`; in NONEMPTY the first string's address
  is `(ELoad (EVar q))`, and the rest is the list at `q + 8` with count `n - 1`.
- a string at `q` (`str_rep lo hi m q s`, its bytes then a 0): the byte is `(ELoad8 (EVar q))`;
  test `(SIf (EVar b) CLtu (ENum (w64 1)) END MORE)`; in MORE the rest is the string at `q + 1`.
- writing a string needs its length as a word: `say_ir.shard`'s function 0 computes it (copy
  that function; it is tied to the word `(count_on s acc)`, `compile.lib.len.count_on`), and
  the call `(SCall x (CExt 0) (list (EVar q) (EVar len)) K)` then writes the string `s`.
- n bytes at a word `a` (`bytes_rep lo hi m a n bs`): `(SCall x (CExt 0) (list (EVar a) (ENum (w64 n))) K)`
  writes `bs`.

## A test on data

A function of the meaning may TEST A NUMBER: `(if (= c 45) A B)`, `(if (< c 58) A B)`. Which
side it takes is not known from the shape of a list, so the check walks the code's test both
ways and, in each branch, settles the meaning's `if` from what the code compared. That works
where THE CODE COMPARES THE NUMBERS THE MEANING COMPARES, with the same literal:

- the meaning's `(if (< c K) A B)`: `(SIf (EVar b) CLtu (ENum (w64 K)) A-CODE B-CODE)`;
- the meaning's `(if (= c K) A B)`: `(SIf (EVar b) CEq (ENum (w64 K)) A-CODE B-CODE)`
  (`skip_ir.shard`, function 3), or `CNe` with the two branches the other way round.

The local `b` must be a word the check knows the number of: the byte `(ELoad8 (EVar q))` of a
string `(str_rep lo hi m q (cons c r))` stands for its first character `c` — name
`compile.lib.rep.str_cons_val` in the kit. Such a function is still split on its list as before
(`(cases s)`): the test of the byte comes after the test for the string's end. After the
test the function may go on with the REST of the string, the string at `q + 1`
(`compile.lib.rep.str_cons_tail`, in the examples' kits): `flags_ir.shard`, function 3.

## A count

A function of the meaning that calls itself under a `(measure …)` COUNTS (`tally_go` in
`tally_src.shard`). It is one function of the code, a loop by a tail call of itself, and its
tie is proven by induction on what it counts on:

- the meaning counts a NUMBER `n` (a `Nat`), the code a word `x`: `n` is a parameter of the
  theorem; the word, the memory and the World are quantified after it; and a premise says the
  word stands for the number —
  `(forall ((x (BitVec 64)) (m Mem) (w0 World)) (-> (= (w64_val x) n) REPRESENTATIONS… (fn_ties_at … (cons x …) m w0 … (F n w0))))`
  — with the hint `(count n)` (`tally_at_tie0`);
- the code computes each number AS THE MEANING WRITES IT: the meaning's `(= n 0)` is
  `(SIf (EVar x) CEq (ENum (w64 0)) SPENT MORE)` — or, as its `(< n 1)` is,
  `(SIf (EVar x) CLtu (ENum (w64 1)) SPENT MORE)` (`tally_ir.shard`) —; its `(- n 1)` is
  `(SLet x (EOp OSub (EVar x) (ENum (w64 1))))`; a count up to a bound, `(< i n)` with
  `(+ i 1)`, is `(SIf (EVar i) CLtu (EVar n) MORE DONE)` with
  `(SLet i (EOp OAdd (EVar i) (ENum (w64 1))))`, each of the two words with its premise
  `(= (w64_val x) i)`, `(= (w64_val y) n)`, the bound `n` a parameter of the theorem beside `i`;
- a function that CALLS the loop hands it a word that stands for the number the meaning
  names there. The check knows: the count of a list of strings, `(argv_rep lo hi m q n ss)`,
  stands for `(List.length ss)` (`compile.lib.rep.argv_count`); the count the kernel left, less
  1, for the number of arguments after the name (`compile.lib.rep.args_cons_count`); the length
  function 0 of `say_ir.shard` counts, for `(List.length s)` (`compile.lib.len.count_on_len`).
  Name the one used in the kit;
- a SUM the code computes, `(EOp OAdd (EVar x) (EVar y))` for the meaning's `(+ a b)`, is the
  meaning's only where it stays below 2^64: unless a test on the way says so, the theorem
  takes it as a hypothesis, `(hk (< (+ a b) 18446744073709551616))`;
- where the meaning itself is written with machine words (`(BitVec 64)`, `w64_sub`,
  `(< (w64_val n) 1)`), the word is the parameter and no premise says what it stands for.

## A list a function makes

A function of the meaning may MAKE a list of bytes from a string — `(cons c (kept r))`,
`(cons (% (+ c 1) 256) (nexts r))`, `(if (= c 45) (undash r) (cons c (undash r)))`
(`test/shapes_src.shard`). Its code stores the bytes one after another in a buffer its caller
gives (`test/shapes_ir.shard`, functions 7 to 10; the library is `fill.shard`):

- the function is handed the string's address `q` and the address `d` to store at, and
  ANSWERS THE ADDRESS AFTER THE LAST BYTE STORED: at the string's end, `(SRet (EVar d))`;
- a byte is stored by a store of a word whose LOWEST BYTE it is, `(SStore (EVar d) E)` — the
  loaded byte `(EVar b)` for the character itself, `(EOp OAdd (EVar b) (ENum (w64 1)))` for
  the meaning's `(% (+ c 1) 256)` — and the function then goes on at the next address of
  each, `(SLet d (EOp OAdd (EVar d) (ENum (w64 1))))`. An element the meaning makes nothing
  of stores nothing and leaves `d` as it is;
- a function may store a LAST BYTE and answer with no call after it — a line's end after a
  string: `(SStore (EVar d) (ENum (w64 10)) (SRet (EOp OAdd (EVar d) (ENum (w64 1)))))`
  (`fills_ir.shard`, function 2; the kit then names `compile.lib.fill.wrote_step`);
- THE TIE: the string `s` is a parameter of the theorem; `q`, `d`, the memory and the World
  are quantified after it; the premises are ROOM and then the string's representation, IN
  THAT ORDER (the check settles the last premise first, and the room speaks of the string
  that one names). Room is in the buffer's region [blo, bhi), for a byte of each element of
  a LIST AS LONG AS WHAT THE CODE STORES: `(room blo bhi d s)` where it stores at most a
  byte a character, and the string with the bytes after it,
  `(room blo bhi d (List.append s (cons 10 nil)))`, where it stores those too (a room one
  byte short is no room: nothing may be stored past it). The word is `(end_of d (F s))`, the
  condition `(wrote m blo bhi d (F s))`, the World the one given:
  `(forall ((q (BitVec 64)) (d (BitVec 64)) (m Mem) (w0 World)) (-> (room blo bhi d s) (str_rep sp hi m q s) (fn_ties_at p wx rs CODE (cons q (cons d nil)) m w0 (end_of d (F s)) (wrote m blo bhi d (F s)) w0)))`
  with the hint `(induct s)` (`test/shapes_claim.shard` `shapes_fill`, `shapes_fill_next`,
  `shapes_fill_undash`). Its hypotheses are the string's region read (`hrs`, `hhi`), the
  buffer's written — `(hwb (writable rs blo bhi))`, `(hbhi (<= bhi 140737488355328))` — and
  the two apart, `(hAB (or (<= bhi sp) (<= hi blo)))`;
- A CALLER that writes the list out calls the function with the buffer's address `d`, takes
  the count as the answer `e` less that address, `(SLet n (EOp OSub (EVar e) (EVar d)))`, and
  writes `(SCall x (CExt 0) (list (EVar d) (EVar n)) K)`: that writes `(F s)`. Its condition is
  `(changed_in m blo bhi)`; it has the buffer's region read as well,
  `(hrb (readable rs blo bhi))`, and the string's representation and the room among its own
  hypotheses — the room as its callee's tie states it —, to hand on (`shapes_fill_line`);
- the kit names `compile.lib.fill.room_store`, `room_tail`, `room_skip`, `room_apart`,
  `room_apart_on`, `wrote_nil`, `wrote_cons`, `wrote_step`, `wrote_same`, `wrote_changed`, `wrote_put_map`,
  `wrote_put_top`, `wrote_put_bytes` and `compile.lib.rep.cell_frame`; for the byte stored,
  `compile.lib.rep.str_cons_low` (the character itself) or `compile.lib.rep.str_cons_chr` with
  `compile.lib.rep.chr_add_low` (a number added to it); in its SECOND list `compile.lib.rep.str_keep`,
  which carries a string over a store; and in its last, with the meaning's functions,
  `compile.lib.fill.end_of` (`test/shapes_build.shard`).

A producer's own, from a meaning it was handed: `fills_src.shard` with `fills_ir.shard`,
`fills_claim.shard` and `fills_build.shard` — a test either side of a range, a byte stored
that is not the one read, a last byte after the string, and two callers that write.

Where the room comes from is not the function's to say: its caller has it as a hypothesis,
or shows it (next).

## A program on a buffer: its room, by a test of a length

A PROGRAM cannot take room as a hypothesis: an argument is as long as it is. Its code tests
the string's length against the buffer's size, and the meaning says what is done either way
(`under_src.shard`, `under_ir.shard`, `under_claim.shard`, `under_build.shard`: a line made
whole and written in one write where its argument is shorter than 64 characters, a character
a write where it is not).

- THE BUFFER is a ROOM the file's start leaves above its data words: the file's theorem
  names its count of words, J, after `NAME_data` ("The claim ends with …", below), no word
  of it is written in `NAME_data`, and nothing is said of what it holds before the code
  stores in it. The entry is handed the address of its first word, `(AAddr k)`, k the number
  of data words. A tie that has the
  buffer says so by `(hb (buf_rep blo bhi buf J))` — J words from the word `buf`, in the
  region [blo, bhi) — with the region read and written (`hrb`, `hwb`, `hbhi`) and apart from
  each other region, THE BUFFER'S FIRST: `(or (<= bhi sp) (<= hi blo))`,
  `(or (<= bhi nlo) (<= nhi blo))`;
- THE LENGTH is the word `say_ir.shard`'s function 0 answers (copy it; its tie is to
  `(count_on s acc)`, and the kit names `compile.lib.len.count_on_len`); the meaning's
  `(if (< (List.length s) N) WHOLE ELSE)` is `(SIf (EVar n) CLtu (ENum (w64 N)) WHOLE ELSE)`.
  N is at most 8 J - 7 where the code stores a byte a character, and 8 J - 8 where it stores
  one more after them (the lemmas' premises: the length and 8, or the length and 9, at most
  8 J): a buffer of 9 words has room for a string shorter than 64 characters and a line's
  end, one of 4 words for a string shorter than 24 and a line's end (`nums_claim.shard`);
- in WHOLE the function that fills is called with the buffer's address: its room is shown by
  `compile.lib.fill.room_fits` — or `compile.lib.fill.room_fits1` for the string and one byte after
  it — from `hb` and what the test left; a fact about another region is carried over the
  call by `compile.lib.fill.buf_apart_on`; the condition left is `(changed_in m blo bhi)`;
- ELSE is the meaning's to say and need not use the buffer as one. Where it wants a scratch
  word, the buffer's first word is one (`compile.lib.rep.buf_cell`): a function that stores there
  and writes a byte from it has `(hc (cell_rep blo bhi cell))` and the condition
  `(changed_in m blo bhi)`, by `compile.lib.fill.changed_put64_in` (`under_ir.shard`, function 2).
  EVERY function of the program that says what memory it leaves says it of the ONE region,
  the buffer's: two regions written by one program is beyond the check;
- THE KIT is the whole list "A list a function makes" gives — an example's kit leaves out
  what its own code has no use for: `under_build.shard` names no `room_skip`, which a
  function that stores nothing of some element needs —, and with it `compile.lib.fill.room_fits`
  or `room_fits1`, `compile.lib.fill.buf_apart_on`, `compile.lib.len.count_on_len`,
  `compile.tie_at.changed_gives`, `changed_refl` and, in the second list,
  `compile.tie_at.changed_same`; where the buffer's first word is a scratch word,
  `compile.lib.rep.buf_cell` and `compile.lib.fill.changed_put64_in` too. Its last part, what the
  start hands over, is `(start_with (start_with (start_words) (start_bufs)) (start_links
  (io_links)))`.

A producer's own, from a meaning it was handed: `nums_src.shard` with `nums_ir.shard`,
`nums_claim.shard` and `nums_build.shard` — the digits of each argument on a line, whole
where the argument is shorter than 24 characters, a mark of two bytes from a data word
where it is not.

## A value built in a region: a chain of cells

A meaning may want a list in ANOTHER ORDER than the code meets it — the arguments the last
first: `(rev_each (rev_onto r nil) w)`, `rev_src.shard`. Its code BUILDS the list turned over
as a CHAIN OF CELLS in a region and then follows the chain (`rev_ir.shard`, `rev_claim.shard`,
`rev_build.shard`: read all four files; the library is `region.shard` — read its statements).
A program of this kind has the functions `rev` has, in its order, and a producer's differs in
what is done with each string and in the numbers.

- THE REGION is a room the file's start leaves, as a buffer is ("A program on a buffer":
  its count J in the file's theorem after `NAME_data`, the entry handed the first word's address,
  `(hb (buf_rep blo bhi g J))`, the region read and written, apart from each other region,
  the region's first). Its FIRST WORD holds the MARK, the address of its first free byte. A
  CELL is two words at the mark: a string's address, then the next cell's address — 0 where
  the chain ends.
- THE MEANING has a function that turns a list over onto another, as `rev_onto` is written:
  `(nil acc)`, `((cons s r) (ONTO r (cons s acc)))`. The chain the code builds of a list `ss`
  on the chain of `acc` is the chain of `(ONTO ss acc)`.
- THE BUILDER (`rev_code3`; copy it, with its own index in its tail call): handed the list's
  address `q`, its count `n`, the region's address `g` and the chain so far `a`, it answers
  the first cell's address. For each string it loads the mark, stores the string's address at
  the mark and the chain so far at the mark + 8, stores the mark + 16 in the region's first
  word, and goes on with the cell as the chain so far. ITS TIE (`rev_at_tie3`): the list `ss`
  is a parameter of the theorem; quantified after it are the list the chain so far stands
  for, `acc`, then `q`, `n`, `a`, the mark `f`, the memory and the World; the premises are
  `(chain_room bhi f ss)`, `(reg_rep blo bhi m g f)`, `(chain_in g f sp hi m a acc)`,
  `(argv_rep sp hi m q n ss)` IN THAT ORDER; the word is `(pushed a f ss)`; the condition
  `(chained m blo bhi sp hi g (marked f ss) (pushed a f ss) (ONTO ss acc))`; the World `w0`;
  the hint `(induct ss)`, and no `uses`. Its hypotheses: `f3` (itself), the strings' region
  read, the region read and written, `(hAB (or (<= bhi sp) (<= hi blo)))`.
- THE FOLLOWER (`rev_code2`): handed a cell's address `a`, it tests
  `(SIf (EVar a) CLtu (ENum (w64 1)) END MORE)`; in MORE the string's address is
  `(ELoad (EVar a))` and the next cell's is the word at `a + 8`:
  `(SLet t (EOp OAdd (EVar a) (ENum (w64 8))))`, `(SLet a (ELoad (EVar t)))`. ITS TIE
  (`rev_at_tie2`): the list `l` a parameter; `a`, the memory and the World quantified after
  it; the premise `(chain_rep blo bhi sp hi m a l)` first, then what else it reads; the
  condition `(unchanged m)`; the World the meaning's function over `l`; the hint
  `(induct l)`. It reads the region and the strings' region; it writes neither.
- THE CALLER (`rev_code4`, `rev_at_tie4`) calls the builder with the chain 0,
  `(SCall c (CFn 3) (list (EVar q) (EVar n) (EVar g) (ENum (w64 0))) …)`, and then the
  follower with `c`. It has the mark `f`, the room `(hroom (chain_room bhi f ss))` and the
  region `(hreg (reg_rep blo bhi m g f))` among its hypotheses, as its callee's tie states
  them; its condition is `(changed_in m blo bhi)`, its World `(F (ONTO ss nil) w0)`.
- THE FUNCTION THAT MAKES THE REGION (`rev_code5`, `rev_at_tie5`) is one of its own, and does
  nothing else: the address after the region's first word, stored in that word —
  `(SLet t (EOp OAdd (EVar g) (ENum (w64 8))))`, `(SStore (EVar g) (EVar t) …)` —, then a
  tail call of the caller. It has `(hb (buf_rep blo bhi g J))`, `(hc (cell_rep blo bhi g))`
  and the room from the region's start, `(hroom (chain_room bhi (w64_add g (w64 8)) ss))`.
  A store and then a call that changes the memory, in one function, is beyond the check.
- THE ENTRY shows the room by a test of the COUNT of the arguments after the name, `c`:
  `(SIf (EVar c) CLtu (ENum (w64 N)) BUILD (SRet (ENum (w64 75))))`. A region of J words has
  room for a cell of each of fewer than N strings where N IS AT MOST (J + 1) / 2 (the
  lemma's premise: 16 times the count and 8, at most 8 J): 16 for 31 words, 11 for 21. With
  N or more the code ends with the status 75 before anything is done. THE MEANING DOES NOT
  SAY SO, and the file's theorem is of the meaning WRAPPED (`short.shard`):

      (theorem NAME_file_ends ()
        (file_ends_as NAME_data J NAME_argd io_lnk NAME_prog (list (Prod.mk 1 0)) I (or_short NAME_need N (w64 75) NAME))
        (auto walk (file) (uses NAME_at_tieI)))

  `NAME_need` is a function the producer writes in `NAME_ir.shard`, as `rev_need` is
  written: the number of arguments after the name, what the code needs a cell of each of.
  The ENTRY'S TIE says the word and the World of the meaning wrapped —
  `(Prod.fst (or_short NAME_need N (w64 75) NAME args w0))` for its word,
  `(Prod.snd (or_short NAME_need N (w64 75) NAME args w0))` for its World (`rev_at_tie6`);
  every other tie is of the meaning's own functions.
- EVERY function that says what memory it leaves says it of the ONE region.
- THE KIT is `rev_build.shard`'s whole list, with what else the code's own loads, tests and
  writes need; its last list has the meaning's functions, `compile.lib.len.count_on`,
  `compile.lib.region.pushed`, `compile.lib.region.marked`, the producer's `NAME_need` (module
  `compile.examples.NAME.NAME_ir`) and `compile.short.or_short`; what the start hands over is
  `(start_with (start_with (start_words) (start_bufs)) (start_links (io_links)))`. The claim imports `"../../lib/region.shard"`,
  `"../../lib/fill.shard"` and `"../../short.shard"` with what `rev_claim.shard` imports, and
  has their `use` lines.

Two producers' own, each from a meaning it was handed: `back_src.shard` with `back_ir.shard`,
`back_claim.shard` and `back_build.shard` — each string in brackets, two more data words
handed down to the follower, a region of 21 words — and `sift_src.shard` with its three — the
follower calling a function that tests a byte (`skip_ir.shard`'s), a region of 39 words.

## A function that calls itself and goes on

A loop is a tail call of the function itself: `(STail (CFn i) …)`. A meaning may instead do
something AFTER the rest is done — `((cons s r) (LINE s (EACH r w)))`: the rest first, then
this one's line (`nest_src.shard`). Its code calls ITSELF and then goes on
(`nest_ir.shard`, `nest_claim.shard`, `nest_build.shard`: read all four files). What is still
to be done waits in the function's locals, a level of calls for each element; nothing is
allotted, and no region is needed.

- THE CALL OF ITSELF is `(SCall x (CRec i) (list ARG…) K)`, `i` the function's own index:
  `CRec`, not `CFn`. What is needed after the call — this element's string — is loaded into a
  local BEFORE it; the arguments of the call are the locals moved on (`nest_code2`).
- ITS TIE is `fn_ties_in`, not `fn_ties_at`: the same ten words and one more, THE DEPTH —
  how many levels the function may open, a term in the list it is tied by:

      (fn_ties_in p wx rs CODE ARGS m w0 WORD K WORLD (List.length ss))

  The list is a parameter of the theorem, the hint is `(induct ss)`, as for a loop
  (`nest_at_tie2`). Nothing else differs: the same hypotheses, the same premises.
- A FUNCTION THAT CALLS IT — by `(CFn i)`: it is an earlier function — is tied within a depth
  too, a NUMBER no less than the callee's can be: the entry's is the most the entry lets
  through (`nest_at_tie3`, `999`). A function that calls neither stays `fn_ties_at`.
- THE ENTRY tests the COUNT of the arguments after the name, `c`, as a program on a region
  does: `(SIf (EVar c) CLtu (ENum (w64 N)) GO (SRet (ENum (w64 75))))`, with `NAME_need` the
  number of arguments after the name and the entry's word and World those of the meaning
  WRAPPED, `(or_short NAME_need N (w64 75) NAME args w0)` ("A value built in a region", THE
  ENTRY). With fewer than N arguments the recursion opens at most N - 1 levels: the entry's
  tie is within the depth N - 1, and THE FILE'S THEOREM NAMES THAT DEPTH:

      (theorem NAME_file_ends ()
        (file_ends_deep NAME_data J NAME_argd io_lnk NAME_prog (list (Prod.mk 1 0)) I D (or_short NAME_need N (w64 75) NAME))
        (auto walk (file) (uses NAME_at_tieI)))

  with D the number N - 1 written out. The stack a start is assumed is for that depth.
- THE KIT needs nothing for the call or the depth: no lemma is added for either.

## A tree read from a text and built in a region

A meaning may read its input into a TREE and then go over the tree: `tree_src.shard` reads a
text of a small bracket language and writes its items, a word a line, each indented by its
depth of brackets (`tree_ir.shard`, `tree_claim.shard`, `tree_build.shard`: read all four
files). The type is `sx.shard`'s — `(Nil)`, `(Word s r)` a word and the items after it,
`(Sub c r)` a list's items and the items after it —, and the libraries are `text.shard`
(`hd`, `tl`), `tree.shard` (a tree that stands in memory, followed), `grow.shard` (a tree
built at a mark) and `scan.shard` (a text read through a cursor): read their statements. A
program of this kind has `tree`'s functions in `tree`'s order — the length; what the walker
calls; the walker; the reader; then FIVE small functions down from the entry — and a
producer's differs in what the walker does, in the bytes the reader tests, and in the
numbers. THIS IS ONE LIBRARY'S WAY to read a tree, not the compile system's: this section is
for a meaning written as `tree`'s is.

- THE MEANING'S READER is two functions of a FUEL `n` and the text `s`: `rd_t n s`, the tree,
  and `rd_r n s`, the text a list leaves unread. Each tests the text's first byte, `(hd s)`
  — 0 at the text's end —, in a fixed order: the end; the bytes passed over; the byte that
  closes a list; the byte that opens one; any other byte is a word of that one byte,
  `(Word (cons (hd s) nil) …)`. The fuel is the text's length, and it is counted down in the
  code as in the meaning.
- THE REGION is a room of J words the file's start leaves, as a buffer is ("A program on a buffer":
  `(hb (buf_rep blo bhi buf J))`, the region read and written, apart from each other region,
  the region's first). A node is a BLOCK of four words; blocks stand from the region's
  SECOND word up. k bytes into the region is THE MARK'S WORD, which holds the address of the
  first free byte; the word after it, k + 8 bytes in, is THE CURSOR'S, which holds the
  address of the next unread byte of the text. The code allots a block for a byte of the
  text at most: a text shorter than N bytes has room where `32·(N − 1) + 8 <= k`, and the
  two words fit where `J = k / 8 + 2` (k a multiple of 8). `tree`: N = 16, k = 512, J = 66.
- THE READER'S CODE (`tree_code3`: copy it, with its own index in its three calls and the
  meaning's own bytes in its tests, the tests in the meaning's order; a second byte passed
  over is a second test with the same tail call). It is handed the fuel, the cursor's
  address and the address of the mark's word, and answers the tree's address. Copy as they
  stand: the test for the text's end first, then the cursor's word stored, then the other
  tests of the byte; a list's block made after BOTH its calls and a word's after its one; a
  block's four stores and then the mark's word, in that order. ITS TIE (`tree_at_tie3`: copy it, with the names): the fuel `n` is a
  parameter of the theorem; the text, the fuel's word, the mark, the memory and the World
  are quantified after it; the premises are `(= (w64_val x) n)`, `(txt_room g f s)`,
  `(top_rep blo bhi m g f)`, `(cur_at sp hi m cur s)` IN THAT ORDER; the word is
  `(sx_root f (rd_t n s))`, the condition
  `(txt_built m blo bhi sp hi g f cur s (rd_t n s) (rd_r n s))`, the World `w0`, the depth
  `n`; it is `fn_ties_in`, and the hint is `(count n)` with no `uses`. Among its hypotheses
  are `(hcr (cur_rep blo bhi g cur))` and `(hAB (or (<= bhi sp) (<= hi blo)))`.
- THE WALKER is handed a node's address `a` and what else the meaning's function takes (the
  address of each data word it writes; `tree`'s depth, a word the meaning is written with).
  No item: `(SIf (EVar a) CLtu (ENum (w64 1)) NO-ITEM SOME)`. In SOME the block's first word
  says which: `(SLet t (ELoad (EVar a)))`, `(SIf (EVar t) CLtu (ENum (w64 1)) WORD LIST)`. In
  WORD the bytes' address is `(ELoad (EOp OAdd (EVar a) (ENum (w64 8))))`, their count the
  word at `a + 16`, the items after the word the node at `a + 24`; `(SCall x (CExt 0) (list
  (EVar bytes) (EVar count)) K)` writes the word `s`. In LIST the list's items are the node
  at `a + 8` and the items after the list the node at `a + 16`. The meaning's call of itself
  for a list's items is `(SCall x (CRec i) …)`, a call that may nest — load what is wanted
  after it BEFORE it —; its call for the items after, the last thing it does, is
  `(STail (CFn i) …)`. ITS TIE (`tree_at_tie2`): the tree `t` is a parameter; `a`, the
  meaning's own words, the memory and the World are quantified after it; the premises are
  `(sx_rep blo bhi sp hi m a t)` first, then each data word's bytes — a `bytes_rep` of its
  own for each word, in a region of its own —; the condition is
  `(unchanged m)`, the World the meaning's function of `t`; it is `fn_ties_in` within the
  depth `(ht t)`, and the hint is `(induct t)`. It reads the region and the text's region (a
  word's bytes are the text's own) and each data word's; it writes none.
- THE FIVE FUNCTIONS FROM THE ENTRY (`tree_code4` to `tree_code8`, `tree_at_tie4` to
  `tree_at_tie8`). EACH DOES ONE THING AND HANDS ON, and its tie has as HYPOTHESES the facts
  the one before it made — so that what a tie's proof must find is one lemma away. Copy
  them, the code and the ties, with the indexes, the data words handed down, the numbers N,
  k, k + 8, J and the depth D = N − 1 changed, and the World the meaning's. From the entry
  down:
  - THE ENTRY (8) passes over the name ("the argument block"); its word and World are those
    of the meaning WRAPPED, `(or_short NAME_need N (w64 75) NAME args w0)`; hint
    `(cases args)`. `NAME_need` and `text_need` are written in `NAME_ir.shard` as `tree`'s
    are: the length of the first argument after the name.
  - THE FIRST ARGUMENT (7): none, nothing; else the text's address loaded and handed on. Hint
    `(cases ss)`. Its word and World are stated AS THE ENTRY'S STAND ONCE ITS ARGUMENTS ARE
    TAKEN APART — `Prod.fst` and `Prod.snd` of
    `(if (< (text_need ss) N) (Prod.mk (w64 0) (NAME_first ss w0)) (Prod.mk (w64 75) w0))` —
    and NOT with `or_short`: a tie stated with `or_short` here does not fit the goal the
    entry's tail call leaves.
  - THE TEXT (6): its length by function 0 from the count 0, and THE TEST
    `(SIf (EVar n) CLtu (ENum (w64 N)) GO (SRet (ENum (w64 75))))`. Stated the same way, with
    what `NAME_first` does of the text `s` written out:
    `(if (< (List.length s) N) (Prod.mk (w64 0) WHAT-IS-DONE-OF-s) (Prod.mk (w64 75) w0))` —
    `tree`'s is `(show (rd_t (List.length s) s) (w64 0) w0)`.
  - THE REGION MADE (5), and nothing else: `buf + k` is the address of the mark's word and
    `buf + 8` is stored in it; `buf + k + 8` is the cursor's address and the text's address
    is stored in it; then a tail call. It has `(hb (buf_rep blo bhi buf J))`,
    `(hcg (cell_rep blo bhi (w64_add buf (w64 k))))`, the same of k + 8 (`hcc`; each number
    written out), the fuel's
    equation `(hfuel (= (w64_val x) (List.length s)))`, the bound
    `(hlen (< (List.length s) N))` and the text `(hs (str_rep sp hi m q s))`.
  - READ, THEN WHAT THE MEANING DOES OF THE TREE (4): the reader called with the fuel, the
    cursor's address and the mark's word's, and then what `NAME_first` does of the tree it
    answers. It has `hfuel`, `hlen`, `(hroom (txt_room g f s))`, `(htop (top_rep blo bhi m g f))`
    and `(hcur (cur_at sp hi m cur s))`; `(uses …)` names the reader's tie and the walker's.
  The condition of each of the five is `(changed_in m blo bhi)`; each is `fn_ties_in` within
  the depth D, a number written out.
- THE FILE: `NAME_data` is the data words, and the region's J words are the theorem's room —
  COUNT: the argument block's `(AAddr K)` is the number of the data words and J together,
  and a room a few words short leaves the file's theorem open at a premise of the entry's
  tie —; the theorem is
  `(file_ends_deep NAME_data J NAME_argd io_lnk NAME_prog (list (Prod.mk 1 0)) I D (or_short NAME_need N (w64 75) NAME))`
  ("A function that calls itself and goes on").
- EVERY function that says what memory it leaves says it of the ONE region.
- THE KIT is `tree_build.shard`'s whole list with the names changed: its last list has the
  meaning's functions, `compile.lib.len.count_on`, the producer's `text_need` and
  `NAME_need`, `compile.short.or_short`, `compile.lib.grow.sx_mark` and
  `compile.lib.grow.sx_root`; what the start hands over is
  `(start_with (start_with (start_words) (start_bufs)) (start_links (io_links)))`. The claim imports what `tree_claim.shard`
  imports and has its `use` lines.
- THE CHECK of a program of this kind runs for about seven minutes and holds about 40 GB
  of memory: one run at a time, and none beside another build.

A producer's own, from a meaning it was handed: `mend_src.shard` with `mend_ir.shard`,
`mend_claim.shard` and `mend_build.shard` — other brackets, two bytes passed over, a walker
that writes before and after its call that nests, a write after the walk, three data words,
a region of 47 words for a text shorter than twelve bytes.

## The claim

One theorem for each function of the code, in the order of the code, named `NAME_at_tieI`.
Copy the form of `say_claim.shard`. A theorem says:

    (fn_ties_at p wx rs CODE (cons ARG … nil) m w0 WORD CONDITION WORLD)

the code CODE, called with the words ARG… in the memory `m`, in a process whose World is `w0`,
returns WORD, leaves a memory CONDITION holds of, and leaves the World WORLD — a term over
`w0` that is the meaning's own function applied to it (`(say_each ss w0)`,
`(Prod.snd (say args w0))` for the entry). WORD is `(w64 0)` for a function that writes;
CONDITION is `(unchanged m)` unless the code stores (then see `up_claim.shard`).

Its hypotheses, which the examples show in full:
- `(p (List IFn))`, `(wx …)`, `(rs (List Seg))` always, exactly as in the examples;
- `(fI (= (fn_at p I) (some NAME_codeI)))` for each function I this one calls — itself, for a
  loop — AND for each one the functions it calls need (one more than is needed does no harm);
- `(hput (writes_at wx 0 rs))`, exactly as in the examples, if this function or one it calls
  writes: the module's outside function 0 is the platform's `write_all`;
- the REGIONS: for each region the code reads, `(readable rs lo hi)` and
  `(<= hi 140737488355328)`;
- the VALUES, by their representations in the memory `m`: `(str_rep sp hi m q s)`,
  `(argv_rep sp hi m q n ss)`, `(args_rep sp hi m q args)`, `(bytes_rep nlo nhi m nl 1 (list 10))`.
  The words the code is called with are the words these name.
A theorem needs every hypothesis the theorems it cites need.

A NAME OF THE MEANING THAT A `use` LINE ALSO BRINGS — `wr` is a function of `models.x86.x86`
too — is written with its module wherever the claim names it:
`compile.examples.NAME.NAME_src.wr`. The check's `READ-ERROR … ambiguous_name` says which.

How a theorem is split — the hints after `auto walk`:
- a function that LOOPS over a list: the list is a parameter of the theorem, and the words
  that change in the loop, the memory and the World are quantified AFTER it —
  `(forall ((q (BitVec 64)) (n (BitVec 64)) (m Mem) (w0 World)) (-> REPRESENTATIONS… (fn_ties_at …)))`
  — with the hint `(induct LIST)`;
- a function that tests a list ONCE (the entry; a first step before a loop): the list is a
  parameter, the representations are premises `(-> REP… (fn_ties_at …))`, hint `(cases LIST)`;
- a function that COUNTS: hint `(count N)`, as "A count" above says;
- `(induct X)` and `(cases X)` split on a local of ANY type — a list, a number, a tree of
  the meaning's own (`sx.shard`) —: the cases are the type's constructors, and an induction
  has a hypothesis for each part of the type itself (a tree's sub-list AND the items after
  it: `test/shapes_claim.shard` `shapes_tree`);
- `(uses T…)`: the theorems of this claim for the functions this one calls (not itself);
- `(open F…)`: functions of the meaning that THIS tie's walk opens, beside the kit's source
  functions. Wanted where one function of the meaning has code of its own AND is called by
  other code: it is opened in its own tie, and left out of the kit's list so that it stays
  as written in the tie of the code that calls it (`examples/lex/lex_claim.shard`).
A function that writes nothing and returns a word (the length) is tied to that word and to the
World `w0` unchanged: see `say_at_tie0` — a loop over the string's bytes, so `(induct s)`, the
address and the count so far quantified after the string.

The claim file imports what the kit names: `"../../plat/io"` — the platform's module behind
its view, the directory that has `write_all` compiled —, `"../../lib/rep.shard"`, the
producer's own `"NAME_ir.shard"`, and — where the length function is used —
`"../../lib/len.shard"` (the count `count_on` and its lemmas; the function's CODE is copied
from `say_ir.shard`). The view brings `tie.shard`, `tie_at.shard` and the World with it; the
`(use …)` lines are as in `say_claim.shard`, with the program's modules for `say`'s. Its
`(use Init …)` line is EXACT for the claim: the first components of the names of Lean's
library the claim's own text cites bare (`Nat`, `List`, `BitVec`, `Prod`, …) and no others
— a name it lacks is refused with the line to write (`docs/LANGUAGE.md`, "`Init`"), and
nothing is added for the proofs the build keeps beside the claim.

## The start and the file's theorem

The claim ends with what the program's executable starts with and the theorem that the
executable ends as the meaning says. Copy the last lines of `say_claim.shard`:

    (fn NAME_data () (List (BitVec 64)) (list (w64 10)))
    (fn NAME_argd () (List Arg) (list (AAddr 1) (AAddr 0)))
    (theorem NAME_file_ends ()
      (file_ends_as NAME_data 0 NAME_argd io_lnk NAME_prog (list (Prod.mk 1 0)) I NAME)
      (auto walk (file) (uses NAME_at_tieI)))

- `io_lnk` and `(list (Prod.mk 1 0))`: WHAT THE PROGRAM'S FILE HOLDS BEFORE ITS OWN MODULE,
  and what the module imports. Every example's file is the system call's code, the
  platform's module (`plat/io_ir.shard` `io_lnk`), then the program's; the module's one
  outside function is function 0 of position 1, the platform's `write_all`. Copy both as
  they stand.

- THE NUMBER AFTER `NAME_data` is the ROOM: how many words the start-up leaves above the
  data words without writing them — a buffer's or a region's words; 0 for a program that
  has neither. A room's word k' is numbered after the data's: `(AAddr (+ N k'))`, N the
  number of data words.
- `NAME_data`: the DATA WORDS the executable's start-up puts in memory before it calls the
  entry, numbered from 0 in the order of the list — an order the producer chooses. A byte the code writes from memory — a line's end, a space — is a
  word whose low byte it is: `(w64 10)`, `(w64 32)`. A scratch word the code stores in is
  `(w64 0)`. Two to eight bytes written in ONE call stand in one word, the first byte the
  lowest: a mark and a line's end, 33 then 10, are `(w64 2593)` — 33 + 10·256 — and the
  entry's tie asks for them as `(bytes_rep nlo nhi m nl 2 (list 33 10))`
  (`shout_claim.shard`). A longer text stands in the bytes of several words, eight a word
  (`greet_claim.shard`). The number in `(w64 N)` is written in decimal.
- `NAME_argd`: what the entry is called with, one item for each of its parameters, in their
  order. `(AAddr k)` is the address of data word k; `(AAddr N)`, N the number of data words
  and the room's together, is the address the kernel left the stack pointer at — the
  argument block. So for an entry
  of `(q, nl)` over the data `(list (w64 10))` it is `(list (AAddr 1) (AAddr 0))`.
- I is the entry's index in `NAME_prog`, NAME the meaning's function, and the theorem after
  `uses` is the entry's tie.
- The entry's tie must ask for each thing as the start hands it over, as the examples'
  entries do: the argument block as `(args_rep sp hi m q args)`; a data word's bytes as
  `(bytes_rep nlo nhi m nl 1 (list 10))`, in a region of its own; a scratch word as
  `(cell_rep clo chi cell)`; and of each region what the code needs — `(readable rs lo hi)`,
  `(<= hi 140737488355328)`, for a word stored in `(writable rs clo chi)` and that it lies
  apart from every other region (`up_claim.shard`). Words the code only reads need nothing
  that says they lie apart (`wrap_claim.shard`, two data words of different lengths).
- A program that takes no argument (`greet`): its meaning is a function of the World alone,
  and the theorem is `(file_ends_plain NAME_data 0 NAME_argd io_lnk NAME_prog (list (Prod.mk 1 0)) I NAME)`.

For these lines the claim file also imports `"../../start_rep.shard"` and
`"../../x86/file.shard"`, with
the `use` lines `compile.x86.file`, `compile.x86.startup` and `compile.x86.startup.Arg`.

## The build program (the kit)

Copy `say_build.shard`; change the names. The kit's lemma list is: the lemmas of `rep.shard`
the code's loads and tests need (`…_load`, `…_nil_test`, `…_cons_test`, `…_cons_tail`,
`argv_cons_head`), the three facts a write asks for (`compile.lib.rep.bytes_put_map/top/bytes`
for n bytes; `compile.lib.len.count_put_map/top/bytes` for a string with its counted length),
`compile.tie_at.cond_gives_refl`, `compile.tie_at.unchanged_refl` (a lemma the check finds no
use for does no harm); for a test on a byte `compile.lib.rep.str_cons_val`, and for a count the
lemma that says what the word handed to the loop stands for (`compile.lib.rep.argv_count`,
`compile.lib.rep.args_cons_count` or `compile.lib.len.count_on_len`: "A count" above). What a comparison says of two
numbers, the word of a number one less or one more, and that a count falls are the check's
own lemmas: a kit names none of them. A kit names NO LEMMA OF THE MEANING: that nothing is written in a
process that has stopped, and the status the meaning gives, are facts the check states and
proves by itself, of the functions the last list names. The last list (`fns`) is every function of `NAME_src.shard`, and
`compile.lib.len.count_on` where it is used. AFTER IT, the kit's last part, is WHAT THE START
HANDS OVER (`start_kit.shard`; the build program imports it and has `(use compile.start_kit)`):
`(start_with (start_words) (start_links (io_links)))` for a program whose data is bytes of a
word, a scratch word and the argument block — every example but two —; `(start_with
(start_with (start_words) (start_bufs)) (start_links (io_links)))` for a program with a
buffer (`under_build.shard`, `nums_build.shard`); `(start_none)` for a claim with no file's
theorem (`fills_build.shard`). `(start_links (io_links))` is what a file's theorem is handed
of the platform's module; the build program imports `"../../plat/io_kit.shard"` for it, and
its `main` hands the module's kit to the session that links (`(io_kit)`), as
`say_build.shard`'s does. The file's theorem is proven with the lemmas
that part names and with no other of a start: a buffer whose piece is left out leaves the
file's theorem open at a premise of the entry's tie. A lemma or a function is named by its module and
name: the module of `v3/compile/examples/twice/twice_src.shard` is `compile.examples.twice.twice_src`.

## The check

    v3/compile/claim_check.sh NAME

from the repository's top builds the build program of `v3/compile/examples/NAME/` and runs it
on the claim (a minute or two; about seven for a program that reads a tree).
It first counts each file's parentheses and names the line of a form left open.
Then it states the facts it makes of the meaning's functions, a `fact:` line each, and they
are its first questions. For each question — those facts, the ties in their order, the file's
theorem the last — it prints `question I: filled by the walk` — proven — or
`question I: LEFT OPEN` followed by the goals it could not close:

    OPEN premise K of RULE  after: RULES…     the rules applied down to here, one a statement
      |- GOAL                                 what it could not prove
        : FACT                                each fact the goal holds, the latest first
        . LEMMA refused: …                    why each fitting lemma did not apply

A call and a tail call have more than one rule. Left open, such a statement is named by its
form — `OPEN premise -1 of STail.CFn`, `SCall.CFn`, `SCall.CRec` — and under it stands each
rule with the premise of it that stayed open (`rule compile.tie_at.at_tail: its premise 4`
and its goal). Read the rule that fits the callee's tie: `at_tail`, `at_call…` for a callee
tied `fn_ties_at`, `at_tail_in`, `at_call_in…` for one tied `fn_ties_in`, `at_rec…` for a
`CRec`; the other rules' lines are no fault.

Read the goal. Usual causes: the code does not compute what the representation's lemma is
stated with (use the idioms); a hypothesis is missing from the theorem (a region, an `fI`,
`hput`, a representation); the World claimed is not the meaning's; a lemma is missing from the
kit; a theorem cited after `uses` is missing. A note `at_if: no rule settled the test; each
way walked` is what a test on data or on a count gives, and is no fault. A goal left open with
an `if` or a `dif` still in its World means the meaning's test was NOT settled in that
branch: the code compares other numbers than the meaning, or another literal, or the kit
lacks the lemma that says what the compared word stands for. For the file's theorem an open goal is a
premise of the entry's tie that the start does not provide: `NAME_argd` in another order
than the entry's parameters, a data word with another value than the entry's tie says, or a
hypothesis of the entry's tie that is not of the kinds listed above. `READ-ERROR`,
`LOAD-ERROR` or `REFUSE` lines mean a file does not load: a wrong name, a wrong import, a
missing `use`, a parenthesis. Under `CHECK: the build program does not build` they are of
`NAME_build.shard`, which is checked before it runs: `REFUSE … type_mismatch: expected T,
found U` is an argument of the kit in the wrong place or of the wrong kind — a text where a
list of `(sym "…")` stands, an argument left out —, `unknown_head` a name that does not
exist.

A fact of the meaning the check could not prove is `question I: NO FACT MADE, the build goes
on`, and a line `no fact stated of F: WHY` names a function of the meaning it states nothing
of. Neither is the producer's to mend: the tie that wants the fact will be left open — say
which function it is, and write no proof of it.

The run ends with `CHECK: exit 0; questions filled N, left open 0; facts stated F, not made 0;
K accepted M; file written: PATH (S bytes)` when every theorem is proven: PATH is the program,
an executable file — run it.

## Rules

- Write only the three files. Change nothing else, and do not change the meaning.
- No proof text: every proof in the claim is `(auto walk …)`.
- Where a needed lemma exists nowhere, do not invent it: say which fact is missing.
- Keep parentheses balanced. The three files are kept in the tree's format:
  `v3/fmt.sh --fix FILE…` rewrites them (the check does not ask it; run it before the last
  run of the check).
- A file's header says what the file is; of the code, that a producer wrote it from the
  meaning and this document (the examples' "by hand" is theirs).

## What a producer is not asked for

The meaning is written before the producer starts: its functions, nothing proven of them but
that a function that counts does end (the `fulfills` line beside it). What the proofs want of
those functions the check makes (`stop_walk.shard`), of a function that takes one World and
either matches on at most one of its arguments — a list, a tree —, calling itself, if it
does, on that argument's parts, or counts on one of its arguments. And the check proves ties of the kinds the examples show: a
test of the meaning that is not a comparison of numbers, a count on two arguments at once, a
product and a store of a byte are beyond it; a program's module here calls one outside
function, the platform's `write_all` — a program that opens and reads a file is in the tree
(`examples/show`, by hand), and this brief has no section for one.
