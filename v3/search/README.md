# v3/search — search over programs with unknowns

`find` answers one question: *for which values, and which function bodies, does this goal
answer yes?* The goal is an ordinary shard function that returns a `Bool` (or a decision). What
is unknown is stated with what the language already has:

- **an unknown value** is a parameter of the goal: `(fn rev_is ((x (List Nat))) Bool (list_eq
  (rev x) (list 3 1 2)))` asks for the list that reverses to `3 1 2`;
- **an unknown part of a function** is a hole, `(hole NAME)`, written where the part belongs
  (`docs/LANGUAGE.md`, "Terms"). A sketch is a function written as far as its author knows
  it. Nothing is declared for a hole: the load gives it its type and the names in scope there;
- **an unknown function** is a function the program names and does not define — an `extern`,
  or a view's `sig fn` with no implementation among the roots —, named by `--hole`.

A goal can also be a **property** (`--spec`): a function that must answer yes on *every*
argument, tried on all the small ones. Nothing of it is unknown; what is searched for is the
holes and hole functions that make it hold. That is how a whole function is asked for in one
line — the inverse of `rev` is `(fn unrev_spec ((xs (List Nat))) Bool (list_eq (unrev (rev
xs)) xs))` over `(fn unrev ((xs (List Nat))) (List Nat) (hole))`.

Nobody writes a grammar. The ways to settle an unknown are read off the types the program
states: an unknown of an inductive type is one of its constructors over new unknowns; an
unknown `Int` or `Nat` is one of a list of integers (`--ints`); a hole function's body is a
parameter of its result type, a constructor of that type, an integer, a call of a function
of the vocabulary (`--use`) whose result type fits, or a `match` — on a parameter, or on what
a function of the vocabulary answers (an `if`, where that is a `Bool`) — each over new hole
functions for its arguments or its rows. A body is in normal form: the matches come first,
each row ends in an expression without one. A function being found calls itself only on a
proper part of what it was given (a variable a `match` bound under a parameter): the
language's own structural rule, so what is found is printed with its `(measure (struct x))`
and loads as a definition.

A hole says more than a signature does, and the search uses it. Its filling is read off the
same types — the names in scope are its parameters — and the function it stands in, its
*owner*, is the function being found: from the owner's own body the search knows which of
those names are the owner's parameters, which are proper parts of one (bound by a match the
author wrote) and which the author has already taken apart. So a filling calls the owner only
on a proper part, and matches no name a second time.

```
v3/build.sh v3/meta/prog/find.shard v3/bin/find --native        # ~20 s
read EXPORT INDEX < <(v3/kernel/test/init_index.sh)
F="v3/bin/find --root v3 --init $EXPORT --init-index $INDEX"
T=search.test.tasks

$F --goal $T.inv.rev_is --ints 0,1,2,3 v3/search/test/tasks/inv.shard
#  FOUND size=7
#    ARG 0 (List Nat) = (List.cons 2 (List.cons 1 (List.cons 3 List.nil)))
#  FIND: found size=7 work=163 …

# a sketch: (fn rev_acc ((xs (List Nat)) (acc (List Nat))) (List Nat)
#             (match xs (nil (hole at_nil)) ((cons x r) (hole at_cons))))
$F --goal $T.holes.rev_goal --use $T.holes.rev_acc v3/search/test/tasks/holes.shard
#  FOUND size=5
#    HOLE ….rev_acc.at_nil = acc
#    HOLE ….rev_acc.at_cons = (….rev_acc r (List.cons x acc))
#    MEASURE ….rev_acc (struct xs)

# the case analysis written, the answers left out — (match ys (nil (hole empty))
#   ((cons y r) (if (leq x y) (hole before) (hole after)))) — and a property:
$F --spec $T.holes.insert_spec --use $T.holes.insert --ints 0,1,2 v3/search/test/tasks/holes.shard
#    HOLE ….insert.empty = (List.cons x ys)
#    HOLE ….insert.before = (List.cons x ys)
#    HOLE ….insert.after = (List.cons y (….insert x r))
#    MEASURE ….insert (struct ys)

# the same with nothing in scope stated: the parts declared as externs over what they read
$F --goal $T.sketch.rev_goal --hole $T.sketch.at_nil --hole $T.sketch.at_cons \
   --use $T.sketch.rev_acc v3/search/test/tasks/sketch.shard
#  FOUND size=6
#    FN (fn at_nil ((x0 (List Nat))) (List Nat) x0)
#    FN (fn at_cons ((x0 Nat) (x1 (List Nat)) (x2 (List Nat))) (List Nat) (….rev_acc x1 (List.cons x0 x2)))

W=$T.whole     # whole functions: "x in another form", "the inverse of z"
$F --spec $W.rev_onto_spec --hole $W.rev_onto --use $W.rev_onto v3/search/test/tasks/whole.shard
#  FOUND size=6
#    FN (fn rev_onto ((x0 (List Nat)) (x1 (List Nat))) (List Nat) (measure (struct x0))
#         (match x0 (List.nil x1) ((List.cons x2 x3) (….rev_onto x3 (List.cons x2 x1)))))
$F --spec $W.unmirror_spec --hole $W.unmirror --use $W.unmirror v3/search/test/tasks/whole.shard
#    FN (fn unmirror ((x0 ….Tree)) ….Tree (measure (struct x0))
#         (match x0 (….Leaf x0) ((….Fork x1 x2 x3) (….Fork (….unmirror x3) x2 (….unmirror x1)))))
# from what it must keep — sorted stays sorted, one more x, every other as often as before:
$F --spec $W.insert_spec --hole $W.insert --use $W.insert --use $W.le --ints 0,1,2 v3/search/test/tasks/whole.shard
#    FN (fn insert ((x0 Nat) (x1 (List Nat))) (List Nat) (measure (struct x1))
#         (match x1 (List.nil (List.cons x0 x1))
#           ((List.cons x2 x3) (match (….le x0 x2) (Bool.false (List.cons x2 (….insert x0 x3)))
#                                                  (Bool.true (List.cons x0 x1))))))
```

A `HOLE` line is the expression for the hole's place, in the names of its scope (a variable
the filling binds itself is `xK`); `MEASURE F (struct x)` follows where the fillings make `F`
call itself — the recursion clause `F` then takes. An `FN` line is the form that defines a
hole function: it stands in the place of its `extern`, or in the implementation of its view.
Each is a source tree the library answered, written as a line; the tree was read back, in the
scope of the file it is to stand in, as the program that was replayed (`v3/meta/code.shard`).
Where it reads there as something else the record gives no code — `HOLE F.NAME has no source:
WHY`, `FN NAME has no source: WHY` — and the problem is found all the same: a file that opens
a constructor named `x2`, the writer's name for a row's second variable, is one
(`test/tasks/clash.shard`). The
options are in `find.shard`'s header, the parts of a problem and the records in
`finder.shard`'s.

## Where what is found goes: the sidecar

```
$F --goal $T.holes.rev_goal --use $T.holes.rev_acc --write v3/search/test/tasks/holes.shard
#  …
#  WROTE v3/search/test/tasks/holes.auto.shard fill-for rev_acc holes=at_nil,at_cons
```

With `--write` the first answer's code for the holes of functions' bodies goes to the sidecar
of each function's file, `FILE.auto.shard`, the file `prove` writes proofs to
(`docs/LANGUAGE.md`, "A function's code in the sidecar"):

```
(fill-for rev_acc (fn 1631611479201210237) ((at_nil acc) (at_cons (….rev_acc r (List.cons x acc)))) (measure (struct xs)))
```

One entry a function: its name, the fingerprint of its form as the source has it, each hole's
code, and the measure where the code makes it call itself. The next load reads the function
with the code where its holes stand (`FILLED ….rev_acc holes=at_nil,at_cons (measure (struct
xs))`): it is defined, built and run as a function written that way, a theorem about it is
proven of it as filled, and `find` over the file meets no hole of it. Once the function's text
changes the entry is not its any more — `PENDING ….rev_acc fill_stale` — and its holes are
holes until `find --write` runs again. No source file is written, and the file's proofs in the
same sidecar are kept. What is not written, with its line: a hole without a name
(`NOT-WRITTEN F: …` — an entry stands under its hole's name); a function named by `--hole`
(its `FN` line is for its author to place).

## The search as a library

`finder.shard` is the search without a command line. A program that has a load asks it the same
question `find` does and gets a value back:

| call | gives |
|---|---|
| `(ground_of l)` | the load's program linked once, with the holes its functions hold — many problems are asked of one |
| `(ask_for GOAL SPEC)` | a problem with every part at its default: the goal's name as text, whether it is a property; `ask_option` and `ask_flag` set the other parts by the command line's words |
| `(find_in g ask)` | `FindNo WHY`, or `FindOk` with the verdict, the tally and the answers: for each, the unknown values (`Val`, with their types), each hole's code and the function it stands in, each hole function's form — code as a source tree, `(Tried SExpr)`: the tree, or why there is none —, each function's measure; or `FindAsks`, the search held at a call it is the asker's to answer (below) |
| `(ask_telling ask FNS)`, `(find_told p ANSWER)` | a problem whose goal calls functions the ASKER answers, and a held search told one call's value |
| `(found_lines r)` | the records `find` prints |
| `(write_fills l an w)` | an answer's code written to the sidecars; the `WROTE` and `NOT-WRITTEN` lines, and whether every function was written |

`find.shard` is that program: arguments, a load, these five calls, an exit code.

**A goal that calls its asker.** A problem may name functions the program declares and does
not define as TOLD (`ask_telling`): the asker answers their calls, the search does not look
for their bodies. They are for a judge the asker holds compiled — a checker, the elaborator —
where the goal is the outline of what is judged: the machine runs a judge two to three
hundred times slower than the judge compiled (below), and it cannot hold a value of the
toolchain's at all. A run of the goal that calls a told function stops at the call, its
arguments settled to the last cell (one that is not is settled first, as a primitive's is);
`find_in` answers `FindAsks` with the function, the arguments' values and the search in hand,
and `(find_told p (some VALUE))` goes on. The caller drives: the search calls nothing of the
asker's. A call is asked each time a run makes it — a round walks again what the rounds
before it walked —, so an asker keeps what it answered, and answers a call the same way each
time. The run keeps what it was told, and the replay of an answer under `ev` is answered from
that: the answer is `ev`'s given the same answers, and what gave them is the asker's to
vouch for. A program outside the toolchain asks through its view (`v3/meta/mod.req.shard`:
`search_ground`, `search_start`, `search_asks`, `search_told`, `search_found`, `search_lines`
— a program linked once, a search as a value, by names). The asker is the compile step's
walk (`v3/compile/judge.shard`, "the ways under the search's control"): the unknown
is a proof's path, the judge is the elaborator, and K checks what is found. A build of
the compile step gives its walks' side goals to it, and `findproof`
(`v3/search/findproof.shard`) gives it a file's theorems.

## How it works

| file | what |
|---|---|
| `narrow.shard` | the **narrowing machine**: `ev`'s machine (`v3/meta/ev.shard` — the same linked program, the same primitives) over values that may be references to cells of a heap: an unknown, a suspended call of a hole function, or a settled value. It passes references around unread and stops, with the cell and the rest of the run in hand, where the program reads one that is not settled — and where it calls a told function. Heap and continuation are values, so a stopped run is resumed in as many ways as there are ways to settle the cell, and all of them share what ran before |
| `task.shard` | the problem, and what makes a stopped search's state an answer: what is still undecided is filled with the first thing of its type, the hole functions are written into the program, and the goal is **replayed under `ev`**. Only an answer `ev` gives the same yes to is reported |
| `drive.shard` | the ways to settle a cell, and the walks. For a goal: depth first under a size bound raised one at a time, from the first bound asked for (`--first`; 1 unless given, and with the last bound for it one walk, depth first). For a property: its tests, made from the parameter types by size, run in order, a branch ending at the first no; the bound is a depth (how deep a row's expression nests, and one less, how deep matches do); and a failure carries its *conflict* — the hole functions whose bodies the failing run entered — so a level whose hole function is no part of it is not tried another way: a function whose rows are reached by different tests is found row by row. A round's fuel is set by what the costliest answer so far took. Also the comparison walk, `--enum`: every candidate decided whole before it is run |
| `finder.shard` | the search as a library: the problem as asked (`Ask`), the holes of the load (`placed_holes`: each hole a run of the goal reaches, with what its owner's body says of the names it is handed), the answer as a value (`find_in`; its code written as source trees by `filling_source` and `found_fn_source`, over `v3/meta/code.shard`), the records (`found_lines`), the code into the sidecars (`write_fills`) |
| `find.shard` | the command over it: arguments, the load, `--batch`, `--closed`, `--write`, the exit code |
| `test/` | `find_test.sh` (an entrypoint of `v3/test.sh`): the problems of `problems.txt` over the task files, against `expected.txt`. `findproof.sh` (native only, under `V3_NATIVE=1` and in CI's `native` job): `findproof` over the theorems of `proofs/`, a line a theorem against `expected_proofs.txt`, and its measure over the written theorems of `proofs/written.shard` against `expected_measured.txt`. `cost.sh`: what a build of the compile step costs, question by question — a measurement, no gate (below, "In a build"). `refound.sh`: what of the tree's written proofs the search finds again — a measurement, no gate (below, "Written proofs found again"). `proofs/`: the theorems `findproof` is asked of, with `fns/run.shard` the functions those of `proofs/run.shard` are stated of; `tasks/holes.shard`: sketches with holes in place; `tasks/sketch.shard`: the same with externs; `tasks/whole.shard`: whole functions from properties; `tasks/clash.shard`: code that is found and has no source where it is to stand |

## What a verdict claims

| verdict | claim |
|---|---|
| `found` | the goal answers yes on what is printed — under `ev`, replayed. For a property: on every test, and on nothing more — a function found is consistent with the tests, and too few tests are satisfied by wrong ones (the test's problems show one); its law is still to be proven. The first answer found is among the smallest in what the runs needed decided |
| `none` | every branch ended, none cut by the size bound or by fuel: no answer over this vocabulary and these integers, at any size |
| `bounded` | no answer of the last size bound or less; `out=` counts the branches that ran out of fuel, which the claim does not cover |
| `gave_up` | the work budget ended first: nothing is claimed |

Work is counted in function entries, the machine's fuel, so a count means the same on every
engine.

## What is measured (the test's problems; work in function entries)

| problem | lazy | generate and test |
|---|---|---|
| a list of four values by its reversal | 163 | 963 |
| a stack program by its result | 1,119 | 3,012 |
| the inverse of `rev`, whole | 1,832 | 2,777 |
| the inverse of a map, whole | 1,393 | 3,502 |
| the inverse of a tree's mirror, whole | 3,578 | 10,573 |
| reverse with an accumulator, whole, against the plain one | 12,672 | 26,966 |
| a tree's flattening with an accumulator, whole | 22,499 | 29,664 |
| insertion into a sorted list, whole, from three things it must keep | 4,437,150 (2 s) | not within 20 million |
| a sketch of reverse, two holes in place, from two examples | 923 | 3,412 |
| a sketch of append, one hole in place, from two examples | 360 | 542 |
| the inverse of a tree's mirror, the whole body one hole | 4,104 | 12,170 |
| insertion into a sorted list, the case analysis written and three holes | 14,847 | 13,339,528 |
| the sketch of reverse with its parts declared as externs | 17,497 | 1,881 |
| the sketch of append with its part declared as an extern | 3,704 | 833 |

Every search but the insertion is well under a second on the binary; a process is 2.3 s,
nearly all of it the load. Running a goal on something half decided pays where the unknown
is data and where a function is found whole: the rows of a match are decided by the tests
that reach them, and a failure revisits only what its run entered. The insertion shows it:
a match on a parameter, under it a match on a comparison, three rows — generate and test
does not reach it. Most of its four million entries go to the rounds before its own (deep
expressions under one match, which no body of that shape satisfies). With the case analysis
written and the three answers left as holes it is found in fifteen thousand: what the author
knows of the shape is the costly part of the search.

Where a sketch's parts are holes in place, the search knows the owner and calls it on proper
parts alone. Where they are declared as externs it knows a signature and no more: a hole
function calls the sketch's own function with nothing saying on what, a half-decided body
can loop without asking for anything more, and each such branch is run to the round's fuel —
the last two rows, the same two sketches as the first two of the four above them.

## On a machine model (by hand: `test/tasks/span.shard`)

The unknown is a `(List Instr)` of the x86-64 model (`v3/models/x86`), folded through the
model's `exec` from three starting states; the goal reads `rax` at the end. Registers are
numbers in `Instr`, so `--ints 0,1,6,7` names `rax`, `rsi`, `rdi` and the immediate 1.

| wanted | lazy | generate and test |
|---|---|---|
| `rax := rdi` (one instruction) | found, 10,885 entries | found, 7,445 |
| `rax := rdi + rsi` (two) | found, 14.0 million, 9.7 s | found, 35.3 million, 17.1 s |
| `rax := 2*rdi + 1` (three) | not within 50 million | not within 50 million |

Work grows about 3.3 times a unit of size. With every example input under 256 a byte move
(`Movzx8`) passes as an answer: the examples must tell the wanted function from its near
neighbours. So `find` runs a real machine model as it is, and is of use there for spans of
one or two instructions; past that it needs what it does not have — two instruction lists
that leave every test state the same are one candidate, not two. The file is not among the
suite's problems: a load of the model is too long for the bootstrap.

## A proof as the unknown (by hand: `test/tasks/kjudge*.shard`)

The unknown is a proof and the goal is a judge of it. The environment is small and K checks it
from the empty one: `Nat`, three predicates and a handful of axioms (`p0 : P 0`,
`pq : ∀ n, P n → Q n`, `qr : ∀ n, Q n → R (n+1)`, `ps : ∀ n, P n → P (n+1)`). Three judges
over the same machine, on theorems that take one, two and three lemmas:

| the judge | one lemma | two | three |
|---|---|---|---|
| K's `check` on the whole proof, a term of constants and applications (`kjudge.shard`; six constants) | found, 865,564 entries | found, 164.5 million, 2 min | not within a billion |
| K asked part by part — `infer`, `whnf`, `is_def_eq`, a function before its argument (`kjudge2.shard` `by_parts`; eight constants) | found, 576,254 | found, 28.7 million | not within a billion |
| a checker written for the search, the unknown a tree of lemmas each with the term it is applied at; K checks the answer once (`kjudge2.shard` `judged`; five lemmas) | found, 30,456 | found, 31,648 | found, 32,275 |

K is no judge for a search: its terms carry a hash made when they are built, so K is handed
whole terms only, and a candidate is refused after it is decided to the last node. In the
last row about 30,000 entries of each figure are K's one check of the answer; the search
refused 9, 15 and 27 candidates. A lemma applied at a term of 2, 6, 12 and 24 nodes is found
by that checker with 19, 36, 60 and 108 refusals: the comparison of the lemma's conclusion
with the goal settles the term a node at a time, as matching does. K asked part by part
takes 3.8 million entries at 2 nodes and does not finish at 6.

Where a lemma has a term its conclusion does not name — the middle of
`tr : a < b → b < c → a < c` — the checker that compares terms has the machine enumerate it
(`kjudge3.shard`). A checker that keeps what each variable stands for, with the unknown the
proof's outline alone — which lemma over which proofs — does not (`kjudge4.shard`, a
first-order unifier in the goal). Entries to prove `0 < k` from `ls : n < n+1` and `tr`:

| k | 2 | 3 | 4 | 5 | 8 | 12 |
|---|---|---|---|---|---|---|
| terms compared | 228 | 3,192 | 128,356 | 10.9 million | | |
| variables kept by the checker | 67 | 234 | 832 | 3,288 | 271,892 | 105 million, 100 s |

The second row grows about four times a step: every bracketing of a chain of `tr` is a
proof, and the walk meets all the smaller ones first. The machine ran 0.2 to 1.4 million
entries a second on these.

What interpretation costs a judge (`kbench.shard`: one program, as a binary and under the
machine, each judge asked some ten thousand times in a loop):

| the judge | entries | as a binary | on the machine |
|---|---|---|---|
| K's `check` of the theorem of three lemmas | 5,816 | 19 µs | 3.5 to 4.7 ms |
| the checker with its unifier, a chain of sixteen lemmas | 1,369 | 4 µs | 0.9 to 1.3 ms |

The machine runs a judge 200 to 300 times slower than the judge compiled: 1.1 to 1.6
million entries a second against some 300 million. `ev` runs it about as the machine does.
Two thirds of the machine's time is allocation for the run it keeps as a value (`nv_ret`,
`nv_term`).

A goal with a cheap test before a costly one needs `--fuel-min`: a round's fuel follows the
costliest answer so far, a refusal is cheap, and the candidate that passes the cheap test
runs out in K's check — `bounded … out=1`, the round not walked again because other branches
answered no. The files are run with K's implementation linked (`v3/kernel/k` as a second
root; `kjudge3` and `kjudge4` need none), and are not among the suite's problems:

```
$F --fuel 200000 --size 17 --budget 1000000000 --goal $T.kjudge.t2 v3/search/test/tasks/kjudge.shard v3/kernel/k
$F --fuel-min 1000000 --fuel 4000000 --size 40 --goal $T.kjudge2.vs4 v3/search/test/tasks/kjudge2.shard v3/kernel/k
$F --size 40 --budget 300000000 --goal $T.kjudge4.lt12 v3/search/test/tasks/kjudge4.shard
```

## A proof's path, the judge compiled (`findproof.shard`; `test/findproof.sh`)

The compile step's walk asks the search for a path of `v3/compile/outline.shard` — at each
state of a proof a way taken, or skipped for the next — and answers the outline's three told
functions with the elaborator, compiled (`v3/compile/judge.shard`, "the ways under the
search's control"): a state is a proof state with its open goals, each with the depth it may
still be solved to; a way is what the judge tries on a goal, in its order (the words read, a
computation, a hypothesis whose key fits, a lemma whose key fits, arithmetic); a step applies
the way, and is taken once. A goal with no
unknown in it has ONE way, whatever its own ways are: it is closed by a search of its own,
begun and ended inside that step (`tw_j_alone`), so a path has one step for it and the search
has no way back into it. The walk asks
for one round, depth first: a way is applied only where the path through the ways before it
failed. `findproof`, a program on the
toolchain's view, gives a file's theorems to it — the lemmas of a theorem's hint
`(lemmas NAME…)` the kit —, the state the found path ends in answers the theorem, and K
checks the term. `--first 1` asks the search for the smallest path first.

```
v3/build.sh v3/search/findproof.shard v3/bin/findproof --native
v3/bin/findproof --root v3 --init $EXPORT --init-index $INDEX v3/search/test/proofs/chain.shard
#  FOUND size=1000000
#    ARG 0 compile.outline.Path = (Step Take Done)
#  JUDGE asked=118 steps=47 passed=7 states=16
#  …
#  FINDPROOF: modules 1  accepted 4  …  pending 1  …
```

A theorem's statement holds no unknown, so the path printed for it is that one step; the
paths of the searches made inside it are not printed, and the judge's counts are its own
with theirs.

Its test theorems: chains over a relation with a hypothesis that it is transitive
(`test/proofs/chain.shard`: the middle term of each use is the elaborator's unknown until a
fact settles it); the same kinds of work at hundreds and thousands of ways
(`test/proofs/wide.shard`: the longest chain that three levels of a lemma's premises reach
and one fact past it, a chain among facts that lead nowhere, rules that fail at their last
premise, a statement nothing proves); and eleven lemmas of the compile system whose written
proof is one term of lemmas applied to lemmas, stated again with the proof left out
(`test/proofs/lib/`). `test/findproof.sh` holds each as a line of
`test/expected_proofs.txt` — K's verdict, the search's, the judge's counts —, so a change
of what a search tries, or of the order it tries it in, shows there.

| the theorem | calls answered | ways applied | went through | a proof |
|---|---|---|---|---|
| a chain of 2 facts | 36 | 12 | 3 | found |
| a chain of 4 | 118 | 47 | 7 | found |
| a chain of 6 | 682 | 310 | 24 | found |
| three `<=` in a row | 66 | 24 | 5 | found |
| a relation's converse, which does not hold | 14 | 5 | 0 | none |
| a chain of 8, the longest three levels reach | 2,338 | 1,097 | 61 | found |
| a chain of 9 | 2,823 | 1,342 | 60 | none |
| a chain of 6 among twelve facts that lead nowhere | 1,294 | 616 | 24 | found |
| three rules deep, the first rule of each head failing at its last premise | 92 | 28 | 7 | found |
| the same rules, a statement they do not prove | 170 | 75 | 4 | none |
| `num.shard` `test_ltu_false_le` | 52 | 15 | 5 | found |
| `num.shard` `pred_falls` | 43 | 11 | 4 | found |
| `num.shard` `pred_falls_lt` | 36 | 10 | 3 | found |
| `lib/region.shard` `put_frame` | 51 | 15 | 4 | found |
| `lib/blocks_reg.shard` `le64_put_other` | 28 | 8 | 3 | found |
| `lib/heap.shard` `put_skip` | 75 | 24 | 6 | found |
| `lib/scan.shard` `txt_sub_free` | 56 | 16 | 7 | found |
| `lib/shape.shard` `sh_keep` | 41 | 17 | 3 | none |
| `x86/seam.shard` `arrives_from` | 37 | 10 | 4 | found |
| `x86/seam_laws.shard` `agree_le64` | 72 | 24 | 7 | found |
| `start_rep.shard` `start_args_readable` | 111 | 42 | 10 | found |

K accepts each proof found. The lemma of the compile system that is not proven, `sh_keep`,
is stated at a definition its lemma's conclusion stands under, which a key does not see
through. A way applied to these statements is cheap — the 21 theorems are a second of
search beside twenty of loads —, and a kit's size does not show on them: with the 63
library lemmas of the lexer's kit set BEFORE the lemmas a proof needs, three of the
compile system's lemmas above took one or two ways more each (26, 16 and 13 for 24, 15 and
11), a lemma whose conclusion's key does not fit a goal not being tried on it. What a kit
costs is what its lemmas that DO fit cost on a tie's goals, and that is measured on a
build (below). Asked for the smallest path first, the chains of 2, 4 and 6 are found
with 15, 56 and 335 ways applied: every way of every state on the way to a path, in the
search of each goal that stands alone.

**In a build.** A build program of the compile step (`v3/compile/claim_build.shard`,
`lib_build.shard`) gives every goal its walks do not walk to the search, through one door
(`walk.shard` `tw_solve`): the premises of a rule that are no statement's tie, all of one
rule's together; the premises of what settles a meaning's test; a fact to carry; the
file's facts; the cases of a fact of the meaning. The walk has no prover of its own beside
it: a question whose search cannot start is left, and its line says why. Behind the door a
refused step answers its symbol alone (the view's `proof_quiet`): a search reads of a
refusal that it was one, and its text is not built.

A build with nothing said REPLAYS the proofs kept beside its claim and searches for none
(`v3/compile/README.md`, "The proofs a build keeps"); the figures below are of builds asked
to FIND (`--find`), which is what a fill of a claim costs and what CI runs where the walk,
its prover or the toolchain changed (`bin/ci_record.sh`, the pass `finds`).

| the build, asked to find | what it fills | function entries, thousand millions |
|---|---|---|
| `up` (`v3/compile/examples/up`: 11 questions, a program that stores and writes) | 11 filled, K accepts 13 | 9.15 |
| `lex/lexer` (`examples/lex/lexer`: 5 questions, the formatter's lexer as a module behind a view, its loop one tie split four times in a row) | 5 filled | 51.19; 4 min 56 s beside other builds |
| `lex` (`examples/lex`: 33 questions — 20 its own, the program that reads a file of any size, calls that module and writes the tokens, and 13 of four of the five views it is linked with, the lexer's loop and the reader's among them) | 33 filled, K accepts 28 | 113.49; 10 min 42 s beside other builds |
| `own` (`examples/own`: 7 questions, functions that write memory in place) | 7 filled, K accepts 7 | 3.30 |
| `thrice` (`examples/thrice`: 19 questions, a pool's blocks taken and given back) | 19 filled, K accepts 21 | 17.18 |

The work is in function entries as the runtime counts them (`SHARD_STATS=1`): the machine
has other work on it, and its seconds are of no one load.

Where a build's seconds go, by `test/cost.sh` — a build program's run with the moment each
line was written, so each question has its seconds, and the whole beside an earlier run
(`--against`): what a change of the prover costs or saves is read there, on real ties
under real kits. One run each, beside other builds:

| the build | whole | the loads | the questions | the longest question | the views' checks and the link |
|---|---|---|---|---|---|
| `own` | 11 s | 6 | 4 | 3 | 1 |
| `up` | 34 s | 24 | 1, a view's own 1 | under 1 | 8 |
| `thrice` | 56 s | 26 | 21, a view's own 1 | 9 | 9 |
| `lex/lexer` | 296 s | 11, its view's check among them | 285 | 273 | no link |
| `lex` | 642 s | 39 | 76, the views' own 512 | 29, and two views' own 198 and 194 | 15 |

A small program's build is its loads and K's checks, the search a seventeenth to two fifths
of it; the lexer's is TWO loops: the tie of its own loop, nine tenths of its module's build,
and the loop of the reader (`v3/compile/plat/whole`). A run asked to find searches a view's
questions again in every program linked with that view: of `lex`'s 642 s the two loops are
392, its own twenty questions 76. The machine's load moves a question's seconds by a third
from one run to the next — the lexer's loop was 273 s in its module's build and 198 in
`lex`'s. Lemmas of other functions' proofs — of the code that writes the
tokens out, of the entry's path and arguments —, were each tried on every goal of the
lexer's loop its key fits while the loop stood in the program's claim, a fifth of that
build's work (`docs/DECISIONS.md`, Measured, "Lemmas of some ties alone"). The loop now
stands in a module with a build and a kit of its own (`v3/compile/examples/lex/lexer`),
and that kit holds none of them.

What is tried on a goal: the hypotheses and the lemmas whose key fits, no lemma that must
leave a premise where no level is left, no lemma with a premise only a fact closes where
nothing has that premise's key, no fact on an equation of two different numerals
(`judge.shard` `tw_refuted`, `keys.shard` `tw_fit_hyps`, `tw_fit_kit`); and, where a kit hands over the
names of a library that says memory as pieces, the ways of such a fact — the fact read, a
piece made by a lemma, the goal cut at the first piece missing (`tw_piece_ways`,
`tw_way_step`), a cut's two goals at the goal's own level (`tw_way_left`). A goal with no
unknown is ONE WAY of a state under the judge ("a goal that stands alone"): a search of the
goal's own, begun and ended inside that step, not made again where it failed, the failures
kept from one search of a question to the next (`tw_j_alone`, `tw_solve_on`). A wrong claim
is left open with its open goals shown. The time is what a refused application costs
(`docs/OPEN.md` §1).

## Written proofs found again (`findproof --measure`; `test/refound.sh`)

How far a search that chains facts reaches into proofs written by hand. `findproof
--measure FILE…` reads each file in a session that shows written proofs too, and asks the
search for each theorem's statement with THE THEOREMS OF THE SAME FILE BEFORE IT as its
lemmas, the latest first, at the walk's depth and count of steps. The written proof stands
whatever the search answers; a path counts where the state it ends in holds a term for the
goal, and K is not asked about it. `test/refound.sh` runs it a process a file and sums.

```
v3/search/test/refound.sh v3/compile/num.shard v3/compile/lib/own.shard
#     v3/compile/lib/own.shard                 found again  18 of  47     52 s
#     v3/compile/num.shard                     found again   8 of  48     27 s
#  refound: found again 26 of 95 written theorems, 2 files
```

Over the compile system's libraries and its own files of lemmas, 39 files: **46 of 732**
written theorems found again, each file in seconds — `lib/own.shard` 18 of 47, `num.shard`
8 of 48, `lib/tree.shard` 5 of 20, and none in twenty-three of the thirty-seven files that state one. On the 506 of those that
`prove`'s engine was measured on (`prove --measure`, unaided: the ladder of computing,
rewriting, arithmetic and induction, `v3/meta/engine.shard`), the engine closes 22, the
search 40, and 8 are both's: the two finders reach different proofs, and together a tenth of
these. The engine on the search's 21 test theorems of that day, their lemmas its hints, closes none.
The search has no way that rewrites, splits a case or inducts, and the engine none that
applies a lemma and proves its premises. By the steps the WRITTEN proofs use (a count of
step heads, which says what a proof was written with and not what it needs): what the
search alone finds again is a lemma applied, one step at the median; of the 452 neither
finds, seven steps at the median, 253 apply a lemma AND rewrite or split a case — both
finders' ways in one proof —, and 184 use only what the search has in kind, a lemma
applied, arithmetic, a computation. Of those 184 all but 24 cite a fact the measure does
not hand the search: 86 a theorem of another file, 138 a name of Init's, most often a
conjunction taken apart or made (`And.left`, `And.right`, `And.intro`). So the figure
above is a floor for the search under a list of one file's lemmas, and what a wider list
costs is the breadth of `docs/OPEN.md` §1.

## A proof checked by subject code (`proof/`, `checker.shard`; `findproof --checker`, `--both`)

The judge of the two sections above is compiled into the program that asks, and the search's
machine sees an outline of 43 lines and nothing of the proof work. Here the proof work is
SUBJECT CODE: a proof checker written in ordinary shard that the machine interprets, as it
interprets the program around a hole (`docs/LAW.md` §6, 65). A trial: it stands beside the
judge, which every build still runs.

| file | what |
|---|---|
| `proof/term.shard` | plain terms — a constant by number, a local, a numeral, a variable, a function applied to one argument, a binder ("for every x of this domain, the body": a quantified statement and an implication alike), a token for what is not looked into —, the table of what the variables stand for, and a statement's key |
| `proof/run.shard` | matching, and a function run by its own equations: two terms are matched as written, and where they do not fit so each is rewritten at its head by the equations handed over — a rule for each, "for arguments of these shapes the function is this" — and matched again; a function with fewer arguments than its rules take is given a local of the comparison's own |
| `proof/fact.shard` | a statement held as a fact; the action "by a fact": a hypothesis or a lemma applied, each leading binder a variable where its body names it and else a premise, the premises the goals left, the last first; and a goal made ready: its leading binders introduced, each a local of its own, each proposition among them a hypothesis more |
| `proof/compute.shard` | the actions that compute: an equation whose sides are one term, as written or once each is run, and a comparison of two numerals |
| `proof/sum.shard` | the action "by arithmetic": does a comparison follow from the goal's hypotheses by linear arithmetic — the toolchain's step `arith` read again over plain terms: the rows of the goal denied, of the hypotheses and of what the atoms bring, refuted by Fourier–Motzkin elimination, then with what a truncated difference and an absolute value bring |
| `proof/check.shard` | the goal a search is asked with, `proved`: the statements made facts and the equations rules once, the recursion over the proof and the list of a goal's ways, in the judge's order; and `resolved`, which says what a proof's picks were |
| `checker.shard` | compiled, on the toolchain's view: a question translated to a plain problem, the search asked (`search_given`), the proof found run again by the toolchain's own steps |

**The unknown is the proof, a tree**: at a goal a pick among the ways the checker lists for
it — taken, or skipped for the next —, over the proofs of the goals the way leaves. The
machine settles a part of the tree where the checker reads it: a pick only where the goal
has a way, a proof under it only where the way left a goal. Walked once, depth first, that
is the judge's order, and the checker's depth rule (three levels of premises) is three
lines of its own code.

**A theorem gets in as a value.** The asking program makes the goal ready as a prover does
and writes its target and the STATEMENTS of its hypotheses that are propositions and of the
lemmas of its kit as plain terms — a lemma's statement first made a goal and opened, so
that it is in the spelling a goal has. What a fact of a statement is — which binder a
variable, which a premise, what it concludes — is the checker's own code to say, the same
for a hypothesis of the theorem and for one a goal introduces. What the checker cannot look
into is a token: a function written out, a sort; a statement that holds such a part over
one of its own binders is left out. The problem is the goal's first argument, given
(`docs/META.md` §4.6); the checker's program is linked once for a run.

**A goal carries its own hypotheses.** A premise may be quantified — "for every memory, what
holds of the one description holds of the other" (`v3/compile/lib/own.shard`) —: its goal
is made ready as the judge makes one ready, its binders introduced as locals no other goal
has and each proposition among them a hypothesis at the next place, and it is proven under
those. An application is a function applied to ONE argument, so a description applied to a
memory, `(A d mh)`, matches `(star B C d mh)` part for part with `A` the description: no
function is made up by the matcher.

**A function is run by its own equations.** The toolchain's `apply` and `rfl` take a fact
that does not fit as written, or an equation whose sides differ, and let K evaluate both
sides. The checker has no K: the asking program hands it, for every constant the problem
names and every constant those name in turn, the DEFINING EQUATIONS the session holds —
the theorems `NAME.eq_1`, `NAME.eq_2`, … of a `fn` —, each only where K itself closes it
by `rfl`, so that a rule never says more than K computes. Where two terms do not match as
written the checker rewrites each at its head by the first rule its arguments fit, until
none does, and matches again; an argument is run only where a rule's pattern asks what it
is, and a rule never settles a variable of the search. What has NO equation is not run: a
`def`, which the definer gives none; and the base library's own functions and the kernel's
arithmetic, which K computes by itself.

**Arithmetic is the last way of a comparison**, as it is the judge's: on a goal whose target
is `<`, `<=` or a denial, with nothing undecided in it, after every fact. The step that
runs when the proof is run again is the toolchain's `arith` over the goal's hypotheses,
which finds its own certificate; the checker has only to say what that step will answer,
on every goal on the way — a yes where the step refuses is a proof refused, a no where it
closes the goal is another proof than the judge's, or none. So `proof/sum.shard` is the
step's reading written again over plain terms (`v3/meta/arith.shard`: which statements are
rows, what a side's atoms are and what each brings, the elimination and its bounds, the
stages for an absolute value and a truncated difference), with no proof built. The
constants it reads have fixed numbers, which the asking program gives them first in every
problem. A function with a BOUND — a machine word's number is below 2^64 — is handed over
as the function and the lemma that says so, and arithmetic is given the lemma at each
application the goal holds, as the judge gives it.

**What is found is run again** by the toolchain's steps on the real goal — `rfl`, `decide`,
a hypothesis applied by its place, a lemma by its name — and closed as the judge's proof
is: K checks it. A proof the checker accepted and a step refuses is counted
(`replay=refused`) and is a defect of the checker or of the translation.

A project's or a library's own action is a function in a file of its own, called by name
from a goal file of `check.shard`'s shape: the recursion and the list of ways are the goal
file's, so nothing is passed as a function.

The checker alone, with no translation, is among `find`'s problems on both engines
(`test/tasks/proof.shard`: theorems stated by hand as plain data; `test/find_test.sh`).

```
findproof --root v3 --init EXPORT --init-index INDEX --both v3/search/test/proofs/chain.shard
#  JUDGE asked=36 steps=12 passed=3 states=8
#  CHECKER FIND: found size=1000000 work=545 settled=11 no=6 … picks=3 lacks=0 replay=ok
#  SAME yes
```

**Measured** (`test/findproof.sh`, `findproof --both`; work in function entries of the
machine):

| asked of both | the judge | the checker |
|---|---|---|
| the ten chain theorems of `test/proofs/` (pure chaining) | 7 proved, 3 left | the same 7 and 3; each proof THE JUDGE'S TERM (`SAME yes`) |
| the three with a quantified premise (`test/proofs/quant.shard`) | 2 proved, 1 left | the same 2 and 1, each the judge's term |
| the five that want a function unfolded (`test/proofs/run.shard`) | 4 proved, 1 left | 2, each the judge's term: the two a `fn`'s equations run; the other two unfold a `def`, which has no equation to hand over |
| the five that want arithmetic (`test/proofs/sum.shard`) | 4 proved, 1 left | the same 4 and 1, each the judge's term — a difference truncated at 0 and a lemma whose premise arithmetic closes among them |
| the eleven lemmas of the compile system stated again | 10 proved | the same 10, each the judge's term |
| a proof the toolchain's steps refused | | none |
| the longest chain three levels reach (`wide.rel8`) | 1,097 ways applied | 32,162 function entries, 606 cells settled, 538 branches that answered no |
| one fact past it (`wide.rel9`, no proof) | 1,342 ways applied | 36,982 entries |
| the 732 written theorems of the compile system's libraries (`test/refound.sh --both`) | 46 found again | 40: 38 of the judge's 46, each the judge's term (`same=yes`), and two the judge runs out of its count of steps on (`lib/own.shard` `own_pick6`, `own_pick7`), which the toolchain's steps take; of the 684 neither finds, none is found by the checker alone; 23.5 million entries for the 732, 12 million of them six questions of `lib/own.shard` that end at the budget of two million where the judge ends at its own |

The two columns' units are not one: the judge counts every way it applies — a hypothesis
that is no fact and a computation that cannot close a goal among them —, the checker's
machine counts function entries, the cells of the proof it settled and the branches that
ended in no. A function entry of subject code is some microsecond on the machine
(above, "What interpretation costs a judge"): the 34 theorems are searched in a tenth of a
second, and the run is the loads of the files that state them.

Of the 8 written theorems the judge finds again and the checker does not, by what the
judge's proof was made with (`findproof --both --measure`, `uses=`):

| the proof wants | theorems |
|---|---|
| a `def` unfolded, which has no equation: a hypothesis that fits once one is (`lib/recs.shard` `rbtop_any`), an equation of one (`lnk.shard` `lk_wx_here`) | 2 |
| the kernel's own evaluation of the base library: a product of a list's length (`lib/heap.shard` `len_step`), a pair taken apart or put together (`tie_at.shard` `pair_world`, `sys_f.shard` `opened_pair`), a machine word's number through a test of a list's length (`sys.shard`, three) | 6 |

**Beside the judge inside a build** (a probe outside the tree: at every search a build asks
the judge for, the first goal also translated and searched by the checker, the moments
written out; the lexer's build asked to find, 27 questions, a list of 110 lemmas at the
median; of the checker before a premise could be quantified, and not taken again):

| of 5,648 searches | the judge | the checker |
|---|---|---|
| goals closed | 3,140 | 650 of those, and none besides |
| work | 242,568 ways applied, 516 s | 20.2 million function entries in all |
| one application | about 1.1 ms, compiled: the toolchain's own step on a goal of some fifty hypotheses | some 270 entries, a tenth of a millisecond, interpreted: it matches as written and computes nothing |
| a search that finds nothing | | 11 ms whatever it does, and 0.41 µs a function entry |

So the machine's speed is not what a search for a proof by a checker costs today: a
function entry of subject code is under half a microsecond here, and a failed application
a fourteenth of what the real step takes compiled. What costs is around the search, in how
this trial is plumbed: the list of lemmas is translated again for every goal (12 ms at the
median, 87 s of the run), the problem is checked and converted on its way in, and a proof
found pays some 230 ms for the library's replay under `ev`, which links the program again,
and for the records it renders. And what is missing is reach: the checker closes a fifth
of the goals the judge closes in that build — the rest want the actions below. A proof the
checker found there was not run again by the toolchain's steps; in the tests above every
one is.

**What the checker lacks, and where it must come from.** Two of the judge's cuts cannot be
written in a checker: a goal that failed is not searched again, and a goal that shares
nothing undecided with the others is proven once. Each needs something kept from a branch
the search has left, and subject code keeps nothing when the machine backtracks: they are
the machine's to have or they are lost. The machine has neither for a goal's values
(`docs/OPEN.md` §3). And what the judge has that the checker does not: K's evaluation
where the checker has no equation to run by — a `def`, the base library, the kernel's
arithmetic on numerals —; the words of an intermediate-code expression; a fact of memory
said as pieces.

## What is not here yet

- A function calls itself structurally or not at all; recursion on a number is not made.
- A found function is as good as its tests. They are every small argument in generation
  order, more of them where the property has more parameters; nothing looks for the argument
  that tells a found body from the wanted one, and nothing proves the property.
- A primitive (`+`, `<`) is in a body only through a function of the vocabulary that wraps it.
- An unknown integer is tried at the listed values only; nothing solves for one.
- A hole is filled where its function has no type parameter and the place gives it a type
  (`docs/LANGUAGE.md`); a filling binds no `let` and uses a function-typed parameter not at all.
- Code is stored for a named hole of a function in a file of the load's root; not for a bare
  `(hole)`, and not for a function inside a sealed directory. A function with stored code is
  searched again only once its text changes or its sidecar's entry is removed.
- A told function is answered in a goal's own walk: a property's walk and `--enum` answer
  none, and a call of one there is where the run is stuck. It answers one value: the asker
  cannot hand back several for the search to try each. A host call other than a told
  function (a file read) is where the machine is stuck.
- The goal is a program the author writes. Nothing yet turns a `requirement` or a `theorem`
  into one, and `find` does not prove the property of what it found: with the code in the
  sidecar that is `prove`'s part, over a `theorem … auto` the author states. A property's tests
  are all the small arguments in generation order; a found function that fails a larger one
  is not caught here.
- ONE finder of proofs. `prove`'s engine and the search with the walk's judge are two, with
  ways that do not overlap, and neither is the other's client: a goal that wants a lemma
  chained and then a rewrite is found by neither. Both are to give way to a checker the
  search runs (`docs/LAW.md` §6, 65), each when that checker passes its test; the checker
  above is that trial and has neither's reach yet. A lemma added to a
  search's list is tried on every goal its head fits (`docs/OPEN.md` §1), and the one merge
  tried — a meaning's test handed to the search — doubled the largest build's work
  (`docs/DECISIONS.md`, Proofs and automation).
- For a checker run as subject code: actions that rewrite, run a function, split a case,
  induct or do arithmetic; a statement with a quantified premise; and in the machine, what
  a checker cannot hold — a sub-problem met again that had no answer not searched again, a
  finished part that nothing later reads not done again where something later fails
  (`docs/OPEN.md` §3).
- The functions of this directory are programs without definitions, a handful of helpers
  aside: nothing is proven about the machine, and nothing rests on it — an answer rests on its
  replay.
