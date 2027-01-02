# Writing shard

An ordinary program is a `.shard` file under a package root (`v3` here), written over the types of
the standard library (`v3/std`) and of Lean's library `Init`. The library owns the definitions a
program runs and is to own all of them in time: text and bytes are its own today, its list is
built and the tree's programs do not run on it yet (section 14),
and the rest is still Init's — the reference the library is proven against, which every load
reads from a pinned export today. A program's functions run, and
most of them are also definitions in the logic, so theorems can be stated about them. The forms
below are copied from files of the tree; where a table names no file, the form was run as written.
The system's own code under `v3/kernel`, `v3/ast` and `v3/meta` is written the same way; nearly
all of its functions are definitions in the logic (`LANGUAGE.md`, "Toolchain files and ordinary
files", has the count). Section 8 shows how to call it.

## 1. A file

A file is the module named by its path from the root: `v3/examples/calc/calc_show.shard` is
`examples.calc.calc_show` and declares `examples.calc.calc_show.valI`. Directives act on the rest
of the file, in order. Abridged from that file:

```
(import "calc.shard")                 ; a file, relative to this one
(import "../../std/init_list.shard")
(use Init Int List)                   ; the names of Lean's library these lines cite bare
(use examples.calc.calc)              ; open a module's names
(use std.init_list)
(use Init.List cons nil)              ; open two names of Init's List

(fn valI_go ((ds (List Int)) (acc Int)) Int
  (measure (struct ds))
  (match ds
    (nil acc)
    ((cons d rest) (valI_go rest (+ (* 10 acc) d)))))
(fn valI ((ds (List Int))) Int (valI_go ds 0))
(theorem valI_snoc ((ds (List Int)) (d Int))
  (= (valI (List.append ds (cons d nil))) (+ (* 10 (valI ds)) d))
  (by (unfold valI) (exact (valI_go_snoc ds d 0))))
```

A theorem's proof is `(exact TERM)`, `(by STEP…)`, `auto` or `sorry`. A function may call one
declared later in the file; a theorem cites only what stands above it.

## 2. Imports

| form | effect |
|---|---|
| `(import "FILE")` | loads the file once and makes its declarations citable by their full names; opens nothing |
| `(import "DIR")` | the same for a directory that has a view (section 8) |

Today every file sees Lean's library `Init` with no import — every load still reads its export,
for the language's own forms and for the types the library does not yet own —, and a file's
lines say which of its names are
open (`LANGUAGE.md`, "`Init`"). A name of it is cited in full from anywhere,
`Init.Nat.add_comm`, or bare under a `use` of `Init` that names its first component:
`(use Init Nat List Eq)` opens `Nat`, `Nat.succ`, `Nat.add_comm`, `List.length`, `Eq.refl`.
WRITE THE LINE, AND KEEP IT EXACT: the first components the file cites bare, in order of
their bytes, and no others. A bare name no line opens is refused with what to write:

```
READ-ERROR FILE unknown_constant: Nat: a name of Lean's library, which no line of this file
opens — write Init.Nat, or open it: (use Init Nat)
```

The numerals, `(= a b)`, `(+ a b)`, `(if …)`, `(match …)` and `(list …)` need no line. An
item nothing in the file needs is reported, `UNUSED M use=Init(ITEM)`: delete it. The loader
fetches from the export only what the file cites and what the toolchain builds on, so a lemma
anywhere in Init is cited by its name and nothing else; section 15 shows how to find a
lemma's name. Init's lemmas are for the types still Init's: a fact about a type of the
library's own is a requirement of its view (section 14). An `(import Init)` line is refused
with what to do:

```
LOAD-ERROR FILE bad_import: (import Init): Lean's library is no file and needs no import —
cite a name of it in full, Init.NAME, or open the names the file cites: (use Init NAME…)
```

A name of the file can meet one of Init's that a line opens, and the two are refused, never
chosen between: a function `lex` beside `(use Init.List)` is `ambiguous_name: lex: M.lex and
List.lex`. Give the function another name (`tokenize` in `v3/examples/calc/calc.shard`), or
open less.

## 3. Opening names

| form | opens |
|---|---|
| `(use std.host)` | every name of module `std.host`: `print_line` for `std.host.print_line` |
| `(use Init Nat List)` | the names of Lean's library whose first component is `Nat` or `List`: `Nat`, `Nat.succ`, `List.length` |
| `(use Init.List)` | Init's `List` namespace: `cons`, `nil` |
| `(use Init.List cons nil)` | those two names only |
| `(use std.list)`, `(use std.list.List cons nil)` | the library's `List` with its functions, and its two constructors: a file opens this list or Lean's, never both (section 14) |
| `(use Init.Bool)` | `true` and `false`; without it they are written `Bool.true`, `Bool.false` |
| `(use examples.calc.calc_app.Action)` | the constructors of a type declared in another file |

A `type` opens its own constructors for the rest of its own file. `(use MODULE)` opens a module's
functions and types, not the constructors of its types: those take the last row's form. A bare
name two opened prefixes declare is refused `ambiguous_name`, and one Init also has may be read as
Init's: write the full name (`Exp.Add` in `v3/examples/calc/calc_spec.shard`, where `Add` alone is
a class of Init).

## 4. Types

| form | example | gives |
|---|---|---|
| `type` | `(type Token (TNum Int) (TPlus) (TMinus) (TBad))` (`v3/examples/calc/calc.shard`) | constructors with positional fields; `(type (Step S A) (Step S A))` takes parameters |
| `record` | `(record Mem (rep (Map Nat)))` (`v3/std/mem.shard`) | the constructor `MkMem`, an accessor `Mem.rep`, an updater `Mem.with_rep`; `(make Mem (rep …))` builds, `(with Mem m (rep …))` updates |
| `structure` | `(structure Monoid ((a Type)) (op (-> a a a)) (unit a) (op_assoc (forall …)) …)` (`v3/examples/template/package.shard`) | fields that may be functions or proofs; `Monoid.mk`, `Monoid.op` |

Values that run include `Nat`, `Int`, `Bool`, `List`, `Option`, `Prod`, the library's `String`
and `Char`, its `UInt8` and `ByteArray` (`v3/std/uint`, `v3/std/bytearray`; section 14), `Fin`,
`Subtype` and the program's own types. A string literal is a
`String` (`v3/std/string`, which a file that holds a literal is given without an import); its bytes
are `(String.toUTF8 s)`, a run of the library's bytes. A text is written by `(print_line s w)`
and a run of bytes by `(write_bytes b w)` (`v3/std/host.shard`; section 14 lists the library's
functions). A proof field or argument is erased: `(Fin.mk i h)` runs as `i`
(`v3/examples/path/path.shard`).

## 5. Functions, and what makes one a definition

`(fn NAME (BINDERS) RESULT BODY)`. The body is built from calls, `match`, `if`, `let`, numerals and
`(dif h COND THEN ELSE)`, an `if` whose branches may use the proof `h`. A type parameter is a binder
`(T Type)` that calls do not write. A function of no parameters, `(fn sorted_nil () Sorted …)`
(`v3/std/init_list.shard`), is called by its name alone, `sorted_nil`; `(sorted_nil)` is accepted too.

The operators `+ * = < <=` work at `Nat` and `Int`; `-` at `Nat` stops at zero; `/` and `mod` are
total (`(/ 7 0)` is 0, `(mod 7 0)` is 7); `and`, `or`, `not` are for `Bool`. A comparison is a
`Bool` where the result is one (`is_ws` in
`v3/examples/calc/calc.shard`); the other spelling in the tree is `(if (= n 0) true false)`
(`is_zero` in `v3/tools/shardfmt/print/cst.shard`), where the bare `true` and `false` need
`(use Init.Bool)`. Test a `Bool` or a comparison with `if` and take any other value apart with
`match`. An `if` on a value of another two-constructor type (`Option`, `List`, a type of the
program) is accepted too, and takes the then-branch on the second constructor (`some`, `cons`),
under `--run` and in a native binary alike. A `Nat` is taken apart by numeral rows,
`(match n (0 A) (1 B) (_ C))`, or by `if`: the patterns `Nat.zero` and `(Nat.succ k)` are refused
in a `fn`.

The loader records what each function became:

| record | meaning |
|---|---|
| `DEFINE F equations=F.eq_1,…` | a definition in the logic, with its equations as theorems |
| `DEFINE F … pending=F`, `PENDING F measure` | defined, resting on obligations not yet proven (section 6) |
| `TEMPLATE F static=f equations=…` | a function with a function-typed binder: defined once, compiled per use |
| `RUNNABLE fn F why=REASON` | a program with no definition; a theorem that cites it is refused `unknown_constant` |
| `REFUSE F REASON: MESSAGE` | it should be a definition and is not; the load fails |

A function is a definition when every type and callee it names has a meaning
in the logic, and it either does not call itself or says how it recurses. A call to an `extern` is
no obstacle. The equations are what proofs use: one per case of the leading `match` on a parameter
(`perform.eq_1` to `perform.eq_3` in `v3/examples/calc/calc_bin.shard`), otherwise one for the body
(`main.eq_1`). A lambda may appear only as the function argument of a template, and states its
result there as a `fn` does:
`(List.map (fun ((x Int)) Int (+ x n)) xs)` (`v3/examples/template/add_offset.shard`).

## 6. Recursion and measures

| the function | write | owes |
|---|---|---|
| calls itself on a piece of a parameter | `(measure (struct xs))` | nothing |
| calls itself on something smaller by a count | `(measure N)`, `N` a `Nat` expression over the parameters | one fact per self-call |
| is one of several that call each other | `(measure N)` on every one | one fact per call between them |

Each owed fact is an obligation `F.dec_K`. It says the callee's measure at its arguments is below
the caller's at its parameters, under everything known at the call. The numbers follow the loader's
walk of the body, which is not always the source's order: in `em_list` of the file below, `dec_1`
is the call in the last `else` and `dec_2` the call in the first `then`. Until it is proven the
records say `PARAM F.dec_K obligation` and `PENDING F measure`; a proof is
`(fulfills F.dec_K PROOF)` and gives `DISCHARGE F.dec_K proved`. The simplest case counts down
(`v3/std/mem.shard`):

```
(fn load_le ((w Nat) (m Mem) (a Nat)) Nat
  (measure w)
  (if (= w 0) 0 (+ (mem_get m a) (* 256 (load_le (- w 1) m (+ a 1))))))
(fulfills load_le.dec_1 (by (intro p h) (exact (Nat.sub_one_lt h))))
```

`Nat.sub_one_lt` is Init's lemma. A count-down by another step, or by division, is closed by the two
`apply` rows of section 10; `(arith)` alone does not close them.

**Functions that call each other** are found by the loader; there is no form that declares them.
They are settled when the last one is read, so their `fulfills` lines, their callers' theorems and
anything citing their equations stand below it. The recipe, on the formatter's width probe
(`v3/tools/shardfmt/print/layout.shard`):

```
(fn flat_w ((n CNode) (b Nat)) (Option Nat)
  (measure (CNode.size n))
  (match n
    …
    ((CQuote m)
     (match (fit b 1)
       (none none)
       ((some b1) (flat_w m b1))))
    …))
(fn flat_items_w ((ns (List CNode)) (b Nat)) (Option Nat) (measure (List_CNode.size ns)) …)
(fulfills flat_w.dec_1 (by (intro n b m h b1 h2) (rw h) (rw CNode.size.eq_3) (arith)))
```

1. Give each function a measure. Where a function hands its argument on unchanged, add a rank:
   `em_if` calls `em_head` on the same list, so their measures are three times the list's size plus
   2 and plus 1. Write the product as a sum, `(+ s (+ s s))`.
2. Leave it to the engine first: `(fulfills F.dec_K auto)`, then `prove` on the file
   (`LANGUAGE.md` "`prove`"). It closes the usual ones — a derived size, a list's length, an
   integer through `Int.natAbs`, fuel, a weight, two parts in order
   (v3/examples/auto/descent.shard has one of each) — and writes the blocks beside the file,
   where a load replays them. One it leaves is `PENDING F.dec_K.proof auto_unsolved …` with
   its statement, and is written by hand as below: it needs a fact about a helper's result
   (step 6), a case split, or a `reduce` first.
3. Read the obligation: `(fulfills F.dec_K (by sorry))` prints it and lets the load go on —
   `PENDING F.dec_K.proof sorry goals=1 [⊢ (forall ((n Nat)) (-> (Not (< n 2)) (< (Nat.sub n 2)
   n)))]`. A step that fails prints its goal too (`step N: MESSAGE — the goal: GOAL`), so
   `(by (arith))` shows the same statement, but as a `READ-ERROR`, which ends the file's reading.
4. Introduce its variables in order: the function's parameters; then, for each `match` arm the
   call stands under, the arm's variables and the equation `SCRUTINEE = PATTERN` (`m` and `h`
   above, then `b1` and `h2`); for each `if`, the branch's condition (`c` in `flat_w.dec_2`); for
   a wildcard arm, one variable and its equation. A `let` takes no name.
5. `(rw h)` turns the parameter into the pattern, `(rw T.size.eq_K)` opens the size at the K-th
   constructor, and `(arith)` closes the comparison, which is then linear in the sizes.
6. Where the argument is a list a helper returned, prove once that the helper returns no more than
   it was given and pass the fact: `(arith (drop_blanks_le rest) (em_keep_rest … h))` (`em_head`).

A function that only calls itself states its obligations over its parameter when it has one, and
over one tuple `p` when it has several (`load_le` above).

## 7. Deriving a size

`(derive CNode size)` after the type declares `CNode.size` and, because `CNode` holds a
`(List CNode)`, `List_CNode.size` (`v3/tools/shardfmt/print/cst.shard`). A constructor's size is 1
plus the sizes of its recursive fields; the equations are `T.size.eq_K` in constructor order,
`List_T.size.eq_1` (nil is 1) and `List_T.size.eq_2` (cons is `1 + (size h + size t)`). The sizes
have no program; a measure may cite them, and the function still runs. This is the way to recurse
from a value into children it holds in a `List`, where structural recursion does not reach. A
function that only walks the list by its tail still says `(measure (struct ns))` (`em_keep`).

## 8. A module behind a view

A directory `D/` with a *view* `D/mod.req.shard` is a module, and the view is its spec: the
types, signatures and requirements it declares, and what it states in full (below). A consumer
knows the module by its view alone: the implementation is hidden from a consumer's proofs and
may change freely, and a change of the view reaches its consumers. A signature reads
`(sig fn reads_same ((a ByteArray) (b ByteArray)) Bool)` (`v3/tools/shardfmt/reads/mod.req.shard`).
The implementation is `D/D.shard`; it may import the toolchain's public files, whose lists
are the library's (`v3/std/list`) and whose options are Init's
(`v3/tools/shardfmt/reads/reads.shard` imports the source reader, `v3/ast/sexpr.shard`). A
consumer writes `(import "reads") (use tools.shardfmt.reads)` and sees `reads_same` as an opaque
function: its own functions are definitions, and its theorems hold for any implementation, one
that has no meaning in the logic among them. Files
inside `D/` are private, and so is a directory with a view nested inside `D/`; importing one from
outside is refused `private_module`. A run and a build name no directory: the implementation
behind each view the program reaches is checked and linked by the loader itself (section 13). A
load given the directory after the root file checks the implementation and prints its records:
`DISCHARGE D.f fn` for a function that is a program only and `DISCHARGE D.f defined` where
the implementation is itself a definition (`tools.shardfmt.print.print`). A view may also state
`(sig type T)` and `(requirement NAME (BINDERS) STATEMENT)`, proven in the implementation by
`(fulfills NAME …)` (`v3/pins/loader/view_basic`). The implementation of a `sig type` is a `type`
or a `structure`; a structure with a proof field makes it a type that holds an invariant, which a
consumer's proof has from a requirement and never from the structure
(`v3/pins/loader/view_invariant`).

What a view states in full (`def`, `structure`, `type`, `inductive`, `fn`) is what its
statements are written over, and a consumer's proof unfolds it. A view's `def` has no program
for a consumer — its `realize` stands in the implementation, and a consumer's function that
calls one is refused `no_realization`. A function meant to be run is one of two things. It
is a `fn` STATED IN FULL where its text is the promise: a consumer's program takes it as
written and K computes with it. A function that takes a function has to be, since each
consumer makes its own instance from the view's text (`List.map` in `v3/std/list`). Else it
is a SIGNATURE WITH REQUIREMENTS that say what it answers, its implementation hidden and
free to change (`(sig fn Char.isDigit ((c Char)) Bool)` with `Char.isDigit_is` in
`v3/std/string`; `List.length` with `List.length_nil` and `List.length_cons` in
`v3/std/list`, where the implementation is a loop). A
structure the view states in full is built and taken apart by a consumer as any is, its
proof field erased in the program. And a fact the implementation needs is a `requirement`
it fulfills, never a `theorem` of the view: the check of an implementation does not hold
the view's theorems (`OPEN.md` §1).

Two things to keep to where a view states a function in full. ORDER: it stands below the
signatures it calls, and above the signature of a function of the implementation that calls
it — the check reads the view in order and the implementation up to each signature, so the
library's list states its six functions above its signatures. And NAMES: in a view's text,
cite the view's own functions so that no constructor of the implementation can answer them.
The check reads the view's text a second time beside the implementation, where a bare
`(leaf)` at a type whose implementation has a constructor `leaf` is that constructor and not
the view's function; a text that reads there as another declaration fails the check,
`impl_view_reading` (`v3/pins/loader/view_def_reading`). Write the function's name in full
in the view, or give the implementation's constructors other names than the view's
functions (`LANGUAGE.md`, "Checking an implementation").

## 9. A binary and its contract: the older path

This section describes THE OLDER PATH for effects: the seven host calls (`extern`s of
`v3/std/host.shard`), axioms about them, and the `bin` form. The toolchain's own programs,
`calc` and `shardfmt` still stand on it. It is frozen — no host function is added and no
contract is added on axioms — and it goes in an arc of its own (`LAW.md` rule 10 and §6, 70).
A new proven program reaches the outside through the kernel's view at the level of system
calls (`v3/os/world`), with the platform's functions ordinary libraries over it
(`v3/os/write.shard`, `read.shard`, `whole.shard`): what a call does there is a law proven of
the machine's model, with no axiom, and the program's executable is made by a build program of
its own over the compile system's libraries, as those of `v3/compile/examples` are
(`COMPILE.md`; `v3/os/README.md`). An engine does not yet run a program on the kernel's view:
under `--run` and in a binary of `v3/build.sh` (section 13) a program's effects are the host
file's calls.

The program is a `main` that takes the `World` last and returns it, over the host calls of
`v3/std/host.shard` — its functions over the library's types (`print_line`, `write_bytes`,
`args_bytes`; section 14), each a function over an extern —; each call's result `World` goes
into the next call. Where a proof is to follow, write the calls nested,
`(write_line B (write A w))`. A `let` chain,
`(let ((w1 (write A w))) (write_line B w1))`, runs the same, but the rewriting steps do not reach
under a `let`, and the proof must first restate the goal with the calls nested (section 10).

The contract stands in a file of its own beside the program. `v3/build.sh` is given the program's
file, the one that declares `main`; it never reads the `bin` form, and given the contract's file
it fails with `EMIT: no fn MODULE.main to start from`. That the binary is the program the contract
speaks of rests on building it from the file the contract imports. The contract
(`v3/examples/calc/calc_bin.shard`; abridged here from `v3/tools/shardfmt/shardfmt_bin.shard`):

```
(trusts write_reads write_output exit_exit …)
(opaque w_output ((w World)) (List (List Nat)) nil)           ; an observable: never unfolded
(axiom write_output ((bs (List Nat)) (w World))               ; what one host call does to it
  (= (w_output (write bs w)) (List.append (w_output w) (cons bs nil))))
(axiom read_file_output ((p (List Nat)) (w World) (r (Option (List Nat))) (w1 World))
  (-> (= (read_file p w) (Prod.mk r w1)) (= (w_output w1) (w_output w))))
(fn run_ok ((reads …) (outs (List (List Nat))) (ex (Option Int))) Bool …)
(theorem fmt_main_contract ((w World))
  (-> (= (w_reads w) nil)
    (-> (= (w_output w) nil)
      (= (run_ok (w_reads (main w)) (w_output (main w)) (w_exit (main w))) true)))
  (by …))
(bin shardfmt (entry main) (externs get_args read_file write exit)
  (trusts …) (requires fmt_gate fmt_main_contract))
```

- **Observables** are opaque constants over the `World`: what was written, read, and the exit,
  each on the plain data an extern hands and takes — a chunk written is a list of naturals.
- **Axioms about host calls**, one per call and observable the proof uses, each stated of an
  extern as the host file declares it. A call that returns a pair takes the premise form of
  `read_file_output`. Every axiom is named in the file's `(trusts …)`
  and in the bin's. `v3/examples/calc/calc_bin_model.shard` proves calc's nine on a model host.
  The program calls the host file's functions over the library's types, and a proof opens each
  by its equation to reach the extern: `(rw write_bytes.eq_1)`, `(rw args_bytes.eq_1)`. That
  is this path's alone — the host file is a plain file still —, and nothing new is proven so:
  a proof about a module of the library rests on its view's requirements (section 14).
- **Requirements** speak of `main`'s observables only. The formatter states its contract as a
  function into `Bool` over the three observables and proves it `true`: every case of a run has an
  answer, and the proof walks the program's cases once, a lemma per function. It speaks of the
  run made of the numbers read (`ByteArray.ofNats`) and of the numbers of the text written
  (`ByteArray.toNats`), each with the crossing between the host's list and the library's
  where the statement names what the host is handed (`List.ofInit`, `List.toInit`; section
  14). Calc states equations.
- The loader checks that every function uses each `World` at most once (`THREAD F ok`), that
  `externs` lists every host call `main` reaches, each an extern that takes the `World` last,
  and that the requirements rest on no axiom outside `trusts` and Lean's own. A clean load
  prints `BIN tools.shardfmt.shardfmt_bin.shardfmt entry tools.shardfmt.shardfmt.main externs 4
  trusts 9 requires 2/2`.

## 10. Proof steps that work

| to | write | in |
|---|---|---|
| open a function | `(rw main.eq_1)` or `(unfold valI)` | `calc_bin.shard`, `calc_show.shard` |
| compute both sides | `(reduce) rfl`; one side `(reduce lhs)` | `calc_reconcile_tests.shard` |
| split on a call's result and keep the equation | `(cases (get_args w) hg ((Prod.mk (lines w1) STEP…)))`, once `(rw args_bytes.eq_1)` has opened the host file's function to its extern (the older path, section 9: nothing new is proven so); then `(reduce)` fires the match; where the call also stands under the match, `(reduce) (rw hr) (reduce)` | `calc_bin.shard`; `shardfmt_bin.shard` `fmt_gate` |
| split an `if` on a comparison | `(cases (Nat.decEq k 0) ((isFalse (h) (rw (if_neg h)) …) (isTrue (h) (rw (if_pos h)) …)))` | `layout.shard` `em_keep_le` |
| induct with another variable free | put `(forall ((acc Int)) …)` in the statement; `(induction ds ((nil () (intro acc) …) (cons (x r ih) (intro acc) … (rw (ih …)) …)))` | `calc_show.shard` |
| induct on a measure | `(wf n (Int.natAbs n) ih STEP…)` | `calc_show.shard` `show_correct` |
| close linear arithmetic | `(arith)`; with facts `(arith (strip_le a))` | `pins/loader/derive_size_plain` |
| use a lemma with premises | `(apply (natAbs_lt a b) (arith) (arith))` | `calc_show.shard` |
| rewrite by several rules | `(simp_only emitted_eq_spec next_state_eq_spec ih)` | `calc_app_trace.shard` |
| reason about a `main` written as a `let` chain | restate the goal with the calls nested, `(show (= (w_output (write_line B (write A w))) …))`, then `(simp_only write_line_output write_output)`. After `(rw main.eq_1)` the `let`s remain and no rule rewrites under them (`simp_no_progress`); `(reduce)` removes them but also computes every closed argument | — |
| close `n - k < n` in a decrease proof, `k` a positive numeral | `(apply Nat.sub_lt (arith) (decide))`: `(arith)` proves `0 < n` from the branch's condition, `(decide)` proves `0 < k` | — |
| close `n / k < n`, `k` a numeral above 1 | `(apply Nat.div_lt_self (arith) (decide))`: `0 < n`, then `1 < k` | — |
| use a truncated subtraction in arithmetic, where `(- n 2)` is an atom to `arith` | `(have hs (= (+ (- n 2) 2) n) (apply Nat.sub_add_cancel (arith)))`, then `(arith FACT… hs)` | — |
| find a lemma of Init and read its statement | section 15 | |
| leave a part of a function to be found | `(hole NAME)` in its body, then `find`: section 16 | `search/test/tasks/holes.shard` |
| give a witness; open one | `(apply (Exists.intro W) ((exact h)))`; `(cases h ((intro (x hx) STEP…)))` | `models/x86/exit42.shard`; `models/x86/laws.shard` `reaches_step` |
| restate the goal, then rewrite backwards | `(show G) (rw (<- h))` | `layout.shard` `opt_trail_rest` |
| run a function over given facts | `(reduce lhs (using hb h))`; with a lemma given its premise, `(reduce lhs (using (if_pos h)))` | `pins/loader/reduce_using` |
| leave a goal open, or hand it to the search | `sorry`: the theorem is `PENDING NAME sorry` and admits nothing; as a step, `(by … sorry)` also prints the goal it stands at. `auto`: `prove.shard` writes the steps into `FILE.auto.shard`; it works for a `theorem` and for a function's obligation, `(fulfills F.dec_K auto)`. Inside the implementation of a view too, a requirement's `fulfills` among them: give `prove` the directory, and the sidecar is `D/D.auto.shard` | `pins/loader/by_sorry`; `examples/auto`; `pins/loader/auto_fulfills`, `auto_impl` |

## 11. What goes wrong

| the loader or the build says | because | do |
|---|---|---|
| `RUNNABLE fn F why=group_measure` | functions call each other and one has no `(measure N)`; a `struct` clause does not count | a `Nat` measure on every one |
| `RUNNABLE fn F why=group_shape` | such a function has a type parameter, or a result type over its parameters | make it specific |
| `RUNNABLE fn F why=measure_type` | the measure is an `Int` | `(measure (Int.natAbs n))` (`calc_show.shard`) |
| `RUNNABLE fn F why=callee_runnable` | it calls a function that is a program only | repair the callee, or put it behind a view |
| `REFUSE F callee_undeclared: G: a function of this file that has no declaration — it was refused, so this one does not read` | `F` calls `G`, and `G` was refused (a type error, an unknown name) | mend `G`'s refusal, which stands above |
| `RUNNABLE fn F why=realize_recursion route=typed: F calls itself without a measure` | no recursion clause: the function runs and has no definition | add `(measure …)` when a theorem is to name it |
| `RUNNABLE fn F why=equation_form route=typed: T: a nested inductive's recursor has a motive per auxiliary type, and structural recursion takes one — write a Nat measure: (derive TYPE size) gives a size to measure by` | structural recursion into a type nested through `List` | `(derive T size)` and a `Nat` measure |
| `DEFINE F equations=` with no name after it; then `READ-ERROR FILE unknown_constant: F.eq_1`, and `(unfold F)` is `unfold_stuck` | a structurally recursive body that starts with `if` has no equation | let the `match` on the recursion parameter lead (`em_keep`) |
| `RUNNABLE fn F why=nested_recursion route=typed: F: the argument of a recursive call is computed by the recursion itself — it cites R, a let bound to the result of a recursive call: …` (or `— a recursive call stands inside it`) | a recursive call's argument depends on another recursive call's result: no obligation can state that it decreases. A `let` bound to a recursive call is fine while later calls do not take it as an argument (`pins/loader/define_let_call`) | pass an argument computed without a recursive call |
| `REFUSE F unreachable_arm: the row X binds a variable and matches every value, so the N row(s) after it can never be taken: no constructor of T named X is in scope — …` | a row that is a bare name which is no constructor of the matched type — a misspelt or unopened constructor — or `_`, with rows after it | write the constructor as its type spells it (`T.C`, or `(use MODULE.T)`); a catch-all is the last row |
| `REFUSE F unknown_head: Nat.succ is not a constructor — …` | a `fn` that matches a `Nat` by `Nat.zero` and `(Nat.succ k)` | numeral rows closed by `_` or a name, or an `if` |
| `REFUSE F unknown_constant: true: Init's constructor is Bool.true — write Init.Bool.true, or open the namespace with (use Init.Bool)` | bare `true` or `false` | `(use Init.Bool)`, or `Bool.true` |
| `READ-ERROR FILE ambiguous_name: lex: M.lex and List.lex` (a `REFUSE` in a `fn`) | a name of the file is also a name of Init under a namespace the file opens | rename it, or open the namespace for the names needed: `(use Init.List length)` |
| `READ-ERROR FILE function_expected: the head resolved to Add — Init's declaration; … — and is applied to 1 more arguments than its type has: (Sort (succ ?u2))` | a bare constructor (`Add`) whose name Init also has, in a file that opens the type's module and not the type | `Exp.Add`, or `(use MODULE.Exp)` |
| `REFUSE F type_mismatch: expected (List.{0} std.uint.UInt8), found (List.{0} Nat)` | `ByteArray.ofList` given numbers | `ByteArray.ofNats` (section 14) |
| `READ-ERROR FILE unknown_constant: step N: NAME — the goal: …` | a lemma's name is wrong, or is not Init's; no name is suggested | search the names (section 15) |
| `READ-ERROR FILE arith_failed: … — rows: [0 <= …] …` | the goal is not linear in the atoms the rows show: a truncated subtraction `(Nat.sub n 2)`, a quotient, a call | give the missing fact, or use the `apply` rows of section 10 |
| `READ-ERROR FILE cases_fields: … C's arm names N binder(s) and its case has M: name the constructor's K field(s) — (a : T) (_ : T)`; `induction_fields` likewise, with `, then J induction hypothesis name(s), one for each recursive field` | an arm's name list has the wrong length: M is what the case has, and the binders listed show `_` where the arm gave no name | name every field of the constructor; under `induction`, then one hypothesis per recursive field: `(Add (a b iha ihb) STEP…)` |
| `REFUSE F function_value: …` | a lambda outside a template's function argument, or a function passed as a value | name it as a `fn`, or pass it to a template |
| `REFUSE F lambda_result: …` | in a `fn`, a lambda passed as a function without its result type: `(fun ((x Int)) (+ x n))` | write the result after the binders: `(fun ((x Int)) Int (+ x n))`. In a proof or a statement the short form is fine |
| `REFUSE F lean_symbol`, `REFUSE F infix_form` | `==`, `&&`, `\|\|`, or `(n + 1)` | `(= a b)`, `(and a b)`, `(+ n 1)` |
| `POLICY T outside the policy: A` | `T` rests on an axiom this file does not trust | `(trusts A)` in every file whose theorems rest on `A` |
| `UNTHREADED F world_twice: parameter 2 used twice: std.host.write_line, std.host.write_line` | one `World` passed to two calls | pass each call's result on |
| `BAD-BIN B extern_outside: X is called in F and is not in the roster`; `BAD-BIN B untrusted: T rests on A, which the bin does not trust`; `UNMET T` | the bin's `externs` or `trusts` misses a name; a requirement's proof is `sorry` | add the name; prove the requirement |
| `BAD-BIN B extern_no_world: X takes no World as its last parameter: the host performs it, and an effect is threaded` | an extern under the bin's `externs` is declared with no `World` as its last parameter: the host performs it by its name, so its call is an effect whatever its type says (`v3/pins/loader/bin_extern_no_world`) | declare it with the `World` last, as the host file's are, and pass each call's result on |
| `LOAD-ERROR FILE private_module: PATH is inside the sealed directory DIR — import the directory` | a file behind a view, or a directory module nested behind it, imported from outside | `(import "DIR")` |
| `LOAD-ERROR FILE bad_import: (import Init): Lean's library is no file and needs no import — cite a name of it in full, Init.NAME, or open the names the file cites: (use Init NAME…)` | an `(import Init)` line | write the `use` line in its place |
| `v3/build.sh` prints `FAIL: NAME: the emit (exit 2); EMIT: no fn MODULE.main to start from` | the file given declares no `main` (the contract's file, say) | give the program's file |
| `v3/build.sh` prints `FAIL: NAME: the emit (exit 2); EMIT: MODULE.main takes N parameters: a binary's main takes the World alone (a main with parameters before the World runs under the loader's --run only)` | a `main` with parameters before the `World` is an entry for `--run` only | take the arguments through `args_text` or `args_bytes` (section 14) |
| `v3/build.sh` prints `FAIL: NAME: the emit (exit 2); EMIT: the constructor C is the World's cell and must not be the second constructor of its type` | a constructor named `World` stands second in its type | declare it first, or alone |
| `v3/build.sh` prints `FAIL: NAME: the emit (exit 2); EMIT: the constructor C has N fields: a cell of the runtime holds at most 125` | a constructor of more than 125 fields | nest the fields in further types |
| `v3/build.sh` prints `FAIL: NAME: cc: FILE:LINE: error: …` and the path of the log | the C compiler refused the generated program; the line shown is its first error | read the rest in `v3/bin/NAME.build.log`: it is a defect of the back end |
| `v3/build.sh` prints `FAIL: NAME: changed during the build: FILE…` | a source of the program, or of the toolchain, was edited while the build ran; no stamp is written | build again |

## 12. The formatting gate

Every tracked `.shard` file under `v3/` that an author writes is kept in one canonical layout, and
the formatter's test fails on a file that is not. The layout law is `docs/CANON.md`: a line is 100
columns, and only the closing parentheses of enclosing forms, a comment, or an atom or string too
long by itself may run past it.

| command | does |
|---|---|
| `v3/fmt.sh --fix FILE…` | rewrites each file in place: `rewritten: FILE`, then `v3/fmt.sh: N files, K rewritten, 0 refused`; exit 1 when a file is refused |
| `v3/fmt.sh FILE…` | checks and writes nothing: `not canonical: FILE`, then `v3/fmt.sh: N files, K not canonical, 0 refused — v3/fmt.sh --fix` (the tail only when K is not 0); exit 1 when a file is not canonical or is refused |
| `v3/fmt.sh`, `v3/fmt.sh --fix` | the same over every gated file |

The gate sees a file once git tracks it; a file not yet tracked is checked by naming it. The proof
sidecars (`*.auto.shard`) and `v3/kernel/k/accel_pins.shard` are written by tools and are not
gated. Comments are kept as written. Nothing checks the order of a file's directives.

## 13. Build and run

`v3/build.sh` below is the unproven interim chain through C: a proven executable is made by a
project's own build program over the compile system's libraries (`COMPILE.md`).

```
read EXPORT INDEX < <(v3/kernel/test/init_index.sh)        # the export and its index
E=./rust_bootstrap/target/release/eval; I="--init $EXPORT --init-index $INDEX"
$E direct v3/tools/load.shard --root v3 $I FILE [DIR…]                        # check; prints the records
$E direct v3/tools/load.shard --root v3 $I --run MODULE.main FILE -- ARG…       # run main; what it reaches behind a view is linked by the loader
$E direct v3/tools/prove.shard --root v3 $I FILE                                  # write FILE's sidecar
v3/build.sh FILE OUT [--native] [--root v3]                                    # a native binary at OUT
```

`v3/bin/load ARG…` and `v3/bin/prove ARG…` are the same two programs compiled
(`v3/build.sh --all` builds them): the same arguments and records, faster. The compiled loader
differs from the bootstrap at one edge, an integer past 2^3840 (`OPEN.md` §1). `DIR…` are view directories
whose implementations a load is to CHECK and print the records of
(`v3/tools/shardfmt/print v3/tools/shardfmt/reads`); a run and a build name none — what the
program reaches behind a view is linked by the loader itself (`LANGUAGE.md`, "Linked by
reach"). A load's summary line is
`LOAD: modules N … runnable R  refused X  pending P … errors E`; a clean file has zeros for
refused, pending and errors. Files are named by paths under the working directory: a scratch file
goes inside `v3/`.

**The entry.** Under `--run` a `main` may take checked parameters before the `World`
(`(fn main ((i Nat) (w World)) World …)` in `v3/examples/path/path_main.shard`), read from `ARG…`.
A native binary's `main` takes the `World` alone and reads its arguments through the host
file's `args_text` or `args_bytes`, which call `get_args`. The
build of a `main` with parameters is refused at the emit (`EMIT: MODULE.main takes N parameters:
a binary's main takes the World alone …`), and no binary is made.

**What a build leaves.** `v3/build.sh` is given the file that declares `main`. It writes the
binary at OUT and its stamp at `OUT.stamp`. Wherever OUT is, it also writes, under the name NAME
that is OUT's last component, the log `v3/bin/NAME.build.log` and the directory
`v3/bin/emit/NAME/` (the generated C, `map`, `sources`). Git ignores `v3/bin/`, so `git status`
does not show them, and two builds whose OUT ends in the same NAME overwrite each other's. When
the C compiler fails the console shows `FAIL: NAME: cc:` with the compiler's first error line and
the path of the log. A source edited while its build runs fails the build, and no stamp is
written: build again.

**Every build of your program is checked.** `v3/build.sh` has no flag that skips the check,
and it refuses a word beginning with `--` that it does not know, so none reaches the loader's
command. The check is the load's, of the source's types and proofs; the binary is the unproven
chain's, held to the evaluator by tests. For a program that consumes a view, the
implementation behind the view is
checked once and kept (`v3/build.sh --keep`; `v3/bin/kept/`): a client of `v3/meta`'s view
builds in about half a minute on the kept checks, and in about three minutes the one time
they are made (`--native`, the dev box).

**A library of plain files you are not editing need not be proven again by each load.** This
serves plain files alone: no record is written of a view, of an implementation, or of a file
that sees a view — a file that holds a string literal is one —, which is always read whole.
Give the loader a
directory of your own, which must exist: `v3/bin/load … --proved DIR FILE`. The first load
writes, of each plain file it checked, a record of that check under DIR; a later load takes
the theorems of every file whose bytes — and the bytes of everything it imports — are the
record's by their statements, checks the file you edited and whatever imports it, and says
what it passed over (`FILES: N theorems of M files by statement …`). The records it prints
are those of the load without the flag, which checks everything and is the one to trust
where it matters: a record is believed, not checked (`LANGUAGE.md`, "A file's proofs taken
as checked"). `v3/build.sh` gives no load
the flag. Keep one directory for one loader binary: after `v3/build.sh --all`, start a new
one.

## 14. The library

`v3/std/README.md` describes every file of `v3/std`. All of the library's work is to stand in
modules behind views (`LAW.md` §6, 64): the text, the byte, the run of bytes and the list do,
and the rest is plain files still. What a program calls most, each with the
import and `use` that reach it; `a` and `b` are type parameters, which a call does not write.

**`v3/std/host.shard`**, `(use std.host)`, a plain file of the older path (section 9): the
`World`, the seven host calls, and the same calls over the library's types. The path is frozen
and to go, and what an engine runs still stands on it. An extern hands and takes PLAIN DATA: a
run of bytes is a list
of naturals, each below 256, and the list is Init's `List`. A contract's axioms are stated of
these (section 9).

| name | binders, result | does |
|---|---|---|
| `get_args` | `((w World)) (Prod (List (List Nat)) World)` | the command-line arguments |
| `read_file` | `((path (List Nat)) (w World)) (Prod (Option (List Nat)) World)` | a file's bytes; `none` when it cannot be read |
| `read_range` | `((path (List Nat)) (off Int) (n Int) (w World)) (Prod (Option (List Nat)) World)` | at most `n` bytes of a file from offset `off` — fewer at the file's end, none past it —; `none` when it cannot be read or `off` or `n` is negative |
| `write` | `((bytes (List Nat)) (w World)) World` | the bytes to standard output |
| `write_line` | `((bytes (List Nat)) (w World)) World` | the bytes and a newline |
| `write_file` | `((path (List Nat)) (bytes (List Nat)) (w World)) (Prod Bool World)` | a file written whole; whether it succeeded |
| `exit` | `((code Int) (w World)) World` | the process ends with the code |

What a program calls is the same file's functions over the library's types — a text is a
`String` (`v3/std/string`) and a run of bytes a `ByteArray` (`v3/std/bytearray`), both below —,
ordinary functions over the externs, each of which a proof opens by its equation
(`(rw write_bytes.eq_1)`): the older path's way, by which nothing new is proven (section 9).
A file's content is a run of bytes: what reads it says where it is
text.

| name | binders, result | does |
|---|---|---|
| `print`, `print_line` | `((s String) (w World)) World` | a text to standard output; and with a newline after it: `(print_line "done" w)` |
| `write_bytes`, `write_bytes_line` | `((b ByteArray) (w World)) World` | a run of bytes to standard output; and with a newline after it |
| `args_text` | `((w World)) (Prod (Option (List String)) World)` | the command-line arguments, each a text; `none` where one of them is no UTF-8 |
| `args_bytes` | `((w World)) (Prod (List ByteArray) World)` | the command-line arguments as the host gave them, each a run of bytes, whatever the bytes |
| `read_file_at` | `((path String) (w World)) (Prod (Option ByteArray) World)` | a file named by a text, read whole; `none` when it cannot be read |
| `read_file_at_bytes` | `((path ByteArray) (w World)) (Prod (Option ByteArray) World)` | the same of a file named by a run of bytes, whatever the bytes |
| `read_range_at` | `((path String) (off Int) (n Int) (w World)) (Prod (Option ByteArray) World)` | a byte range of a file named by a text, as `read_range` gives it |
| `write_file_at` | `((path String) (b ByteArray) (w World)) (Prod Bool World)` | a file named by a text, written whole; whether it succeeded |
| `runs_of`, `held_run` | `((as (List (List Nat)))) (List ByteArray)`, `((r (Option (List Nat)))) (Option ByteArray)` | what the host handed, as runs: the arguments, and a read's answer |
| `texts_of_runs?` | `((bs (List ByteArray))) (Option (List String))` | every run of a list as a text; `none` where one of them is no UTF-8 |

A text goes to an extern as `(List.toInit (ByteArray.toNats (String.toUTF8 s)))` and a run as
`(List.toInit (ByteArray.toNats b))`, and what the host hands becomes a run by
`(ByteArray.ofNats (List.ofInit ns))`: the
byte array's own two functions, whose laws a proof about a program cites (`v3/std/bytearray`,
below), and the crossing between the host's list, which is Init's, and the library's, over
which those two are stated (`v3/std/list_init.shard`, below). Every list this file's own
functions hand or take is Init's too: what `args_text` and `args_bytes` answer is matched
with Lean's constructors.

**`v3/std/string`**, a module behind a view: the library's own text. `(import "…/std/string")`
names the DIRECTORY, and `(use std.string)` opens it. `String` is opaque: a consumer makes one by the functions
below and knows it by its bytes, a run of the library's bytes — a `ByteArray` of
`v3/std/bytearray`, which a file imports where it names that type or a function on it: the
numbers of a text's bytes are `(ByteArray.toNats (String.toUTF8 s))`. A string literal IS this type (`LAW.md` §6,
61), and a file that holds one needs no import of the module — it writes `(use std.string)`
where it NAMES the type or a function (`v3/examples/string/literal_main.shard`; `LANGUAGE.md`,
"A string literal is the library's text"). The program of such a file runs with no directory named: a run, a dump, a build and
`prove` link the module's implementation themselves, as they do for every view a program
reaches (`LANGUAGE.md`, "Linked by reach"). A program whose root is not the tree's reads the library under the
library's root — `--std-root v3` to the loader and to the Rust evaluator — and imports it by
`std/…` from its own root (`v3/pins/readings/far_text`). `(if (= s t) X Y)` at two texts is the decision the view registers.
An offset counts BYTES. Every `List` below is the LIBRARY's (`v3/std/list`, below): the list
`String.splitOn` answers, the one `String.join` and `String.intercalate` take, a text's
characters, the numbers `String.fromUTF8Nats` takes, and a literal's bytes, whatever `List`
is in the file's scope. A file on the library's list — `(import "…/std/list")`, `(use
std.list)` — hands and takes them as they are; a file on Lean's lists crosses at the call,
`(List.toInit (String.splitOn s sep))`, `(String.intercalate sep (List.ofInit xs))`
(`v3/std/list_init.shard`, below).

| name | binders, result | does |
|---|---|---|
| `String.fromUTF8Nats` | `((bs (List Nat)) (h (Utf8 bs))) String` | the text of bytes written out as numbers, with the evidence that they are well-formed UTF-8: `(utf8_ok_sound NUMBERS (Eq.refl Bool.true))`, K evaluating the view's decision. A string literal is this call |
| `String.fromUTF8` | `((b ByteArray) (h (Utf8 (ByteArray.toNats b)))) String` | the text of a run of bytes with the evidence that its numbers are well-formed UTF-8 |
| `String.fromUTF8?` | `((b ByteArray)) (Option String)` | the text of a run of bytes decided where the program runs; `none` where they are no UTF-8: `(String.fromUTF8? (ByteArray.ofNats ns))` of numbers |
| `String.toUTF8` | `((s String)) ByteArray` | the text's bytes, a run; `(ByteArray.toNats (String.toUTF8 s))` their numbers, which is what `print` hands the host |
| `String.append` | `((s String) (t String)) String` | the two texts, one after the other |
| `String.join`, `String.intercalate` | `((ss (List String))) String`, `((sep String) (ss (List String))) String` | a list of texts as one; and with `sep` between each two: `(String.intercalate ", " (list "a" "b"))` is `a, b`, in a file that opens `std.list` — the list form builds the `List` of the file's scope |
| `String.utf8ByteSize` | `((s String)) Nat` | how many bytes |
| `String.beq` | `((s String) (t String)) Bool` | whether two texts are one |
| `String.decEq` | `((s String) (t String)) (Decidable (= s t))` | the decision of two texts' equality, which the view registers: `(if (= s t) X Y)` at two texts calls it; a proof takes it by cases, `(cases (String.decEq s t) ((isFalse (h) …) (isTrue (h) …)))` |
| `String.compare` | `((s String) (t String)) Ordering` | the order of two texts, byte by byte, a prefix first: `(match (String.compare a b) (Ordering.lt …) (Ordering.eq …) (Ordering.gt …))`. The view registers it as the type's ordering, so `(derive T (ord structural))` of a type that holds a text goes through it |
| `String.ofNat`, `String.ofInt` | `((n Nat)) String`, `((i Int)) String` | a number's decimal digits, a `-` before a negative one |
| `String.toNat?`, `String.toInt?` | `((s String)) (Option Nat)`, `((s String)) (Option Int)` | the number a text's digits spell: a digit or more, for an integer a `-` first, and `none` for anything else — the empty text, a space, a `+`, `1_000` (which Lean's own `String.toNat?` takes). What `String.ofNat` and `String.ofInt` write is read back (`String.toNat?_ofNat`, `String.toInt?_ofInt`) |
| `String.startsWith`, `String.endsWith` | `((s String) (p String)) Bool` | whether `s` begins, or ends, with `p` |
| `String.contains` | `((s String) (sub String)) Bool` | whether `sub` stands somewhere in `s`; every text holds the empty one |
| `String.dropPrefix?`, `String.dropSuffix?` | `((s String) (p String)) (Option String)` | `s` without the `p` it begins, or ends, with; `none` where it does not |
| `String.take?`, `String.drop?` | `((s String) (i Nat)) (Option String)` | the text before byte `i`, the text from it on; `none` past the end or inside a character |
| `String.splitOn` | `((s String) (sep String)) (List String)` | the pieces between the places `sep` stands, first to last; `s` alone where `sep` is empty or stands nowhere |
| `String.replace` | `((s String) (old String) (new String)) String` | `s` with `new` at each place `String.splitOn` cuts it at `old`: `(String.replace "a.b" "." "_")` is `a_b` |
| `Char`, `(char "x")` | a structure in full: `(val Nat) (valid (Char.isScalar val))` | a character: a Unicode scalar value. `(char "x")` writes one; `(Char.val c)` is its number; `(Char.mk N (Char.ok_sound N (Eq.refl Bool.true)))` is the character of a number written out |
| `Char.ofNat?` | `((n Nat)) (Option Char)` | the character of a number decided where the program runs; `none` for a surrogate and past U+10FFFF |
| `Char.isDigit`, `Char.isAlpha`, `Char.isUpper`, `Char.isLower`, `Char.isAlphanum`, `Char.isWhitespace` | `((c Char)) Bool` | the classes of the ASCII range, Lean's tests of those names; `(if (= c d) X Y)` at two characters calls `Char.decEq`, which the view registers |
| `String.toList`, `String.ofList` | `((s String)) (List Char)`, `((cs (List Char))) String` | a text's characters, and the text of a list of them: each the other's inverse (`String.ofList_toList`, `String.toList_ofList`). A text is rewritten a character at a time by a recursion of your own over the list |
| `String.singleton`, `String.push`, `String.front?` | `((c Char)) String`, `((s String) (c Char)) String`, `((s String)) (Option Char)` | one character as a text; a character put after a text; a text's first character, `none` of the empty one |
| `String.replicate` | `((n Nat) (c Char)) String` | the character `n` times: `(String.replicate 4 (char " "))` is four spaces |

A proof about a text cites the view's requirements, each by name with `exact` or `rw`; `unfold`
and `reduce` do not step a function of the view (rule 18). What each function answers is one,
stated over the byte array's own function where it has the one meant — `String.toUTF8_append`
(`ByteArray.append`), `String.utf8ByteSize_is` (`ByteArray.size`), `String.take?_is`
(`ByteArray.extract`), `String.compare_is` — and over the NUMBERS of a text's bytes
everywhere else — `String.toUTF8_fromUTF8Nats`, `String.toUTF8_ofNat`, `String.startsWith_is`
and the like; the byte array's view says what a run's numbers are (`ByteArray.length_toNats`,
`ByteArray.toNats_append`, `ByteArray.ext_nats`). The bytes of a literal, in a file that
opens `std.list`:
`(= (ByteArray.toNats (String.toUTF8 "hi")) (list 104 105))` by
`(rw String.toUTF8_fromUTF8Nats) rfl`; its size by `(rw String.utf8ByteSize_is)
(rw (<- ByteArray.length_toNats)) (rw String.toUTF8_fromUTF8Nats)` and then the list's laws,
`(rw List.length_cons)` for each byte and `(rw List.length_nil)`, before `rfl` — the list's
`List.length` is a signature, and no step computes it
(`v3/examples/string/literal_main.shard`). Further — a join by its equations, `String.join_cons` and `String.intercalate_cons`, a number read by `String.toNat?_is` over `String.natOfDigits` —; `String.valid` gives the evidence back of any
text, `String.ext` makes two texts of the same bytes one, and `String.eq_of_beq` turns a test into
an equation. The definitions the numbers' statements are over — `Utf8`, `utf8_ok`, `String.natDigits`,
`String.isPrefixOf` — are the view's in full, and K computes them at closed arguments;
`utf8_ok_complete` says the decision answers yes on every text's bytes. Of `String.splitOn` the view
states that its pieces, the separator between each two, are the text
(`String.intercalate_splitOn`); where it cuts it does not state. That this text is Lean's —
the definition, the type, and the functions that are Lean's by name and meaning (not the
cuts, the digits read, the order) — is proven in `v3/std/tie/string.shard`, which a program does not import; a proof
that needs a text as Lean's `String` imports it and cites `String.toInit_append` and the like.

Lean's own text functions — `Init.String.append`, `Init.Nat.repr`, `Init.String.fromUTF8?`,
`Init.String.toList` and the rest — have their programs in the two files beside that tie
(`v3/std/tie/init_string.shard`, `v3/std/tie/init_utf8.shard`), which its proofs stand on. A program
does not import them: its text is the library's.

**`v3/std/uint`** and **`v3/std/bytearray`**, two modules behind views: the library's own byte
and run of bytes, which a text's bytes are. `(import "…/std/uint")`, `(import "…/std/bytearray")`, `(use std.uint)`,
`(use std.bytearray)`. `UInt8` is a structure in full, a number below 256 with its evidence;
`ByteArray` is opaque, known by the list of its bytes, and every `List` below is the
library's (`v3/std/list`, below): a file on Lean's lists crosses at the call,
`(List.toInit (ByteArray.toList b))`, `(ByteArray.ofList (List.ofInit l))`
(`v3/std/list_init.shard`, below). They bear the names of Lean's two
types, which no ordinary program of the tree names: a file opens the library's
or Lean's (`(use Init ByteArray UInt8)`), never both (`ambiguous_name`). A run goes to
standard output by `(write_bytes b w)`, and with a newline after it by `(write_bytes_line b w)`
(`v3/examples/bytes/bytes_main.shard`).

| name | binders, result | does |
|---|---|---|
| `UInt8`, `UInt8.toNat` | a structure in full: `(toNat Nat) (toNat_lt (< toNat 256))` | a byte, and its number. No numeral and no operator stands at a byte: compute on the numbers |
| `UInt8.ofNat` | `((n Nat)) UInt8` | `n mod 256` as a byte: `(UInt8.ofNat 65)` |
| `UInt8.ofNat?` | `((n Nat)) (Option UInt8)` | the byte of a number below 256; `none` from 256 up |
| `UInt8.compare` | `((a UInt8) (b UInt8)) Ordering` | the order of two bytes, their numbers'; `(if (= a b) X Y)` at two bytes calls `UInt8.decEq`, which the view registers |
| `ByteArray.ofList`, `ByteArray.toList` | `((l (List UInt8))) ByteArray`, `((b ByteArray)) (List UInt8)` | a run of bytes of a list, and the list of a run's bytes: each the other's inverse. A run is scanned by a recursion of your own over the list |
| `ByteArray.ofNats`, `ByteArray.toNats` | `((ns (List Nat))) ByteArray`, `((b ByteArray)) (List Nat)` | a run of numbers, each taken mod 256, and a run's bytes as numbers: `(ByteArray.toNats (String.toUTF8 s))` is the numbers of a text's bytes |
| `ByteArray.empty`, `ByteArray.size` | `() ByteArray`, `((b ByteArray)) Nat` | the run of no bytes; how many bytes |
| `ByteArray.push`, `ByteArray.append` | `((b ByteArray) (x UInt8)) ByteArray`, `((a ByteArray) (b ByteArray)) ByteArray` | a byte put after a run; two runs, one after the other |
| `ByteArray.get?` | `((b ByteArray) (i Nat)) (Option UInt8)` | the byte at index `i`, counted from 0; `none` past the end |
| `ByteArray.extract` | `((b ByteArray) (start Nat) (stop Nat)) ByteArray` | the bytes from `start` up to `stop`, which is not among them; fewer where the run ends first |
| `ByteArray.compare` | `((a ByteArray) (b ByteArray)) Ordering` | the order of two runs, byte by byte, a prefix first; `(if (= a b) X Y)` at two runs calls `ByteArray.decEq`, which the view registers |

A proof about a byte or a run cites the views' requirements by name, as for a text:
`UInt8.toNat_ofNat`, `UInt8.ext`, `ByteArray.toList_ofList`, `ByteArray.size_is`,
`ByteArray.toList_push`, `ByteArray.toList_append`, `ByteArray.get?_is`,
`ByteArray.toList_extract`, `ByteArray.compare_is`, `ByteArray.toList_ofNats`,
`ByteArray.toNats_is`, and of a run's numbers `ByteArray.ofNats_toNats`,
`ByteArray.toNats_ofNats`, `ByteArray.length_toNats`, `ByteArray.toNats_append`,
`ByteArray.toNats_extract`; `ByteArray.ext` makes two runs of the same bytes one, and
`ByteArray.ext_nats` two of the same numbers. That the two
types are Lean's is proven in `v3/std/tie/bytes.shard`, which a program does not import.

**`v3/std/derive.shard`**, `(use std.derive)`: numbers as text.

| name | binders, result | does |
|---|---|---|
| `Nat.renderOnto` | `((n Nat) (rest (List Nat))) (List Nat)` | the decimal digits of `n`, as character codes on Init's list, before `rest`: `(ByteArray.ofNats (List.ofInit (Nat.renderOnto n Init.List.nil)))` is `n`'s digits as a run of bytes (`v3/std/bytearray`; the crossing, `v3/std/list_init.shard`, which this file imports) |
| `Int.renderOnto` | `((n Int) (rest (List Nat))) (List Nat)` | the same with a leading `-` for a negative number |

**`v3/std/init_list.shard`**, a plain file: the programs of Init's list functions, attached by
`realize`. That is the older route, and it is what the toolchain, the host file and those of
the tree's programs that are on Init's lists run their lists by: each is to move to the
library's own list
(`v3/std/list`, below). The functions keep Init's names: a file imports the list file and
cites them as any name of Init's, in full or under its `use` of `Init`, with no `use` of the
list file; without the import a `fn` that calls one is refused: `REFUSE F
no_realization: List.length: no realization attached — realize it first, or import the file that
does`.

| name | binders, result | does |
|---|---|---|
| `List.length` | `((xs (List a))) Nat` | the number of elements |
| `List.append` | `((xs (List a)) (ys (List a))) (List a)` | `xs` followed by `ys` |
| `List.reverse` | `((xs (List a))) (List a)` | the elements in reverse order |
| `List.take`, `List.drop` | `((n Nat) (xs (List a))) (List a)` | the first `n` elements; the rest after them |
| `List.get?Internal` | `((xs (List a)) (i Nat)) (Option a)` | the element at index `i`, or `none` |
| `List.getD` | `((xs (List a)) (i Nat) (d a)) a` | the element at index `i`, or `d` |
| `Option.getD` | `((o (Option a)) (d a)) a` | the value inside, or `d` |
| `List.get` | `((xs (List a)) (i (Fin (List.length xs)))) a` | the element at an index proven in range |
| `List.map` | `((f (-> a b)) (xs (List a))) (List b)` | `f` over every element |
| `List.filter` | `((p (-> a Bool)) (xs (List a))) (List a)` | the elements `p` accepts |
| `List.foldl` | `((f (-> a b a)) (init a) (xs (List b))) a` | a fold from the left |
| `List.foldr` | `((f (-> a b b)) (init b) (xs (List a))) b` | a fold from the right |
| `List.any`, `List.all` | `((xs (List a)) (p (-> a Bool))) Bool` | whether some element, or every element, passes `p` |

With `(use std.init_list)` the file's own names are bare: twenty-four lemmas `list_*` that give Init's
list facts short names (`list_len_append`, `list_rev_rev`, …; the table is in
`v3/std/README.md`), `sum_append`, and a sorted list — `insert ((x Nat) (xs (List Nat))) (List
Nat)`, the type `Sorted`, `sorted_insert ((x Nat) (s Sorted)) Sorted`.

**`v3/std/list`**, a module behind a view: the library's own list. `(import "…/std/list")`
names the DIRECTORY, `(use std.list)` opens `List` and its functions, and `(use std.list.List
cons nil)` the two constructors bare. A file opens this list or Init's (`(use Init List)`),
never both — a bare name the two answer is refused (`ambiguous_name`, `ambiguous_type`) —,
and a list of the one is no list of the other. The lists the text module and the byte array
hand and take are this one (`String.splitOn`, `ByteArray.toList`, a string literal's bytes);
those of the host file and of the toolchain are Init's (`args_text`), cited in full,
`(Init.List a)`, in a file that opens this one; and a value goes from the one to the other
by `List.toInit` and `List.ofInit` (`v3/std/list_init.shard`, below). `List` is
stated in full, `(type (List a) (nil) (cons a (List a)))`:
a file builds one — `(list a b c)` builds the `List` of the file's scope —, matches on it,
recurses on it (`(measure (struct xs))`) and proves by induction on it; a type may hold a
list of itself, measured by a derived size (section 7; `v3/examples/list/list_main.shard`).

| name | binders, result | does |
|---|---|---|
| `List.map` | `((f (-> a b)) (xs (List a))) (List b)` | `f` over every element |
| `List.filter` | `((p (-> a Bool)) (xs (List a))) (List a)` | the elements `p` accepts |
| `List.foldl` | `((f (-> a b a)) (init a) (xs (List b))) a` | a fold from the left |
| `List.foldr` | `((f (-> a b b)) (init b) (xs (List a))) b` | a fold from the right |
| `List.any`, `List.all` | `((xs (List a)) (p (-> a Bool))) Bool` | whether some element, or every element, passes `p` |
| `List.length` | `((xs (List a))) Nat` | the number of elements |
| `List.append` | `((xs (List a)) (ys (List a))) (List a)` | `xs` followed by `ys` |
| `List.reverse` | `((xs (List a))) (List a)` | the elements in reverse order |
| `List.take`, `List.drop` | `((n Nat) (xs (List a))) (List a)` | the first `n` elements, all of them where the list is shorter; the rest after them |
| `List.get?` | `((xs (List a)) (i Nat)) (Option a)` | the element at index `i`, counted from 0, or `none` (Lean's `List.get?Internal`) |
| `List.head?` | `((xs (List a))) (Option a)` | the first element, or `none` |
| `List.replicate` | `((n Nat) (x a)) (List a)` | `x`, `n` times |

The six that take a function are STATED IN FULL in the view, Lean's definitions: the program
holds its own instance of each, at a function of the file or at a lambda, a proof computes
with them (`(= (List.map inc (list 1 2 3)) (list 2 3 4))` by `rfl`) and cites their equations
(`List.map.eq_2`). They run as the view states them, so `map`, `filter` and `foldr` return
through each element. A signature of a view handed to one directly — `(List.map String.ofNat
ns)` — leaves the caller a program without a definition (`why=no_l_identity`): name it in a
function of the file, `(fn digits ((n Nat)) String (String.ofNat n))`, and pass that
(`OPEN.md` §1).

The eight that take none are SIGNATURES — inside, none keeps a frame of the stack for an
element —, and a proof about one cites the view's requirements by name with `rw` or `exact`;
`unfold` and `reduce` do not step a function of the view (rule 18). The names are Lean's:

```
(theorem length_snoc ((xs (List Nat)) (x Nat))
  (= (List.length (List.append xs (list x))) (+ (List.length xs) 1))
  (by (rw List.length_append) (rw List.length_cons) (rw List.length_nil) rfl))
```

The requirements: `List.length_nil`, `length_cons`; `nil_append`, `cons_append`,
`append_nil`, `append_assoc`, `length_append`; `reverse_nil`, `reverse_cons`,
`length_reverse`, `reverse_append`, `reverse_reverse`; `take_zero`, `take_nil`,
`take_succ_cons`, `length_take`, `take_of_length_le`; `drop_zero`, `drop_nil`,
`drop_succ_cons`, `length_drop`, `drop_drop`,
`take_append_drop`; `get?_nil`, `get?_cons_zero`, `get?_cons_succ`; `head?_nil`,
`head?_cons`; `replicate_zero`, `replicate_succ`, `length_replicate`; and of `map` over the
signatures, `length_map`, `map_append`, `map_take` and `map_drop`. That this list is Lean's
— each of
the fourteen functions under Lean's name — is proven in `v3/std/tie/list.shard`, which a
program does not import; a proof that needs a list as Lean's `List` imports it and cites
`List.toInit_append` and the like.

**`v3/std/list_init.shard`**, a plain file, `(use std.list_init)`: the crossing between the
library's list and Lean's.

| name | binders, result | does |
|---|---|---|
| `List.toInit` | `((xs (List a))) (Init.List a)` | the library's list as Lean's, a cell a cell |
| `List.ofInit` | `((l (Init.List a))) (List a)` | Lean's list as the library's |

A file on Lean's lists that calls a function of the text's or the byte array's view that
takes or answers a list writes the crossing at the call — `(List.toInit (ByteArray.toList
b))`, `(ByteArray.ofList (List.ofInit l))`, `(List.toInit (String.splitOn s sep))`,
`(String.intercalate sep (List.ofInit xs))` — and opens `std.list_init` beside Lean's
`List`; it cannot open `std.list` too, and needs no name of it
(`v3/examples/calc/calc_main.shard`, `v3/examples/path/path_main.shard`). A file on the
library's list writes none. Each conversion is a definition by structural recursion, `nil` to
`nil` and a `cons` to a `cons`, so K computes it on a list written out and a proof may close
by `rfl`; its equations are `List.toInit_nil`, `List.toInit_cons`, `List.ofInit_nil` and
`List.ofInit_cons`, and `List.ofInit_toInit` and `List.toInit_ofInit` say each is the other's
inverse. Where it runs it is a loop that keeps no frame of the stack for an element. A
crossing goes when its file moves to the library's list.

## 15. Finding a lemma of Init

A fact about a type of the library's own — a text, a byte, a run of bytes, the library's
list — is a requirement of its view, cited by name (section 14). Init's lemmas are for the types still Init's (`Nat`,
`Int`, `List`, `Option` and the rest): there a fact that is not linear arithmetic is usually a
lemma of Init, cited under Lean's name
(`Nat.sub_lt`, `List.length_append`; `LEAN.md` list 1 gives the grammar of the names). No tool
looks a name up or prints a statement, and a wrong name gets no suggestion
(`unknown_constant: step 1: Nat.div_lt_slf`). Two things work.

**Names.** The Init index holds every name of the export with the position of its declaration.
Search it by a part of the name:

```
read EXPORT INDEX < <(v3/kernel/test/init_index.sh)
grep -a 'Nat\.div_lt' $INDEX | grep -v '^_private' | tr -s ' '
```
```
Nat.div_lt_div_left 00045615
Nat.div_lt_div_of_lt_of_dvd 00037192
Nat.div_lt_div_right 00026975
Nat.div_lt_iff_lt_mul 00001053
Nat.div_lt_of_lt 00019897
Nat.div_lt_of_lt_mul 00008627
Nat.div_lt_one_iff 00038273
Nat.div_lt_self 00000580
```

The number is the declaration's position in the export.

**Statements.** Cite the lemma where it cannot fit, and read its type off the refusal. A scratch
file under `v3/`, loaded as in section 13:

```
(theorem probe () False (by (cases @Nat.div_lt_self ())))
```
```
READ-ERROR FILE cases_type: step 1: not an inductive type: (forall ((n Nat)) (forall ((k Nat))
(-> (LT.lt Nat instLTNat (OfNat.ofNat Nat 0 (instOfNatNat 0)) n) (-> (LT.lt Nat instLTNat
(OfNat.ofNat Nat 1 (instOfNatNat 1)) k) (LT.lt Nat instLTNat (HDiv.hDiv Nat Nat Nat (instHDiv Nat
Nat.instDiv) n k) n))))) — the goal: ⊢ False
```

Read it as: for `n` and `k`, from `0 < n` and `1 < k`, `n / k < n`. Each `forall` is an argument
and each `->` a premise, in the order a citation and `apply` take them. Lean's class spellings
stand for the operators: `(LT.lt Nat instLTNat a b)` is `(< a b)`, `(OfNat.ofNat Nat 0 …)` is `0`,
`(HDiv.hDiv Nat Nat Nat … a b)` is `(/ a b)`; a lemma stated in them matches a goal written with
the operators. Two limits:

- The print does not say which arguments are implicit. `(theorem probe () False (exact NAME))`,
  with no `@`, prints the type from the first argument a citation writes, the implicit ones before
  it as `?m1`, `?m2` (`type_mismatch: expected False, found …`, in the checker's notation, where
  `#K` is the K-th binder outward).
- A lemma with no argument is not a `forall`, and `cases` answers something else. The `exact`
  form prints any lemma's type.

## 16. Leaving a part of a function to be found: a hole

Write the function as far as you know it and put `(hole NAME)` where a part is missing
(`v3/search/test/tasks/holes.shard`):

```
(fn insert ((x Nat) (ys (List Nat))) (List Nat)
  (match ys
    (nil (hole empty))
    ((cons y r) (if (leq x y) (hole before) (hole after)))))
```

Nothing is declared for a hole. A load prints, for each, the names in scope there with their types
and the hole's own type —
`HOLE M.insert.after [(x : Nat) (ys : (List Nat)) (y : Nat) (r : (List Nat)) ⊢ (List Nat)]` — and
goes on: the file's other functions load and run, and a theorem may name `insert.after`. A build
refuses the function until its holes are filled.

Then say what the function must do, as a function that answers a `Bool`: examples (no parameter,
`--goal`), or a property that must hold of every argument (`--spec`: it is tried on every small
one) —

```
(fn insert_spec ((x Nat) (y Nat) (xs (List Nat))) Bool
  (if (sorted xs) (if (sorted (insert x xs)) … false) true))
```

— and run `find` (`v3/search/README.md`), with `EXPORT` and `INDEX` as in section 13:

```
v3/bin/find --root v3 --init $EXPORT --init-index $INDEX \
  --spec M.insert_spec --use M.insert --ints 0,1,2 FILE
#   HOLE M.insert.empty = (List.cons x ys)
#   HOLE M.insert.before = (List.cons x ys)
#   HOLE M.insert.after = (List.cons y (M.insert x r))
#   MEASURE M.insert (struct ys)
```

Each `HOLE` line is the expression for the hole's place; `MEASURE` is the recursion clause the
function takes now that it calls itself (section 6). `--use` names what a filling may call — the
function itself, for a recursive one — and `--ints` the numbers it may hold.

Do not paste the lines into the source. Add `--write` and `find` stores them in the file's sidecar,
`FILE.auto.shard` (`WROTE … fill-for insert holes=empty,before,after`). The next load reads the
function with the code in the holes' places — `FILLED M.insert holes=empty,before,after (measure
(struct ys))` — and from then on it is an ordinary function: defined, built, run. State what must
hold of it as a `theorem` with `auto` and run `prove` (section 13): the proof goes to the same
sidecar and is checked against the function with the code in it. The source keeps the shape you
wrote and the theorem you stated; code and proof are the tools'.

Edit the function and its stored code no longer belongs to it: the load says `PENDING M.insert
fill_stale`, the holes are holes again, and `find --write` makes a new entry.

| to | do | why |
|---|---|---|
| make the search cheap | write the case analysis yourself and leave the answers as holes | the shape is the costly part: this insertion is found in 15 thousand steps with its rows written, and in 4 million from `(hole)` as the whole body |
| keep it cheap | name few functions under `--use` | each is tried wherever its type fits |
| trust a filling | state the property as a `theorem … auto` and run `prove`; read the code in the sidecar | it is right on the tests that ran and on nothing more: too few tests are met by a wrong function (`v3/search/README.md`) |
| have it written | name the hole: `(hole NAME)` | a sidecar's entry stands under the hole's name; for a bare `(hole)` the code is printed and nothing is stored |
| mend `hole_type` | bind the hole with its type: `(let ((k Nat (hole shift))) …)` | a hole takes its type from its place, and a `match`'s scrutinee or an operator's first operand gives none |
