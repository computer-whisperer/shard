# Meta: acting on shard from a shard program

**Status: proposed 2026-11-27, being built in the order of §11.** Made: the facilities stand in
`v3/meta/` behind a view (§10 choice 4), and the view offers the first calls — a session, a proof
state, goals, steps, terms (§4.1, §4.4, §4.5) — which a program outside the directory uses
(`v3/examples/prover/`); a source tree is written to text with its check (`source_text`, §4.7),
the sidecar is written through it, and a checked term is written as source with its check
(`term_source`); `arith` knows what an absolute value brings, and the engine's print and parse
for it are gone (§10 choice 3). That is §11's step 2, whole. Step 3 is built too: a program
makes a module in memory, hands it declarations as source trees, is asked for the proof of each
`auto` and answers with a proof state (§4.2, §4.3; `v3/examples/prover/module_test.shard`); the
records of a load are public data (`v3/ast/records.shard`). And step 4: what a search finds is
a source tree, written from the program's term and read back as it (`v3/meta/code.shard`,
§4.7). Ahead of step 7, a goal and a term are shown to a person by calls that always answer
(`goal_show`, `term_show`, §4.7). Step 6 is built: the loader reads a module flat — the
reading stops at an import as it stops at a question, and a loop outside it has the import
loaded and resumes it (`loader.shard` `mod_follow`) —, and a file and a module in memory are
read by one chain of stages, and the implementation's check of a directory is run the same
way; in a build a file's `auto` is a question as well, and those loops answer it from the
sidecar; `load` and `prove` are programs on the view (`v3/tools/`). Of the search the view has
a search of a goal's values whose told functions the program answers, and one of a goal
whose first arguments the program gives (§4.6). Not built: a
search's answer with code through the view (§4.6), the other writers of §4.7, the toolchain's
messages in one notation and the tactic libraries as linked provers (§11 steps 7 and 8). Where a call is built, this file gives it as the code states it
(`v3/meta/mod.req.shard`, `v3/ast/`); the names of the others are placeholders. The owner's
words it rests on are in §12.

## 1. In one page

A shard program that treats shard as material — builds declarations, proves things about them,
runs them, searches for them — imports the toolchain as a library and calls it. It holds the
toolchain's own values. Nothing it does passes through text or through a file, unless the thing is
to be kept.

When this was proposed that was not possible. Each facility of the toolchain could be reached
only through the format its command reads or prints, and the toolchain always held control:

| facility | its only door then | now |
|---|---|---|
| the loader | a file path, or a file's bytes: a program could not hand it declarations it built | a program hands a module in memory its declarations as source trees (§4.2) |
| proofs for a load | a sidecar entry, or a tactic library run under the interpreter: a program's own prover could not be called | a program is asked for the proof of each `auto` in a reading it holds — a module it builds, a file it opens — and answers with a proof state or a script (§4.3). `prove` is such a program, and `load` one that leaves every answer to the sidecar (`load_file`) |
| a tactic library | bytes in, bytes out, through the command-line argument codec: it reads goals as printed and cannot ask the environment anything | the same (§11 step 8) |
| proof steps | a script whose terms are source: a caller that holds a checked term printed it to use it | four steps take a checked term (§4.4) |
| the search | printed answers, which its own caller parses again | its answers are values: a source tree for code, read back as the program that was replayed (§4.6, §4.7). A program outside the toolchain drives one whose goal calls functions that program answers (§4.6, "A search with a judge the program holds") |

The interface is seven groups of calls on values (§4): a session, declarations in, a theorem
and its proof, working a goal, terms, running and searching, writing back. An eighth, keeping
what was found, is the sidecar and stays apart: it is for persistence and nothing else.

What it changes in the existing toolchain:

1. Reading a theorem is split at its statement: the statement is returned as a goal, and the
   proof taken back as a term. Done.
2. A list of forms is added to a module that exists only in memory. Done.
3. The proof steps that take a term get a second entry that takes it checked. The steps
   themselves already ran one at a time on a goal and are called as they are. Done for four.
4. The search answers with source trees. Done.
5. Every tree is written back by one set of functions: to a source tree, and a source tree to
   text. Seven printers did it, each to bytes and each with losses of its own (§4.7). Done for
   a source tree to text, a checked term to a source tree, and what a search finds — a
   program's term — to a source tree.
6. Four places that pass text between two parts of one run are deleted (§7). Two are.

Three consequences reach past the code (§8): whose report of "accepted" is believed; a project
with provers of its own is built by a program of its own; and a proof that is kept and names a
term from its goal needs that term as source.

The owner has ruled all five choices (§10).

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
| **text** | the library's `String`; bytes where it is a file's content or a program's argument | files, and messages for people. Nowhere else. |
| **source tree** (`SExpr`) | shard as written: numbers, symbols, strings, lists | what an author or a program *states*: a declaration, a stored proof, found code. Plain data: it can be stored, and it means the same in any session that sees the same names. |
| **checked term** (`Expr`) | a term the checker accepts, everything explicit | what a program *reasons on* inside one session: goals, statements, proofs. Never stored. |
| **program** (`ETerm`, `Prog`) | what runs: types and proofs dropped | running and searching |

The three trees are forced by three different requirements — the author, the trusted checker, the
running machine — and every language of this kind has them. The toolchain converts in one
direction: source tree to checked term (the elaborator), source tree or checked term to program.

Each tree is also written back, for three uses: a message for a person, an answer handed on as a
value, and something to be kept. A tree is written to a source tree, and one function writes a
source tree to text (§4.7). Today seven printers do this, each losing
something different, and proofs that are kept depend on one of them (§8.3).

**Rules.**

1. No call of the interface takes or returns shard as text, but two: the parser, which makes
   source trees from bytes, and the writer, which makes bytes from a source tree (§4.7). Text
   meets the trees at that pair and nowhere else. It is for files and for people.
2. No file is read or written for the caller's own material. Files read: a project's sources when
   the caller asks for them, and Lean's base library, which a session fetches from its export as
   declarations cite it. Files written: only by the calls of §4.8.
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

Signatures are in shard. "Today" names what exists, in `v3/meta/` unless it is K's; §6 collects
the changes.

### 4.1 A session

A session is an environment and everything loaded into it: what K accepted, the programs, and the
record of what each declaration rests on. It is a value. A call takes one and gives the next.

```
(sig type Session)                                                                           ; over `Load`
(sig fn session_start ((root String) (export String) (index String)) Session)                ; `ld_start`
(sig fn load_file ((s Session) (file String) (w World)) (Prod Session World))                ; `load_root_file`
(sig fn failures ((s Session)) Int)                                                          ; refusals and errors among the records
(sig fn records ((s Session)) (List Rec))                                                    ; `ld_recs`
(sig fn record_line ((r Rec)) String)                                                        ; `show_rec`
(sig fn counts_line ((s Session)) String)
(sig fn session_root ((s Session)) String)
(sig fn session_citing ((s Session) (names (List Name))) Session)                            ; `Load.kit`
(sig fn engine_kit () (List Name))
(sig fn session_stating ((s Session)) Session)                                               ; the load's mode `stated`
(sig fn roots_agree ((before Session) (after Session)) Session)                              ; `forks_agree`
(sig fn session_budget ((s Session) (n Int)) Session)                                        ; the instances of one template
(sig fn session_states ((s Session)) Session)                                                ; the state's check
(sig fn session_both ((s Session)) Session)                                                  ; both readings compared
(sig fn session_unchecked ((s Session)) Session)                                             ; every fn a program alone
(sig fn session_init_whole ((s Session)) Session)                                            ; every proof of Init checked in the session, the replay's record or none
(sig fn session_std_root ((s Session) (dir String)) Session)                                 ; the library — every path that begins `std/` — read under `dir`, for a root that holds none
(sig fn init_stated ((s Session)) Int)                                                       ; the theorems of Init the session holds by statement under that record
(sig fn init_record ((s Session)) String)                                                    ; the record's path; empty where none stands
(sig fn session_kept ((s Session) (dir String)) Session)                                     ; checks kept under `dir` and used again (`LANGUAGE.md` "A kept check")
(sig fn session_proved ((s Session) (dir String)) Session)                                   ; records of files' checks under `dir`: a file's proofs taken as checked (`LANGUAGE.md`)
(sig fn proved_stated ((s Session)) Int)                                                     ; the theorems of its files the session holds by statement under those records
(sig fn proved_files ((s Session)) Int)                                                      ; the files it read by their records
(sig fn session_linked ((s Session)) Session)                                                ; `link_load`
```

Built. `load_file` is the build's own way of loading a file: imports followed, proofs taken from
the sidecar. A program calls it for the parts of a project it has nothing to add to. The
records of everything a session read are `records`, oldest first, and `record_line` is the line
a driver prints for one; the records of what a program itself reads are also the answer of the
call that read it (§4.2).

`session_citing` names lemmas of Lean's library that every list of forms read from then on
fetches besides what the forms name: what a prover's proofs cite and no file writes. `prove`
gives the engine's (`engine_kit`). `session_stating` is the measure's session: a written proof
that read is shown to the program as an `auto` is asked of it (§4.3). `roots_agree` is called
by a program that reads a root itself, when the root is read: where an implementation's check
and the session each read one file, the two readings are compared.

The calls from `session_budget` on are the flags of the loader's command and its link, each
one field of the load set or one function called (`LANGUAGE.md`, "What the loader prints", says
what each records). `load` is their caller. `session_proved` acts in a plain session that
checks and in no other: one that also keeps checks, reads programs alone or both ways, checks
the state, cites a prover's lemmas or shows statements takes no theorem by a record and writes
no record; and `session_linked` on a session that took one is an error of the load
(`link_proved`), since a `LINK` record is K's check, in that session, of everything under a
view's parameter (`LAW.md` §6, 40 and 60).

A session fetches from Lean's library what the forms it reads name. There is no call that
fetches by name: a program that applies a lemma of the library names it among the forms it adds
— in a theorem, or after `auto` — or loads a file that names it
(`v3/examples/prover/facts.shard`).

### 4.2 Declarations in

A module is a named place for declarations: what it has imported, which names it has opened.
A file's module is made while the file is read. A program makes one in memory, or opens a file
and holds its reading.

```
(sig type Module)                                                        ; a reading the program holds
(sig type Proving)                                                       ; §4.3
(sig fn module_open ((s Session) (name Name) (w World)) (Prod (Tried (Prod Session Module)) World))
(sig fn add ((s Session) (m Module) (forms (List SExpr)) (w World))
  (Prod (Added Session Module Proving) World))
(type (Added S M P)                    ; ast/records.shard
  (Added S M (List Rec))               ; read to the end: the records made
  (Wants S M P)                        ; stopped at a theorem or an obligation whose proof is `auto`
  (Needs S M String Name))             ; stopped at an import: the path of what it names, the module's name
(sig fn module_close ((s Session) (m Module)) (Tried Session))
(sig fn file_open ((s Session) (file String) (w World)) (Prod (Added Session Module Proving) World))
(sig fn check_open ((s Session) (dir String) (w World)) (Prod (Added Session Module Proving) World))
(sig fn need_open ((s Session) (m Module) (w World)) (Prod (Added Session Module Proving) World))
(sig fn need_met  ((s Session) (m Module) (w World)) (Prod (Added Session Module Proving) World))
(sig fn need_load ((s Session) (m Module) (w World)) (Prod (Added Session Module Proving) World))
```

Built (`v3/meta/loader.shard` `mod_open`, `mod_add`, `mod_answer`, `mod_close`, `needed_open`,
`mod_met`, `ck_open`, `ck_run`; the view's calls in `api.shard`).

A reading a program holds is one of three: a module it made in memory, a file it opened, the
check of a directory's implementation. Each call that reads on answers where the reading then
stands, and there are three places: its end, a question, a need.

A form is any top-level form of the language: `import`, `use`, `type`, `fn`, `theorem`,
`fulfills` and the rest. `add` takes the World because an import reads a file and a citation of
Lean's library fetches it.

`add` takes a list because a file's forms are not read one by one. Before any body is read the
loader registers every function and type the file declares (`pre_register`); a type may cite a
type declared below it; a function that calls one declared below it waits until that one is read
(`flush_parked`). The forms given to one `add` are read by the loader's own stages in a file's
order, so they are read under those rules: within one `add` a function may call one declared
below it, across two it may not. A program that adds one form at a time gives lists of one, and
declares before it uses.

The answer says what happened: the records the forms produced — `ACCEPT`, `REFUSE` with its
reason and place, and the rest — as values of the type the loader keeps and the drivers print
(`Rec`, `v3/ast/records.shard`). A program does not search the session's whole record for them:
an `add` answers with the records made since it began, the answers to its questions included.

When a reading stops, the module holds the forms still to be read. The answer to the stop reads
on and returns an `Added` again. So a driving program is one loop: call, and while the answer
is a stop, pass it.

**A need.** The reading is flat: no reading starts another. Where a form imports a module the
reading stops and says what the import names — the path a program opens it by, and the
module's name — whether or not the session holds that module already. The program passes the
need in one of two ways. `need_load` is the build's: the module is loaded with everything it
imports, each `auto` answered from its file's sidecar, and the stopped reading goes on; a
program with nothing of its own to do there writes that one line. Or it calls `need_open`,
which opens the module as `file_open` opens one, reads that to its end by its own loop — its
questions are then the program's to answer —, and calls `need_met` with the session that
reading left: the stopped reading goes on. Where the session then does not hold the module,
the import fails as it does in a build. `need_open` answers `Added` with nothing to read where
the session holds the module already. The base, which every file sees and which asks nothing,
is loaded without a need.

**A file opened.** `file_open` reads a file of the project as a module the program holds: the
module bears the name an import of the file gives it, its forms are read by the stages a
build reads them by, and it joins the session where its last form is read — it is not closed
by the program. A directory is opened as its view. The file's sidecar is read with it and
answers nothing by itself: an `auto` is a question, and the program may answer it as a build
would (`theorem_sided`, §4.3).

**A directory's check.** `check_open` begins the check of a directory's implementation against
its view, a reading in a fork of the session. Its stops hand out the fork as the session;
its end answers the session it was opened in, with the check's records under `IMPL`. `prove`
is its consumer: the `auto`s of an implementation are searched as a file's are.

Forms that end a file's reading end the module's — a name declared twice, an import that
fails, a proof that does not read: the error is among the records, and the module takes no
more forms and does not close. The session and the module a program held before that `add` are
values, and it goes on from them; or from the session the failed `add` answered, which holds
the error's record and nothing else of the reading.

The session a `Wants` hands out holds nothing of the reading in progress either: the forms
left and the functions waiting on a name among them are the module's. So a program may read
something else into that session before it answers, and answer with the session as it then
stands. The session a `Needs` hands out holds the stopped module's name among the modules
being read, so that the module the import names cannot import it back. Two modules a
reading is GIVEN and no program is asked for: the base, where a form uses one of its
operators, and the library's text module, where a form holds a string literal. The session loads each as a build does and the reading goes
on, so a program that states `"…"` among its forms handles nothing for it.

A `record` declared in one `add` is made and updated (`make`, `with`) in a later one.

`module_open` answers a `Tried`, and takes the World: it refuses a name that spells no file's
path, a name the session already holds a module under, and a name inside a directory that has
a view, for which it looks at the directory. What lies inside a sealed directory is that
module's own, and a program does not name its way in.

A closed module is imported by later modules under its name, as one read from a file is: by
the path the name spells — `a.b` is `(import "a/b.shard")` from the root — which no file needs
to hold. `module_close` writes the records a file's reading ends with: the `use` lines nothing
needed, the module's `bin` forms checked, `MODULE`. It refuses a module that is stopped at a
question or whose reading ended in an error.

### 4.3 A theorem and its proof

When a form is a theorem whose proof is `auto`, `add` does not look for a proof. It stops and
returns the statement as a goal. The same for `(fulfills F.dec_N auto)`, the proof a measured
function's obligation is given.

```
(sig type Proving)       ; a statement read, its proof not yet given
(sig fn proving_state ((p Proving)) Proof)
(sig fn proving_goal  ((p Proving)) Goal)
(sig fn proving_hints ((p Proving)) (List SExpr))    ; what the author wrote after `auto`
(sig fn proving_key   ((p Proving)) Req)             ; the key of the requirement asked for
(sig fn proving_entry ((s Session) (m Module) (p Proving)) (Option (Prod Req (List SExpr))))
(sig fn proving_held  ((s Session) (m Module) (p Proving)) (Option (Prod Req (List SExpr))))
(sig fn theorem_close ((s Session) (m Module) (p Proving) (st Proof) (w World))
  (Prod (Added Session Module Proving) World))
(sig fn theorem_leave ((s Session) (m Module) (p Proving) (w World))
  (Prod (Added Session Module Proving) World))
(sig fn theorem_pending ((s Session) (m Module) (p Proving) (cause Symbol) (w World))
  (Prod (Added Session Module Proving) World))
(sig fn theorem_sided ((s Session) (m Module) (p Proving) (w World))
  (Prod (Added Session Module Proving) World))
(sig fn theorem_by ((s Session) (m Module) (p Proving) (script (List SExpr)) (w World))
  (Prod (Tried (Added Session Module Proving)) World))
(sig fn theorem_counted ((s Session) (m Module) (p Proving) (engine Bool)
                         (tactic (Option (Prod Name Bool))) (w World))
  (Prod (Added Session Module Proving) World))
```

Built. The proof state is in the module's scope: a name reads there as it does in the
theorem's own file. The goal is the closed statement, its binders the hypotheses `goal_open`
answers.

`theorem_close` takes the proof state in which the goal has been filled, hands the term to K,
records `ACCEPT` or `REFUSE` as a load does, and reads on. `theorem_leave` records `PENDING`, as
the build does for an `auto` with no proof, and reads on; `theorem_pending` does so with a
cause the program words. All go through the function a proof read from a file goes through
(`loader.shard` `decl_done`, `discharge_done`).

Three more answers are for a program that keeps proofs, and `prove` is the one that exists.
`theorem_sided` answers as a build does: the entry of the sidecar beside the reading's file,
its script run on the goal, or pending where no entry is this proof's. `proving_entry` is that
entry, where its key is the question's (`proving_key`), so a program can tell a proof it holds
from one it must look for; `proving_held` is the entry under the proof's name WHATEVER its key
— made for another statement, or under another form of the key —, which a program that keeps
proofs runs on the goal before it looks for a script: where it still closes the goal it is the
proof, kept under the present key with no search. `theorem_by` takes a script as source, runs it on the goal as a
sidecar's is, and where it closes the goal records `PROVED` — the script, the key, the file
its sidecar is beside — before the theorem's own record: the program reads those records back
when it writes the sidecars (§4.8). A script that does not close the goal is refused, nothing
is recorded, and the question stands. `theorem_counted` is the measure's answer: the build's,
with two findings recorded beside the theorem (`ENGINE`, `TACTIC`).

A state in which the goal is not filled is a reading error (`goal_open`) and ends the module's
reading, as a proof that does not read ends a file's. A prover that has no proof leaves the
question.

A program that wants to try again after a refusal goes back to the `Wants` it held: sessions,
modules and `Proving` are values, and the call did not change them.

A theorem left pending cannot be cited by what follows (today's rule; a function's termination
obligations are different, they stand as recorded assumptions). So a program proves each theorem
where it stands. One pass; no second load.

What the proof will cite of Lean's library is fetched before the question is asked, from the
names the forms hold. A lemma the prover finds it needs later is not in the state it was given
(§9).

The reader looks for no proof. At an `auto` it closes the statement and hands it back
(`read_asked`); the answer comes in through `asked_close`, `asked_by` or `asked_leave`. A
file's `auto` is the same question, and what differs is who holds the reading. In a build it
is the build's loop (`loader.shard` `mod_follow`; for an implementation's check
`check_follow`), which answers from the sidecar — the entry's script run on the goal
(`asked_entry`), or pending where no entry fits. So an `auto` in a file that a program has
loaded by `load_file` or `need_load` is answered from that file's sidecar and is not asked of
the program. `prove` is a program on these calls (`v3/tools/prove.shard`): it opens each file
and each check itself, and answers with the sidecar's script where it fits and else with the
engine's, or a tactic library's.

### 4.4 Working a goal

A proof state holds the open goals of one theorem. A goal is its hypotheses and what is to be
shown. A step takes a proof state and a goal and gives the next state and the goals left.

```
(sig type Proof)                                                               ; over `El`
(sig fn proof_start ((s Session) (opens (List Name))) Proof)                   ; over all the session holds
(sig fn proof_quiet ((st Proof) (quiet Bool)) Proof)                           ; the mark: a refused step says its symbol alone
(sig type Goal)                                                                ; `Goal`
(sig fn goal_new ((st Proof) (hyps (List Expr)) (target Expr)) (Prod Proof Goal))        ; `tac_goal`
(sig fn goal_open ((st Proof) (g Goal)) (Prod Proof (Prod (List Expr) Expr)))            ; `tac_open`
(sig fn goal_term ((st Proof) (g Goal)) (Tried Expr))                                    ; `el_finish`
(type (Tried A) (Done A) (Refused Symbol String))                              ; ast/script.shard
(sig fn goal_step ((st Proof) (g Goal) (nd Node)) (Tried (Prod Proof (List Goal))))      ; `tac_step`
(sig fn run_script ((st Proof) (g Goal) (nodes (List Node))) (Tried Proof))              ; `tac_block`
```

Built. `proof_start` and `goal_new` are not in the first draft of this section: a proof state
came only from a theorem being added (§4.3). A state so started opens of Lean's library what
its caller names — the empty prefix among `opens` opens all of it, as `(use Init)` does in a
file — and otherwise cites it in full, `Init.NAME`; a term `term_source` writes from a state
that opens none of it reads in any file, which is what a program wants of a text it puts
into a module it makes. They are what a program works terms with before it
states anything, and how it makes a goal of its own — a lemma it wants proved on the way.
`goal_open` answers the hypotheses as locals of the state it returns, and the target over them.
In that state those hypotheses are what is in scope by name, and nothing an earlier opening
bound: a program may open as many goals as it likes from one state it carries along, and the
names of the earlier openings are not carried into the later ones' steps.
`goal_term` is the term a closed goal was filled with.

A call that can refuse answers a `Tried`: what it did, or a reason — a symbol a program tests —
with a message for a person. A refusal is an ordinary answer, so "try this lemma, and if it does
not fit try the next" is a loop over calls, each from the state the program kept.

A program that tries many steps and reads only the symbol sets a mark on its state
(`proof_quiet st true`): from a marked state a step that is refused — by `goal_step`,
`run_script` or one of the four steps given a checked term — answers its symbol with an empty
text, and the terms that did not fit are not rendered, which is most of what such a refusal
costs. The states that follow a marked state are marked; `proof_quiet st false` takes the
mark off, for the one call whose text a person is to read. The steps taken, the goals left
and the symbols are the same with the mark and without. Its consumer is the compile step's
proof search, which throws the text of every refused lemma away (`v3/compile/walk.shard`).

A step is a value of the type scripts are read into (`Node`, `v3/ast/script.shard`):
`(intro NAME…)`, `(exact TERM)`, `(apply TERM)` and the rest, its terms source trees.
`goal_step` runs one on a goal and answers the goals left: the blocks the step carries are run,
and a premise given none is left to the caller — in a script each premise of an `apply` or a
`rw` must have its block, a prover working step by step gets them back as goals. A case is
left the same way by an arm with an empty block: `cases` and `induction` name every
constructor, and a constructor with no arm is refused (`induction_rows`), from a program as
from a script.
A prover that gives lemmas and hypotheses by name needs nothing more: it builds the step, calls,
and reads the answer.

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
goal, the result of a computation — and cannot write it as source, the step has a second entry
that takes it checked: the same function entered after the elaboration (`exact_checked` and the
others in `tactic.shard`). Built for `exact`, `apply`, `have` and `rw`; the others are added as a
consumer needs them.

```
(sig fn exact_term ((st Proof) (g Goal) (hyps (List Expr)) (t Expr)) (Tried (Prod Proof (List Goal))))
(sig fn apply_term ((st Proof) (g Goal) (hyps (List Expr)) (t Expr)) (Tried (Prod Proof (List Goal))))
(sig fn have_term  ((st Proof) (g Goal) (hyps (List Expr)) (n Name) (prop Expr)) (Tried (Prod Proof (List Goal))))
(sig fn rw_term    ((st Proof) (g Goal) (hyps (List Expr)) (back Bool) (eq_proof Expr)) (Tried (Prod Proof (List Goal))))
```

`st` and `hyps` are what `goal_open` answered for the goal: the term is over those locals. Each
opening of a goal gives it locals of its own, so a premise left by `apply_term` is opened before
it is closed, and a hypothesis is taken by its place among the premise's own.

```
(sig fn engine_prove ((st Proof) (g Goal) (hints (List SExpr))) (Tried (List Node)))  ; `engine_goal`
(sig fn engine_version () Int)
(sig fn script_source ((nodes (List Node))) (List SExpr))                             ; `nodes_sx`
(sig fn script_read ((steps (List SExpr))) (Tried (List Node)))                       ; `read_block`
(sig fn tactic_named ((hints (List SExpr))) (Tried (Option (Prod Name (List SExpr)))))
(sig fn tactic_run ((s Session) (st Proof) (g Goal) (tfn Name) (hints (List SExpr)) (fuel Int))
  (Tried (List SExpr)))
```

Built. The engine answers with a script because its product is a proof to be kept, and
refuses with why it found none. The caller has the script run — by `run_script`, or as the
answer to a question by `theorem_by` (§4.3) — so what is stored is what was checked. A script
is `Node` values where a program builds or runs it and source trees where it is kept or was
written by an author; the two calls go between them.

`tactic_named` and `tactic_run` are the text interface of a tactic library as it stands until
step 8 of §11: the function a delegation names among an `auto`'s hints, and its run on the
programs the session holds, the goal and the hints handed over as text and the script answered
as text. `prove` is their caller.

### 4.5 Terms

What a prover needs to make and inspect the terms it works with.

| need | the call | over |
|---|---|---|
| a source tree read as a term, at a type when one is expected | `read_term` | `elab` |
| a named constant applied to arguments, each a source tree or a checked term (`EArg`), with implicit arguments and universe levels filled in | `apply_const` | `op_apply` |
| the type of a term; a term's head-normal form | `type_of`, `head_normal` | `el_infer_checked` (a term that still holds an unknown: `infer_light`), `el_whnf` |
| the state in which two terms are one | `unify_terms` | `el_unify_r` |
| a term with the unknowns the state has solved replaced | `resolved` | `el_zonk` |
| the statement of a constant by name | `statement_of` | `env_find`, `ci_type` |
| build by hand, everything explicit | not offered yet; `mk_const`, `mk_app` are public (`kernel/expr.shard`) | `w_apps`, `el_pis`, `el_lams` |

The second row is the one a prover uses most: it has a part of its goal in hand and wants a lemma
applied to it. Without that row it would supply every universe level and implicit argument
itself. The fifth row is what a tactic library cannot do today: it cannot look a lemma up.

A program reads a checked term by its constructors. It builds one only through these calls
(rule 4).

A checked term cannot be mentioned inside a source tree: a name there can stand for a local, not
for an arbitrary term (`elab_sym`). A program that needs a term inside a statement it is building
writes the term as source (§4.7) and builds the tree around it.

### 4.6 Running and searching

```
(sig fn program_linked ((s Session) (entries (Option (List Name))) (w World))
                       (Prod Session World))                          ; `ld_reached`: what `entries` reach, linked
(sig fn program_text ((s Session)) (List String))                     ; `dump_prog`'s lines
(sig fn facts_text ((s Session)) String)                              ; `facts_lines`: the table of Init's facts, a line break after each line
(sig fn program_c ((s Session) (file String)) (Tried Emitted))        ; `emit_prog`: the C text of a binary
(sig fn program_run ((s Session) (entry Name) (argv (List ByteArray)) (fuel Int)
                     (trace String) (lowered Bool) (w World)) (Prod RunRes World))  ; `run_load`
(sig fn program_value ((s Session) (f Name) (args (List Val)) (fuel Int)) (Tried EvRes))  ; `value_load`
(sig fn name_read ((text String)) (Option Name))
(fn program ((s Session) (f Name)) (Option EDecl))                    ; today: `prog_find` on the session's programs
(fn search ((s Session) (ask Ask)) FindRes)                           ; today: `find_in` (`v3/meta/finder.shard`)
```

The first seven are built. `program_linked` comes before the others: a view's function has a
program only where the view's implementation was checked in the session, and this call sees
to it for what `entries` reach — each such view's directory checked on its own, from a fresh
start, and its programs taken, then again over what those reach (`none`: every program of the
session, what a dump or an emit prints and a lowered run lowers). Nobody names a directory to
run a program (`LANGUAGE.md`, "Linked by reach"); a program that runs something asks once, and
the calls
below link what the session holds by then, stopping at a view's function that has none
(`unlinked`). It links programs: `session_linked`, K's join of theorems, still names its
directories and refuses a session that rests on a check made here.

Four are what the loader's command does with the program a session's
files yielded — its canonical text, the table of what its reading takes from K about Init, its
C text (`Emitted`, `v3/ast/prog.shard`: the files, the one that holds `main`, the counts), and
its run from an entry with effects, the entry's arguments given as text and checked before
anything runs (`RunRes`, `v3/ast/prog.shard`). `load` is their caller, and they are shaped for
it.

`program_value` is for a program that wants a function's VALUE, not a command's run: the
function `f` of the session's program on arguments it hands over as values (`Val`), run by the
evaluator with no effects. What `f` reaches of the program is linked and nothing else of it,
so a session that holds views' signatures, or programs the evaluator does not link, answers
all the same, and a large session costs the call only what `f` reaches. The arguments are
held to the types `f`'s binders state, and a function that takes evidence its program does
not carry is refused, both before anything runs — the door `load --run` goes through, without
the World. The answer is how the run ended (`EvRes`: a value; out of fuel; a resource
exhausted; stuck at a function, one within reach that has no program among them, an extern),
or a refusal where nothing ran. Its first caller is a build of the compile step, which has
the evaluator compute the bytes of an executable where K's own evaluation gives out
(`v3/compile`). It is a program with no definition in the logic, as the three calls of a
search below are: nothing is proved through it.

`program` is what a compile step reads: the function as it runs. `search` answers with source
trees: the code for a hole, or a function's form.

Built, inside the toolchain (`v3/meta/finder.shard`; `find` is the command over it): an answer
(`Answer`) holds each unknown of the goal as a value (`Val`) with its type; for each hole of a
function's body the expression for its place and for each hole function its form
`(fn NAME …)`, as a source tree (`Tried SExpr`: the tree, or why there is none); and the
parameter a function recurs on where its code makes it call itself. The tree was read back, in
the scope of the module it is to stand in, as the program the search replayed (§4.7). An
answer whose code has no source is an answer still — the search found it and `ev` confirmed it
— and holds the refusal where the tree would be. The command prints a tree by the one writer of
text. Not in the view: `program`, and `search` as sketched above — an answer with
code. `Ask` names its goal and functions as text, as a command line gives them; a call of the
view takes names.

**A search with a judge the program holds.** In the view, for the two programs that ask for
it: the compile step's walk, in every build (`v3/compile/walk.shard` `tw_solve`), and
`v3/search/findproof.shard` over the walk's judge:

```
(sig type Ground)                                  ; what a goal reaches of a session's program, linked
(sig type Search)                                  ; a search of a goal: held at a call, or ended
(sig fn search_ground ((s Session) (goal Name)) (Tried Ground))
(sig fn search_start ((g Ground) (goal Name) (tells (List Name)) (ints (List Int))
                      (first Int) (size Int) (budget Int)) (Tried Search))
(sig fn search_given ((g Ground) (goal Name) (given (List Val))
                      (first Int) (size Int) (budget Int)) (Tried Search))
(sig fn search_asks  ((x Search)) (Option (Prod Name (List Val))))
(sig fn search_told  ((x Search) (answer (Option Val))) Search)
(sig fn search_found ((x Search)) (Option (List Val)))
(sig fn search_lines ((x Search)) (List String))
```

The goal is a function of the session's program whose parameters are the unknown values;
`tells` are functions that program declares and does not define, which the asking program
answers: the steps of a judge it holds compiled — a proof state stepped by §4.4's calls —,
the goal then the outline of what is judged (`v3/search/README.md`). What the goal reaches
of the session's program is linked once — and nothing else of it, so a session whose other
programs the evaluator does not link is searched all the same — and searched as often as its
asker likes, between a first and a last size bound: from 1 the first answer is among the
smallest; with the two the same a goal is walked once, depth first, and the first answer is
the first in the order the ways are tried — a solver's order, where the outline picks a
way by taking it or skipping to the next. The caller drives (§3, rule 3): a search is a
value, held at a call of a told function or ended; while `search_asks`
answers a call the program gives its value by `search_told`, and at the end reads the goal's
arguments in the first answer and the records `find` prints. Values cross (`Val`), and no text
but those records.

**A search of a problem handed over as data** (`search_given`). The goal's FIRST parameters
are the values the program hands over, each held to its parameter's type before anything
runs, and the parameters after them are the unknowns; no function is told, so the search
ends without being held. What is known of a problem then need not be a function of the
session's program: the goal's program is linked once and asked of many problems. Its
consumer is a search for a proof whose goal is a CHECKER WRITTEN IN SHARD
(`v3/search/proof/check.shard`, asked by `v3/search/checker.shard`; `LAW.md` §6, 65): the
theorem translated to plain data and given, the proof the unknown, the search's machine
running the checker as it runs any program — where the judge of the paragraph above is
compiled and answers by numbers. What the search found is said by a function of the same
program run by the evaluator (`program_value`), and run again by §4.4's steps.

Two things stand as they are. Four of the seven — `search_ground`, `search_start`,
`search_given`, `search_told` — are programs with no definition in the logic — what they call
is the search's library, which has none —: a client is linked against them and nothing is
proved through them (`DISCHARGE NAME fn`; `LANGUAGE.md`, "Views"), so no theorem of a client
rests on one; they are the first calls of the view of which that is so. And `size` and `budget` are `Int`, as every size in the view is today.

### 4.7 Writing back

Every tree can be written back. Three uses need it: a message for a person (a goal, a refusal,
the term a run stopped at), an answer handed on as a value (found code, a step a prover returns),
and something to be kept (a stored proof, a generated declaration).

**Today** seven printers do this. Each returns a text (`String`) but the formatter's, which writes a file's bytes, and each loses something different.

| printer | from | to | what it loses, or cannot do |
|---|---|---|---|
| `show_sexpr` (`sexpr.shard`) | source tree | one line | a tree no text reads back to — a symbol holding a space, a symbol made of digits — is written without complaint |
| the formatter's layout (`tools/shardfmt/print/`) | a tree of its own, which keeps comments | a file as `CANON.md` lays it out | cannot be handed a source tree |
| `show_expr` (`expr.shard`) | checked term | a notation that is not shard: `#0`, `?f3`, `(fun (x : T) => b)` | used in 37 places: the refusals of the elaborator, the definer and the matcher |
| `tc_show`, `goal_of` (`tactic.shard`) | checked term, goal | text close to source | universe levels; implicit arguments shown as if written; a projection without its structure's name, which the term holds; a hypothesis as `?fN` unless the caller closes the term first |
| `dv_show_ty` (`derive.shard`) | checked type | text | universe levels |
| `dump_prog` (`dump.shard`) | program | one line per declaration | names cut to their last part, variables as `#i`. Made for one test, the comparison with the Rust evaluator's reader |
| `show_body`, `show_fn` (`meta/task.shard`) — deleted, §11 step 4 | the tree the evaluator runs | source text | five of that tree's ten constructors; any other was written `?` and nothing said so |

So an author meets a term in two notations, one in a goal and another in the elaborator's refusal
about it, and `LANGUAGE.md` tells them how to repair a goal by hand before it can be pasted back
("put `@` before each constant that shows a type argument and write `(proj STRUCT i t)`").

**Proposed.** A tree is written to a source tree. One function writes a source tree to text. A
program that hands the result on takes the tree; a message takes the text.

```
;; text meets the trees here and nowhere else (v3/ast/sexpr.shard)
(fn read_all    ((src ByteArray)) RAll)                      ; built: every tree of a text's bytes
(fn source_text ((t SExpr)) (Option String))                 ; built: one line; `none` for a tree no text reads back to
(fn write_file  ((forms (List SExpr))) (Option (List Int)))  ; laid out as a source file is

;; to be handed on or kept: reads back as the same thing, or says what it could not write
(fn term_source   ((st Proof) (t Expr)) (Tried SExpr))       ; built (the view)
(type Wrote (Wrote SExpr) (Cannot (List Gap)))
(fn goal_source   ((st Proof) (m Module) (g Goal)) Wrote)
;; built, inside the toolchain (v3/meta/code.shard): a term at a place, a function's form
(fn code_source_at ((es ESt) (sc Scope) (env CheckedEnv) (vars (List (Prod Symbol (Option EType))))
                    (ret (Option EType)) (t ETerm)) (Tried SExpr))
(fn code_fn_source ((es ESt) (sc Scope) (env CheckedEnv) (id Name) (ptys (List EType)) (rty EType)
                    (rec (Option Int)) (body ETerm)) (Tried SExpr))
(fn value_source  ((v Val)) SExpr)                           ; built (v3/meta/code.shard)
(fn decl_source   ((s Session) (d EDecl)) Wrote)
(fn script_source ((nodes (List Node))) (List SExpr))        ; today: `nodes_sx`

;; for a person: always answers, and marks what it could not write
(type Gap (Gap Symbol String))                               ; built (v3/ast/script.shard): a kind, and the mark
(type Shown (Shown SExpr (List Gap)))                        ; built: the tree, and its marks, each once
(fn term_show ((st Proof) (t Expr)) Shown)                   ; built (the view)
(fn goal_show ((st Proof) (g Goal)) Shown)                   ; built (the view)
(fn code_show ((s Session) (names (List Symbol)) (t ETerm)) Shown)
```

**Two grades**, because the two uses fail differently. Something handed on or kept must read back
as the same thing or not be written at all: a stored proof that reads back as another term fails
at a later load, far from its cause. A message must always appear: a refusal that cannot print
its goal helps nobody. So `…_source` answers a tree, or the list of what stopped it; `…_show`
always answers a tree, with a mark at each place it could not write and the same list beside it.
Neither drops anything silently.

**What each tree does not hold**, and where the call gets it.

| written | not in the tree | the call takes | cannot be written when |
|---|---|---|---|
| source tree → text | nothing. Comments and layout were never in it | | a symbol's bytes would read back as something else |
| checked term → source | the names of hypotheses; what a solved unknown stands for; which names the reading module can cite, and how short | the proof state, the goal's hypotheses, the module | an unknown is unsolved; a local is not among the hypotheses given; a constant has no spelling the module can cite |
| program term → source | the names of variables, which are positions; proofs and types, which were dropped; whether a numeral was a `Nat` or an `Int` | names for the variables in scope; the session, for the signature of each function called | the term holds a dropped proof (`EAbsurd`), or calls a function whose source call takes a proof |
| a program's declaration → source | parameter names; a measure that has no program (`RecLogical`) | the session: where the function was also read as a definition, the definition's binders carry the names | the same, and that measure |
| value → source | whether a number is a `Nat` or an `Int`; whether a list of numbers is text | the type, when the caller has it | never |

Whether any name of Lean's library lacks a source spelling has not been checked.

The evaluator runs a third form of a program, in which names are numbers (`LTerm`). The term a
run stopped at and the code a search found are in that form. One function takes it back to the
program tree through the link's own tables, and the writers above take it from there. A run that
stops reports a reason and a function today (`EvStuck`); to show the term, the stop has to carry
it, and the machine has it in hand.

**How a checked term is written exactly** (`v3/meta/source.shard`; `term_source` in the view).
The short spelling first, as an author would write it: implicit arguments and universe levels
left out, operators as operators, each constant by the shortest name the state's scope resolves
to it, a hypothesis by its name. It is read back by the elaborator, in the same proof state, at
the term's type, and compared with the term. If they differ, the explicit spelling:
`@NAME.{LEVEL…}` at every constant with every argument written. Read back and compared again.
If that differs too, the call refuses. The proof state holds the hypotheses' names and the
scope, so the call takes the state and the term and nothing else; its answer is `Tried`, as
every call's, the refusal's symbol saying what stopped it: `unsolved_unknown`, `hidden_local` (a
later hypothesis of the same name), `no_spelling` (no name of the scope reaches a constant),
`not_read` or `reads_differently` (neither spelling reads back as the term).

Two terms are the same when K's structural comparison says so, which leaves out a binder's name
and its mark. So the writer names a bound variable itself: by the binder's name, numbered where
a name in scope would hide it or be hidden. A numeral is read as a natural number unless the
place says otherwise, so where an operator has numerals alone on both sides at `Int` the first
is written by its constructor, `(< (Int.ofNat 1) 2)`.

An application with more arguments than its head's type shows binders is written in two
layers, `((NAME A…) B…)`: the reader lays an application's arguments out along the head's type
before it reads any, so an argument past the binders has no place where the type after them is
a function only once an earlier argument is known. A matcher whose motive answers a function is
such a head; written as one application, one goal in eight of the pins had no source.

The short spelling follows the reader's own sugar where that reads back: `=`, the comparisons
and arithmetic at `Nat` and `Int`, the connectives, `if`, `dif`, `exists`, and a proposition's
decision where a `Bool` is expected, written as the proposition. Three places where it would
not, it writes more: a decision a proof put in place (`Decidable.isTrue h`), which the reader
would replace by the one it finds, is written with `@` and every argument; a constructor with
nothing written after it (`nil`, `none`) whose type neither another argument nor the place
settles is written with its type, `(List.length (@List.nil.{0} Int))`; two numerals compared at
`Int` keep the constructor on the first. Where the short spelling still reads as another term,
the whole term falls back to the explicit one. There is no spelling between the two.

Tried on the goals of the loader pins' proofs (`loader_pins_test`, its second run): of 4,748
goals, 3,927 read back in the short spelling and 821 in the explicit one; 0 hold an unknown
no step solved and have no source; 0 are refused otherwise. What still sends a goal to the
explicit spelling is universe levels: the reader solves a level it is not given to another form
of the same level (`max 1 1` for `1`), at a matcher and at the packed arguments of a measure.
With the pass the pins test takes 62 s on the native binaries. What the pass costs was
measured before the three rules above, and before a goal's opening left earlier names behind:
about a minute there, and on the bootstrap 19 of the test's 36.

**How a term and a goal are shown** (`source.shard` `term_show_in`, `goal_show_in`; `term_show`
and `goal_show` in the view). The short spelling of the term as the state has solved it, and no
reading back: the writer's tree with a symbol — a mark — standing at each gap, and the marks
beside it, each once, with its kind (`ast/script.shard` `Shown`, `Gap`).

| kind | the mark | what it stands for |
|---|---|---|
| `unsolved_unknown` | `?N`; a universe's `?uN` | an unknown no step has solved. A value a step left open is the unknown over the goal's hypotheses: `(?14 a b c h1 h2)` |
| `hidden_local` | `NAME✝` | a hypothesis that a later one of its name hides, which no step can cite |
| `unnamed_local` | `?fN` | a local the state has no name for |
| `no_spelling` | the whole name | a constant no name of the scope reaches |
| `loose_variable` | `#N` | a variable bound outside the term |

A goal is one tree, `(goal ((NAME TYPE)…) TARGET)`: its hypotheses in order, each under the
name a step cites it by, and its target. Nothing is opened: the hypotheses are the bound names
of the goal's statement, so showing a goal makes no local and leaves the state as it was. A
hidden hypothesis is shown with one `✝` a later hypothesis of its name — `h✝✝`, `h✝`, `h` —
where it stands and wherever a type mentions it. What is shown is not known to read back:
without a mark it is the tree `term_source` tries first, and that is all that is known of it. So it
is for a person, and what is handed on or kept is `term_source`'s. The toolchain's own refusals
still print through `tc_show` and `show_expr` (§11 step 7).

Inside one proof a prover does not need this: it hands checked terms to the steps (§4.4). It
writes a term as source when the step is to be kept, or when the term goes into a declaration.

**How a program's term is written exactly** (`v3/meta/code.shard`). The writer takes the place
the term is to stand in: the scope of a module, the variables in scope there with their types,
the type expected. Not the session and a list of names, as the signature above this section
first had it: the same tree reads as different programs in two files, by what each file's `use`
lines open, so a tree that is exact is exact somewhere. A variable is written by the name the
place gives it; a variable the term binds itself, a row's, is `xK`, K its position. A
constant is written by its whole name. The tree is read back by the reader that makes programs
(`classify.shard` `read_et`, then the passes a `fn`'s body goes through) and compared with the
term; a function's form is read back as the loader reads a `fn` (`classify_form`) and compared
part by part — the name the module gives it, each type, the recursion, the body. The refusals:
`no_source` (a form the writer does not write), `not_read`, `reads_differently`, and from the
search `no_place` (the module the code is to stand in is not among the load's: a module made in
memory is one once it is closed).

Two terms are the same program when they are the same tree up to one thing: whether a head is
a function or an extern is its declaration's affair, and a function a search is finding is an
extern until its code is placed. The check is of the program's reading. That the form is also
accepted as a definition is the loader's to say, when a program adds it.

The writer writes what a search finds and a value holds: a variable, a numeral, a constructor,
a call, a `match` whose rows are constructors over variables. A primitive, a `let`, an `if`, a
lambda and a refuted row are refused, not written loosely. They come with the consumer that
has such a term in hand: a run that stops and shows where (§11 step 7).

Tried on the search's test (`v3/search/test/find_test.sh`): every tree of its 27 answers reads
back, and the records the command prints are byte for byte what the printers it replaces
printed. A twenty-eighth problem is there for the refusal: its file opens a constructor named
`x2`, the writer's name for a row's second variable, so the row reads with a constructor where
the variable stood, and the answer says `has no source: reads_differently`.

**One of each.** `source_text` is `show_sexpr` with the check it lacks: the line is read again
and the tree compared with the one it was written from (`sexpr_eq`), so a symbol that holds a
space, is empty, ends in a dot or reads as a numeral, and a string holding a number that is no
byte, get no text. It is not named `write`: that is the host's call for bytes to the output
(`std/host.shard`), which most files that hold a tree also open. What is kept goes through
it: the sidecar is written a line an entry, each the text of the entry's tree, and an entry
without one refuses the file (`sidecar.shard render_sidecar`). `show_sexpr` stays for a message,
which must always appear. `write_file` is the formatter's
layout, given a tree that has no comments; the formatter keeps its own reading for files that
have them. The goal display, the refusals that print through `show_expr`, the definer's printer
and the search's give way to the functions above, each deleted when its callers have moved.
`dump_prog` stays: it is one half of a comparison whose other half is in the Rust evaluator.

**The gate.** Each exact writer is tested by reading back, over what the tree already holds:
every form of every source file parsed, written and parsed again
(`kernel/test/source_text_test.sh`: some 1,100 files and 31,000 forms, half a minute on the bootstrap); every goal
the proofs of the loader pins meet written and read back (`loader_pins_test`: its second run
loads under the proofs' mode `goals`, which counts them; a goal refused for any reason but
an unknown fails the test, and so does a run that meets fewer than 4,500 goals, since a proof
read without its goals written back refuses nothing); every piece of code the search's test finds written and read back
(`find_test.sh`, which counts the one refusal it expects).

None of this is trusted. A wrong `…_source` is caught by its own read-back. A wrong `…_show` can
mislead a reader and can get nothing accepted.

### 4.8 Keeping what was found

The sidecar, `FILE.auto.shard` beside `FILE.shard`: a proof script for a theorem, code for a
function's holes (`Side`, `Auto`, `Fill`: `v3/ast/records.shard`). A program calls it when a
project is to keep the result, and only then.

```
(sig fn sidecar_path ((s Session) (file String)) String)           ; of a file the session's records name
(sig fn sidecar_read ((text ByteArray)) (Tried Side))
(sig fn sidecar_text ((side Side)) (Tried String))                 ; `render_sidecar`, at the schema written today
```

Built. The program reads and writes the file itself. `prove` does: after its roots are read it
takes the `PROVED` records, groups them by the file each proof stands in, and rewrites each of
those sidecars whole — the entries it held that were not superseded, then the new ones.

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

As written `drive` is a sketch: a function that calls itself states what gets less. The
program of `v3/examples/prover/module_test.shard` recurses on a list of turns, eight for each
form it added: a form asks once each time it is read, and it is read again, eight times at
most, where an answer was refused for a constant of Lean's library that was then fetched. A
loop by a measure is the other way: its descent is proved
where the function stands, and the link has K check that proof again where the view's calls
are their implementations (`v3/pins/loader/view_link_measured`).

**`prove`.** The same loop, and built: `v3/tools/prove.shard`, a program outside the directory
that imports the view and the public data. It opens each root as a reading of its own
(`file_open`, and `check_open` for a directory's implementation). At a question it takes the
sidecar's entry where one fits (`proving_entry`, `theorem_sided`); else it runs the entry the
sidecar holds under another key (`proving_held`, `theorem_by`), and where that does not close
the goal or there is none it calls
`engine_prove`, or the tactic library the hints name, and answers with the script
(`theorem_by`), which the toolchain runs and records. At a need it opens the module the
import names and reads it by the same loop, one level deeper (`need_open`, `need_met`), so
that the `auto`s of every file a root reaches are its to answer. At the end it writes the
recorded scripts to the sidecars (§4.8). Its loop is one function defined by a measure
(`pv_drive`), and the link has K check its descent where the view's calls are their
implementations (`toolchain_check.sh`).

**`load`.** Built too: `v3/tools/load.shard`. It is the same loop with the sidecar's script in
the engine's place, and that loop is the toolchain's own (`mod_follow`), so the program calls
`load_file` for each root and holds no reading. What is its own is the command line: the
session's flags, the records printed, and what follows a load (§4.1, §4.6). The loader's
binary is this program built by the Rust evaluator, with the directory linked in as it is for
any program on the view.

**Search, then use.** A program keeps session `s0`, adds a function with a hole, and calls
`search`. The answer is a source tree. It builds the filled function's form, adds it to `s0` —
the session from before the hole — and then adds a theorem about it and proves that. If the
project is to keep the code, it calls §4.8. The answer crosses from one branch to the other
because it is a source tree.

## 6. What exists, and what changes

| call | today | change |
|---|---|---|
| `session_start`, `load_file`, `records`, the flags of a load, `session_linked` | `ld_start`, `load_root_file`, `ld_recs`, `ld_with_…`, `link_load` | none |
| `module_open`, `module_close` | were inside the function that read a file's module | done: the two ends are functions of their own (`fx_start`; `module_joined`, `module_judged`, `module_recorded`), which a file's reading and a module in memory both call |
| `add`, `file_open`, `check_open` | `load_forms` read a file's forms in order, to the end | done: a reading stops at an `auto`, the forms below kept, and goes on when answered; and it stops at an import, which whoever holds the reading has loaded — the build's loop (`mod_follow`) for `load_file`, the program for a reading it holds (`need_load`, or `need_open` and `need_met`). The stages — heads registered, directives, the demand of Lean's library, the declarations, the end — are one chain for a file's forms and for the forms of one `add` (`mod_list` to `mod_rests`) |
| `theorem_close`, `theorem_leave`, `theorem_by`, `theorem_sided` | one function with the search for a proof, `read_auto` | done: split at the statement — the reader asks at every `auto` and looks for no proof; a build's loop answers from the sidecar (`asked_sided`), a program with a proof state, a script, or the sidecar's entry |
| `step`, `run_script`, `goal_open` | `tac_step`, `tac_block`, `tac_open` | none |
| a step given a checked term | each `step_…` elaborates, then works | a second entry after the elaboration, for the steps a consumer needs |
| `engine_prove`, `script_source`, `script_read`, §4.5 | exist (`engine_goal`, `nodes_sx`, `read_block`) | none |
| `program_text`, `facts_text`, `program_c`, `program_run` | `dump_prog`, `facts_lines`, `emit_prog`, `run_load` | none: in the view, for `load` |
| `program_linked` | `ld_reached` (`loader.shard`, LINK BY REACH): the implementation behind each view a function within reach still stands at, checked on its own and its programs taken | none: in the view, for `load`, `prove` and any program that runs one |
| `program_value` | `value_load` (`run.shard`): `ev`'s checked door on what the function reaches | none: in the view |
| `program` | `prog_find` | none; not in the view |
| `search` | `find_in`, code as text | done inside the toolchain: code as source trees, the goal's unknowns as values. In the view: a search of a goal's values whose told functions the program answers (`search_ground`, `search_start` and four more, §4.6); the answer with code is not |
| writing back (§4.7) | seven printers, each to bytes, in seven files | one writer of text; one function from each tree to a source tree, exact or shown; four of the seven deleted as their callers move. Done: a source tree to text, a checked term, a program's term as a search finds it; the search's printer is deleted |
| keeping | `sidecar.shard`; the writers are `v3/tools/prove.shard`, through the view, and `finder.shard` | none needed |

Not sized: none of these has been measured. The loader's functions are a large group defined by
measures with proofs, and a split shifts the numbering of their obligations.

## 7. What goes away

| what | where | replaced by |
|---|---|---|
| the engine printed a goal and parsed it to state facts about `Int.natAbs` | deleted: `arith` knows what an absolute value brings | choice 3, built |
| the search returned code as text and its own writer parsed it | deleted: `Got` holds trees, `owner_pairs` takes them, `task.shard`'s printers are gone | source trees, written by `code.shard` — step 4, built |
| a checked term is printed by three functions in two notations | `expr.shard` `show_expr`; `tactic.shard` `tc_show`, `goal_of`; `derive.shard` `dv_show_ty` | `term_show`, `goal_show` |
| a tactic library is handed the printed goal and answers text | `producer.shard` `run_tactic`; `tactic.shard` `goal_sx`; `ev.shard` `val_of_text` for this use | choice 2 |
| the reader chose where a proof comes from, by a mode | deleted: `Producers`, the modes `solve` and `measure`, the reader's imports of the engine and the evaluator. The load's mode that is left says what a reading reports besides (`goals`, `stated`), not who answers | choice 1, built |

## 8. Consequences

### 8.1 Whose report is believed

Today one program reports what was accepted: `load`. A project's tactic library runs inside it,
under the interpreter, and can do one thing: hand back steps, which the toolchain's own code
replays. `LAW.md` §4 trusts "the loader's bookkeeping above K" and does not trust the automation.

A program that links the toolchain is in a different position. K still checks every declaration
inside it, and the bookkeeping is still done inside the interface's calls (rule 5). But the
program prints its own report. Its "accepted" is its own word.

So:

- The toolchain's own programs — `load`, `prove` — report for the toolchain. Each new one adds
  its driving loop and its printing to what `LAW.md` §4 asks a reader to believe.
- A project's build is a program the project owns (§8.2), and whose word a verdict of that build
  is, is the project's choice (ruled, §12). By default nothing checks a build again: K checks
  every declaration inside the build program, and what is believed beyond K's source is that
  program's report and the build of K it holds. The compile system's derived proofs are such a
  product: found by a run asked to fill, kept beside the claim, run again by every build and
  checked there by K (`LAW.md` §6, 62), and reported by the project's build program.
- A project that needs more asks for more. Its build writes out the terms K checked and a stock
  checker — K and a reader — checks them again; or the same payload goes to a checker binary
  proven to refine K's source, the highest trust this design gives. Both need checked terms
  written out and read back. Nothing does that today, and it is not built until a project asks
  (`OPEN.md` §3).
- What a program keeps as source — a script in a sidecar, code for a hole — is replayed by
  every later load, as before.

### 8.2 A project with provers of its own is built by a program of its own

Today a project names a tactic function in its source and the stock `prove` runs it. If tactic
libraries become linked provers (choice 2), the project first builds a program that holds the
toolchain and its prover, then runs that program on its sources. `find` is such a program: it
builds in about 20 seconds when the toolchain's files are read without being checked again, and
a checked load of what it imports takes about 4 minutes. The stock `load` alone reports that
project's `auto` theorems pending, unless the proofs were kept.

This is the question set aside at the opening of the compile work — "how gcc and cargo get their
equivalents" (§12) — arriving from another side: under this interface a project's build is a
program. The owner has ruled that it is (choice 2; `LAW.md` §6, rulings 32 to 35): a builder made for the project, in which its provers run, and which the
project owns whole. There is no generic compile driver and no configuration format: the compile
system is libraries that a project's own program calls, and which checks that program runs, and
whether anything checks its verdicts again, the project sets (§8.1). The first such programs are
the compile step's (`v3/compile/NAME_build.shard`: seven, over one library).

With the interface behind a view (choice 4) such a program is checked against the view alone:
the loader reads a view and nothing behind it. Not measured.

### 8.3 A proof that is kept, and names a term from its goal

A stored proof is source. Of the three tactic libraries in the tree, the x86 model's
(`v3/models/x86/derive.shard`) writes terms from its goal into the steps it returns: the goal's
start state into `(exact (reaches_refl …))` and into a `have`. Its nine proofs are kept in a
sidecar. It can do this because it is handed the goal already printed. The example's library
writes only the names of the goal's hypotheses, and the pin's writes nothing. The engine wrote
terms too, by printing a goal itself, until `arith` took that work over (§10 choice 3).

So today's goal display is serving as the function from checked term to source, with the losses
listed in §4.7, and a proof that reads back as something else is found at a later load.

`term_source` (§4.7) is that function made properly: a prover on checked terms writes the term it
needs, and what it writes has been read back and compared before the proof is stored. The x86
model's nine proofs are its first consumer whose output is kept, and the compile step's are the
most: each proof a walk found for a claim is one term written so and kept beside the claim
(`LAW.md` §6, 62; `v3/compile/README.md`, "The proofs a build keeps"). The engine's facts are
another only if choice 3 keeps them.

Two other ways stay open to a prover. It writes steps that name no term and lets unification find
them, which is not always possible: a `have` states its fact. Or its proofs are not kept, and are
made again at each build, as the facts a compile-step build states of a meaning are (`LAW.md`
§6, 34 and 62).

This is not the cause of any file round trip. It is narrower: where a kept proof must name a
term, the term has to exist as source.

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
  lemma, and adds the theorem again; or it states the lemma inside the proof with `have`. The
  same for a lemma of Lean's library the forms did not name: there is no call that fetches by
  name into an open proof state.
- **A script with gaps.** An author's script that leaves goals open is recorded pending today.
  Returning its open goals as `Wants` does would let an author write the outline and a program
  the rest. Not proposed.
- **A theorem proved later.** A program proves in order (§4.3). Letting a statement stand as a
  recorded assumption and be discharged afterwards, as a function's obligations are, would let a
  program prove in any order. Not proposed; it changes what "pending" means for theorems.
- **Code past what a search finds.** The writer of a program's term (§4.7) refuses a
  primitive, a `let`, an `if` and a lambda. Nothing hands it one today.
- **Code for a module still open.** The scope a tree is read back in is kept when a module
  joins the session's (`loader.shard` `Loaded`: the prefix its names take and what its `use`
  lines opened). A module made in memory has none until it is closed, so a search over a session
  with an open module writes no code for that module's holes (`no_place`).
- **How the loader is divided.** It is 7,315 lines in one file. A separate decision; the move of
  choice 4 moves it whole.
- **A library of forms.** A program builds a declaration from lists and symbols by hand, and eight
  files of the toolchain and the search each recognise a `fn` form by its head symbol and take it
  apart themselves. Shared builders and readers for the forms would serve both, and `decl_source`
  (§4.7) would be one more user of the builders. Not in this interface.
- **Comments and layout.** A source tree holds neither. A program that reads an author's file and
  writes it back loses the comments, so a program does not rewrite an author's file: what it
  finds goes to the sidecar. The formatter keeps a tree of its own for this reason.

## 10. Choices: ruled and open

The owner's words for each ruling are in §12.

**1. Do `load` and `prove` become clients of the interface?**

- *No, the calls are added beside the loader.* The loader keeps choosing where a proof comes from
  by its mode. Smallest change. Two paths do the same thing, and the reader goes on calling the
  engine and the evaluator.
- *Yes, after the first outside consumer runs on the calls.* `load` and `prove` each become the
  loop of §5. The mode and `Producers` are deleted. `Added` gains a third answer, "this form
  imports a file not yet loaded", answered like `Wants`, so that a driver follows imports its own
  way. This reshapes the loader's main recursion; not sized.

**Ruled 2026-11-28: yes**, in that order. Until then the interface has one path for programs and
another for the toolchain's own commands, which is the condition this document exists to end.

**2. What replaces the text interface of tactic libraries?**

Today `(auto (tactic M.FN))` names a function of the loaded program; `prove` runs it in the
evaluator with the goal as text.

- *Keep it, and hand it source trees instead of bytes.* Small. With §4.7 the goal it is handed
  reads back. The library still cannot ask the environment for anything.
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

**Ruled 2026-11-28: linked provers.** The owner's reason: a prover is something run at build
time, and a builder made for a project scales, so the tactics run in the session that does the
building. The third option is not taken. The compile step is the first linked prover: its
prover is a library a project's own build program calls (`v3/compile/walk.shard`), so the first two costs of §8 are that program's, as the owner has since
ruled they are (§8.1, §8.2); its proofs are kept, each a term `term_source` wrote, which is
how the third is met (§8.3; `LAW.md` §6, 62). The x86 model's
library, the example's and the pin's follow, each with a program to be linked into, and the text
interface is deleted when the last has moved. What the source form `(auto (tactic M.FN))`
becomes is settled with the first of them.

**3. Comparisons through `Int.natAbs`.**

What stood when this was ruled, in three layers. The second and third are gone: see **Built**
below.

*The need.* A function that calls itself states a measure, a natural number that is less at each
such call, and owes a proof of that for each call. The toolchain counts in integers, so its
measures go through the absolute value, `Int.natAbs`: 435 measures in the tree do. Most are the
absolute value alone, or several parts compared in order. In 17 it stands under a sum or a
product, as in `(measure (* 2 (Int.natAbs (+ fuel 1))))`, whose call with `(- fuel 1)` owes
`2·|fuel − 1 + 1| < 2·|fuel + 1|`, given that `fuel` is not negative.

*The gap.* `arith`, the step that closes comparisons of sums and multiples, took
`(Int.natAbs X)` for a number it knew nothing of. It has a table of what such terms bring — a
natural number read as an integer is not negative; `x / k` lies between two bounds — and
`Int.natAbs` was not in it. Written proofs get round this with one lemma, "if `0 ≤ a < b` then
`|a| < |b|`", applied before `arith` (361 proofs) or handed to it as a fact (10). The lemma fits
a goal that compares two absolute values and nothing else.

*The workaround, and how it was made.* Where the absolute value stood under arithmetic, the
engine collected every `Int.natAbs` term of the goal, supposed of each pair that one is less
than the other, proved the suppositions that hold by that lemma, each as a `have`, and called
`arith` with them among the hypotheses. To collect the terms it printed the goal, parsed the
print, looked in the parsed tree for the symbol `Int.natAbs`, and repaired the print's missing
structure name by assuming `PProd`. A supposition that did not read back was dropped and
nothing said so.

Options:

- *`arith` learns `Int.natAbs`.* One more row in its table: `X ≤ |X|` and `−X ≤ |X|` always;
  `|X| = X` where its other rows give `0 ≤ X`, and `|X| = −X` where they give `X ≤ 0`. The
  lemmas are in Lean's library, and Lean's own procedure for such arithmetic, `omega`, settles
  the sign by a case split (`Int.natAbs_dichotomy`). The obligation above is then one `arith`.
  The engine's collecting, supposing and `have` lines go, 135 lines with the print and parse;
  a written proof may drop the lemma and need not. The cost is inside `arith`: the question of
  the sign is a second run of itself, and the certificate a script stores has to record it.
  Not sized.
- *Keep the workaround, collecting from the checked term*, each term written by `term_source`
  (§4.7). The print and parse go. The gap and the supposing of pairs stay, and stored scripts
  spell the terms out.
- *A step that collects and supposes when replayed.* The workaround moved into the language, for
  one family of facts.

**Ruled 2026-11-28: the first.** The other two repair the third layer and leave the first, which
is the cause. The workaround serves 17 measures today, so nothing waits on this.

**Built** (`arith.shard`, "what an absolute value brings"; `LANGUAGE.md` "`arith`"). The
engine's collecting, supposing and `have` lines are deleted, 135 lines, and its measure is what
it was: 207 of the 224 descent obligations of the three closures. Two things are not as the
option was written. The sign is not held in the certificate: it is found again, by the
elimination, at each replay that reaches it. And nothing splits a case: where the rows do not
settle a sign, `arith` refuses (`DECISIONS.md`, "The toolchain as a library").

**4. Is the interface enforced, or stated?**

- *Stated here only.* Callers are trusted to keep to the listed calls.
- *A view file, as K has.* A file outside the directory that imports anything but the view is
  refused by the loader (`private_module`). The files behind a view stand in one directory and
  are one module, with one space of names.

It also decides what §8.1 can say. With a view, "this program reaches the toolchain only through
the interface" is something the loader checks. Without one it is a promise.

**The owner's direction, 2026-11-28: the view now, if practical.** A trial in a scratch copy
said it is, and the move was then made in the tree as the trial made it, with the public data
in `v3/ast/` (point 1 below).

*The move, as tried.* By script: 37 files into `v3/meta/` as one module of 43,900 lines and
3,712 names, the search's four library files among them; the four programs that declare `main`
into `v3/meta/prog/`; 15 test files into `v3/meta/test/`. 55 `import` lines, 470 `use` lines and
one qualified name were re-spelled, and 131 paths in 34 shell scripts. `v3/kernel/` kept K, the
eleven data files K imports, K's own driver, and three files of public vocabulary (`sexpr`,
`prog`, `base`). One fix was made by hand: a pattern variable named like a function of another
file, which the move puts in the same module (`tele`, two places).

*What ran.*

| check | result |
|---|---|
| every root of the build read by the Rust evaluator | 30 of 30, each with the program text it had before the move |
| the loader built from the moved tree | built; it reads its own source unchecked in 10 s, as before |
| its checked load of its own source | clean in 258 s at 10.9 GB; before the move 259 s at 10.6 GB |
| every root of the build loaded checked (`toolchain_check.sh`) | 30 roots, 160,285 declarations, none refused |
| the loader's pins and tests, built and run | `loader_pins_test` (383 pins), `reader_pins_test`, `loader_test`: no failure |
| nine shell tests of the suite | the counts of the recorded run, none failed |
| a program outside, importing the view | checked against the view alone in 3 s; runs on both engines |
| the same program importing a private file | refused: `private_module` |
| the directory's own check, and the link | clean in 247 s; the program's declarations accepted by K with the implementation in the parameter's place |

Not run: the other 26 binaries, the whole suite on both engines, CI.

*What the move has to settle*, each found by the trial:

1. **Public types stand outside the directory.** Whatever lies under a sealed directory is
   private, at any depth. A type that a consumer builds or matches on — `SExpr`, the program
   trees, and later a proof step, a record — stands in a plain file outside, as K's data files
   do. **Ruled 2026-11-28: a directory of their own**, `v3/ast/` (the name is the agent's): the
   source tree with its reader and writer, the program trees with the registry of operators, the
   base definitions. `v3/kernel/` keeps K and the data types K is written over, which is what
   `LAW.md` §4 counts as the trust core. Each step of §11 that offers a type moves it out of its
   private file into `v3/ast/`.
2. **Four functions are named like their file** (`elab`, `ev`, `unify`, `inhabit`). The program
   dump then names them `anon`, and the parity test's check of one name to a function fails on 13
   roots. Settled: the dump's rule changed, in both engines — a head keeps its last component.
3. **The loader refused two view directories as roots in one of their two orders**
   (`duplicate_name: kernel.k.CheckedEnv` with `v3/meta` before `v3/kernel/k`). The cause was
   wider: any file a directory's implementation imports could not be loaded after that directory.
   Settled: such a file loads in either order (`LANGUAGE.md`, Views; `DECISIONS.md`, Files,
   modules and views).
4. **A load is checked or unchecked as a whole.** A checked program that links `v3/meta` has the
   implementation checked again, four minutes. A builder made for a project (choice 2) needs the
   implementation linked as already checked. The toolchain's own programs do not: they are read
   unchecked, as now.
5. **One space of names.** A pattern variable may not be named like a function of its module,
   and the module is now 3,712 names. One clash in 43,900 lines today.

**Ruled 2026-11-28: the move is made now**, as a step of its own before step 2 of §11, and the
greater part of this migration is to stand before work on the `compiler` branch resumes on top
of it.

**5. Are the trees written to source trees, or straight to text? (§4.7)**

That every tree can be written back, properly and in this library, is the owner's direction
(§12). Its shape is open.

- *Each tree straight to text.* What the seven printers do. A program that wants the answer as a
  value parses the text, which is the hop this document removes.
- *Each tree to a source tree, and one function from a source tree to text.* Escaping and layout
  are in one place. The read-back check compares trees and parses nothing. Found code as an
  answer and the same code in a message are one function's work.

**Ruled 2026-11-28: the second**, in the two grades of §4.7: exact, which refuses what it cannot
write, for what is handed on or kept; shown, which always answers and marks what it could not
write, for people.

## 11. Order of work

Each step lands with the text hop it replaces deleted, and with its gate.

1. The view (choice 4): the facilities moved to `v3/meta/` behind a view, as the trial did it, with
   the five points the trial found settled. Gate: both runs of the suite unchanged.
2. The calls that exist, called from outside the toolchain: `step`, `run_script`, `goal_open`,
   §4.5. The second entries for `exact`, `apply`, `have` and `rw`. `source_text` and `term_source`
   (§4.7). Choice 3, as ruled, with the print and parse in `abs_facts` deleted. Gate: the proof
   tests; the engine's measure (193 of 210) no lower; the read-back test over the goals the
   proof tests meet. Done: the measure is 207 of 224 on the tree as it stands, before and
   after.
3. `module_open`, `add`, `Wants`, `theorem_close` (§4.2, §4.3). Gate: the loader pins unchanged; a
   new test program that builds and proves a module in memory. Done
   (`v3/examples/prover/module_test.shard`).
4. `code_source`, and the search answers with source trees. Gate: `find_test`. Done: its
   records are what they were, byte for byte, and one problem was added for the refusal.
5. The compile step moves onto 2 and 3: the first linked prover. Done
   for seven programs: each one's build program (`v3/compile/NAME_build.shard`) hands a kit to
   a library that builds its claim in memory and answers each `auto` by a walk over the code
   (`v3/compile/claim_build.shard`, `walk.shard`); `v3/compile/test/claim_build.sh`.
6. `load` and `prove` become clients (choice 1) and leave the directory behind the view.
   Done: the link closes a client's loop that is defined by a measure
   (`v3/pins/loader/view_link_measured`); the loader's reading is flat — a need where a form
   imports, `mod_follow` the build's loop over needs — and one chain of stages reads a file
   and a module in memory, every record of the suite what it was; the implementation's
   check of a directory is such a reading too, run a step at a time in its fork and stopped
   at an import (`ck_run`, `check_follow`); in a build a file's `auto` — a theorem's, an
   obligation's, a requirement's in an implementation — is a question, and the two loops
   answer it from the sidecar (`asked_sided`); the reader answers no `auto`, has no
   `Producers` and no mode that names a prover, and imports neither the engine nor the
   evaluator; `Added` has its third answer, `Needs`, and the view offers a file and a
   directory's check as readings a program holds, the answers by script and from the sidecar,
   the engine, the tactic libraries' runner and the sidecar's text; and `prove` is
   `v3/tools/prove.shard`, a program on the view whose every record and sidecar is what the
   command inside the directory wrote; and `load` is `v3/tools/load.shard`, on the view's
   `load_file` with the flags of a load and what follows one as calls.
7. Messages in one notation: `term_show`, `goal_show`, `code_show`; the goal display and the
   refusals that print through `show_expr` moved onto them; a run that stops shows its term. The
   pins that state a message's text change with the notation; they have not been counted.
   Done ahead of the rest, for whoever writes a linked prover: `term_show` and `goal_show`, in
   the view (`prover_test`). The toolchain's own messages have not moved.
8. The tactic libraries of the tree become linked provers (choice 2), the x86 model's first, and
   the text interface is deleted. `decl_source` and `write_file` with the first program that
   writes declarations to be kept.

## 12. The owner's words

Ruling 31, with its words, is recorded in `LAW.md` §6. Given in the main session on 2026-11-27, after the agent had advised the compile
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

On whose word the verdict of a project's build is, 2026-11-29, in the compile session — `LAW.md`
§6 ruling 35, relayed here by that session, which had put the main
session's way to them beside its own (the build's product as checked terms that the stock `load`
checks again):

> On the subject of the claim verdict: the way I see it, a check binary as a verified refinement
> of the kernel sources is the highest trust verifier we can produce with the current toolchain
> design. A hypothetical future project using shard can, of course, emit enough payload for said
> checker binary to produce a verdict over the entire program refinement, validating that
> requirements and refinements all hold as promised. Most projects, I suspect, won't need
> anywhere near that rigor. Allowing the build system to be completely managed by the project
> itself means it is able to establish its own requirements on what check tasks are necessary or
> not.

On reading this document, 2026-11-28, the direction §4.7 answers:

> Reading through META.md myself, in section 3, I think it would be useful to have
> implementations for going back from each level of term (SExpr, Expr, ETerm, Prog) back to text.
> The evaluator complaining about something, a searcher returning something, and many other
> situations will want it to be available. It would be better for that to be done right in meta/
> -- including any special cases or apis needed when not enough information is present.

On the choices of §10, 2026-11-28. Choices 1 and 5 were agreed in a line each, without reasons
given; choice 2 with its reason; choice 3 was sent back with a question, when it offered only
the second and third of its present options; choice 4 is a direction, on a condition:

> 1: agreed with yes, 2: agreed with linked -- keeping it a build-time runnable fits. Building a
> dedicated builder for a project seeems to be a scalable solution, so expecting the tactics to
> run in the execution session that is doing the compilation is sane; 3: this sounds poorly
> designed. Can you share more context about what is happening there?; 4: I would aim for the
> view file now if practical, 5: agreed with your lean

And after that account, the same day:

> 3: yes, the first. 4: let's start with the scratch trial

On the trial's report, asked whether the move is made now and where public data files stand:

> 1: now, and wait on telling the compiler until I say. I want us to finish the majority of this
> migration before compiler work resumes on top of it. 2: a directory of their own
