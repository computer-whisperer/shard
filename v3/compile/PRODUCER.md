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
check (`twice`, `echo`, `shout`, `wrap` below). All paths are from the repository's top; the files
stand in `v3/compile/`.

Three complete worked examples are there. READ THEM FIRST, all four files of each; a
producer's files have the same shape, line for line (the last lines of a claim: "The start
and the file's theorem" below):

    say_src.shard   say_ir.shard   say_claim.shard   say_build.shard     a loop over arguments that writes
    up_src.shard    up_ir.shard    up_claim.shard    up_build.shard      code that stores a word, then writes it
    greet_src.shard greet_ir.shard greet_claim.shard greet_build.shard   one function, two writes

and four that a producer wrote from this document: `twice_*.shard`, `echo_*.shard`,
`shout_*.shard`, `wrap_*.shard`.

Also read the statements (not the proofs) in `rep.shard`: it is the vocabulary a claim's
hypotheses are written in, and the lemmas a kit names.

## The intermediate language (`ir.shard`)

    (MkIFn P L BODY)                  a function: P parameters, L further locals. Locals are
                                      numbered 0 … P+L-1: the parameters first, the rest start at 0
    (SLet x E K)                      local x := E, then K
    (SStore A E K)                    the word E stored at address A, then K
    (SCall x (CFn i) (list ARG…) K)   x := what function i of the program returns, then K
    (SCall x (CExt 0) (list A N) K)   the platform's `write_all`: the N bytes at address A are
                                      written; x := 1; then K
    (SIf A CMP B THEN ELSE)           CMP is CLtu (unsigned <), CGeu, CEq, CNe
    (SRet E)                          return E
    (STail (CFn i) (list ARG…))       return what function i returns (a loop is a function's
                                      tail call of itself)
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
  that function; it is tied to the word `(count_on s acc)`, `compile.say_ir.count_on`), and
  the call `(SCall x (CExt 0) (list (EVar q) (EVar len)) K)` then writes the string `s`.
- n bytes at a word `a` (`bytes_rep lo hi m a n bs`): `(SCall x (CExt 0) (list (EVar a) (ENum (w64 n))) K)`
  writes `bs`.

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
  loop — AND for each one the functions it calls need;
- `hx`, exactly as in the examples, if this function or one it calls writes;
- the REGIONS: for each region the code reads, `(readable rs lo hi)` and
  `(<= hi 140737488355328)`;
- the VALUES, by their representations in the memory `m`: `(str_rep sp hi m q s)`,
  `(argv_rep sp hi m q n ss)`, `(args_rep sp hi m q args)`, `(bytes_rep nlo nhi m nl 1 (list 10))`.
  The words the code is called with are the words these name.
A theorem needs every hypothesis the theorems it cites need.

How a theorem is split — the hints after `auto walk`:
- a function that LOOPS over a list: the list is a parameter of the theorem, and the words
  that change in the loop, the memory and the World are quantified AFTER it —
  `(forall ((q (BitVec 64)) (n (BitVec 64)) (m Mem) (w0 World)) (-> REPRESENTATIONS… (fn_ties_at …)))`
  — with the hint `(induct LIST)`;
- a function that tests a list ONCE (the entry; a first step before a loop): the list is a
  parameter, the representations are premises `(-> REP… (fn_ties_at …))`, hint `(cases LIST)`;
- `(uses T…)`: the theorems of this claim for the functions this one calls (not itself).
A function that writes nothing and returns a word (the length) is tied to that word and to the
World `w0` unchanged: see `say_at_tie0`.

The claim file imports what the kit names: `"put.shard"`, `"rep.shard"`, the producer's own
`"NAME_ir.shard"`, and — where the length function is used — `"say_ir.shard"` and
`"say_len.shard"`. `put.shard` brings `tie.shard`, `tie_at.shard` and the World with it; the
`(use …)` lines are as in `say_claim.shard`, with the program's modules for `say`'s.

## The start and the file's theorem

The claim ends with what the program's executable starts with and the theorem that the
executable ends as the meaning says. Copy the last lines of `say_claim.shard`:

    (fn NAME_data () (List (BitVec 64)) (list (w64 10)))
    (fn NAME_argd () (List Arg) (list (AAddr 1) (AAddr 0)))
    (theorem NAME_file_ends () (file_ends_as NAME_data NAME_argd NAME_prog I NAME)
      (auto walk (file) (uses NAME_at_tieI)))

- `NAME_data`: the DATA WORDS the executable's start-up puts in memory before it calls the
  entry, numbered from 0 in the order of the list — an order the producer chooses. A byte the code writes from memory — a line's end, a space — is a
  word whose low byte it is: `(w64 10)`, `(w64 32)`. A scratch word the code stores in is
  `(w64 0)`. Two to eight bytes written in ONE call stand in one word, the first byte the
  lowest: a mark and a line's end, 33 then 10, are `(w64 2593)` — 33 + 10·256 — and the
  entry's tie asks for them as `(bytes_rep nlo nhi m nl 2 (list 33 10))`
  (`shout_claim.shard`). A longer text stands in the bytes of several words, eight a word
  (`greet_claim.shard`). The number in `(w64 N)` is written in decimal.
- `NAME_argd`: what the entry is called with, one item for each of its parameters, in their
  order. `(AAddr k)` is the address of data word k; `(AAddr N)`, N the number of data words,
  is the address the kernel left the stack pointer at — the argument block. So for an entry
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
  and the theorem is `(file_ends_plain NAME_data NAME_argd NAME_prog I NAME)`.

For these lines the claim file also imports `"start_rep.shard"` and `"x86/file.shard"`, with
the `use` lines `compile.x86.file`, `compile.x86.startup` and `compile.x86.startup.Arg`.

## The build program (the kit)

Copy `say_build.shard`; change the names. The kit's lemma list is: the lemmas of `rep.shard`
the code's loads and tests need (`…_load`, `…_nil_test`, `…_cons_test`, `…_cons_tail`,
`argv_cons_head`), the three facts a write asks for (`compile.rep.bytes_put_map/top/bytes`
for n bytes; `compile.say_len.count_put_map/top/bytes` for a string with its counted length),
`compile.tie_at.cond_gives_refl`, `compile.tie_at.unchanged_refl` (a lemma the check finds no
use for does no harm). A kit names NO LEMMA OF THE MEANING: that nothing is written in a
process that has stopped, and the status the meaning gives, are facts the check states and
proves by itself, of the functions the last list names. The lemmas of what a start hands over
are the check's own too. The last list (`fns`) is every function of `NAME_src.shard`, and
`compile.say_ir.count_on` where it is used. A lemma or a function is named by its module and
name: the module of `v3/compile/twice_src.shard` is `compile.twice_src`.

## The check

    v3/compile/claim_check.sh NAME

from the repository's top builds the build program and runs it on the claim (a minute or two).
It first counts each file's parentheses and names the line of a form left open.
Then it states the facts it makes of the meaning's functions, a `fact:` line each, and they
are its first questions. For each question — those facts, the ties in their order, the file's
theorem the last — it prints `question I: filled by the walk` — proven — or
`question I: LEFT OPEN` followed by the goals it could not close:

    OPEN premise K of RULE  after: RULES…     the rules applied down to here, one a statement
      |- GOAL                                 what it could not prove
        . LEMMA refused: …                    why each fitting lemma did not apply

Read the goal. Usual causes: the code does not compute what the representation's lemma is
stated with (use the idioms); a hypothesis is missing from the theorem (a region, an `fI`,
`hx`, a representation); the World claimed is not the meaning's; a lemma is missing from the
kit; a theorem cited after `uses` is missing. For the file's theorem an open goal is a
premise of the entry's tie that the start does not provide: `NAME_argd` in another order
than the entry's parameters, a data word with another value than the entry's tie says, or a
hypothesis of the entry's tie that is not of the kinds listed above. `READ-ERROR`,
`LOAD-ERROR` or `REFUSE` lines mean a file does not load: a wrong name, a wrong import, a
missing `use`, a parenthesis.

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
- Keep parentheses balanced.

## What a producer is not asked for

The meaning is written before the producer starts: its functions, and nothing proven of
them. What the proofs want of those functions the check makes (`stop_walk.shard`), of a
function that takes one World, matches on at most one list and calls itself, if it does, on
that list's rest. And the check proves ties of the kinds the examples show: a loop counted on
a word, a test no lemma of a representation decides and a store of a byte are beyond it; a
program's module calls one outside function, the platform's `write_all`.
