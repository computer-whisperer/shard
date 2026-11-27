# Meta: acting on shard from a shard program

**Status: proposed 2026-11-27. Nothing in this file is built.** It states an interface before any
code, as ruling 31 asks. Names of calls are placeholders. When the interface is built this file
becomes its reference and this paragraph goes. The owner's words it rests on are in §12.

## 1. In one page

A shard program that treats shard as material — builds declarations, proves things about them,
runs them, searches for them — imports the toolchain as a library and calls it. It holds the
toolchain's own values. Nothing it does passes through text or through a file, unless the thing is
to be kept.

Today that is not possible. Each facility of the toolchain can be reached only through the format
its command reads or prints, and the toolchain always holds control:

| facility | its only door today | consequence |
|---|---|---|
| the loader | a file path, or a file's bytes | a program cannot hand it declarations it built |
| proofs for a load | a sidecar entry, or a tactic library run under the interpreter | a program's own prover cannot be called; the one way in is a file |
| a tactic library | bytes in, bytes out, through the command-line argument codec | it reads goals as printed and cannot ask the environment anything |
| proof steps | a script whose terms are source | a caller that holds a checked term prints it to use it |
| the search | printed answers | its own caller parses them again |

The interface proposed here is six groups of calls on values (§4): a session, declarations in, a
theorem and its proof, working a goal, terms, running and searching. A seventh, keeping what was
found, is the sidecar and stays apart: it is for persistence and nothing else.

What it changes in the existing toolchain:

1. Reading a theorem is split at its statement: the statement can be returned as a goal, and the
   proof taken back as a term.
2. A list of forms can be added to a module that exists only in memory.
3. The proof steps that take a term get a second entry that takes it checked. The steps
   themselves already run one at a time on a goal and are called as they are.
4. The search answers with source trees.
5. Four places that pass text between two parts of one run are deleted (§7).

Three consequences reach past the code (§8): whose report of "accepted" is believed; a project
with provers of its own is built by a program of its own; and a proof that is kept and names a
term from its goal needs that term as source.

Five choices are the owner's (§10).

## 2. What it is for

Two cases, which this document keeps apart.

- **Something found is to be kept in a project.** A tool finds a proof for an `auto`, or code for
  a `hole`, and the project is to hold it from then on. It goes to the sidecar beside the source
  (`LAW.md` rule 16, ruling 30). The next load reads it. This exists.
- **A program uses shard as material while it runs.** A compile step derives lemmas from code and
  proves them; a search tries a candidate function and checks a property of it; a generator emits
  declarations and wants them checked. Everything happens in one run, in memory. This is what the
  interface is for.

The mistake this document corrects was using the first mechanism for the second case: writing to
the sidecar so that the same run could load it back.

## 3. Four kinds of value, each with one job

| value | what it is | where it is used |
|---|---|---|
| **text** | bytes | files, and messages for people. Nowhere else. |
| **source tree** (`SExpr`) | shard as written: numbers, symbols, strings, lists | what an author or a program *states*: a declaration, a stored proof, found code. Plain data: it can be stored, and it means the same in any session that sees the same names. |
| **checked term** (`Expr`) | a term the checker accepts, everything explicit | what a program *reasons on* inside one session: goals, statements, proofs. Never stored. |
| **program** (`ETerm`, `Prog`) | what runs: types and proofs dropped | running and searching |

The three trees are forced by three different requirements — the author, the trusted checker, the
running machine — and every language of this kind has them. The toolchain converts in one
direction: source tree to checked term (the elaborator), source tree or checked term to program.

One thing converts backwards today, and proofs that are kept depend on it: the goal display. It is
lossy. §8.3 says who uses it and choice 5 what to do about it.

**Rules.**

1. No call of the interface takes or returns shard as text. The parser makes a source tree from a
   file's bytes; the printer makes bytes from a source tree for a file; messages for people are
   text. There is no fourth use.
2. No file is read or written for the caller's own material. Files read: a project's sources when
   the caller asks for them, and Lean's base library, which a session fetches from its export as
   declarations cite it. Files written: only by the calls of §4.7.
3. The caller drives. The interface never calls the caller. shard has no function values at run
   time, and none is needed: where the toolchain needs something from the caller, the call returns
   and says what it needs. The evaluator already works this way: at a call it has no code for it
   stops and returns what remains to be run, as a value.
4. A checked term, a goal and a proof state belong to the state that made them and to the states
   that follow from it. A program may keep an old state and go on from it twice; that is how a
   prover backtracks, and how a search tries a declaration and returns to before it. A term made
   on one branch is not used on another: the numbers its nodes carry were given by its own state,
   and on another branch the same number can stand for a different term. Only source trees cross.
   Nothing checks this today. K rebuilds every term it is handed, so a slip cannot get a false
   theorem accepted; it can make the elaborator answer wrongly and a good proof fail.
5. Nothing here is trusted beyond what is trusted now. K checks every declaration, rebuilding each
   term it is handed (`k/add.shard`, ingestion). A wrong term from a caller is a refusal. The
   bookkeeping that `LAW.md` §4 trusts — which axioms a file permits, what a discharged obligation
   is replaced by — is done inside the calls of §4.2 and §4.3 by the code that does it today, not
   by the program that drives them.

## 4. The interface

Signatures are in shard. "Today" names what exists in `v3/kernel/`; §6 collects the changes.

### 4.1 A session

A session is an environment and everything loaded into it: what K accepted, the programs, and the
record of what each declaration rests on. It is a value. A call takes one and gives the next.

```
(sig type Session)                                                       ; today: `Load`
(fn session_start ((root Path) (init InitPaths)) Session)                ; today: `ld_start`
(fn load_file ((s Session) (file Path) (w World)) (Prod Session World))  ; today: `load_root_file`
(fn records ((s Session)) (List Rec))                                    ; today: `ld_recs`
```

`load_file` is the build's own way of loading a file: imports followed, proofs taken from the
sidecar. A program calls it for the parts of a project it has nothing to add to.

### 4.2 Declarations in

A module is a named place for declarations: what it has imported, which names it has opened.
Today one is made only while a file is being read.

```
(sig type Module)                                                        ; today: `Fx`, built inside `load_source_module`
(fn module_open ((s Session) (name Name)) (Prod Session Module))
(fn add ((s Session) (m Module) (forms (List SExpr)) (w World)) (Prod Added World))
(type Added
  (Added Session Module (List Rec))    ; every form was read: the records they produced
  (Wants Session Module Proving))      ; stopped at a theorem or an obligation whose proof is `auto`
(fn module_close ((s Session) (m Module) (w World)) (Prod Session World))
```

A form is any top-level form of the language: `import`, `use`, `type`, `fn`, `theorem`,
`fulfills` and the rest. `add` takes the World because an import reads a file and a citation of
Lean's library fetches it.

`add` takes a list because a file's forms are not read one by one. Before any body is read the
loader registers every function and type the file declares (`pre_register`); a type may cite a
type declared below it; a function that calls one declared below it waits until that one is read
(`flush_parked`). The forms given to one `add` are read under those rules, as a file's are. A
program that adds one form at a time gives lists of one, and declares before it uses.

The answer says what happened: the records the forms produced — `ACCEPT`, `REFUSE` with its
reason and place, and the rest — as values. A program does not search the session's whole record
for them.

When `add` stops at `Wants`, the module holds the forms still to be read. The answer to `Wants`
(§4.3) reads on and returns an `Added` again. So a driving program is one loop: call, and while
the answer is `Wants`, answer it.

A module made in memory is imported by later modules under its name, as one read from a file is.

### 4.3 A theorem and its proof

When a form is a theorem whose proof is `auto`, `add` does not look for a proof. It stops and
returns the statement as a goal.

```
(sig type Proving)       ; a statement read, its proof not yet given
(fn proving_state ((p Proving)) Proof)
(fn proving_goal  ((p Proving)) Goal)
(fn proving_hints ((p Proving)) (List SExpr))    ; what the author wrote after `auto`
(fn theorem_close ((s Session) (m Module) (p Proving) (st Proof) (w World)) (Prod Added World))
(fn theorem_leave ((s Session) (m Module) (p Proving) (w World)) (Prod Added World))
```

`theorem_close` takes the proof state in which the goal has been filled, hands the term to K,
records `ACCEPT` or `REFUSE` as a load does, and reads on. `theorem_leave` records `PENDING`, as
the build does today for an `auto` with no proof, and reads on.

A program that wants to try again after a refusal goes back to the `Wants` it held: sessions,
modules and `Proving` are values, and the call did not change them.

A theorem left pending cannot be cited by what follows (today's rule; a function's termination
obligations are different, they stand as recorded assumptions). So a program proves each theorem
where it stands. One pass; no second load.

Today this is inside `read_proof` and `read_auto` (`reader.shard`): the statement is closed, a
proof is looked for in the sidecar or made by the engine, and the declaration is built, in one
function.

### 4.4 Working a goal

A proof state holds the open goals of one theorem. A goal is its hypotheses and what is to be
shown. A step takes a proof state and a goal and gives the next state and the goals left.

```
(sig type Proof)                                      ; today: `El`
(sig type Goal)                                       ; today: `Goal`
(type Opened (Opened Proof (List Expr) Expr))         ; the hypotheses as locals, the target over them
(fn goal_open ((st Proof) (g Goal)) Opened)           ; today: `tac_open`
(type Step (Stepped Proof (List Goal)) (Refused Symbol (List Int)))
(fn step ((st Proof) (g Goal) (nd Node)) Step)        ; today: `tac_step`
(fn run_script ((st Proof) (g Goal) (nodes (List Node))) Step)   ; today: `tac_block`
```

A step is a value of the type scripts are read into (`Node`): `(intro NAME…)`, `(exact TERM)`,
`(apply TERM)` and the rest, its terms source trees. `step` runs one on a goal. This exists; it
is what a script's replay calls. A prover that gives lemmas and hypotheses by name needs nothing
more: it builds the step, calls, and reads the answer. A refusal is an ordinary answer, so
"try this lemma, and if it does not fit try the next" is a loop over calls.

| step | given | goals left |
|---|---|---|
| `intro` | names | one: the target under the new hypotheses |
| `exact` | a term | none |
| `apply` | a term: a lemma, a hypothesis, an application | one for each premise unification did not settle |
| `have` | a name and a statement | two: the statement, then the old target with it as a hypothesis |
| `show` | a statement | one |
| `rw` | a proof of an equation, a direction, an occurrence | the goal rewritten, then the equation's premises |
| `cases`, `induction` | what to split | one for each constructor |
| `wf` | a local and a measure | one, with the induction hypothesis |
| `reduce`, `unfold`, `simp_only` | names, rules | one |
| `arith` | facts | none |
| `decide`, `rfl` | | none |

Eleven of the sixteen steps take a term. Where a prover holds that term checked — a part of its
goal, the result of a computation — and cannot write it as source, the step gets a second entry
that takes it checked. Today each `step_…` in `tactic.shard` elaborates its source terms and then
does the work on the checked ones; the second entry is the same function entered after the
elaboration. These are added as a consumer needs them, `exact`, `apply`, `have` and `rw` first.

```
(fn engine_prove ((st Proof) (g Goal) (hints (List SExpr))) (Option (List Node)))   ; today: `engine_prove`, on a statement and its count of hypotheses
```

The engine answers with a script because its product is a proof to be kept. The caller runs the
script with `run_script`, so what is stored is what was checked.

### 4.5 Terms

What a prover needs to make and inspect the terms it works with. All of it exists.

| need | today |
|---|---|
| a source tree read as a term at an expected type | `elab` |
| a named constant applied to arguments, each a source tree or a checked term, with implicit arguments and universe levels filled in | `op_apply` |
| the type of a term; a term's head-normal form | `el_infer`, `el_whnf` |
| do these two terms unify | `el_unify_r` |
| the statement of a constant by name | `env_find`, `ci_type` |
| build by hand, everything explicit | `w_apps`, `mk_const`, `el_pis`, `el_lams` |
| a goal as text, for a message | `goal_of` |

The second row is the one a prover uses most: it has a part of its goal in hand and wants a lemma
applied to it. Without that row it would supply every universe level and implicit argument
itself. The fifth row is what a tactic library cannot do today: it cannot look a lemma up.

A program reads a checked term by its constructors. It builds one only through these calls
(rule 4).

Not there: a checked term mentioned inside a larger source tree. A name in a source tree can
stand for a local today, not for an arbitrary term (`elab_sym`). Small to add; not proposed until
a consumer has a statement that the second row cannot build.

### 4.6 Running and searching

```
(fn program ((s Session) (f Name)) (Option EDecl))                    ; today: `prog_find` on the session's programs
(fn run ((s Session) (f Name) (args (List Val)) (fuel Int)) EvRes)    ; today: `ev` on the session's programs
(fn search ((s Session) (ask Ask)) FindRes)                           ; today: `find_in` (`v3/search/finder.shard`)
```

`program` is what a compile step reads: the function as it runs. `search` answers with source
trees: the code for a hole, or a function's form.

### 4.7 Keeping what was found

The sidecar (`v3/kernel/sidecar.shard`): a proof script for a theorem, code for a function's
holes. A program calls it when a project is to keep the result, and only then.

## 5. Three programs written against it

Sketches, to show the interface carries its consumers.

**A compile step that derives and proves.** It reads a claim from a project file, builds the
lemmas the claim needs as source trees, and proves each with its own prover, which is ordinary
shard code linked into the same binary. Nothing is written.

```
(fn drive ((r Added) (w World)) (Prod (Prod Session Module) World)
  (match r
    ((Added s m _) (Prod.mk (Prod.mk s m) w))
    ((Wants s m p)
     (match (my_prover (proving_state p) (proving_goal p))      ; `step` by `step`
       ((some st) (match (theorem_close s m p st w) ((Prod.mk r1 w1) (drive r1 w1))))
       (none      (match (theorem_leave s m p w)    ((Prod.mk r1 w1) (drive r1 w1))))))))

(fn derive ((s Session) (m Module) (lemmas (List SExpr)) (w World)) (Prod (Prod Session Module) World)
  (match (add s m lemmas w)
    ((Prod.mk r w1) (drive r w1))))
```

**`prove`.** The same loop. Where the compile step calls its prover, `prove` calls
`engine_prove`, runs the script, closes, and remembers the script. At the end it writes the
scripts to the sidecars (§4.7). `load` is the same loop again, with the sidecar's script in the
engine's place.

**Search, then use.** A program keeps session `s0`, adds a function with a hole, and calls
`search`. The answer is a source tree. It builds the filled function's form, adds it to `s0` —
the session from before the hole — and then adds a theorem about it and proves that. If the
project is to keep the code, it calls §4.7. The answer crosses from one branch to the other
because it is a source tree.

## 6. What exists, and what changes

| call | today | change |
|---|---|---|
| `session_start`, `load_file`, `records` | `ld_start`, `load_root_file`, `ld_recs` | none |
| `module_open`, `module_close` | `Fx` is made, and a module's closing records written, inside `load_source_module` | the two ends become functions of their own |
| `add` | `load_forms` reads a file's forms in order, to the end | it can stop at an `auto`, keep the forms still to read, and go on when answered; it returns the records it made |
| `theorem_close`, `theorem_leave` | one function with the search for a proof, `read_auto` | split at the statement |
| `step`, `run_script`, `goal_open` | `tac_step`, `tac_block`, `tac_open` | none |
| a step given a checked term | each `step_…` elaborates, then works | a second entry after the elaboration, for the steps a consumer needs |
| `engine_prove`, §4.5 | exist | none |
| `program`, `run` | `prog_find`, `ev` | none |
| `search` | `find_in`, code as text | code as source trees |
| keeping | `sidecar.shard`; the writers are in `prove.shard` and `finder.shard` | none needed |

Not sized: none of these has been measured. The loader's functions are a large group defined by
measures with proofs, and a split shifts the numbering of their obligations.

## 7. What goes away

| what | where | replaced by |
|---|---|---|
| the engine prints a goal and parses it to state facts about `Int.natAbs` | `engine.shard` `abs_facts` | choice 3 |
| the search returns code as text and its own writer parses it | `finder.shard` `Got`, `owner_pairs`; `task.shard` `show_fn`, `show_filling` as results | source trees |
| a tactic library is handed the printed goal and answers text | `reader.shard` `run_tactic`; `tactic.shard` `goal_sx`; `ev.shard` `val_of_text` for this use | choice 2 |
| the reader chooses where a proof comes from, by a mode | `reader.shard` `Producers`, the modes `off`, `solve`, `measure`; its imports of the engine and the evaluator | choice 1 |

The goal display (`tc_show`) stays, for messages.

## 8. Consequences

### 8.1 Whose report is believed

Today one program reports what was accepted: `load`. A project's tactic library runs inside it,
under the interpreter, and can do one thing: hand back steps, which the toolchain's own code
replays. `LAW.md` §4 trusts "the loader's bookkeeping above K" and does not trust the automation.

A program that links the toolchain is in a different position. K still checks every declaration
inside it, and the bookkeeping is still done inside the interface's calls (rule 5). But the
program prints its own report. Its "accepted" is its own word.

So:

- The toolchain's own programs — `load`, `prove`, and a compile driver built in this tree —
  report for the toolchain. Each new one adds its driving loop and its printing to what `LAW.md`
  §4 asks a reader to believe.
- Any other program's results count once they are kept and the stock `load` replays them.
- The compile system's derived proofs are ruled a build product: made at each build, not kept.
  The program that makes them is then the only one that reports on them, so it has to be one of
  the toolchain's programs.

### 8.2 A project with provers of its own is built by a program of its own

Today a project names a tactic function in its source and the stock `prove` runs it. If tactic
libraries become linked provers (choice 2), the project first builds a program that holds the
toolchain and its prover, then runs that program on its sources. `find` is such a program: it
builds in about 20 seconds when the toolchain's files are read without being checked again, and
a checked load of what it imports takes about 4 minutes. The stock `load` alone reports that
project's `auto` theorems pending, unless the proofs were kept.

This is the question set aside at the opening of the compile work — "how gcc and cargo get their
equivalents" (§12) — arriving from another side: under this interface a project's build is a
program. This document does not answer it.

### 8.3 A proof that is kept, and names a term from its goal

A stored proof is source. Of the three tactic libraries in the tree, the x86 model's
(`v3/models/x86/derive.shard`) writes terms from its goal into the steps it returns: the goal's
start state into `(exact (reaches_refl …))` and into a `have`. Its nine proofs are kept in a
sidecar. It can do this because it is handed the goal already printed. The example's library
writes only the names of the goal's hypotheses, and the pin's writes nothing. The engine's
`abs_facts` writes terms too, by printing a goal itself.

So today's goal display is serving as a function from checked term to source. It loses universe
levels, shows implicit arguments as if they were written, and gives generated hypotheses names
that cannot be written.

A prover on checked terms whose proofs are to be kept has three ways:

- It writes steps that name no term and lets unification find them. Not always possible: a `have`
  states its fact.
- Its proofs are not kept. They are made again at each build, as ruled for the compile system.
- A function from checked term to source tree, checked where it is used: the result is read back
  in memory and compared with the term, and a difference is a refusal when the proof is written,
  never a stored proof that fails at a later load.

This is not the cause of any file round trip. It is narrower: where a kept proof must name a
term, the term has to exist as source. Choice 5.

### 8.4 Compute

Every program on this interface holds the toolchain, and its test runs on both engines. The
suite's run on the Rust evaluator took 169, 174 and twice more than 180 of its 180 minutes in the
last four pipelines that ran it. What a new test costs there is to be settled with that limit.

## 9. Limits, and what is not here

- **A declaration given as checked terms.** `add` takes source trees. A program that computes a
  statement as a checked term and wants to declare it has no call for that. The cheap answer is a
  second way into §4.3 that takes the statement as a term; a K declaration is what the reader
  builds anyway. Not proposed until a consumer has that need.
- **A lemma added while a theorem is open.** The open proof state was made before the lemma and
  does not know it. The program goes back to the session it held before the theorem, adds the
  lemma, and adds the theorem again; or it states the lemma inside the proof with `have`.
- **A script with gaps.** An author's script that leaves goals open is recorded pending today.
  Returning its open goals as `Wants` does would let an author write the outline and a program
  the rest. Not proposed.
- **A theorem proved later.** A program proves in order (§4.3). Letting a statement stand as a
  recorded assumption and be discharged afterwards, as a function's obligations are, would let a
  program prove in any order. Not proposed; it changes what "pending" means for theorems.
- **Where the files stand.** No file moves under this document. The loader is 6,086 lines in one
  file; how it is divided is a separate decision.
- **A library of forms.** A program builds a declaration from lists and symbols by hand, and eight
  files of the toolchain and the search each recognise a `fn` form by its head symbol and take it
  apart themselves. Shared builders and readers for the forms would serve both. Not in this
  interface.

## 10. Choices for the owner

**1. Do `load` and `prove` become clients of the interface?**

- *No, the calls are added beside the loader.* The loader keeps choosing where a proof comes from
  by its mode. Smallest change. Two paths do the same thing, and the reader goes on calling the
  engine and the evaluator.
- *Yes, after the first outside consumer runs on the calls.* `load` and `prove` each become the
  loop of §5. The mode and `Producers` are deleted. `Added` gains a third answer, "this form
  imports a file not yet loaded", answered like `Wants`, so that a driver follows imports its own
  way. This reshapes the loader's main recursion; not sized.

Lean: yes, in that order. Until then the interface has one path for programs and another for the
toolchain's own commands, which is the condition this document exists to end.

**2. What replaces the text interface of tactic libraries?**

Today `(auto (tactic M.FN))` names a function of the loaded program; `prove` runs it in the
evaluator with the goal as text.

- *Keep it, and hand it source trees instead of bytes.* Small. The library still cannot ask the
  environment for anything, and still reads goals as displayed.
- *Linked provers only.* A tactic library becomes ordinary code linked into the program that
  drives, working on goals by the calls of §4.4. The three costs of §8 fall on it: its report is
  its own, the project builds a program, and its kept proofs need their terms as source. The
  libraries are rewritten, and each needs a program to be linked into: in `main` the x86 model's,
  an example and a pin; on `compiler` the compile step's.
- *Linked provers, and the same calls offered to an interpreted library.* The evaluator already
  stops at a call it has no code for and returns what remains to be run (`HExt`). `load --run`
  answers such stops with file and console calls (`run_loop`); the tactic runner refuses them
  ("the tactic performed an effect"). A second loop would answer them with this interface's
  calls, terms and goals passed as numbers that stand for them. A tactic library then stays a
  function of the project, run by the stock `prove`: no text, no program of the project's own,
  and the toolchain's report. Costs: one handler for each call offered; the library sees a term
  through calls, not by matching on it; the interpreter's speed; and the third cost of §8 stays.
  Not sized.

Lean: linked first, for the compile step. It is toolchain code and its driver is one of the
toolchain's programs, so the first two costs of §8 do not fall on it, and its proofs are not
kept, so the third does not either. Choose between the second and third options when the x86
model's library is moved, because it is the first whose proofs are kept. Until then its text
interface stands. The third option binds the calls of §4, so it loses nothing by waiting for them.

**3. One new proof step.**

The engine closes some comparisons by first stating facts about `Int.natAbs` terms it finds in
the goal. It writes each fact into the script as a `have`, as source, which is why it prints the
goal. Options:

- *A step that finds and adds those facts itself when replayed.* One new step in the language.
  The script names no term.
- *Keep the `have` lines.* Then a checked term must be written as source: choice 5.

Lean: the new step. It settles the engine's case only, and it keeps spelled-out terms out of
stored scripts, which is worth having whatever choice 5 says.

**4. Is the interface enforced, or stated?**

- *Stated here only.* Callers are trusted to keep to the listed calls.
- *A view file, as K has.* The loader refuses a caller that reaches past it. The facility files
  must then stand in one directory, which is a move.

It also decides what §8.1 can say. With a view, "this program reaches the toolchain only through
the interface" is something the loader checks. Without one it is a promise.

Lean: stated now; a view when the files move.

**5. How does a kept proof name a term taken from its goal? (§8.3)**

- *It does not.* Provers whose proofs are kept write steps that name no term, or their proofs
  become a build product.
- *The goal display, as today.* It stays lossy, and a proof that reads back differently is found
  at the next load.
- *A function from checked term to source tree, with the read-back check.* Not sized.

Lean: nothing now; no step of §11 before the last needs it. It arrives with the first prover on
checked terms whose proofs are kept, which is the x86 model's library when it moves. Then, the
third.

## 11. Order of work

Each step lands with the text hop it replaces deleted, and with its gate.

1. The calls that exist, called from outside the toolchain: `step`, `run_script`, `goal_open`,
   §4.5. The second entries for `exact`, `apply`, `have` and `rw`. Choice 3. Gate: the proof tests
   and the engine's measure (193 of 210) unchanged.
2. `module_open`, `add`, `Wants`, `theorem_close` (§4.2, §4.3). Gate: the loader pins unchanged; a
   new test program that builds and proves a module in memory.
3. The search answers with source trees. Gate: `find_test`.
4. The compile step moves onto 1 and 2 (the `compiler` branch).
5. Choices 1, 2 and 5, as ruled.

## 12. The owner's words

Ruling 31, with its words, is recorded in `LAW.md` on the `compiler` branch and arrives here with
the next merge. Given in the main session on 2026-11-27, after the agent had advised the compile
session to write proofs to the sidecar and load again:

> Emitting code to a sidecar file so it can be re-ingested in the same session sounds like an
> awful hack that means we did several things wrong. To be clear: the whole point of meta/ is for
> programs that need to reason about, interpret, manipulate, check, and emit shard as runtime
> material. This calls back to the concept of using shard as a universal IR, and the fact that a
> program that is manipulating shard is running on or written in shard is irrelevant.

> if a project is being worked on, and something wants to search for and persist a chunk of shard
> according to some spec, and embed it in that project source, then the sidecar is a reasonable
> place for it. If that same project then wants to consider shard code as a runtime facility, then
> it will probably want to import the kernel modules as a library and do it there. In that case, it
> should be completely reasonable for it to manipulate everything in AST, search, check, and eval
> shard programs as needed without ever needing a round trip through the filesystem.

And on the agent's claim that the two trees were the cause:

> The split is understandable as part of the core design. The re-serialize and re-parse is not
> understandable, and any rework here should prioritize cleaning that up. Those ASTs do different
> things and should be used differently -- your earlier assertion that they are the root cause of
> the file round trip is what I am now most suspicious of.

At the opening of the compile work, 2026-11-20:

> Prioritizing flexible components to build into the new meta/ library is one point, as well as
> coming up with a common answer to how gcc and cargo get their equivalents in our new ecosystem.
