# Decisions, with what was rejected

Each entry is a design choice in the system as it stands where an alternative was considered and
turned down: "X is done this way; not Y, because Z". Read the section for an area before proposing a
change in it: the road you are about to suggest may be here. A star (★) marks an entry whose
rejected alternative is what a newcomer, or someone who knows Lean 4, would try first.

An entry is a reason, not a prohibition. If its reason no longer holds, say so and reopen it; a
design choice the owner approved by bare assent is a checkpoint (`LAW.md` §5). Numbers quoted in
entries are explained under "Measured" at the end.

## Surface syntax

- ★ A name is scoped by writing it dotted (`(fn List.sum …)`); not `namespace`/`section`/`variable`
  blocks (refused, `reserved_form`) — identity is module path + declared name, nothing more.
- ★ `let` is sequential in terms and programs; not a parallel `let` beside `let*` — a census of
  30,611 `let` groups found none that the difference would change.
- ★ Type parameters are written `((T Type) …)` binders and universes `NAME.{u}`; not auto-bound
  names or a `universe` line — one binder rule for every form, nothing bound by spelling.
- The unifier takes two applications apart only while one of them holds something to solve; a
  pair with no metavariable goes to K whole (`unify.shard` `unify_struct`); not head first, then
  the arguments — two different functions as the heads made K refute them equal by unfolding both
  to the bottom, where the whole pair costs K one unfolding.
- ★ What the inputs leave open is refused with a pointer (`unsolved_implicit`, `unsolved_universe`,
  `instance_needed`); not defaulted — the one default is a numeral's `Nat`. Unification first-order.
- ★ Between data types the only inserted coercion is `Nat` to `Int` (`Int.ofNat`); not coercion
  classes — any other mismatch is `type_mismatch` naming both types, and `Int.toNat` is written.
  (Between `Bool` and propositions there are two more: `LANGUAGE.md`, "Terms".)
- ★ Instances come from a fixed table (`sp_instance`; today its rows are Init's instances at `Nat`,
  `Int`, `Bool` and `List`); not instance search — `instance` and `class` are refused, an unsolved
  one is `instance_needed`. A type of the library has no row: `=` at it goes by the decision its
  view registers. What the table holds once the library owns `List` is not decided.
- A class method under Init's instance (`HAdd.hAdd` at `Nat`) is read as its function by a table
  (`sp_canon`); not by transparency — `rw` and `simp_only` match by structure and need one spelling.
- An operator's type is the expected type, else its first non-numeral operand's; not the first
  operand's alone — `(- 1 2)` at `Int` would be a `Nat` subtraction, coerced.
- ★ `"…"` is the library's `String` in every file; not list sugar chosen by the expected type — one
  meaning per literal — and not a byte list in the toolchain's own files by their module path.
- ★ Numeral rows of a `match` are an `if` chain on `=`, the last row `_` or a name; not `Nat.succ`
  patterns through the matcher — `Nat` and `Int` run as integers and have no constructor cells.
- ★ Notation, macros, `syntax`, `elab`, attributes, `set_option` are refused (`lean_form`); not an
  extensible surface — it is fixed with the elaborator; lemma sets are passed by name.
- ★ `lemma`, `example`, `private`, `noncomputable`, `partial`, `unsafe`, `open`, `termination_by`,
  `deriving`, `implemented_by` are refused, the V3 spelling in the message; one form per concept.
- ★ A plain `if` gives its branches no proof; `(dif h C T F)` names it. Only around a self-call of
  a recursive `fn` is `if` compiled dependent, so that a decrease obligation sees the branch fact.
- `if` tests a two-constructor type's second constructor, by the type's declaration; not the cell's
  tag — on a view's opaque type (`private_if`) the tag would leak the hidden constructor order.
  (The evaluator and a native binary both do: `v3/pins/emit/if_second`.)
- ★ A value still to be found is written where it stands, `(hole NAME)` in a `fn`'s body, and reads
  as a generated opaque constant applied to the names in scope there (an extern in the program);
  not an `extern` the author declares beside the function — its signature restates what the
  elaborator knows, type and scope, and a search then cannot tell a parameter from a part of one;
  not an unknown kept open through the load — every declaration K checks is closed (`LAW.md` rule
  1 stands, K has no new kind); not Lean's `_` and `?x` — `_` is the wildcard pattern here. A
  function with a hole is defined and theorems name the hole's constant; a build refuses it. (The
  owner's "Yes, build provision 2 next", on a lean put as one paragraph: a checkpoint.)
- ★ What a tool finds for a function's holes is stored in the file's sidecar and put into the
  function's form by the loader, before either reading of the file sees it (`sidecar.shard`
  `fill_form`: `(hole NAME)` becomes `(hole NAME is CODE)`, which the elaborator and the plain
  reader take for CODE where a hole may stand); the function is then ordinary — defined, built,
  its theorems about the body with the code in it (`LAW.md` §6, 30: "it makes more sense for it
  to emit to a sidecar"). The choices inside that, the agent's, each a checkpoint:
  - One entry a function, `(fill-for FN (fn FP) ((HOLE CODE)…) (measure M…))`; not one a hole —
    the holes of a function are found by one search, and code that makes the function call itself
    brings the function's measure, which belongs to no single hole.
  - The key is the fingerprint of the function's form as written; not a key from the elaborated
    type and the declarations it cites, as a proof's is — the reading that builds a program does
    not elaborate, and rule 24 wants both readings to give one program. What it misses (a callee's
    change) a theorem about the function catches.
  - The code is put in by marking the form, not by the two readers looking an entry up when they
    meet a hole — the plain reader's functions are measured by the size of the form they are
    given, and code from outside the form has no size relation to it. The marking walk knows no
    grammar, so the mark is a list of four, refused wherever it is not a hole (a binder, a
    pattern, a field): a sidecar cannot change what stands outside a hole.
  - An entry made for another text of its function is `PENDING fill_stale` and its holes stay
    holes; not "try the code anyway" — as for a proof, a stale entry is not tried even where it
    would still fit.
  - Only a named hole takes an entry; not the K-th unnamed one — the elaborator numbers unnamed
    holes as it meets them, which the marking walk cannot reproduce.
  - The blank stays spelled `(hole NAME)`; not a term-level `auto` — the owner's words were "an
    auto blank", but a function may hold several blanks and each needs the name its entry
    stands under, and `(auto HINT…)` already reads its arguments as hints.
  - The sidecar's schema number stays 3; not 4 — a new kind of entry beside the proofs changes
    no proof entry, and a bump would make every committed sidecar report an older schema.
  - A function's own full name in its body is the function (`predef.shard` `el_self_named`); not
    a second function it forms a group with — stored code names functions in full so that it
    reads the same whatever its file opens, and a group cannot be defined by a structural
    measure.
- ★ A specification is a `def` into `Prop`, a comparison a proposition, a length or address a `Nat`;
  not `Bool` functions with `(= (le a b) True)` over `Int` — Init's lemmas and `arith` then apply.
- `(list a b …)` IS THE LIST OF THE FILE'S SCOPE IN EVERY READING, and a position that expects
  another list is refused (`elab.shard` `elab_list`, `list_of_scope`; `classify.shard`
  `list_in_scope`; pins `list_form_scope`, `list_form_own`). The scope's `List` — Lean's by
  identity where the scope has none — gives the cells; the position gives the element type and
  must expect that list. Not the cells of the expected type, which the load that checks built
  while the reading of programs alone and the Rust reader built the scope's: one accepted file
  had two programs (`LAW.md` rule 24), a build's program ended `no_arm` where the checked run
  answered, and with the library's list beside Lean's in everyday scope
  `(String.intercalate ", " (list "a" "b"))` in a file that opened no list was such a file. Not
  the two readings taught the expected type: they do not carry a position's type to the form,
  and the refusal loses only a spelling — the list's module opened, or the type's own
  constructors written. A file's own `List` is the scope's above its declaration too, by the
  next entry's rule (`scope.shard` `ahead_type`; pins `list_form_below`, `list_form_dotted`).
- ONE FUNCTION, ONE PROGRAM, HELD BY EVERY LOAD THAT CHECKS (`loader.shard` `plain_root`,
  `both_recs`, `readings_refused`; `LANGUAGE.md`, "One function, one program"; pins
  `readings_*`). A function's program is read twice — the erasure of what the checker
  elaborated, and the reading with no elaborator that a build and the bootstrap make — and
  the second finds a value's type less far than the first. Wherever the two decided
  otherwise an accepted file was two programs, a theorem by `rfl` of the one and a run of
  the other: a pattern's constructor under a type the build's reading left open, an
  operator at one, the decision `=` calls, a group's members, and five rounds of probes
  each found more. So before a root is checked it is read as a build reads it, whole and
  from a fresh start, by the code `--unchecked` runs, and each function the typed route
  would admit is held to the function of its name there, by the dump's text; a difference
  refuses the function (`readings_differ`). Not the instances mended one by one, which
  five rounds did not exhaust. Not "no reading decides by a type it must infer" — a
  pattern's constructor always in scope, an operator refused at an operand whose type is
  not stated —: a change of the language that refuses what every reading reads alike. NOT
  THE FORM READ AGAIN WHERE THE TYPED ROUTE COMES TO IT, which was built first: a function
  that waits on one below it is read by the typed route after that one, in the table,
  the environment and the scope of that later moment, and the second reading made there
  agreed with it where a build, reading the function in place, did not (`(- (getx p) 5)`
  above `getx`: 1 under the check with a theorem, 2 from a build) — an independent probe
  found it, and a snapshot of the state where the function stands does not mend it, for
  the functions above that were themselves waiting are not in it. Not a fork of each
  file: a file's reading stops at its imports for whoever holds it to load them, which a
  fork cannot. What a load reads outside a root — a module made in memory, a file a
  program opens — keeps the comparison made where the function stands (`OPEN.md` §1). A
  function the build's reading does not hold is compared with nothing: the build refuses
  it, loudly. Nor is one whose name the load already holds another declaration under — a
  second program, a lambda's or an instance's name an author's function bears —: the
  build's reading holds the other declaration there, and `name_taken` names the cause
  where `readings_differ` would not. With it two mends of the reading of programs, each of honest code the
  comparison would have refused: an `if` that stands as a test is read as a Bool value,
  so a comparison in a branch of it is the decision's value as the checker has it
  (`classify.shard` and the Rust reader's `test_expected`; two functions of the search's
  proof checker were written so), and the signatures read ahead of a file's bodies are
  read again after each form that declares a type (`sigs_again`: a helper below its
  caller whose signature is over a structure of the file, the ordinary shape). (The
  owner, to the three ways put to them — this one, no decision by type, the instances:
  "Let's go ahead with the recommended fix". A checkpoint.)
- NO EXPECTED TYPE PICKS ONE OF TWO NAMES (`elab.shard` `elab_const`, `type_ctor_pair`; pin
  `two_names_expected`). Where two constants answered a term's head the load that checks
  took the expected inductive's constructor of that name — under that type's own prefix
  too, where no line opened it. The readings of programs carry no expected type: they
  refuse two heads, and where they hold only one of the two as a head they read it —
  `(succ n)` at a `Nat` under an open of Lean's `Nat.succ`, below the file's own `succ`,
  was Lean's constructor to the check and the file's function to them. The comparison
  refuses such a function now; the pick went all the same, being a choice where the law
  says a collision is refused (`LAW.md` rule 13 and §6, 11). What stays is what a POSITION
  tells apart, as the readings of programs do: a type and a constructor of one name — its
  own, or another type's, `ELit` the type beside `ETerm.ELit` — are the type where a sort
  is expected and the constructor elsewhere. The compile system's build library writes one
  more constructor with its type (`CbRead.CbNone`). A pattern's head is still told apart
  by the value matched ("A PATTERN'S CONSTRUCTOR", below).
- WHAT A VISIBLE FILE DECLARED IS IN A FILE'S SCOPE WHETHER OR NOT K HOLDS IT (`scope.shard`
  `HeadEnt`, `resolve`, `ahead_at`; `etable.shard` `es_register`; pin `ahead_ambiguous`). The
  table of programs registers a file's heads — its fns, externs, types with their
  constructors, a view's sig fns and sig types — before any body, and the loader an
  `inductive`'s, a `structure`'s and a `record`'s type beside them; the two readings of
  programs resolve against those heads. The load that checks asked K's environment, which
  holds nothing of a declaration until its form is read and never a constant of a function
  that is a program alone: `(add n 1)` under an open of Lean's `Nat.add`, above a function
  `add` of the file's own, was Lean's to it and the file's to the other readings (2 under
  the check, 1002 in a build's reading and on the bootstrap), and a `(list …)` above a list
  type the file reached by its own opened prefix was Lean's cells to it and the file's to
  them — accepted, two programs. So a citation one constant answers is ambiguous where such
  a head answers it too, wherever in the file it stands (`ambiguous_name`,
  `ambiguous_type`), and NO POSITION DECIDES BETWEEN A CONSTANT AND SUCH A HEAD (pin
  `ahead_pick`; no expected type picks between two constants either, the entry above).
  The compile system's build library, whose `(CbNone)` at a `CbSplit` stands above a
  second type with a `CbNone`, writes that one with its type. In a
  type position only a head that is a type counts, as the readings of programs ask only the
  types there: a type of a block still being read stands beside the head of its own
  constructor of that name. A head alone answers nothing, as before: the form waits for the
  declaration, binds the callee, or is read as a program. Not a marker for the one name
  `List`, which was built first and is gone: the same split stood one name over. Not the
  order of the file as the rule — "a name means what is declared above it" —: the readings
  of programs would have to read in order too, and a function could not call one below it.
  Not the heads of what no reading registers ahead — a `def`, a theorem, an `inductive`'s
  constructors —: no program turns on them (`OPEN.md` §1). (The owner, of this entry and the
  next two: "mending the two clauses looks reasonable." A checkpoint.)
- A PATTERN'S CONSTRUCTOR IS THE ONE THE SCOPE NAMES, in every reading (`scope.shard`
  `scope_ctor`; `elab.shard` `pat_ctor_at`; `classify.shard` `read_epat`; pin
  `pattern_scope`): the matched type's own constructor of the name only where the scope
  names none, a refusal where the scope names constructors of that name and none is the
  matched type's (`pattern_type`), and a constructor with fields that the scope names,
  written with none, is `pattern_arity` and no variable. Where the scope names several and
  one is the matched type's, that one: two types of a file that each have a `CbNone` are
  told apart by the value matched, which a term's head is not by the type expected — not refused
  as ambiguous, which was built first and refused the compile system's own build library;
  the readings of programs refuse two, so none takes another. Not under the matched type first, as the
  load that checks read it alone: the readings of programs carry no type to a pattern, so
  in a file that opens `nil` and `cons` of one list a match on a value of the other was the
  matched type's constructors to the check and the opened ones to a build and to the
  bootstrap — a build refused, or a run that took a `_` row where the checked program took
  the constructor's. Not the readings of programs taught the matched type: the Rust reader
  does not compute it, and the refusal costs a spelling — the matched type's constructors
  opened, or written in full.
- ONE IDENTITY, ONE PROGRAM, WHERE A PROGRAM ENTERS THE TABLE (`etable.shard` `es_add_decl`,
  `es_dups`; `loader.shard` `ld_with_e`; the Rust reader's `name_taken`; pins
  `instance_name_taken`, `instance_name_below`): a second declaration under a name the table
  holds is the first again (`edecl_same`), or a fn over a view's sig fn and a type over its
  sig type, or it is not entered and the name is refused (`name_taken`), and a load with a
  refusal runs nothing; the Rust reader, which refuses nothing, leaves the name's program
  out. Not each maker of names asking its own list, with K's refusal of a second constant
  between them: a program alone has no constant, so an author's function named as a
  template's instance stood in the table with the instance where one of the two was a
  program alone, and which a call reached turned on the order of the source — the checked
  program ran the author's function and the bootstrap the instance. Not the author's names
  of a tool-made shape refused where they are declared: a name is taken when something
  takes it.
- NO CONSTANT IS ADMITTED UNDER THE NAME OF A PROGRAM THAT HAS NONE, whatever made the
  declaration (`loader.shard` `admit_core`, `program_among`; `classify.shard` `pre_type`
  `held_name`; pins `projection_name_taken`, `ctor_name_taken`): every name the
  declarations of an admission declare is asked, K's answer at hand; a function's own
  definition is exempt (`admit_own`: its program is entered before it), and a hole's
  constant, admitted after its extern. Not the
  form's own name alone, which was held (`def_takes_fn`): what a form GENERATES escaped —
  an author's program-alone `P.a` above `(structure P () (a Nat) …)` was the program of
  every `(P.a p)` below and the projection to K, a theorem by `rfl` said 1 and the three
  readings ran 1000; a function `T.A` above `(type T (A …))` stood in the table with the
  constructor. The same function BELOW its structure or type was refused already. And a
  function that WAITS for one below it is asked again when it settles (`runs_under`; pin
  `parked_name_taken`): the declaration between the two took the name while the function
  had no program in the table for the first question to find, and the function then
  settled under it — K's refusal of its definition for the name was recorded as a program
  alone.
- A NAME THE LOAD HOLDS ALREADY IS A LIFTED LAMBDA READ AGAIN ONLY WHERE IT IS THAT LAMBDA
  (`loader.shard` `admit_lifted`, `add_e_lifted`, `lifted_is`; pin `lambda_name_taken`): its
  definition's level parameters, type and value, compared as two terms of one line of K
  (`expr_eq`), and its program (`edecl_same`); any other declaration under `CALLER.lam_N` —
  a constant of K, or a program of the table alone — refuses CALLER (`name_taken`), as the
  same declaration below CALLER is refused. Not passed over by the name alone, "a body read again regenerates
  the same": an author's function so named above CALLER was the lambda to the program and
  not to the definition — a theorem of the one accepted, the other run (2 proven, 1001
  printed), in the three readings alike. Not every author's name of a tool-made shape
  refused where it is declared: a name is taken when something takes it, and an equation's
  or an obligation's name under a function that has none is an author's to use.

## Files, modules and views

- Identity is module path + declared name, with a hash of the checked declaration; not the source
  text — layout, comments and form order change nothing; moving a file changes the identity.
- ★ No declaration takes the identity of a declaration of Init (`name_taken`), and no file adds to
  Init's namespace: `List.foo` in `std/init_list.shard` is `std.init_list.List.foo`. The library's own
  function carries Lean's word for the same idea under the library's module
  (`std.string.String.append`), and a file opens the one or the other. Not the library as programs
  attached to Init's own functions by `realize` — the older route, which the files beside the ties
  use, and the list file (`v3/std/init_list.shard`), by which everything on Init's lists runs until
  it moves to the library's own (`v3/std/list`): the
  library owns the definitions that run, and Init is what they are proven against (`LAW.md` §6, 58).
- `import` opens nothing and `use PREFIX` opens; one mechanism for modules and namespaces — both
  are name prefixes.
- ★ A citation that two visible names answer is refused naming both (`ambiguous_name`), a file's
  own name against a name of Init under an opened namespace included; not precedence for the
  file's own module, over Init or over anything — an upgrade of Init can then refuse a file that
  did not change, and the file is renamed or opens the namespace by name (`LAW.md` §6, 11).
- ★ LEAN'S LIBRARY IS OPEN IN NO FILE BUT BY ITS LINES (`LAW.md` §6, 66; `LANGUAGE.md`,
  "`Init`"; `scope.shard` `bare_cited`). A name of it is cited in full, `Init.NAME`, from
  any file, or bare under a `use` of `Init`, `(use Init Nat List)` or `(use Init)`; the
  language's own forms name Lean's constants by identity and turn on no line. Not every name of it
  open in every file, "the implicit `(use Init)`": the library's text could not be named `String`
  nor a character type `Char` — the owner: "I don't want odd artifacts from this migration
  to make the long-term shard design uglier." Turned down by the owner: precedence, the nearest
  scope winning with Lean's library outermost (ruling 11 stands); and a prelude, the library's
  `String` and `Char` open in every file with no line ("I would lean towards explicit behavior
  here"). Chosen by the owner between two put: EXACT lists, the first components a file cites and
  no others, against one whole `(use Init)` a file, which would collide with the library's own
  `String` where both are opened. The choices inside it:
  - NO IMPORT LINE, today: `(import Init)` is refused with a sentence that says what to write
    (pin `init_import_line`). It holds while the language's forms are defined on Init's constants
    and every load reads its export; it is not the end, which is the library owning what runs and
    Init an optional reference. Not visibility by an import: `(= a b)` then failed in a file that
    opened `Nat` alone, and a derived function could cite nothing in a file with no line. A
    departure from the owner's words ("import and use lines"), which they let stand: "We can skip
    the (import Init)".
  - `(use Nat)` opens Lean's namespace as `(use Init.Nat)` does, a Lean name having no prefix in
    K; not refused in favour of the `Init.` spelling alone — the owner: "(use Nat) is fine for
    now."
  - The rule stands in one place a reading: the candidates of a citation (`scope_keyed`) hold the
    name as written only where it is no declaration imported from Init; the program table's flat
    mirror (`etable.shard` `cited_in_scope`) and the Rust reader (`rank_lean`) the same. An
    operator's constant is cited by identity (`elab.shard` `elab_known`), not through the scope.
  - A name that reaches nothing is refused, in the three readings alike, where it could otherwise
    change a file's meaning with no word said: a DOTTED name in a pattern that is no constructor
    in scope, not the pattern's variable (`pattern_name`); a `let`'s stated type that stops at a
    type of Lean's library the file has not open, not passed over (`unknown_type`); and a function
    of Lean's library that a library gives a program to is Lean's by its identity (`scope.shard`
    `lean_named`; the Rust reader's `k_lean`), not bare because the program's table registers it
    under the library's module.
  - What a tool writes cites Lean's library in full through one function (`scope.shard`
    `cite_full`; for the code a search finds `code.shard` `code_full`): it turns on no file's
    lines. The same holds of what writes source outside the toolchain — the compile step's prover
    (`v3/compile/walk.shard`, `stop_walk.shard`, `claim_build.shard`) and the tactic libraries. A
    name such code COMPARES with a checked term's head is K's name and stays as it is.
  - A spelling alone reaches nothing of Lean's library. A file's token is fetched from the export
    only as the names it can be in that file, under an opened prefix or in full (`scope.shard`
    `lean_candidates`; `loader.shard` `init_demand`): else every file that joined two texts with
    the library's `String.append` brought Lean's text into the load. A token that spells a
    declaration of the export is NOTED and not fetched (`init_spelled`), not dropped — every
    decision that asks whether a name is Lean's would else turn on what a load had fetched. A
    proof step's names (`(unfold NAME…)`) are read as written, not through `cite_full`, which is
    for what a tool writes.
  - An inductive does not win over a view's `sig type` of its spelling: in a signature and a
    `type`'s fields the two are `ambiguous_type`, in all three readings (`scope.shard`
    `is_opaque_type`; pin `string_both`). Not the library's type preferred, which is the precedence
    ruling 11 turns down; not "a type wins over what is none" — a view's type then won silently
    over a definition that stands for a type and over another type's constructor.
  - A line names what its file cites, and nothing for the proofs kept beside it. A kept proof is
    written in its claim's scope as that stands (`term_source`): bare what the claim's lines open,
    in full everything else of Lean's; a line that later loses a name a kept proof cites fails that
    proof's replay, loudly, and the module is filled again. Not the names of kept proofs in the
    line — an author's line would serve a tool's text —; not Lean's names in full throughout a
    kept term — the text would still turn on the claim's other `use` lines.
  - A `use` line's words cite nothing: the names a load fetches are collected with a `use` form
    passed over (`loader.shard` `form_tokens`), else a build's read fetched what only a proof cites.
  - An item nothing needs is reported, `UNUSED M use=Init(ITEM)` (`loader.shard` `unused_items`),
    and not refused, one that names nothing at all included. By tokens: a binder spelled like a
    declaration can keep an item, never drop one. A load that reads programs alone, or that took a
    proof by a record (`--proved`), judges none: it never sees what only a proof cites.
  - A state a program starts over a session opens of Lean's library what its caller names
    (`proof_start`; `scope.shard` `VisAll`); not everything — `term_source` then wrote Lean's names
    bare, and a build program puts that text into a module made in memory, where no line opens
    anything. Not a line in the made module, nor a second spelling mode in `term_source`: the rule
    a file has is the rule a scratch state has.
  - An implementation is read after its view's leading directives, so what those open is open in
    it, the `use` of `Init` among them: the fork is the view's context, then the implementation's
    text.
- ★ THE RUST READER READS SOURCE TEXT BY A READER OF ITS OWN
  (`rust_bootstrap/src/plain/sexpr.rs`), the twin of `ast/sexpr.shard` function for function, over
  a file's bytes, with its refusals. Not the host parser (the crate `lexpr`, a Scheme reader)
  behind a pass that rewrites what it would misread, and not strings alone decoded in such a pass:
  every difference between a borrowed parser's dialect and the language's is a place where the
  trusted reader reads another program than the loader does — a dropped universe list or dotted
  tail made `(use Init.{1})` open all of Lean's library —, and each had been found only by a
  probe. What the loader refuses and this reader still passes over is `OPEN.md` §1's.
- A `type` opens its constructors for its own file; `(use M)` opens none, `(use M.T)` does — a
  prefix opens only what stands directly under it. An unused `use` is a lint (`UNUSED`), no refusal.
- ★ A hash is a fingerprint, never an authority: it is affine in a literal, so a preimage is one
  subtraction — pins compare declarations structurally, keys only report.
- ★ A view is a module's SPEC, and a consumer holds only its view: the parameters it declares (each
  `sig fn`, `sig type`, `requirement`, which K cannot unfold) and what it states in full (a type
  with its constructors, a definition, a structure, a function with its program). Not the
  implementation's bodies or its `eq_N`
  — a missing fact is stated in the view, not pried: the implementation may change freely, and a
  change of the view reaches its consumers (`LAW.md` rule 18). Not signatures alone, as a principle:
  a type that is shared vocabulary is stated in full, and so is a function whose text is the
  promise: one that takes a function has to be, since each consumer makes its own instance from
  the text (rule 8). The agent's choices where a view states a `fn`:
  - A function the view states runs AS STATED. Not a second program for a first-order function
    in the implementation, proven equal — a public definition with a hidden program is wanted
    only where K must compute through a function that also has to run otherwise, and nothing
    does: an implementation's `realize` of a view's first-order function is refused where the load
    joins the two readings (`duplicate_name`: not one program), and one that declares it again is
    `duplicate_name`. A `realize` of a view's function THAT TAKES A FUNCTION is accepted, as a
    `realize` of any template is: the implementation's own instances run the supplied body, which
    K holds equal to the view's text, and a consumer's instances are of the view's text.
  - A function the view states by a measure that owes a proof has its obligation as a PARAMETER
    of the view, which the implementation discharges with a `fulfills` (pin `view_fn_measured`).
    Not a `fulfills` in the view: a proof is the implementation's, and a view holds none.
  - Not templates instantiated through the link, which would let a function that takes a
    function hide behind a signature: the link joins finished programs and holds no template,
    and no one environment holds both sides. Nobody needs it.
  - A `record` stays refused in a view: its `make` and `with` are forms of the file that states
    it, so the implementation, another file, could not build one.
- Opacity is by not loading the body into the consumer's environment; not by a name gate — so no
  step (`rfl`, `decide`, `unfold`, `simp_only`) can see across a view, by construction.
- The implementation is checked in a fork with its declarations substituted at the signatures; not
  two same-named declarations with a lookup preference — K holds one declaration per name.
- A file in a directory that has a view is private (`private_module`) and carries the directory's
  path; not a facade of wrappers — a wrapper can lend a function the view's identity, never a type.
- ★ A view's signature may take evidence: a binder whose type is a proposition is part of the
  parameter's type and no part of the program's signature, as a `fn`'s is; not the words and
  their evidence packed into one structure so that a signature names no earlier parameter —
  it puts a wrapper before every low form and a constructor at every call.
- ★ A discharge is of the view's own type, by K: the fork hands K a constant of the parameter's
  type, as the main line holds it, whose value is the implementation's constant. Not the
  program signatures alone — evidence is no part of one —; not the requirement's text read
  again and believed: read under the names the implementation opens, `zero` was another
  constant, the implementation proved another statement and the load recorded the discharge
  (`v3/pins/loader/view_statement`); not a comparison of the two terms by K's equality of
  terms — it takes two nodes of one id and one hash for one node, and an id and a hash are no
  authority across two lineages.
- ★ WHAT A VIEW STATES IN FULL IS ONE DECLARATION (`v3/meta/loader.shard` `check_close`,
  `view_reread`, `reread_same`, `ci_same`, `ctors_same`, `term_alike`; `LANGUAGE.md`, "Checking an
  implementation"). The check
  of an implementation reads the view's text a second time, in a fork where a parameter is its
  implementation and the names the implementation opens stand beside the view's; a bare name of
  that text can be another thing there — a constructor of the type behind a `sig type`, a name the
  implementation opens. A consumer's proofs are of the main line's reading, the implementation's
  proofs and the programs it hands over of the fork's, and K joins the two by their names. Chosen:
  when a check ends the two readings are compared, every constant the main line accepted of the
  view's module against the fork's BY STRUCTURE — level parameters, type, a definition's value; a
  theorem by its statement, one the fork does not hold being the view's own, and a definition
  its proof made with it (`view_theorem_match`); a type's constructors with the type, which
  leave no record of their own and whose types hold terms (`view_type_reading`); an axiom the
  view trusts and a measured function's obligation, parameters no implementation stands under
  (`view_axiom_reading`) —, and a difference
  fails the check (`impl_view_reading`): the link is given nothing of it and nothing runs. The
  comparison is a walk of the two terms node for node that reads no node's id and no hash —
  each is minted by one line of K, and the main line and a fork count on from one number —,
  bounded, and where the nodes run out the two are not shown the same and the check fails. Not
  K's equality of terms (`kernel/expr.shard` `expr_eq`), which is right within one line and
  takes a pair of one id and one hash for one node. Not K asked whether the two are
  definitionally equal in the fork, which would let the honest module below load: every
  argument about the link then rests on that equality carrying a fork's proofs over to the
  main line's declarations, an inductive type's among them, where identity needs no argument.
  Not the trust that one text reads alike twice: with a view's `(def start () T (leaf))` and an
  implementation whose type behind `T` has a constructor `leaf`, a consumer's theorem is linked on
  no parameter and the run answers 1 where the theorem says 0 — nothing false accepted, each
  linked statement true of the linked definitions, and the program not the program of those
  definitions; a function the view states that takes a function has no program of its own for ONE
  IDENTITY, ONE PROGRAM to compare (pins `view_def_reading`, `view_fn_reading`). Not yet: the fork
  taking the main line's reading of what the view states, in place of reading the text again,
  which would also let an honest module load whose constructors are named as its view's
  functions — a larger change of the fork (`OPEN.md` §1).
- ★ The join of a consumer's `params=` with an implementation's `DISCHARGE` is K's check in a
  linked environment (`--link`, `LINK` records), built from the constants the load's
  environments already hold: the same terms, each discharged parameter's name the
  implementation's. Not a record printed where every parameter has a discharge — no
  environment of K would hold the closed theorem, the claim would rest on the loader's own
  comparisons, and two implementations proved from each other's laws each pass their check
  (`view_link_cycle`); not the consumer read again against the implementations — it could then
  use what the view hides; not copies under other names in an extension of the main
  environment — a renaming of proof terms outside K; not the parameters abstracted so that
  linking is an application — every declaration form would be generalized; not one
  environment with K told not to unfold — K is Lean's kernel, and opacity is by not loading
  the body.
- In a linked closure an obligation that the main line proved stands as what its proof rests
  on in the linked environment: the theorem that closed it enters there as any constant does
  (`loader.shard` `link_proved`). Not as what the proof rested on in the main line: a function
  defined by a measure has its obligation stated over the calls its recursion stands behind, so it
  would be linked with `params=` not empty, and a program on a view could have no loop but one
  over a list it held (pin `view_link_measured`). An obligation a fork proved from its own laws
  keeps its account, not checked a second time by the link; one an implementation proved from
  another view's laws is linked too (`view_link_measured_impl`). Where the proof does not enter,
  the main line's account stands and the proof's own `LINK-ERROR` says why.
- The link is asked for (`--link`); not run by every load that checks an implementation — K's
  own directory is a view, and every checked load of the toolchain with it as a root would
  check the toolchain's closure twice.
- ★ A file that an implementation imports and a consumer imports too loads in either order of
  the roots: the main line reads it itself, whether or not the implementation's check read it
  first, and the linked program takes of a check only what the main line lacks. The owner: "as
  long as it doesn't introduce a soundness issue, I think the first suggestion is fine." What a
  load proves does not rest on the two readings agreeing — the link is K's check in one
  environment —; what does is that the implementation's programs, made against the fork's
  reading, run against the main line's. So the loader compares the two modules' hashes after each
  root (`module_differs`): a fingerprint's report of a file changed while a load ran, no
  authority. The owner on that grade: "I think the doubled read with basic hashed validation is
  fine for now." Not an order the callers of the loader must know (consumers first), learned by a
  refusal that named neither file; not the fork's reading kept and the main line's skipped — the
  link reads the main line's constant, and the program would be the other reading's; not every
  file an implementation imports read once more when the check ends.
- ★ ONE IDENTITY, ONE PROGRAM, WHERE TWO LINES ARE JOINED (`v3/ast/prog.shard` `edecl_same`,
  `v3/meta/etable.shard` `es_clashes`, `v3/meta/loader.shard` `forks_agree`; `LANGUAGE.md`, "One
  identity, one program"). The PROGRAMS a load's own line and an implementation's check hold under
  one identity are compared term for term, every name in full, a type's constructors with its
  name, and a difference is an error of the load (`duplicate_name`; rule 19). Not the main line's
  taken with no word, on the ground that it is the same file read twice: `a.shard` declaring `b.f`
  and `a/b.shard` declaring `f` are one identity, and a program then ran otherwise than its
  requirement was proven. The fault is in what RUNS: K's own join of theorems takes one constant a
  name. The rest:
  - Not the modules' names compared — one module path can be two files, `w.shard` and the
    directory `w` —; not the dump's text — a text for the gates, and outside it the measure clause —; not the
    modules' hashes — they hold what K accepted and nothing of a function read as a program alone;
    not the refusal made in the Rust reader too — the loader is the gate, and the reader is
    trusted code (`OPEN.md` §1).
  - A constant of Lean's library which two files each REALIZE is no error: each realization is
    held to the constant by K where the load checks, and an implementation's own must not break a
    consumer that cannot see it (rule 18).
  - A function stands under a view's sig only from the CHECK of that view; not by where it is
    written, under which a file beside the directory passed for its implementation.
  - The measure clause and a numeral's kind are outside the comparison; two files that bring one
    identity with the SAME program are not refused across lines, where one line refuses the second
    (nothing runs otherwise than proven; `OPEN.md` §1).
- ★ THE TABLE A CONSUMER IS READ AGAINST HOLDS NO IMPLEMENTATION (`v3/meta/loader.shard`
  `Load.impls`, `ld_took`, `ld_linked`; pins `v3/pins/loader/view_order_type` and the others on its
  files). It holds what the load's own line declared, of a directory module its view; each check's
  programs are held beside it, and the LINKED table is made where a program leaves the load: run,
  valued, printed, emitted, searched, a tactic library's function called. Not an implementation's
  programs put into the one table at the end of its check: what the main line read after it could
  call a function the view does not show, or take an opaque type apart by its constructor — rule
  18 broken for programs, in one order of the roots. The owner: "go ahead with option 1 for the
  fix". Not each reader of the table taught to ask K whether a name is a parameter — a gate by
  name, which the next reader forgets; not the order documented, nor the roots sorted: a program
  that holds readings checks a directory when it chooses to (`check_open`). The linked table is
  made at each taking and not cached — a kept one would have to be kept right through every later
  declaration.
- K's seal is the directory `kernel/k` behind one view; not a view over the environment type —
  exporting the operations that build environments lets a forged one in through the API.
- An `axiom` is admitted only under `(trusts NAME)` in its own file and is a declared parameter
  every dependent is conditional on; not a load-wide trust list.
- ★ `sorry` admits nothing: the theorem is `PENDING` and citing it is refused
  (`pending_obligation`); not an axiom that lets dependents check.
- A type a view keeps opaque is implemented by a `type` or by a `structure`, and the structure is
  how such a type holds an INVARIANT: a `type`'s fields are data by position, and a proof about a
  field needs the field's name. Not the structure stated in the view in full, which a view may
  hold: what the type is made of — a list or some later buffer — would be every consumer's to
  depend on. The structure stands under the parameter AT ITS FORM, as a `type` does
  (`v3/meta/loader.shard` `impl_struct_enter`; one that is no type a program holds is
  `impl_type`), not on its first citation — what stands under a parameter would then turn on
  whether a later form happens to name it. Pins `view_invariant`, `view_type_no_program`.
- A load that reads programs alone passes over the proof of a view's requirement (`DISCHARGE NAME
  unchecked`), as it passes a theorem's, and over the proof of an obligation written in an
  implementation's file (pin `view_fulfills_obligation`). Not the proof run where it happens to go
  through: a build omits what its check checks (`LAW.md` §6, 43), and a proof that passes or fails
  by what the reading left undefined says nothing.
- A load that reads programs alone passes over a `requirement` that DOES NOT READ there, as it
  passes a theorem (`v3/meta/loader.shard` `decl_done`): a law of a function the view states in
  full states something of a `fn`, of which that reading holds no constant of K, and no program
  cites it; a view that states a function and a law about it is built so. Not every requirement
  passed over there: a `def` that holds a string literal cites a requirement of the text's view
  as its evidence (`utf8_ascii_sound`), so a requirement that reads is the parameter it is in
  every load. Not read there, nobody needing either: a view's `def` over a view's `fn`, and a
  `sig fn` whose evidence cites one (`OPEN.md` §1).
- A realized constant of the load itself is entered as a function head at its `realize`, in the
  load that checks and in the load that reads programs alone, and a caller above the `realize` is
  refused in both (`v3/meta/loader.shard` `realize_head`; pin
  `v3/pins/readings/realize_own.shard`); not by the pass before a file's forms alone, which cannot
  see the file's own definitions.
- The Rust reader reads a call of a view's function by the SIGNATURE's own binders
  (`plain/read.rs`): which arguments a call writes, and which are evidence and no part of the
  program. Not by the implementation's `fn`, which it reads after the consumer's body. A structure
  declared under the name of its view's `sig type` takes the parameter's place where it is
  declared (`plain/structure.rs` `implement`), the loader's rule. It refuses nothing the loader
  refuses; where the two readings still differ is `OPEN.md` §1's.
- THE LIBRARY'S TEXT IS A MODULE BEHIND A VIEW (`v3/std/string`; `LAW.md` §6, 61 and 64). Ruled:
  the type is the library's own; what its assertion says is the library's own definition of
  well-formed UTF-8; the library's work stands in modules. The agent's choices:
  - `String` is OPAQUE in the view and a structure in the implementation, a run of the library's
    bytes with the evidence a field. A consumer has `String.toUTF8`, `String.valid`, `String.ext`
    and each function's requirement.
  - The definition is an inductive predicate on a list of numbers, `Utf8`, a rule for each
    length of a character, its premises the tests of Unicode's table 3-7 written as `Bool`
    functions K evaluates. The decision `utf8_ok` is a separate definition of the view, proven
    sound and complete; a text's evidence is `Utf8` of its bytes' numbers and not
    `utf8_ok … = true` — the owner's "first wording".
  - In the definition a byte is a `Nat`; not Lean's `UInt8`, a bit vector over `Fin` in every proof
    about a byte, and not an `Int`. The rules bound every byte of a text below 245, so no separate
    range is carried.
  - The decision walks a byte a step and counts the bytes of a tested character still to
    pass (`utf8_go`), its look-ahead in three definitions that do not recurse. Not the
    obvious form — match the first byte, then one to three more, and go on with what is
    left —: a definition whose row tests and then matches deeper is given no equation for
    that row (`OPEN.md` §1), and no proof could step it.
  - The view's definitions get their programs by a `realize` in the implementation, each with the
    definition's own body: they are `def`s, and a `def` has no program. The digits'
    definition matches on its fuel, which a program cannot, so its program is a second function
    held equal to it by a theorem.
  - A requirement states what a function answers as an equation over the view's definitions and
    its other functions, so a second implementation is held to the same answers; not one-way facts
    alone (`fromUTF8?` answering only valid bytes), which the function that answers nothing would
    meet. Two are not determined: of `String.splitOn` the view states that its pieces with the
    separator between each two are the text, which fixes no cut, and `String.replace` is stated
    through it — that the cuts are at every place the separator stands needs a proof nobody needs
    yet.
  - The names are Lean's words under the library's prefix (rule 17); `String.ofNat` and
    `String.ofInt` where Lean has `Nat.repr` and `Int.repr`, which the library cannot bear beside
    Init's.
- THE LIBRARY'S TEXT IS PROVEN TO BE LEAN'S IN FILES APART (`v3/std/tie/string.shard`,
  `tie/char.shard`; `LAW.md` §6, 58 and 61). Ruled: the proofs that tie the library to Lean stand in
  files a consumer does not load, and CI checks them. Well-formed UTF-8 is Lean's
  `ByteArray.IsValidUTF8`, a text is a `String` and back, and its functions are Lean's of the same
  idea; the cuts have no tie, a text being cut by functions of the library's own where Lean's of
  those names go by positions, slices and patterns (ruling 58). The agent's choices:
  - The tie is a CONSUMER of the module: it sees the view, cites its requirements, and the
    link leaves no parameter under its theorems. Not a file inside the module's directory,
    which would see the structure — a tie stated on the view holds of any implementation.
  - It is a plain file under `v3/std/tie/`, and not a module: it holds no function a program runs
    and no program's file imports it. Ruling 64 is about what a consumer's proof may step into;
    this file has no consumer.
  - It goes through Lean's VALIDATOR, a Bool against a Bool, and not through characters — Lean's
    definition says "the encoding of some list of characters", and going by it means an analysis of
    the bits of an encoded character and of a decoded one, the same work twice.
  - The programs of Lean's own functions stand beside the ties that cite their equations
    (`init_string.shard`, `init_utf8.shard`, `init_bytes.shard`); not deleted — taking the
    equations into the ties as plain theorems is proof work with no consumer.
  - A fact of one byte, or of a first byte's class and the six bits after it, is TRIED ON EVERY
    SUCH NUMBER, K running the test (`all_below`), at most some thousand cases; not by lemmas on
    `Nat.land` and case analysis by hand, some hundreds of lines for the same facts.
  - The facts of the definition it needed (`utf8_two_range`, `utf8_three_range`,
    `utf8_four_range`) are requirements of the view, not proven again in the tie: any consumer may
    want them.
  - What the module's own files cite of Init is tested, not what a load fetches: the gate reads the
    loader's `--facts` of the directory alone and refuses a row of Lean's text, bytes, words or
    characters. A citation is where a fetch begins.
- A VIEW REGISTERS WHAT `=` CALLS AT ITS OWN TYPE (`v3/meta/loader.shard` `view_derived`;
  `LAW.md` §6, 61): a view holds `(derive TYPE (CAPABILITY by NAME)…)`, and every consumer has the
  entry with the view. "B is the direction that looks most reasonable, and if the view cannot hold
  the registration then that is one of the things to be fixed first." Not a row for `=` at the
  library's text in the readers of programs: a type special by its name in the trusted reader (rule
  26). Not `=` refused at two texts, `String.beq` written out: `=` would then decide numbers and an
  author's own types and not text. The agent's choices:
  - Only a derivation that GENERATES NOTHING stands in a view, every capability a procedure the
    view names; `(derive T eq)` there is `view_form` — a consumer derives at a type the view
    states in full itself, and a `sig type` has no constructor to generate from.
  - For a type the view itself DECLARES and no other (`view_derive`): an entry is visible
    wherever its module is, so one for another module's type would reach every consumer of
    this view and meet that type's own entry there (`ambiguous_decision`). A consumer
    registers for any other type itself.
  - In the check of the implementation the view's registration is read where it stands, by then
    the implementation's function, and is PASSED OVER where the implementation made an entry of its
    own for that type and capability. Not refused as `derive_duplicate`, which would forbid an
    implementation the generated decision of the very type it exports. Any two decisions of one
    proposition are equal, so which of the two a test calls changes no value.
  - Not a rule of names (`=` at `T` calls `T.decEq`): a second way beside the table, and a
    procedure registered `by` has any name.
  - The Rust reader reads such an entry too (`rust_bootstrap/src/plain/settle.rs` `cmp_cond`) and
    calls the one decision in sight. It reads LESS than the loader, and says so: two in sight
    (`ambiguous_decision`), none (`no_decision`), and an operand seen at another type
    (`decision_operands`), where the first operand's type would pick another instance's decision
    (`OPEN.md` §1). A derivation that generates is not read. Pins `v3/pins/readings/box_eq`,
    `big_literal.shard`.
  - No tie to Lean's is stated for `String.decEq`: a decision is fixed by its proposition.
- A STRING LITERAL IS THE LIBRARY'S TEXT (`LAW.md` §6, 61; `LANGUAGE.md`, "A string literal is the
  library's text"). Ruled: `"…"` is the library's text in every file; K checks each literal's
  validity ("1: your lean is fine"); a file that holds a literal is given the module's view on
  demand ("2: your lean is fine"). The agent's choices:
  - The term is `String.fromUTF8Nats BYTES EVIDENCE`, the text of bytes written out as numbers
    with the evidence that they are `Utf8`: `(utf8_ascii_sound BYTES (Eq.refl true))` where every
    byte is below 128, `(utf8_ok_sound …)` otherwise. `utf8_ascii` is a second decision in the
    view, written as K evaluates fastest; not one decision for every literal — the general one
    passes a count along and tests three more shapes a byte, and nearly every literal is ASCII.
  - Not `String.fromUTF8`, Lean's word for the function from a byte array with its evidence; not
    `(String.fromUTF8 (ByteArray.ofNats BYTES) …)`, whose evidence K cannot compute through a
    view's functions, and by which the trusted reader would know two functions by name where it
    knows one; not the name `String.ofNats`, which reads beside `String.ofNat`, a number's digits.
  - The bytes are built by the elaborator as a term, a cell a byte, and not read as a `(list …)`,
    which counts a level of the elaborator's depth an element.
  - No definition is made for a literal, which K would unfold once, and no literal node stands in
    the program trees: names no source states, for speed alone. The owner, of the cost: "Don't
    worry about the time increases from this. The main point is to outline the correct behavior
    and clean logic, then use compile-time refinement and eval-time tricks to buy back speed when
    it matters. For now, focus on building api surfaces that let consumers define their algorithms
    cleanly."
  - On demand is an IMPORT THE LOADER WRITES before a file's forms, with a name of the system's own
    (`shard.string`) by which the readings know the file's literals are the library's; not a second
    kind of need beside the base's — the base is a text the loader holds, the module a directory
    under the root. It is asked of every declaration form, a theorem's too, so that the three
    readings hold the same modules; a path in an `import` is no literal; the module's own files are
    never asked. A file that names the type opens the module itself: the import is given, no name.
  - A LITERAL'S BYTES ARE THE LIBRARY'S LIST BY IDENTITY. The readings of programs take the
    function and the list of the bytes by identity, as the elaborator's term has them: the text
    module's `String.fromUTF8Nats` and the library's `List` with its `nil` and `cons`
    (`std.list.List`; `scope.shard` `text_list`), the list that function takes. Not by their
    spelling through the file's scope: a literal means one thing in every file, whatever the
    file makes of `List`, `cons` and `nil` — a type `List` of its own, Lean's `List` opened, the
    library's opened (`v3/pins/readings/own_list_text.shard`, `lean_list_text.shard`). The
    text's view imports the list's, so the list is in every reading that was given the text
    module; where it is not in sight the literal is refused (`no_list`). A string registers
    nothing of Lean's `List` in a reading of programs.
  - A proof that needs a literal's bytes cites a lemma (`kernel.util.run_lit`, from the views'
    requirements); no proof step computes through the module (`LAW.md` §6, 64).
  - Not built: a record of a file's check under `--proved` for a file that holds a literal, which
    sees a view (`OPEN.md` §3).
- THE LIBRARY'S ROOT (`LAW.md` §6, 61: "For how to find the text module, your lean looks
  reasonable."; `LANGUAGE.md`, `import`). A load whose root holds no `std` is given the directory
  the library is read under (`--std-root`, the view's `session_std_root`, the Rust reader's
  option). Turned down: every small root moved under the tree's. The agent's choices:
  - It is a MOUNT, not a second root: every path of the load that begins `std/` is asked of the
    host under that directory, at the one place each reader builds a host path (`loader.shard`
    `root_path`; `path_of`), so a file reads the same under either arrangement. With the option,
    `std/` under the load's own root is not read.
  - Not a list of directories tried in order: a file found in two would be chosen by an order (rule
    13). Not a map from any prefix to a directory: one library, and nobody needs a second.
  - The option names the directory that HOLDS `std`, as `--root` does, and not `std` itself. A file
    of the library may be named on a command line by the path it has on the host as well as from
    the root (`named_rel`), the root tried first.
  - Its value is a directory under the working directory; an empty, an absolute or a climbing one
    is REFUSED by both readers, which would else read it differently with no error. Not built: a
    library's root anywhere on the host, which wants the loader's paths reworked (`OPEN.md` §1).
- ★ A PROGRAM IS LINKED BY REACH; NOBODY NAMES A DIRECTORY TO RUN ONE (`LAW.md` §6, 61;
  `LANGUAGE.md`, "Linked by reach"). Proving needs only the view; a program that leaves a load is
  linked by what it reaches, each such view's implementation checked on its own; naming a directory
  is the override and no obligation. Not the implementation linked only where its directory is a
  root of the command, the owner turning it down: "A custom flag to point the interpreter at the
  string module specifically is a bit odd, and the best comparison I have off the cuff is rust's
  `core`. Shard does have a degree of freedom past that, but we don't want to make everyday use
  unnecessarily clunky." One rule for every view, not one for text ("agreed, let's push this to
  both remotes and build it": a checkpoint). The agent's choices:
  - ONE CALL OF THE TOOLCHAIN'S VIEW, `program_linked`, asked before a program leaves; the places
    one leaves (`program_text`, `program_c`, `program_run`, `program_value`, `tactic_run`, a
    search's ground) stay pure and link what the session holds by then — folded into each of them
    it would give five signatures a World and a session handed back. `load` and `prove` ask; NOT
    `find`, for which a view's function with no implementation is an unknown it may be asked for
    (`--hole`): its subject's directories are named to it.
  - WITHIN REACH is what the entries call and what those call (`reach_within`), so a view the
    entry does not reach is not checked, and a load that leaves no program reads none. Not every
    view the load read, which is the Rust reader's rule: the two agree where every program is
    printed. A dump, an emit and a lowered run take the whole program and are linked by every
    function's reach.
  - THE CHECK IS A KEPT CHECK'S: a fresh start (`kc_start`), the directory its one root, under
    `--kept` the kept check itself, else the same check with no record (`own_check`). The load
    rests on it as on a kept check, and THE LINK REFUSES SUCH A LOAD (`link_kept`): K's join of
    theorems still names its directories, each checked in a fork of the load. Not a named directory
    checked on its own as well: the link would take an implementation from another lineage of K's
    environments, which is the trust base's and the owner's.
  - A `REACH DIR` record, then the check's lines; a check that does not pass is the load's failure
    and nothing runs. A BUILD NAMES NO DIRECTORY: the `REACH` lines of its emit are the directories
    whose files enter the binary's stamp.
  Not built, nobody needing it: a second implementation for a view, named by whoever owns a build
  (`LAW.md` §6, 42, its open point).
- A MODULE MADE IN MEMORY IS GIVEN THE TEXT MODULE, AND NO PROGRAM IS ASKED FOR IT (`META.md` §4.2;
  `mod_texted`, `ck_texted`). Where a reading a program holds stops at the import the loader wrote
  for a literal, the session loads the text module and reads on, as it does the base. Not the need
  handed out as any import's: every program that holds a reading would carry a case for a module it
  never named. An `(import "…/std/string")` an author wrote is a need as any other.
- THE LIBRARY'S BYTE AND ITS RUN OF BYTES ARE TWO MODULES BEHIND VIEWS (`v3/std/uint`,
  `v3/std/bytearray`; `LAW.md` §6, 68 and 69). Ruled: the names, `UInt8` and `ByteArray`, with the
  other widths to follow; and, each by assent to a stated lean: a byte has no arithmetic until
  something needs it; a run of bytes is opaque; the host hands plain data and the library converts.
  Turned down with those: Lean's wrapping arithmetic now, with no user; `ByteArray` stated in full
  as a list of bytes, on which every consumer's proof would rest; host calls declared at the
  library's types — an engine would then read through a view, against rule 26, and the host would
  be trusted for a type's invariant. The agent's choices:
  - `UInt8` is a structure the view states in full, `(toNat Nat) (toNat_lt (< toNat 256))`, as
    `Char` is. Not Lean's form, a structure over a bit vector over a `Fin`: three constructions
    under every proof about a byte; not opaque: a scan takes a byte's number at every step, and a
    type a caller takes apart is shared vocabulary. No operator and no numeral stands at a byte.
  - `UInt8.ofNat` is Lean's, a number modulo 256; `UInt8.ofNat?`, which answers nothing from 256
    up, is the library's own, as `Char.ofNat?` is. `UInt8.ext` is the library's word where Lean's is
    `UInt8.toNat.inj`, one name with `Char.ext`, `String.ext` and `ByteArray.ext`.
  - Each width is to be a type of this shape, not one type that takes its width: a program's
    type takes no value as a parameter, and Lean's are separate types too.
  - `ByteArray` is known by the list of its bytes, the library's list (`v3/std/list`):
    `ByteArray.toList` and `ByteArray.ofList` are
    each the other's inverse, and every other function has a requirement that gives its answer
    over that list, so a second implementation — a packed buffer, when the compiler has one
    (`SHAPE.md` §5) — is held to the same answers.
  - The names are Lean's where Lean has the function. `ByteArray.ofList` stands for Lean's
    `List.toByteArray`: a function under `List.` in a module of the library would be ambiguous
    beside every `(use Init List)` (ruling 11). `ByteArray.get?`, `ofNats`, `toNats` and `compare`
    are the library's own.
  - `ByteArray.get?_is` is stated at `List.get?`, the list module's name for Lean's
    `List.get?Internal`, and the requirements spell the list module's functions (`List.append`,
    `List.take`, `List.drop`, `List.length`, `List.map`): a consumer's proof cites the list
    view's laws, and a lemma of Lean's reaches a run through the ties (`v3/std/tie/list.shard`).
  - The byte array's implementation is a consumer of the byte's view and of the list's, as any
    file is. No engine,
    no erasure and no reader knows the two types: a byte is a cell over its number and a run a cell
    over its list.
  - Inside, the two functions between a run and a list of numbers (`ByteArray.ofNats`,
    `ByteArray.toNats`) are loops with an accumulator, proven to be the maps the view states them
    as; not the library's `List.map`, which keeps a frame of the stack for each element of what may
    be a whole file.
  - They are proven to be Lean's in a file apart (`v3/std/tie/bytes.shard`), a consumer of the two
    views. Not tied: `UInt8.ofNat?` and the order of two runs, for which Lean's library has no
    function, and the two decisions of equality.
- A TEXT IS A RUN OF THE LIBRARY'S BYTES (`v3/std/string` on `v3/std/bytearray`; `LAW.md` §6, 69):
  `String.toUTF8` answers a `ByteArray`, `String.fromUTF8` and `String.fromUTF8?` take one, and what
  well-formed UTF-8 is stays the definition over numbers. The agent's choices:
  - A REQUIREMENT IS STATED OVER THE BYTE ARRAY'S OWN FUNCTION WHERE IT HAS THE ONE MEANT (joined,
    the size, a cut, the order), AND OVER THE NUMBERS ELSEWHERE (the digits, the tests of a prefix
    and an infix, a text of characters, `String.valid`), which the view's definitions are stated
    of. Not every requirement over the numbers: a cut would then make a run of a piece of a list,
    where the byte array has the piece. No abbreviation for a text's numbers in the view: one
    spelling, and a view's `def` has no program for a consumer today.
  - The byte array's view states what a run's numbers are (`ofNats_toNats`, `toNats_ofNats`,
    `ext_nats`, `length_toNats`, `toNats_append`, `toNats_extract`), though each follows from its
    other requirements: consumers would each derive them.
  - Inside, what is asked of the bytes as a run is the byte array's function, and what a definition
    states of numbers runs on the run's numbers, a pass each way. Not a second set of programs at
    the bytes, each proven the definition's: speed is bought back when something needs it (ruling
    61).
- ★ THE LIBRARY'S LIST IS A MODULE BEHIND A VIEW, ITS TYPE PUBLIC (`v3/std/list`; `LAW.md` §1,
  "The library owns what runs", and §6, 58 and 64). Chosen: the type is stated in full, `(type
  (List a) (nil) (cons a (List a)))`; a function that takes no function is a SIGNATURE WITH LAWS,
  as ruling 64 gives — `length`, `append`, `reverse`, `take`, `drop`, `get?`, `head?`,
  `replicate`, the implementation hidden and free to change —; a function that takes a function
  is PUBLIC IN FULL, by rule 8 — `map`, `filter`, `foldl`, `foldr`, `any`, `all`, each consumer
  making its own instance of the view's text. Not the type opaque: 30 types of the tree hold a
  list of themselves, which K admits only under an inductive type it holds, and 1,555 structural
  recursions and the list form take a list apart. Not every function stated in full with its
  program inside: it would reopen ruling 64, and needs the join's identity rule changed — a
  view's first-order function is one program in both readings (ONE IDENTITY, ONE PROGRAM). Not
  Lean's `List` kept, the library owning the functions alone: the library's `List.length` and
  Lean's would answer one bare name. Inside it:
  - The names and the definitions are Lean's, ported (rule 17). `List.get?` is Lean's
    `List.get?Internal`, and `filter` tests by `if` where Lean matches on the test. The laws are
    each signature's defining equations under Lean's names and the facts about it the tree cites,
    thirty-five requirements.
  - The six stated in full stand ABOVE the signatures in the view, so that an implementation's
    function may call them: the check reads the view in order (`LANGUAGE.md`, "What a view
    holds").
  - No function of the implementation keeps a frame of the stack for an element: each signature
    is a loop that carries what it has made, or one match, and its defining equations are proven
    of the loop. `map`, `filter` and `foldr` run as the view states them and return through each
    element — the public text is the program; a function that takes a function cannot stand
    behind a signature, the link joining finished programs and holding no template (`OPEN.md`
    §3).
  - That the type is Lean's `List` and each of the fourteen functions Lean's of its name is a
    file apart, a consumer of the view (`v3/std/tie/list.shard`), through the two conversions
    of the crossing (the entry below): each signature is proven
    Lean's from its defining equations alone.
  - The text's and the byte array's modules are its consumers (the entry below). The toolchain
    and K, the host file and the tree's other programs stay on Init's lists, by the list
    file's programs (`v3/std/init_list.shard`), each until it moves; the compile world is not
    ported with them (`LAW.md` §6, 68).
- ★ THE TEXT AND THE BYTES ARE STATED OVER THE LIBRARY'S LIST, AND THE CROSSING IS A CALL AT THE
  SITE (`v3/std/string`, `v3/std/bytearray`, `v3/std/list_init.shard`; `LAW.md` §6, 58 and 64).
  Every list a function of the two views takes or answers, and every list in a requirement or a
  definition they state in full, is the library's `List`. The two implementations are consumers
  of the list's view: neither imports the list file, a proof step about one of the list's
  signatures cites a law of that view and none computes through one (rule 18). A file on Lean's
  lists that calls such a function writes the crossing at the call — `(List.toInit
  (ByteArray.toList b))`, `(ByteArray.ofList (List.ofInit l))`, `(List.toInit (String.splitOn s
  sep))`, `(String.intercalate sep (List.ofInit xs))` — and opens `std.list_init` beside Lean's
  `List`; a crossing goes when its file moves to the library's list (`OPEN.md` §3 counts them).
  Not both lists opened in one file: one bare name would answer two things, which is refused
  (ruling 11). Not the text's and the byte array's views kept on Lean's lists until every
  consumer moved: the views are the spec, and the library's own modules are the list module's
  first consumers. Not everything outside the compile system moved at once: K and the toolchain
  moved in a step of their own, with the full replay behind it (the entry below). Not a second set of the views'
  functions under other names for Lean's lists: two names for one function, and each site
  would change as much. Inside it:
  - THE CONVERSIONS ARE DEFINITIONS, WITH LOOPS FOR PROGRAMS. `List.toInit` and `List.ofInit`
    are each defined by structural recursion, `nil` to `nil` and a `cons` to a `cons`, so K
    computes one on a list written out, a proof may close by `rfl`, and each is the other's
    inverse on no parameter; each runs as a loop that keeps no frame of the stack for an
    element, attached by a `realize` in the same file whose equation is proven there
    (`toInit_loop`, `ofInit_loop`). Not loops alone: K cannot compute through `List.reverse`, a
    signature of the list's view, so a list written out would not evaluate across the
    crossing, and a proof over one would rewrite a cell at a time. Not structural recursion alone: a file of megabytes crosses, and an
    engine's stack is small.
  - The conversions stand in a plain file of the library, which a program imports, and the file
    that ties the list to Lean's imports it (`v3/std/tie/list.shard`); not in the tie, which no
    program's file imports.
- ★ K AND THE TOOLCHAIN ARE ON THE LIBRARY'S LIST, WITH EVERY PROGRAM WRITTEN ON THE
  TOOLCHAIN'S VIEW (`LAW.md` §1, "The library owns what runs"; §6, 43, 64, 67 and 68). The
  toolchain's public data carries lists — a source tree's, K's declarations', the signatures
  of the two views —, so a program that holds a value of the toolchain's is on the
  toolchain's list: `v3/kernel`, `v3/ast`, `v3/meta`, the two commands and their test
  programs moved together with the files outside them that import a toolchain file and name
  a list — the compile system's libraries and build programs that a build runs, the
  search's, a tactic library. Per file: `List` leaves the `(use Init …)` line, `(use
  std.list)` and `(use std.list.List cons nil)` stand for `(use Init.List cons nil)`,
  `List.get?Internal` is `List.get?`, and a crossing goes where both sides are the
  library's. No rule of the loader, of a reader or of the evaluator changed, and K's closure
  holds the list module's programs where it held the list file's. What the compile system
  proves of and compiles — claims, meanings, the models, `compile/lib` — stays on Lean's
  lists with its kept proofs, none of it importing a toolchain file (ruling 68); so do the
  host file, the formatter, `calc`, the other programs and the pins, a step of their own.
  Inside it:
  - THE ENGINES' EDGES STAY LEAN'S, AND A FILE ON THE LIBRARY'S LIST CROSSES THERE. The host
    file is not edited (ruling 70): a command makes its arguments the library's list,
    `(List.ofInit args)`, or matches Lean's constructors in full where it takes them apart in
    the pattern; the evaluator's driver crosses where it performs a host call (`meta/ev.shard`
    `host_nats`, `host_held`). Not the host file's functions offered a second time over the
    library's list: two names for one function, in a file that is to go.
  - A TACTIC LIBRARY'S TEXT STAYS LEAN'S LIST OF NUMBERS. The evaluator supplies a text by
    the identity of its type (`meta/ev.shard` `list_ctors`, over `ast/prog.shard`'s cells,
    which are Init's constructors), so a tactic library whose own lists are the library's
    names Lean's list in full at its entry and crosses inside
    (`v3/examples/tactic/bool_split.shard` `solve`; the model's `derive_block`). Not the
    evaluator's door taught the library's list in this step: it is a rule of the evaluator,
    and the door's type goes with the host's lists. Turned down for this step, not for good.
  - A file that holds the toolchain's values AND a list of a file that stays on Lean's names
    Lean's list in full for the second (`(Init.List T)`): the model's tactic library, over
    the model's listing tables.
  - `run_lit` (`kernel/util.shard`) states a literal's bytes as `(List.map UInt8.ofNat
    NUMBERS)`: the map is the list view's, stated in full, so K computes it, and no crossing
    stands in K's files.
  - The generated table of reference rows (`kernel/k/accel_pins.shard`) was not made again:
    its rows are list forms, read by the file's scope, and the lines that open the list are
    in the header an author writes.
- ★ THE TOOLCHAIN'S RAW INPUT IS A RUN OF THE LIBRARY'S BYTES (`LAW.md` §6, 69): the source reader,
  the JSON reader, the Init index, the records of kept and proved checks, SHA-256 and a run's
  arguments take a `ByteArray`, and what is text is a `String`. The choices inside it:
  - A READER RECURSES ON THE LIST OF BYTES, `(List UInt8)` asked once of the run, and tests a byte
    through its number (`byte_is`); not on the run's NUMBERS (`ByteArray.toNats`): a pass over the
    file, and a token made again of numbers the type no longer knows to be bytes. Scanned as bytes
    a token's bytes are the very cells read.
  - A string token may hold any bytes and is a `ByteArray`; a symbol passes the text module's
    decision (`String.fromUTF8?`). K's literal (`LitStr`) and the program trees' (`LStr`) hold a
    `ByteArray`.
  - JSON's refusal of bytes that are no UTF-8 is the PARSER's, made once where a string ends
    (`v3/kernel/json.shard` `text_of_rev`), and no accessor can refuse; so a line of the export
    whose string is no UTF-8 is no JSON, and K's read ends there as at any other malformed line.
    `parse_hex4` accepts a `\u` escape loosely (one digit of four that is no hex digit can pass):
    the export holds none, and nobody asked for it tighter.
  - K's view takes the run (`process_lines`), and the loop inside goes on from the list a parse
    leaves (`process_lines_go`).
  - The index's order is the byte array's (`ByteArray.compare`), a proper prefix first.
  - THE EVALUATOR'S WIRE STAYS ON PLAIN LISTS: it builds and reads a subject program's cells by
    the types the subject declares; a run's arguments cross to it once (`argv_wire`).
  - The compile step's drivers and the x86 model's tactic library keep their lists of integers and
    convert at their edge (ruling 68).
- ★ THE OLDER PATH'S HOST CALLS STAND IN ONE FILE ON PLAIN DATA UNTIL THEY GO (`v3/std/host.shard`;
  `LAW.md` §6, 69 and 70): the World, seven externs on plain data — a run of bytes a list of
  naturals, an offset, a count and an exit code integers — and below them the same calls over the
  library's `String` and `ByteArray`. The toolchain's own programs, `calc` and the formatter stand
  on it. It is frozen: no host function and no contract on axioms is added. A program is to reach
  the outside through the kernel's view (`v3/os/world`) with the platform's functions ordinary
  libraries over it, as compiled programs do today; an engine does not yet run a program on that
  view, and the arc that moves the rest is not designed. While it stands:
  - Not a host file of the kernel's own beside it; not externs on integers, a pass through integers
    at each call.
  - The evaluator's driver, which performs a subject's host calls by the types the subject
    declares, takes a run of bytes at an extern as `(List Nat)` or `(List Int)` — both, since pins
    and the search's tasks declare externs of their own on integers — and Lean's `ByteArray` at
    none (`ev.shard` `wb_tags`). A number that is no byte goes to the host by its remainder modulo
    256 (`host_nats`), as on the other engines.
  - The contracts' axioms are stated over the externs as declared. The formatter's `run_ok` says
    the chunk written is, NUMBER FOR NUMBER, the numbers of `fmt`'s text (`same_nats`); not the same
    bytes modulo 256, which would hold of a chunk with a number from 256 up.
  - A program opens the host file by a list of names where its own names meet the host's
    (`(use std.host World args_bytes …)` in the formatter: two `print`s; ruling 11).
  - THE HOST'S OWN LISTS STAY INIT'S. The seven externs hand and take Init's `List`, and so
    does every list the file's own functions hand or take (`args_bytes`, `args_text`,
    `texts_of_runs?`, `runs_of`: a command line is a list of the host's). Where a function makes
    a run of the host's list, or the host's list of a run, it crosses — `(ByteArray.ofNats
    (List.ofInit a))`, `(List.toInit (ByteArray.toNats b))` —, the byte array's two functions
    being stated over the library's list; no function is added and no extern changed. Not the
    externs or the engines' cells moved to the library's list: the host calls are frozen and
    are to go (ruling 70), and 155 calls of the raw externs in 66 files hand them Init's lists.
    Not `args_bytes` and `args_text` on the library's list: every program's entry matches on
    them with Lean's constructors.
  - A generated `T.render` answers the library's run of bytes, made by
    `std.bytearray.ByteArray.ofNats`, cited in full (ruling 66). A DERIVED RENDERING CONVERTS
    ONCE AT THE END: it gathers its codes on Init's list, as the renderers of `Nat`, `Int`,
    `Bool` and a text are written (`v3/std/derive.shard`), and `T.render` makes the library's
    list once, `(ByteArray.ofNats (std.list_init.List.ofInit (T.renderOnto a
    Init.List.nil)))`. Not the renderers moved to the library's list: the compile system's
    programs call them with Lean's lists (ruling 68).

## The toolchain as a library

`META.md` is the design and the owner's words; these are the choices made inside it.

- The view's calls are functions of their own over the toolchain's (`v3/meta/api.shard`), and its
  `Session` and `Proof` are types of their own around `Load` and `El`; not the existing functions
  and types renamed to the interface's names — `El` and `Load` stand in thousands of signatures.
- A call that can refuse answers `(Tried A)`: `Done`, or `Refused` with a symbol a program tests
  and a message for a person; not one result type per call, as the toolchain has inside (`ERes`,
  `TStep`, `TacRes`) — a client would open a namespace for each to read answers.
- A single step is `goal_step`, not `step`, and the writer to text `source_text`, not `write`: a
  client opens the view whole, a name two visible declarations answer is refused, and those words
  are taken by the functions of ordinary programs.
- `proof_start` is a state over all a session holds and `goal_new` a goal for a statement under
  hypotheses; not a proof state from a theorem being added alone — a program works with terms
  before it states anything, and a prover makes goals of its own.
- A prover's `apply` or `rw` leaves a premise it gives no block as a goal; a script's must give each
  premise its block (`apply_goals`). Not the script's rule for both — a prover working one step at a
  time has no block to give, it has the next call.
- The steps given a checked term take the hypotheses `goal_open` answered; not a term over locals of
  the step's own opening — each opening makes locals of its own, so a term made before the step
  would speak of others.
- The toolchain's public data stands in plain files outside the sealed directory, in `v3/ast/`:
  `Node`, `EArg` and `Tried` in `script.shard`, the records of a load (`Rec`, `Req`, `Fill`,
  `SrcTally`) in `records.shard`, a run's answers (`RunRes`, `Emitted`) in `prog.shard`. This is
  the present arrangement and no rule: a module's public types may equally be stated in full in its
  view, as the library's are. Not types left in the private files that use them — a client could
  name the type and none of its constructors — and not accessors of the view for the records: the
  answer of `add` is made of them, and a driver prints every one.
- The link of the view's client is a gate (`toolchain_check.sh`). The client gives each of its
  provers its statement as a parameter so that it links: the parser's answer on a literal, handed
  to a call of a view, is an equation K cannot check in the linked environment (`OPEN.md` §1).
- A source tree is written to text by `source_text` (`v3/ast/sexpr.shard`), which reads its own line
  back and compares the trees; not a list of the symbols that cannot be written — the reader is the
  definition of what reads back, and a list would be a second one to keep in step.
- Text that is kept goes through `source_text`, and a sidecar entry with no text refuses the file;
  not the unchecked printer with a check at the next load — a stored proof that reads back as
  another fails far from what wrote it. A message keeps the unchecked printer: a refusal that cannot
  show its tree helps nobody.
- Two trees are compared as trees (`sexpr_eq`; the formatter's gate `reads_same` too); not by their
  printed text, which is one text for a symbol holding a space and for two symbols.
- The writer of a program's term takes the place the term is to stand in — a module's scope, the
  variables there with their types, the type expected (`code.shard` `code_source_at`); not the
  session and a list of names. A tree is exact at a place: what a bare name reads as is decided by
  the `use` lines of its file, and the reader types a row by its scrutinee.
- That tree is read back by the reader that makes programs (`classify.shard`), and compared; not by
  the elaborator. What the search claims is that `ev` answered yes on this program, so the check is
  that the tree reads as this program. Whether the form is also a definition is the loader's to say
  when the form is added.
- Two program terms are compared with a call to a function and a call to an extern of the same name
  taken as one term (`code_same`); not constructor for constructor — which of the two a head is
  belongs to its declaration, and a function a search is finding is an extern until its code is
  placed.
- A loaded module keeps what its scope was made of (`Loaded`: `ident`, `opened`, its closure); not a
  second reading of the file's directives when a writer needs the scope, which would be a second
  statement of how a file's scope is made.
- An answer whose code has no source is reported with the refusal in the code's place; not dropped,
  and the search not failed. It was found and replayed, and that is the search's claim.
- The writer of a program's term writes the forms a search finds and refuses the rest (`no_source`);
  not every form — a writer nothing exercises is a writer nothing checks.
- `term_source` takes the proof state and the term; not the hypotheses and the module beside them —
  the state holds the hypotheses' names and the scope, and a second source for either could only
  disagree with it.
- A term written as source is the same term when K's structural comparison holds (`expr_eq`), which
  leaves out binder names and marks; not equal with those too — neither enters a judgment, and a
  term that mentions a local under a binder of the same name has no source unless the writer may
  rename the binder.
- The writer of a term always answers a tree, with a gap where it could not write (`source.shard`
  `src_gap`), and the check refuses a tree with a gap; not a writer that fails — the display for a
  person is the same tree without the check.
- The gate of `term_source` is a mode of the loader (`goals`): every goal a block's proof met,
  written back and read again, run by the pins test in its second pass. Not a walk of each proof by
  a test of its own, which would be a second copy of the engine's.
- That gate fails under a floor of goals met (`goals_floor`, 4,500); not on the refusals alone — a
  reading that leaves the mode out writes nothing back, refuses nothing, and would pass.
- `arith` brings an absolute value's rows in stages — the rows without it, then its two bounds, then
  the equations — each only where the stage before is not refuted; not all at once. A proof that
  needs nothing of an absolute value keeps its cost, and a certificate weights the rows it was
  written for: new rows stand after every row there was.
- The sign behind an absolute value's equation is found by the elimination at every replay; not held
  in the certificate. A certificate is one list of weights for one list of rows, and the sign is a
  second refutation with rows of its own; holding it would make the certificate a tree.
- `arith` knows a truncated `Nat` difference as it knows an absolute value: under the cast `(- a b)`
  brings its two bounds, and its equation where the rows settle which side is the greater. Not left
  an atom with a lemma at each use: K's counters are descents by one `arith`, and stay so.
- Where the rows settle neither a sign nor an order, `arith` refuses; not a case split, as Lean's
  `omega` makes — a split is a search `arith` does not otherwise make, and a counter's step stands
  under its test, which settles the order. A test `(= k 0)` settles nothing, its hypothesis being a
  `≠`, for which `arith` has no row; the lemma `Nat.sub_one_lt` answers it.
- A term has two spellings and nothing between: where the short one reads back as another term the
  whole term is written explicitly; not a third, short with the universe levels written — it is a
  third reading of every such goal, and the goals it would serve are a measure's packed obligations
  and matchers, which an author does not write.
- `Added` is a public type over three parameters, used at the view's `Session`, `Module` and
  `Proving`; not a type the view declares over its own — a view's declarations are read after the
  files its implementation imports, so a function in one of them cannot build such a type.
- `module_open` takes the World and answers a `Tried`: it refuses a name inside a directory that has
  a view, which it must look for. Not `(Prod Session Module)` with no check — a module named there
  could import the directory's private files, and the seal would hold against files and not against
  programs.
- `module_close` takes no World and answers a `Tried`: nothing it does reads a file, and a module
  stopped at a question has forms unread, which closing would drop.
- The forms of one `add` are read as one file's forms: every head registered first, forward calls
  within the list, the functions judged at the list's end. Not the module as one file across its
  `add`s — a later `add` cannot be known when an earlier one's functions wait on a name.
- An `auto` is a question wherever it is read: the reading stops at it (`Load.asked`), and whoever
  holds the reading answers — a build's loop from the sidecar (`asked_sided`), a program as it sees
  fit. Not a mode of the load or a property of the module, and not the reader looking the entry up
  where it reads the `auto`: a mode inside the reader chose the prover, and no program outside could
  be one (`META.md` §10, choice 1). A question among the forms a derivation generated has no holder
  and is left: no derivation writes an `auto`.
- `prove` is a program on the view (`v3/tools/prove.shard`), one loop over the readings it holds,
  and it reads the files a root imports itself; not the build's loop told by a mode to answer
  otherwise, and not a loop that hands an import to the build's — an imported file's `auto`s would
  then be answered from its sidecar alone.
- ONE rule for every reading a program holds — a module made in memory, a file opened, a directory's
  check —: the call that reads on answers at the end, at a question or at an import (`Added`,
  `Wants`, `Needs`). Not `add` following imports itself while a file opened stops at them: two rules
  for one loop, and a program could not have a file its module imports proven its own way. A caller
  with nothing to do at an import passes the need in one line (`need_load`).
- A directory's check is a reading of the same type as a module's (`api.shard` `Module`), so one
  loop of a program drives all of them; not a second family of calls for a check, a second loop in
  every program that holds one.
- A script a prover found is recorded by the loader where the answer is taken (`PROVED`,
  `theorem_by`), and the program reads the records back when it writes the sidecars. Not kept by the
  program beside its loop: the record has to stand in the stream before its theorem's, which only
  the reading can place, and a form read again after a fetch asks again, so a program's own list
  would hold two.
- `theorem_by` refuses a script that does not close the goal and records nothing, so the program
  decides what follows: `prove` leaves the question `PENDING auto_unsolved` with the refusal; not an
  error of the reading.
- A program bounds its own recursion over imports (`prove`: `pv_depth`, by a measure); the view's
  calls take no depth. The build's loop bounds itself (`import_depth`), so the refusal of a chain
  too deep is the loader's.
- `load` is a program on the view too (`v3/tools/load.shard`), and holds no reading: a build's loop
  is the toolchain's (`load_file`). Each flag of its command line is a call that answers the session
  with the flag set, and each thing it does after a load one call (`session_linked`, `program_text`,
  `facts_text`, `program_c`, `program_run`). Not one call that takes the command line: the command
  line, its defaults and its exit codes are the program's.
- A function's value is one call of the view, `program_value`; not named `run`, which would collide
  with a client's own (`LAW.md` §6, 11). It goes through the door `load --run` goes through, without
  the World: arguments checked against the parameter types, a function that takes evidence refused;
  not the evaluator's assumed door, where the caller answers for the arguments — its first use
  decides what bytes a file holds. It answers `(Tried EvRes)`; not `EvRes` alone, which has no place
  for the text of a link error or a wrong argument. It links what the function reaches and nothing
  else; not the session's whole program, thousands of functions the call never runs.
- A program's run with effects is a definition. The loop over its host calls (`ev.shard` `run_loop`)
  counts the calls the run may still make and descends by that count; a run starts at 10^18
  (`host_calls_max`), and one that has none left ends exhausted, the call not made. The owner: "I
  actually lean towards giving it a bound so it becomes a definition. We can just make it
  astronomically high and then drop the exception." Not the loop left a program, which stood until
  that word: the loader's command rested on a call K held no definition of. Not a fact about the
  machine's halt: a proof about the evaluator's machine, for a bound no run reaches either way. The
  bootstrap's evaluator and a compiled binary perform host calls with no count. (The host calls are
  the older path of effects, and are to go: `LAW.md` §6, 70.)
- The text the two readers are compared by prints every name in full, its module's path and its
  own (`meta/dump.shard` `dm_name`, `plain/out.rs`): `std.list.List.cons` and Init's `List.cons`
  are two names, and a call prints the identity each reader resolved it to. Not the last
  component, nor the identity beyond its module: Init's `List` and the library's stand in one
  closure — every toolchain program's, while the host's calls hand Init's list —, and their
  functions bear one last name each, so every closure's text was ambiguous and agreement over
  it no evidence (`parity_test.sh` refused all thirty-three). `parity_test.sh` keeps its check
  of one declaration a name.
- The engine's count (`prove --measure`) is the load's mode `stated`: a written proof is shown to
  whoever holds the reading as an `auto`'s statement is (`Stated`), and the holder cannot change it.
  Not the driver stating each accepted theorem again after the load: it would have neither the count
  of binders the statement was closed over nor the environment as it stood before the theorem.
- The load's mode (`off`, `goals`, `stated`) says what a reading reports besides its declarations,
  and never who answers an `auto`. The names a prover wants of Lean's library for every file are a
  field of the load too (`Load.kit`), set by `prove` to the engine's; not named by the loader.
- An answer is settled as a declaration's reading is (`asked_settled`; in a check `ck_form_done`):
  where its refusal names constants of Init that were not fetched, they are fetched and the form is
  read again, and asks again. For a module, the load the answer is applied to stands for the load
  the reading began from; not a copy kept with the question — between a question and its answer a
  program may read other things into the session, and a copy would drop them.
- A question's answer is admitted by the function that admits a proof read from a file, for each of
  the three kinds — a theorem's, an obligation's, a view requirement's (`AskOf`; `decl_done`,
  `discharge_done`, `fulfil_done`); not by a second copy of the admission.
- A module's reading is one chain of stages, for a file's forms and for the forms of one `add`
  (`loader.shard` `mod_list` to `mod_rests`); not two statements of the order. They differ where the
  chain says so: a file's declarations are read with its sidecar's code put in and its module joins
  the load at the list's end; a module made in memory is closed by its maker.
- The reading is flat: where a form imports a module the reading stops, at a need, and whoever holds
  the module has the import loaded and resumes it (`mod_met`; `mod_follow` is a build's loop). Not a
  recursion that reads the import inside the reading of its form — a driver could not follow an
  import its own way. Not a stack of stopped readings inside the session: a frame machine added
  where this takes a recursion out. Not the driver's answer handed in as a function: that makes the
  loader's whole reading a template, and a template stands in a view only in full — the whole
  reading would be the view's text, for its consumer to instantiate.
- A reading stops at EVERY import, held or not, and the opener (`needed_open`) finds a module the
  load holds; not a test that skips the stop for a module already loaded — a directory's module is
  known by its view's file, which only the opener looks for, and one path keeps the checks (a
  collision, a cycle, the depth) in one place and order.
- The loop is measured by the import depth, a rank and a count of steps, 10^9 for one module
  (`read_steps`); not by the forms left — that a resumed reading has fewer forms is a fact nobody
  has stated, and a budget no file reaches needs no such proof. A check's loops count the same
  steps; not the import depth, which would bound the number of a view's forms.
- At a need the load keeps the reading module's name on its loading stack and the functions waiting
  on a name below: a module imported by another may not import it back, and a waiting function is
  settled by the imported file's end. At a question both leave the load for the module
  (`ModSt.parked`) and come back with the answer: the session a `Wants` hands out is a value a
  program may read other things into, and the next reading's end would read those functions as its
  own.
- An implementation's check is a machine a loop runs a step at a time (`ck_step`, `ck_run`), its
  state a value beside the fork (`Ck`); not functions calling each other, which cannot stop where an
  implementation's directive imports a module. A frame keeps the load it began from, since a form
  whose refusal names a constant of Init is read again from there with the constant fetched.
- A view's fork point is read from its module by the check that follows (`Loaded.fork`,
  `stored_fork`); not handed back by the function that read the view — a reading that can stop has
  no one answer to hand it back in.
- A proof state in which the goal is not filled, given to `theorem_close`, is a reading error and
  ends the module's reading; not a refusal the reading continues past. A prover that has no proof
  has `theorem_leave`.
- An `add` answers with the records made since it began, found by walking the load's records before
  and after together from the oldest; not by their count — a proved obligation drops its function's
  `PENDING` from among the older records.
- A file that fails leaves no function waiting (`ld_add_failed`), and the error that ends a file's
  reading is one the declaration just read made (`ended_reading`: the newest record is an error and
  the records grew); not any error in the load — a session goes on after a failed `add`, and a root
  is read after a root that failed.
- The records a module's forms declare are kept with it (`ModSt.records`) and handed to the
  expansion of each later list; not a table of one list — `make` and `with` name a record declared
  before, and a module's forms come a list at a time.
- Whose word the verdict of a project's build is, is the project's choice, and by default nothing
  checks a build again: the project's own build program runs K and reports (`META.md` §8.1). Not
  "the program that reports on a build product has to be one of the toolchain's" — a project owns
  its build — and not checked terms that the stock `load` checks again: that is a level of rigor a
  project may ask for, and what it needs is not built until one asks. The owner: "Most projects, I
  suspect, won't need anywhere near that rigor. Allowing the build system to be completely managed
  by the project itself means it is able to establish its own requirements on what check tasks are
  necessary or not." (`META.md` §12).
- A goal and a term are shown by calls of the view that always answer (`goal_show`, `term_show`);
  `term_source`, which refuses a term that holds an unknown, does not serve — a goal in the middle
  of a proof holds one. What is shown is the exact writer's short tree with a mark at each gap
  (`source.shard` `src_marks_in`), and the marks beside it; not a printer of its own — `tc_show`, on
  which the toolchain's own messages stand, is one, and `META.md` §11 step 7 removes it.
- A goal is shown from its statement as the goal holds it, closed; not opened first with the
  hypotheses as locals — an opening answers another state, and a call that shows should leave the
  state alone.
- A hypothesis that a later one of its name hides is shown `h✝`, one `✝` a later one; not under a
  fresh name (`h_1`), which a reader would cite, and not as `h`, which is the other hypothesis. It
  is Lean's mark for a name that cannot be written.
- A gap's mark is `?14`, `?f3`, `#0` or a constant's whole name; the list beside the tree gives each
  mark's kind, the symbol `term_source` refuses with. A program tests the list; a person reads the
  tree.
- A program that reads only a refusal's symbol asks for refusals without text by a mark on its proof
  state (`proof_quiet`; `elab.shard` `el_quiet`): the same steps and symbols, an empty text. Why at
  all: the back end is strict, so a refusal's text is built whether or not it is read, a fifth of a
  search's samples. Not a second door for `apply_term` and `exact_term` that answers the symbol
  alone: the compile step's search applies a lemma by `goal_step`, which it would not reach. Not a
  refusal that carries the terms, rendered when asked: it changes `Tried`, which every client
  matches on. The mark is a state's, not a session's, so that a program takes it off for the one
  call whose text a person reads. The owner: "agreed with your leans" (a checkpoint).

## Definitions and recursion

- ★ A `fn` is elaborated once; its program is the erasure and its K value the compilation of that
  one term; not a second, program-side type system — the two would have to be tied by a test.
- A `fn` whose signature has an L reading must elaborate, else it is refused; not a fall-back to
  "program only" — a fallback may weaken a guarantee (`RUNNABLE why=…`), never reinterpret.
- ★ Structural recursion is Lean's `brecOn` over `below`, generated under Lean's names; not the bare
  recursor — a self-call at any depth, under a nested `match` or a `let`, is found by type.
- ★ Other recursion needs `(measure E)`, `E` a `Nat` or several, and is `WellFounded.fix`; each
  call's decrease is an obligation `f.dec_N` closed by `(fulfills f.dec_N …)`; not discharged by a
  default tactic.
- No `Int` measure (`measure_type`): it gives a function no definition. A rank is added into the
  measure (`(+ (+ s s) 1)` against `(+ s s)`), or is a part of it (below).
- ★ An equation says nothing about termination: `f n = f (n+1)` holds of a constant function and
  proves by `rfl` while the body loops — so a body under an open measure is `PENDING`, not complete.
- ★ Functions that call each other are found as a group when the last is read; no `mutual` form —
  forward references already resolve, and a second surface would state the same fact twice.
- ★ A group is one fixpoint over a type generated for it, a constructor per member; not Lean's
  `PSum` of tuples — the generated type leans on nothing of Lean's library `Init`, which the
  language's own forms are to stop standing on (`LAW.md` §6, 58).
- ★ Not the structural route for groups: it owes no proofs but needs `below` for nested types and
  refuses a call that hands its argument on unchanged, which mutual walks commonly do.
- ★ Every member of a group states a `Nat` measure; `(measure (struct x))` there is `group_measure`;
  not read as "the size of x" — an author who wants the size derives it.
- A constructor's injectivity (`T.C.inj`) is generated for a type with parameters as for one
  without, by two proofs (`v3/meta/define.shard`): through `T.noConfusion` for a type without
  parameters, and for a type with them — which has no noConfusion here — directly, by the
  equation's recursor at a motive that is `T.casesOn` into `Prop`. Not the direct proof for
  every type, which is one generator and no noConfusion needed: a stored proof's key takes in
  the fingerprint of everything its statement reaches (`LANGUAGE.md`, "`auto`, the engine and sidecars"), a derived
  equality among it and with it the proof of the injectivity it cites, so another proof of the
  same statement stales every stored proof over a type that derives equality — the compile
  step's kept proofs all at once. Not Lean's noConfusion for a type with parameters, which
  generalizes the parameters twice with `HEq` on the fields: nothing needs it.
- ★ A value's size is derived on request, `(derive T size)`, as `def`s with no program; not made for
  every type like Lean's `sizeOf` — a type that asks for nothing adds no records.
- ★ A function proofs will run is written structurally with its `match` leading (structural fuel
  `FZ`/`FS`); not on a `Nat` measure — its one unconditional equation unfolds at every inner call.
- ★ A forward reference parks the function and retries it after each definition; not an ordering
  rule — what is still parked at the file's end is `RUNNABLE` with the obstacle named.
- ★ A function-typed parameter makes a `fn` a template: one definition, one program per instance,
  keyed by the function named and its captured count; not closures or dictionaries at run time.
- An instance is built on the environment its call stands in, the template's own walk moved onto it
  (`kw.shard` `w_onto`); not on the environment kept from the template's declaration, where a type
  declared since is no constant (pin `template_late_type`).
- ★ A law-bearing interface is a `structure` with function-typed fields passed statically (a
  package); not a type class — its laws are erased, its fields static arguments, no dictionary.
- ★ A function of the library carries its own body, under Lean's word in the library's module, and
  its agreement with Lean's is a theorem in a file no program loads (`v3/std/tie/`; `LAW.md` §6, 58
  and 61). `realize`, which attaches a program to one of Init's functions — a supplied body with
  equations K proves, or the erased view of a non-recursive body —, is the older route: the files
  beside the ties use it, and the list file (`v3/std/init_list.shard`), by which everything on
  Init's lists runs. By neither is a program read off the kernel term — `brecOn` hides the
  recursion.
- Realization equations are `NAME.realize_N`; not Lean's `NAME.eq_N` — the export declares `eq_N`
  for some constants only, and a native theorem of that name collides.
- A `fn` cannot take an admitted constant's name, nor a `def` a program-only `fn`'s (`name_taken`,
  `program_named`) — else a body calls one thing while its equations speak of another.
- Operations that differ at an edge are distinct entries (`Nat.sub` saturating, `Int.tdiv` zero at a
  zero divisor, the kernel's `/` stuck there); not one entry with a mode.
- ★ Effects go by a World passed as a value; not an IO monad. A program reaches the outside through
  the kernel's view at the level of system calls (`v3/os/world`), where what a call does is a law
  proven of the machine's model, with no axiom; not by an `extern` with axioms over observables that
  a `bin` trusts, the older path, because what the model can prove need not be assumed (`LAW.md`
  rule 10; §6, 29, 42 and 70). Compiled programs stand on the view; the toolchain's own programs,
  `calc` and `shardfmt` still stand on the host's externs (`v3/std/host.shard`), a path that is
  frozen and is to go. An `extern` is an opaque constant (a type, no equations), so its callers
  still get definitions.
- Deriving writes ordinary `fn` source the loader reads, found at use through a table keyed on the
  closed type; not trusted generated terms and not instance search.
- The int map's lookup and insert (`intmap.shard` `im_find`, `im_insert`) state the recursion they
  have, `(measure (struct m))` — a child of the map at each call; not the key, which is not what
  ends the walk. The owner: "Good. Let's change the two measure lines and see where that gets us."
- A toolchain function that recurses on an integer states a `Nat` measure, `(measure (Int.natAbs
  n))`, one higher where the counter is tested against 0, and the proof of each descent stands
  beside it, over a fact of `kernel/descent.shard`; not the obligations left pending — every theorem
  resting on such a function would list them. The facts are a file of theorems alone; not part of
  `util.shard`, which the int map does not import. The owner: "C works -- pilot the three largest
  first. If that works, probably the answer is to fork out the bulk changes to opus subagents."; and
  "Good. Proceed with the bulk when the pilot lands."
- Where the plain form does not fit, the measure is chosen so that the obligation is true of the
  function as written; not the function changed to fit a measure. `im_split`'s is the two keys'
  distances from 0 together, keys that differ being not both -1; not a guard that turns a negative
  key away, which would change what it returns. A walk down lists is measured by `List.length`. Two
  functions that call each other, one passing the counter on, take measures weighted so that the
  pass is paid for (`level.shard` `is_geq_core`, `is_geq_offsets`).
- A descent proof turns a `Bool` test into its comparison by a case split on the comparison's
  decision; not by a classical lemma, which would put `Classical.choice` under the function.
- A measured function's obligation is stated over its type parameters first, then its data
  parameters; not over the data alone, which leaves a type parameter free and the statement refused
  (pin `measure_type_param`).
- Functions that call each other over a term are measured by the term's derived size, with
  `(derive Expr size)` beside the type; not written as one structural function, which changes the
  bodies. The owner: "Good. Let's continue with the expr_eq group of functions." The reading of
  programs alone passes over a derivation of `size`: its functions have no program.
- The search for a group keeps how each reading of a waiting function ended, and takes it again
  until a function its form names is loaded; every reading is forgotten at a `use`, a `trusts`, an
  import, a fetch from Init and a file's end. Not the search made less often, or from the newest
  waiting function alone: nothing shows the same groups would be found. It rests on one thing no
  load checks — a function's definition puts constants under its own name alone (`OPEN.md` §4). A
  reading wrongly kept can leave a group without its definition; it cannot define one wrongly, since
  K checks the group. The owner: "Let's go ahead with trying to fix the group search".
- The search reads a waiting function again for as many callees as the load's own loop allows,
  1,024; not a smaller bound of its own, under which a group with a member that calls many others is
  never found (pin `mutual_wide`).
- A requirement key is made by a walk over names that carry their keys and declarations whose parts
  are kept (`reader.shard` `ReqMemo`, `req_node`), a memo beside K's memo of axiom closures
  (`loader.shard` `Memos`) and on the same ground: an entry is a function of the declaration as the
  environment holds it. The reader's own key, at an `auto`, keeps none — its environment holds
  matchers the load has not admitted. Not the keys of generated equations left out of the records,
  though no stored proof is matched against one: a record would say less than `LANGUAGE.md` gives
  it. The owner: "Let's proceed with 1".
- A `type` is declared with the types below it that it names: the loader gathers those it needs, up
  to the next `use`, `trusts` or import, and admits them where the form stands, the one that needs
  the fewest first; types that name each other are so a block of K's. Not a form written around the
  types of a group: functions that call each other are found without one, and every reader would have
  to learn it. Not sources rewritten to avoid the cycles: the language would still not take such
  types. Not admitted when the last type of a group is read: a record's accessors stand between it
  and the next type, and would have no type to be read over. Types that name each other at different
  numbers of parameters (`block_parameters`), or below a `use` (`e_only_type`), stay programs with
  the reason; not refused, which would take the program away. The owner: "Agreed with updating the
  loader to handle this (option 1). Proceed."
- A function waiting for one declared below it is read again once that one has a declaration, and
  not after every definition: the reading would end at that callee as it did (`OPEN.md` §4), and at
  the file's end every waiting function is read. The owner: "Good, we can land this as built.
  Proceed with the remaining todo items."
- `(derive T size)` on a type of a block gives each type of the block, and each auxiliary type, its
  size from its own recursor, whichever type the form names; every other capability is refused on a
  block (`derive_shape`). A group that walks such types is measured by the sizes (`prog.shard`
  `calls_acc`, `calls_all`, `calls_arms`); not by structural recursion for a group: fewer than half
  of the programs' groups descend on one parameter per member. The owner: "Let's proceed with C".
- The toolchain's recursive functions state a measure, and their descents are proven in the sources,
  beside the functions, in fixed lines (`LANGUAGE.md`, the toolchain's own sources). Not the proofs
  left to the engine in sidecars: the engine does not find a share of these (`OPEN.md` §3). The
  owner: "The bulk's proofs can live in the sources, and the budget parameter in the eraser's
  environment walks sound reasonable. For K's checker, option 1 sounds reasonable for now. Let's
  proceed."
- A measure may have several parts, compared part by part: `(measure A B …)`, each part a `Nat`, is
  a tuple under Lean's `Prod.Lex` over `Nat.lt` (`define.shard` `measure_order`). Not one number per
  function with ranks: a descent by a fuel at one call and by a list at another, at the same fuel,
  has no single number, since what is met at a lower fuel can be any size. Not every walk spending
  the fuel: K's checker would give up on a long telescope or argument list that the C++ kernel it
  follows accepts. Not the checker's entry points handed to the walks as function values, the form
  of the Lean kernel written in Lean: no program holds a function as a value. Not an order of the
  author's choosing: `Nat` parts in sequence are what the descents are. The cost: K does not
  evaluate through a recursive call of such a function, and a proof cites its equations.
- K's checker is a definition of the logic: the functions of `k/tc.shard` that call each other are
  one group, each measured by the depth, a rank — the longest chain of calls below it that stay at
  its depth — and what a walk or a loop of its own descends by. The depth is stepped where it is
  tested, so that the guard's result is the step's ground (`rec_guard_ok`). `reduce_nat` normalizes
  an argument one level deeper, past a test of the depth; not at the depth it has with a fourth part
  for the heartbeat — a nested accelerator is a nesting like any other. A loop goes round only when
  the heartbeat count advanced, under the limit, since it was entered (`loop_advanced`); not a count
  of rounds handed down — a round that spent no heartbeat can only repeat itself, so the test
  refuses nothing that ended, and no signature changes. The owner: "Let's continue with the next
  chunk. What do you see as the next blocker?"
- No toolchain function matches a numeral under a constructor: it binds the field and compares it
  with `if`. The logic has no form for such a row, and a function with one is a program alone
  (`no_l_identity`). Not the definer taught to read the row: a change of the language for every file,
  and the rewrite is the one the reference gives for a `def` or a statement. The owner: "We can
  restate the 21 patterns. Proceed with that when practical".
- A walk of the inductive-type checker (`k/inductive.shard`) spends a heartbeat at every binder it
  takes (`a_step`), and the heartbeats left are its measure (`a_advanced_lt`). Not the term, which
  bounds nothing: a walk goes on with a body it substituted into, or with what `whnf` made of that.
  Not a count of its own: a walk draws on the budget the block's other checks draw on. Not a count
  of binders handed down: `whnf` can unfold a result into more of them, and nothing in the
  declaration states how many.
- K's searches have bounds their code tests, and running out is out of heartbeats. The fresh
  universe name is looked for among one more candidate than there are names taken, which always
  holds a free one; not a taken name answered at the end. The auxiliary name of a nested occurrence
  and the worklist of auxiliary types stop at 100,000 (`nested_max`), where Lean's two loops have no
  bound. The owner, of these and the walks: "Good work. Let's continue with K's other walks while CI
  runs."
- A descent through a helper is a fact about the helper, proven once beside it, and cited: the head
  and arguments `get_app_fn` and `get_app_args` return weigh together what the term does
  (`expr.shard` `exprs_weight`); a helper that leaves a rest of its input leaves no more than it was
  given (the readers of `sexpr.shard`, `json.shard`, `initload.shard`); a helper that returns a part
  of its argument returns a smaller one (`classify.shard` `live_arm_lt`). Not an induction in each
  function that descends, and not a fuel handed to each walk: the code was right, and what was
  missing was a statement about the helper. The owner: "Good. Let's push on to the next chunk while
  CI runs."
- Two shapes that have no measure are written otherwise. A function does not take a head and its
  arguments apart and call back for the head (`tactic.shard` `tc_show_app` takes the constant's
  name); and one that needs to know whether a term is an application matches on the term, not on
  whether its argument list is empty (`derive.shard` `dv_show_ty`).
- A merge sort's two piles are dealt by one function (`util.shard` `halves`), with the fact that
  each pile of a list of two or more is shorter. Not another sort, bottom-up or by a count, whose
  descents are plainer: either orders equal keys otherwise, and the Init index and a dump are
  compared byte for byte.
- A function stands below the type its signature names; one above it is a program alone.
- The JSON parser's three functions take a fuel beside the input, and the fuel is the input
  (`json.shard` `json_parse_bytes`): each goes on from the rest a call of its own returned, and
  nothing it is given grows smaller. What is left to read is never longer than the fuel, so no
  answer changes; that is proven (`json_parse_fuel`). Not a count, which would measure the input at
  every call: K's reader of an export's lines parses each record off the whole rest of a chunk. Not
  the parser left a program: the Init index and the load on demand wait on it. The owner: "Agreed
  with giving it fuel -- proceed with A."
- K's reader of an export's lines (`k/import.shard` `process_lines_go`) is measured by the length of
  its input, on a fact proven of the parser: a parsed value leaves less input than it was given
  (`json_parse_lt`). Not a fuel of its own: a body of K's directory changed, with a row never taken,
  on a fact not proven. The cost: some 700 lines of proof that follow the parser's bodies. The
  owner: "Let's proceed with proving the fact that the parsed value leaves less input. This seems
  like a reasonable point to stress test the proof system itself, unless you see a good reason not
  to."
- The eraser's readings of a type into the types it names (`erase.shard` `l_to_etype`,
  `package_type`), and the evaluator's (`ev.shard` `ty_checked`), take a depth from their caller:
  the next term is one K computed or the environment holds, and nothing the function is given grows
  smaller. The eraser's is `(budget_depth)`, 8,192; the evaluator's the count of the program's
  declarations, argued and not proven never to be spent (`OPEN.md` §4). Not a measure over the names
  not yet seen: it takes facts about the environment's table that are nowhere stated. The cost: a
  type that names types deeper than the depth is answered as no program type, or no package, with no
  record that the depth ran out. The depth is also what ends the reading of a structure with a
  function-typed field and a field of its own type (pin `package_recursive`); not a second test, of
  the inductive's own flag for recursion, which gives the same answer. The owner: "let's continue
  with the eraser's budget".
- The classifier's reader of a written type and of a body is a definition by a fact proven of the
  helper it goes on from: the arguments `written_data` keeps are no larger than those it was given
  (`written_data_le`). Not a fuel handed down the reader: every body changed, with a row never
  taken, on a claim not proven. The owner: "Let's continue with the classifier's reader".
- In a group that hands a fuel or a depth round, the function that tests it is the one that steps
  it, every cycle passes through such a function, and every other member hands on what it was given;
  a member is measured by the fuel, a rank above every function it hands the fuel to, and the list
  it walks. Not a step at a call site without a test: nothing such a function knows says that one
  less is nearer a bound, so no measure states it. Not a measure staggered between the tester and
  the rest: where two members test under each other at one fuel there is no room for the half steps.
  The owner, of the erasure: "Good. Let's proceed with the erasure unit"; "This works -- we can
  ratify the fuel discipline. Let's proceed with the next units". The groups held to it:
  - the erasure (`erasure.shard`): `erase` and `static_shape` test, and refuse `erased_in_runtime`
    where the fuel is spent. Not a size of the term for the arguments: the terms the erasure builds
    must be stepped all the same;
  - the elaborator: `elab` alone tests (`term_depth`), at `(budget_depth)`, K's own. Not a measure
    on the source: a list literal, a numeral row and a head read as a type are elaborated from forms
    the elaborator built. Not a budget of its own: K refuses a term nested deeper, so one number
    bounds a term, and the elaborator's refusal comes first and says what to do. Not a wrapper that
    hides the depth from callers: one that holds a depth can hand on its own. The cost: every caller
    states the depth, and a list literal costs a level for each element, 8,190 at most;
  - the loader's re-entry: `load_derive` tests, a file's forms are loaded at `(derive_depth)`, 1,
    and a `derive` among the forms a derivation generated is refused `derive_generated`;
  - the proof steps' `reduce_loop`, the producer's `eng_solve`, the loader's `settle_missed`,
    `load_fn_with` and `load_template`, and the opening of a module (`path_open`, `load_need`).
  The owner, of the last units: "On your decisions: 1: depth handed down, 2: do it with the
  elaborator, 3: leave it as a program, 4: do it before the elaborator, and do your research first,
  but mirroring lean's approach is a decent prior." (3 is `run_loop`, a definition by the owner's
  later word, in the section above; 4 is evidence in a measured function, below.) And: "Proceed with
  the elaborator".
- A budget written as a numeral stays a numeral; it is not handed down as a parameter so that K sees
  a variable there (`loader.shard` `probe_reach`): that hides a cost of K's check at one site and
  leaves it for the next function that writes one. The cost is mended in K, which takes a stuck
  major apart as written ("The checker K and the Init import"). The owner: "Find and fix the blowup
  problem."
- The evaluator's machine is measured by the fuel and then, at one fuel, by the term's size and a
  weight of the continuation's frames (`ev.shard` `kont_weight`). Not a fuel spent at every step:
  the machine's answers would change with it, and `ev.shard` is what "run" means (rule 21).
- The join-point pass gives the row its functions end on a function of its own (`lower.shard`
  `lw_jp_app`); not one term handed round to a row that matches no shape, and not the rows written
  out one a constructor, with a measure that reads the term's shape.
- A function defined by a measure takes evidence about its parameters (pin `measure_evidence`). Its
  parameters are packed as Lean packs them where that is needed: a pair is `PSigma` where a later
  type names its first component, `PProd` where none does, and a proposition stands at level 0. Not
  `PSigma` at every pair, which is Lean's whole packing: the term of every measured function would
  change, and with it the obligations of the proofs that spell `(proj PProd …)`, for no function
  that takes it. Not the evidence moved into the result's type, which is not how Lean packs. A group
  of functions that call each other takes no evidence (`OPEN.md` §1); the owner: "We can wait on the
  group-with-evidence point until it's actually needed."

## Programs and the back end

- A program is read from the source and the types its binders state (`LAW.md` rule 24), so the
  Rust evaluator can come to read every program and the toolchain's own files are ordinary ones;
  not type inference in the Rust evaluator — the elaborator, the erasure and K's type checker
  inside the bootstrap; not a seed — the Rust evaluator running the erased form a previous
  toolchain wrote, so that the bootstrap no longer runs the sources. Assent: "Let's adopt it and
  begin."; and once every program the tree writes read the same both ways, "ratify it".
- The classifier writes the entries the erasure writes by sharing its tables (`ast/prog.shard`:
  `realization_of`, `realization_expr`), and types a body before it writes a row's expression;
  not a second copy of the erasure's cases. A function that is only a program builds and reads the
  registry's rows by the same table; not the classifier refusing every row's constructor so that
  the two routes could not disagree on a representation (pin `row_e_first`).
- Which written arguments run is read off the head's declared signature — K's constant by the
  roles the erasure reads (`erase.shard` `tele_of`), or the binders of the `fn` being read — with
  `@` naming every binder; not a table of Init's names kept beside the registry.
- A call that leaves a runtime argument implicit is refused by the classifier
  (`unwritten_argument`) and the source writes it with `@`; not the classifier inferring it, which
  is unification. Follows rule 24.
- In a load that checks, the classifier passes a written proof over only in a function the
  typed route has read; where its reading is the only one a written proof is
  `unchecked_proof`; not passing proofs over everywhere — a body the logic never read would
  then take a `Fin` on a proof nothing checked (pin `dif_scope`).
- A build's load (`--unchecked`) passes over what is proof — a `theorem`, a `fulfills`, a
  proof written inside a `fn`, the equations of a supplied `realize` with the theorems its
  clause names — and reads each function as the Rust reader reads it; the check of the same
  source is the load without the flag (`toolchain_check.sh`), which also holds the checked
  reading's program to the Rust reader's text. Not checking them in every build — each root would
  prove again what its closure states —; not a `fulfills` a load error there, the function it
  names being a program that owes nothing; not the proofs kept in files outside every build's
  closure — a function and the proof that it ends would be edited apart; not a proof written
  inside a `fn` refused under the flag, nor a function that takes a function passed over and its
  call refused — a file that holds one could then stand in no toolchain closure. The owner: "I was
  under the impression it would be implemented such that definitions that used theorems etc would
  still be imported and used, since they still contain a valid program once erased." …
  "Omitting the checked systems when bootstrapping the checker is valid so long as those
  checks are validated elsewhere for that source. My intent was that we could cut the slow
  validation passes when we are suffering from bootstrap inefficiencies, and so long as that
  source was only the content we were already checking in our CI the omission was harmless."
  (Given with its reason: `LAW.md` §6, 43.) Such a load asks the export for no constant that only
  a `theorem` or a `fulfills` cites: the table the bootstrap reads Init by (`kernel/init.facts`,
  made under the flag) would else take a line for each lemma a proof names. Said to the owner and
  accepted as the trust it is: the check a build omits is run by the checker built from the same
  source.
- A lambda is read where it is written and lifted where its instance is taken: between the two
  the body as read holds it as a node of the term type (`ELam` in `prog.shard`), which no
  program holds; not a second term type for the classifier's passes, and not a result
  channel through every reading function.
- A lambda passed as a function states its result, `(fun ((x T)…) RESULT E)`, and a template's
  call is typed by what its arguments STATE, in no order. An argument that states its type — a
  variable, a call or a constructor at what its own arguments state, a function argument by its
  signature, a lambda's being written as a `fn`'s is — fixes the template's type arguments
  wherever it stands; what states none, a numeral or a comparison, is read at them
  (`classify.shard` `own_type`, `tm_stated`, `settle_tm`; the Rust `plain/settle.rs` their
  twins). Not the elaborator's order followed by every reading: a change of that order would have
  to be made three times, the Rust reader, which K runs on, held to the habit of a component
  nothing trusts. Not the same rule without the written result: a lambda's body would be searched
  for whether it states a type. Not the result written on every lambda: in a proof, a statement, a
  `def`'s value and a `dite`'s branch nothing reads a lambda without elaboration, and a goal prints
  the short form. Not the type arguments written at the call. In the body of a `fn` or a
  `realize` the elaborator refuses the short form of a lambda that is a function at run time
  (`lambda_result`), so that a load that checks accepts no lambda a build does not read; a proof
  or a type the body writes is read with that refusal off (`elab.shard` `el_at_type`; pins
  `derive_containers`, `derive_params`). The elaborator's order for everything else is its own,
  and it may refuse a call this rule reads (`OPEN.md` §1); on what it accepts the readings agree,
  held by the comparison of their programs (`--both`, `parity_test.sh`, `toolchain_check.sh`). The
  owner, of the two options, the order kept or the language changed so that it cannot matter: "I
  lean towards the second if you think that would lead to a cleaner language overall."; and of the
  change as then recommended: "Agreed, let's do it." (§6, 45.)
- A type the reading holds for a term between its passes stands in the body as read, as the
  typed node with no binder: `(ELam nil T v)` is v held at T. Two things are held so: a
  `let`'s binding at the type it states, and a template's call at the closed type expected of
  it where the template's result is over a type parameter. The pass that settles the operators
  reads the term at T, the pass that takes instances takes a held call's instance at what the
  arguments state and then T fixes (`take_held`, `tm_solve_at`), and the node is written out as
  the term (`expand_rows`), so no program holds one. Not the binding's type dropped where it is
  read: `(d Int (- 1 2))` would subtract as `Nat` does. Not a node of its own in `prog.shard`:
  the passes outside the classifier would each carry an arm for a form that never reaches them.
  Not the binding settled where it is read: the settling is not idempotent. Not the expected type
  handed down through the pass that takes instances: a second copy of the settling pass's
  propagation. Not each data argument marked with the type it was read at: a call with no data
  argument at the type parameter stays refused. A function's type parameters are among the bound
  names while its body is read (`BdType`), so a binding's type that names one is read.
- Numeral rows and a `let` of several bindings are written by the classifier as the
  elaborator reads them — tests in row order, a let in a let; not the erasure folding its
  tests back into a match.
- A function that is only a program passes a lambda, a constant of the registry or a package:
  the classifier lifts and names as the typed route does, and the instance's program is
  the erasure of the template's elaborated body; not such a function refused for want of a
  reading in the logic.
- The reading of programs alone reads the signatures of a file's functions and host calls
  before any of its bodies (`classify.shard` `sigs_ahead`, `etable.shard` `es_find_sig`); not a
  function's types from its declaration on: a call's arguments are read at the callee's parameter
  types, and `(f (- (List.length a) (List.length b)))`, `f`'s parameter an `Int` and `f` declared
  below, would read `Nat.sub`, which stops at zero, where the typed route and the Rust reader read
  the integer's. Read in every load: a load that checks reads a function the typed route leaves a
  program (`e_only_type`) where it stands, before its callees. A signature that does not read is
  passed over, its own reading saying why. Not the functions read in the order of their calls: two
  that call each other have no such order. Pin `v3/pins/readings/forward.shard`.
- An instance is read from its template's source where no typed route reads the template — a
  build's load, and the Rust reader always (`classify.shard` `classify_instance`, the Rust
  `plain/read.rs` its twin; `LAW.md` §6, 43: "Anything ev.shard runs is something the rust
  boostrap should learn to do eventually"). The rule: the template's binders, result, measure and
  body are read as the `fn` they are with each `(T Type)` binder at the instance's type argument
  and each function-typed binder standing for its shape — a call of it is the call of the shape's
  function at the instance's captured parameters and then the arguments. The body's names are read
  in the scope the template was declared in. A load that checks builds an instance as the erasure
  of the template's elaborated body (`template.shard` `build_program`), and `--both` compares the
  two. Not the template's body read once into a term with a node for a static parameter and
  instantiated by substitution: an operator in the body is settled by its operands' types, which
  the instance's type arguments fix. Not the source rewritten to a first-order form and handed to
  the reader of a `fn`: a shape's function would be written where a binder of the template can hide
  its name. Not built: a package, a structure of functions passed to a template, whose fields are
  read off the constant's value by K's reduction (`OPEN.md` §3); under the flag its call is
  refused. Under the flag a static parameter may stand under a lambda, which the check of the same
  source refuses (`template_escape`).
- The Rust evaluator reads a closure by the classifier's reading written again in Rust,
  function by function, and takes what that reading asks K about a constant of Init from a
  table the loader prints from K (`facts.shard`, `load --facts`); not K or the export read in
  Rust, and not the roles written by an author in the source. For an ordinary closure the
  table is made when a test runs. For the toolchain's own it is a file of the tree
  (`v3/kernel/init.facts`), which the bootstrap believes (`LAW.md` §4) and `parity_test.sh` has K
  print again and compares; not the same facts as constants in the Rust reader, written by hand
  where the file is printed. The owner chose the file.
- The Rust evaluator has that one reader, for the toolchain's sources and for any program; not
  a second, flat one for the toolchain (one name per declaration, a citation resolved by its
  suffix), which let a toolchain file be something no ordinary file is. The trust base's engine is
  larger by what reads names, modules and views, and `parity_test.sh` holds it to the loader's
  program on every toolchain root. The direction is `LAW.md` §6, 10.
- The Rust reader links every view it loads to its implementation; not only a directory named
  as a root, which is where the loader checks an implementation: the Rust side checks nothing and a
  run needs the link.
- The Rust reader reads a `structure` of a closure off its form, where the loader asks K
  (`plain/structure.rs`; pins `struct_proj`, `v3/pins/readings/structure.shard`): the constants K
  holds of it by name, and on its first citation by a program form an E type where every parameter
  is `(x Type)` or `(x Prop)` and every field is a proof or at a type a program holds. A package
  is only what the form shows to be one — every field a proof, data, a function over a program's
  types or a package, one function at least. Not every structure a package: a function over a
  structure of data had no program and nothing said so. Not a table of facts about the closure's
  own structures, printed by the loader as Init's constants are: a generated file that every edit
  of a structure must print again, where the form states the same. Not a reading in silence where
  the form does not settle what K answers: such a structure is named once as unread and a fn with a
  binder or a result at it is left out — a false alarm at worst, never a line the loader does not
  print. A field whose type names what two declarations answer is no reading. Not built: an
  `inductive` that is data as a program's type, and a parameter `(a (Type u))`. The owner: "If the
  Rust reader is forcing the library into an odd shape, then we should fix the Rust reader first."
  The design inside it is the agent's.
- The runtime's cells are the constructors of Lean's `Bool`, `List`, `Option` and `Prod`, by
  identity, on all three engines (`prog.shard` `cell_list` and its neighbours): a comparison
  answers in `Bool`'s, and a host call's values are built of all four types'. That is today's
  state, those types being Init's still; a library that owns them is the direction (`LAW.md` §1;
  §6, 58), and the cells go with the types. Not a constructor so named in whatever type declares
  it: a program's own `(Pair …)` is its own. A native binary finds the World's cell by the name
  `World` (`OPEN.md` §4).
- The toolchain writes Init's constructors under Lean's names, opened by name in each file
  (`(use Init.List cons nil)`); not the namespaces opened whole — the helper file's `append` would
  meet `List`'s and be refused — and not capitalised names of its own (`LAW.md` rule 17).
- K's sources call the library, for lists as for text. Today a list's functions are Init's
  `List.append`, `List.reverse`, `List.length`, `List.get?Internal`, `List.take` and `List.drop`,
  run as the programs a plain file attaches to them (`v3/std/init_list.shard`, imported whole as any
  program does); the library's own list is a module behind a view (`v3/std/list`), to which K's
  sources are to move (`LAW.md` §6, 58, 64 and 70), and where they hand a list to the text's or
  the byte array's functions or take one from them they cross (`v3/std/list_init.shard`). Not helpers of the toolchain's own beside them (rule 17); not a file of the
  library made for K, the programs it needs set apart from the lemmas: a build passes the lemmas
  over. The call is written `List.append`, not opened as `append`, the name of the helper file's own
  function (`kernel/util.shard`), which the rest of the toolchain still calls. The owner: "Having
  the kernel start depending on our standard library is something I think we should consider doing
  now, for that same reason about investing in the system. The way I see it, the kernel source is a
  declaration of what logic is required to manipulate, check, and evaluate shard. What that logic is
  written in only matters for how easy it is to maintain and how useful it is -- and having it use
  our standard library is a good dogfooding point if nothing else." (`LAW.md` §6, 43; and 67.)
- Two of K's helpers are `List.map` at an accessor (`k/inductive.shard` `all_names`,
  `ctor_names`), each an instance that a build and the Rust bootstrap read from the template's
  source, so that this reading has a consumer in the toolchain that every gate runs. Not a function
  of the facilities (`v3/meta`), which would have kept that reading off the checker's own path: the
  ruling asks that K be written on the library, and what is trusted of the Rust reader is the same
  reader either way. The agent's choice, cheap to take back.
- A size is a `Nat` — a length, a count, an index, a depth, a fuel, an offset — in K, in the data
  it is written over, in the program trees (`ast/prog.shard`) and in the facilities' list indices;
  an id, a kind code, a byte, a sentinel and a literal's value (`LitNat`, `LNat`, `LInt`) are not
  sizes and stay as they are (`LAW.md` §6, 43: "Nat is the natural tool for sizes"). A `Nat`
  counter is its own measure: the test is `(= k 0)`, the step `(- k 1)`, and the descent Init's
  `Nat.sub_one_lt` at the test's hypothesis or one `arith`; not `(Int.natAbs k)` past `(<= k 0)`. A
  `Nat` handed where an `Int` is expected is the integer it is. The depth a checker's function steps
  down is guarded, and its descents cite the guard's fact (`k/tc.shard` `rec_guard_ok`). The
  maximum of two is `max_nat` in `kernel/util.shard`; not Init's `Nat.max`, which has no program.
  `mem_nat` and `index_of_nat` stand beside it; not Init's `List.elem`, whose equality is an
  instance. The owner, of the facilities' indices: "Let's proceed with the rest of the toolchain's
  list indicies now."
- `-` on a `Nat` stops at zero, where an integer goes below, and type-checks all the same. So
  each difference of two sizes stands under a test; where a difference may fall below zero the
  comparison is written without one — `k + i + 1 = offset`, not `k = offset − 1 − i` —, or the test
  Lean asserts there is written (`kernel/expr.shard` `cheap_beta_reduce`, `instantiate_go`; cases
  of `expr_test.shard`). Where an integer's sign carries meaning it stays an integer, and a list is
  asked at `(Int.natAbs i)` past a test of the sign — Init's one program from `Int` to `Nat`. Not
  an integer converted at each call: an index is a `Nat` at its source. A difference whose first
  operand is a `Nat` is `Nat.sub` in the reading of programs alone and in the Rust reader and may be
  `Int.sub` in the typed one: the operand is written `(Int.ofNat …)` where the integer is meant
  (`OPEN.md` §1).
- A negative index or count is refused where a number comes in from outside the types, since none
  can be stated inside: K's import takes one for no field (`k/import.shard` `fnat`; hostile
  battery), and the elaborator refuses `(proj S -1 x)` where it is written (`bad_projection`, pin
  `proj_negative`); not a test left in K's `infer_proj`.
- `Nat.sub` is an operation of the runtime (`rt_nat_sub`), kept under its own name by the
  lowering as `Nat.land` and its like are; not the expression `(if (< a b) 0 (- a b))`: an `if`
  that stands as an operand is lifted to a function of its own, so the step of every recursion
  that counts down would be a call. The operation is the expression's, with no test that the
  operands are naturals. The division rows stay expressions: nothing has shown one on a hot path.
- ★ The system's text is the library's own module behind a view, `v3/std/string`, over its byte and
  its run of bytes (`v3/std/uint`, `v3/std/bytearray`): the definition of well-formed UTF-8 is the
  library's, by rules, with a decision proven to decide it, and that it is Lean's
  `ByteArray.IsValidUTF8` is proven in a file no program imports (`v3/std/tie/string.shard`). Not
  Init's text functions run as programs the library writes, Init's definitions on both sides,
  which stood until the library was to own the type (`LAW.md` §6, 58 and 61): Init's material
  cannot be changed, given module surfaces or used as programs, and a source that named a decoder
  brought Init's UTF-8 theory into its check. And not a text from bytes that is decoded, rebuilt
  and compared: code that validates a buffer in place does not refine that. The owner, of that
  shortcut: "I would only accept the
  shortcut if we expect no regret from doing so. Needing to add the proof complexity of the verifier
  to the kernel module check is cost that is amortized by our cache system, and if it ends up with a
  system that is more easily refined and proven to performant low level implementations, then that is
  what I expect matters."
- `=` at two texts calls the decision the text module's view registers for its type
  (`String.decEq`, by `(derive String (eq by String.decEq))`), and so with every type a module
  keeps opaque; no row of the elaborator's table names a text type and no reader of programs knows
  one by name (pin `if_string_eq`; `LAW.md` §6, 61: "why does this need a special case at all?").
  Not Lean's own `String.decEq` as a row in each of the three readings, which stood while a text
  was Lean's; not the test written out as an `@ite` at every comparison.
- Lean's text functions have programs only beside the tie, for its proofs
  (`v3/std/tie/init_string.shard`, those that build; `init_utf8.shard`, those that decode, apart
  because a load that names one checks Init's UTF-8 theory); no program imports either. The rules a
  body there follows: it follows Init's definition form for form and where it can IS Init's value,
  held equal by computation, a theorem tying it where it is not; a value that needs evidence is made
  with the proof Init's own definition gives, by the name Init has for it
  (`String.ofList._proof_1`), and a decision is tied by `Subsingleton.elim`, any two decisions of
  one proposition being equal; a byte's or a word's constant is `(UInt8.ofNat 31)`, not the value
  built with a proof that the numeral is in range. Not a program of the library's own over the
  list of bytes with a proof that it decodes as Init does, refused THERE because that proof is
  Init's UTF-8 theory again; for the library's own text that road was the one taken, the decision
  proven against the library's own definition and the definition tied to Lean's.
- A `realize` of a function of Init's whose recursion is not structural on a value with cells is a
  call of an own function by a measure with its descent proven, the equation an induction
  (`Tie.digitsCore` for `Nat.toDigitsCore`); not the measure on the `realize`, a pending obligation
  nothing can discharge (`fulfills_outside_impl`). And a `realize`'s signature names no evidence: a
  function of Init that takes evidence its value does not turn on has a body that takes none, the
  theorem of its equation taking it as a binder (`ByteArray.get`); one that builds its value from the
  evidence (`Char.ofNatAux`, `Option.get`) has no body, and its caller builds the value by
  constructors or goes another way.
- ★ A text is cut by functions of the library's own, defined on the text's bytes
  (`v3/std/string`: `String.startsWith`, `String.endsWith`, `String.take?`, `String.drop?`,
  `String.dropPrefix?`, `String.dropSuffix?`, `String.splitOn`), each of the module's view, one
  definition and its program, under Lean's word for the idea; not by Init's functions under Init's
  names (`LAW.md` §6, 58). Turned down: (1) Init's `String.startsWith` and `String.endsWith`,
  which take their pattern at any type with an instance of a pattern class, so neither has a
  program: giving one to the call at two texts took rows for the classes in the fixed table of
  instances, a new form of `realize`, one more rule in every reading, the trusted one among them,
  and 322 lines following Init's positions, slices and a private loop — for two tests. Init's
  `split` answers an iterator, which holds a function and is no value of a running program
  (`LAW.md` rule 8); its list-answering `splitOn` is marked legacy in the pinned version. (2) Init's
  functions of a plain signature over validated positions and slices: the same positions, and they
  count characters where the toolchain's cuts count bytes. (3) No function at all: a text decoded,
  cut as a list and encoded again at every cut.
- A cut of a text is the piece DECIDED again, and two functions carry it: `String.take?` and
  `String.drop?` cut at a byte offset and answer nothing where the offset is past the end or
  inside a character — the piece handed to `String.fromUTF8?`, whose yes is the evidence the
  text is made with. Every other cut is a plain function over those two with no proof in it. Not a
  boundary tested by one byte's top bits: it wants an induction over the definition's rules that is
  not written, and would spare a constant. The view states a cut as the decided piece
  (`String.take?_is`), so an implementation that tests one byte may take this one's place with no
  consumer changed. Not a function that takes the evidence of a boundary: a build's read does not
  read a call that hands evidence to a function of the load (`OPEN.md` §1). Not a panic at a bad
  offset, as Init's `pos!` is, and not the offset rounded to a boundary: a cut inside a character
  is no text and the answer says so.
- `String.splitOn` goes on with the text after a separator and descends by a measure, the
  count of the text's bytes, proven in the implementation (`drop?_lt`); not by a fuel, which is a
  body's own claim that it does not run out (`OPEN.md` §4). An empty separator splits nothing.
- The rest of the text's functions (`LAW.md` §6, 66). `String.join` and `String.intercalate`
  are stated by the EQUATIONS of Lean's functions at the level of texts, not by a definition over
  bytes: a consumer rewrites by them, and the bytes follow by `String.toUTF8_append`; the empty
  text is written `(String.fromUTF8Nats nil Utf8.nil)`, which a literal `""` is. Digits are read
  STRICTLY (`String.toNat?`, `String.toInt?`): a digit or more, a `-` first for an integer, nothing
  else — not Lean's reading, which takes `_` between digits —, and each is proven to read back what
  the library writes. The order is one function that answers an `Ordering`, `String.compare`, in the
  view with its registration: no `Bool` test beside it — the language's `<` has no row for a
  registered type, and a sort matches on the answer. `String.replace` is `new` between the pieces
  `String.splitOn` cuts, and so states no more of where than `splitOn` does. `String.replicate` is a
  CHARACTER a number of times, Lean's word for lists: Lean's own text has no function of that name
  (`String.pushn s c n` is its), and the owner kept the name where `pushn` was put beside it; not a
  text a number of times, which nothing asked for. Tied to Lean's: `join` and `intercalate`; not the
  digits read (they differ by design), nor the order, `contains`, `replace` and `replicate`.
- A load that reads programs alone takes a theorem of Init BY ITS STATEMENT: K is handed the
  axiom of the theorem's name and type, and what the proof alone rests on is not fetched
  (`initload.shard` `od_stated`, `loader.shard` `init_fetch`). The owner: "Skip Lean's
  proofs in a build's read". That load passes a file's own proofs over on the same ground — the
  load without the flag checks them, and the replay checks all of Init — and nothing of K changes:
  the closure of axioms names the statement on whatever rests on it, and the policy permits such an
  axiom in a load that reads programs alone and in no other (`ld_stated`; `loader_test.shard`). Not
  an operation of K that admits a theorem without its proof: K would hold a rule that is not Lean's.
  Not a record kept of what a load checked of Init (`SHAPE.md` §5). Not every proof checked: each
  read of a toolchain root would check whatever theory of Init's a source leans on. The constants K
  computes on directly are fetched WHOLE in such a load too (`pin_candidates`): K enables a shortcut
  only where the closure under the name equals its reference kind for kind (`k/add.shard`
  `ref_matches`); not the pin's rule loosened to take an axiom in a theorem's place. The table of
  Init's facts prints such a theorem `thm`, one text whichever load prints it. Known and loud: a
  reduction that goes through a stated theorem's proof sticks in that load, and a `def` or a type
  that needs it is refused there where the check accepts; none in the tree.
- A string literal is the library's `String` in the toolchain's sources as in every file, and no
  rule reads a file by its module path; not a byte list under `kernel…`. The owner: "We need a
  path to dropping this, but we can defer the cutover if that makes more sense for
  ordering.", and then "Let's continue with the string-literal cutover."
- The table of Init's facts names the structure of every projection function it lists
  (`facts.shard`); not the projection's line alone, which the Rust reader cannot read without the
  structure's.
- `eval` takes its package root as `--root DIR` and reads `v3` where none is named, as
  `v3/build.sh` does; not the root inferred from the file's path, and not a root required on
  every one of the suite's invocations.
- `load --facts` prints, with the load's own table, that of each implementation it linked; not
  the main line's alone: the fork that checks an implementation is dropped with what it fetched
  of Init, and a closure with a directory module would be read by half a table.
- The Rust reader refuses nothing: exhaustiveness, a view's privacy, the match of an
  implementation against its view, a proof's reader stay the loader's, where the same files
  are loaded; not the language's refusals stated twice.
- A function of Init that the library realizes has its body written out (`List.length`,
  `Option.getD` in `std/init_list.shard`; `BitVec.toNat` in `std/tie/init_bytes.shard`); not
  `(realize NAME (view))`, whose program no source writes and the Rust reader does not read. The
  form stays in the language.
- `ev` is pure: an extern is `EvStuck extern` and only the driver's run performs it; fuel is spent
  at function entry; not effects inside the evaluator.
- A primitive answers a value, a failed guard, or a resource exhausted, decided before the work;
  not after building the result — a shift of zero by 10^12 is otherwise 16 billion steps.
- ★ A value of the library's types runs as the cells of its structure: a `String` a cell round its
  `ByteArray`, that a cell round the list of its bytes, no engine knowing any of them (`LAW.md`
  rule 26). How such a value stands in COMPILED code is the module's own matter, its layout behind
  the view, or, of a type stated in full, a build's choice through a layout library (`LAW.md` §6,
  37); no new kind of run-time value in the engines, and so no packed buffer there (`SHAPE.md` §5).
  LEAN's types of those names keep rows of the registry, for the files beside the tie: `UInt8` an
  integer, `ByteArray` its list, `String` its bytes, `Fin`, `BitVec`, `Subtype` and `Array` their one
  runtime field, a `UInt32` and a `Char` their number; not the cells their structures would be.
- ★ `ev` is a machine with an explicit continuation, at most six parameters per function; not host
  recursion — compiled, a wider function cannot tail-jump: 2.5 GB of stack against 12 MB.
- ★ A binary is the loader's own program lowered (`lower.shard`) and written as C (`cgen.shard`)
  in the loader's process; not source printed for a second front end, whose build was more than
  ten times as long.
- The lowered form is still a `Prog`, so `ev` runs it and the lowering is tested without the C
  generator (`load.shard --lowered`).
- C names are the identity mangled injectively (`_` as `__`, any other character that is no ASCII
  letter or digit each byte of its UTF-8 as `_xHH`); not short names — two identities never collide
  and no word is reserved.
- The lowering keeps `Nat.beq`, `Nat.ble` and the bitwise operations under their own names; not the
  kernel's primitives — they answer Init's `Bool`, and `ev` sticks (`no_arm`) where C does not.
- The lowering reads no measure; the binaries are engines, not proven artifacts — each is
  compared with the Rust evaluator on every test, and the evaluator written in shard is the
  canonical one (`LAW.md` rule 21).
- ★ World threading is checked on the erased program (`thread.shard`), through boxes and helper
  summaries; not read off variable names — a World boxed once and unwrapped twice is used twice.
- A `bin`, with its roster of host calls and its trusted axioms about them, is the OLDER PATH: the
  toolchain's own programs, `calc` and `shardfmt` stand on it, it is frozen — no host call and no
  contract on axioms is added —, and it is to go in an arc of its own, a program reaching the
  outside through the kernel's view (`v3/os/world`), whose laws are proven of the machine's model
  (`LAW.md` rule 10; §6, 42 and 70). While it stands, an unmet requirement, an unthreaded function,
  an extern off the roster or an untrusted axiom fails the load of a `bin`; not a warning.
  Requirements speak of the entry's observables only.
- ★ The checks behind a `bin` JUDGE THE WHOLE PROGRAM OR REFUSE IT (soundness, `LAW.md` §5;
  `loader.shard` `check_bin`, `thread.shard`). The walk of the entry's closure is bounded by the
  count of the table's declarations and refuses the bin where it gives out all the same
  (`closure_unwalked`), never a verdict on a part; not a fixed count with a refusal where it runs
  out, a limit on a program's size that nothing needs. The fixpoint of the types that box a World
  is bounded by the same count: cut off early, a World under many types is a plain value and may be
  used twice. And an extern is performed by its name whatever its type, so a roster extern that
  takes no World as its last parameter is refused (`extern_no_world`): the logic and the check of
  the World's use would take it for a pure function. Outside a `bin` the engines still perform such
  an extern (`OPEN.md` §1). Pins: `bin_test.sh`, `thread_carrier_chain`, `bin_extern_no_world`.
- `invoke` validates arguments against the entry's types (the checked door) and `ev` stays the
  assumed door; not one validated path — `ev`'s contract is over values, out-of-type ones included.
- The reader keeps no handle across a file's tactic steps: a handle is stale after every
  definition, and five links saved are some milliseconds of a run.

- ★ `Symbol` is an ordinary type, `(type Symbol (MkSym String))` in `kernel/sym.shard` — its text,
  the library's `String` —, with ordinary operations, and no reader or engine knows it (`LAW.md`
  rule 26); not a built-in stored as an interned id, which has no type in the logic and kept nine
  tenths of the toolchain's functions out of the checker's reach. Not the interned id kept beside
  the declaration as an engine's shortcut: rule 26 allows one, but it saved at most a tenth of a
  load, and it would need a test that the two forms agree. Assent: "Agreed with removing the
  engine's form of a symbol." Its field is not Lean's `String` (`LAW.md` §6, 61: "B, the library
  should own the type"), whose check was Lean's text realized and most of the trusted table of
  Init's facts; and not the list of its bytes. Two symbols are compared by the module's comparison
  (`String.beq`), and a symbol's text is taken by the symbol file's accessor (`sym_str`) and cut by
  the module's functions; not `MkSym` matched outside that file. Not a `Name` literal in place of
  symbols — K's `Name` is built of them.
- Bytes become a text only where a function refuses: a symbol is made of texts (`sym`,
  `sym_append`, `sym_nat`, `sym_int`, `name_sym`) or of bytes from outside by a function that
  answers none (`sym_of_bytes?`), the decision of well-formed UTF-8 being the text module's
  (`String.fromUTF8?`). Each boundary refuses in its own way: the source reader's `bad_symbol`, a
  malformed record of the export, `bad_import` for an import's path, a usage error for a command's
  argument (`v3/std/host.shard` `args_text`), a kept check's or a proved file's record that names
  what is no text being no record. Not a spelling that stands in for bytes that are no UTF-8, one
  text for all of them or a reversible one: two inputs would be one symbol, or a pure builder would
  carry a failure a right printer never produces. The
  reversible spelling stood for a while under the owner's word, "This works -- land with the
  reversible spelling.", until the printers gave text.
- The toolchain's text is the library's `String`, and its raw input the library's `ByteArray`.
  Text: a name, a level, a term, a source tree, a verdict's line (`show_name`, `show_level`,
  `show_expr`, `show_sexpr`, `show_verdict`), a refusal's message and a record's line
  (`ast/script.shard`, `ast/records.shard`), every path and a command's arguments, the C text, a
  string and a key of the export (`kernel/json.shard` `JStr`: made a text where the parser ends it,
  `text_of_rev`). Bytes: a file's content and what is scanned of it, a string token (`SStr`), a term's
  string literal (`LitStr`), the rows and keys of the Init index, which are compared with the
  export's bytes at every lookup. Not text left as lists of bytes with a copy at each literal, which
  stood until the owner's rulings (`LAW.md` §6, 61, 67 and 68; of K: "yes, K's own files should
  use std types and methods freely to become cleaner code"); not a total function from bytes to text as a
  bridge.
- A printer is written with the library's functions and nothing beside them: a join is
  `String.append`, a number's digits `String.ofNat` and `String.ofInt`, two texts compared by `=`,
  a sort by `String.compare` through `kernel/util.shard` `text_lt` (byte by byte, a prefix first,
  the order the Rust reader's twin sorts by; a level's normal form orders its parameters' names by
  it too). Not a helper of the toolchain's own for a join of several or for a number (rule 17); not
  a builder that collects pieces and joins them once: the printers nest to the right, and a join
  costs its left operand. ONE rendering of a name: `show_name` is the text of `name_sym`.
- A printer that shows RAW BYTES — a string literal in a term, a string token, the kind of a record
  that did not read, an argument of a run — cannot refuse, and writes the text they spell where they
  are UTF-8 and each byte as `\xHH` where they are not (`kernel/util.shard` `shown_run`,
  `ast/sexpr.shard` `shown_str`: a token so written reads back as the same bytes). That is no
  boundary: nothing takes such a text for a name, a path or a symbol. Not a character made of a
  byte's number: the library answers an option there (`Char.ofNat?`).
- A path, a dotted name and a flag's number are cut and made by the library's functions —
  `String.splitOn`, `String.intercalate`, `String.dropSuffix?`, `String.dropPrefix?`,
  `String.toNat?` (`scope.shard` `name_of_text`, `elab.shard` `numbered`) —, a digit or more and
  nothing else being a number; not splitters and digit loops of the loader's own. Where a symbol's
  bytes are what is wanted, a fingerprint's for one, the site says so (`sym_text`).
- The host's calls hand and take plain data, a run of bytes a list of naturals, and a program calls
  them through the host file's functions over texts and runs (`v3/std/host.shard`: `print`,
  `print_line`, `read_file_at`, `read_range_at`, `write_file_at`); not the externs retyped — an
  engine would then store the library's types (`LAW.md` rules 10 and 26). What follows `--` on
  `load`'s line is the arguments of the program `--run` runs, handed on as the host gave them: a
  program's arguments are bytes on every engine, so the command cuts its line at the `--` before it
  makes texts of it; not every argument made a text. One refusal, before anything is read; not a
  validation at each use of an argument.
- A message cut to a length is cut at characters (`(String.ofList (List.take 600 (String.toList
  s)))`, in `tactic.shard`); not at bytes, which could end inside a character, and not by the
  library's `String.take?`, which answers none there. A message taken apart is cut over its
  characters (`loader.shard` `msg_words`). A gap's text — what the writer could not write, `?12`, a
  constant's whole name — is held in its tree as a symbol, not as a string token's bytes.
- A symbol is written as an ordinary call, `(sym "x")`; not `(quote x)` kept as syntax — a
  form of the readers for one type is what rule 26 removes, and a call needs nothing of them.
  Assent: "(sym "x") sounds reasonable". `(quote x)` and the mark `'x` are refused with the
  spelling to write (pin `quote_refused`).
- A function the checker cannot define is a program with its reason, and one whose types do
  not check is refused (`LAW.md` rule 25; §6, 13); not a refusal of every function the
  checker cannot accept — a sketch would need its proofs before it ran; not a program for a
  function with a type error — nothing would then check a program's types.
- The bit-level five (`band bor bxor bshl bshr`) have a meaning in the logic as operators that
  take it from an operand's type, as `+` does — Init's `Nat.land` and its kin at `Nat`,
  `Int.shiftLeft` and `Int.shiftRight` at `Int`, and for `and`, `or`, `xor` at `Int`, which Init
  lacks, three definitions of the system's own that every file sees — and run as the engine's
  operations, by rows of the engines' fixed table; not a rewrite of the toolchain's functions over
  division or over Init's `Nat` operations — the operations are wanted in ordinary code; not
  functions a file imports — two spellings; not a form in source that declares a definition's
  engine operation — no second consumer yet. Assent: "Yes, operators by type with the fixed
  table, measure first"; and of a row of the registry speaking for a declaration that is not
  Init's, and a base of the system's own that every file sees: "The two points are approved, as
  well as the smaller consequences -- proceed."
- Inside that, the agent's choices. The base is TEXT inside the loader (`ast/base.shard`), read
  as the module `shard.int` when a file's forms first use one of its operators; not a file the
  loader finds — a load's root is the package it loads, and the loader's text is in every binary's
  stamp already; not read at every load, which would fetch and check what the definitions cite of
  Init. No file's module may be `shard` (`reserved_module`). The three rest on `propext` because
  Init's own on `Nat` do. An expected type of `Nat` or `Int` decides a bit-level operator as it
  decides an arithmetic one; a shift's count is a `Nat` at either type. The bare `ediv` and `tmod`
  are the back end's own and are refused in a source with the spelling to write: at a zero divisor
  `/` and `Int.tmod` are total where the bare ones are stuck.
- One statement crosses a module's seam for a function, the same for compiled and for hand-written
  code, and it takes the function's answer on any memory the machine's agrees with on the data
  ranges (`COMPILE.md` §5; `v3/compile/x86/seam.shard`); not the answer taken on the machine's own
  memory — a compiled caller knows its callee's answer on the memory of its own run, which differs
  from the machine's in the caller's stack frame, and a callee whose answer looks at that word makes
  the statement false of a compiled caller; not three statements for a function with its contract
  proven on intermediate code — an author would prove on a second language, and every
  implementation would prove the contract again. What a module publishes of a function is stated
  against its meaning, a low form being optional and the module's own (`LAW.md` §6, 41); not the
  low form at the interface, which stood until that ruling. Assent, to the form: "Good -- this
  looks good to be the paradigm."
- The intermediate has no loop statement: every path of a body ends in a return or a tail call, and
  a loop is a function's tail call of itself; not `while` — a meaning's loop is a function that
  calls itself last, and with the two in one shape the proof that ties them follows the code, where
  a `while` would ask an invariant of each. A call takes its callee's answer and runs no body, so
  hand-written code needs no intermediate form. The pass's theorem is for a module at a time and
  assumes the seam's statement of each function called from outside; not for a whole program. The
  convention at a seam is System V's: six argument registers, the result in rax, six registers
  kept; inside a module nothing is fixed. The agent's choices.
- Nothing an author writes names anything in a file a tool wrote beside the source (`COMPILE.md`
  §5, `LAW.md` §6, 21 and 44); not a module of generated lemma statements that sources import — a
  reader would have to trust the generator to know what a theorem says, and making the file again
  would rename what authors cite. A statement an author's text cites comes from a form in the
  source with a fixed name. Assent: "yes, this matches my intent." The proofs a build finds are kept
  beside the claim and run again (`LAW.md` §6, 62); not made again by each build.
- The pass (`v3/compile/x86/pass.shard`) evaluates an expression on a stack of nine temporary
  registers, every register a caller does not keep; a deeper expression is refused. Not a push and
  a pop around each operand — a function's stack need would then depend on how deep its expressions
  are. The argument registers are among the temporaries, sound because a call's arguments are
  constants and locals, moved in after every expression before them. A file's data is what its
  start-up pushes (`x86/startup.shard`); not a data segment. The files that state nothing of a
  target (`ir.shard`, the ties) stand above `x86/`; the intermediate still takes its words and its
  mapped ranges from the x86 model's files, since no general form of a machine is designed before a
  second one exists (`COMPILE.md` §4). The agent's choices.
- ★ A function's locals: the first six in registers a callee keeps, the rest in words of its frame
  (§6, 26; `pass.shard` `ld_loc`, `st_loc`, `slots_in`, `slots_out`). A function's stack need counts
  the frame's locals, and a function's tail call of itself needs nothing. Chosen because the bar is
  no regrets against C: a function that fits its locals in registers pays nothing for the frame.
  Not every local in a word of the frame: a smaller proof by a fifth to a third, but each read and
  write of a local a memory access in every function, to be undone for speed later. Still a limit: a
  function takes at most SIX ARGUMENT WORDS; an argument on the stack needs the seam's statement of
  where arguments are (`seam.shard` `args_in`) said again. The agent's: the frame's locals are made
  by pushes of zero, not by one subtraction and a store each.
- A process's arguments (§6, 24 and 27; the choices inside are the agent's).
  *What the model says* (`models/x86/linux.shard` `args_at`) is a predicate on a start's memory —
  the count at the stack pointer, an address for each argument, at each address the argument's
  bytes, none 0, and a 0 after them, inside the stack's range —, and a file's theorem is for every
  list of arguments. It is what a kernel promises and no more: where the strings stand and in what
  order is not said, so no proof leans on a layout. Not a start built from the arguments by a
  function (one layout, the runner's); not the environment and the auxiliary vector (no consumer);
  not that there is a first argument (a kernel before 5.18 runs a program with none).
  *How a file reads them*: the start-up hands on an address, and the function it calls loads the
  count itself; the link theorem (`x86/link.shard` `start_exits_top`) is for a data range that
  reaches to any `top` in the stack's range. Not a start-up argument that is a loaded word; not a
  second range beside the data's: the two are adjacent, and one reaches over both.
  *A byte's read* is `movzx` in the model and `ELoad8` in the intermediate machine; not a word read
  and masked — the eight bytes at an argument's last byte need not be mapped by anything the model
  says.
  *The program `argsum`* (`v3/compile/test/argsum`) is tied STRAIGHT to its meaning, with no low form: a
  low form that follows pointers would take evidence that names what memory holds, the length of a
  string no code has. Not built: memory whose size the arguments decide, with one size check at the
  entry (`OPEN.md` §2).
- Output at the machine's boundary (§6, 24 and 28; the choices inside are the agent's).
  *The kernel's answers are an input of a run* (`models/x86/linux.shard`): a run takes, beside the
  processor's state, the list of answers the kernel will give the process's calls, and a statement
  about a file is for EVERY list. The run stays a function — K computes it, the evaluator runs it,
  the processor is compared with it — and "whatever the kernel does" is a quantifier over data. Not
  a run as a relation with a step that may go several ways (nothing runs it); not the answers as a
  function of the call's number (`LAW.md` rule 8). A used-up list answers that everything offered
  was taken.
  *What an answer is*: the kernel took a count of the bytes, at least one; it failed, with any error
  number from 1 to 4095; or it ended the process; and what it leaves in `rcx` and `r11`. Everything
  the kernel may do at a `write` has its answer. Not one error number: a program that tested for
  that number alone would be proven and be wrong of the others. Not `rcx` and `r11` as the processor
  leaves them: Linux states only that they are destroyed. The third kind is there because a write to
  a pipe nobody reads ends the process by a signal, so a statement naming only an exit would be
  false of `hello | head -c 3`.
  *What is outside is not in the processor's state*, and no step of the processor is given it: that
  code which makes no call leaves the output alone needs no proof (`laws.shard`
  `comes_of_reaches`). Not a field of the state, which every proof over a run of steps would have to
  say it keeps.
  *How a file ends is stated by an equation*, a function of the answers; not "what was written is a
  start of the text": the equation is what composes — the answers one write leaves are the next
  one's — and the weaker statement follows from it.
  *`write` has a rule for descriptor 1 and bytes all mapped to read*; another descriptor and bytes
  not mapped are stuck. Linux answers the second with an error; a model that said so would let a
  proof lean on it.
  *A failed write ends the process with 74*, `sysexits.h`'s number for an input or output error
  (`v3/os/how.shard` `status_io`; the loop is the platform's `write_all`, `v3/os/write.shard`). The
  status is not kept from a program's own: nothing reserves a number.
- A program that writes is a function on a World, and its code is tied to it; the World is in no
  code. The intermediate code has no local for it: the run has what is outside the process
  (`v3/compile/ir.shard` `wrun`). Nothing in the language says that a parameter is so dropped.
  The World is opaque, behind the kernel's view (`v3/os/world`; `LAW.md` §6, 42); not a record a
  program reads, which had programs calling into the model of the kernel rather than an interface
  whose behaviour they assume.
  - *A stopped process is a state of the World in a program and an outcome of a run in the
    machine.* A call leaves the World of a stopped process as it is, so a function on a World is
    total; in the intermediate machine a call in which the process ends ends its caller's run
    (`Outcome`). Not a machine state that absorbs: a loop that goes on by what a dead write
    returns has no answer on any fuel, and its theorem would say nothing where a write fails.
    The two meet at the tie, which asks that the rest of the program leaves a stopped World as it
    is.
  - *A program's value is a word and a World*, the word the status its process exits with. The
    failed write's status (`v3/os/how.shard` `status_io`, 74) is the platform's.
  - *The link takes an outcome and ONE result* (`x86/link.shard` `start_ends_top`): the memory a
    function leaves may depend on the memory it was given; how the file ends may not.
  - *The text a program writes is data the start-up pushes*: a module has no place for constants.
- One machine, one run: the laws of the intermediate language and the pass's proof are over `wrun`,
  the run with what is outside, and what is said of code that calls nothing outside (`iends`,
  `fn_ans`) is a definition over it, for every outside, with the outside left as it was
  (`v3/compile/ir_laws.shard`). Not a second run for such code with a lemma between the two: two
  sets of inversions and fuel laws, and half the pass's proof, written twice. Given up: the seam's
  statement no longer says that code ran by the processor's own steps alone; nothing used it but
  the pass and the link, which want less.
- One statement of a tie, and a rule a statement form (`v3/compile/tie.shard`, `tie_at.shard`): a
  function that calls nothing outside has the statement of one that writes, its World the World of
  what is outside as it was. Not an exact outcome with rules of its own for such a function: a
  tool that writes proofs would write two dialects, and a program that writes could not use the
  function without a second proof. Not each tie splitting its callee's outcome itself: the rule of
  a call does it. Given up: that the outside after such a call is the very one before it; a
  caller has the World of it, which is all a tie states.
  - *A loop's tie is an induction for whatever is outside*, its hypothesis used on what the line
    before left there; where that line stopped the process nothing is asked of it.
  - *One range for the data and the arguments*, from the pushed words to the top of the stack's
    range (`start_ends_top`).
- A tie has a CONDITION on the memory left, not a memory. The owner, of the option "One form. Every
  function states a condition on the memory left; 'unchanged' is the simplest case. `greet` and
  `say` get restated." against a second form kept beside the first: "1: a". Code that stores
  cannot name the memory it leaves ahead of its run; it can say that it is the memory given but
  for a range, and that a result stands in it (`tie.shard` `unchanged`, `changed_in`). The rule for
  a call gives what follows ANY memory the callee's condition holds of. Rejected: the memory left
  as a term, a function of the arguments written beside the code, which every caller would unfold;
  an existential outside the tie, which no rule could step under before the memory was chosen.
  - *A loop owes a condition on the memory it was entered with*: what its tail call gives, of the
    memory it was called with, is weakened by the store's own frame (`tie_weaken`).
  - *A representation says where its value stands* (`v3/compile/lib/rep.shard`): a relation with a
    region [lo, hi), the lemmas a match on the value gives in the terms code computes, and one
    `_keep` lemma, that the value stands in any memory that is the first outside a range apart
    from the region. What a run may read or write is a fact of its range list (`readable`,
    `writable`). Rejected: those facts proven inside each tie, the same arithmetic again each time.
  - *`up` writes one character a call because its meaning does*: a World has how each write went,
    so a program that offers an argument's characters in one call is another function of its
    World, not another representation of this one.
- The rule of a call that returns (`ir_laws.shard` `iends_call`) takes the callee's fact as a tie
  proves it and as the pass's theorem realizes it, and the run of what follows; the two are given
  on two fuels and the statement runs both on their sum, a run given more fuel answering the same
  (`wrun_more`). Not a run that hands the callee and the rest a fuel each: the pass's proof is by
  induction on the one fuel. Not a run stated as a relation with no fuel: the run is a function,
  which K and the evaluator compute and a test compares with the processor.
- A function's tie is stated for any program that has its callees at the indices its code names, so
  it names no program and holds unchanged where the module grows.
- The first program's functions (`v3/compile/test/calls`) are over `(BitVec 64)`, meaning and words
  at once; not over `Nat` with bounds: how an integer of any size is represented is open on purpose
  (`COMPILE.md` §8).
- `ir.shard` and `x86/startup.shard` hold no proof: the pass reads none, and a file's definitions do
  not import the link theorem.
- The start-up is data (`v3/compile/x86/startup.shard`; the link theorem, `x86/link.shard`; `LAW.md`
  §6, 24): the words it pushes, the count of words it leaves as a room, and at most six arguments,
  each a word or the address of one of its words. Which stretch is which buffer is the file's to
  say; not a description of typed buffers, whose theorem would be an induction within an induction
  for the same files.
  - The theorem is by induction on the data and on the arguments, over a table known from an
    address on (`tail_at`).
  - An address is taken from the stack pointer when the start-up runs; not a constant computed from
    where the model's runner starts the stack pointer: K accepts such a file's theorem on that one
    start, and a processor kills it, a kernel fixing no such place.
  - Every word is moved by the ten-byte form, one length for any word: the start-up is not tuned
    for size.
- The stack's place is not promised (`v3/models/x86/linux.shard` `start_at`, `stack_ok`; `LAW.md`
  §6, 25). A file's theorem is for every start that `stack_ok` allows: the stack's range begins
  above the table's end, the words the file needs stand under the stack pointer, and the range ends
  at or below 2^47. No alignment is assumed, none being used; the environment and the auxiliary
  vector are not modelled. Rejected: the one start the model's runner makes (`runner_start`) as the
  start of a statement — every address of a buffer was then a number, its evidence was `decide` on
  that number, and K accepted a file the processor killed. `runner_start` stays as an instance, for
  the model's runs. What a file shows of its data is stated once, for a stretch of words from ANY
  address (`v3/compile/stretch.shard`, `start_rep.shard`), and the model's own trial and
  demonstration are for every such start too (`buffers_exits`, `demo_exits`).
- Hand-written code at a seam. The tree has one piece, the system call's (`x86/sys.shard`); for
  whoever writes the next, what binds of the form tried and retired (`LAW.md` §6, 41):
  - Code proven against another form of its answer is brought to the one its caller runs with by a
    law of the statement, that code which realizes an answer realizes every answer that says no
    more (`x86/seam_laws.shard` `realizes_sub`); not by a second proof of the code. A contract over
    lists read out of memory is such another form; it is not made the answer itself, or
    hand-written and compiled code would be proven against two answers and a caller against one.
  - A contract is stated over the function's own rows, and holds in any table that has them
    (`realizes_part`; `models/x86/part.shard`).
- A view of a function that writes says what stands in the written range after the call and that
  everything outside it is as it was, and asks that what is read lies apart from it. Not one
  equation giving the memory after: it would name a function that writes a value into a memory,
  which the model does not have. What a view below asks and says of memory passes up through what
  every view above it states.
- What a function reads is no law of its view. A reader's fact gives its value for whatever stands
  at its addresses, so in any two memories in which the same values stand there its answer is one;
  a law of the reads would say again what the fact already says, proven from the body behind each
  view.
- The build of a claim is a library, and a build program is its kit and one call
  (`v3/compile/claim_build.shard`; `LAW.md` §6, 32). The kit is DATA: the rules of each statement
  form, the lemmas, the lemmas that carry a fact to another memory, the source functions, and what
  a start hands over (`CbKit`). Not a function the project passes that makes the walk's context: it
  would be a function passed across the library's edge for what is data. Not one build program with
  a table of kits: that is a configuration format.
- A call of a function of the program has three rules at a World, tried in order (`at_call_pure`,
  `at_call_kept`, `at_call`), the first two for a callee that leaves the memory as it was: what
  follows the call runs on the memory the call was made on. Not the one rule with the fact
  `(unchanged m m1)` carried to the memory after: carrying asks a region the changed range lies
  apart from, and that condition names no range. Not a rewrite of the goal by that equation inside
  the walk: the walk would know one condition's word.
- The walk's normal form of a meaning takes a value written as a pair apart (`pair_world`), so that a
  claim says "the World of the program's value". Not the World written out in the claim, which
  would restate the meaning's body.
- A PRODUCER OF CLAIMS is a model's session, a brief and a check (`v3/compile/PRODUCER.md`,
  `claim_check.sh`): a model writes the code, how each value is represented and the kit, never proof
  text; a fixed step proves or refuses; the model runs when a function is written, never in a build.
  What producers' programs show and do not is in `v3/compile/README.md`, "A producer of claims".
- A PROGRAM'S FILE IS MADE BY ITS BUILD (`v3/compile/x86/file.shard`, `start_rep.shard`,
  `file_walk.shard`). The owner, on three choices each put with a lean: "1: a, 2: a, 3: a -- let's
  proceed." (a bare assent on each):
  - (1) *What the start holds is written*, two definitions beside the code. Not derived by the build
    from the hypotheses of the entry's claim: a derivation would have to choose a layout, and
    whoever wrote the code knows what its entry is handed.
  - (2) *That the start provides what the entry's claim assumes is proven by lemmas* of what a start
    hands over, one for each kind, and the walk's search. Not a fixed menu of slot kinds with one
    theorem by induction over the slots: a new kind would change the menu's type and its theorem.
  - (3) *The final theorem is stated by one definition of the library*, a line a program. Not
    written out for each: twelve lines that differ in four names.
  - A program that takes no argument has a statement of its own (`file_ends_plain`), so that nothing
    is assumed of the stack above the pointer.
  - THE FILE IS WRITTEN FROM THE ACCEPTED THEOREM: the term from the statement K accepted, its bytes
    read off by the elaborator's reduction, and K asked that the term is that list before a byte is
    written. Not a writer program run beside it, a second statement of which file is meant; not the
    bytes as read without K's word, the reduction being the toolchain's, which nothing trusts. Of a
    file too long for K's reduction the bytes are the evaluator's, and the build says so (`LAW.md`
    §6, 55).
  - A program's file exists only where its build program runs, so the cases of a file and the
    processor's runs are `v3/compile/test/claim_build.sh`'s, native only (`LAW.md` §6, 35); the
    tests on both engines keep the libraries.
- THE FACTS OF A MEANING ARE MADE BY ITS BUILD (`v3/compile/stop_walk.shard`): that each function
  leaves the World of a stopped process as it is, and the status the meaning gives. DERIVED: nobody
  writes them; the build reads each function's type and equations, states the fact, proves it and
  prints it. Not a line a function in the claim: the sentence is the same for every function, so
  writing it gives a reader nothing to check and a producer one more thing to get wrong. The owner:
  "My only question is if derived will be flexible enough. Is it actually an adequate approach for
  every function we may want to write in shard, or is the surrounding harness flexible enough for an
  excepting function to implement something else?" The answer given: the statement is general, since
  the tie's rules dictate it; the proof is a recipe that follows the function's own recursion; and
  the walk uses any lemma a kit names, whoever proved it. The owner: "Agreed, let's proceed with
  option a on that basis." So:
  - A function the recipe does not cover does NOT stop the build: it is named, with no fact or with
    its question left (`no_fact_made`), and a tie that wants the fact stays open. Not a refusal at
    the first such function, which would close the way round the owner's question was about.
  - One form a function, the one that composes (`forall x w, x = w -> stopped w -> F … x = w`, as
    `v3/os/write.shard` `write_all_dead`), proven by its own induction with every other argument
    under the `forall`.
  - What the recipe covers and leaves is held on shapes no program has
    (`v3/compile/test/stop_facts.sh`).
- A TEST ON DATA IS WALKED BOTH WAYS, A LOOP THAT COUNTS IS TIED BY INDUCTION ON ITS COUNT, AND A
  MEANING'S NUMBERS ARE WORDS OR NATURAL NUMBERS (`v3/compile/walk.shard`, `num.shard`; held by
  `v3/compile/test/tie_shapes.sh`). Of numbers the agent recommended machine words, with natural
  numbers only where they cannot overflow; the owner: "Let's aim for both now -- proceed." (no
  reason given: a checkpoint).
  - A test nothing settles is followed in the CODE's order (`tie_at.shard` `at_if`), and the
    meaning's `if` is settled in each side from what the comparison answered. Not the meaning's test
    split first: the walk would have to know where a meaning tests before it reads the code.
  - A count's induction is on the measure READ FROM THE FUNCTION (`F.dec_1`), the hint naming only
    the local counted on; the call's descent is a lemma of the library's, from what the test's side
    left among the hypotheses. Not the function's own descent proof used again: it is stated over
    the arguments packed as one and does not apply by matching.
  - The one equation of a function that calls itself under a measure rewrites its own result, so the
    normal form takes none of them for a rule: with it a build did not end.
  - A tail call's rule states the Worlds' equation before it asks for the callee's tie, so the tie is
    asked for at the World the meaning names.
  - A word stands for a number by a hypothesis `(= (w64_val x) n)`; BOUNDS ARE THE CLAIM'S
    HYPOTHESES, in its author's words, closed where linear arithmetic can from the tests on the way
    and the words' ranges. A file's theorem whose tie keeps one is conditional on it.
- THE LOWERING HAS A JUMP FOR EACH OF THE FOUR COMPARISONS (`v3/compile/x86/pass.shard` `jcc_not`,
  `x86/stmt_if.shard`), and the proof of a branch is stated AROUND ONE LEMMA (`jcc_not_ok`: after the
  comparison of two words the jump's condition reads the negation of its answer). Not a case for
  each comparison and each way it goes.
- A LIST A FUNCTION MAKES STANDS IN A BUFFER ITS CALLER GIVES (`v3/compile/lib/fill.shard`). The form
  is C's: the function is handed an address in a region it may write, stores a byte an element, and
  answers the address after the last.
  - The condition is stated FROM THE ADDRESS ON (`wrote m lo hi d l`), with no word for what the
    buffer held before it, so that a tie is by plain induction on the list read. Rejected: the
    buffer's contents so far as a parameter, the list after a call a list joined to it — every step
    would owe a fact about joined lists, which no walk's normal form gives.
  - The answer is `(end_of d l)`, a function BY RECURSION ON THE LIST, so that the word of a tail
    call's tie is the word of the function's own by matching. Rejected: `d` and the list's length
    added, which leaves arithmetic on a length at every return.
  - Room is stated BY A LIST (`room lo hi d s`: a byte for each element), as long as what the code
    stores: a byte after a string is room for the string with that byte joined. Its lemmas fit the
    cases of an induction on the list, with no premise about a number.
  - THE STORE IS OF A WORD, a named shortcut: the intermediate language has no store of one byte. The
    byte wanted is the word's lowest, and `room` keeps eight bytes past the last. Until a store of a
    byte is built, a list cannot be made back to front, nor in the place of the one read. Rejected:
    that `(room … nil)` let one byte be stored, which the eight bytes would bear today — they go
    with a store of a byte, and a room would then promise what it has not.
- A PROGRAM SHOWS ITS BUFFER HAS ROOM BY A TEST OF A LENGTH (`v3/compile/examples/under/`; `rep.shard`
  `buf_rep`, `fill.shard` `room_fits`, `start_rep.shard`).
  - `under`'s MEANING SAYS BOTH WAYS: an argument shorter than 64 characters is one write, a longer
    one a write a character. The bytes are the same, but which writes are made is part of what a
    program on a World means. Rejected: a long argument written as it is, or passed over — less
    code, and a program nobody would want.
  - The buffer is A REPRESENTATION OF ITS OWN, stated in words, not bytes, so that the count a tie
    names is the count a start's lemma has, by matching.
  - `room_fits1` is for ONE byte after the list read. The general statement wants the length of the
    bytes after as a number the search can compute; left until a function stores two.
  - A tie whose room is to be shown states the room BEFORE the string's representation: the walk
    settles a rule's last premise first, and the arithmetic would have an unknown in it.
  - ONE REGION for all a program writes; a scratch word is the buffer's first (`buf_cell`). Rejected:
    a scratch word beside the buffer: a condition on two regions is in no rule.
- HOW MEMORY IS ALLOTTED IS A LIBRARY'S; THE FILE'S STEP NAMES NO REPRESENTATION (`LAW.md` §6, 37).
  The owner, to three questions each with a lean, this mend among them: "yes to all three, proceed
  with the file-step fix".
  - WHAT A START HANDS OVER IS A PART OF A PROJECT'S KIT (`claim_build.shard` `CbKit`,
    `file_walk.shard` `FwStart`); the pieces for the libraries here stand in `start_kit.shard`, and
    each build program names its own. Rejected: the lists copied into each build program, a
    producer's to get wrong; a registry the step reads, by which the step would again know where
    libraries are.
  - THE LINE IS A TEST (`v3/compile/test/compile_file_test.sh`, by reading the files): the compile
    system's own files import nothing but each other, the machine's model and the toolchain, and the
    steps of a build name no representation. A file joins the list by an edit of the test.
- A REGION WITH A MARK (`v3/compile/lib/region.shard`; `rev`): its mark in its first word, a chain of
  two-word cells as the first value of linked parts, room a hypothesis shown once from a count, the
  address of what is built a function of the mark and the list. The owner: "Let's continue with stage
  1".
  - TWO RULES OF THE WALK, for any program: a statement's words are READ OFF THE ENVIRONMENT's term
    before `rfl` checks (a lookup in the whole environment doubled a term at each statement), and
    STORES ARE MATCHED AS WRITTEN before a lemma is tried (`v3/compile/keys.shard`: else a lemma that
    does not fit is refused only after both memories are unfolded; `OPEN.md` §1). Rejected: the
    library bent round the walk, a lemma a store and a keep a representation — three times the
    lemmas, and the next library would meet the same cost; a pre-match of whole conclusions as
    written, which would refuse a lemma where the goal's term computes to its conclusion.
  - A cell's allocation is ONE lemma on the three stores as the code makes them (`chain_push`).
  - The store that makes a buffer a region stands in a function of its own, before the one that
    builds and follows: a store and then a call that changes the memory would want a condition
    carried over two changes, which the walk does not do.
- A PROGRAM'S STATUS MAY DIFFER WITH WHAT IT IS HANDED; A FILE THAT REFUSES SOME INPUTS SAYS SO IN ITS
  THEOREM (`v3/compile/x86/file.shard`, `file_walk.shard`, `short.shard`).
  - The entry's tie is asked to the status and the World the meaning gives of the start's arguments;
    a tie that says a closed word is fitted by one lemma (`fn_gives_word`). Rejected: the status an
    unknown the tie settles — it is made outside the scope of the arguments, so settling it wants a
    unifier of patterns, and a status may depend on the World too; a second theorem beside the
    first, two ways through the file's step for one statement.
  - THE WRAPPER (`or_short NEED LIMIT STATUS MEANING`): the meaning where what the arguments need is
    under the limit, else the status and the World as it was. The source says nothing of memory; the
    theorem says exactly which inputs are refused. The need is a NUMBER, in the units of the input,
    so the wrapper's test is the comparison the walk settles from the code's. Rejected: `fits` a
    proposition with its decision as a parameter, an instance at every use; a Boolean, which wants a
    lemma from a comparison's answer for each such function; the need in bytes of the region, one
    more step of arithmetic for no gain to a reader.
- A POOL OF BLOCKS WITH A FREE LIST is the second way to allot, against the same compile system, as
  the evidence for ruling 37's line (`v3/compile/lib/blocks.shard`, `blocks_reg.shard`; `thrice`). The
  owner, on where a region's memory comes from: "We can defer the decision for now -- continue with
  the second allocation scheme."
  - A POOL — blocks of one size, a free list threaded through the free ones, allocate the first free
    block or a fresh one — because it is the smallest scheme that gives memory back ONE OBJECT AT A
    TIME, and a heap of several sizes is pools. Rejected: "boxes", a uniform layout with a header,
    which is a question of how a value stands and not of allotting (`LAW.md` §6, 36); a heap with
    split and merge, arithmetic on sizes and no new question for the compile system; a free list
    threaded at the start, a loop whose tie would settle a test in its CONDITION.
  - IT STANDS ON THE REGION LIBRARY (`LAW.md` §6, 24): fresh blocks come at the region's mark, so that
    what the region built and the pool's blocks are apart by range.
  - THE STATE IS PIECES THAT LIE APART (`lib/own.shard`), the free blocks a COUNT and an address a
    function makes SOME word, its tie's answer a relation. Not the state as one predicate of the
    whole memory with the free blocks and a chain's cells as lists of addresses: that two blocks lie
    apart was shown pair by pair, every store's effect on every part was a lemma of its own, a
    second chain was not sayable, and a tie named every cell's address.
  - Room is said with both sides added to; not as a count less the free blocks, a difference of
    naturals in every lemma.
  - `alloc` is A FUNCTION OF ITS OWN, because its test is on the free blocks and its callers go by its
    tie.
- A FUNCTION THAT CALLS ITSELF AND GOES ON HAS ITS STACK SHOWN BY A PROVEN BOUND AND ONE CHECK AT THE
  ENTRY (`LAW.md` §6, 38; `v3/compile/README.md`, "A function that calls itself and goes on"). Chosen
  because no instruction is spent at a call, and the theorem says for which inputs the program runs.
  Not a check at each such call: a comparison and a branch a call, and a theorem that names its
  inputs only if the bound is proven anyway. Not the kernel's guard page: an assumption about one
  kernel, and nothing on a machine with none.
  - THE STACK IS THE PROCESS'S OWN, and a file's theorem assumes a stated number of words under the
    stack pointer: the static need and the words a level times the depth. Not a stack of the
    program's own, which is not built. The cost: where a kernel gives less than the theorem assumes,
    the process is ended by a signal, outside what the theorem covers.
  - A CALL THAT MAY NEST IS MARKED (`CRec`), and a run's depth counts only those. Not every call of a
    function: every tie would state a depth. Not told by its callee's index: the run of a statement
    does not know which function it stands in. The cost: whoever writes the code marks the calls,
    and a `CFn` call of a later function is refused.
  - THE DEPTH IS THE LAST WORD OF A TIE (`fn_ties_in … D`), and `fn_ties_at` is the same at 0; not a
    depth in every tie.
  - THE NEED IS TWO NUMBERS, a static need and THE WORDS A LEVEL, one a module. Not a need computed
    anew for each depth: the pass run as many times in K, its listing shown the same each time. The
    pass is proven for ANY words a level and ANY table that agrees with its answer; which it takes is
    checked by its own second run.
- A SPLIT IS ON A LOCAL OF ANY TYPE, ITS CASES READ FROM THE TYPE's recursor, which the session holds
  (`v3/compile/walk.shard` `tw_arms`; `stop_walk.shard`; held by `test/tie_shapes.sh`,
  `shapes_tree`). Not the hint naming the constructors and their fields: a producer would write per
  theorem what the type already says. Not a new call of the toolchain's view that answers a type's
  constructors: `statement_of` already gives them. The library that says how a tree stands in memory
  (`lib/tree.shard`) is named by a kit and by nothing of the walk.
- A COUNTED FUNCTION IS OPENED AT EVERY PLACE THE GOAL APPLIES IT TO THE TIE'S ARGUMENTS (`walk.shard`
  `tw_once`), since a tie may name its value twice, in its word and in its condition; the calls its
  body makes stay closed, being the induction's hypothesis'. Not at the first place alone, which left
  the condition unopened. Rejected: a condition written so that it names the function once, a pair of
  the two results: the tie's word names the value too.
- A TREE BUILT AND READ FROM A TEXT (`v3/compile/lib/grow.shard`, `scan.shard`, `text.shard`;
  `examples/tree/`). Each choice is a library's or the example's and none the compile system's
  (`LAW.md` §6, 37 and 39):
  - THE MARK'S WORD STANDS ABOVE THE BLOCKS, and a block is allotted after its node's parts, so that
    what a builder changes from a mark is one range and a tree built by a first call stands over the
    second call's build by one frame lemma. Rejected: `region.shard`'s layout, the whole value
    restated at each step, which two builds whose memories are not known cannot do.
  - A SECOND RESULT GOES THROUGH MEMORY: a cursor, a word of the region, and the meaning is two
    functions. Rejected: a meaning that returns a pair — the walk has no normal form for a pair taken
    apart under a count, and a tie has one word.
  - ROOM IS ASKED OF THE INPUT, a block a byte of the text, and what a reader leaves says it made no
    more blocks than it read bytes. Rejected: room asked of the tree read: the hypothesis would name
    the meaning's function, which the walk normalizes in the goal only.
  - THE FUEL IS IN THE CODE, counted down a call, so that the code's recursion is the meaning's own and
    no tie asks that the fuel suffices. A shortcut: C would not carry it. Rejected for now: a reader
    with no fuel, tied by a lemma for each reader that a call leaves less than it was given.
  - THE MARK'S REPRESENTATION SAYS THE MARK IS ABOVE 0, not that the region's base is: an entry has no
    fact about where the start's buffer stands.
  - THE MEANING TESTS BYTES AND DOES NOT MATCH ON THE TEXT, the owner's word with its condition (ruling
    39): a client that needs another form writes its own. Rejected for now: a second split inside a
    count in the walk.
- THE MODEL'S RUN OF A FILE'S CASES IS THE RUNNER BUILT AS A PROGRAM
  (`v3/compile/test/claim_build.sh`): it builds `v3/models/x86/run_main.shard` natively and runs the
  cases with that. Not under the loader's `--run`, which evaluates the runner — the model interpreted
  by an interpreter, minutes for seconds — and nothing the test holds asks for that; the kernel's own
  tests of the model still run it under the loader on both engines. Rejected: the cases split over
  several starts of the loader. On the bootstrap suite, where no built runner is to be had, a test
  starts the runner once for all its cases.
- A LOW FORM IS A MODULE'S OWN; WHAT CROSSES A SEAM IS STATED AGAINST THE MEANING (`LAW.md` §6, 41;
  `COMPILE.md` §5). Not a low form published for each exported function, which stood until a library
  was built behind a view: a view hides a low form's body, so a caller could do no more with its name
  and laws than chain them into the one fact now published; and a low form is written by hand, no
  tool deriving one, and wants one of each function it calls. Rejected too: a low form published
  where a module has one and not otherwise: two forms of a seam, and a caller's proof that differs by
  what it calls. Two implementations of one function share nothing unless the module keeps a low form
  inside, which it may.
- How a value that crosses a seam stands in memory: of a PUBLIC type, one a view states in full, it is
  each dependent build's own choice through a layout library (`LAW.md` §6, 37), and where two compiled
  modules pass such a value its layout is published in a file both import (the lexer's tokens,
  `v3/compile/examples/lex/toks.shard`; the parser's tree, `examples/flat/cst_at.shard`), so that
  changing it reaches both. Of a PRIVATE type, opaque in its view, the layout is the module's own and
  changes freely: a caller is to be given an opaque statement of how a value stands, with laws, and
  the code that touches it by the module's build library. That is expected and not designed; no module
  of the tree has it. Not every layout a part of the view: a module could then never change how its
  own private values stand.
- AN EXECUTABLE IS WRITTEN ONLY OF A THEOREM K HOLDS ON NO PARAMETER (`v3/compile/claim_build.shard`
  `cb_held`, `lib_build.shard` `link_build`; held by `test/seam_link.sh`; `LAW.md` §6, 40). A build
  asked for a file of a theorem that rests on a view's law writes none, says which law, and exits 1;
  the session that holds a program and its libraries writes the file, after the link's record of the
  theorem on no parameter. Not a file written on any accept: a theorem on a parameter is true whatever
  the library's code is, and neither an exit code nor a file on a disk says which kind of accept it
  came from. The owner, of a wrong library's file so written: "The fact that 2 happened tells me we
  have a disconnect. How did we build a full binary where it's end-to-end check passed while a
  subcomponent of it did not have closing proofs? Why is it not a full end-to-end check?" and, to the
  change: "Yes, go ahead and make that change".
  - Kept: the program's build alone, as the caller's half, the program proven from the view with the
    library's proofs unopened.
  - Rejected: the write left with the program's build and a gate that runs the library's build beside
    it, the fact then in two runs' outputs and in no tool; the program's build proving the library's
    law itself, which a view is there to spare.
  - Open: the link's session checks each library's laws again, from the proofs the library's own
    build kept; the toolchain's link takes no kept check of a library in their place, a kept check
    holding no proof.
- THE FACT AT A SEAM IS A TIE WITH THE CODE TAKEN OUT (`v3/compile/ext_at.shard`, `lib_build.shard`,
  `examples/tell/`). The choices are the agent's but the form of (1) (ruling 41) and where a file is
  written (ruling 40):
  - (1) WHAT A CALLER IS GIVEN of a function outside its module is `ext_ties_at`: the outside function
    answers an outcome that is the value's. A library states it once, over its meaning and a
    representation, and a caller's tie takes it as a hypothesis, because a walk then closes a call by
    it as it closes a call inside a module.
  - (2) THE ANSWER OF A COMPILED FUNCTION CALLED FROM OUTSIDE is its run's outcome where it has one
    (`run_ext`), taken by classical choice; a run has one outcome (`wends_one`), so a function's tie is
    that answer's (`ext_of_tie`) and code that realizes the run realizes it. The cost: the evaluator
    does not run a caller's intermediate code against it. Rejected: an answer defined from the
    library's contract: the pass's theorem is of the run, and a second statement would want a proof
    for each library.
  - (3) THE LAW IS THE TIE, AND ITS PROOF IS THE LIBRARY'S BUILD'S (`(fulfills count_tied (auto walk
    …))`); a dependent's theorem rests on it as a parameter. Rejected: the dependent's build proving
    the library's ties again; a hypothesis in the file's theorem in place of a parameter, which would
    pass up through every dependent's statement.
  - The forms of a file's theorem a build knows are a table a kit extends (`file_walk.shard`
    `FwForm`), so another form is a library's piece and no change to the build.
- THE PRODUCER'S CHECK LOADS THE BUILD PROGRAM CHECKED (`v3/compile/claim_check.sh`). The owner: "Go
  ahead and make claim_check.sh checked". Not `--unchecked`, which is for a root of the toolchain's
  inventory alone: it builds what a checked load refuses, a kit that does not type being built and its
  run ending in a trap. Rejected: both readings kept, the fast one for the loop and the checked one
  before a gate: ten seconds a turn saved, and a second answer to "does it build".
- The runtime's collector keeps a collection's marks (`v3/kernel/rt.h`): a cell that outlived one
  collection is not read by the next, and a full collection, which forgets the marks and frees what
  died among the marked, runs when the marked bytes have doubled since the last. A collection is due
  by the bytes allocated since the last — twice the marked bytes, 64 MiB at the least — and runs at
  the first request no free list serves. Not a collection due by the heap's growth that marks
  everything each time: the heap grew at every collection whatever stood on the free lists, and held
  ten times its live data. Not that one with the trigger alone changed: it holds the memory and pays
  15% to 64% more time. The owner, to the three: "Let's proceed with the collector that keeps
  survivors marked".
  - It rests on one rule of whoever fills a cell, the generated C and the runtime's builders: every
    field is stored before the next allocation and none a second time, so a marked cell names marked
    cells only. A numeral outside 63 bits is bound before the cell that holds it is made
    (`v3/meta/cgen.shard` `cg_binds`; `v3/pins/emit/big_field`).
  - The room it leaves: the heap reaches three to six times the live data. Not a collection due
    sooner, for less memory and more time. The owner: "Leave the collector as is" (no reason given: a
    checkpoint). A sweep walks every cell of the heap and is most of a collection's time (`OPEN.md`
    §3).
- A run that fills the runtime's region to its last byte goes on: a full collection clears exactly the
  marks' bytes (`rt.h` `rt_gc`), one byte more being the start bitmap's first, which carries the
  runtime's own cells. Held by `v3/kernel/test/rt_heap_end_test.sh` on a region of 1 MiB
  (`RT_HEAP_CAP`). `rt_alloc` is marked never to be inlined: the collector's roots are the stack and
  the registers as that call's entry saved them, which an inlined copy would not be. A run at the
  region's end lives by full collections, and ends as `heap exhausted` once one size of cell has none
  freed, whatever stands free in other sizes.
- A body's constants are lifted to functions of no parameters, and a binary computes a function of no
  parameters once. The lowering lifts the largest application with no variable in it
  (`v3/meta/lower.shard`, pass K); the generator gives such a function a slot, unless it reaches an
  extern (`cgen.shard` `cg_reach`, `cg_once`); and the slots are roots of the collector (`rt.h`
  `rt_once_bind`). Chosen because a third to two fifths of the cells of a checked load were literals
  built again at every use. The owner, to four options after a survey of evaluation time: "Let's go
  ahead with building 1" (bare assent: a checkpoint).
  - Not in `ev` and not in the Rust bootstrap: `ev` defines a run and has no slot, and the bootstrap's
    time is its own dispatch.
  - Not decided in the generator from the bindings of a body: which term is a constant is a judgment
    on the program, and the generator only transcribes; lifted in the lowering, the judgment is in a
    `Prog` that `ev` runs (`lower_test.sh`).
  - Not a slot for a function that reaches an extern: its calls are the program's effects
    (`v3/pins/emit/once`). Not one function for equal constants at several places: sharing them needs
    a table of terms by structure. Not a table the runtime fills as slots are first used: a slot at
    the function's place needs no call and has no bound of its own.
  - The cost: the value of a function of no parameters is held to the end of the run.
- What the kernel is taken to promise of `open` and `read` (`v3/os/world`; `LAW.md` §6, 42; the calls
  in the form of `write`, ruling 28): an `open` to read returns a descriptor with all of what the file
  at the path holds to give, or fails with an error's number, or ends the process; a `read` of an open
  descriptor gives a count of the bytes it has yet to give, from the first — none only at the end of
  the file or where none was asked for —, or fails, or ends the process. The owner, to this and to
  where a file is read to, as the agent's leans: "Agreed with the leans -- proceed." (no reason given:
  a checkpoint).
  - A World shows what the file at a path holds and what an open descriptor has yet to give, so a
    theorem can say that a program's output is the file's content. Not a World that shows nothing of
    files, the bytes read an input of a run: a theorem could then say "what it read" and not "the
    file".
  - The model predicts no descriptor's number, any below 2^31 being the answer's.
  - A call the model has no rule for is stuck, not failed: a `read` of a descriptor no `open` of the
    run returned, an `open` with other flags than to read, a path with no 0 among its first 4096 bytes
    or not mapped.
  - A file is taken as it is when the process starts: that nothing else writes it while it is read is
    part of what is promised.
  - What a `read` gives is bytes, never more than were asked for, whatever else is so: a program that
    writes what it read back from memory needs both. No `close`.
- A linked file is a list of modules, each naming what it imports (`v3/compile/lnk.shard`,
  `x86/file.shard`; `v3/compile/README.md`, "A file of several modules"). An import is a pair, the
  position in the file of the part that has the function and the function's index there; the file's theorem is proven
  once, by induction on what stands before a module. The owner, of a linked form that took one library
  function: "libraries with more than one externally visible function are somewhat important. When do
  you think we should fix that?" and, to this design: "Agreed, proceed." (no reason given: a
  checkpoint).
  - Not every library's code joined into one module for the pass: a library's ties would be made again
    for each program, and its calls renumbered. Not an object that names its own libraries as values,
    a tree: a module two others use would be laid out twice unless parts were compared.
  - The system call's code is position 0 and is imported like any other part, so that no file's form
    says which outside function is the kernel. Positions are written in the one statement that knows
    the order, a file's.
  - A program carries the WHOLE of each module it imports from, as a C program carries an object file;
    nothing leaves out a function or a module that nothing calls.
  - What an outside function of a program IS in a file is settled by computation on the file as
    written, so a build is handed no lemma of it, only each imported function's link.
  - The rule of a call of a library's function is one for any such function, except where the meaning
    tells an argument that the words passed do not — the bytes of a `write_all` —, which keeps a rule
    of its own (`v3/compile/plat/wa.shard` `at_put2`).
  - Left: a library function whose run opens a call that may nest does not cross a seam: an answer
    there is a run at the depth 0, and the pass is told one stack need for an outside function.
- The platform's module stands behind a view of its own (`v3/compile/plat/io/`), the ties of its
  loops the view's laws; not a claim cited by name — a program's claim that imports a file of
  pending proofs does not load alone, and behind a view the ties are parameters of the program's
  theorems, as a library's law is. A session that links checks the kernel's directory and each
  module's, and the program's kit holds nothing of a module's: the session joins the kits
  (`lib_build.shard` `link_build`, `kit_join`).
- The kernel's view and the platform's functions stand in `v3/os/`, not `v3/std/`: the view's second
  part names the x86 model's state, so its files import the model, and `v3/std` imports nothing but
  itself (`v3/kernel/test/std_test.sh`). Not the view split in two, a program's part in `std` and
  the model's part by the model: one implementation would have to give both, and a view over
  another's type is not designed.
- A file has one form, a list of modules (`x86/file.shard`), with what stands before the program and
  the program's imports among a statement's arguments; not a form for one module and another for one
  library. The program's module is taken at the depth its statement names; a library's function is a
  run at the depth 0.
- One build program a program: `NAME_build`'s `main` builds the claim and, where the views'
  directories are named on its command line, checks them, links and writes the file; with none named
  it checks the ties against the views and writes nothing. Not a second program that links: two
  binaries for one session's work. (`tell` keeps one, `tell_link`, for its test of the caller's half
  alone.)
- A meaning over an opaque World is evaluated where the model is linked
  (`v3/compile/test/says.shard`, the view's directory a root of the load); not by `rfl` on a World
  record, which no program sees (`LAW.md` §6, 42). What a program writes, as a theorem, is proven
  from the calls' laws, and only `say` and `show` have one (`say_says.shard`, `show_says.shard`).
- A room is left by a file's start, not pushed: `nroom` words under the stack pointer the kernel
  left, made by one `sub rsp, 8·nroom` before the data's pushes, so the data stands lowest, the room
  above it and the kernel's block above that (`x86/startup.shard`). Not zero words of the data, each
  eleven bytes of file; not a second segment of the executable, for which the file's header, the
  loaded-file lemma and every address of the file layer would move; not the instruction after the
  pushes, which would number the room below the data and move every data word's address in the
  lemmas that hand them over.
  - Nothing new is asked of the kernel in kind: a file's theorem states how many words of stack it
    assumes (`stack_ok`), and that number grows by the room. Under a smaller stack limit the kernel
    ends the process at the room's first touch, of which the theorem says nothing.
  - Nothing is said of what a room holds: a buffer's and a region's ties ask only where it lies
    (`buf_rep`), never that it was zero.
  - The room is an argument of every file's statement, after the data; a room of 0 has no
    instruction.
- Of a type of a meaning's own, the layout library's default is: a value one word; a constructor
  without fields a small number; one with fields the address of a block, a word a field, a tag word
  first where the type has more than one such constructor. The owner, of the page that proposed it:
  "1: yes, 2: yes, 3: yes. My only contribution is to push the infrastructure we build here to be
  general. Don't marry it to the region system unless you must." Of the next four entries: "The four
  choices look good -- proceed." (a checkpoint).
- A tie whose answer is a RELATION stands beside the tie of one word and a condition
  (`v3/compile/tie_r.shard`): the code returned SOME word and left a memory that a relation holds of
  together. A tie that states its result word as a term makes a function that returns an address
  state it as a formula of the mark, which follows the code's order of allotment and marries every
  claim to one way of allotting. Not "there is a word" stated outside the tie, which does not
  compose: after a call the caller's word may depend on the memory the callee left.
- An allotting library stands behind shared names (`lib/heap.shard`: `heap`, `used`, `cap`, `grown`,
  `fresh`, `built`): what a claim says of memory handed out is said in these names, and a second
  library that gives them serves a claim whose text differs in its import alone. Behind them today:
  a region with a mark, nothing given back.
- A block of the layout library is built by a CALL of a builder function, which allots, stores and
  returns the address; not by bare stores: a call's tie puts "this value stands at this address"
  among the facts held, where the stores would be read again at the return, deeper than the walk's
  search goes. The cost is a call an allotment, where C has none.
- The memory such a value stands in is a range that only grows: a value stated once stands in every
  later memory. So the allotting library does not use a freed block again; memory that is given back
  and overwritten is another library's (`lib/own.shard`, below).
- The lemmas of a type's layout are not made by a generator of source text. The owner: "I don't like
  that the generator seems to be emitting strings. I should have been checking earlier steps for
  this, but why isn't this using the standard metaprogramming approach of using the shard kernel as
  a module?" (`LAW.md` §6, 31 and 44, where the rest of the owner's words stand.) It broke a second
  rule as well: the claim written by hand named lemmas the step made, and the code called builders
  it made (`LAW.md` §6, 21).
- How a value stands may be said by a DESCRIPTION, as data (`lib/shape.shard`): a number, or a block
  of fields; the lemmas a walk wants are stated of descriptions and proven once, by hand, and a type
  brings ONE function from its values to descriptions, written in source. Nothing is made for a
  type, and a claim names only what a source file states. Not one layout for each use of a type with
  a parameter, as a template is: a list of tokens and a list of bytes are two functions. The owner:
  "Agreed with both decisions -- run the test of that route and build the CLAUDE.md."
  - A lemma whose conclusion names a computed word is restated with the word a variable and an
    equation as a premise, since the unifier computes the word on every goal the lemma is tried on
    (`OPEN.md` §1). A workaround: of three options, "Go with 1 -- pin the cost, bounded to half a
    day."; then "We can adopt that cure as a workaround for now, but I think we will need a deeper
    fix in search eventually. Go ahead with adopting the route and carry the lexer on it."
  - A description of every number is one form, `(SNum n)`, whoever holds it; a library's rule of a
    tail call reads the value from the caller's relation (`heap.shard` `rat_tail_built`), since a
    walk finds a callee's unknowns from the facts held and never from the goal.
- A claim's hint `(open F…)` names the functions of the meaning one tie's walk opens beside the
  kit's (`claim_build.shard`); not one list for a whole claim, which cannot say that a function with
  code of its own is opened in its own tie and stays as written in the tie of code that calls it;
  nor a callee's tie that states the function's body as text, which changes nothing in the tool. The
  owner: "Keep the hint; go ahead and land on compiler" (a checkpoint).
- A listing's place in a file is decided in one walk of its table (`x86/code.shard` `placedw`,
  `placedw_ok`), not by seeking each instruction from the table's start, which evaluates the table
  again at each seek and grows as the square of the listing: K held 45 GB and had not ended where
  the one walk took 2.2.
- `lex` writes a line a token, all in one write (`examples/lex/lex_show.shard`): a stand-in for a
  formatter's printer, chosen to make the lexer's answer visible and comparable. Not a write a byte
  or a write a token: a system call each. Its meaning says `as_bytes`, since the kernel's view
  appends what a write is handed as given (`sys_write_live`) and the theorem is of each number's
  lowest byte; that a token holds nothing but bytes of the file is not stated of the meaning.
- What a proven file writes on the processor is held, byte for byte, to the meaning's functions run
  as an ordinary program (`test/lex_ref.shard`, `test/flat_ref.shard`): the unproven chain against
  the code proven of the same functions, with one small source's lines written out in the test. Not
  a case on the machine's model: its runner gives a kernel no file.
- **The lexer stands in memory as a C program has it: splits in a row, a test the code did not make,
  lists as linear memory** (`LAW.md` §6, 46). The owner: "This matches my notions, and I agree with
  rewriting the lexer first. I expect it was forced into the shape it has now by limitations in the
  system, and it is reasonable to focus on the worst of those first." The limits were lifted in the
  walk and the claim's builder alone; no tie's form, no intermediate language and no pass changed.
  - SPLITS IN A ROW. A claim names its splits in the order they are made, each case of one split by
    the next, an arm's fields named for a later split: `(induct cs) (cases st (LStr s esc)) (cases
    esc)`. A later split's local is introduced with the goal's leading binders as far as it and no
    further, so what the statement assumes of it is split with it. Not one split a tie with the
    meaning cut by hand into a function of a tag number: a loop that wants two splits is then pieces
    of code that hand the state back through memory, and each program pays for it.
  - A TEST THE CODE DID NOT MAKE is settled from the same comparison made by the code and, where no
    fact does, by linear arithmetic over the goal's hypotheses (Proofs and automation, "A MEANING'S
    TEST NO FACT SETTLES IS GIVEN TO ARITHMETIC"). Not the test made again in code: code and proof
    for a branch never taken. Not the meaning rewritten by the equation learned: a later fact stated
    of the variable would no longer match the goal. A helper that answers a Bool is not tested as a
    call — the walk's tests are of numbers, a fixed table (`tie_tests`) —, so `is_delim`'s compares
    stand in the loop.
  - HOW THE VALUES STAND (`lib/recs.shard`; `examples/lex/lex_rec.shard`). The state is three words
    of the loop: a tag, the open token's first address, the byte before. The open token is the
    input's bytes from that address up to the byte read; a token is a record of three words, its
    bytes named where they stand in the input; the tokens are an array of records open at the
    allotting library's mark. Not the tag and a length packed in one word: the walk's arithmetic has
    no shift and no mask. Not the tag as a term of the state among a tie's arguments: a caller's
    walk would read a function backwards. Not the last byte loaded from the address before: a load
    the tie cannot show safe for the empty atom. Not records in a buffer of their own beside the
    heap: a second range and its facts, where the mark already gives "nothing above". Not records
    linked: a word more a token, and the order turned by a copy.
  - THE TEXT WRITTEN is pushed a byte at a time at the mark (`rbtop`, `byte_push`), at a call a
    byte; not a line's block allotted and filled by stores below the mark, which is not a memory
    that only grows; not a list made in a buffer (`fill.shard`), which has no rule that joins what a
    call wrote to what follows.
  - Not lifted: one result word, six argument words, the pass's order of calls, a store of one byte.
- **Memory that code overwrites is said as pieces that lie apart, and that is a library
  (`lib/own.shard`); the walk reads a fact made of pieces and names no library** (`LAW.md` §6, 46
  and 47). The owner: "Form A sounds good" and "my default position is that stuff like this should
  not be built as an assumption in the compiler when it can be reworked to be one of many libraries
  that do the same."
  - THE FORM. A piece is some addresses and a memory that holds its bytes there; `(star A B)` is two
    parts apart, EACH WITH A MEMORY OF ITS OWN that is the whole's on its addresses; `(own lo hi m
    A)` is a piece inside [lo, hi) whose memory is m's there. Nothing is asked of B when A's bytes
    change, and the store is one lemma for any rest. Not one predicate of the whole memory with the
    blocks' addresses as lists: that two blocks lie apart is then shown pair by pair, every store's
    effect on every part is a lemma, and a second chain is not sayable. Not partial maps from
    addresses to bytes joined where disjoint: equality of functions, and option cases at every step.
    Not predicates of the whole memory with a stated footprint: each piece owes that it reads
    nothing outside it, and a rest that is a parameter would owe it as a premise of every tie. Not
    facts about the whole memory with footprints and their apartness beside them: pairs again, found
    by search.
  - `own` may let a piece go (`own_drop`: it says of SOME piece inside the range); not a statement
    of the whole range exactly: a region that gives nothing back is said with no lemma, and nothing
    needed the other.
  - A tie says "for any rest", the rest a parameter of the theorem. Not a run that keeps what a
    function may write and stops outside it: a change of the machine every pass theorem is proven
    over, for what a parameter states.
  - An address is some word (the relational tie), and a pool's state is a COUNT of free blocks, a
    list of units that a tie splits on; not the addresses as lists, which a function that frees a
    chain would have to name.
  - A piece's last argument is its address: a piece without it is what a function is said to make,
    with no lambda in a claim, and the address is the key a walk finds a piece by.
  - A lemma that opens a piece names the words the piece hides as THE MEMORY'S OWN LOADS, so opening
    binds nothing and is one lemma applied forward; not an existential opened in the walk, new
    locals at a point that has no rule for them. It concludes under the fact's other name, `opened`,
    by which a walk tells a lemma to apply forward from one to apply to a goal.
- How the walk works on facts said as pieces (`pieces.shard`, `walk.shard`): a goal of the fact's
  head is read, not searched, since a fact applied to a description it does not fit is refused only
  after both are unfolded (`OPEN.md` §1); pieces are followed BY THEIR PLACE, not by their term,
  since a term of one opening of a goal is no term of the next; a piece is opened BEFORE a statement
  is walked, since a store must find its word as a piece of the fact on the main goal; a piece
  wanted and not held is made by a lemma that concludes it, the goal first cut where it wants more,
  so no statement with an unknown is ever stated. A cut takes no level of the search's depth: at a
  level a cut, a description that wants two pieces made never closed.
  - The names are a kit's: a row of the rules' table (`tie_pieces`), and with no row the walk does
    what it does without pieces. Not the library as a file of the compile system that the walk names
    (ruling 37's line). Not the matcher outside the walk: shard has no function values at run time,
    and the search's recursion would take it as a template's parameter throughout.
  - A library's rules of a call are tried before the general ones (`tie_rules_rel`): the general
    rule closes on such a callee and leaves its condition as one folded hypothesis, which no walk
    reads; the library's rule (`at_call_left`) hands on the facts it is made of.
- What stands outside a range and is pointed at — the strings of a chain's cells — is said in a
  memory the description NAMES (`schain slo shi mS l a`), with the fact beside it that the memory
  now is that one but for the range (`changed_in mS lo hi m`), which the walk restates at each later
  memory (the row's `since`). A piece cannot say it of the memory now: a piece's memory is its own
  addresses'. Not the strings said in the memory now and moved at every store by a lemma of the
  chain: a word loaded in one memory and a lemma about another do not meet as written. Not a lemma
  shaped for the count of a function's stores, which the next function would want again; not a
  deeper search for every premise.
- The libraries whose facts are of the whole memory stay as they are and meet `own` at a range's
  bounds (`own_out`, `own_keep`), with one lemma each way that takes a string from the one to the
  other (`argv_head_back`, `schain_elem_now`); a list is said where the library that carries it says
  it — in the memory the chain names, its load no longer met the chain's lemma. `thrice` is the
  program.
- **MEMORY FROM THE KERNEL: the mapped ranges are the processor's state, in two lists** (`LAW.md`
  §6, 48 to 50; `v3/models/x86/x86.shard` `Cpu`): `segs`, the ranges a process was started with, and
  `maps`, those the kernel has granted since, the last first. An access lies in ONE range of either;
  code is fetched from `segs` alone; no step of the processor changes either list, and `maps` is
  changed by the kernel's two calls and by nothing else. Not ONE list that `mmap` adds to: the frame
  laws and the contracts of hand-written code rest on "what is mapped is the same before and after a
  function's code", which stays true of `segs` as it is stated, and with one list every such proof
  is redone.
  - `mmap` has a rule for a request of new memory where the kernel chooses, to read and write,
    private and of no file, of a positive multiple of a page. It is answered by the kernel's next
    MEMORY answer, a fourth part of what is outside a process that a program's World does not show
    (`v3/os/world` `os_world_mm`): a meaning never asks for memory. The address named is granted,
    with zeros, where a range may be granted there (`free_at`), and is "no memory" where it may not,
    so that EVERY list of answers is a kernel. `munmap` has a rule for the WHOLE of a range `mmap`
    granted and for nothing else.
  - The agent's choices, assented to in one line (`LAW.md` §6, 52: checkpoints): `munmap` may fail
    (Linux can: a merged mapping is split at the limit of a process's mappings) and may end the
    process; an answer naming no grantable address is "no memory"; the narrowness of the two rules;
    and a program that asks for memory may so be ended by the kernel, which its file's theorem says.
  - Not modelled: a kernel that grants a range and ends the process when a page of it is first
    touched; a fixed address or a hint; a file mapped; a range grown in place, given back in part,
    or reserved and committed as it fills; a change of permission.
- The intermediate machine carries the ranges as state (`LAW.md` §6, 49): a run is AT ranges and
  goes on at those a call left, and the machine knows neither call: each is a case of the kernel's
  one outside function (`v3/compile/sys.shard` `sys_ext`). It keeps ONE list, a granted range told
  by its permission. The ties that say nothing of ranges (`tied`, `tied_r`) mean "left as they
  were", so no claim changes for them; a tie whose relation is of the ranges too (`tie_g.shard`) is
  needed INSIDE any function that maps and unmaps, and the tie that may end early is built on it
  (`tie_f.shard`). What such a function leaves of memory is `kept_on`, the memory given on every
  address the ranges hold; not "unchanged": the bytes it wrote stay where no range is.
- At the seam (`x86/seam.shard`; the sentence is `COMPILE.md` §5's) the data ranges are fixed, and
  the ranges of the moment are the granted ones, then those (`ranges_at`). The data ranges COVER
  what the process was started with, the rest of it at no permission (`shut`, `link.shard`
  `rest_rs`), and hold no range that may be given back (`data_ok`): the kernel's verdict on an
  address must be the same by the intermediate machine's ranges as by the processor's. Not the
  ranges recorded a second time with what is outside a process, into which memory given back could
  never fit; not the intermediate ranges as the data part alone, where a range would be "free" that
  the processor's kernel refuses.
  - `kept_mem` is asked only of bytes the process's own ranges hold, and a table of code stays in
    place by the bytes mapped to EXECUTE (`seam_laws.shard` `same_code`), since a granted range may
    begin within the fifteen bytes past the code that no range need hold.
- The system call's code is ONE piece, which sets the three further arguments of a request for
  memory before EVERY `syscall` (`x86/sys.shard`), at 22 bytes a file and three instructions a call.
  Not a second piece of hand-written code for `mmap`: a second proof at the seam and a second entry
  before every program. Not the three taken from the program: a function takes six argument words,
  and the model has a rule for these values alone.
- The file of a program that may end early has forms of the file step's own (`x86/file_or.shard`;
  `file_walk.shard` `fw_forms_own`), proven from the same core with what a file ends by left to the
  run (`file_ends_some`); not brought by a program's kit, as a library that lays a file out another
  way brings its own: this one lays nothing out another way. `tie_g.shard` and `x86/file_or.shard`
  are among the compile system's own files (`test/compile_file_test.sh`): they name no
  representation and no way to allot, and `COMPILE.md` §6's statement of a binary has the declared
  failure (`LAW.md` §6, 52: a checkpoint). `map.shard`, the rules of the two calls in a tie, is not
  of them: a kit hands its names over.
- Which end a run of such a program comes to is by the kernel's memory answers, which a World does
  not show, so no test case is the theorem's right side evaluated; instead the model's run is held
  on kernels that answer requests for memory each way, each end one the theorem allows, and the
  processor's under limits on the process's address space, where a real kernel refuses the page
  (`v3/compile/test/cases.sh`, `scratch`).
- **THE PLATFORM'S MEMORY MODULE is a compiled module behind a view that publishes what a call
  does** (`LAW.md` §6, 49 and 53; `plat/mem_ir.shard`, `plat/ma.shard`, the view `plat/mem`): asked
  for n bytes at any ranges, an address and one new range of whole pages there, zeros in it, before
  the ranges there were — or 0 and nothing changed; a granted range given back and the ranges
  without it — or a failure reported and nothing changed; either may find the process ended by the
  kernel.
  - A failure is ANSWERED, and the module ends no process; not an exit with a status of its own,
    which saves each caller a test and takes the decision from every program.
  - The ranges are named EXACTLY; not "at least what you had" (`LAW.md` §6, 49).
  - `put` takes the SAME count a `get` was asked for and rounds it the same way, since the model's
    `munmap` has a rule for the whole of a granted range; it answers 1, not the kernel's error,
    where it is not done; `get` answers 0 for a count of 0 or above 2^47.
  - What is published is a RELATION (`mem_gave`, `mem_gone`), not a tie against a meaning (the form
    of ruling 41): a meaning never asks for memory, so the two functions have none to be stated
    against. For that, a function's tie that names the ranges it returns at (`tie_f.shard`
    `fn_ties_gin`) and what a caller is given of an outside function tied so (`ext_f.shard`) are the
    compile system's own: they name no way to allot.
  - A caller's facts about the module are AT EVERY RANGES (`gets_at wx j`, `puts_at wx j`), since
    its ranges are not what they were after a call.
- In a loop whose ranges change from round to round (`examples/hop`) the hypothesis of a round is
  "the range held may be granted beside the rest `R0`", with the function entered at that range and
  then `R0`: the next round's hypothesis is then this one's at another range (`plat/ma.shard`
  `grantable_under`, `seg_out_second`), and the call of itself is a tail call of a function tied by
  a relation of the ranges, with a rule of its own (`tie_f.shard` `fat_tail_g`).
- **A WHOLE FILE IS READ INTO MEMORY THAT DOUBLES, by a module behind a view** (`LAW.md` §6, 53 and
  54; `v3/os/whole.shard`, `plat/whole_ir.shard`, `plat/wh.shard`, the view `plat/whole`). The
  meaning is rounds of a fixed count, `(read_all fd 65536 w)` until a round gives fewer bytes than
  it asked for: no count in it turns on where the bytes are kept.
  - The bytes and the World are TWO FUNCTIONS of the same rounds (`read_whole` is the pair), so a
    tie's World and its relation normalise to a test each, and what the rounds do after a stop is
    one fact.
  - The rounds are bounded by a LIST that no run reaches, of 2^47, so a caller is asked nothing of
    the file's size; with none left the meaning reads one last round, so that the code's read is the
    meaning's there too, and the case is closed by a lemma (`wh_spent`). Not a count as the bound: a
    bound the code never tests is never settled by the proof step. Not a bound by what the
    descriptor has left to give, which a caller would have to show of every file. The price: as
    written the meaning is not runnable by an engine (`OPEN.md` §2).
  - The buffer has the count asked for in its first word and the count of bytes in its second, the
    bytes from its seventeenth byte. Where fewer than 65536 are free a range of TWICE the count is
    asked for, the WHOLE old count copied a word at a time (the intermediate language has no store
    of one byte), and the old range given back.
  - The reader EXITS WITH 75 itself where the kernel has no memory or does not take a range back;
    not a status the caller names, which the code would have to be handed. A program that calls the
    reader declares 75 as its own failure too.
  - The view publishes ONE law, the entry's tie (`wholes_at`, at every ranges); the ties of the
    functions under it are the implementation's own theorems.
  - `show` stands on it for a file of any size and GIVES ITS BUFFER BACK before it returns.
- A fact of a LIVE World — a descriptor is still open after a read — is proven inside a caller's
  rule and handed to what follows (`plat/io_f.shard` `fat_read_by`, `sys_f.shard`
  `fat_sys_open_by`); not a premise a build solves: a tie's continuation is stated at a World whose
  liveness is known only inside the rule. For the same kind of reason a rule of a call states the
  call's words as one premise and what they are as another (a lookup left unreduced in the
  environment fails to match what follows), a folded relation after a call has a caller's rule that
  hands its parts on as hypotheses (`fat_ensure_by`, `fat_whole_by`, `fat_get_by`, `fat_put_by`),
  and a session that links a program with several platform modules is handed ONE kit for them
  (`plat/whole_kit.shard` `whole_link_kit`), since two kits joined give the first one's rules where
  both name a form.
- **AN INPUT STANDS WHERE THE READER LEFT IT, in a region of its own beside the allotting
  library's** (`LAW.md` §6, 46 and 53; `lib/span.shard` `span_at`, `beside`). That the two regions
  lie apart is part of the span, stated once where it is made; a keep lemma asks nothing beyond the
  library's later memory, and a tie that reads input bytes states one hypothesis more, that the
  span's region is readable. Not the bytes inside memory the allotting library handed out, with a
  room that is a number of the program: every input would then stand in that library's memory and
  have a size limit. Not one range by a copy of the reader's buffer: a copy a C program does not
  make, and a limit that forces a program's shape is lifted and not worked round (`LAW.md` §6, 46).
  Not the bytes copied into a list of cells: sixteen bytes more a byte, and a pass more.
- `lex` gives nothing back: the reader's buffer and its own range are the process's to its end, as a
  C program's are at its exit. What a file ends by reads the WORD an entry returns, so the file's
  form asks that the entry be tied by SOME relation of the memory and the ranges left that fixes the
  word (`x86/file_or.shard` `fn_gives_or`; `tie_f.shard` `word_only`), and a build says that its
  entry keeps memory by a form of its kit (`start_kit.shard` `start_keeps`). Not both ranges given
  back before the return: two system calls and a failure more, for a statement nobody reads. Its
  status 75 is the kernel's refusal of memory, which the meaning does not have and the theorem
  leaves to the run.
- A kit lemma whose conclusion compares a computed count is stated with the count a variable and its
  fact the last premise: it is tried on every comparison of a loop, and each refusal is otherwise a
  computation (`OPEN.md` §1).
- **A FILE'S THEOREM IS OF WHAT THE FILE FUNCTION ANSWERS, and a long file's bytes are an engine's**
  (`LAW.md` §6, 55: "Agreed with option 1, and restate the theorem right after"). The fourteen facts
  of the assembled file are ONE CHECK THE FILE FUNCTION MAKES (`x86/file.shard` `pf_ok`); `pf_out`
  answers the file's bytes where it passes and nothing otherwise; and a file's statement is: for
  whatever bytes `pf_out` answers, a process started from them ends as the meaning says. Not a
  theorem of the term with the facts as premises K evaluates: each walks the output, K's evaluation
  of a list nests as deep as the list is long, to a depth of 8192, and the lexer's file was past it.
  - Not K alone, restated place by place: every place that walks the output would take a shape K's
    evaluation can follow, the limit forcing a shape that ruling 46 says to lift, and Lean's own
    kernel has the same limit. Not K alone with each module's bytes checked and the file assembled
    by proven lemmas: no new belief, but large proof work in the assembler's and the link's theory
    and hours of K for a megabyte. Not a deeper K: sound, and it moves the limit without touching
    the time.
  - The statement quantifies the BYTES and keeps the numbers as functions of the code (`pf_chi`,
    `pf_need`), where the answer could have carried them: one thing is read off an answer.
  - A theorem of a code the function answers nothing for says nothing, and is accepted: what refuses
    such a program is the build, which reads the answer and writes no file (`claim_build.shard`
    `cb_answer`; held by `test/file_check.shard`).
  - The evaluator is asked the function's value of EVERY file (the view's `program_value`). Where K
    read the bytes and accepted them the two are compared, and a difference writes nothing (`LAW.md`
    rule 21); where K's reduction gave out, the evaluator's bytes are written and the build says
    that they are its word. Whose word is taken is decided by whether K can read the answer, and by
    no flag: no project chooses the weaker word for a file K reads. Where the evaluator gives no
    value for a file K did read, the file is written on K's word and the line says that nothing was
    compared. No test plants a difference between the two.
  - What is then believed of a long file is on `LAW.md` §4's list and in `COMPILE.md` §7, and ends
    when the compile system compiles the file function itself.
- **A list of any type as records has its lemmas stated once, the type's function a parameter of
  each lemma** (`lib/recs_as.shard`; `FRONT.md` §2). `(recs_as T f … xs)` is `recs_at` of `(List.map
  f xs)`; each lemma is stated of a list written by its constructors, so what a tie holds after its
  induction fits a premise as written. Not a family for each type: text for one type that a library
  states once. Not a family over the type's own recursive function in the hypothesis, which the
  unifier would compute wherever a lemma is tried: not tried. The lexer's view and the parser's
  publish `toks_at`, and one lemma (`toks.shard` `toks_as`) hands the parser's loop its tokens as
  `recs_as`; the views are not restated on it. One type stands on the library: it pays at a second,
  and a layout with addresses in it is not tried.
- **`lex` reads the tokens of the lexer's module by their published layout** (`LAW.md` §6, 63: "Go
  ahead with converting lex to use the lexer module"). ONE HOLDER of the lexer's code: the module
  `examples/lex/lexer` holds the loop and its ties, and `lex` and `flat` call it across its view;
  not a second holder in each program, the loop's tie proven twice and its kept proof standing
  twice.
  - The text keeps its PROVEN BOUND, four bytes a byte read (`lex_width.shard`), and a push of a
    byte tests nothing; not `flat`'s tested push (`lib/heap_f.shard` `made`), which spares the bound
    and would put "or 75 where the text does not fit" into a theorem that does not say it.
  - The lines' loop reads records in a range of their own (`recs_at`), its tie by induction on
    records, the tokens handed it as their records (`toks_recs`). Not an induction on the tokens
    themselves, which wants `recs_of` opened at each step: not tried.
  - A lemma that one program's kit would borrow from another's files stands in a library
    (`lib/path.shard`, `plat/carve.shard`).
- **THE LAYOUT OF A PUBLIC TYPE THAT CROSSES A SEAM IS PUBLISHED, in a file both modules import: the
  pathfinder, not the form of every seam** (`LAW.md` §6, 63). `flat` is one program of three
  modules, the lexer and the parser each behind a view: the lexer's tokens stand as
  `examples/lex/toks.shard` says, the parser's tree as `examples/flat/cst_at.shard` `nds_rep` says,
  no deeper than a thousand. The owner ruled the tokens' layout public, "as the pathfinder", and of
  the tree said "the tree publishing by its layout is fine for now" (a checkpoint). It fits a type
  stated in full, whose standing in memory is each dependent build's own choice through a layout
  library (`LAW.md` §6, 37). A type opaque in its view is to keep its layout and the code that
  touches it as its module's own: a caller is to be given an opaque statement of how a value stands,
  with laws, and the access code by the module's build library. That is expected and not designed;
  its first consumer is the first compiled program on the library's `ByteArray` or `String`.
- A compiled module is HANDED ITS MEMORY by its caller: a range as two words, inside which it does
  what it likes, its view stating the room it needs as a premise of its caller's (`lexer_at.shard`
  `lx_need`) or testing each allotment (the parser). So the lexer's module calls nothing outside
  itself and cannot fail. Not each module asking the platform's memory module and publishing the
  range it leaves, as the reader of a whole file does: a view whose ranges change, a second import a
  module, and the policy of how much to ask hidden where a caller cannot size it. This is one
  library's answer (ruling 24) and not the compile system's (`LAW.md` §6, 37).
- A program asks the platform ONCE, for a range sized by the bytes read, and hands on its parts
  (`plat/carve.shard`): one grant's facts and one list of ranges for all that follows. Not a request
  a part: grants to keep apart, a list of ranges that grows under every later tie, and each earlier
  fact carried over the zeros of each new range. The sizes are the agent's: `lex`'s parts hold its
  proven need; no bound is proven of `flat`'s tree or text, each allotment is tested, and its
  theorem says "or 75".
- `flat` writes a line a node at the top (`flat_main.shard` `flat_tops`): the formatter's flat
  printer prints a node, and no function of the formatter's prints a whole source flat. A comment
  inside a list is printed where it stands, as that printer does.
- A law's relation names its value by the TERM, `(parse ts …)`, and not by a variable with an
  equation: a callee's fact spells the term, and a walk rewrites by no equation.
- A directory is checked under ITS OWN KIT where a session links modules of different kinds
  (`lib_build.shard` `link_build_by`); not under one joined kit, which tries each module's lemmas on
  the other's goals. A replay does not search and needs neither.
- **THE PARSER IS TIED ON MEMORY SAID AS PIECES; its answer is a variable of the loop's tie, and a
  step of its meaning a lemma** (`LAW.md` §6, 57; `examples/flat/parser/parser.shard`). No tie's
  proof is written.
  - The tree and the open frames are each ONE description by recursion, a node's bytes in a memory
    the claim names (`cst_own.shard`). Not frames as a fact of the whole memory with a keep a store:
    the lists turned and the lists built share blocks, and that they lie apart would be shown pair
    by pair.
  - The place blocks are taken hides its mark; not the mark and the count after stated, as the
    pool's ties do (`lib/blocks.shard` `ptop`): for a parser, a second copy of the parser counting
    blocks.
  - An open frame carries how many frames stand from it down, so the tree left is no deeper than the
    limit BY THE TIES, the limit being the code's own test. Not a depth counted by the meaning: the
    formatter's parser has none, and the theorem says "or ends with 75".
  - The parse's answer is A VARIABLE of the loop's tie with an equation, and the loop's step a lemma
    of each kind of token (`parse_mean.shard`). Not the tie stated of `parse` itself with the walk
    opening it: the hypothesis of the tokens after does not unify with a `match` on what a closing
    function answered.
  - Where the source tests what the code holds in a word, the tie is of a function that matches,
    proven the source's (`pc_is`). An offset is written out where a helper function would stand
    inside an expression, which a walk does not read; and `push_blank` is two functions of code,
    since a hint's splits are made in every open case and one function's tie split 144 ways.
- A node of no bytes says nothing of its two words for them (`examples/flat/cst_at.shard` `cn_text`,
  `nd_text`); not every node's address asked to lie in the input, which no tree the parser builds
  meets — and which no run of the code against the meaning shows, since that compares values and not
  a description. Not the parser storing an address of the input for such a node: code shaped by a
  description. Not the bounds asked where the count is not 0: the printer's copy loop is tied on an
  empty string's address.
- **THE PROOFS A BUILD FINDS ARE KEPT AS TEXT BESIDE THE CLAIM AND RUN AGAIN BY EVERY BUILD; a file
  of them is written only by a run asked to fill it** (`LAW.md` §6, 62; `claim_build.shard`;
  `v3/compile/README.md`, "The proofs a build keeps"). The owner: "Keeping found proofs sounds like
  a good idea overall here, and was the intended shape for these kinds of things in shard." Not a
  search at every build: the session that writes an executable proves every law of the views it
  links, and a program would search again for proofs other builds had found.
  - THE FORM is the sidecar's own, `(proof-for NAME (req S D P E) (by (exact TERM)))`, found by the
    key of an `auto`. A build tries no entry under another key; a run asked to FILL runs the entry
    kept for the same statement under another key before it searches (`cb_rekey`), since a change of
    the key's form otherwise makes every kept proof stale at once. A fill answers a question WITH
    the text, so what is kept is what K accepted of it.
  - THE PLACE is beside the claim, `NAME_claim.kept.auto.shard`, and beside a view's implementation,
    `DIR/DIR.kept.auto.shard`; not the claim's sidecar path: the stock loader reads that, a kept
    proof cites the facts the build states of the meaning, which stand in no file, and a plain load
    of a claim would turn its theorems from pending into a read error.
  - WHO WRITES: nobody but a run asked to. The owner: "the auto emission should not be automagic,
    but something the build process and dev workflow has control over. Filling one or more auto
    files should be deliberate rather than an accident of a build." A run with no flag REPLAYS: it
    searches nothing, writes nothing and fails on a proof that is missing (`kept_missing`) or no
    longer runs (`kept_refused`); `--find` searches and keeps nothing; `--fill` replays what fits,
    finds the rest and writes the ONE file of the module it was given (`v3/compile/fill.sh`). A
    proof found whose text does not run is left pending (`found_not_kept`), not sent to K as a
    state: a fill that cannot keep must say so.
  - Not kept: the facts a build states of a meaning, which a fixed step proves in seconds and no
    file names.
  - Not THE TERM WRITTEN OUT AS DATA, smaller and replayed at K's own speed: a checked term is never
    stored (`META.md` §3), and the slowness that argued for it was the elaborator's to mend. The
    owner: "If it's just the tax from poorly optimized compilation of the build program, then I
    would not base core design decisions assuming that penalty." Not the walk's steps as a script:
    nothing records them. Not a link over a record of a module's own build: the executable's theorem
    would rest on a check made in another process (`LAW.md` §6, 40). Not a key that takes in what
    the proof cites: a lemma restated breaks the script and is told so.
  - A sweep that replays does not show that the walk still FINDS a claim's proofs;
    `V3_CLAIM_WAY=find v3/compile/test/claim_build.sh` does (Build and gates, "THE SWEEP ASKED TO
    FIND"). A change of a definition that every tie's statement reaches leaves every kept proof
    unread, and they are filled again at the cost of the search.
- **A PIECE AT ANY PLACE IS BROUGHT TO THE FRONT BY ONE LEMMA, and a proof that rearranges a
  description is a composition with nothing written out** (`LAW.md` §6, 59). `own_pick_at` is stated
  of the pieces of a LIST in a row before the one wanted (`stars xs R`), and a kit's row names that
  one lemma (`v3/compile/pieces.shard` `tw_pick_by`). Not a lemma for each place, two to twenty: a
  limit on a description's length, and proofs expanded from a pattern by a script. Not the walk
  composing the move from two lemmas a place (`star_swap` under `star_mono_r`): some four steps for
  each place passed.
  - For a proof by hand the library's lemmas take their descriptions as IMPLICIT binders, a lemma
    that takes a function has a form with the FACT FIRST (`own_map`, `own_as`) — a script's blocks
    run in order, and a function's block before the fact's leaves the description unknown
    (`witness_open`) —, and the lemmas of a grouping are stated of a range's description as well as
    under it (`own_flat3`).
  - Three facts of the elaborator such a proof meets: a term whose implicit argument only the GOAL
    fixes is given by `apply`, not `exact`; a `rw` inside a block of an `apply` that still holds an
    unknown is refused (`rw_motive`: `OPEN.md` §1), so the rewritten fact is stated by a `have`
    first; a call that writes every argument of such a lemma is marked `@`.
  - Not a record of several words held as ONE PIECE through its stores: a store finds a word's piece
    by its address as written, and the record stands at another. It would buy a walk's cost and not
    what can be proven.
  - Not a build that proves a claim's lemma about pieces which is no tie: the lemmas in question
    unfold a definition and take hidden words apart, a prover of its own, and by hand each is six to
    sixteen lines.
- **A program's memory is sized from its input and every allotment is checked** (`LAW.md` §6, 57:
  the owner's choice among three; `flat`). Not one request sized by a bound proven by hand: the
  program never fails for memory, and the bound is a proof by hand for each program. Not memory that
  grows as it fills: the same theorem, each tie restated to let the mapped ranges change.
  - A push tests the mark and ends the process with 75 where a store's eight bytes do not fit; its
    room is read off the test (`lib/heap_f.shard` `room8_tested`), and a builder so made is tied by
    `made`, `built` without the count, so no tie of the printer has a hypothesis of room.
  - The printer's ties are within a DEPTH (`LAW.md` §6, 38: a proven bound), and the bound is made
    true where the tree is BUILT: the parser's code opens a frame only under a limit of a thousand.
    Not a test at each nesting call, which ruling 38 turned down; and the entry does not know a
    tree's depth before it is parsed. Not a count kept beside the loop: a node pushed through quotes
    closes their frames inside a callee. One status, 75, stands for no room for a block, no room for
    a byte and too deep.
- A file's form for a program that may end early takes a depth, and the form of no depth is its
  depth 0 (`x86/file_or.shard` `file_ends_deep_or`, `file_ends_as_or`; `flat` states the first); not
  a fourth form with a proof of its own, 280 lines said twice.
- **Code is run against its meaning by an engine before its ties are proven**
  (`v3/compile/test/flat_code.shard`): the intermediate machine's run is a function, so an ordinary
  program runs a module's code on a memory it lays out and compares what is left with what the
  meaning gives. A wrong store is otherwise found only by a tie left open, minutes into a build,
  with a goal to read. It is no proof, and nothing rests on it (`LAW.md` §6, 40); the memory is a
  list of stores, so it is run on small sources.
- **THE FLAT PRINTER IS TIED OVER A TREE THAT STANDS, its layout by hand for this one type**
  (`examples/flat/cst_at.shard`): a node five words, a list linked through its nodes. Not a layout
  by description for nested types, proven once for every type (`lib/shape.shard`'s way): it waits
  for a second such tree. Not the walk's own induction on a nested type: the induction is on the
  depth.
  - ONE definition of "a list stands", by a measure, with the node's case inside it, since a `def`
    cannot call a `def` that calls it back; the kinds' differences are three functions of a node, so
    that a block's, a load's and a keep's lemmas are stated once.
  - A lemma FOR EACH KIND stands beside the general one, whose bytes are a variable with an equation
    as a premise: the unifier does not find the node of `(cn_bytes ?n)` from its bytes.
  - What a later tree will meet: a keep stated with `same_outside` wants the lemma from `changed_in`
    among the keeps, and one over the allotting library's `grown` wants nothing; a keep is not tried
    on a premise, so a word loaded before an allotment and used after wants a lemma of its own
    (`nds_next_g`); `tie_rules_fail` has no place for a library's rule of a call that may nest, and
    a kit puts a pair of that key in front of the table.
- **FUNCTIONS THAT CALL EACH OTHER ARE TIED BY AN INDUCTION ON A BOUND, the one's tie from the
  other's as a hypothesis** (`examples/duo`). Each is tied WITHIN A DEPTH D for every value no
  deeper than D; the one called at no cost of depth is tied from the other's tie as a hypothesis of
  its theorem; the other by induction on D, its call that may nest closed by the first theorem at
  the depth below. It is the least that ties a cycle: no new form of a claim, and no theorem a build
  makes that an author did not state.
  - The case that cannot be — depth 0, a value with a part — is closed by a kit's lemma of `False`
    (`walk.shard` `tw_cannot_be`; `num.shard`, `below_succ` among them); a kit with none is asked
    nothing.
  - Its reach: ONE function that every cycle of the group passes through. A group with none wants
    its ties proven by one induction together, a build that proves several of a claim's theorems at
    once: not built, not designed (`OPEN.md` §3).
- No module of the tree publishes a low form, and the only hand-written code met through the seam's
  statement is the system call's; not modules kept in a form older than the statement of `LAW.md`
  §6, 50, files that no test loads. Whoever builds hand-written code at a seam meets a choice: the
  model's contracts of such code (`v3/models/x86/buffers*.shard`) ask that its buffers lie in the
  ranges a process was started with, and the seam lets a caller hand it one in memory the kernel
  granted — so the contract is restated, or the answers are taken at the starting ranges alone,
  which is not the form the pass's theorem asks of a callee. `x86/seam_laws.shard` `realizes_sub` is
  the law by which a contract of another form meets the statement, and has no use today.

## Proofs and automation

- ★ A proof block is a certificate: a step is a function of its node and the goal, replay searches
  nothing; not tactics that read an ambient lemma set — an entry carries its rules.
- ★ `auto` delegates: the build replays the block in the machine-owned sidecar `FILE.auto.shard`
  and only `prove` searches; not search at build — a missing or stale entry is `PENDING`.
- A sidecar entry is keyed `(req S D P E)`: statement, cited declarations' identities, policy,
  environment; not the statement's hash alone — a cited body can change under its name.
- ★ THE KEY'S POLICY PART IS THE AXIOMS A FILE TRUSTS, AND NO PARAMETER A FILE CAN SEE
  (`loader.shard` `req_ctx`; `LANGUAGE.md`, the key's table; pin `auto_param_seen`). Not the names
  of every parameter in sight — each function and requirement of every view in the closure, each
  descent obligation above the theorem: one more `sig` in a view then staled every stored proof of
  every file that could see it, statements unchanged, and an entry's key turned on where in its
  file the theorem stood. The names add nothing a check rests on: a parameter the statement cites
  is in the key by its name and its identity, K checks the replayed term whatever the key says, and
  the assumption policy is asked at every acceptance (rule 20). What is given up: where a parameter
  only the PROOF cites goes or is restated, the entry is not stale but replayed and refused. Not
  the parameters the statement reaches: that says twice what the statement and its deps say. Not
  those the proof cites: the key is of the question, made before any proof is read. The owner:
  "Agreed, start with the stored-prood key mend and missing text functions." (A checkpoint.)
- A tool asked to write proofs RUNS THE ENTRY IT HOLDS FIRST: `prove` replays the block the sidecar
  has under the proof's name whatever its key (the view's `proving_held`) and keeps it under the
  present key where it closes the goal; it searches only where there is no entry or the entry no
  longer runs. Not a search for each stale entry: what is found would turn on the engine of the
  day, where the stored block is a certificate that needs only K's word again (rule 14). Not a tool
  that rewrites the keys in the files: a generated file is written by the run that checked what it
  holds. A build tries no stale entry: it reports it.
- ★ A new tactic is an ordinary `fn` over text (the goal in as one form, steps out), named by
  `(auto (tactic M.FN))` and replayed before acceptance; not a metaprogram over `Expr`.
- Where the unifier solves `?m x… := v` by abstracting the locals x… from v, every metavariable
  still open in v that could yet be given those locals is raised over them first: a new one, closed
  over them, applied to them in the old one's place (`unify.shard` `raised`; Lean's
  `elimMVarDeps`). Not left as it was: the value then keeps the locals of one opening of a goal once
  the open one is settled, and a sibling goal, which opens the same binders under locals of its
  own, is refused for it (pin `by_witness_scope`). Not refused, as a binder that closes refuses
  what was left open under it (`mc_drop_fvars`): there the local is gone, here it is in scope
  still. A step that closes what it leaves open over its context (`tactic.shard` `witness_close`)
  leaves a witness that is open already as it is.
- The metavariables still open are listed apart in the unifier's state, newest first, and the two
  passes that ask every unassigned one something walk that list (`mc_drop_fvars` at each
  `el_close`, `el_solve_instances` at each `el_finish`), dropping first what was assigned since
  (`mc_settle_open`). Not a walk over every metavariable the state ever made (`mc_ids`): reading a
  term then costs the square of its unknowns — a proof written out as text replayed in 20 s where K
  accepts it in 0.2. Not a walk that stops at the first metavariable older than the scope a binder
  closes: the ids are of two counters, and an outer binder would still meet every unknown made
  under it. Not the test made where a telescope is read: the same locals are closed more than once
  and stay in use between, so whether one is out of scope turns on which metavariable asks and
  when it was made. `mc_ids` stays for the one reader that wants every goal made
  (`source.shard` `src_goals`).
- `apply` of a lemma whose conclusion has no fixed head — a variable the lemma binds, an unknown:
  `False.elim` — tries each count of binders from the one the two arities give up to all of them,
  and takes the first at which the conclusion unifies with the target (`tactic.shard`
  `apply_opened`; Lean's `apply` tries the same range); not that one count alone, at which
  `False -> ?C` is refused against a `forall` (pin `apply_open_conclusion`). A lemma of a fixed
  head is tried at the one count, so what is refused there costs no second try.
- A numeral that stands against `Nat.succ x` in the unifier is the successor of the numeral before
  it — `Nat.succ ?n` against 1000 gives ?n its 999, as Lean's unifier does (`unify.shard`
  `lit_as_succ`); not refused, which made a hypothesis at a numeral bound unusable for a lemma
  stated at `(Nat.succ n)` (pin `unify_succ_numeral`). K checks the term the step builds.
- Whether a premise an `apply` or a `rw` leaves open is a proposition — a goal — or a value to be
  found is K's answer where K can type the premise's type; where it cannot, because the type holds
  a metavariable K would have to look into, the sort is the conclusion's under the binders, by the
  unifier's light walk (`tactic.shard` `premise_is_prop`). Not K's answer alone with "cannot say"
  read as "a value": the premise is then closed as a witness and no goal opened for it (pin
  `by_premise_unknown`).
- A goal that is opened has its hypotheses in scope and no other name (`tactic.shard` `tac_open`,
  over `scope.shard` `cx_unbound`); not also what every earlier opening bound. A goal is closed over
  its context, so nothing in it can mention those locals; kept, they are copied into the telescope
  of every metavariable made afterwards, and a proof pays by its steps times its hypotheses.
- A solved unknown that stands applied to arguments is replaced by its value applied where the
  value is a function (`unify.shard` `inst_beta`; Lean's `instantiateMVars`); not by the value in
  the head's place with the application left around it. A goal's unknown is held as a function of
  the goal's locals, so every place it was used would read `((fun ctx => v) ctx)`, the types of the
  whole context written out: in the goals a prover is handed, in the text of refusals, in the terms
  K checks. An unknown solved to an unknown is followed to its value (`mc_solved`).
- A search for programs and data is a tool beside the build (`find`, `v3/search/`), as `prove` is
  for proofs, with a machine of its own that reads `ev.shard`'s linked program and stops where a run
  reads something undecided; not unknowns carried by `ev` itself — the canonical evaluator stays the
  one that decides what a program does, and every answer is replayed under it before it is given.
  The owner: "I think this should be good to push and implement". (A checkpoint.)
- The search is a library (`v3/meta/finder.shard`: a problem asked of a loaded program, the answer a
  value) and `find` the command over it, which prints by the one writer of text. What is found is a
  value: for code a source tree, for a goal's unknown the value itself (`Val`) with its type; not
  text, which every caller would parse again. With `--write` what was found for the holes of
  functions' bodies goes to their files' sidecars (`LAW.md` §6, 30). Not written: a function named
  by `--hole` — it has no blank in a source file to stand in; its definition is printed for its
  author to place.
- A goal of the search may call functions its ASKER answers (told functions: `finder.shard`
  `ask_telling`, `find_told`; `narrow.shard` `SAsk`), for a judge the asker holds compiled where the
  goal is the outline of what is judged; not the search calling a function it is handed: the caller
  drives (`META.md` §3, rule 3), the search answers with the call and itself in hand and goes on
  when told. The search keeps no table of answers: a round asks again, and the asker keeps what it
  answered. The replay under `ev` is answered from what the run was told, so `found` there claims
  `ev`'s yes given the asker's answers, and what those stand for is the asker's to have checked:
  `findproof` hands its proof to K. In the view it is calls over two opaque values
  (`search_ground`, a program linked once; `search_start`, `search_given`, `search_asks`,
  `search_told`, `search_found`, `search_lines`; `META.md` §4.6); not `META.md`'s sketch of
  `search` over `Ask` and `FindRes` — the answer with code, which nothing outside the toolchain
  asks for.
- ★ THE JUDGE OF A SEARCH FOR A PROOF IS TO BE SUBJECT CODE THE SEARCH'S MACHINE RUNS; not a judge
  compiled into the program that asks, outside the machine, which the search cannot see into and
  asks by numbers (`LAW.md` §6, 65). The compiled judge (`v3/compile/judge.shard`) is what every
  search for a proof in a build runs today, and stays, as `prove`'s ladder does, until a checker
  run by the search passes a stated test: small proofs and `auto` first, the compile step last. It
  was chosen because the machine runs a judge two to three hundred times slower than the compiled
  one (`v3/search/README.md`) and no value of the toolchain's stands in it; that speed is a cost to
  be paid down and no reason. The owner: "The compiled judge sounds like it was a mistake. Having
  the process that runs the whole task be compiled sounds like something I would have approved --
  so I may have misunderstood the proposal. That evaluation being originally slow is part of the
  general shard execution tax we pay everywhere right now, and is something that we can expect to
  get better." … "The program that runs the search process should be compiled, but obviously the
  code it evaluates at runtime is interpreted in some form by that process. I don't think I ever
  described the subject code that we explore in a white-box manner as compiled." The form is proof
  actions written in shard for the search, which the engine explores white-box, the real elaborator
  and checker replaying what it finds: "A is the intent I have been trying to push for the whole
  time. Go ahead with the proposal." Not the toolchain's own elaborator loaded as subject code: the
  machine makes no host call, and a proof state the compiled toolchain made cannot be handed into it.
- The walk asks the search for one round, depth first, over an outline that takes a way or skips to
  the next: the first way that goes through is the one taken. Not the smallest path first, the
  search's default: it applies every way of every state on the way to a path, and left open a tie
  with many premises each closed by more than one fact. So a search has a FIRST size bound beside
  its last (`Ask.first`, `--first`, the view's `search_start`). (A checkpoint.)
- A walk's search leaves out four kinds of work. Each is of what cannot help, and none changes what
  is found but the third, whose limit is said there. (The first two on the owner's "Commit the
  measurement edits, and continue with option A from walk.shard", the last two on "Good, let's
  proceed with steps 1 and 2": checkpoints.)
  - Where no level is left for a premise, a lemma that must leave one is not applied
    (`v3/compile/keys.shard`, "a premise no application settles"): one with a binder written out
    whose type is a proposition and which nothing after it names. Read once a lemma where a walk's
    kit is keyed; not of a hypothesis, whose type would be read at every goal.
  - A goal with no unknown in its target or in a hypothesis's type is closed alone (`judge.shard`,
    "a goal that stands alone"): the goals after it go on from its first proof, and where it fails
    it is kept with its depth and not searched again in that search at that depth or a lesser one.
    Not a goal that holds an unknown: whether it closes turns on what the goals around it take the
    unknown for. Not kept from one search to the next, which has another hypothesis.
  - No fact is tried on an equation of two different numerals (`judge.shard`, "a goal computation
    refutes"): a goal with no local and no unknown whose sides compute to different numbers. `rfl`
    is tried. Not exact: where a goal's hypotheses contradict each other it has a proof by them.
  - A lemma with a premise only a fact closes is not applied where no hypothesis of the goal and no
    lemma of the kit has that premise's key (`keys.shard`, "a premise no fact closes"). The key is
    read as the premise's goal will have it, not off the lemma's statement: the toolchain states a
    goal in its one spelling (`v3/meta/spelling.shard`: `Ne a b` is `Not (= a b)`), and a key read
    off the statement loses proofs. Asked of a lemma's own premises alone, not of whether the
    lemmas that conclude a premise have premises that close: which of those an application opens is
    known at the goal and not at the lemma.
  - Not built, since each changes what is tried: a lemma or a hypothesis refused as it is written,
    before the unifier runs — it would refuse one that fits only after a definition is unfolded
    (`OPEN.md` §1) —; a test of a meaning that failed in a branch not tried again in the branches
    under it — a hypothesis added there could settle it.
- A walk has ONE DOOR for every goal it does not walk (`walk.shard`, "the one door"): the premises
  of a rule, of what settles a meaning's test, the file's facts and the cases of a fact of the
  meaning go to `tw_solve` and so to the search; what is tried on a goal (`tw_refuted`,
  `tw_fit_hyps`, `tw_fit_kit`) is read by the judge's ways and by what settles a test from the same
  functions. What settles a test is the walk's choice, the first whose premises close, its premises
  through the door with one count of steps for all of them (`tw_solve_on`). (A checkpoint.)
- A fact said as pieces is WAYS A SEARCH TAKES (`v3/compile/pieces.shard` `tw_piece_ways`,
  `tw_way_step`, `tw_way_left`): the fact READ where a hypothesis describes the same range of the
  same memory; a piece MADE by a lemma of the kit where the goal wants one piece and any rest; else
  the goal CUT at the first piece it wants that no fact has. Not functions of a loop's own, which a
  judge does not have as ways: a build on the search left programs on such a library open. Not the
  reader handed to the walk BY THE LIBRARY, as a function of its own — what the owner's default asks
  of such a mechanism (`LAW.md` §6, 47: "should not be built as an assumption in the compiler when
  it can be reworked to be one of many libraries that do the same") —: tried, and not possible as
  the toolchain stands. A function passed down makes a template of every function it passes through,
  and the load that checks a build program's types refuses a template that calls itself with no
  measure, and templates that call each other with one (`LANGUAGE.md`, "Functions as arguments:
  templates"). Nor can the walk hand the goal back to its caller below a rule's premise: it is a
  recursion, not a value held at a call. So the library's are the names, a row of a kit, and the
  procedure is the walk's. What would lift it is the toolchain's: a template that is a program alone
  under the load that checks types, or a view whose implementation the linking program chooses. The
  owner: "Agreed with the recommendation -- let's proceed with that." (A checkpoint.)
- A goal that stands alone is ONE WAY OF A STATE under the search (`judge.shard` `tw_j_alone`,
  `tw_judge_at`, `tw_hunt_from`): that way's step is a search of the goal's own, the same outline
  asked of a judge whose one state is that goal, on the count of steps and the failed goals of the
  judge that asked, run to its end before the search that asked is answered. So the search has no
  way back into such a goal; without it the search did a sixth more work on the lexer's build. Not a
  fourth function the outline asks, nor a mark in a path: that a goal is closed alone is what a
  judge's step does. Not a loop of the walk's own called from the judge. The owner: "agreed on all
  three -- proceed". (A checkpoint.)
- THE WALK'S SIDE GOALS ARE THE SEARCH'S, AND THE WALK HAS NO SOLVER OF ITS OWN (`walk.shard`, "the
  one door"; `claim_build.shard` `cb_start`, `lib_build.shard`): every session a build of the
  compile step starts holds the outline's program, and a walk's context HOLDS its search (`TwCx`;
  `tie_cx` takes it), so there is no walk without one. Not a loop of the walk's own beside the
  search: two copies of one control are kept in step by hand for nothing. Where a search cannot
  start, a question is left, `question N: LEFT OPEN — no search: WHY`, and the build fails; nothing
  stands in for the search. A word that begins `--` and is no switch is refused with the usage,
  before anything is built. The owner: "yes commit, and go with your recommendation for step 4". (A
  checkpoint.)
- THE WALK'S PROVER IS THREE FILES OF ITS OWN INSIDE THE COMPILE SYSTEM, each importing the one
  before: `v3/compile/keys.shard` (a fact's key, a kit's lemmas keyed, what is tried on a goal),
  `pieces.shard` (what a search does with a fact said as pieces) and `judge.shard` (the ways, and
  the judge the toolchain's search asks); `walk.shard` is the walk over them, with the rules'
  tables. So who works on the search and who works on the rules edit different files. Not a library
  under `v3/search/`: three of the prover's ways know the compile step — the words of an
  intermediate-language expression read off the environment (`judge.shard` `tw_words`), a machine
  word's range handed to arithmetic (`tw_sums`), a memory's stores matched as written (`keys.shard`
  `tw_may`) —, and the first is taken at every level of a search, so it is no step a walk could take
  before the door. A library is handed no procedure by its caller (above), and the one client that
  would use a prover without them is `findproof`, a test of the search. Not `prove.shard` for the
  third: `v3/tools/prove.shard` is the toolchain's. The owner: "Go ahead with the commit. Option 1
  looks reasonable for the next piece -- let's continue." (A checkpoint.)
- A SEARCH FOR A PROOF IS HELD BY ITS COUNTS, AND A BUILD'S COST IS MEASURED ON A BUILD
  (`v3/search/test/findproof.sh`, `cost.sh`). Each theorem `findproof` runs over is a line of
  `expected_proofs.txt`: K's verdict, the search's, and the judge's counts, which move with what a
  search tries and with its order, and with nothing else. Not the seconds or the function entries of
  that run, which move with every change of the toolchain. Not a theorem of middle COST in the set:
  a kit's size does not show on a small statement, so the cost of a change is read on real builds,
  by `cost.sh`, each question's seconds and the whole beside an earlier run's. Not the judge's
  counts printed by a build: a tally would be threaded through every function of the walk between
  its door and a question's end. The owner: "Let's proceed with the original "What I would do next"
  scope and order you outlined". (A checkpoint.)
- LEMMAS OF SOME TIES ALONE: A MODULE'S KIT IS THE SCOPE, AND NO ROWS IN A BUILD PROGRAM. A lemma in
  a kit's list is tried on every goal of every tie its key fits. What keeps a lemma from a tie it
  does not serve is the module — code whose proofs are costly stands behind a view with a build and
  a kit of its own (`v3/compile/examples/lex/lexer`, `examples/flat/parser`; `LAW.md` §6, 63). Not
  rows in a build program by which a list of lemmas serves named ties: they took a fifth to a
  quarter off the lexer's build, but with the lexer's loop a module no build program has a use for
  one (no design without a consumer, `LAW.md` §5). Within one claim every tie tries the whole kit
  still (`OPEN.md` §1). Where a claim of many ties under one kit asks for them again, these reasons
  stand: the rows in the build program and not a hint on the tie, so that a claim is read without
  its build program; not a tie that lists its lemmas by name, twenty to forty names a tie; a row
  that names no theorem asked refused before the file's first question. The owner had assented to
  the rows, "Let's do 1 first"; that they are gone is the builder's, and cheap to reopen.
- A MEANING'S TEST NO FACT SETTLES IS GIVEN TO ARITHMETIC, AND WHAT SETTLES A TEST STAYS THE WALK'S
  CHOICE (`walk.shard`, "a test the code did not make": `tw_settle_one`, `tw_summed`). In a branch
  of a test of the code, a test of the meaning is settled by a hypothesis or by a lemma that reads a
  comparison back; where neither the test nor its denial is settled so, each is given to linear
  arithmetic over the goal's hypotheses, the test first: one certificate sought, outside a search
  and its count of steps. Not on the denial alone and only once the branch has learned an equation:
  that leaves a meaning that tests what the tie's hypotheses decide and no instruction compares — a
  bound, a count not yet spent — with its `if` standing and its tie open. NOT THE TEST HANDED TO THE
  SEARCH AS A GOAL, which was tried: with arithmetic a way inside the search's count of steps it
  lost the lexer's loop, and with arithmetic outside it cost twice the lexer's work (Measured). A
  test of a meaning must mostly FAIL, and fast, and a search tries every lemma of its list whose
  head fits: an equation of a local and a numeral has no head but `=` (`OPEN.md` §1). So the lemmas
  that read a comparison back stay a list of the test's own, tried by the walk, until a search no
  longer pays for every lemma a head lets it try. Not an equation PROVEN by arithmetic: `tw_sums`
  gives a comparison or a denial, and nothing asks for more. The owner: "Agreed, let's take those in
  that order." (A checkpoint.)
- WHAT A SEARCH FINDS AGAIN OF WRITTEN PROOFS IS MEASURED, AND THE TWO FINDERS OF PROOFS STAY TWO
  (`v3/search/findproof.shard`, `--measure`; `v3/search/test/refound.sh`), until a checker the
  search runs beats each (`LAW.md` §6, 65). The measure asks each written theorem's statement of the
  search with the theorems of the same file before it as its lemmas, the latest first (the view's
  `session_stating`); the written proof stands. Not the lemmas a written proof cites: the view shows
  a question's goal and hints and no script. Not every theorem in scope: a search pays for each
  lemma a head lets it try. A chaining search finds one in sixteen of the compile system's written
  lemmas again, `prove`'s engine about as few, and the two mostly different ones. So the engine's
  rungs as ways of the judge, or lemma chaining as a rung of the engine, is not built: a library's
  lemmas left to `auto` are a tenth reached by both together, and a way added to a search is tried
  on every goal its head fits (`OPEN.md` §3).
- A PROOF IS LOOKED FOR BY A CHECKER WRITTEN IN SHARD THAT THE SEARCH RUNS — a trial beside the judge
  (`v3/search/proof/`, `v3/search/checker.shard`, `findproof --checker`; `LAW.md` §6, 65; the
  owner: "Agreed with both decisions, let's begin."; every choice here is the builder's: a
  checkpoint):
  - THE UNKNOWN IS A TREE, at a goal a pick among the ways the checker lists for it over the proofs
    of what the way leaves; not the outline's path, a list, in which every later pick stands after
    every earlier one and nothing shows the machine which parts of a proof have nothing to do with
    each other. A pick is taken or skipped, not a fact named by its number: a number is tried at
    every fact, a pick only at those the checker found to fit.
  - The proofs under a way are Init's list, whose empty constructor the machine tries first; not a
    list of the checker's own with the cell first: the part of an answer nothing read is closed by a
    type's first constructor, and an answer would carry trees nobody asked for.
  - WHAT A PICK WAS IS SAID BY THE CHECKER (`check.shard` `resolved`); not worked out again by the
    asking program, which would hold the list of a goal's ways a second time, compiled.
  - THE PROOF IS RUN AGAIN by the steps the judge takes, so that a proof is the judge's term for
    term where both find one, and a difference is the checker's to explain.
  - A constant is its name, whatever its universes: the checker may then accept a match the
    toolchain refuses, which the replay shows. A lemma's statement is made a goal and opened before
    it is read, since a goal is in the toolchain's one spelling and a lemma in its author's.
  - THE PROBLEM IS GIVEN AS A VALUE (the view's `search_given`, each value held to its parameter's
    type before anything runs); not a module made in memory for each question, which would link the
    checker's program again each time.
  - THE CHECKER'S FILES ARE PLAIN FILES and no module behind a view: the machine runs their code,
    and nothing is proven against them (`LAW.md` §6, 64, is of the library). Its functions that recur
    through a table are programs with no definition, so nothing can be stated of the checker until
    they have measures; nobody asks.
  - NOT IN A CHECKER, and not to be: a goal that failed kept from one branch to the next, and a goal
    that shares no unknown with the others proven once — each needs what subject code cannot keep,
    and is the machine's (`OPEN.md` §3).
- A CHECKER'S PREMISE MAY BE QUANTIFIED, AND A GOAL CARRIES ITS OWN HYPOTHESES (`proof/term.shard`,
  `fact.shard`, `check.shard`; the owner: "Let's proceed with 2a", for this entry and the two after
  it: checkpoints, and the choices the builder's). A binder is a term, "for every x of this domain,
  the body"; not a quantified part as a token, which leaves out every lemma with such a premise. An
  application is of one argument; not a head over the list of its arguments: a description applied
  to a memory, `(A d mh)`, matches `(star B C d mh)` part for part where a list would have to be cut.
  A statement is handed over, and what a fact of it is — which leading binder is a variable, which a
  premise, what it concludes — is the checker's (`fact.shard` `fact_of`, `opened`); not facts made by
  the asking program: a hypothesis a goal introduces is made a fact by subject code, and the rule
  would stand twice, once compiled. A goal is made ready as the judge makes one (`ready`). A local a
  goal introduces is one no other goal has, while a hypothesis is said by its place; not the place
  for both: a variable settled in one premise with its local would match another premise's. Whether
  a binder's domain is a proposition is asked of the toolchain by the asking program and said on the
  binder.
- A CHECKER RUNS A FUNCTION BY ITS OWN EQUATIONS, HANDED OVER AS DATA (`proof/run.shard`;
  `checker.shard`, "the functions' equations"). The toolchain's `apply` and `rfl` let K evaluate two
  terms that do not fit as written; a checker that is subject code has no K. So each is rewritten at
  its head by a rule, one defining equation of a function, until none fits, and they are matched
  again, in the one matcher every action uses. Not an action of its own that a search picks: the
  toolchain's steps compute inside the step, and a proof would hold picks the proof run again has no
  step for. Not the two sides brought to a normal form first: a term is run only as far as its head,
  an argument only where a rule's pattern asks. A rule never settles a variable of the search:
  rewriting, not a choice of case. The rules are the equations the session holds, AND ONLY THOSE K
  CLOSES BY `rfl`: an equation of a function defined by a measure is a theorem K does not compute
  through, and a rule of it would have the checker accept what the step run again refuses. Not the
  kernel's own evaluation written again as subject code: that is K a second time, where the owner's
  choice was proof actions written for the search. What has no equation is not run, and the checker
  finds less than the judge there: a `def`, Lean's library's functions, arithmetic on numerals. Not
  a `def` run by its unfolding, stated as its one rule: tried, it lost more of the written theorems
  than it found and took two and a half times the work, a failed comparison unfolding definition
  under definition; what a `def` wants is K's own way, a definition at a time (`OPEN.md` §3).
- A CHECKER'S ARITHMETIC SAYS WHAT THE TOOLCHAIN'S STEP WILL ANSWER, BY THE STEP'S OWN READING
  WRITTEN AGAIN (`proof/sum.shard`; `checker.shard`, "what arithmetic is handed"). The proof run
  again runs the toolchain's `arith`, which finds its own certificate, so the checker builds no
  proof: it PREDICTS the step, on every goal a search meets — a yes where the step refuses is a
  proof refused, a no where it closes sends the search on to another proof than the judge's. So the
  file follows `v3/meta/arith.shard` part for part, over plain terms. Not one source for both, a
  departure from what was put to the owner: the elimination stands inside the sealed `v3/meta`,
  which a plain file cannot import, and most of what must agree is the READING, which is written
  over the toolchain's terms and builds a proof at each node. The second copy is held to the first
  by the gate. Not a weaker reading that is merely sound: it would refuse where the step closes. The
  constants arithmetic reads have fixed numbers, first in every problem's table; not a record every
  function would take apart. A function with a bound is data, the function's constant and the lemma
  that states the bound; that a machine word's number is one is said by the program that asks
  (`findproof.shard` `word_bounds`).
- ★ `simp_only` rewrites by the lemmas listed (256 rewrites) and `reduce` runs functions by their
  equations (2,000 rewrites, 64 unfoldings); not one `simp` over a database.
- `(reduce (using FACT…))` takes its facts in order and finds none itself; it holds the functions
  the facts speak of until their arguments are rewritten; an unused fact is refused.
- ★ `rw` matches its left side by structure, never up to K's conversion; `(occ K EXPECT)` guards
  which occurrence — a moved source fails at the step, not later.
- A rewrite's motive goes through K's checking inference; not infer-only — under a dependency
  (`Fin.mk v h`) the motive is ill-typed and K refuses the whole proof, naming no step.
- ★ `arith` is a Farkas certificate through `Lean.Omega`'s lemmas, K's conversion doing the sums;
  not reflection and not `omega`: no case split, and `≠` no row (`LANGUAGE.md`, "`arith`").
- `reduce` lets K's whnf fire on closed subterms only and waits at an open discriminant; not
  everywhere — K turns `a + 8` into eight successors; a forced tag test ran ten minutes, 69 GB.
- `reduce` opens a `let` by hand where K's whnf ran past it, the body at the value in one step; not
  the `let` left standing — over a case analysis K's whnf goes on into a stuck eliminator that reads
  as no progress, and a function whose body opens with a `let` could be unfolded and taken no
  further (pin `reduce_let`). The owner: "Keep the reduce change".
- `reduce` leaves the calls of the functions a step names as written, `(reduce (keep NAME…))`, as if
  each were a variable: no equation of the function at such a call, no step of K's on a closed term
  it stands in; its arguments reduced, a rule of `using` rewriting it. Not a variable written in the
  theorem for the argument the equation would match on (the statement then carries what only the
  proof wants, and every caller passes an `Eq.refl`); not the call unfolded and folded again by its
  equation reversed (that holds where one equation fired once). The owner: "build the folded-call
  option". Named per step and by function, not a form of its own over a block of steps: "The
  per-step shape can stay for now". A name no call of which the run met is refused
  (`reduce_keep_unused`), as a rule that rewrote nothing is.
- ★ A closed example at program size is a test on the binary; not a theorem by `rfl` — K's
  evaluation through a measured definition ends near depth 40 to 200 (see Measured).
- A long run is split into lemmas; not one theorem — K's budget (10^8 ticks) is per declaration.
- ★ The library owns the definitions the system runs and the facts about them, a port of Lean's
  where Lean's shape serves, with attribution and Lean's word for the name, proven equal to Lean's
  in files no program loads (`v3/std/tie/`; `LAW.md` §6, 58). Text and bytes stand so today; the
  list is built so, and the text's and the byte array's views are stated over it
  (`v3/std/list`); and until its turn
  comes an area cites Init's statements by Init's names, with
  `v3/std` adding what Init lacks. Not Init as the library, a native copy of its list and arithmetic
  lemmas refused, which stood until the library was to own what runs: Init cannot be changed, given
  module surfaces or run as programs, and every load must read it. The owner: "We could then grow
  our own stdlib to take over the load of all definitions that we currently pull from Init directly,
  and establish stdlib's correctness by requirements and theorems against Init."
- An application's written arguments are read in three passes — the bare names of locals and the
  values already elaborated, then the result type against the expected type and the compound
  arguments, numerals last — and an argument whose parameter's type names a parameter that was
  written out waits for the pass that reads that one (`elab.shard` `slots_order`); not the passes
  alone, under which a hypothesis about `c` settled a parameter written as `(bump c)` to `c`, and
  the next argument was refused against the wrong instance (pin `arg_written_first`). Not every
  written argument left to right, as Lean reads them: a local read first lets the expected type meet
  an eliminator's `?motive t` as a pattern, and a numeral read last takes the type the other
  arguments fix. A numeral whose own parameter's type is still open is not waited for: read first it
  would be a `Nat`. The owner: "Let's fix the order".
- The expected type, held against an application's result type before the written arguments not yet
  read, settles the binders the elaborator fills and never a parameter that was written out: such an
  argument's placeholder is replaced in the result type by a metavariable of its own, unified with
  the argument when that is read, best effort (`elab.shard` `expected_first`, `elab_slot`); not
  every metavariable of the result type. First-order unification goes through a function as if it
  were one-to-one: a lemma that states its parameter under `Prod.fst` and is given `(bump p)`, at a
  goal about `(Prod.fst p)`, had the parameter settled to `p` and the `(bump p)` that was written
  refused (`argument_mismatch`; pin `arg_written_kept`). Not Lean's rule, no propagation where the
  result type names a written argument not yet read (`propagateExpectedType`): here the expected
  type is what tells a constructor from Init's class of its name under `(Eq.refl (Add …))` (pins
  `ctor_expected`, `match_def`). Not the metavariable without its unification with the argument: an
  outer unknown is then left over a metavariable nothing solves (`json.shard` `parse_hex4_le`,
  `unify_stuck`). Not the fact stated by a `have` and used by name: the next proof of the shape meets
  the refusal again. The owner: "Go ahead and build the candidate".

## The checker K and the Init import

- K implements the pinned Lean kernel rule for rule (structure eta, nested inductives, literals,
  lazy delta, `eagerReduce`); not a smaller theory — the gate is all of `Init`, verdict for verdict.
- Two terms are compared (`expr.shard` `expr_eq`) as trees for up to 8,192 nodes, and past that again
  from the start with a table of the pairs of identified nodes already found equal; not the tree
  walk alone — a term is a graph, and two unfoldings of one definition are two graphs of one
  structure under other ids, whose tree is the number of paths: a function of 32 lets, each value
  used twice, cost 46 billion instructions to define (the pinned kernel has pointer equality and its
  `m_eq_visited` there). Not the table on every comparison — 3.7% of an ordinary load against 1.1%
  with the budget before it. Not one id for one structure (a table of nodes in the checker's state):
  every function that builds a term would change. A pair is noted only after its structure was
  walked to the end, and found by both ids and the hash the two bear; the answer is the tree walk's
  on every input, and `expr_test` holds it, equal and unequal under equal hashes. The owner: "1: a,
  2: a. -- proceed". (A checkpoint.)
- ★ Where a structure's recursor meets a major premise that reduces to no constructor, K takes the
  structure apart as the projections of the major as it was written; not, as the pinned kernel does,
  as the projections of what reduction made of it (`k/tc.shard` `to_cnstr_when_structure`). The two
  terms are convertible and the same rule fires, so the rule is still Lean's and the Init replay
  holds the verdicts to Lean's; what is given up is the pin's order at this one line, and with it a
  term's cost being Lean's there. Lean's choice loses the call: a stuck call is replaced, on both
  sides of a comparison, by its unfolding. A function defined by a measure reads its parameters out
  of the tuple of its arguments (`define.shard` `pj_wf_go`), so the two sides of its unfolding
  equation spell them differently, and the comparison could go down a callee's recursion a level for
  each unit of its fuel, each level reducing an accessibility proof (Measured). Kept as written, two
  calls are compared by their arguments. Not the definer giving such a function the shape a group
  has, the arguments taken apart by their recursor: K would stay the pin, but every such function's
  obligations would be restated over the parameters by name, a group takes no evidence yet
  (`OPEN.md` §1), and it closes this source of two spellings and not the next. Not the budget handed
  down as a variable (above, "Definitions and recursion"). The owner: "Find and fix the blowup
  problem." — which of the three is the builder's: a checkpoint.
- ★ A theorem's body is delta-reducible in K; not opaque to unfolding — the pinned kernel's
  `has_value` is "definition or theorem", and Init checks under that rule. `opaque` never unfolds.
- ★ Native reduction (`Lean.reduceBool`), `unsafe`, `partial` and mutual definition blocks are
  refused as unsupported; not admitted under an extra axiom.
- Axiom closures are a least fixpoint with the memo outside the environment; not Lean's
  order-dependent `collectAxioms` memo — the oracle `v3/axioms.lean` computes the same relation.
- The walk of a block's members for an axiom closure (`k/axioms.shard` `block_reach`) is given the
  fuel it can use, a call for each member and for each name a member cites inside the block
  (`block_fuel`); not a fixed count a member, a guess a dense block passes, whose closure then lacks
  an axiom its own constructor cites (`LAW.md` rule 2). That the fuel is enough is an argument in
  the function's comment, not a theorem. Not a walk with no fuel, by a measure over the members not
  yet seen — a proof of a kind K's source carries nowhere —; not an answer of "unknown" where the
  fuel ends, as the closure's depth has (`ax_depth`), which nothing reaches on this fuel.
- ★ K's raw entry rebuilds every submitted node and believes no cached id, hash, range or flag; not
  the caller's annotations — two literals wearing one id make `0 = 1` a theorem.
- The rebuild makes each distinct structure once, by structural hash; not from the submitted ids
  (62% of nodes carry none, and the load is slower) and not modulo binder names.
- ★ One environment, one counter: K has no operation over two environments; not a checked transfer
  from a pre-checked Init — ids are unique per counter; a transfer admits `(p : Prop) → p`. A load
  that reads no Init is the direction (`LAW.md` §6, 58; `OPEN.md` §3), and this is one of the roads
  it has to choose among again; how is not designed.
- K's sources are held to linear use of the checker state by a gate (`load.shard --state`,
  `v3/kernel/test/state_test.sh`); the layers above reuse states by design and are safe only through
  the rebuild.
- K's view finds an entry at a key the caller holds (`env_find_at`) beside `env_find`, so that
  resolution hashes a citation's bytes once for all its candidates; not a hash the engines keep for
  each symbol — one more name every engine would know (`LAW.md` rule 26) — and not an index of what a
  file sees by a name's last component, the larger change while Init's names are fetched on demand.
  The bucket is searched by name: a key that is not the name's finds nothing. The owner: "commit and
  push with env_find_at as shown".
- ★ `Init` loads on demand: the export is indexed once and a module's cited closure read by range and
  checked; not the whole export per load, not a cached or serialized environment. The choice is of a
  load that reads Init, as every load does today; one that reads none is the direction, and has to
  choose among these roads again (the entry on one environment, above).
- A load that checks takes a theorem of Init BY ITS STATEMENT where the replay's record stands for
  the export (`init.ndjson.replayed`, written by `v3/t0_full.sh` when a full replay passed), and
  states the axioms of the theorem's own closure in its place (`initload.shard` `od_licence`,
  `od_taken`; `loader.shard` `init_fetch`, `stated_out`; the owner: "L2 -- proceed."). A proof of
  Init was otherwise checked again by every load that named it, half the load of a small file; Init
  has no view a kept check could stand behind ("The Lean Init may make sense to be a special case due
  to the lack of view points in it specifically"); and nothing of K changes: it is handed an axiom,
  as in a build's read. Not a list of declarations whose typing judgments a load skips: that load
  still reads every proof, which is the cost. Not with no record at all: a load would then rest on
  Lean's check of the proofs and not on K's. Not K's environment written out and read back
  (`OPEN.md` §3). Its parts:
  - The closure a record states for such a theorem is the one Lean's oracle lists (`init.axioms`),
    written into the theorem's row of the index when it is built (`index.shard`); the replay holds
    K's closure of every constant equal to the oracle's. Not the theorem named on the record as an
    axiom: the record would differ from that of the load that checks every proof, and say less than
    is known. Not K's closures printed by the replay: only the index's pass knows a record's
    ordinal, and a table by name would be a second sort held to the index's. A theorem whose closure
    names an axiom outside the three, or that the oracle does not list, is read whole.
  - What a load reads WHOLE whatever it takes by statement is a fixed set, fetched first: the
    constants K computes on directly, the definer's kit, the three standard axioms
    (`init_whole_first`). Not a rule on statements — every theorem that concludes in `Acc` or
    `WellFounded` —, which was put to the owner and does not hold: K's unfolding of an accessibility
    proof goes through theorems that conclude in neither, and a theorem an environment holds by its
    statement cannot be made whole afterwards (`already_declared`), so a load's records would turn on
    the order of its files. Where the kit falls short it is loud: a function of Init's by
    well-founded recursion over a relation the kit does not reach does not compute at a closed
    argument, and `--init-whole` accepts what needs it.
  - A record's names stand in the order of their text; not the order K met them in, which turns on
    which proofs K read, where the two loads' records are to be the same bytes.
  - A load compares byte counts, and `v3/kernel/test/init_index.sh` compares the sha256 the record
    names, once for each state of the files, and sets a record of other bytes aside; `v3/export.sh`
    removes the record with the export. Not a hash taken by the load: the bootstrap cannot hash 348
    MB, and a host call for it would change the trust base for what a script does in a fifth of a
    second. So between the script and a load nothing compares the bytes, and the directory is
    believed as a build's outputs are (`LAW.md` §4).
  - `--init-whole` is the load that checks every proof, and CI's check of the toolchain's sources
    runs under it. CI's suite jobs go by statement too ("yes the CI's jobs can go by statement too"):
    each gate job builds its own export, and puts the record the `replay` job kept beside it only
    where the record names that export's and that oracle's byte counts and sha256
    (`bin/ci_record.sh --replayed`; `KERNEL.md`, "Build and gates"). Not every load of a pipeline
    whole: a load on the bootstrap pays most for Init's proofs, and the slow checks stay — the
    replay, the check of the toolchain's sources, and a pipeline that is not a push's, which uses no
    record. In CI the replayed export and the one read are two builds held to be one by a hash, which
    `SHAPE.md` §5 turns down as an authority for identity in the system and `LAW.md` §4 names here:
    "We can keep the sha256 as the link." Not the export carried by the cache: an export built again
    that hashes as the one replayed is the better evidence of what it is. The `replay` job steps
    aside only where a record is kept, so that a lost one costs one replay. The path by statement is
    held in every pipeline, record or none, by a test that writes a stand-in record itself
    (`init_stated_test.sh`).
  - The command says what it took on a line before the counts (`INIT: N theorems by statement …`);
    not a record among the load's records, a new kind for every reader of them, and not on the counts
    line, whose end the tests anchor on.
- ★ A file reaches Lean's library by its own text: a name in full, `Init.NAME`, from any file, or bare
  under a `use` of `Init` (`LAW.md` §6, 66; "Files, modules and views"). Not every name of Init open
  in every file, which stood until the library's own text was to be named `String`. That every load
  has Init underneath, with the language's own forms citing its constants by identity, is today's
  fact and not the design. Not a horizon by position in the export (`(import Init NAME)`): a horizon
  is raised lemma by lemma, and what the toolchain builds on by name was not held to it, so a file's
  records depended on the other roots of a load.
- `(import Init)` is refused (`bad_import`) with what to write: Lean's library is no file, and a
  file's `use` lines say what it opens. Not an import that marks which files see Init: a load then
  has two languages, the owner asking "why does the file need marking at all?". Not read as nothing,
  which keeps a spelling that means nothing in the sources.
- A load given no export loads no file (`init_unavailable`), since today the language's own forms and
  the areas not yet ported stand on Init's constants; not a file read without Init where it happens
  to cite none — the same text would then be read by two sets of rules, by which file it is. A load
  that reads no Init is the direction (`LAW.md` §6, 58; `OPEN.md` §3): one language standing on the
  library's own definitions for every file, not a second reading beside this one.
- What a file is given of Init is its own demand; not whatever the process loaded — records must not
  depend on load order. A name missed is fetched and the declaration read again. A `realize`'s head
  is registered after the file's demand is in, for the same reason: before it, its target resolves
  only where the process holds it already.

## Build and gates

- Every suite entrypoint runs on the bootstrap and on the binaries and the outputs are compared byte
  for byte; on a difference the back end is fixed and rebuilt, the binary never patched.
- ★ The shim `v3/bin/eval` exits 70 on a missing or stale binary; not a silent fallback to the
  bootstrap — a missing binary must not count as native coverage.
- ★ The loader's binary emits every root but its own (`v3/build.sh --all`), the loader being built on
  the bootstrap; not the bootstrap for every emit — the binary emits the loader's closure in 10 s
  where the bootstrap takes 128 (`LAW.md` ruling 14). Not the previous loader's binary as the seed of
  the next: a stale binary would be run on purpose, an edit of the compiler would need a second
  round, and a change of the language the toolchain is written in could not be read by the old
  binary. What a binary-emitted root rests on is checked (`v3/build.sh --tie`): the C text of each
  root under the other engine, byte for byte.
- A build reads a toolchain root `--unchecked`: every `fn` a program alone; not the checked load on
  every build, some forty minutes on the bootstrap for the loader's closure. The
  owner: "We can do that in any case, and add a runtime switch for the compiler to enable or disable
  checking." A build then compiles a function a checked load would refuse, so the check is a load
  without the flag (`toolchain_check.sh` loads every toolchain root so), and `parity_test.sh` holds
  the build's program to the bootstrap reader's text. An ordinary root is never built `--unchecked`:
  its contract is what the check proves. `v3/build.sh` has no flag for it ("Agreed with the merge and
  removing the unchecked flag and related tests and docs."), and refuses a word that begins with
  `--` and is no flag of its own before anything is built (`build_test.sh`): the words after OUT are
  roots on the loader's command line, which has an `--unchecked` of its own.
- The check of the toolchain's own sources — every root loaded checked, nothing refused, its program
  the bootstrap reader's text — runs on the loader's binary (`toolchain_check.sh`, CI's `native`
  job); not on the bootstrap, where it is the loader interpreted running the checker over the sources
  it is written in. `parity_test.sh` compares the reading of programs alone, on both engines, and the
  two engines are compared on the checked load of a part, the small roots (`LAW.md` rule 21, as for
  the replay). The owner: "Good. Proceed with the symbol change (full 1-4 scope)".
- The emit tie runs on every pipeline, in CI's `native` job; not a job started by hand, the owner's
  first choice ("I would make the trust path on CI something we trigger manually on occasion.") and
  reversed by them: "So long as it is not the limiting factor, you may add the --tie to the standard
  CI. I am reversing the decision to make it a separate CI task for while other actions take longer."
  CI builds every root on the bootstrap, so the tie there is the binary emitting each root again; if
  it becomes a pipeline's longest step it goes back to a job started by hand.
- The C text is a translation unit a file, the files compiled side by side and linked (`v3/build.sh`,
  THE COMPILE); not one unit for the whole program — one `cc -O2` process over the loader's text was
  the larger part of what an edit waits for after the emit. The owner: "we can try parallelizing the
  C compilation to speed things up". A function and a symbol's variable are then external names of
  the program, and the runtime is compiled once, in `main.c`'s unit, its short paths inline in every
  unit. Under `--all` the compiles of all the roots in flight share one count (`V3_CC_JOBS`); not a
  count for each root.
- A binary's stamp covers its sources, the toolchain's, the runtime, the flags and the implementation
  directories behind its views; not the emit's source list alone, which names views.
- Files a tool writes (`*.auto.shard`, `k/accel_pins.shard`) are outside the format gate: their tests
  compare regenerated text byte for byte.
- The loader pins run in one process on one Init base, re-rooted per case; not Init loaded again for
  each case, some twenty times the seconds.
- What a gate runs that is independent runs side by side: the byte-tie's workloads (`V3_TIE_JOBS`),
  the suite's entrypoints (`V3_TEST_JOBS`), the Init replay in a job of its own; not one after
  another. What is compared is unchanged, and a log's order does not depend on the count. The owner:
  "go ahead with the two CI changes".
- The suite starts the entrypoints that take longest on the bootstrap first (`v3/test.sh`, `first`);
  not the list's order, in which the longest starts late and ends last. The list is a hint kept by
  hand: stale, it costs time and changes no result. Not the last run's seconds carried from one
  pipeline to the next: a cache between pipelines for a few names.
- Every pass of the gate runs where it has not passed on the files it reads before, and the toolchain
  a pipeline built is kept for the next pipeline of the same files (`bin/ci_record.sh`; `KERNEL.md`,
  "Passes on record"); not every pass on every push — most pushes change nothing a given pass reads.
  A pass that passes writes a stamp of its commit's files into a record the runner's cache carries,
  and a job that finds its stamp steps aside and names the job that ran it. Not the push's diff, as a
  documents-only push is told (`bin/ci_docs_only.sh`): a push that follows one whose pass failed, was
  cancelled or is still running would step aside with nothing behind it; on the record a green says
  the pass passed on these files, in the job named. A stamp leaves out what a short list names, so a
  new file is read as an input until it is named, and what a pass read is checked against the list
  when its record is written; not the list of files each pass opens, to which a file a pass comes to
  read would have to be added by hand, and nothing would say so. The stamps: `toolchain`, which
  leaves out documents and `v3/compile/`; `tree`, every file but documents; `prover` (below). A finer
  key, an entrypoint or a build program by what it reads, is not built: a build program looks for
  files that are absent, none of them in its build's list of sources. A lost record costs one run.
  The owner: "Go ahead with the replay stepping aside too"; "Agreed with the two record-and-reuse
  options."; "Agreed with the CI design." (checkpoints). Three points of it:
  - A pipeline's binaries may be an earlier pipeline's: the kept toolchain is one a named job built
    on the bootstrap and tied, on the same files, used only where its stamp is the commit's and that
    pass is on record; `v3/build.sh` holds each binary to its own stamp. Within a pipeline no binary
    rests on another. Not a toolchain keyed by the sources of each binary alone: the compilers of the
    image move, and the stamp has them.
  - The two suites and their comparison have one record, written by the comparison; not a record a
    suite: a suite that steps aside keeps no output, and a comparison with one side missing could not
    run.
  - A stamp is a hash. It picks a line of a record and nothing more: the line names the job, whose log
    holds the pass. `SHAPE.md` §5 turns down a hash as an authority, and the files' identity here is
    git's.
  - The builder's, not put to the owner one by one: a record file and a cache key for each job that
    writes, since the last writer of one file would lose the others' lines; the `native` job's record
    saved whatever the job's result, for what passed alone; a record that is refused — a pass read a
    file its stamp leaves out — fails the job; nothing asked and nothing written outside a CI job.
- THE SWEEP ASKED TO FIND IS A PASS OF ITS OWN, RUN WHERE THE WALK, ITS PROVER OR THE TOOLCHAIN
  CHANGED (`bin/ci_record.sh`, the pass `finds` and the stamp `prover`; `v3/native.sh`, the step
  `find_sweep`). A build replays the proofs kept beside a claim (`LAW.md` §6, 62), so the pass
  `claims` shows that the kept proofs are proofs and not that the walk still finds them; `finds` is
  the same build programs asked to find (`V3_CLAIM_WAY=find v3/compile/test/claim_build.sh`), under
  the toolchain's files and those of `v3/compile/` that decide what every walk finds. Not a run on
  request alone: a trial of the search lost one proof while thirteen other programs and the tests of
  the walk passed. Not a nightly run: a loss is then a day old and of several pushes. Not the `tree`
  stamp: every push would search, and what a kept proof spares CI is gone. Not a job of its own: it
  would build the toolchain and the kept checks again or carry them, and start a second sweep beside
  the first. What the stamp leaves out, known: the kit of ONE program (`OPEN.md` §3). When a record
  of the pass is written each file of its list must be in the commit, so that one renamed does not
  leave the stamp in silence. The owner: "Agreed, let's take those in that order." (A checkpoint.)
- Before a push the dev box runs the checks a change can move, and the pipeline runs the whole gate
  after it; not the whole gate on the dev box first, most of it over what the change cannot reach
  (`LAW.md` ruling 17; which checks count for which change is this file's reading of it). For a
  measure or a proof beside a toolchain function, the loader's program text against the last build's
  and the checked load; with a `def`, a `derive` or a new citation of Init, the table of Init's facts
  (`parity_test.sh`); for a changed body, the build and the tests of its area, and for K the Init
  replay. For a change to how a source is read or type-checked — the classifier, the elaborator, the
  Rust reader — the loader's pins and the other test programs of `v3/meta/test` on the binaries
  (`v3/bin/eval direct v3/meta/test/loader_pins_test.shard`; `loader_pins_list_test.sh` holds the
  list of pins and runs none), then the suite on the binaries (`V3_ENGINE=native v3/test.sh`); and
  the build itself, which reads the toolchain's sources as programs alone and refuses what the
  checked load of the same sources accepts — a pattern variable that shadows a function an import
  brought in (`pattern_name`).
- The toolchain's sources (`v3/kernel`, `v3/ast`, `v3/meta`) are changed in the main worktree, and
  the `compiler` branch asks there for what it needs of them; not edited on both branches. The owner:
  "pass a message to the agent working in the main branch on the toolchain fix. Let's treat that
  agent as the main kernel editor"; "I figured it would be best to concentrate kernel changes here".
- Work on the toolchain's speed is taken where it slows the bootstrap, and stands behind work on the
  core algorithm otherwise; not a cache made for the toolchain's own check alone. The owner: "I don't
  think this is the right approach. Check operations being slow is a global issue for shard, and
  adding a cache on this specific part of it likely adds complexity that is too specific."; "These are
  things that normally I would consider slating for implementation optimizations over the core
  algorithm. However, since this is slowing down the bootstrap process, let's go ahead with the
  changes."; and of what the refusal covers: "the original point was to not build a one-time use
  cache just for the kernel checks".
- A library's check is kept and used again — the outcome of the check of a directory behind its view,
  for any such directory, used by a later load that reads the same bytes, where the caller asks for
  it (the loader's `--kept`, `LANGUAGE.md` "A kept check") — and a build that rests on a kept check
  counts as checked; not every build checking every library it links again, and not the checker's
  environment kept (K's state written out and read back is what a later check would continue inside,
  `OPEN.md` §3). CI's check of the toolchain's sources uses none. The owner: "if normal daily use of
  shard in a project involves running the same heavy pass multiple times, then a cache of some kind
  seems necessary"; "Agreed with building the library record then, and that a build that rests on
  such can count as checked."; and of the first three points below, "Agreed with your leans, let's
  build it.":
  - The kept check is the directory checked on its own, from a fresh start; not the check a load makes
    in a fork of itself, whose outcome is a function of the consumer as well.
  - A load that rests on a record prints the check's own lines after one line that says so; not one
    line in their place: what a load prints with and without a record can then be compared whole.
  - The record keeps no programs: a build reads them again, as programs alone, from the record's copy
    of the files; not a text of programs written and read back, which nothing in the system reads. A
    directory whose functions do not read so has no record and is checked by every load (`OPEN.md`
    §3).
  - The builder's: a record is valid by the bytes of every file the check read or looked for, and no
    hash stands in for them; it is written only where the reading of programs alone gives the program
    the check gave, and keeps the order in which the check declared them, so that a build's C text is
    the same bytes with a record as without; a module both the consumer's load and the kept check
    read is compared by its hash, as a fork's is; and the link refuses a session that rests on a kept
    check, where it would find nothing to link and say nothing.
- ★ A plain file's proofs are taken as checked under a record of the file's check — which bytes a load
  checked, each file by its size and SHA-256, and which theorems K accepted, each with the axioms it
  rests on —, kept in a directory a load is given and used by a later load that reads the same bytes
  (the loader's `--proved`, `LANGUAGE.md` "A file's proofs taken as checked"; `LAW.md` §6, 60); the
  source is the one artifact, and a load without the flag checks every proof. Not a library
  distributed as a second artifact, its terms and statements written out beside a record as Lean's
  export is: "I would rather not maintain a duplicate copy of the source, or worry yet about the
  burden of removing material from library elements distributed to a user. The additional runtime tax
  of parsing a shard file that contains proof work you are not interested in should not be a
  significant tax in the long run." Not K's environment written out, which is not released (the entry
  above). Not one process that serves several loads: it keeps nothing between two runs of a tool. Of
  the first four points below the owner: "This looks good. Let's land the trial on main as built":
  - A file is named by its size and the SHA-256 of its bytes, and no copy is kept; not the bytes
    themselves, as a kept check holds them: a kept check needs its copy, since a build reads the
    programs from it, and a load by records reads the file itself, once, and digests what it read. A
    digest then stands for bytes (`LAW.md` §4).
  - The records stand in a directory that any checking load fills; not beside the source, where a
    record would be a file every edit of the source stales and a tool must write again (rule 16's
    sidecar is for what a source asks for), and "who wrote this record" a question of the
    repository's. A record carried with a distributed library, written by its CI, is the owner's
    stated direction — "libraries should be distributed with the expectation that they are checked
    with CI and may optionally be checked at the point of use" — and is not designed: what a consumer
    then believes is the open part.
  - The key of a statement (`req=`) walks through every declaration the statement reaches, proofs
    among them, and a record carries, for each theorem, the load's own declarations its proof cites
    (`uses`), so that a load which passes the proof over gives every later statement the key the
    checking load gave; not a key that stops at a theorem's statement: a change of what "stale" means
    that nothing asks for.
  - Plain files only: no record of a view, of an implementation, of a file inside a sealed directory,
    or of a file that sees a view, a string literal's among them. A theorem checked against a view's
    parameter rests on what that load made of the view; a record valid for such a file needs the
    view's identity in it. Not designed.
  - The builder's: a record names a theorem only where its form read as that one theorem, K accepted
    it on Lean's three axioms and it rests on no parameter; it is written at the end of whatever load
    read the file whole, since a file's reading turns on what was loaded before it only through its
    imports, which the record names; the statement is read again from the source by every load and
    held to the record's key; a load that fails in a file writes no record of it; and the link refuses
    a load that took a theorem so (`link_proved`): a `LINK` record is what an executable's file is
    written on (`LAW.md` §6, 40), and whether it may rest on records is the owner's to say.
- CI's `native` job runs its steps at the same time once the toolchain is built (`v3/native.sh`); not
  one after the other, the steps reading nothing of each other. Each step's output is held and
  printed in a fixed order, and every step runs to its end whatever another's result. The owner: "Go
  ahead with your lean". With it:
  - The kept checks of the views every build program links are made once, beside the build, as soon as
    the loader's binary stands (`v3/build.sh --keep`); not left to the first build that finds no
    record — the compile step's builds start at the same moment, each finds none, and each makes them
    itself.
  - The native tie does not run the loader pins' harness; not the same comparison twice a pipeline —
    the harness is an entrypoint of the suite, whose two runs are compared entrypoint by entrypoint
    (`suite_tie.sh`).
  - The Rust evaluator is built with `panic = "abort"`: an internal error of the evaluator ends its
    process at once, and whatever runs on it takes 15 to 21 % less time (Measured); not link-time
    optimisation or one unit of code generation, which change nothing that was measured, and not a
    build guided by a profile, 3 % more for a second build and a training run in every job.
  - The steps that start when the build ends share the job's cores between them (`.gitlab-ci.yml`
    gives each its count), and the compile step's scripts come on top, at the ordinary priority where
    the others run under `nice`: the job is as long as its longest chain of single processes, a build
    program of the compile step. Not every step at the count it has alone with `nice` to order them:
    the runner's limit is on all a job's processes together, and a process at the ordinary priority is
    stopped with the rest when they ask for more.
  - Not built: a job of its own for the compile step, which would build the toolchain again or carry
    it; a newer push cancelling a pipeline that is running. What remains long is in `OPEN.md` §3.
- The loader asks its account of proved obligations about a name once, as the name enters a closure,
  and each round of the replacement reads what was found (`loader.shard` `dis_marks`,
  `discharge_marks`; the link's `link_proved` on the same list, an obligation whose proof does not
  enter left in it with its mark cleared); not a lookup of every name at every round, which gives the
  same lists by the same steps at a greater cost.
- A change that makes K's source more complex for speed waits for a doubling of the checker's
  throughput. The owner, asked whether to keep a hash in each name or to index K's join of two closures
  of axioms: "test both approaches to making names cheap. Chasing 10%-scale efficiency gains now at
  cost of making the core kernel source more complex before our lowering process can make those proper
  refinements is not worth it, but if we can ~double our checker throughput then I am willing to
  entertain them now." Neither is built: together they take a fifth off a checked load of the
  toolchain and nothing off the Init replay (Measured). The agent's reading of "proper refinements": a
  fast representation of a name is the lowering's to make, proven to refine the plain one, not K's
  source's to carry. The owner, with the measurements: "leave names alone".

## Layout

- ★ The toolchain's sources stand in three directories: `v3/kernel/` (K and the data it is written
  over: the trust core), `v3/ast/` (the public data: source tree and reader, program trees and
  registry, base definitions) and `v3/meta/` (every other facility, one module sealed behind a view,
  the loader refusing an import of a file inside from outside); not one flat `v3/kernel/` — nothing
  there said which functions another program may call, and the name claimed the trust core for the
  untrusted facilities, the larger part of the sources (`META.md`, ruling 31).
- Not `v3/kernel/` sealed where it stood: tests outside import K's own view, and a view nested in a
  sealed directory is private to it.
- The public data in a directory of its own, not beside K: what lies under a sealed directory is
  private at any depth, so a type a consumer builds or matches on in a plain file must stand outside
  `v3/meta/`; beside K it would put the untrusted reader in the trust core's directory. A module's
  public types may equally be stated in full in its view, as the library's are.
- The search's library is among the facilities (`v3/meta/finder.shard`, `narrow.shard`,
  `drive.shard`); not in `v3/search/` importing the loader's and the evaluator's files, which the seal
  refuses.
- The dump names a function by what lies past the prefix it shares with its module, its last
  component always; not by that suffix alone — `elab` of `meta/elab.shard` shares all of its name with
  its module and printed as nothing.
- ★ The formatter is not trusted: `fmt` returns text only if the loader's own reader reads it as it
  read the source; not a second reader written for the formatter.
- The formatter is an ordinary program on the library's text and bytes with a contract proven of its
  `main` (`v3/tools/shardfmt/shardfmt.shard`, `shardfmt_bin.shard`); not a part of the toolchain with
  nothing stated about it. The contract rests on the axioms about the host calls, the older path: it
  is frozen there, and is to stand on the kernel's view when the host calls go (`LAW.md` §6, 70).
- `shardfmt` reads one file and writes standard output; in-place rewriting is `v3/fmt.sh --fix`; not a
  mode of the binary — it would add an observable to the proven contract, and the axioms about it.
- ★ Layout breaks at structure, 100 columns the backstop: a head keeps the arguments that fit, a
  `match` or an else-`if` chain never prints flat; not "80 columns, one argument a line" (+78%).
- Not a wider line alone either: it puts a whole nested `match` on one line, the worst shape to edit.
  The measures are edit locality, lines read and predictable rules — the readers are agents.

## The owner's assents to steps

Short assents of the owner to a stated recommendation at a step of the compile system, of the
language or of the library, moved here from `LAW.md` §6 with their numbers, which documents and
sources cite. Each is a checkpoint, cheap to reopen; what was chosen inside each is in the
entries of its area above.

- (§6, 23) *A function as a module, and the link.* "I would lean towards extending the loader in
  both cases now. The main worktree has not made much progress there yet. Take the time to design
  the changes properly based on what is needed." And of the design: "Proceed with building it as
  designed, including the link." Settles: a signature carries evidence as a function's binders do;
  a discharge is checked by K to be of the view's own type; and K checks once more what rests on a
  parameter where each parameter is its implementation (rule 18).
- (§6, 24) *Where memory comes from, and a program's entry.* "1: agreed with 1, 2: 1, 3: that
  sounds fine, 4: your lean sounds reasonable." (Checkpoints.) The leans: a function is given its
  memory by its caller, a region an argument; where a write in place does not close, the compiler
  copies; the need is a formula in the arguments' sizes, compared once at the entry, with a
  reserved exit code; the start-up as data, then arguments, then output and files. By 37 these are
  a library's, not the compile system's.
- (§6, 25) *The model does not promise where a process's stack is.* Of the option "Yes, now,
  before the six words.": "Agreed with 2 for both; proceed with the six words". (A checkpoint.)
- (§6, 26) *A function's locals past the sixth live in its frame.* By the same words, of the
  option "The first six stay in registers, the rest go to stack slots". (A checkpoint. A function
  still takes at most six argument words.)
- (§6, 27) *Command-line arguments.* "Good. Let's proceed with command-line arguments and the
  additional scope you suggested." (A checkpoint.)
- (§6, 28) *What the kernel is taken to promise about `write`.* That it takes between one byte and
  all of them, or fails, the program looping and a failure ending it with a reserved status:
  "Let's go for 2 -- proceed." (A checkpoint. The model also has a kernel that ends the process at
  a write.)
- (§6, 33) *A tie is stated at a World.* "Your recommendation for "At a World" sounds fine -- we
  can proceed with that." (A checkpoint.)
- (§6, 38) *The stack of a function that calls itself is shown by a proven bound and one check at
  the entry.* "Proven bound, one entry check". (A checkpoint.)
- (§6, 39) *The form a reader's meaning takes is a library's, and a client may write its own.* "As
  long as a client program that needs something else is free to implement its own solution, I am
  good with your lean for how to implement the tree program. Proceed." (Given with its condition.)
- (§6, 45) *A lambda passed as a function states its result; a call is typed by what its arguments
  state.* "On the open question, I lean towards the second if you think that would lead to a
  cleaner language overall. As the agent who will be using this language, do you think it matters
  which way we end up?" And of the recommendation made on it: "Agreed, let's do it."
- (§6, 48) *Memory from the kernel is asked by compiled code, of a size it computes.* "For where
  the request lives, having the mmap size fixed sounds very temporary and it would be better to
  aim for the latter approach from the beginning." (Given with reasons.) What the kernel is taken
  to promise of `mmap`: "1 sounds fine." (A checkpoint.)
- (§6, 50) *The ranges the kernel granted stand in a list of their own; the seam's sentence.* "B,
  and the setence seems right. Let's proceed." (Checkpoints. The sentence is `COMPILE.md` §5's.)
- (§6, 52) *What the agent chose in building memory from the kernel stands.* "Agreed with 1
  through 4." (Checkpoints.)
- (§6, 53) *A file of unknown size is read by fixed requests into memory that doubles; what the
  platform's memory module publishes.* "A: agreed with option 1, B: that looks fine -- Let's
  proceed." (Checkpoints.)
- (§6, 54) *The agent's choices in the memory module stand.* "Good. Let's continue with the
  reader." (A checkpoint.)
- (§6, 57) *Memory for the slice's tree and text.* "Sized from their input, every allocation
  checked looks like the right approach. Proceed." (A checkpoint.)
- (§6, 59) *The pieces of a description are moved by one lemma for any place, and proof text a
  script expanded is rewritten by hand.* "Agreed, trial both ways of lifting the limit first";
  "Proceed with option 1". (Checkpoints.)
- (§6, 63) *What the lexer's module publishes of its tokens is their layout — as the pathfinder.*
  "On the layout, I agree with (a) here as the pathfinder. Let's proceed." And of the tree: "the
  tree publishing by its layout is fine for now." (Checkpoints; "as the pathfinder" and "for now"
  are the owner's. A view that hides a layout is not designed.)
- (§6, 69) *The byte types' shape.* A byte stated in full with no arithmetic until something needs
  it, a run of bytes opaque in its view, and the host handing plain data that the library
  converts: "Agreed with the three leans: proceed". (Checkpoints.) One host file, the library's,
  its calls handing naturals: "Go ahead with landing D and your leans". (Checkpoints; the file's
  move out of `v3/kernel/` is by this word.)

## Measured

The figures the decisions above rest on, one entry a thing measured, each at its latest value.
On the development machine (24 cores, 125 GB) unless said; "the runner" is CI's, which takes 2 to
3 times as long for a step. "Native" is a compiled binary; "the bootstrap" is the Rust evaluator.
Most are single runs: measure again before building on one. Instructions are user-space
(`perf stat -e instructions:u`), function entries the runtime's count (`SHARD_STATS=1`); both hold
still where the machine's other work moves the seconds. ×10⁹ is a thousand million.

### Lean's Init: the export, the replay, what a load takes

- **The export.** 6,490,422 lines, 57,977 declarations, 347.7 MB: 41,896 theorems 304.9 MB (87.7%),
  15,189 definitions 39.4, 615 inductive blocks 3.2. The development machine's and the runner's are
  the same bytes, by sha256. So what a load of Init would cost is proofs. (2026-12-21)
- **The full replay by K** (`v3/t0_full.sh`). Native 540 s alone at 27.6 GB; on the runner 2,224 s at
  24.6 GB. Every declaration accepted, none exhausted. On the bootstrap 4,591 s, one theorem of it
  some 25 minutes. (2026-12-06; the runner 2026-12-20)
- **The index of the export.** Built in 36 s natively and ten minutes on the bootstrap, the axiom
  oracle read with it. (2026-12-19)
- **The floor of a load.** A file that declares one type and nothing else loads checked in 0.9 s,
  9.26 ×10⁹ instructions, 229 MB; 8.37 as a build reads it; 18.45 and 587 MB with every proof of Init
  it names checked (`--init-whole`). `v3/examples/calc/calc.shard`, 67 declarations, is 10.32: nine
  tenths of a small program's load is the floor, and most of the floor is the loader's own search of
  the index of all 57,977 records (`ix_starts`, `ix_find_key`), not K and not what is fetched.
  (2026-12-21) With the text's and the byte array's views over the library's list the same file
  loads in about 1.8 s for 1.2 before, on an idle machine: the index, 19 MB, is read as a run of
  bytes, and from the host's list to the list the loader scans it goes through six passes for
  two — the host's list made the library's, that made a run, the run's list made Lean's again
  for code on Lean's lists. Two of the four go when the toolchain is on the library's list.
  (2026-12-31) With every load that checks making the reading of programs alone first, the
  same file is 3.5 s checked and 1.6 read as a build reads it; with the toolchain on the
  library's list, and four passes for the six, 2.6 and 1.2 (an idle machine). The Init index
  made again on the bootstrap by the moved sources, 16 minutes, is the same bytes.
  (2027-01-02)
- **What the tree takes of Init**, by a loader that printed each record it fetched. The kit every
  load fetches is 831 records, 1.77 MB; the union over the tree's loads 1,193 records, 1,402
  constants — 699 definitions, 90 inductive blocks, 140 theorems whole, 253 theorems by statement,
  the axioms and the quotient's four —, 1.92 MB taken whole: two hundredths of the export's records
  and half a hundredth of its bytes. By a name's first component: `Nat` 247 constants, `List` 142,
  `Lean` 126, `Int` 105, `ByteArray` 78, Init's private names 61, `BitVec` 33, `String` 33.
  `LAW.md` §6, 58 was ruled on these. (2026-12-21, before the library's text was a module)
- **The toolchain's kit in declarations.** 1,083 whole, and 775 in a build's read, with the pinned
  constants' closure whole (539) and every other theorem by its statement; with one of Init's
  functions that decode a text named, 3,556 and 912. (2026-12-19)
- **Init's theorems by statement in a load that checks**, on the replay's record, against
  `--init-whole` (CPU seconds). A file of one definition and one function 1.0 s and 0.22 GB for 2.0
  and 0.58 (13.9 s for 27.6 on the bootstrap); a definition that names Init's `String.toList` 1.2 s
  and 0.25 GB for 15.2 and 2.91 (16.8 s for 202 on the bootstrap); the x86 model's laws 3.9 for 6.1;
  the compile pass's theorem 15.2 for 19.9; the toolchain's own root 204 for 209. A load takes 126
  theorems so at the mean. (2026-12-19)
- **The records are the same either way.** 108 roots — every file of the library, the model, the
  examples and the compile system that no other imports — and the toolchain's root print the same
  bytes by statement and whole, the `INIT:` line apart: 2,491 CPU seconds for 2,822. The suite on the
  binaries, 75 entrypoints, none failed: 230 s with the record and 318 s with none, the kept outputs
  the same under `suite_tie.sh` as it stands, and none holds an `INIT:` line. The two sides tie on
  the runner too. (2026-12-20)
- **What a citation of Init's text functions costs a load that checks every proof.** The side that
  builds a text (a literal, `String.append`, `Nat.repr` and their lemmas) nothing: 1.7 to 2.2 s where
  a file that cites none is 1.99. The side that decodes checks Init's UTF-8 theory:
  `String.toList` 15.4 s and 2.9 GB, `String.fromUTF8?` 16.6 s, `String.toList_ofList` 24.9 s and
  5.0 GB; 202 s for 26 on the bootstrap. A load that read programs alone paid the same, 18.0 s for
  2.6, until a build's read took Init's theorems by statement: 1.0 s for 0.9. (2026-12-18 and 19)

### A checked load

- **The toolchain's own load**: the loader's root with K's directory and the facilities'
  (`v3/tools/load.shard … v3/kernel/k v3/meta`). 153 s natively, 2.85 ×10⁹ cells (2026-12-12), 3 GB
  resident (2026-12-06); 1,972 ×10⁹ instructions (2026-12-21). Half of its 47 ×10⁹ calls are the
  comparison of names, byte by byte. K's directory alone is 22.5 s.
- **How steady a count of instructions is.** Two runs of one binary agree to a millionth; between two
  binaries a thousandth is within what the timing of collections moves, and says nothing.
  (2026-12-21)
- **The share of proofs in a load**, by a loader made for the measurement that kept nothing (CPU
  seconds: all proofs; Init's by statement; the files' own too). A file of one function 2.0 / 0.8; the
  library's UTF-8 file of that day 16.9 / 1.7 / 1.5; the x86 model's laws 5.3 / 3.0 / 1.7; the
  compile pass's theorem 17.9 / 14.5 / 4.1; one program's claim, 64 of its 67 modules shared
  libraries, 27.6 / 23.8 / 5.3. Proofs are four fifths of a library's load; the rest is definitions
  and statements entering K's environment. (2026-12-19)
- **A file's proofs taken as checked** (`--proved DIR`; ×10⁹ instructions, a load without the flag
  and one by the records). The library's thirteen files 34.66 and 20.23, three fifths; the x86
  trial's proofs (`v3/models/x86/buffers_run.shard`) 164.62 and 51.37; the compile pass's theorem
  (`v3/compile/x86/module.shard`) 175.37 and 50.77, three tenths each; one program's claim with the
  kernel's view 299.62 and 98.85, a third, its own files seeing views and read whole; a small program
  over the library 16.77 and 14.78, the floor being what is left. The printed records are the same
  lines. Writing the records costs a load three hundredths; the 44 records of the tree's plain
  libraries are 544 KB. (2026-12-21)
- **The two views' kept checks** (`v3/build.sh --keep`, the two directories loaded alone): 165 s, and
  each record the same bytes as the one a client's load writes. (2026-12-13)
- **The keys of the accepted statements** (`req=`, `reader.shard` `req_walk`): 5 s of a checked load
  of the loader's closure of 49 s, 12,628 keys. While each step hashed a name and no declaration's
  part was kept they were 14 s of that load and 28 of the 86 of a load of K's view on the bootstrap,
  4 since; the loader pins' harness on the bootstrap fell from 510 s to 362 with it. (2026-11-18)
- **A function waiting for one declared below it.** Read again after each later function, the
  loader's closure took 76 s, and 49 s with a waiting function left unread until its callee has a
  declaration. While the generated rows of `k/accel_pins.shard` stood in an order where a row cited
  later ones, the same load was 299 s for 63. The loader with the rule and the one without gave the
  same records, line for line, over the 29 toolchain roots and each of the 557 other source files.
  (2026-11-18)
- **The search for a group of functions keeping its readings.** The loader's closure 44 s for 107;
  a definition by a group of `expr.shard` had taken it from 71 to 107, nearly all of it the search's
  readings (51,366 calls of `probe_fn` for 15,824). Compared record for record with the search that
  keeps nothing: the 29 toolchain roots and 542 other source files, alike. Ending a walk at the first
  program outside the group took 4 s off the 107 and is not in. (2026-11-18)
- **The account of proved obligations asked once a name.** 194 s for 315 on the load of a client's
  root with K's directory and the facilities', whose samples stood 42% under `discharge_axs`; the
  records of two loads the same bytes, 55,323 and 55,110 lines. (2026-12-05)
- **Names made cheap, tried two ways and not built**, on the checked load of the toolchain. A hash
  kept in each name 15 and 18% less time; an index where K joins two closures of axioms
  (`k/axioms.shard` `closures_of`) 9 and 5%; both 19 and 17%. A hash does not spare the comparison of
  two equal names, and what is left of comparing and hashing is 19% of the time, so names at no cost
  at all are 1.5 times the throughput at the most. The Init replay gains nothing: 604 s without, 607
  with both. (2026-12-06)
- **A symbol as an ordinary value against an interned id**, the outputs identical in every pair. A
  native load 134.7 s for 136.8 interned; the Init replay 510 s of CPU for 484; loads on the
  bootstrap 1 to 10% longer. So the engines' form of a symbol was dropped. (2026-11-16)
- **The library's modules** (×10⁹ instructions). The text module's directory checked alone 15.08;
  its tie to Lean's text with it 54.82, about a minute and a half on the bootstrap. A program that
  used the plain file before it paid 228.9 with every proof of Init checked and pays 28.0 over the
  module, which names nothing of Lean's theory. (2026-12-22)

### Text and literals

- **A literal's byte** (8,000 bytes of ASCII in 200 functions; the entry on the string literal has the
  account). A load that checks 1.37 million instructions a byte, a build's read 33 thousand, and 104
  thousand more where the program is printed. For the toolchain's own 104 kB of literals that is some
  7% on its check and some 17% on a build's read of its sources. The levers known, neither built: a
  definition a literal, and a literal node of the program trees that is a list of bytes.
  (2026-12-22)
- **A symbol as text and not a run of bytes** (×10⁹ instructions). A build's read of the loader's root
  89.63 → 109.95 on one tree, 23% more: a third of it allocation (the copies made for the validator),
  a sixth the validator's walk of a list by index, a fifth small runtime operations the C compiler no
  longer inlined. A user's file loaded checked 4% more, the toolchain's checked load 16%, a build
  program's build and run 7%. With every proof of Init checked, a file that holds a symbol paid for
  Init's UTF-8 theory, 29.79 → 173.03. (2026-12-20, on Init's `String`)
- **A build program and the test of two texts.** The facilities' text on `String` cost `own`'s run
  4.4% more function entries, 3,117.2 to 3,253.7 million, most of it the test of two texts; with that
  test calling nothing for a byte it is 3,145.2, 0.9% more. (2026-12-21)
- **The facilities' text as `String`.** A build's read of the loader's root 100.15 → 100.20 ×10⁹,
  with `--emit` 113.77 → 114.67. A first conversion of every parameter only text reaches cost 147.45,
  half as much again: each copied to bytes at every probe of the Init index. With the index's own
  file converted the read was 101.20 for 100.20 and the index's build 400.19 for 385.92, so its keys
  and rows stay bytes. (2026-12-21)
- **The printing of a program's text on `String`.** 10.38 → 10.64 ×10⁹ natively, a fortieth more, in
  a run of 110; 92.99 → 97.50 on the bootstrap, a twentieth more, in a run of 2,121. (2026-12-21)

### The toolchain's functions

- **The census** of the loader's closure, by its checked load's records: 10,251 functions, 10,135
  definitions, 116 programs; 2,059 obligations proved, of 817 functions. (2026-12-21)
- **How deep the bodies go**, by loaders whose bound was lowered, the loader's closure loaded. The
  erasure's fuel (8,192): 128 refuses one function, `accel_ref_closure` of `k/accel_pins.shard`, and
  192 none, before the erasure was a definition and after. The elaborator's depth (8,192): 128 refuses
  the same one, 256 none. A list literal costs a level an element: 8,190 are read and 8,191 refused,
  as K held it. (2026-11-20 and 21)
- **Evidence among a measured function's parameters.** With a pair of the tuple made dependent only
  where a later type names its first component, 45,660 of the loader's closure's 47,301 records, all
  outside the changed module, stayed the same but for the requirement key. (2026-11-20)
- **K and the facilities on `Nat` for sizes, counts, depths and indices** (instructions of the replay
  of the export's first 800,000 lines; of the checked load of the loader's closure). One module of
  levels 208.1 → 211.5 ×10⁹ and +0.02%; `Nat.sub` an operation of the runtime 211.5 → 208.4; K's own
  counters nothing; a list's length the library's +1.2% and nothing, the signatures read ahead with
  it +0.3% on the load; the indices and counts of K's data −0.6% and +0.03%; K's calls of the
  library's list functions +0.03% and +0.11%; the facilities' −0.06% and +0.25%. The per cents of the
  replay are the C compiler's: by symbol, what moved is whether `bool_and` and the runtime's integer
  equality stand inline in `expr_eq_tree`. An edit of K's source can move the replay a per cent or two
  either way with nothing in it slower. (2026-12-13 to 15)

### The build, the back end and the runtime

- **The loader's emit of its own closure.** 10.0 s by its binary; 144 s on the bootstrap as a build
  reads it. The two texts are byte for byte the same. (2026-12-13 and 19; a symbol as text then took a
  fifth more instructions on the bootstrap)
- **The compile of the C text.** The loader's 367,000 lines: `cc -O2` as one translation unit 66 s; as
  32 units 11.7 s at 8 side by side, 7.4 s at 24. The binary of the units runs as fast, 7.75 s
  against 7.71 on one load, and is 6.4 MB for 5.6. (2026-11-17)
- **Every root**, `v3/build.sh --all`: 335 s for 32 binaries (2026-12-13). A binary-emitted build waits
  for the loader before it starts the rest, so with a core free for every root a bootstrap build was
  the shorter: 246 s against 288 (2026-11-17, 29 roots).
- **Where evaluation time goes.** The bootstrap's is its interpreter's own work: three quarters
  dispatch, a fifth memory. A binary's is allocation: `rt_alloc` with the collector in it 61% of the
  emit's samples and 56% of a build program's run. Cells holding one byte of a list were 61% of all
  cells in the emit, 34% in the toolchain's checked load and 39% in that run, nearly all of the last
  two literals built again at each use. (2026-12-12)
- **Constants computed once**, before and after, the outputs the same: the emit 15.5 and 10.5 s; the
  checked load of K's directory 27.5 and 22.5; of the whole toolchain 171 and 153, 4.52 and
  2.85 ×10⁹ cells; the build program `show`'s run 143 and 114 s. Tried on the same runs and not built:
  the next free cell prefetched (5 to 7%); `-O3` and link-time optimisation (nothing); the call
  counters left out (2%, noise). (2026-12-12)
- **The collector that keeps its marks.** The toolchain's checked load 154 s at 3.1 GB, for 161 s at
  11.4 GB before it; marking 3 s and sweeping 18 of the 154. The Init replay 540 s at 27.6 GB, for 504
  to 539 at 42; marking 17 s and sweeping 83 of 604 where two replays ran side by side. The collector
  before it with the trigger alone changed held 2.1, 3.0 or 4.8 GB for 64%, 35% or 15% more time.
  (2026-12-06)
- **A heap against its live data.** Over the runs of seven build programs the most found live was 0.2
  to 2.0 GB and the heap three to six times that: `echo` 1.6 GB live, 4.3 GB marked at the last
  collection, 9.8 GB of heap. (2026-12-06)
- **The Rust evaluator with `panic = "abort"`**: 15 to 21% less time — a loader's start 32 to 25 s,
  the loader's emit 177 to 151. `lto` and `codegen-units = 1` alone change nothing; a build guided by a
  profile 24.0 s against 24.6. (2026-12-09)
- **Linking a program for the evaluator in shard.** Native 4.4 ms at 1,000 functions, 24 ms at 5,000,
  an invocation 0.02 ms; bootstrap 33 ms and 0.1 ms. One step of a tactic library: 1.3 ms the link,
  2.5 the run.
- **Compiled `ev`, functions of more than six parameters**: 2.5 GB of stack on K's `nested_test`; else
  12 MB.
- **The formatter.** 591 sources in 3.8 s, a 26 MB file in 9.2 s. The gated tree reformatted at 100
  columns grew by 40%, and by 78% at 80 columns and one argument a line.

### K and the proof steps

- **Budgets.** K, a declaration: 10⁸ ticks, depth 8,192; one evaluator-run proof as a single theorem
  elaborated in 365 s and was refused `exhausted`. Proof steps: `reduce` 2,000 rewrites and 64
  unfoldings, `simp_only` 256 rewrites, `arith` 512 derived rows, 1,024 template instances a load. The
  longest run met was 906 rewrites.
- **K evaluating a closed call through a measured definition by `rfl`** (a probe): depth 40 in 2.4 s,
  200 in 7.8 s, 1,000 over 120 s, 4,000 `unify_exhausted`. A closed example at program size is a test
  on the binary.
- **Sharing.** With ids, cached hashes and memo tables the export's first chunks check in 7.8 to
  18.6 s each, flat in the DAG's size, where as plain trees the time climbed to 118. The proof of 906
  rewrites was 4.05 million nodes as a tree and 50 thousand distinct; each structure built once at
  K's raw entry took its load from 8.3 GB to 3.3. Two equal terms compared as trees cost a function of
  40 nested lets 110 s; with the pairs found equal kept, 640 lets are 6.6 ×10⁹ instructions.
- **A case step at an open discriminant**: forced, ten minutes and 69 GB; waiting, 15 s.
- **A closed fuel under a constructor match.** While K took a pair apart as the projections of its
  unfolding, a file of 24 lines cost the square of the fuel and more: 13.5 s at 256 over a load of
  2.5, and stopped at 24.4 GB at 1,024. With the projections of the call as written it loads in 2.3 s
  at either. A definition of the shape a group has was free of the cost too (2.3 s), and would have
  restated 278 obligations of 174 functions. (2026-11-21)
- **A proof of many statements.** One nested proof costs K about the square of its length — 40
  statements 1 s, 80 3 s, 120 7 s and 1.7 GB —, and nearly the cube where each value is built on the
  one before: 160 statements 346 s and 34 GB. Cut into lemmas of eight statements over the locals as
  variables it is linear: 40 statements 2.3 ×10⁹ instructions, 160 6.8, 640 29. The cut is what makes
  a long function affordable, not a faster checker. (2026-11-26 and 27)
- **A proof written out as text, replayed.** The elaborator's passes go over the unknowns still open:
  1.42 MB of proof text costs 46 ×10⁹ instructions, for 230 where they went over every one ever made,
  the square of a proof's size; K accepts the largest of its terms, 0.7 MB of text, in 0.2 s. Not
  measured: a long script of steps, and the writing of the text. (2026-12-22)
- **Stored proofs against proofs made again.** Three proofs replayed from their sidecars add 0.4 s to
  a load of 7.4 s, and made again add 2.0 and give the same bytes. (The trial below)

### Two readings, two engines

- **The checked load and the reading of programs alone** (`load --both`). Over what the examples, the
  library, the formatter and the model the tree then had wrote, 473 functions, 65 lifted lambdas and 12
  supplied `realize` bodies: each one text both ways. Over the pins' 341, 340, and one the classifier
  does not read (a package's field at its constant). K's directory: 5,580 programs, none differing.
- **An instance of a template read from its source against the erasure of the elaborated body**: 110
  read both ways, none differing; not compared, six of templates that take a package. A wrong rule
  planted in the classifier or in the Rust reader is seen in the dumps' lines. (2026-12-13)
- **The Rust reader against the loader's program.** Every toolchain root's text is the loader's
  (`parity_test.sh`, 32 closures, 191,846 declarations, 2026-12-21). Over the 59 roots of the
  examples, the library, the formatter and the model the tree then had, measured once: 501 lines the
  same, none different, 272 functions not read, most of them instances, lifted lambdas and their
  callers; 51 of the roots read whole.

### The gate and the pipeline

- **The check of the toolchain's sources** (`toolchain_check.sh`): 32 roots, nothing refused, 191,771
  declarations (2026-12-20). 854 s here with other work beside it (2026-12-13); on the runner 3,396
  and 4,024 s,
  where every load checks every proof of Init it names (2026-12-21).
- **The loader pins** (the loader's own test cases in one process): on the binaries 153 s
  (2026-12-13); on the bootstrap, on the runner, 3,495 s, the longest entrypoint of the suite and so
  the length of the `v3` job (2026-12-20).
- **A pipeline's minutes** (#958, alone on the runner, 2026-12-19): 80. `native` 78: the build 634 s,
  the kept checks ended at 1,461 s, the compile sweep 3,077, the check of the toolchain's sources
  2,770, the suite on the binaries 1,787, the byte-tie gate 1,821, the emit tie 266. `v3` 4,163 s;
  `replay` 2,733. With another pipeline's `native` job beside it a `native` of 6,899 s became 10,141
  (#963, #965). Seconds on a shared runner measure no landing.
- **The `native` job's steps side by side.** One after the other a pipeline was 3 h 58 (#898): its
  longest were single processes, the loader pins' harness 3,221 s and the compile step's
  `claim_build.sh` 5,574. With 24 processes to each step at once the 32 cores were asked for too much
  and a process took two to six times its seconds — the suite's entrypoints 52,976 s together where
  the same took 9,091 — (#903); with the steps at 32 between them every gate had ended at 3,693 s into
  the script for 5,462 (#905). (2026-12-09)
- **The suite's longest entrypoints first.** In the list's order the suite took 4,578 s for a longest
  entrypoint of 3,678, the last to end having started 1,157 s in (#907); with the ten longest started
  first 3,690, as long as its longest (#911). (2026-12-09)
- **What pushes change.** Of `compiler`'s 37 code pushes 28 merged `main`, 7 touched the compile step
  alone, 2 other; of `main`'s 37, 23 had no file of the compile step, 11 merged `compiler`, 3 touched
  the compile step alone. So half the passes ran again on files a pipeline had passed. (2026-12-19)
- **A pass on record.** The replay's job is over in 17 s where its record is found, for 3,011 with the
  replay run (#914, #913). The toolchain kept: 179 MB, restored with all 32 binaries at their stamps
  in under a second and the kept checks standing in 18 s. (2026-12-09 and 19)
- **What the replay reads** (`strace`): 81 tracked files, the loader's and K's sources, `init.facts`,
  `rt.h` and four scripts; no document and nothing under `v3/compile/`, but for the build's hash of
  every `.shard`. (2026-12-09)

### The compile system

- **The trial of `COMPILE.md` §5's form**, scratch files outside the repository, no `sorry`. *The
  front step*: that a loop's intermediate code computes its low form is 64 to 87 lines by hand and
  holds no arithmetic fact; one tactic library of 530 lines wrote it for three loops, each accepted at
  the first run. Meaning to low form by hand: 59 lines for a sum of products, 145 for a sum into a
  buffer, whose buffers must lie apart. The two case lemmas of a loop, some 30 lines, and the
  intermediate code were written by hand. *The pass*: six locals in registers, `if`, calls, tail
  calls: 2,060 lines of statements and 2,940 of proof, 14 CPU seconds in K; not in it, loads, stores,
  multiply and a seventh local. *One file*: hand-written code and a compiled module whose `main` calls
  it, proven to exit with 175 for the arguments the file passes, not for all, and exiting so on the
  processor; a changed instruction refused 2 s after the imports. *Pointers*: a linked list summed and
  reversed in place, 2,040 lines; what made it statable is the ranges an object stands in as a value;
  apartness stated pair by pair takes w(n−w) + w(w−1)/2 hypotheses for n objects of which w are
  written.
- **What the processor was made to do.** The files that write give the text and status 0, 74 with the
  output closed, to `/dev/full` and at a pipe nobody reads with the signal ignored, and are ended by
  the kernel at such a pipe otherwise. A short write was made to happen: of 100,000 bytes a pipe that
  does not block took 65,536, and the status was 74. (2026-11-26)
- **A build that is asked to find**, by its parts (`v3/search/test/cost.sh`; function entries). `own`
  15.1 s, 3.14 ×10⁹: loads 8.1, seven questions 5.6, checks 1.4. `up` 76.5 s, 10.67: loads 32.7, its
  questions 11.7, the file's theorem 7.5, the views' checks 21.4. `thrice` 104.2 s, 19.15: loads 41.9,
  seventeen questions 34.1. The lexer 904 s beside other runs and 620 alone, 111.85, 14.3 GB: twenty
  questions 790.7, its loop's tie 681.5 of them. A small program's build is its load and K's checks;
  a large one's is its largest loop. (2026-12-21) The latest counts: `own` 3.10, `up` 8.84, `thrice`
  16.24, the parser 61.99, the lexer that reads a file of any size 107.82. (2026-12-22)

### The search for proofs

- **What the walk's search leaves out**, each with the same lines printed. A lemma that must leave a
  premise at the last level, and a goal that failed once in an attempt: the lexer's searches 1,171 s →
  483, its build 16 min 50 s → 8 min 14 s (2026-12-14). No fact tried on an equation of two different
  numerals, and no lemma with a premise nothing could close: the loop's tie 232.2 ×10⁹ entries →
  149.9, the whole build 255.7 → 169.2 (2026-12-20). A refusal kept a symbol and not a rendered text
  (`proof_quiet`): 172.41 → 113.73, and a hundredth on a small program (2026-12-21).
- **A goal that stands alone closed alone.** Without that control the toolchain's search did a sixth
  to 17.5% more work on the lexer's build than the walk's own loop, a quarter more time; with it 0.3 to
  0.9% more on four programs and 0.4% less on the lexer, the same lines. So the walk's loop was
  deleted, and every line stayed. (2026-12-21)
- **The walk's prover in three files of its own**: every count of function entries the same to the
  digit, on four programs and a wrong claim. (2026-12-21)
- **What a kit costs a small statement.** Three of the compile system's lemmas with the 63 library
  lemmas of the lexer's kit added to their hints: after the lemmas needed, the same ways applied (24,
  15, 11); before them 26, 16 and 13. A lemma whose key does not fit a goal is not tried on it, so a
  kit's cost is in the lemmas that do fit a tie's goals, and no small theorem shows it. (2026-12-21)
- **The lexer's loop under parts of its kit**, 108 lemmas, the claim cut after the loop's tie: 93.83
  ×10⁹ entries. Without the entry's 26, 84.08 (−10.4%); without 13 of the code that writes the tokens
  out, 71.70 (−23.6%); without both 65.33 (−30.4%), the loop 339 s for 499. That a premise guarding a
  lemma was searched too late was tested and is not the cause: 93.86. Not measured: a rule that asks
  whether a lemma which concludes a needed fact could itself apply. (2026-12-21)
- **Lemmas of some ties alone**, on the lexer, as rows of a build program that kept them from the
  loop's tie: 111.85 → 84.09 ×10⁹ (−24.8%), the same 711 lines; on the lexer that reads a file of any
  size 152.14 → 121.28 (−20.3%), the same 889 lines. On programs with no such row two to three parts in
  a hundred thousand more. A module with a build and a kit of its own holds the scope now.
  (2026-12-21)
- **A meaning's test given to arithmetic without a gate**: the lexer 107.56 → 107.82 ×10⁹ (+0.24%),
  the same 889 lines; thirteen programs whose meanings test the same lines, +0.04% at the most; three
  ties whose meaning tests what no instruction compares are filled that were left open. The test handed
  to the search as a goal instead: the thirteen up to +1.44%, and the lexer's loop left open after
  2,107 s where it is filled in 389; with the arithmetic kept outside the search, all filled at twice
  the work (250.94). (2026-12-22)
- **Written proofs found again** (`v3/search/test/refound.sh`). Of 732 written theorems of the compile
  system's libraries, each asked with its file's earlier theorems, the search finds 46. `prove`'s
  engine, on 873 of another closure, 81. On the 506 both were asked: the engine 22, the search 40, 8
  both's. The engine proves none of the search's 21 test theorems. Of the 452 neither finds, 253 apply
  a lemma and also rewrite, unfold or split a case. The engine closes 54 of calc's 100 claims unaided.
  (2026-12-22)
- **The checker beside the judge** (`findproof --both`), with quantified premises, functions run by
  their equations and arithmetic. Of 34 test theorems the judge proves 27, the checker 25, each the
  judge's proof term and none refused; the two it leaves unfold a `def`. Of the 732 written theorems it
  finds 40: 38 of the judge's 46, and two the judge ends its count of 400 steps on. The other 8 of the
  judge's: 2 unfold a `def`, 6 rest on K's own evaluation. Work 23,515,442 function entries for the
  732, six questions ending at the budget of two million each; the run 2 min 36 s. (2026-12-22)
- **What each part of the checker brought and cost.** Plain premises alone 13 of the 732; quantified
  premises 32, for a fifth to a half more work on the chains and up to twice on the compile system's
  lemmas; functions run by their equations 34, a tenth more where no function has one and up to three
  and a half times on those lemmas; arithmetic 40, and nothing neither had found before. (2026-12-22)
- **The checker inside a build**, by a probe, with plain premises only. The lexer asked to find makes
  5,648 searches over a list of 110 lemmas at the median: the judge closes 3,140, 242,568 ways applied
  in 516 s; the checker closes 650 of those and none besides. A search that finds nothing is 11.3 ms,
  one that finds a proof some 230 ms whatever its work, the search library's replay under `ev`; the
  translation of a goal and its list, made again at every search, 11.8 ms at the median. (2026-12-22)
