# Meta: acting on shard from a shard program

**Status: proposed 2026-11-27. Nothing in this file is built.** It states an interface before any
code, as ruling 31 asks. Names of calls are placeholders. When the interface is built this file
becomes its reference and this paragraph goes. The owner's words it rests on are in §11.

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

1. Each proof step is split into "read the step's source arguments" and "do the step on checked
   terms". The second half becomes callable. Scripts run through the same code as before.
2. Reading a theorem is split at its statement: the statement can be returned as a goal, and the
   proof taken back as a term.
3. One form can be added to a module that exists only in memory.
4. The search answers with source trees.
5. Four places that pass text between two parts of one run are deleted (§7).

Four choices are the owner's (§9): whether `load` and `prove` themselves become clients of the
interface; whether tactic libraries run under the interpreter are retired; one new proof step; and
whether the interface is enforced by a view or stated in this document only.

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
| **checked term** (`Expr`) | a term the checker accepts, everything explicit | what a program *reasons on* inside one session: goals, statements, proofs. Never stored. Never printed to be read back. |
| **program** (`ETerm`, `Prog`) | what runs: types and proofs dropped | running and searching |

The three trees are forced by three different requirements — the author, the trusted checker, the
running machine — and every language of this kind has them. They are converted in one direction
by the toolchain: source tree to checked term (the elaborator), source tree or checked term to
program. Nothing in this interface converts backwards. §8 says when that would be needed.

**Rules.**

1. No call of the interface takes or returns shard as text. The parser makes a source tree from a
   file's bytes; the printer makes bytes from a source tree for a file; messages for people are
   text. There is no fourth use.
2. No file is read or written for the caller's own material. Files read: a project's sources when
   the caller asks for them, and Lean's base library, which a session fetches from its export as
   declarations cite it. Files written: only by the calls of §4.7.
3. The caller drives. The interface never calls the caller. shard has no function values at run
   time, and none is needed: where the toolchain needs something from the caller, the call returns
   and says what it needs.
4. A checked term, a goal and a proof state belong to the session that made them. A source tree
   belongs to no session.
5. Nothing here is trusted. K checks every declaration, rebuilding each term it is handed
   (`k/add.shard`, ingestion). A wrong term from a caller is a refusal.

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

A program may keep an older session and continue from it — try a declaration, look at the
outcome, go on from before it. By rule 4 it carries only source trees across.

### 4.2 Declarations in

A module is a named place for declarations: what it has imported, which names it has opened.
Today one is made only while a file is being read.

```
(sig type Module)                                                        ; today: `Fx`, built inside `load_source_module`
(fn module_open ((s Session) (name Name)) (Prod Session Module))
(fn add ((s Session) (m Module) (form SExpr) (w World)) (Prod Added World))
(type Added
  (Added Session Module)             ; read: the session's records say what K made of it
  (Wants Session Module Proving))    ; a theorem or an obligation whose proof is `auto`
(fn module_close ((s Session) (m Module)) Session)
```

`form` is any top-level form of the language: `import`, `use`, `type`, `fn`, `theorem`,
`fulfills` and the rest. It is the same code that reads a file's forms (today `load_decl`).
`add` takes the World because an import reads a file and a citation of Lean's library fetches it.

A module made in memory is imported by later modules under its name, as one read from a file is.

### 4.3 A theorem and its proof

When the form is a theorem whose proof is `auto`, `add` does not look for a proof. It returns the
statement as a goal.

```
(sig type Proving)       ; a statement read, its proof not yet given
(fn proving_state ((p Proving)) Proof)
(fn proving_goal  ((p Proving)) Goal)
(fn proving_hints ((p Proving)) (List SExpr))    ; what the author wrote after `auto`
(fn theorem_close ((s Session) (m Module) (p Proving) (st Proof)) Session)
(fn theorem_leave ((s Session) (m Module) (p Proving)) Session)
```

`theorem_close` takes the proof state in which the goal has been filled, hands the term to K, and
records `ACCEPT` or `REFUSE` as a load does. `theorem_leave` records `PENDING`, as the build does
today for an `auto` with no proof.

A theorem left pending cannot be cited by what follows (today's rule; a function's termination
obligations are different, they stand as recorded assumptions). So a program proves each theorem
where it stands, before adding the next declaration. One pass; no second load.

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
```

| call | given | goals left |
|---|---|---|
| `intro` | names | one: the target under the new hypotheses |
| `exact` | a term | none |
| `apply` | a term: a lemma, a hypothesis, an application | one for each premise unification did not settle |
| `have` | a name and a statement | two: the statement, then the old target with it as a hypothesis |
| `show` | a statement | one |
| `rewrite` | a proof of an equation, a direction, an occurrence | the goal rewritten, then the equation's premises |
| `cases`, `induction` | a hypothesis | one for each constructor |
| `by_measure` | hypotheses and a measure | one, with the induction hypothesis |
| `reduce`, `unfold`, `simp_only` | names, rules | one |
| `arith` | facts | none |
| `decide`, `rfl` | | none |
| `run_script` | steps as source trees | what the script leaves |

Every term given is a checked term. `run_script` is the existing script runner (`tac_block`): a
program that has a proof as source, from a sidecar or from the engine, runs it on a goal.

Today each of these is a function `step_…` in `tactic.shard` that takes its terms as source,
elaborates them, and then does the work on the checked terms. The split is after the elaboration.

```
(fn engine_prove ((st Proof) (g Goal) (hints (List SExpr))) (Option (List SExpr)))   ; today: `engine_prove`
```

The engine answers with a script, as source trees, because its product is a proof to be stored.
The caller runs it with `run_script`.

### 4.5 Terms

What a prover needs to make and inspect the terms it gives the steps. All of it exists.

| need | today |
|---|---|
| a source tree read as a term at an expected type | `elab` |
| the type of a term; a term's head-normal form | `el_infer`, `el_whnf` |
| do these two terms unify | `el_unify_r` |
| the statement of a constant by name | `env_find`, `ci_type` |
| build an application, a constant, a binder | `w_apps`, `mk_const`, `el_pis`, `el_lams` |
| a goal as text, for a message | `goal_of` |

The fourth row is what a tactic library cannot do today: it cannot look a lemma up.

### 4.6 Running and searching

```
(fn run ((s Session) (f Name) (args (List Val)) (fuel Int)) EvRes)    ; today: `ev` on the session's programs
(fn search ((s Session) (ask Ask)) FindRes)                           ; today: `find_in` (`v3/search/finder.shard`)
```

`search` answers with source trees: the code for a hole, or a function's form.

### 4.7 Keeping what was found

The sidecar (`v3/kernel/sidecar.shard`): a proof script for a theorem, code for a function's
holes. A program calls it when a project is to keep the result, and only then.

## 5. Three programs written against it

Sketches, to show the interface carries its consumers. `…` stands for the plain recursion over a
list.

**A compile step that derives and proves.** It reads a claim from a project file, builds the
lemmas the claim needs as source trees, and proves each with its own prover, which is ordinary
shard code linked into the same binary. Nothing is written.

```
(fn derive ((s Session) (m Module) (lemma SExpr) (w World)) (Prod Session World)
  (match (add s m lemma w)
    ((Prod.mk (Added s1 _) w1) (Prod.mk s1 w1))
    ((Prod.mk (Wants s1 m1 p) w1)
     (match (my_prover (proving_state p) (proving_goal p))      ; intro, apply, rewrite … by call
       ((some st) (Prod.mk (theorem_close s1 m1 p st) w1))
       (none (Prod.mk (theorem_leave s1 m1 p) w1))))))
```

**`prove`.** The same loop. Where the compile step calls its prover, `prove` calls
`engine_prove`, runs the script, closes, and remembers the script. At the end it writes the
scripts to the sidecars (§4.7).

**Search, then use.** A program keeps session `s0`, adds a function with a hole, and calls
`search`. The answer is a source tree. It builds the filled function's form, adds it to `s0` —
the session from before the hole — and then adds a theorem about it and proves that. If the
project is to keep the code, it calls §4.7. The answer crosses from one session to the other
because it is a source tree.

## 6. What exists, and what changes

| call | today | change |
|---|---|---|
| `session_start`, `load_file`, `records` | `ld_start`, `load_root_file`, `ld_recs` | none |
| `module_open`, `module_close` | `Fx` is made, and a module's closing records written, inside `load_source_module` | the two ends become functions of their own |
| `add` | `load_decl` adds one form, given an `Fx` | returns `Wants` for an `auto` |
| `theorem_close`, `theorem_leave` | one function with the search for a proof, `read_auto` | split at the statement |
| the steps of §4.4 | `step_…`, terms as source | split after elaboration |
| `run_script`, `engine_prove`, §4.5 | exist | none |
| `run` | `ev` | none |
| `search` | `find_in`, code as text | code as source trees |
| keeping | `sidecar.shard`; the writers are in `prove.shard` and `finder.shard` | none needed |

Not sized: none of these has been measured. The loader's functions are a large group defined by
measures with proofs, and a split shifts the numbering of their obligations.

## 7. What goes away

| what | where | replaced by |
|---|---|---|
| the engine prints a goal and parses it to state facts about `Int.natAbs` | `engine.shard` `abs_facts` | choice 3 of §9 |
| the search returns code as text and its own writer parses it | `finder.shard` `Got`, `owner_pairs`; `task.shard` `show_fn`, `show_filling` as results | source trees |
| a tactic library is handed the printed goal and answers text | `reader.shard` `run_tactic`; `tactic.shard` `goal_sx`; `ev.shard` `val_of_text` for this use | choice 2 of §9 |
| the reader chooses where a proof comes from, by a mode | `reader.shard` `Producers`, the modes `off`, `solve`, `measure`; its imports of the engine and the evaluator | choice 1 of §9 |

The goal display (`tc_show`) stays, for messages. Nothing reads it back.

## 8. Limits, and what is not here

- **A declaration given as checked terms.** `add` takes source trees. A program that computes a
  statement as a checked term and wants to declare it has no call for that. The cheap answer is a
  second way into §4.3 that takes the statement as a term; a K declaration is what the reader
  builds anyway. Not proposed until a consumer has that need.
- **A checked term written back as source.** Needed in one case: a proof that was found, that
  states something of its own, and that must be stored as a script. Nothing has that need once
  choice 3 is taken. Not proposed.
- **A theorem proved later.** A program proves in order (§4.3). Letting a statement stand as a
  recorded assumption and be discharged afterwards, as a function's obligations are, would let a
  program prove in any order. Not proposed; it changes what "pending" means for theorems.
- **Speed of iteration.** A program that uses the interface is a compiled binary with the
  toolchain in it, as `find` and `prove` are.
- **Where the files stand.** No file moves under this document. The loader is 6,086 lines in one
  file; how it is divided is a separate decision.
- **A library of forms.** A program builds a declaration from lists and symbols by hand, and eight
  files of the toolchain and the search each recognise a `fn` form by its head symbol and take it
  apart themselves. Shared builders and readers for the forms would serve both. Not in this
  interface.

## 9. Choices for the owner

**1. Do `load` and `prove` become clients of the interface?**

- *No, the calls are added beside the loader.* The loader keeps choosing where a proof comes from
  by its mode. Smallest change. Two paths do the same thing, and the reader goes on calling the
  engine and the evaluator.
- *Yes, after the first outside consumer runs on the calls.* `load` and `prove` each become a
  short loop over `add`, as in §5. The mode and `Producers` are deleted. `add` gains a third
  answer, "this form imports a file not yet loaded", so that a driver follows imports its own way.
  This reshapes the loader's main recursion; not sized.

Lean: yes, in that order. Until then the interface has one path for programs and another for the
toolchain's own commands, which is the condition this document exists to end.

**2. Are tactic libraries run under the interpreter retired?**

Today `(auto (tactic M.FN))` names a function of the loaded program; `prove` runs it in the
evaluator with the goal as text.

- *Keep the mechanism, hand it source trees.* Small. The library still cannot ask the environment
  for anything, and still reads goals as displayed.
- *Retire it.* A tactic library is ordinary code linked into the program that drives, working on
  goals by the calls of §4.4. The libraries are rewritten: in `main` the x86 model's
  (`v3/models/x86/derive.shard`), an example and a pin; on `compiler` the compile step's. A
  project with its own tactics builds its own prover.

Lean: retire, once the two are moved. The interpreter was the toolchain's only way to call code
it was not built with; under rule 3 it no longer needs one.

**3. One new proof step.**

The engine closes some comparisons by first stating facts about `Int.natAbs` terms it finds in
the goal. It writes each fact into the script as a `have`, as source, which is why it prints the
goal. Options:

- *A step that finds and adds those facts itself when replayed.* One new step in the language.
  The script names no term.
- *Keep the `have` lines.* Then a checked term must be written as source, the second limit of §8.

Lean: the new step.

**4. Is the interface enforced, or stated?**

- *Stated here only.* Callers are trusted to keep to the listed calls.
- *A view file, as K has.* The loader refuses a caller that reaches past it. The facility files
  must then stand in one directory, which is a move.

Lean: stated now; a view when the files move.

## 10. Order of work

Each step lands with the text hop it replaces deleted, and with its gate.

1. Proof steps by call (§4.4), and choice 3. Gate: the proof tests and the engine's measure
   (193 of 210) unchanged.
2. `module_open`, `add`, `Wants`, `theorem_close` (§4.2, §4.3). Gate: the loader pins unchanged; a
   new test program that builds and proves a module in memory.
3. The search answers with source trees. Gate: `find_test`.
4. The compile step moves onto 1 and 2 (the `compiler` branch).
5. Choices 1 and 2, as ruled.

## 11. The owner's words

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
