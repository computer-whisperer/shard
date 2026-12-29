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
- ★ `let` is sequential in terms and programs; not a parallel `let` beside `let*` — a census found
  30,611 `let` groups, 162 with two or more names, none citing an earlier binder: no source differs.
- ★ Type parameters are written `((T Type) …)` binders and universes `NAME.{u}`; not auto-bound
  names or a `universe` line — one binder rule for every form, nothing bound by spelling.
- The unifier takes two applications apart only while one of them holds something to solve; a
  pair with no metavariable goes to K whole (`unify.shard` `unify_struct`); not head first, then
  the arguments — the parts went to K one by one, and two different functions as the heads made
  K refute them equal by unfolding both to the bottom, where the whole pair costs K one
  unfolding: a `rfl` across one unfolding of a function with four more under it doubled its
  file's load (124.5 against 62.2 billion instructions), and costs nothing now. (2026-11-27,
  the same ruling as the comparison's entry under "The checker K".)
- ★ What the inputs leave open is refused with a pointer (`unsolved_implicit`, `unsolved_universe`,
  `instance_needed`); not defaulted — the one default is a numeral's `Nat`. Unification first-order.
- ★ Between data types the only inserted coercion is `Nat` to `Int` (`Int.ofNat`); not coercion
  classes — any other mismatch is `type_mismatch` naming both types, and `Int.toNat` is written.
  (Between `Bool` and propositions there are two more: `LANGUAGE.md`, "Terms".)
- ★ Instances come from a fixed table (`sp_instance`: Init's at `Nat`, `Int`, `Bool`, `List`); not
  instance search — `instance` and `class` are refused, an unsolved one is `instance_needed`.
- A class method under Init's instance (`HAdd.hAdd` at `Nat`) is read as its function by a table
  (`sp_canon`); not by transparency — `rw` and `simp_only` match by structure and need one spelling.
- An operator's type is the expected type, else its first non-numeral operand's; not the first
  operand's alone — `(- 1 2)` at `Int` would be a `Nat` subtraction, coerced.
- ★ `"…"` is a `String` in every file; not list sugar chosen by the expected type — one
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
  function with a hole is defined and theorems name the hole's constant; a build refuses it.
  (Approved 2026-11-26 as "Yes, build provision 2 next", on a lean put as one paragraph: a
  checkpoint.)
- ★ What a tool finds for a function's holes is stored in the file's sidecar and put into the
  function's form by the loader, before either reading of the file sees it (`sidecar.shard`
  `fill_form`: `(hole NAME)` becomes `(hole NAME is CODE)`, which the elaborator and the plain
  reader take for CODE where a hole may stand); the function is then ordinary — defined, built,
  its theorems about the body with the code in it (`LAW.md` §6, 30: "it makes more sense for it
  to emit to a sidecar"). The choices inside that, the agent's, each a checkpoint:
  - One entry a function, `(fill-for FN (fn FP) ((HOLE CODE)…) (measure M…))`; not one a hole —
    the holes of a function are found by one search and code that makes the function call itself
    brings the function's measure, which belongs to no single hole.
  - The key is the fingerprint of the function's form as written; not a key from the elaborated
    type and the declarations it cites, as a proof's is — the reading that builds a program does
    not elaborate, and rule 24 wants both readings to give one program, so the key must be one
    both can compute. What it misses (a callee's change) a theorem about the function catches.
  - The code is put in by marking the form, not by the two readers looking an entry up when they
    meet a hole — the plain reader's functions are measured by the size of the form they are
    given, and code from outside the form has no size relation to it. The marking walk knows no
    grammar, so the mark is a list of four, which is refused wherever it is not a hole (a binder,
    a pattern, a field): a sidecar cannot change what stands outside a hole.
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

## Files, modules and views

- Identity is module path + declared name, with a hash of the checked declaration; not the source
  text — layout, comments and form order change nothing; moving a file changes the identity.
- ★ Init's declarations keep their bare names; a native file cannot add to Init's namespace —
  `List.foo` in `std/list.shard` is `std.list.List.foo`; an Init constant's very name: `name_taken`.
- `import` opens nothing and `use PREFIX` opens; one mechanism for modules and namespaces — both
  are name prefixes. A citation under two opened prefixes is an error naming both, never a choice.
- ★ A citation that two visible names answer is refused naming both (`ambiguous_name`), a file's
  own name against a name of Init under an opened namespace included; not precedence for the
  file's own module, over Init or over anything — an upgrade of Init can then refuse a file that
  did not change, and the file is renamed or opens the namespace by name (`LAW.md` §6, 11).
- ★ LEAN'S LIBRARY IS OPEN IN NO FILE BUT BY ITS LINES (`LAW.md` §6, 66; `LANGUAGE.md`,
  "`Init`"; `scope.shard` `bare_cited`). A name of it is cited in full, `Init.NAME`, from
  any file, or bare under a `use` of `Init`, `(use Init Nat List)` or `(use Init)`; the
  language's own forms name Lean's constants by identity and turn on no line. As first
  built every file saw all of Lean's library with every name open, "the implicit
  `(use Init)`": so the library's text could not be named `String` nor a character type
  `Char`, the words being taken in every file, and the agent had worked round it with
  `Text` and a proposed `Rune` — the owner: "I don't want odd artifacts from this migration
  to make the long-term shard design uglier." Turned down by the owner, both the agent's
  leans: precedence, the nearest scope winning with Lean's library outermost (ruling 11
  stands: two visible names with one spelling are refused, never chosen between); and a
  prelude, the library's `String` and `Char` open in every file with no line ("I would
  lean towards explicit behavior here"). Chosen by the owner between two put: EXACT lists,
  the first components a file cites and no others, against one whole `(use Init)` a file
  — a file that opens all of Lean's library beside the library's own `String` would
  collide and have to cite one in full —; and what a tool writes cites Lean's library in
  full, so that it turns on no file's lines. The agent's, in building it:
  - NO IMPORT LINE. `(import Init)` is refused, as it was, with a sentence that says what
    to write. The library is no file; the language's forms are defined on it; and a tool's
    source must be able to name it in a file that opens nothing. Not visibility by an
    import, which was built first and taken back: `(= a b)` then failed in a file that
    opened `Nat` alone, and a derived function could cite nothing in a file with no line.
    A departure from the owner's words ("import and use lines") and from the agent's own
    ("`(import Init)`, a bare word"), said to the owner, who let it stand: "We can skip
    the (import Init)".
  - `(use Nat)` OPENS LEAN'S NAMESPACE AS `(use Init.Nat)` DOES, a Lean name having no
    prefix in K; not refused in favour of the `Init.` spelling alone, the agent's lean —
    the owner: "(use Nat) is fine for now."
  - The rule stands in ONE place a reading, and the mode nowhere: the candidates of a
    citation (`scope_keyed`) hold the name as written only where it is no declaration
    imported from Init; the program table's flat mirror (`etable.shard`
    `cited_in_scope`) and the Rust reader (`rank_lean`) the same; the built-in `Nat` and
    `Int` are written bare only where open (`classify.shard` `type_ident`). An operator's
    constant is cited by identity (`elab.shard` `elab_known`): it had gone through the
    file's scope, which nothing showed while every name was open.
  - WHAT A NAME THAT REACHES NOTHING DOES. Two independent probes of the Rust reader against
    the loader (about 500 cases each round, kept outside the tree) found that an unopened
    name could change a file's meaning with no word said, and three places were made
    refusals for it, in the three readings alike: a DOTTED name in a pattern that is no
    constructor in scope — it had been the pattern's variable, matching anything —, the
    last row of a numeral match and an erased field's name among them (`pattern_name`); a
    `let`'s stated type that stops at a type of Lean's library the file has not open — it
    had been passed over and the binding read at its value's type (`unknown_type`; a name
    that is nothing at all is passed over still, `OPEN.md` §1); and a function of Lean's
    library that a library gives a program to, which had been taken bare with no open
    because the program's table registers it under the library's module: a name is
    Lean's by its identity (`scope.shard` `lean_named`; the Rust reader's `k_lean`). Not
    left to the migration's comparison of a file's records before and after: a function
    that becomes a program with no definition, or a program that computes otherwise,
    shows in no record of a file whose functions were programs already.
  - WHAT A TOOL WRITES CITES LEAN'S LIBRARY IN FULL through one function (`scope.shard`
    `cite_full`): the cells of a `(list …)` in the typed reading, a measure's pair, a term
    written out to be kept, the scripts the proof engine
    writes and the code a search finds (`engine.shard` `cite`; `code.shard` `code_full`, a
    pass over the written tree: a code's variable is one word, so every dotted symbol that
    is a declaration of Lean's library is one). `(list …)` in the reading of
    programs takes Lean's `List` by identity where the file's scope has none. Found by the
    third probe, after the engine had been left for later: in a file read by its lines
    `prove` no longer found a proof that needs a lemma of Lean's the file had not opened.
    The same was then found OUTSIDE the toolchain, in what writes source through a claim's
    or a consumer's scope: the compile step's prover (`v3/compile/walk.shard` — the two
    lemmas of a settled test and `False.elim` —, `stop_walk.shard`, the forms of the module
    `claim_build.shard` makes in memory) and two tactic libraries
    (`v3/examples/tactic/bool_split.shard`, `v3/models/x86/derive.shard`), each of which
    now writes `Init.NAME`. A name such code COMPARES with a checked term's head is K's
    name and stays as it is.
  - A SPELLING ALONE REACHES NOTHING OF LEAN'S LIBRARY. Two places still went by the
    spelling of a name and not by the file's lines, and both showed the day the library's
    text took Lean's own words (`String.append` under `std.string`). (1) A file's demand
    of the export took each of its tokens under every candidate of resolution, the name
    as written among them, so a token that merely spelled a declaration of Lean's fetched
    it: every file that joined two texts brought Lean's `String.append` and its byte
    arrays into the load, and the table of what the toolchain cites of Lean's library
    grew by Lean's text again. Now a token is fetched only as the names of Lean's library
    it can be in that file — under an opened prefix, an open of `Init` among them, or in
    full — (`scope.shard` `lean_candidates`; `loader.shard` `init_demand`), and a token
    that spells a declaration of the export is NOTED with its ordinal and not fetched
    (`init_spelled`). Noted, not dropped: every decision that asks whether a name is
    Lean's — the bare candidate of a citation, a refusal's hint, a `let`'s stated type, a
    primitive's head — answers as it did; not the narrowing alone, under which those
    would have turned on what else a load had fetched. (2) A proof step's names
    (`(unfold NAME…)`, a `reduce`'s kept names) were read through `cite_full`, a change
    made with the rule on the wrong side: it read an author's citation as Lean's wherever
    Lean declares that spelling, lines or none. They are read as written
    (`tactic.shard` `resolve_consts`); no source and no sidecar of the tree had such a
    step at an unopened name of Lean's.
  - AN INDUCTIVE DOES NOT WIN OVER A VIEW'S TYPE OF ITS SPELLING. In a function's
    signature and a `type`'s fields, of two hits the one that is an inductive is taken —
    a `type` whose constructor bears its name opens both —, and so a view's `sig type`
    lost to an inductive of the same spelling with no word said. Nothing met it while the
    library's text was `Text`; named `String`, a file that opened the module and Lean's
    `String` both read `String` in a signature as Lean's (found by the probe of the
    rename). Where the other hit is itself a type that is no inductive — a constant with
    no value whose type ends in a sort: a `sig type`, an axiom into a sort — the two are
    `ambiguous_type`, in the loader's two readings and in the Rust reader (`scope.shard`
    `is_opaque_type`; pin `string_both`). Not the library's type preferred, which is the
    precedence ruling 11 turns down; and not "a type wins over what is none", built first
    and taken back on a second probe: it made a view's type win silently over a
    definition that stands for a type, and over another type's constructor, and the
    readers part where three hits meet. Every other pair is decided as it was.
  - THE RUST READER READS SOURCE TEXT BY A READER OF ITS OWN
    (`rust_bootstrap/src/plain/sexpr.rs`), the twin of `ast/sexpr.shard` function for
    function, over a file's bytes: the language's whitespace and delimiters, numerals of
    any size, its string escapes, a universe list kept on its symbol, and its refusals
    with the byte where reading stopped. Chosen because every difference between a
    borrowed parser's dialect and the language's is a place where the trusted reader
    reads another program than the loader does, and each had been found only by a probe:
    a universe list and the tail of a dotted pair dropped, so that `(use Init.{1})` and
    `(use Init . Nat)` opened all of Lean's library; `\x41;` one byte where the language
    reads two, and `\u{…}` a parse error of the whole closure; a quote, `#t`, `+5`, a
    bracket read as something other than a symbol; a byte from 128 up with no place in a
    string; a file refused for a byte of a comment. A symbol with a universe list is no
    plain symbol to the code that reads programs, which so has no reading of it, as the
    loader has none (`classify.shard`: a program takes no universe arguments); an item
    of a `use` line that is no symbol, and a prefix that is no name, are refused where the
    line is read. Turned down: the host parser — the crate `lexpr`, a Scheme reader —
    behind a pass over the text that rewrote and refused what that parser would misread:
    built first, five refusals deep after three probes, with a word of the reader's own
    (`__big`, an integer past the parser's range) that no source could then write, and no
    place for a string that is no UTF-8. And the narrow mend, strings alone decoded
    inside that pass and spelled again for the parser: a second such word, and every
    other difference left. The owner's release named the string escapes (`LAW.md` §6,
    66); that the whole parser went is the agent's, reported as wider than the words.
    Not the shard text in one place, which changes no verdict: a `\u{…}` escape from
    U+400000 up (`OPEN.md` §1). What two probes by agents that did not write it found
    ABOVE the tokens, once a universe list was no longer dropped, and what was done: a
    declaration of the logic is named `NAME` or `NAME.{u…}` as the logic's reader names
    it (`read_head`), a structure so named implementing no `sig type` of its view, as
    the loader's `form_name` has it; a term and a pattern say `bad_universe_suffix`; a
    type's parameters are names and its constructors lists, or the type has no reading
    and opens no name; an import is its path alone; a top-level tree that is no list
    headed by a word refuses the closure; and two aborts on a malformed `type` and
    `record` are refusals. Each makes the reader stricter where the loader refuses; what
    the loader refuses and the reader still passes over is `OPEN.md` §1's.
  - A LINE NAMES WHAT ITS FILE CITES, AND NOTHING FOR THE PROOFS KEPT BESIDE IT. The
    conversion's first cut gave a claim's line the names its kept proofs cite as well: 428
    items in 39 files stood for stored text alone — an author's line serving a tool's
    text —, and they hid that the prover itself wrote Lean's names bare. Instead all 38
    files of kept proofs were removed and FILLED from nothing after the lines were
    written (`v3/compile/fill.sh all`: 35 proofs found for the six directories, the
    sweep's 3,438 checks; 50 minutes), which is also the check that the walk still finds
    every one of them in a claim read by its lines. A kept proof is written in its claim's
    scope as that stands (`term_source`: the short spelling that reads back there), so it
    cites bare what the claim's own line opens and in full, `Init.NAME`, everything else
    of Lean's library: no item of a line is there for it. What remains is what a module's
    line already had (`LANGUAGE.md`, `use`): a line that later loses a name a kept proof
    cites bare fails that proof's replay, loudly, and the module is filled again. Not
    Lean's names in full throughout a kept term, which `term_source` could be made to
    write: the text would still turn on the claim's other `use` lines, by which it
    spells every name of the load's own, and nobody asks for it. The two sidecars a
    test compares with what a tactic library writes were written again by `prove`
    (`examples/tactic/use_split.auto.shard`, `models/x86/buffers_facts.auto.shard`), as
    `examples/auto/descent.auto.shard` and `v3/search/test/expected*.txt` had been.
    A sidecar's names still count as its file's own, as before.
  - THE SOURCES WERE CONVERTED UNDER A SECOND READING, NOW GONE: a file with no open of
    `Init` was read as every file had been, all of Lean's library open, by its own
    content — `OpenAll Anon` appended to its opens, no flag and no field —, so that files
    could be converted one by one, each checked by an ordinary load; not a flag on the
    commands, which would have gone through the load, every fresh start of one, the view
    and three tools, to be deleted again. Deleted when the last source had its line. What
    its end showed and the conversion's loads had not: the base module's own text
    (`ast/base.shard`, the three bit operators on integers, a module the loader reads
    from a literal) had no line and cited `Int` bare — every checked load that used one
    of the operators failed, a build's read, which never loads the base, did not —; it
    cites Lean's library in full.
  - THE LINES WERE WRITTEN BY A SCRIPT, kept outside the tree: a walk of each source by the
    grammar — a binder, a pattern's variable, a name a proof step introduces and a form's
    keyword are no citations; a pattern's constructor, a `let`'s stated type and a
    `realize`'s target are —, the line put with the file's other `use` lines, 1,006 of
    1,196 sources; 127 cite nothing of Lean's library bare and have none. Held by the
    loader and not by the script: every file's records, its `--dump` and its
    `--unchecked --dump` before and after are the same text (2,195 outputs; a function
    that turns from a definition into a program alone would show there), and of 1,246
    items removed one at a time a load changes for all but 88 — 60 an implementation's
    item that its view's line opens too, the rest loads that end before the citation or
    never read it. The 62 files of pins whose subject is how a name resolves were
    converted by hand, each for what it tests.
  - A `use` LINE'S WORDS CITE NOTHING. The loader collects, before a file's first
    declaration, the names its tokens could cite of Lean's library, and a line's items
    were tokens: `(use Init Eq if_pos)` made a build's read fetch `Eq` and the theorem
    `if_pos`, which only a proof it passes over cites, and the table of Init's facts the
    Rust reader goes by grew by eight lines (`kernel/test/parity_test.sh` failed on it).
    The collection passes a `use` form over (`loader.shard` `form_tokens`); the table
    lost one line instead, Lean's `id`, which no source cites — a binder of that name had
    asked for it while every name was open.
  - AN ITEM NOTHING NEEDS IS REPORTED, so that a line stays exact: `UNUSED M
    use=Init(ITEM)` where no token of the file or of its sidecar's blocks is, under the
    item, a declaration of Lean's library the load holds (`loader.shard` `unused_items`);
    an item that names nothing at all is such an item, and is not refused. By tokens, as
    the report of an unused `use` is: a binder spelled like a declaration can keep an
    item, never drop one. A load that reads programs alone judges none — it fetches
    nothing a proof alone cites, and would report every item a proof needs —, nor one that
    took a proof by a record (`--proved`), for the same reason (found by `proved_test.sh`).
    A token `@NAME` is the name: the report had read it with its mark, and so had the
    older report of an unused `use`. Over the toolchain's own 80 modules the report is
    empty: the script's lines are exact by the loader's judgment, which is not the
    script's.
  - A STATE A PROGRAM STARTS OVER A SESSION OPENS OF LEAN'S LIBRARY WHAT ITS CALLER NAMES
    (`proof_start`; `scope.shard` `VisAll`, which now holds the load's table of Lean's
    names). It had been a scope with everything open and no knowledge of which names
    are Lean's, so `term_source` wrote them bare from it — and a build program puts that
    text into a module it makes in memory (`claim_build.shard`, the file function's term;
    `stop_walk.shard`, the facts of a meaning), where no line opens anything: every claim
    build that writes a file failed once the old reading was gone, and a meaning's facts
    read only because the claims happened to open `List` and `Nat`. Not a line in the
    made module, and not a second spelling mode in `term_source`: the rule a file has is
    the rule a scratch state has, and the text written from a state that opens nothing
    is the one that reads anywhere. A program that wants Lean's names bare in such a
    state gives the empty prefix among its opens.
  - TWO REFUSALS NAMED A SPELLING THE RULE REFUSES and name the full one: a bare `true`
    (`write Init.Bool.true`), and the engines' `tmod` (`Init.Int.tmod`).
  - AN IMPLEMENTATION IS READ AFTER ITS VIEW'S LEADING DIRECTIVES, so what those open is
    open in it, the `use` of `Init` among them: found by the conversion and left as it is,
    the fork being the view's context and then the implementation's text. An implementation's line
    still names what its own text cites; an item it shares with its view is the one kind
    of item whose removal no load shows.
- A `type` opens its constructors for its own file; `(use M)` opens none, `(use M.T)` does — a
  prefix opens only what stands directly under it. An unused `use` is a lint (`UNUSED`), no refusal.
- ★ A hash is a fingerprint, never an authority: it is affine in a literal, so a preimage is one
  subtraction — pins compare declarations structurally, keys only report.
- ★ A consumer of a directory module holds only its view: each `sig fn`, `sig type`, `requirement`
  is a parameter K cannot unfold; not the bodies or `eq_N` — a missing fact is exported, not pried.
- Opacity is by not loading the body into the consumer's environment; not by a name gate — so no
  step (`rfl`, `decide`, `unfold`, `simp_only`) can see across a view, by construction.
- The implementation is checked in a fork with its declarations substituted at the signatures; not
  two same-named declarations with a lookup preference — K holds one declaration per name.
- A file in a directory that has a view is private (`private_module`) and carries the directory's
  path; not a facade of wrappers — a wrapper can lend a function the view's identity, never a type.
- ★ A view's signature may take evidence: a binder whose type is a proposition is part of the
  parameter's type and no part of the program's signature, as a `fn`'s is; not the words and
  their evidence packed into one structure so that a signature names no earlier parameter —
  tried outside the tree (`Two`), it puts a wrapper before every low form and a constructor at
  every call.
- ★ A discharge is of the view's own type, by K: the fork hands K a constant of the parameter's
  type, as the main line holds it, whose value is the implementation's constant. Not the
  program signatures alone — evidence is no part of one —; not the requirement's text read
  again and believed: read under the names the implementation opens, `zero` was another
  constant, the implementation proved another statement and the load recorded the discharge
  (`v3/pins/loader/view_statement`); not a comparison of the two terms by the loader — an id
  and a hash are no authority across two lineages.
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
  on in the linked environment: the theorem that closed it enters there as any constant does,
  K checking the proof where the view's calls are their implementations (`loader.shard`
  `link_proved`). Not as what the proof rested on in the main line. A consumer's function
  defined by a measure has its obligation stated over the calls its recursion stands behind,
  so the main line's account named the view's parameters, and the function — with everything
  that called it — was linked with `params=` not empty: a program on a view could have no
  loop but one over a list it held (pin `view_link_measured`; met at the first driving loop of
  `v3/examples/prover/module_test.shard`). An obligation a fork proved keeps its account: an
  implementation's own proofs are not checked a second time by the link. Where the proof does
  not enter, the main line's account stands and the proof's own `LINK-ERROR` says why.
- The link is asked for (`--link`); not run by every load that checks an implementation — K's
  own directory is a view, and every checked load of the toolchain with it as a root would
  check the toolchain's closure twice.
- ★ A file that an implementation imports and a consumer imports too loads in either order of
  the roots: the main line reads it itself, whether or not the implementation's check read it
  first, and the linked program takes of a check only what the main line lacks. The owner,
  2026-11-28: "as long as
  it doesn't introduce a soundness issue, I think the first suggestion is fine." What a load
  proves does not rest on the two readings agreeing — the link is K's check in one environment,
  which takes a constant from the main line first — and the programs under the file's names
  are the main line's reading in both orders, the one whose constants the main line holds. What
  does rest on it is that the implementation's programs, made against the fork's reading, run
  against the main line's: the loader compares the two modules' hashes after each root and
  refuses a load in which they differ (`module_differs`). That comparison is a fingerprint's:
  it reports a file changed while a load ran, and is no authority (a hash never is). The owner on
  that grade, 2026-11-28: "I think the doubled read with basic hashed validation is fine for
  now." — not the two readings' programs compared structurally, which would be an authority and
  needs an equality on program terms with some twenty descents proven. THE PROGRAMS ARE
  COMPARED TOO, SINCE 2026-12-28 (the entry "ONE IDENTITY, ONE PROGRAM, WHERE TWO LINES ARE
  JOINED", below): the owner's condition was "as long as it doesn't introduce a soundness
  issue", and one was found — not of a file read twice, which the hashes cover, but of two
  FILES that bring one identity, which no hash of a module sees. The hashes stay. Not an
  order the callers of the loader must know (consumers first, a directory before the
  directories whose implementations import its view) — a builder made for a project gives a
  directory and its consumers to one load, and the rule was learned by a refusal
  (`duplicate_name`) that named neither; not the fork's reading kept and the main line's
  skipped — the link reads the main line's constant, and the program would be the other
  reading's; not every file an implementation imports read once more by the main line when
  the check ends — the files checked twice in every load of a directory, not in one order alone.
- ★ ONE IDENTITY, ONE PROGRAM, WHERE TWO LINES ARE JOINED (2026-12-28; `v3/ast/prog.shard`
  `edecl_same`, `v3/meta/etable.shard` `es_clashes`, `v3/meta/loader.shard` `forks_agree`;
  `LANGUAGE.md`, "One identity, one program"). Found by the independent probe of the Rust
  reader's edit for the text on the byte array, and older than it: the linked program took
  of an implementation's check what the main line lacked and DROPPED a declaration whose
  identity the main line held, on the ground that it was the same file read twice. Nothing
  held it to that. `a.shard` declaring `b.f` and `a/b.shard` declaring `f` are one identity;
  with one read by a consumer and the other only by an implementation linked by reach, the
  load that checks exited 0, the implementation's requirement stood proven of its own
  function, and the run answered with the consumer's (22 where the requirement says 21). A
  consumer's `std.shard` could so replace a function inside a library module. Chosen: the
  PROGRAMS two lines hold under one identity are compared term for term, every name in
  full, where the lines are joined, and a difference is an error of the load
  (`duplicate_name`) — rule 19's identity, the name with the content. Because the fault is
  in what RUNS: K's own join of theorems takes one constant a name and was never wrong.
  Turned down: the modules' names compared, an identity refused where two modules
  registered it — one module path can be two files, `w.shard` and the directory `w`, and a
  name says nothing of what stands under it; the dump's text compared, as a kept
  check's two readings are — a projection, names by their last component; the modules'
  hashes — they hold what K accepted and nothing of a function read as a program alone;
  the refusal made in the Rust reader too — it refuses nothing the loader refuses, the
  loader is the gate, and the reader is trusted code left as it was (`OPEN.md` §1). The
  agent's, and reported: that a constant of Lean's library which two files each REALIZE is
  no error — each realization is held to the constant by K where the load checks, and an
  implementation's own realization must not break a consumer that cannot see it (rule 18)
  —; that a function stands under a view's sig only from the CHECK of that view, and not
  by where it is written — the mend as first built took any function registered under the
  view's module or below it, and an independent probe ran three loads through that: a file
  `w.shard` beside the directory `w`, a file of the view's directory read as a root, and
  one read by a nested directory's check —, and a second round found that two views can
  state one sig identity, which reads as one sig and is two —; that every identity a
  declaration registers is compared, a type's constructors with its name; that the
  measure clause and a numeral's kind are outside the comparison; and that two files which
  bring one identity with the SAME program are not refused across lines, where one line
  refuses the second (nothing runs otherwise than proven; `OPEN.md` §1). Cost: every
  declaration two lines both hold is walked once after each root of a load that checked an
  implementation.
- ★ THE TABLE A CONSUMER IS READ AGAINST HOLDS NO IMPLEMENTATION (2026-12-23;
  `v3/meta/loader.shard` `Load.impls`, `ld_took`, `ld_linked`). The end of an implementation's
  check had put its programs into the load's one table of programs, so whatever the main line
  read after a directory's check was read against the implementation: a function over the
  module's opaque type was a program with no definition and nothing said so
  (`no_l_identity`), a consumer could call a function the view does not show
  (`no_l_meaning`, exit 0), and the reading of programs alone let it take the opaque type
  apart by its constructor. No theorem was touched — K's environment on the main line never
  held an implementation —; what did not hold was rule 18 for programs, in one order, and
  the entry above, that no caller of the loader need know an order. Put to the owner as
  three options, and: "go ahead with option 1 for the fix". So the table holds what the
  load's own line declared — of a directory module its view —, each check's programs are
  held beside it (a fork's declarations, a kept check's in its record's order), and the
  LINKED table is made where a program leaves the load: run, valued, printed, emitted,
  searched, a tactic library's function called. A fork carries the programs taken before its
  fork point, so a tactic run inside an implementation is linked as it was. Not each reader
  of the table taught to ask K whether a name is a parameter (option 2): a gate by name in
  every reader, which the next reader forgets. Not the order left and documented (option 3),
  nor the roots sorted or every check put off to the load's end: a program that holds
  readings checks a directory when it chooses to (`check_open`). With it went what a merge
  into the read table had needed: the declarations a merge left under a module dropped
  before the main line read that module itself (`ld_before_module`, `es_forget_module`),
  and the table's count of dropped declarations. A `bin`'s roster and its check of the
  World's use follow calls in the table the file is read against, so they stop at a view's
  `sig fn` in both orders now, as they did in every build. Not cached: the linked table is
  made at each taking, of the load as it then stands — a table kept would have to be kept
  right through every later declaration. Pins: `v3/pins/loader/view_order_type` and five on
  its files, each case in both orders; `plain_test.sh` holds the two orders' programs to
  one text, the Rust reader's, under both loads. With it the one order of roots that had
  refused the toolchain's own tree loads clean (`load … v3/kernel/k v3/meta`, no client
  first). Measured (instructions, the binaries before and after): the claim build of
  `twice` 2,157.1 and 2,158.3 ×10⁹, of `up` 2,174.1 and 2,175.3 — each takes a value of
  its session a few times —; the view client's test (`module_test`) 23.61 and 23.71.
- K's seal is the directory `kernel/k` behind one view; not a view over the environment type —
  exporting the operations that build environments lets a forged one in through the API.
- An `axiom` is admitted only under `(trusts NAME)` in its own file and is a declared parameter
  every dependent is conditional on; not a load-wide trust list.
- ★ `sorry` admits nothing: the theorem is `PENDING` and citing it is refused
  (`pending_obligation`); not an axiom that lets dependents check.
- A type a view keeps opaque is implemented by a `type` or by a `structure` (2026-12-22),
  and the structure is how such a type holds an INVARIANT: a `type`'s fields are data by
  position, and a proof about a field needs the field's name. Not the structure declared
  in the view in full, which a view may hold: a consumer would then take a value apart,
  and what the type is made of — a byte's type, a list or some later buffer — would be
  every consumer's to depend on; behind a `sig type` a consumer has the view's functions
  and requirements and nothing else (rule 18). The structure stands under the parameter
  AT ITS FORM, as a `type` does (`v3/meta/loader.shard` `impl_struct_enter`): the form's
  name is scanned as a citation is, which enters it in the table of program types, and
  one that is no such type — a field of it a function — is `impl_type`. Not on its first
  citation, as a structure enters that table anywhere else, and as this was first built:
  what stands under a parameter would then turn on whether a later form of the
  implementation happens to name it, and the Rust reader, which has one table for a
  closure where the loader has a fork an implementation, took a citation from any module
  for one — a `type` line where the loader printed the parameter's (found by the review
  of that reader's change, before it was pushed). For the scan to enter it, the test for
  "a type a program holds" reads a view's `sig type` as no information
  (`v3/meta/erase.shard` `es_info_ind`): right in the fork, where the environment holds
  the structure under the parameter's name, and in a consumer, where it holds the
  parameter. The consumer: the library's text, the first of its modules (`LAW.md` §6,
  64). Pins `view_invariant`, `view_type_no_program`. Measured (the loader's binary before
  and after the three changes of this day to views): a checked load of `calc` 14.8567 and
  14.8567 ×10⁹ instructions, 345,776,461 and 345,778,929 function entries; the reading of
  the loader's own sources as programs 20.3720 and 20.3723 ×10⁹, 472,921,110 and
  472,944,142; the same records.
- A load that reads programs alone passes over the proof of a view's requirement
  (2026-12-22; `DISCHARGE NAME unchecked`), as it passes a theorem's. It had RUN the proof,
  with the module's functions programs alone there, so one that unfolds a function or
  closes by computation failed (`unfold_stuck`, `rfl_failed`) and the load with it; no
  view a build links stated a requirement, so nothing had met it. Not the proof run where
  it happens to go through: a build omits what its check checks (`LAW.md` §6, 43), and a
  proof that passes or fails by what the reading left undefined says nothing.
- The Rust reader reads a call of a view's function by the SIGNATURE's own binders
  (2026-12-22; `plain/read.rs`): which arguments a call writes, and which of them are
  evidence and no part of the program. It had those from the implementation's `fn` alone,
  whose signature it reads after the consumer's body, and so read the evidence as a
  program (`unknown_head`) where the loader's two readings drop it. And a structure
  declared under the name of its view's `sig type` takes the parameter's place where it
  is declared (`plain/structure.rs` `implement`, called after a file's declarations),
  the loader's rule above. Trusted code (`LAW.md` §4): some twenty lines, two unit tests
  — the first fails without the signature's flags —, the pins in `plain_test.sh`, and a
  review by an agent that did not write them: of 112 closures it wrote, the three
  readings agree on every one the checking load accepts but twelve, each a difference
  that stood before the change (`OPEN.md` §1: a view function's type parameter; evidence
  handed to a function of the load under a build's read; a connective at a binder of a
  signature K does not hold). On closures the loader REFUSES the reader goes on reading
  more than it did — it refuses nothing, and a view with evidence was simply unread
  before.
- A load that reads programs alone finds the program of a definition of the LOAD itself
  that a `realize` gave it, and passes over the proof of an obligation written in an
  implementation's file (2026-12-22; `v3/meta/loader.shard` `realize_head`, `impl_decl`).
  The first: a realized constant was entered as a function head only by the pass before a
  file's forms, which reads the environment as it stood before the file's first
  declaration, so a caller of the file's own realized definition — or, in an
  implementation, of the view's — was `no_realization`; it is entered at the `realize`, as
  the load that checks enters it, and a caller above the `realize` is refused in both. The
  second: an implementation's `fulfills` that names no requirement was looked up among the
  obligations of its measured functions, of which a load that reads programs alone states
  none (`fulfills_unknown`); it is passed over, as in a plain file. Neither had a consumer
  before the library's text: K's and the facilities' directories keep their functions in
  private files, where a `fulfills` was already passed over. Pins:
  `v3/pins/readings/realize_own.shard` and `v3/pins/loader/view_fulfills_obligation`, read
  both ways by `plain_test.sh`. Measured, the loader's binary before and after: a checked
  load of `calc` 14.8567 and 14.8567 ×10⁹ instructions, 345,778,929 function entries both
  times; the reading of the loader's own sources as programs 20.3723 and 20.3742 ×10⁹,
  472,944,142 and 472,952,382.
- THE LIBRARY'S TEXT IS A MODULE BEHIND A VIEW (2026-12-22; `v3/std/string`; `LAW.md` §6, 61
  and 64), the first of the library's. Ruled: the type is the library's own; what its
  assertion says is the library's own definition of well-formed UTF-8; the library's work
  stands in modules. The agent's, each cheap to change while nothing but an example is on
  it:
  - `String` is OPAQUE in the view and a structure in the implementation, the evidence a
    field (the entry above). A consumer has `String.toUTF8`, `String.valid`, `String.ext` and
    each function's requirement.
  - The definition is an inductive predicate on a list of bytes, `Utf8`, a rule for each
    length of a character, its premises the tests of Unicode's table 3-7 written as `Bool`
    functions K evaluates. The decision `utf8_ok` is a separate definition of the view,
    proven sound and complete in the implementation — its yes is the definition's, and it
    says yes on every list the definition holds, a first byte passing one of its tests
    alone —; a text's field is `Utf8 bytes` and not `utf8_ok bytes = true` — the owner's
    "first wording".
  - A byte is a `Nat`. Not Lean's `UInt8` — a bit vector over `Fin`, which would bring
    Lean's byte and array types into the module's own files and into every proof about a
    byte —; not an `Int`. The definition's rules bound every byte of a text below 245, so
    no separate range is carried. A byte runs as a number on both engines either way.
    (This holds of the DEFINITION still: `Utf8` is stated of numbers. What a text hands
    out is a run of the library's bytes, a `ByteArray`, and the definition is held of
    that run's numbers: "A text is a run of the library's bytes", below.)
  - The decision walks a byte a step and counts the bytes of a tested character still to
    pass (`utf8_go`), its look-ahead in three definitions that do not recurse. Not the
    obvious form — match the first byte, then one to three more, and go on with what is
    left —: a definition whose row tests and then matches deeper is given no equation for
    that row (`OPEN.md` §1), and no proof could step it.
  - Of bytes written out a consumer has the evidence by K's evaluation of the decision:
    `(utf8_ok_sound BYTES (Eq.refl Bool.true))`. That is the form a literal is to have
    (ruling 61's third step); nothing writes it for an author yet, and the example makes
    most of its texts from Init's `String` literals through `String.fromUTF8?`.
  - The view's definitions get their programs by a `realize` in the implementation, each
    with the definition's own body — a view holds no `fn`, and a `def` has no program.
    The digits' definition matches on its fuel as Lean's `Nat.toDigitsCore` does, which a
    program cannot, so its program is a second function that tests the fuel, held equal
    to it by a theorem.
  - A requirement states what a function answers as an equation over the view's
    definitions and its other functions (`String.take?_is`, `String.dropPrefix?_is`,
    `String.toUTF8_ofNat`), so each function but two is determined by the view and a second
    implementation is held to the same answers. Of `String.splitOn` the view states that
    its pieces with the separator between each two are the text, which fixes no cut, and
    `String.replace` is stated through it: that the cuts are at every place the separator
    stands needs the proof that a separator's bytes stand only where a character begins,
    and nobody needs it. Not one-way facts alone (`fromUTF8?`
    answering only valid bytes), which the function that answers nothing would meet.
  - The names: `String.fromUTF8`, `String.fromUTF8?`, `String.toUTF8`, `String.append`,
    `String.utf8ByteSize` are Lean's words under the library's prefix (rule 17);
    `String.ofNat` and `String.ofInt` where Lean has `Nat.repr` and `Int.repr`, which the
    library cannot bear beside Init's; `String.beq`, since `(= s t)` at this type has no row
    in the table of decisions before the literal's step.
  - The plain file `v3/std/text.shard`, the cuts over Lean's `String`, is deleted in the
    same landing: the module's path is the file's, and nothing but its example was on it.
  Measured (the loader's binary of that day, ×10⁹ instructions and function entries; the
  old file's example against the module's, which does more): a load that checks, Init's
  theorems by statement, 16.75 and 398,564,476, then 15.60 and 357,598,634 — the module's
  directory checked in it; with the link 15.98 —; the consumer alone against the view
  11.02; as a build reads it 11.19, then 11.17; and with every proof of Init checked
  (`--init-whole`, a CI job that found no record) 228.9, then 28.0: the old file's proofs
  named Lean's theory of UTF-8, and the module's name none of it.
- THE LIBRARY'S TEXT IS PROVEN TO BE LEAN'S IN A FILE APART (2026-12-22;
  `v3/std/tie/string.shard`; `LAW.md` §6, 58 and 61). Ruled: the proofs that tie the library to
  Lean stand in files a consumer does not load, and CI checks them. What the file proves:
  Lean's validator of a byte array is the module's decision of its bytes
  (`validateUTF8_eq_utf8_ok`), so the module's definition of well-formed UTF-8 is Lean's
  `ByteArray.IsValidUTF8` (`utf8_iff_isValidUTF8`, of a byte array; of any list of numbers
  `utf8_iff_isValidUTF8_ofNats`: the definition holds it exactly where it goes to a byte
  array and back and that array is valid for Lean); a text is a `String` and a `String` a
  text, each way the other's inverse (`String.toInit`, `String.ofInit`); and made of bytes
  with their evidence, its bytes, joined, measured, compared, decided from bytes, a number's
  and an integer's digits are Lean's `String.fromUTF8`, a `String`'s bytes, `String.append`,
  `String.utf8ByteSize`, equality, `String.fromUTF8?`, `Nat.repr` and `Int.repr`. The seven
  cuts have no tie: a text is cut by functions of the library's own, where Lean's of those
  names go by positions, slices and patterns (ruling 58). The agent's choices:
  - The tie is a CONSUMER of the module: it sees the view, cites its requirements, and the
    link leaves no parameter under its theorems. Not a file inside the module's directory,
    which would see the structure — a tie stated on the view holds of any implementation.
  - It is a plain file under `v3/std/tie/`, and not a module: it holds no function a
    program runs and no file imports it. Ruling 64 is about what a consumer's proof may step
    into; this file has no consumer.
  - Through Lean's VALIDATOR, and not through characters — Lean's definition says "the
    encoding of some list of characters", and going by it means an analysis of the bits of
    an encoded character and of a decoded one, the same work twice. Init proves its
    validator decides its definition (`ByteArray.validateUTF8_eq_true_iff`); the file proves
    the validator to be the module's decision, a Bool against a Bool.
  - Lean's loop and its tests as equations over a byte's number are those `v3/std/utf8.shard`
    already proves for the programs of Lean's functions, and the file imports it; so are a
    few of `string.shard`'s. When those two files go (ruling 61's third step) the theorems
    move into the tie without their `realize`s. Not copied now: the same theorems would stand
    twice until then.
  - A fact of one byte, or of a first byte's class and the six bits after it, is TRIED ON
    EVERY SUCH NUMBER, K running the test (`all_below`, with the theorem that a test true
    below a bound holds of each number below it): that a byte's masked bits say where it
    lies, and that the value Lean assembles of a character's bytes is in range exactly where
    the library's test of its first byte, or of its first two, passes — 32, 1,024 and 512
    cases. Not by
    lemmas on `Nat.land` and case analysis by hand, which is some hundreds of lines for the
    same facts. What makes the cases few: an assembled value is arithmetic on its bytes' low
    bits (a word's `or` of bits that lie apart is their sum — Init's
    `Nat.shiftLeft_add_eq_or_of_lt` —, cited through three lemmas that restate Init's facts
    of a word's operations without its operator classes), and the bits the later bytes add
    cross none of the bounds, each a multiple of 64 or of 4,096.
  - The view gained three requirements for it, proven in the implementation:
    `utf8_two_range`, `utf8_three_range`, `utf8_four_range` — where a first byte lies by the
    test it passes, and that the byte after it goes on a character. Not proven again in the
    tie from the view's definitions: they are facts of the definition any consumer may want,
    and the implementation had most of them for the decision's completeness.
  - What the module's own files cite of Init is tested, not what a load fetches: the
    loader's `--facts` of the directory loaded alone lists every constant of Init its
    sources name, and the gate refuses a row of Lean's text, bytes, words or characters. A
    load reports no list of what it fetched, and a citation is where a fetch begins.
  Measured (×10⁹ instructions and function entries, the loader's binary): the tie with the
  module's directory, checked, 54.82 and 1,116,479,127, with the link 67.72; the directory
  alone 15.08 and 342,918,414; `utf8.shard` alone 19.96; the tie with every proof of Init
  checked (`--init-whole`) 202.5 before its last three theorems. On the bootstrap the tie's
  load is about a minute and a half, and `std_test.sh`'s one load of the library with it
  116 s.
- A VIEW REGISTERS WHAT `=` CALLS AT ITS OWN TYPE (2026-12-22; `v3/meta/loader.shard`
  `load_decl_go`, `view_derived`, `ck_decl`; `LAW.md` §6, 61). Asked why `(= s t)` at two
  texts needs a row by name in the readers of programs, the agent answered that it needs
  none: a test of two values is the call of a decision, found by a row at `Nat`, `Int`,
  `Bool` and `String` and at any other type by an entry of the derivation table, which a
  consumer could already make for a view's `sig type` (`derive_sig`); text had its row
  because the Rust reader reads no entry and a view could hold none. Ruled: "B is the
  direction that looks most reasonable, and if the view cannot hold the registration then
  that is one of the things to be fixed first." So a view holds `(derive TYPE (CAPABILITY by
  NAME)…)`, and every consumer has the entry with the view. Not the row renamed to the
  library's text: a type special by its name in the trusted reader (rule 26). Not `=`
  refused at two texts, `String.beq` written out at some 130 places of the toolchain: `=`
  would then decide numbers and an author's own types and not text. The agent's choices:
  - Only a derivation that GENERATES NOTHING stands in a view, every capability a
    procedure the view names; `(derive T eq)` there is `view_form` as before — a view holds
    no body, and a `sig type` has no constructor to generate from.
  - For a type the view itself DECLARES and no other (`view_derive`): an entry is visible
    wherever its module is, so one for another module's type would reach every consumer of
    this view and meet that type's own entry there (`ambiguous_decision`). A consumer
    registers for any other type itself, as before.
  - In the check of the implementation the registration is read where the view states it,
    the procedure by then the implementation's function, so `=` at the type is that function
    below it inside the module too. Where the implementation made an entry of its own for
    that type and capability — the natural `(type H …) (derive H eq) (fn H.same … (H.decEq
    a b))` — the view's is PASSED OVER there: the implementation's stands inside it and the
    view's for its consumers. Not refused as `derive_duplicate`, which would forbid an
    implementation the generated decision of the very type it exports; and not the view's
    in place of the implementation's, an entry taken back. Any two decisions of one
    proposition are equal, so which of the two a test calls changes no value.
  - Not a rule of names (`=` at `T` calls `T.decEq`): a second way beside the table, and a
    procedure registered `by` has any name.
  - The Rust reader reads an entry (`rust_bootstrap/src/plain/read.rs` `registered`,
    `settle.rs` `cmp_cond`; `Tables::eqs`, `eqs_in_sight`): a derivation whose capabilities
    are all `by` is no longer left unread, its decision of equality is held with the type,
    the registering module and whether an implementation behind a view made it, and `=` at a
    type is the call of the one decision in sight — an implementation's own entry in sight
    of that implementation alone, where it stands in the place of the view's, as in the
    loader's fork. Two in sight is said and not read (`ambiguous_decision`). The row for
    `String` stays first, as in the elaborator. A derivation that generates is unread as
    before. Where it reads LESS than the loader, and says so: a registered decision is
    called only where neither operand is seen at another type (`decision_operands`) — the
    load that checks unifies the two, and the reading by the first operand's type would
    call the decision of another instance (`OPEN.md` §1, a defect of the loader's own
    reading of programs alone, found with this) —; and `=` at a named type with no decision
    in sight is said (`no_decision`), where it had been read as the integers' primitive.
    Found by a probe of the change by an agent that did not write it, before the push:
    ninety-two runs of both readers; as first written the reader called the decision of
    another instance, held an implementation's entry in sight of every consumer, and took an
    integer past its parser's range for a string literal of the file. Pinned:
    `v3/pins/readings/box_eq`, `big_literal.shard` (`plain_test.sh`).
  - The text module states its own: `String.decEq`, the comparison of two texts' bytes with
    what each answer proves, registered in its view (`v3/std/string/mod.req.shard`). No tie
    to Lean's is stated for it: a decision is fixed by its proposition, and the tie holds
    that two texts are equal where their `String`s are.
  Not built with it: the row for `String` out of the three readers, which goes when the
  literal changes (`OPEN.md` §3).
- A STRING LITERAL IS THE LIBRARY'S TEXT (2026-12-23; `LAW.md` §6, 61; `LANGUAGE.md`, "A
  string literal is the library's text"). Ruled: `"…"` is the library's text in every file;
  how its validity is shown, K checks each literal ("1: your lean is fine"); a file that
  holds a literal is given the module's view on demand ("2: your lean is fine"). Built in
  two steps — the machinery behind a flag that no build of the toolchain's sources gave,
  then THE SWITCH, on the owner's "go ahead with option 1 for the fix, then merge, then
  build the switch.": the flag and the old reading gone from the three readers and the
  Rust reader, the toolchain's sources and every file of the tree that holds a literal on
  the library's text. The agent's choices in the machinery:
  - The term is `String.fromUTF8 BYTES EVIDENCE`, the evidence `(utf8_ascii_sound BYTES (Eq.refl
    true))` where every byte is below 128 and `(utf8_ok_sound …)` otherwise. `utf8_ascii` is
    a second decision in the view, written as K evaluates fastest — `List.rec` over the
    bytes, a comparison and a conjunction a byte, nothing carried —, proven to imply the
    definition; the elaborator picks by the bytes, and K checks whichever it picked. Not one
    decision for every literal written so: the general one passes a count along and tests
    three more shapes a byte, and nearly every literal of the toolchain is ASCII.
  - The bytes are built by the elaborator as a term, a cell a byte, and not read as a
    `(list …)`, which counts a level of the elaborator's depth an element.
  - No definition is made for a literal: the list stands in the term twice, as the
    function's argument and in the evidence's type. Not one small definition a literal,
    named by the elaborator, which K would unfold once: it would halve the cost below at the
    price of names no source states; held back until a measurement of the toolchain asks.
  - On demand is an IMPORT THE LOADER WRITES: where a file's forms are read, and an
    implementation's in its check, an `(import "…/std/string")` is put before them, and the
    file sees a name of the system's own (`shard.string`) by which the elaborator and the
    reading of programs know its literals are the library's. Not a second kind of need
    beside the base's: the base is a text the loader holds, the module a directory under the
    root. Asked of every declaration form, a theorem's too in a load that passes proofs
    over and in the Rust reader, so that the three readings hold the same modules; a path
    in an `import` is no literal; the module's own files are never asked.
  - The reading of programs alone and the Rust reader build the program the erasure gives
    of the term, the function's call at the cells — no literal node of the program trees
    stands for it —, and take the function and Init's `List` BY IDENTITY, as the
    elaborator's term has them: as first built the two resolved the spellings
    `std.string.String.fromUTF8` and `List` through the file's scope, and refused the literal of
    a file with a type `List` of its own or a function under that dotted name, which the
    load that checks read (found by the probe of the switch; `v3/pins/readings/
    own_list_text.shard`). A binary computes it once in a run all the same: the back end lifts an
    application with no variable to a function computed once (`lower.shard`, pass K).
  - A file that names the type opens the module itself: the import is given, no name.
  Measured (instructions, the loader's binary, 8,000 bytes of ASCII literals in 200
  functions; the module's directory in each load): a load that checks 26.52·10⁹ against
  15.53 with no literal, 1.37 million a literal byte (1.25 where the same bytes are 40
  literals of 200) — the form written out by hand cost 4.96 million, and Init's `String`
  nothing —; a load that reads programs alone 11.00 against 10.73, 33 thousand a byte, and
  104 thousand more a byte where it prints the program. For the toolchain's own 104 kB of
  literals that is some 7 % on its check (1,989·10⁹) and some 17 % on a build's read of its
  sources (20.4·10⁹), not counting the back end. The stand-in measured before the build
  (one million a byte, a twentieth of the check) held K's evaluation and not the definition
  made of each function around its literal — its equation and its record walk the list
  again.
  The cost was put to the owner as a decision — paid down before the switch or after — and
  answered wider than asked: "Don't worry about the time increases from this. The main point
  is to outline the correct behavior and clean logic, then use compile-time refinement and
  eval-time tricks to buy back speed when it matters. For now, focus on building api
  surfaces that let consumers define their algorithms cleanly." So neither lever — a
  definition a literal, a literal node of the program trees — is built or scheduled.
  The agent's choices in the switch, reported with it:
  - K'S SYMBOL IS ITS TEXT, THE LIBRARY'S (`v3/kernel/sym.shard`): a literal by
    `String.fromUTF8`, bytes from outside by `String.fromUTF8?`, two joined by `String.append`, a
    number's digits by `String.ofNat` and `String.ofInt`, two compared by `String.beq`, the bytes
    read by `String.toUTF8` — a name's hash goes over those naturals and gives the numbers it
    gave. §4's sentence as the owner approved it named the decision, the joining, the digits
    and the comparison; the two it left out — a text made of a literal's bytes, a text's
    bytes read — are added and said.
  - The names are rewritten one for one in every toolchain source (Lean's `String` → the
    library's type, `Init.String.append` → the library's `String.append`, `Nat.repr` →
    `String.ofNat`, `Int.repr` → `String.ofInt`), each file opening the module
    (`(use std.string)`); the helper file's own test of
    integer bytes is `utf8_valid`, where it bore the name of the view's decision.
  - A PROOF THAT COMPUTED A LITERAL'S BYTES CITES A LEMMA: the JSON parser's six, which had
    reduced `(utf8 "…")`, now rewrite by `kernel.util.utf8_lit` — the view's requirement
    `String.toUTF8_fromUTF8` under the helper's conversion. No proof step is taught to
    compute through the module (`LAW.md` §6, 64).
  - No row for `=` at a type by its name is left: `String.decEq` is out of the
    elaborator's table, the classifier's and the Rust reader's, and two texts are compared
    by the decision the view registers.
  - The two files that give Lean's text functions their programs are MOVED WHOLE beside the
    tie (`v3/std/tie/init_string.shard`, `v3/std/tie/init_utf8.shard`), which cites their equations,
    where ruling 61's order had them deleted: taking some fifty equations into the tie as
    plain theorems is proof work with no consumer. A text of Lean's there is built by
    Lean's own functions, a literal being the library's. The two examples that ran Lean's
    text functions are gone (`v3/examples/text/text_main.shard`, `utf8_main.shard`).
  - The table of Init's facts the Rust reader goes by is printed again: 68 rows where it
    had 178, none of Lean's text, bytes, words or characters.
  - `v3/std/bytes.shard` IMPORTS NO MODULE, and a text's bytes for the host are written
    `(Bytes.ofNats (String.toUTF8 s))` where the text is. A `Bytes.ofText` in that file was
    built first and taken out for a reason that is gone: the proof libraries stand above
    the file (`models.x86.word` and everything over it), a file that sees a view had the
    view's parameters in the key of every proof stored for it, and each of the compile
    step's 249 kept proofs was `kept_missing` by it. The key names no parameter a file can
    see any more (Proofs and automation, the key's policy part), so a proof library may
    hold a string literal and see the text module's view at no cost to its stored proofs.
    Where a text's bytes for the host are to be had in one call is put with the text
    module's missing functions (`OPEN.md` §3).
  - THE IMPLEMENTATION IS LINKED BY REACH, as every view's is (the entry below): the view
    is given on demand, and no command names `v3/std/string`. As first built the module's
    directory was named as a root on every command that ran a program, before the file —
    some eighty mentions in twenty-seven scripts —, which the owner turned down.
  Not built: a record of a file's check under `--proved` for a file that holds a literal,
  which sees a view (`OPEN.md` §3).
- THE LIBRARY'S ROOT (2026-12-23; `LAW.md` §6, 61: "For how to find the text module, your
  lean looks reasonable."; `LANGUAGE.md`, `import`). A load whose root holds no `std` — 46
  of the loader's pins hold a string literal and are each a root of their own — is given
  the directory the library is read under (`--std-root`, the view's `session_std_root`, the
  Rust reader's option). The agent's choices inside the lean:
  - It is a MOUNT, not a second root: every path of the load that begins `std/` is asked of
    the host under that directory, at the one place the loader builds a host path
    (`loader.shard` `root_path`) and the one place the Rust reader does (`path_of`). A
    path's spelling, its module's name and its records are the root's own, so a file reads
    the same under either arrangement and no table of the loader knows two roots.
  - With the option, `std/` under the load's own root is not read. Not a list of
    directories tried in order: a file found in two would be chosen by an order (rule 13;
    "no fallback anywhere").
  - The option names the directory that HOLDS `std`, as `--root` does, and not `std`
    itself: what was put to the owner. Not a map from any prefix to a directory: one
    library, and nobody needs a second.
  - A file of the library may be named on a command line, and to the view's `file_open`,
    by the path it has on the host as well as from the root (`named_rel`): a directory
    that is to be checked and linked is otherwise named by a path that does not exist.
    The root is tried first.
  - A load carries it across a kept check's fresh start and from root to root of one
    process (`kc_start`, `ld_reroot`), which the first build did not.
  - Its value is spelled as the root is — a directory under the working directory — and an
    empty, an absolute or a climbing one is REFUSED by both readers, where the first build
    took the loader's habit for a root (a path that does not read is the working directory)
    and the Rust reader's (the host's own reading of the path): found by the probe as
    readings that differed with no error. The Rust reader, which is trusted, now compares a
    file named on its command line by its parts from the working directory, as the loader
    does, and reads under a root so spelled — it had compared the paths as written, so
    that `./v3/x.shard` was outside the root `v3`, and with the option a file under both
    roots could be read as two different modules —; a root that has no such parts, an
    absolute one, it still reads as the host does, which the loader does not (`OPEN.md`
    §1). Not built: a library's root anywhere on the host, which wants the loader's paths
    reworked for the root as well.
  Turned down: the 46 pins moved under the tree's root — the other option put.
- ★ A PROGRAM IS LINKED BY REACH; NOBODY NAMES A DIRECTORY TO RUN ONE (2026-12-24; `LAW.md`
  §6, 61; `LANGUAGE.md`, "Linked by reach"). The owner, of the switch as first built: "A
  custom flag to point the interpreter at the string module specifically is a bit odd, and
  the best comparison I have off the cuff is rust's `core`. Shard does have a degree of
  freedom past that, but we don't want to make everyday use unnecessarily clunky." Put to
  them as one rule for every view, not a rule for text — proving needs only the view; a
  program that leaves a load is linked by what it reaches, each such view's implementation
  checked on its own; naming a directory is the override and no obligation —: "agreed,
  let's push this to both remotes and build it" (a bare assent: a checkpoint). The rule it
  replaces was older than text: an implementation was linked only where its directory was a
  root, and `v3/build.sh` had guessed the roots of a build from three marker functions in
  the Rust reader's dump (`extra_roots`, deleted), where the trusted Rust reader itself
  links every view it loads. The agent's choices in building it:
  - ONE CALL OF THE TOOLCHAIN'S VIEW, `program_linked`, asked before a program leaves; the
    eight places one leaves (`program_text`, `program_c`, `program_run`, `program_value`,
    `tactic_run`, a search's ground) stay pure and link what the session holds by then.
    Not the linking folded into each of them: five signatures would gain a World and a
    session handed back, in files of three owners. The commands ask: `load` (a run: the
    entry; a dump, an emit: every program) and `prove` (the tactic function, at the
    question). NOT `find`: a view's function with no implementation among the roots is an
    unknown it may be asked for (`--hole`), which linking every view would define or, where
    the directory holds no implementation, fail on; its subject's directories are named
    to it as before, the text module's too where a subject makes a text — no subject of the
    tree does.
  - WITHIN REACH is read off the linked table: the functions the entries call and theirs
    (`reach_within`, a definition), and of those the ones the table still holds as a
    view's `sig`. So a view the entry does not reach is not checked — a file that imports
    a large view to prove against it runs without paying for its implementation —, and a
    load that leaves no program reads none. Not every view the load read, which is the
    Rust reader's rule: the two agree where every program is printed (a dump, an emit).
  - THE CHECK IS A KEPT CHECK'S: the fresh start (`kc_start`), the directory its one
    root — under `--kept` the kept check itself, else the same check with no record
    (`own_check`). Nothing new stands between a consumer and an implementation: the load
    rests on it as on a kept check, the modules both read are compared, and THE LINK
    REFUSES SUCH A LOAD (`link_kept`). So K's join of theorems still names its
    directories, and a directory named as a root is still checked in a fork of the load,
    on its consumer's line (`OPEN.md` §1): the compile step's sessions and their kept
    proofs are untouched. Not a named directory checked on its own as well: the link
    would then take an implementation from another lineage of K's environments, which is
    the trust base's and the owner's (`LAW.md` §6, 23 and 40).
  - A `REACH DIR` record, then the check's lines; a check that does not pass is the
    load's failure and nothing runs.
  - A BUILD NAMES NO DIRECTORY: an emit prints every program, its `REACH` lines are the
    directories whose files enter the binary's stamp, and a checked build keeps the
    checks of whatever it links.
  Not built, nobody needing it: a second implementation for a view, named by whoever owns
  a build (`LAW.md` §6, 42, its open point). Turned down with it: a prelude that opens the
  library's names in every file — put to the owner since, and turned down by them (ruling 66).
- A MODULE MADE IN MEMORY IS GIVEN THE TEXT MODULE, AND NO PROGRAM IS ASKED FOR IT
  (2026-12-23; `META.md` §4.2). Forms added to a module a program makes are asked as a
  file's are, and the import goes with the first list that holds a literal (`mod_add`,
  `text_added`). And where a reading a program holds — such a module, a file it opened,
  the check of a directory — stops at that import, the session loads the text module as
  a build does and reads on (`mod_texted`, `ck_texted`; `api.shard` `based`, `checked`):
  the program sees no `Needs` for it, as it sees none for the base, which is what "given
  on demand, as the base is given for a bit operator" promised and what the owner's steer
  asks of a surface. Turned down: the need handed out as any import's, which the first
  build did for a file a program opens — every program that holds a reading would then
  carry a case for a module it never named, and the compile step's build program, which
  passes a need by `need_met`, would fail on a literal among the forms it states. Only the
  import the loader wrote is passed so, known by the name the reading sees and the path; an
  `(import "…/std/string")` an author wrote in a file that holds no literal is a need as
  before.

- THE LIBRARY'S BYTE AND ITS RUN OF BYTES ARE TWO MODULES BEHIND VIEWS (2026-12-28;
  `v3/std/uint`, `v3/std/bytearray`; `LAW.md` §6, 68 and 69). Ruled: the names, `UInt8` and
  `ByteArray`, with the other widths to follow (68); and, each by assent to a stated lean
  (69): a byte has no arithmetic until something needs it, its rule fixed now; a run of
  bytes is opaque; the host hands plain data and the library converts. Put with those as
  the agent's own, "say if any should change", and answered by the same word: a byte is a
  number with its bound and not Lean's bit vector; no operator and no numeral stands at a
  byte; one module for the widths and one for the run. The agent's in building, each cheap
  to change while nothing but an example is on it:
  - `UInt8` is a structure the view states in full, `(toNat Nat) (toNat_lt (< toNat 256))`,
    as `Char` is. Not Lean's form — a structure over a bit vector over a `Fin`: three
    constructions under every proof about a byte, and Lean's `BitVec` and `Fin` in the
    module's files —; not opaque: a scan takes a byte's number at every step, and a type a
    caller takes apart is shared vocabulary. The proof field bears the name of Lean's lemma,
    `UInt8.toNat_lt`; Lean's `UInt8.lt` is the order, so the field is not `lt`.
  - `UInt8.ext` — two bytes of one number are one — where Lean's word is `UInt8.toNat.inj`:
    Lean writes no `ext` for this type and has `Char.ext`, `String.ext` and `ByteArray.ext`,
    which the library's types have under the same names.
  - `UInt8.ofNat` is Lean's, a number modulo 256; `UInt8.ofNat?`, which answers nothing from
    256 up, is the library's own, as `Char.ofNat?` is, stated by the test `(Nat.ble n 255)`.
    `UInt8.compare` is stated on the two numbers by the tests Lean's `compareOfLessAndEq`
    makes.
  - Each width is to be a type of this shape, not one type that takes its width: a program's
    type takes no value as a parameter, and Lean's are separate types too.
  - `ByteArray` is known by the list of its bytes: `ByteArray.toList` and `ByteArray.ofList`
    are each the other's inverse, and every other function has one requirement that gives
    its answer over that list, so each is determined by the view and a second
    implementation — a packed buffer, when the compiler has one (`SHAPE.md` §5) — is held to
    the same answers.
  - The names are Lean's where Lean has the function: `size`, `empty`, `push`, `append`,
    `extract`, `toList`. `ByteArray.ofList` stands for Lean's `List.toByteArray`: a function
    under `List.` in a module of the library would be ambiguous beside every
    `(use Init List)` (ruling 11). `ByteArray.get?`, the byte at an index or nothing, is
    the library's own name: Lean's functions of the type are `get`, which takes evidence,
    and `get!`, and what Lean writes `b[i]?` goes through a class and an instance for
    every type that has `get` — the tie is to `get`, where the index is in range.
    `ByteArray.ofNats` and `ByteArray.toNats` are the library's own, the words the tie's
    helper file has for Lean's type (`v3/std/tie/init_bytes.shard`). `ByteArray.compare` is the library's own —
    Lean's byte array has no order —, over `ByteArray.compareList`, which the view states in
    full. `extract` is stated in the form of Lean's `List.extract`, `(take (- stop start)
    (drop start l))`.
  - What a requirement says of a run of numbers is Lean's `List.map` at the byte's function
    (`ByteArray.toList_ofNats`, `ByteArray.toNats_is`), and the program is that call: the
    library's `List.map` at a lambda that calls the byte's function, a view's function in
    a template's argument.
  - `ByteArray.get?_is` is stated at `List.get?Internal`, the one spelling of a list's
    element a source can write; Lean's lemmas speak of `getElem?`, and a proof about an
    element begins with `List.get?Internal_eq_getElem?`. The requirements spell
    `List.append` where Lean's lemmas say `++`, as the text module's do: a lemma of Lean's
    is restated before `rw` takes it (the tie's `map_app`).
  - The byte array's implementation is a consumer of the byte's view, as any file is: its
    comparison is sound by `UInt8.ext`, and its proofs rest on that view's parameters until
    the link.
  - No engine, no erasure and no reader was edited: a byte is a cell over its number and a
    run a cell over its list, as a file's own structure is. Measured on a trial outside the
    tree, a native binary scanning a file of 2.7 MB: 3.3 times the time and 2.6 times the
    peak memory of the same program on plain lists of integers (0.53 s against 0.16 s) —
    reported, and no reason for a shape (ruling 61). The lever known: a structure of one
    data field run as that field, a general rule in the place of the nine names the
    erasure's table holds; it touches the erasure and the Rust reader, which is trusted, and
    is a step of its own.
  - "A byte is a `Nat`" (the text module's entry above) is set aside for what a text hands
    out when the text is rebuilt on these types; the definition of well-formed UTF-8 stays
    over numbers.
  Turned down with the three leans: Lean's wrapping arithmetic now, with no user (`LAW.md`
  §5); `ByteArray` stated in full as a list of bytes, on which every consumer's proof would
  rest as it does on a list today; host calls declared at the library's types and built by
  the engines — no pass over the bytes at a host call, but an engine would then read
  through a view, against rule 26, and the host would be trusted for a type's invariant.
  THE TWO TYPES ARE PROVEN TO BE LEAN'S IN A FILE APART (`v3/std/tie/bytes.shard`), a
  consumer of the two views that no program's file imports: a byte is Lean's `UInt8` and
  back, the laws by `rfl` — K sees through Lean's bit vector as through the library's
  structure —; `UInt8.ofNat` and `UInt8.compare` are Lean's `UInt8.ofNat` and `compare`; a
  run of bytes is Lean's `ByteArray` and back, Lean's `List.toByteArray` of its bytes; and
  `empty`, `size`, `push`, `append`, `extract`, the list of a run's bytes (against Lean's
  `ByteArray.toList`, a loop by an index) and the byte at an index in range (against Lean's
  `ByteArray.get`) are Lean's. Not tied: `UInt8.ofNat?` and the order of two runs, which
  Lean's library has no function for; the two decisions of equality. A run's numbers are
  tied in the text's tie, which holds Lean's bytes as numbers (the entry below).
- A TEXT IS A RUN OF THE LIBRARY'S BYTES (2026-12-28; `v3/std/string` on `v3/std/bytearray`;
  `LAW.md` §6, 69, its second landing, released as "Go ahead with B"). Agreed with the
  page of ruling 69: `String.toUTF8` answers a `ByteArray`, `String.fromUTF8` and
  `String.fromUTF8?` take one, what well-formed UTF-8 is stays the definition over numbers,
  and a literal keeps its form under a function of its own name. The agent's in building
  it, reported with the build, each cheap to change:
  - THE LITERAL'S FUNCTION IS `String.fromUTF8Nats`: the text of bytes written out as
    numbers with the evidence that they are `Utf8`, stated by
    `(= (ByteArray.toNats (String.toUTF8 (String.fromUTF8Nats bs h))) bs)`. A literal is
    that call at the bytes written and the evidence of the decision K evaluates — the term
    it was, but for the name —, in the elaborator, the reader of programs and the Rust
    reader, the last edited in the one name. Chosen because Lean's word `String.fromUTF8`
    is the function from a byte array with its evidence (rule 17), which the library's
    function of that name now is. Not `String.ofNats`, which reads beside `String.ofNat`,
    a number's digits. Not a literal as `(String.fromUTF8 (ByteArray.ofNats BYTES) …)`: its
    evidence would be of the run's numbers, which K cannot compute through a view's
    functions, and the trusted reader would know two functions by name where it knows one.
  - A REQUIREMENT IS STATED OVER THE BYTE ARRAY'S OWN FUNCTION WHERE IT HAS THE ONE MEANT,
    AND OVER THE NUMBERS ELSEWHERE. Two texts joined are `ByteArray.append` of their bytes,
    a text's size `ByteArray.size`, a cut `ByteArray.extract`, the order
    `ByteArray.compare` — Lean's own statements of those are of the byte array too —; the
    digits, the tests of a prefix and an infix, a text of characters and `String.valid` are
    over `(ByteArray.toNats (String.toUTF8 s))`, the numbers the view's definitions are
    stated of. Not every requirement over the numbers: a cut would then make a run of a
    piece of a list of numbers, where the byte array has the piece. No abbreviation for a
    text's numbers in the view: one spelling, and a view's `def` has no program for a
    consumer.
  - THE BYTE ARRAY'S VIEW STATES WHAT A RUN'S NUMBERS ARE, six laws: a run's numbers make
    the run and the numbers of a run made of numbers are those modulo 256
    (`ofNats_toNats`, `toNats_ofNats`), two runs of the same numbers are one (`ext_nats`),
    the numbers are as many as the bytes (`length_toNats`), and the numbers of two runs
    joined and of a piece cut out are the numbers joined and cut (`toNats_append`,
    `toNats_extract`). Each follows from what the view stated; a consumer cites them
    where it would have derived them (the text module, its tie, the examples).
  - `String.compareBytes` IS GONE from the text's view: `ByteArray.compare` says it.
  - INSIDE, a text is a structure of the run and the proof of its numbers. What is asked
    of the bytes as a run is the byte array's function — joined, the size, a piece cut
    out, equality, the order, the bytes themselves —, the ones K runs most among them;
    what a definition states of numbers — digits written and read, the tests of a prefix,
    the split, a text's characters — runs on the run's numbers and makes a run of
    numbers, a pass over the bytes each way, with one lemma that a `Utf8` list goes to a
    run and back unchanged, each of its numbers below 256. Not a second set of programs
    at the bytes themselves, each proven the definition's: the speed is bought back when
    something needs it (ruling 61's "Don't worry about the time increases"). Measured on
    the dev box, the 64 native entrypoints of the toolchain's tests, their times summed:
    1,389 s before the byte types, 1,753 s with the text on them, a quarter more — a
    text is three cells deep and a cell a byte where it was one cell over a list of
    numbers —; the full replay of Init is ten minutes as it was.
  - NO `Char.ofUInt8`, which the page listed for this landing: nothing calls it until the
    toolchain's raw input is on bytes (the next landing).
  - THE TOOLCHAIN reads a text's bytes as numbers through one function of the helper file
    (`kernel/util.shard` `text_nats`), which the symbol file, the C emitter's mangling and
    the index's row code call, and makes a text of bytes from outside by the byte array's
    `ByteArray.ofNats` before `String.fromUTF8?`: copies, each until the raw input is a run
    of bytes. A program that writes a text hands the host
    `(Bytes.ofNats (ByteArray.toNats (String.toUTF8 s)))`, until the host file is the
    library's.
  - THE TIE (`v3/std/tie/string.shard`, `tie/char.shard`) is restated through the bytes'
    tie: a text is Lean's `String` of `(ByteArray.toInit (String.toUTF8 s))`, a run of the
    library's bytes and Lean's byte array of it have the same numbers
    (`toNats_toInit`), and `String.toInit_fromUTF8Nats` says what a literal is as Lean's
    `String`. Every theorem that was there stands, restated where it named a text's bytes.
- ★ THE SOURCE READER SCANS THE LIBRARY'S BYTES (2026-12-29; `LAW.md` §6, 69, the first
  stage of landing C: `v3/kernel/host.shard`, `v3/kernel/util.shard`, `v3/kernel/sym.shard`,
  `v3/ast/sexpr.shard` and what holds a string token or calls the reader). A file's content
  is a `ByteArray` from the host function that reads it to the reader that scans it, and
  what the reader cuts out is a `ByteArray` (a string token: any bytes) or passes the text
  module's decision (`String.fromUTF8?`: a symbol). The agent's choices, reported: (1) THE
  READER RECURSES ON THE LIST OF BYTES, `(List UInt8)` asked once of the run, and tests a
  byte through its number (`byte_is`, `byte_ws`, `byte_digit`, `byte_hex`) — not on the
  run's NUMBERS (`ByteArray.toNats`), which would have left every function as it stood but
  for `Int` to `Nat`: a pass over the file to make the numbers, a frame of the stack for
  each byte in that pass, and a token made again of numbers that the type no longer knows
  to be bytes. Scanned as bytes a token is the very cells read. (2) THE EXTERNS ARE
  UNCHANGED — the host hands a list of integers, as the design put to the owner said ("as
  now") — and the run is made of that list, and the list of a run, in two functions of the
  helper file, each by an accumulator and one reverse: a file's bytes are more than a
  stack holds frames (a file of 10.5 MB reads on both engines). Whether the externs are to
  hand naturals is left to the one host file (`OPEN.md` §3). (3) THE HOST FUNCTIONS OVER
  THE HOST'S OWN LIST STAY UNDER TEMPORARY NAMES (`read_file_ints`, `read_range_ints`,
  `write_file_ints`) for the readers the later stages port — the JSON reader, the Init
  index, the records —, so that no file is converted to a run and back for them; the
  loader reads a file of the tree once, as the list its records note, and makes the run
  for the reader. (4) A hex digit's value is a `Nat`, 0 for a byte that is none, asked
  after the test, where the integer function answered −1. (5) ONE EDGE BEHAVES OTHERWISE:
  a `\u{…}` escape past U+10FFFF put a number above 255 into a string token, which a
  token now cannot hold — each computed byte is its number modulo 256 —; such a token is
  still no UTF-8 and a literal of it still refused, but `source_text` writes it back
  where it answered none (`OPEN.md` §1, the row of that escape). The reader's test that
  held "a string holding a number that is no byte is not written" is restated to what
  the type now says. (6) The view of `v3/meta` changed in one signature: `sidecar_read`
  takes a `ByteArray`. Ported by a worker agent in a copy of the tree from a written
  brief, its every file read into the tree and gated by the main session.
- ★ THE JSON READER READS BYTES AND HOLDS TEXT; A STRING LITERAL OF LEAN'S IS A RUN
  (2026-12-29; `LAW.md` §6, 69, the second stage of landing C: `v3/kernel/json.shard`,
  `v3/kernel/k/import.shard`, `v3/kernel/expr.shard`, `v3/kernel/k/tc.shard`,
  `v3/ast/prog.shard` and what holds either literal). The reader scans `(List UInt8)` and
  its tree holds a string, a key and a number's characters as the library's `String`: the
  refusal of bytes that are no UTF-8 is the PARSER's, made once where a string ends
  (`text_of_rev`), and no accessor can refuse any more (ruling 68 had left this to the byte
  types). Every theorem of the file is restated and proven — a parse leaves less than it
  was given, and its answer does not turn on the fuel. K's literal (`LitStr`) and the
  program trees' (`LStr`) hold a `ByteArray`. The agent's choices, reported: (1) K'S VIEW
  CHANGED IN ONE SIGNATURE, `process_lines` takes a `ByteArray`: the loop goes on from the
  rest a parse leaves, a list of bytes, so the run is asked for its list once at the
  view's function and the loop itself is `process_lines_go`. (2) `json_parse` has a twin
  over the list, `json_parse_bytes`, for that loop; the two theorems stand for each.
  (3) ONE BEHAVIOUR CHANGES: a line of the export whose string is no UTF-8 was a
  malformed RECORD, said and passed over; it is now no JSON, and K's read of that chunk
  ends there as at any other malformed line (`MALFORMED json`). Ruling 43's third point,
  as agreed, said "a malformed record in Lean's export"; the stricter reading follows
  from the refusal standing in the parser. The pinned export has no such line (all
  6,490,422 lines are UTF-8 and hold no `\u` escape). (4) A literal's hash is the same
  number as before (the same fold over the bytes' numbers), its equality the run's
  decision, its expansion to characters the same decoding over the run's numbers. (5) A
  literal word of the reader (`true`, `null`) is a text's list of bytes, and the lemma a
  proof cites for it is `kernel.util.run_lit`, from the views' requirements;
  `starts_with_run` compares two bytes by their numbers. (6) `parse_hex4` keeps its loose
  acceptance of a `\u` escape (one digit of four that is no hex digit can pass): the
  export holds none, and tightening it is a change of behaviour nobody asked for.
  (7) Five test cases are restated to what the types now say — a string that is no UTF-8
  is a parse error —, and one added (a lone surrogate escape is no string). Ported by a
  second worker agent in a copy of the tree from a written brief; K's files read line by
  line by the main session before they entered the tree.
- ★ THE REST OF THE TOOLCHAIN'S RAW INPUT IS A RUN OF THE LIBRARY'S BYTES, AND THE INTEGER
  HELPERS ARE GONE (2026-12-29; `LAW.md` §6, 69, the third and last stage of landing C:
  `v3/meta/index.shard`, `initload.shard`, `kept.shard`, `proved.shard`, `sha256.shard`,
  `ev.shard`'s driver, `run.shard`, the tools and the test programs). The Init index and
  the on-demand loader read ranges as runs and keep a row, a key and a line as a
  `ByteArray`; the records of kept and proved checks are written and parsed as runs, a
  file's bytes inside one a run, a digest and a record's names texts; SHA-256 takes a run;
  a run's arguments are runs from the command line to the evaluator's driver, and its
  trace is text. With their last callers gone, the helper file's ways through a list of
  integers are deleted — `utf8`, `utf8_all`, `utf8_lit`, `byte_ints`, `byte_nats?`,
  `text_of_utf8?`, `texts_of_utf8?`, `shown_bytes`, `hex_bytes`, `utf8_valid`,
  `int_list_lt`, `is_ws`, `is_digit`, `starts_with_lit` with its three facts —, with
  `hash_bytes` and the host file's functions over the host's own list. What the entries
  above this one name of them reads so: bytes become a text by `String.fromUTF8?` on a
  run, a literal's bytes are `(String.toUTF8 "…")`, bytes are shown by `shown_run`, and a
  proof cites `run_lit`. WHAT MUST NOT MOVE DID NOT: the Init index rebuilt from the
  ported source is the same 19,324,723 bytes; a kept and a proved record are the same
  bytes and each loader reads the other's; the digests are `sha256sum`'s; a run's trace is
  the same text. The agent's choices, reported: (1) THE INDEX'S ORDER is the byte array's
  (`ByteArray.compare`), which its view states by a definition over the bytes' numbers, a
  proper prefix first — the order the integer comparison had and the table is sorted in.
  (2) THE EVALUATOR'S WIRE STAYS ON PLAIN LISTS: it builds and reads a subject program's
  cells by the types the subject declares and performs the host's calls with the host's
  list; a run's arguments cross to it once (`argv_wire`). (3) THE VIEW OF `v3/meta`
  changed in one signature, `program_run` takes `(List ByteArray)`. (4) STRICTER IN THREE
  PLACES, each on input no run of the tree makes: a name row of the index whose key is no
  UTF-8 is passed over where it was handed on as bytes; a proved record whose module,
  export, digest or key is no UTF-8 does not parse, where it parsed and then failed to
  stand; a tactic library's answer that holds a number that is no byte is no text, where
  the number was taken modulo 256. (5) The compile step's drivers and the x86 model's
  tactic library keep their lists of integers and convert at their edge (ruling 68); the
  example tactic library takes and answers lists of naturals. (6) `write_bytes`, added to
  the host file in the first stage, had no caller at the end and is deleted. Ported by
  two worker agents in copies of the tree, their results merged (one file in common, no
  conflict), the last call sites and the deletions by the main session.
  WHAT THE THREE STAGES COST, measured on a quiet machine and not designed around (`LAW.md`
  §6, 61): the toolchain's 64 native test entrypoints, their times summed, 1,812 s →
  2,090 s; a checked load of a file of some hundred declarations a tenth to a sixth
  longer (1.39 s → 1.63 s, 3.7 s → 4.0 s), the smallest load unmoved at a second; the full
  replay of Lean's library unmoved (9 m 42 s); the Init index's rebuild on the bootstrap
  engine, which runs when its source changes, about ten minutes → fifteen and a half. A
  byte is a cell over its number in every engine: the lever known is a structure of one
  field run as that field (`OPEN.md` §3).
- ★ ONE HOST FILE ON PLAIN DATA; THE ORDINARY PROGRAMS ON THE LIBRARY'S BYTES (2026-12-29;
  `LAW.md` §6, 69, landing D, the last of the byte types' four: `v3/std/host.shard`,
  `v3/std/bytearray`, `v3/meta/ev.shard`, `v3/meta/derive.shard`, `v3/std/derive.shard`,
  the two contracts, and every file that imported a host file or named Lean's two types).
  The library's host file is THE host file: the World, seven externs declared on plain
  data — a run of bytes a list of naturals, an offset, a count and an exit code integers —
  and below them the same calls over the library's `String` and `ByteArray`, which is what
  a program writes. Every toolchain source imports it and `v3/kernel/host.shard` is
  deleted, a file out of the trust core's directory by the owner's word. The tree's
  ordinary programs, the pins, `calc` and the formatter stand on the library's `UInt8` and
  `ByteArray`; Lean's two types are named by the tie's files, by the pins that hold the
  engines' rows for them, and by nothing else. Chosen over: the kernel's file kept and the
  library's deleted; externs on integers as before, a pass through integers at each call.
  WHAT MUST NOT MOVE DID NOT: the table of Init's facts the Rust reader goes by is the same
  76 rows, the Init index rebuilt is the same bytes, the full replay passes, each
  contract's record is the same line (`externs 3 trusts 9 requires 2/2`, `externs 4
  trusts 9 requires 2/2`) and names the same nine axioms, and no program's output or exit
  changed in a run before and after. The agent's choices, reported:
  (1) `v3/std/bytes.shard` IS NOT DELETED OUTRIGHT. No program imports it, but the files
  that prove the library's text Lean's cite its functions some ninety times; what they
  cite stands beside them as `v3/std/tie/init_bytes.shard`, trimmed to that, as the
  programs of Lean's text functions stand there (`init_string.shard`, `init_utf8.shard`).
  The x86 model's word file realizes `BitVec.toNat` itself, the one line it imported the
  file for.
  (2) THE BYTE ARRAY'S TWO FUNCTIONS BETWEEN A RUN AND A LIST OF NUMBERS ARE LOOPS
  (`ByteArray.ofNats`, `ByteArray.toNats`: an accumulator and one reverse), proven inside
  the module to be the maps the view states them as; the view is unchanged. The library's
  `List.map` keeps a frame of the stack for each element, and a host call's conversion
  runs over a whole file.
  (3) THE EVALUATOR'S DRIVER, which performs a subject program's host calls by the types
  the subject declares: a run of bytes at an extern is `(List Nat)` or `(List Int)` —
  BOTH, since some twenty pins and the search's tasks declare externs of their own on
  integers and are not about bytes —, and Lean's `ByteArray` is supplied at no extern, no
  entry's parameter and no tactic library's type (`wb_tags`, `list_ctors`). The driver's
  own lists stay integers, the numbers the subject wrote, and each is handed to the host
  by its remainder modulo 256 (`host_nats`), which is what the Rust engine's handler and
  the runtime's shims make of a number that is no byte. The rows by which the checked
  door reads a value of Lean's `UInt8`, `Array`, `ByteArray` and `String` are the
  erasure's and stay (`erase.shard` `rep_row`; pin `row_types`).
  (4) THE DRIVER PERFORMS THE SEVENTH EXTERN, `read_range`, which it had left stuck
  (`RUN: stuck extern`, where the Rust engine and a binary perform it): latent while only
  the toolchain's own file declared it, and with one host file every program has
  `read_range_at`. Not asked for; rule 21. Held by `wire_test.sh`.
  (5) THE CONTRACTS. The nine axioms of each keep their names and are stated over the
  externs as declared, the observables with them: a line written, a file's bytes and a
  chunk written are lists of naturals. `calc`'s two requirements are the same text.
  The formatter's `run_ok` says, of exit 0: one file was read, `fmt` accepted THE RUN OF
  THE NUMBERS THE HOST HANDED (`ByteArray.ofNats`), and the one chunk written is, number
  for number, the numbers of `fmt`'s text (`same_nats`) — not the same bytes modulo 256,
  which would hold of a chunk with a number from 256 up. Each proof opens the host file's
  functions by their equations (`args_bytes`, `write_bytes`, `write_bytes_line`,
  `read_file_at_bytes`, `runs_of`): the host file is a plain file (`OPEN.md` §3). `calc`'s
  model of its nine axioms is restated at the same types, each still proven on no axiom.
  (6) TWO FUNCTIONS ADDED TO THE HOST FILE for the programs: `write_bytes_line` (a run and
  a newline) and `read_file_at_bytes` (a file named by a run of bytes, whatever the
  bytes: the formatter's argument).
  (7) THE FORMATTER opens the host file by a list of names (`(use std.host World args_bytes
  …)`): the host's `print` and the printer's `print` are two things under one bare name
  (ruling 11). Its lexer and tree stay over numbers, asked once of the run
  (`ByteArray.toNats`); the messages are texts' bytes.
  (8) `derive`: a generated `T.render` answers the library's run of bytes, made by
  `std.bytearray.ByteArray.ofNats`, each cited in full (ruling 66); `v3/std/derive.shard`
  has no row for Lean's two types, and none for rendering the library's two (nothing
  derives a rendering over a type that holds one).
  (9) THE COMPILE STEP AND THE MODEL, by the smallest edit (ruling 68): the 43 build
  programs change in their import and `use` lines; the driver of a claim's build writes
  its lines, lists of integers, through one function that converts (`cb_writeln`); the run
  programs of the compile step's tests and of the model call the externs with their own
  lists of naturals.
  (10) A RUN OF A PROGRAM'S LOWERED FORM IS LINKED AS AN EMIT IS. A run links what its
  entry reaches; `--lowered` lowers the whole program, and refused it for a signature
  the entry did not reach (`unlinked sig`) — of any program that imports a file with a
  function over a view's type, so of every program once the one host file had such
  functions; the saved loader of before the landing refuses the same of a toolchain
  program. `main_run` links by every function's reach under `--lowered`.
  (11) Rule 10's sentence counts SEVEN externs where it said six.
  What the entries above this one name of the two files reads so: the host file is
  `v3/std/host.shard`, its calls on lists of naturals; a text goes to the host as
  `(ByteArray.toNats (String.toUTF8 s))`, by `print` and `print_line`; and Lean's bytes as
  programs are the tie's (`v3/std/tie/init_bytes.shard`). Ported by two worker agents in
  copies of the tree from written briefs — the toolchain onto the one host file, and the
  programs, pins and contracts —, their files read into the tree, built and gated by the
  main session; an independent agent probed the host calls on the three engines before
  the gates and found no defect in what the landing wrote (what it found beside it:
  Programs and the back end, "The checks behind a `bin` judge the whole program or refuse
  it"; `OPEN.md` §1).
  WHAT IT COST, measured on a quiet machine and not designed around (`LAW.md` §6, 61): the
  toolchain's 64 native test entrypoints, their times summed, 2,143 s → 2,297 s, most of
  the difference in three tests — two that gained cases (`wire_test.sh`, `bin_test.sh`)
  and the one whose every load imports the host file (`reach_test.sh`). A program that
  imports the host file is loaded with the views of the text, the byte array and the
  byte: a tenth of a second on a load of a second, the same on a run whose entry reaches
  none of them. Where every function of a program is linked — a dump, an emit, a lowered
  run — the three implementations are checked for it, 2.1 s → 6.7 s for a program of one
  line; a build that rests on kept checks does not pay it (`LANGUAGE.md`, "A kept check").
  A run of `calc`, which reaches the byte array, 1.7 s → 3.4 s. The formatter's binary on
  the tree's largest source, 429 KB: 210 ms → 150 ms, the conversions through Lean's bytes
  gone. The full replay of Lean's library and the check of the toolchain's own sources
  moved by nothing a shared machine shows (twelve minutes and forty-three beside other
  runs).

## The toolchain as a library

`META.md` is the design and the owner's words; these are the choices made in building it.

- The view's calls are functions of their own over the toolchain's (`v3/meta/api.shard`), and
  its `Session` and `Proof` are types of their own around `Load` and `El`; not the existing
  functions and types renamed to the interface's names — `El` and `Load` stand in thousands of
  signatures, and a branch that has not merged would meet the rename in every one. The names are
  the agent's.
- A call that can refuse answers `(Tried A)`: `Done`, or `Refused` with a symbol a program tests
  and a message for a person; not one result type per call, as the toolchain has inside
  (`ERes`, `TStep`, `TacRes`, `FinRes`) — a client would open nine namespaces to read answers.
- A single step is `goal_step`; not `step`, the design's placeholder — a test kit that opens
  the module has a function of that name, and a name two visible declarations answer is refused.
- `proof_start` and `goal_new` are added to the design: a state over all a session holds, and a
  goal for a statement under hypotheses. Not a proof state from a theorem being added alone
  (`META.md` §4.3) — a program works with terms before it states anything, and a prover makes
  goals of its own.
- A prover's `apply` or `rw` leaves a premise it gives no block as a goal; a script's must give
  each premise its block, as before (`apply_goals`). Not the script's rule for both — a prover
  working one step at a time has no block to give, it has the next call.
- The steps given a checked term take the hypotheses `goal_open` answered; not a term over
  locals of the step's own opening — each opening of a goal makes locals of its own, so a term
  made before the step would speak of others.
- The public data of the interface (`Node`, `EArg`, `Tried`) is in `v3/ast/script.shard`, a
  plain file outside the sealed directory, as K's public data is (`kernel/verdict.shard`); not
  types kept in the files that use them — a file under a sealed directory is private, and a
  client could name the type and none of its constructors.
- The link of the view's client is a gate (`toolchain_check.sh`); the client gives each of its
  provers its statement as a parameter so that it links (`OPEN.md` §1: the parser's answer on a
  literal, handed to a call of a view, is an equation K cannot check in the linked environment).
- A source tree is written to text by `source_text` (`v3/ast/sexpr.shard`), which reads its own
  line back and compares the trees; not a list of the symbols that cannot be written — the
  reader is the definition of what reads back, and a list would be a second one to keep in
  step. Not named `write`, the design's placeholder: that is the host's call for bytes to the
  output, opened by most files that hold a tree.
- Text that is kept goes through `source_text`: the sidecar is written a line an entry and an
  entry with no text refuses the file; not the unchecked printer with a check when the file is
  next loaded — a stored proof that reads back as another fails far from what wrote it. A
  message keeps the unchecked printer: a refusal that cannot show its tree helps nobody.
- Two trees are compared as trees (`sexpr_eq`); not by their printed text, which is one text
  for a symbol holding a space and for two symbols. The formatter's gate (`reads_same`) compares
  so now.
- The writer of a program's term takes the place the term is to stand in — a module's scope,
  the variables there with their types, the type expected (`code.shard` `code_source_at`); not
  the session and a list of names, as `META.md` §4.7 had it. A tree is exact at a place: what a
  bare name reads as is decided by the `use` lines of the file it stands in, and the reader
  types a row by its scrutinee.
- That tree is read back by the reader that makes programs (`classify.shard`), and compared;
  not by the elaborator. What the search claims is that `ev` answered yes on this program, so
  the check is that the tree reads as this program. Whether the form is also accepted as a
  definition is the loader's to say when the form is added, and it says so there.
- Two program terms are compared with a call to a function and a call to an extern of the same
  name taken as one term (`code_same`); not constructor for constructor. Which of the two a
  head is belongs to its declaration, and a function a search is finding is an extern until
  its code is placed.
- A loaded module keeps what its scope was made of (`Loaded`: `ident`, `opened`, beside the
  closure it had); not a second reading of the file's directives when a writer needs the
  scope, which would be a second statement of how a file's scope is made.
- An answer whose code has no source is reported with the refusal in the code's place; not
  dropped, and the search not failed. It was found and replayed, and that is the search's
  claim; what cannot be written is a limit of the writer or of the place, and says which.
- The writer of a program's term writes the forms a search finds and refuses the rest
  (`no_source`); not every form now. No caller holds a `let`, an `if` or a primitive to write,
  and a writer nothing exercises is a writer nothing checks.
- `term_source` takes the proof state and the term; not the hypotheses and the module beside
  them, as the design had it — the state a goal was opened in holds the hypotheses' names and
  the scope, and the tree is read back in that state, so a second source for either could only
  disagree with it.
- A term written as source is the same term when K's structural comparison holds (`expr_eq`),
  which leaves out binder names and binder marks; not equal with those too — neither enters a
  judgment, and a term that mentions a local under a binder of the same name has no source
  unless the writer may rename the binder.
- The writer of a term always answers a tree, with a gap where it could not write
  (`source.shard src_gap`), and the check refuses a tree with a gap; not a writer that fails —
  the display for a person (`term_show`, `goal_show`) is the same tree without the check, a
  mark standing at each gap.
- The gate of `term_source` is a proofs' mode of the loader (`goals`), as the engine's measure
  is (`measure`): every goal a block's proof met, written back and read again, counted on a
  record. Run by the pins test in its second pass. Not a walk of each proof by a test of its
  own, which would be a second copy of the engine's.
- That gate counts what it met and fails under a floor (`goals_floor`, 4,500 of the 6,047 the
  pins' blocks meet); not the refusals alone. A proof read under a mode that writes nothing
  back refuses nothing, so a reading that leaves the mode out passes a gate of refusals with
  nothing checked.
- `arith` brings an absolute value's rows in stages — the rows without it, then its two bounds,
  then the equations — each only where the stage before is not refuted; not all at once. A
  proof that needs nothing of an absolute value is then refuted from the rows it always had, at
  the cost it had, and a certificate written for those rows weights them still: the new rows
  stand after every row there was.
- The sign behind an absolute value's equation is found by the elimination at every replay; not
  held in the certificate, as `META.md` §10 choice 3 expected ("the certificate a script stores
  has to record it"). A certificate is one list of weights for one list of rows, and the sign
  is a second refutation with rows of its own; holding it would make the certificate a tree.
  The cost is two small eliminations for each absolute value, in a proof that reaches the last
  stage.
- `arith` knows a truncated `Nat` difference as it knows an absolute value: under the cast
  `(- a b)` brings its two bounds, and its equation where the rows settle which side is the
  greater — the difference where they refute `a < b`, zero where they refute `b < a`, each by
  an elimination of the supposition. Not a case split on the order, as Lean's `omega` makes
  (`Int.ofNat_sub_dichotomy`): `arith` splits no case, and a counter's step stands under its
  test, which settles the order. Not left an atom with a lemma named at each use, the form
  the first of K's modules on `Nat` sizes has (a `have` of `Nat.sub_one_lt` before each
  `arith`): K's counters are some 250 descents, nearly all one `arith`, and stay so. The
  rows come after every row there was, the absolute values' among them, one kind after the
  other (`ar_refute_more`), so a certificate weights the rows it weighted; the atoms of a
  difference's two sides join the table after the atoms the rows gave. A test `(= k 0)`
  settles nothing: its hypothesis is a `≠`, and `arith` has no row for one — not built; the
  one lemma `Nat.sub_one_lt` answers it where a source tests so. The kit every load fetches
  is eight names longer (`ar_sub_kit`): the load of one small theorem 17.11 → 17.20 · 10⁹
  instructions.
- A sign the rows do not settle is no case split: `arith` refuses, as it refuses every case
  split. Lean's `omega` splits there (`Int.natAbs_dichotomy`); the pinned library has no such
  lemma, and a split is a search `arith` does not otherwise make.
- A term has two spellings and nothing between: where the short one reads back as another
  term the whole term is written explicitly; not a third spelling, short with the universe
  levels written, which would take most of what falls back today (the pins: one goal in six) —
  it is a third reading of every such goal, and the goals it would serve are a measure's packed
  obligations and matchers, which an author does not write.
- The records of a load (`Rec`, and `Req`, `Fill`, `SrcTally` which a record carries) are
  public data in `v3/ast/records.shard`; not a type of the loader behind accessors of the view
  — the answer of `add` is made of them, and a driver that becomes a client prints every one.
- `Added` is a public type over three parameters, used at the view's `Session`, `Module` and
  `Proving`; not a type the view declares over its own — a view's declarations are read after
  the files its implementation imports, so a function in one of them cannot build such a type
  (tried: `unknown_type`), and the view's functions all stand in such files.
- `module_open` takes the World and answers a `Tried`; not `(Prod Session Module)` as the
  design had it. It refuses a name inside a directory that has a view, which it must look for:
  a module named there could import the directory's private files, and the seal would hold
  against files and not against programs.
- `module_close` takes no World and answers a `Tried`: nothing it does reads a file, and a
  module stopped at a question has forms unread, which closing would drop.
- The forms of one `add` are read as one file's forms: every head registered first, forward
  calls within the list, the functions judged (threads, states) at the list's end. Not the
  module as one file across its `add`s — a later `add` cannot be known when an earlier one's
  functions wait on a name, so the wait would never end.
- An `auto` is a question wherever it is read, and the question it stops at stands in the
  load until whoever holds the reading takes it (`Load.asked`); not a mode of the load, nor a
  property of the module (`Fx.asks`, which told a file under `prove` from one in a build).
  Who holds the reading answers: a build's loop from the sidecar, a program that holds the
  reading as it sees fit — so a file that a program has loaded as a build loads one
  (`load_file`, `need_load`) is read as a build reads it. A question among the forms a
  derivation generated has no holder and is left (`rd_at`): no derivation writes an `auto`.
- `prove` is a program on the view (`v3/tools/prove.shard`), one loop over the readings it
  holds, and it reads the files a root imports itself, one level deeper; not the build's
  loop told by a mode to answer otherwise, and not a loop that hands an import to the
  build's. The first is what `META.md` §10 choice 1 removes: a mode inside the reader chose
  the prover, and no program outside could be one. The second would answer an imported
  file's `auto`s from its sidecar alone, where `prove FILE` has always looked for them too;
  it would save the program its recursion over imports and change what the command does.
- ONE rule for every reading a program holds — a module made in memory, a file opened, a
  directory's check —: the call that reads on answers at the end, at a question or at an
  import (`Added`, `Wants`, `Needs`). So `add` stops at an import too, and its caller passes
  the need in one line where it has nothing of its own to do there (`need_load`). Not `add`
  following imports itself while a file opened stops at them: two rules for one loop, and a
  program whose module in memory imports a file it wants to prove its own way could not.
  `Needs` is raised at every import, held or not, as the loader's own stop is (above); the
  base's need is met inside the call, since no program has anything to say about it.
- A directory's check is a reading of the same type as a module's (`api.shard` `Module`: a
  module, a check with the main line it ends in, or nothing to read), so one loop of a
  program drives all of them; the sessions a check's stops hand out are its fork, and its end
  answers the main line with the fork merged. Not a second family of calls for a check — a
  second loop in every program that holds one, and each answer of a question twice in the
  view.
- A script a prover found is recorded by the loader where the answer is taken (`PROVED`,
  `theorem_by`), with the key and the file, and the program reads the records back when it
  writes the sidecars. Not kept by the program beside its loop: the record has to stand in
  the stream before its theorem's, which only the reading can place, and a form read again
  after a fetch asks again — the reading drops the first answer's record with its reading
  (`asked_plain` inside `asked_settled`, applied to the load as it stood before the form),
  where a program's own list would hold two.
- `theorem_by` refuses a script that does not close the goal and records nothing, so the
  program decides what follows — `prove` leaves the question `PENDING auto_unsolved` with the
  refusal. An engine's script that does not run was the reading's error before `prove` was a
  program on the view; it is such a pending now. No run has shown one.
- A program bounds its own recursion over imports (`prove`: 1,000 levels, by a measure), and
  below its bound passes a need as a build does; the view's calls take no depth. The build's
  loop bounds itself (`import_depth`), so the refusal of a chain too deep is still the
  loader's.
- `load` is a program on the view too (`v3/tools/load.shard`), and holds no reading: a build's
  loop is the toolchain's (`load_file`). Each flag of its command line is a call that answers
  the session with the flag set, and each thing it does after a load one call
  (`session_linked`, `program_text`, `facts_text`, `program_c`, `program_run`); the two
  answers a program matches on are public data (`RunRes`, `Emitted`: `ast/prog.shard`). Not
  one call that takes the command line: the command line, its defaults and its exit codes
  are the program's, and what it prints is built from values. These calls have one consumer
  and are shaped for it — `program_run` is a command's run with effects, not the evaluation
  of a function; a program that wants that asks for `program_value` (the next entry).
- A function's value is one call of the view, `program_value`, built when a program first
  asked for it — a build of the compile step, which has the evaluator compute an
  executable's bytes where K's own evaluation gives out (the owner's ruling on that is the
  compile step's to record). It is `META.md` §4.6's sketch `run` under another name: a
  client opens the view whole, and a bare `run` there would be refused beside any function
  of the client's own of that name (`LAW.md` §6, 11). It goes through the door `load --run`
  goes through, without the World (`run.shard` `value_load`): arguments checked against the
  function's parameter types, a function that takes evidence refused; not the evaluator's
  assumed door, where the caller answers for the arguments — its first use decides what
  bytes a file holds. It answers `(Tried EvRes)`: how a run ended, or a refusal with its
  text where nothing ran; not `EvRes` alone, which has no place for the text of a link
  error or of a wrong argument. It links what the function reaches and nothing else, as a
  search's ground does (`finder.shard` `goal_reach`): a session's whole program holds
  views' signatures and thousands of functions the call never runs. For that walk, the
  search library's, which has no measure, it is a program and no definition — the fourth
  such call of the view. The choices are the agent's, told to the asking session; not put
  to the owner one by one.
- A program's run with effects is a definition. The loop over its host calls (`ev.shard`
  `run_loop`) goes on from the halt the machine returned at an extern; it counts the calls the
  run may still make and descends by that count, and a run starts at 10^18
  (`host_calls_max`): at a microsecond a call, thirty thousand years. A run that has none
  left ends exhausted, the call not made (`RUN: exhausted host_calls`, exit 3); no run gets
  there, and a test hands the loop a count of none (`handle_test.shard`). So every call of
  the view has an implementation K holds, and the link leaves no parameter of the view under
  a linked declaration, the loader's `main` among them (`toolchain_check.sh`). The owner, of
  the one name that gate let through while the loop was a program (`program_run`, under the
  loader's `main` and `main_run`): "I actually lean towards giving it a bound so it becomes a
  definition. We can just make it astronomically high and then drop the exception." Not the
  loop left a program, the owner's earlier word (below, with the elaborator's depth): the
  loader's command then rested on a call K held no definition of, and the gate named what it
  let through. Not a fact about the machine's halt — that the fuel a halt carries is less
  than the run came with —: a proof about the evaluator's machine, for a bound no run
  reaches either way. The count is the loop's own: `invoke_run` starts it, no caller and no
  call of the view chooses it, and the loop still takes six parameters (the handle in the
  place of the linked program and the trace's path), so it is a jump from one host call to
  the next as the machine's functions are. The bootstrap's evaluator and a compiled binary
  perform host calls with no count; they stand in for `ev` on every run of fewer.
- The loader's binary is that program built by the Rust evaluator with `v3/meta` as a
  further root, as any program on the view is built; its source stands in every stamp with
  the directory's (`v3/build.sh`), since every other binary is its emit.
- A program's functions share one space of short names with the directory's in the program's
  text (the dump names a function by its last component, `parity_test.sh` requires the
  names distinct): a helper of `api.shard` or a constant of a command named like the other's
  is a failure of that gate, and was renamed (`begun`; `pv_depth`, `pv_stops`, `pv_fuel`).
- The engine's count (`prove --measure`) is the load's mode `stated`: a written proof that
  read is handed to whoever holds the reading as an `auto`'s statement is, with what it
  declared (`Stated`), and the holder may look and cannot change the proof. Not the driver
  stating each accepted theorem again after the load: it would have neither the count of
  binders the statement was closed over — the engine would open the rest itself, another
  script — nor the environment as it stood before the theorem, and its records would stand
  at the end of the stream. A theorem a derivation generated is not shown, as its `auto`
  would not be asked; the count before included them (seven in the closure of
  `examples/tactic/use_split.shard`: the equations of two derived size functions).
- The load's mode is a field still, with the values `off`, `goals` and `stated`: what a
  reading reports besides its declarations. None names who answers an `auto`. The names a
  prover wants of Lean's library for every file are a field of the load too (`Load.kit`),
  set by `prove` to the engine's (`eng_kit`), where the loader named the engine's itself.
- A file's `auto` is such a question: the reading stops at it, and in a build the loop that
  holds the module (`mod_follow`), or the implementation's check (`check_follow`), answers
  from the sidecar (`asked_sided`: the entry's block run on the goal, `reader.shard`
  `asked_entry`). Not the reader looking the entry up and running it where it reads the
  `auto`: a driver could not then answer a file's `auto` its own way, which `META.md` §10
  choice 1 asks for. The records are what they were when the reader did: the goal a question
  hands out is the goal a block's own reading makes — both close the statement and make the
  unknown the same way (`read_asked`, `tac_prove`) — and at a question the form's reading
  has put nothing into the load.
- A question holds the form that asked and the readings left of it (`Asking`), and its answer
  is settled as a declaration's reading is (`asked_settled`; in a check `ck_form_done`): where
  the answer's refusal names constants of Init that were fetched, the form is read again, and
  asks again. For a module, the load the answer is applied to stands for the load the form's
  reading began from; not a copy of that load kept with the question — between a question
  and its answer a program may read other things into the session of a module made in
  memory, and a copy would drop them. (A check keeps its copy, in the frame it had already:
  the fork is the check's alone.) So a caller's answer that K refuses for a constant the
  load had not fetched is asked for once more, where before the refusal stood.
- An implementation's three `auto`s — a theorem's, an obligation's, a view requirement's — are
  three kinds of one question (`AskOf`). The check stops in a phase of its own (`asked`), the
  form's frame kept, and the answer is taken by the function that takes a read proof of that
  kind (`decl_done`, `discharge_done`, `fulfil_done` — the last taken out of `fulfil` for
  this).
- A question's answer is admitted by the function that admits a proof read from a file
  (`decl_done`, `discharge_done`, taken out of `load_decl_go` and `load_discharge` for this);
  not by a second copy of the admission in the module's code.
- A module's reading is one chain of stages, for a file's forms and for the forms of one
  `add` (`loader.shard` `mod_list` to `mod_rests`); not two statements of the order, one for
  each, as stood until the reading was made flat. The two differ where the chain says so: a
  file's declarations are read with its sidecar's code put in, and its module joins the load
  at the list's end, where a module made in memory is closed by its maker.
- The reading is flat: where a form imports a module the reading stops, at a need, as it
  stops at a question, and whoever holds the module has the import loaded and resumes it
  (`mod_met`); `mod_follow` is the loop that does so for a build, and `load_file` runs it. A
  program that holds a reading is handed the need (below). Not the recursion it replaces, in
  which an import was read inside the reading of its form — a driver could then not follow an
  import its own way, which `META.md` §10 choice 1 asks for. Not a stack of stopped readings
  kept inside the session, with a driver answering questions only: simpler for a driver, but
  a frame machine added to the loader where this takes a recursion out. And not the driver's
  answer handed in as a function, which needs no stop at all: a function taken as an
  argument makes its callee a template (`LANGUAGE.md`, "A function as an argument"), the
  loader's whole reading would be one, and a template cannot stand behind a view's `sig`.
- A reading stops at EVERY import, held or not, and the loop's `needed_open` finds a module
  the load holds and reads nothing; not a test in `load_forms` that skips the stop for a
  module already loaded — a directory's module is known by its view's file, which only the
  opener looks for, and one path through the opener keeps the checks (a collision, a cycle,
  the depth) in one place and in the order they had.
- The loop is measured by the import depth, a rank and a count of steps, 10^9 for one module
  (`read_steps`); not by the forms left. That a reading resumed has fewer forms than it had
  is a fact about `load_forms` nobody has stated, and a budget no file reaches needs no
  such proof; spent, it is the load error `read_steps`.
- At a need the load keeps the reading module's name on its loading stack and the functions
  of that module that wait on a name below them; at a question both are taken out (above).
  The first is what the recursion did, records and all: a module imported by another may
  not import it back, and a function parked above an import that stands among declarations
  is settled by the imported file's end.
- The implementation's check is a machine a loop runs a step at a time (`ck_step`, `ck_run`),
  its state a value beside the fork (`Ck`); not the five functions calling each other that it
  was, which could not stop where an implementation's directive imports a module and so
  followed the import in place. What those functions held on their way down is three frames
  of the value: the view declaration being replayed, the parameter it names, the
  implementation form being read — the first and the last with the load they began from,
  because a form whose refusal names a constant of Init is read again from there with the
  constant fetched (`settle_missed`), and a reading that stopped inside one must still be
  able to. The steps are the old functions' bodies, one transition each, so the records of a
  check are what they were.
- The check's loops are counted by a budget of steps (`read_steps`), and an import in the
  fork is opened at the depth of a root's module (`mod_fuel`); not one number for both, as
  before — the check counted its forms on the import depth, so a view of more than 1000
  forms was refused `import_depth` and an implementation's forms past the thousandth were
  not read, with no record.
- A view's fork point is read from its module (`Loaded.fork`, `stored_fork`) by the check
  that follows; not handed back by the function that read the view, as it was — the module
  held the same value, and a reading that can stop has no one answer to hand it back in.
- A proof state in which the goal is not filled, given to `theorem_close`, is a reading error
  and ends the module's reading; not a refusal the reading continues past. A file's proof that
  does not read ends the file, and a prover that has no proof has `theorem_leave`.
- An `add` answers with the records made since it began, found by walking the load's records
  before and after together from the oldest; not by their count — a proved obligation drops
  its function's `PENDING` from among the older records (`settle_discharge`), so the count of
  what is new is not the difference of the two lengths.
- The loader's own record of a module it holds is `Loaded`; `Module` is the view's, a module
  being made.
- At a question the functions waiting on a name below it leave the load with the forms left,
  into the module (`ModSt.parked`), and come back with the answer; not left in the load, where
  a file's reading keeps them — the session a `Wants` hands out is a value a program may read
  other things into, and the end of the next reading would read those functions as its own.
- A file that fails leaves no function waiting (`ld_add_failed`), and the error that ends a
  file's reading is one the declaration just read made (`ended_reading`: the newest record is
  an error and the records grew). Both were wrong for a root read after a root that failed —
  the second root skipped without a record, or handed the first one's functions — and a
  session that goes on after a failed `add` is the same case, met more often. The records are
  counted, not marked: only where the newest is an error, so once a failing file.
- The records a module's forms declare are kept with it (`ModSt.records`) and handed to the
  expansion of each later list (`expand_records_from`); not a table of one list — `make` and
  `with` name a record declared before, and a module's forms come a list at a time.
- The test program's driving loop recurses on its list of forms: a form asks one question at
  most. A count with a measure, as `META.md` §5 sketches it, links as well (Files, modules and
  views: a proved obligation in a linked closure).
- Whose word the verdict of a project's build is, is the project's choice, and by default
  nothing checks a build again: the project's own build program runs K and reports (`META.md`
  §8.1). Not "the program that reports on a build product has to be one of the toolchain's", as
  the design first read — the owner had ruled that a project owns its build — and not the build's
  product as checked terms that the stock `load` checks again, the main session's way out: that
  is a level of rigor a project may ask for, with a checker binary proven to refine K's source
  above it, and the writer and reader of checked terms both need is not built until one asks.
  The owner: "Most projects, I suspect, won't need anywhere near that rigor. Allowing the build
  system to be completely managed by the project itself means it is able to establish its own
  requirements on what check tasks are necessary or not." (`META.md` §12).
- A goal and a term are shown by calls of the view that always answer (`goal_show`,
  `term_show`), built before the step that moves the toolchain's messages onto one notation
  (`META.md` §11 step 7); not with it. `term_source` refuses a term that holds an unknown, and
  a goal in the middle of a proof holds one: the author of the first linked prover could not
  look at the goal the prover stood on, and found a defect of the toolchain only because a
  refusal happened to print the term. The toolchain's own messages stay on `tc_show` until
  step 7. The owner, of this piece put to them as the next on main: "go for 1, then step 6".
- What is shown is the exact writer's short tree with a mark at each gap (`source.shard`
  `src_marks_in`), and the marks beside it; not a printer of its own — `tc_show` is one, and
  step 7 removes it — and not the explicit spelling where the short one would not read back:
  nothing is read back, so the call costs one walk of the term and cannot refuse.
- A goal is shown from its statement as the goal holds it, closed, its hypotheses the bound
  names of the tree; not opened first with the hypotheses as locals. An opening makes locals
  and answers another state, and a call that shows should leave the state alone; and among
  bound names a hidden hypothesis can be told from the one that hides it, where the state's
  names have one answer for it (`hidden_local`).
- A hypothesis that a later one of its name hides is shown `h✝`, one `✝` a later one; not
  under a fresh name (`h_1`), which a reader would cite, and not as `h`, which is the other
  hypothesis. Lean's mark for a name that cannot be written.
- A gap's mark is what it was (`?14`, `?f3`, `#0`, a constant's whole name); the list beside
  the tree gives each mark's kind, the symbol `term_source` refuses with. A program tests the
  list; a person reads the tree.
- A program that reads only a refusal's symbol asks for refusals without text by a mark on its
  proof state (`proof_quiet`; `elab.shard` `el_quiet`): from a marked state a refused step
  answers its symbol and an empty text, and the terms that did not fit are not rendered
  (`tactic.shard` `tc_show_closed`, `waits_note`, `tac_fail`). Not a second door for
  `apply_term` and `exact_term` that answers the symbol alone: the compile step's search
  applies a lemma by `goal_step`, and a hypothesis alone by `apply_term`, so the second door
  reaches a fifth of what its refusals cost. And not a refusal that carries the terms, with
  a call that renders them when asked: it changes `Tried`, which every client matches on.
  The mark is a state's, not a session's, so that a program takes it off for the one call
  whose text a person reads. Why at all: the back end is strict, a refusal's text is built
  whether or not it is read, and the text of a refused `apply` was a fifth of the samples
  of that search (measured by the search's session, 2026-12-20, on the lexer's loop).
  Exact: the same steps are taken and the same symbols answered; only texts differ. The
  owner, of the mark put to them with that figure: "agreed with your leans" (a bare assent:
  a checkpoint).

## Definitions and recursion

- ★ A `fn` is elaborated once; its program is the erasure and its K value the compilation of that
  one term; not a second, program-side type system — the two would have to be tied by a test.
- A `fn` whose signature has an L reading must elaborate, else it is refused; not a fall-back to
  "program only" — a fallback may weaken a guarantee (`RUNNABLE why=…`), never reinterpret.
- ★ Structural recursion is Lean's `brecOn` over `below`, generated under Lean's names; not the
  bare recursor — a self-call at any depth, under a nested `match` or a `let`, is found by type.
- ★ Other recursion needs `(measure E)`, `E : Nat`, and is `WellFounded.fix`; each call's decrease
  is an obligation `f.dec_N` closed by `(fulfills f.dec_N …)`; not discharged by a default tactic.
- No `Int` measure (`measure_type`); a rank is added into the measure (`(+ (+ s s) 1)` against
  `(+ s s)`). A lexicographic tuple was held off "until the arithmetic is the burden"; it came
  when groups had no single number at all — a fuel at one call, a list at another (below, "A
  measure may have several parts").
- ★ An equation says nothing about termination: `f n = f (n+1)` holds of a constant function and
  proves by `rfl` while the body loops — so a body under an open measure is `PENDING`, not complete.
- ★ Functions that call each other are found as a group when the last is read; no `mutual` form —
  forward references already resolve, and a second surface would state the same fact twice.
- ★ A group is one fixpoint over a type generated for it (a constructor per member); not Lean's
  `PSum` of tuples. The reason recorded was `PSum`'s position in the export under a horizon;
  every file now sees `PSum`, so this stands as built and is open.
- ★ Not the structural route for groups: it owes no proofs but needs `below` for nested types and
  refuses a call that hands its argument on unchanged — five of the formatter's seven renderers.
- ★ Every member of a group states a `Nat` measure; `(measure (struct x))` there is `group_measure`;
  not read as "the size of x" — an author who wants the size derives it.
- ★ A value's size is derived on request, `(derive T size)`, as `def`s with no program; not made
  for every type like Lean's `sizeOf` — a type that asks for nothing adds no records.
- ★ A function proofs will run is written structurally with its `match` leading (structural fuel
  `FZ`/`FS`); not on a `Nat` measure — its one unconditional equation unfolds at every inner call.
- ★ A forward reference parks the function and retries it after each definition; not an ordering
  rule — what is still parked at the file's end is `RUNNABLE` with the obstacle named.
- ★ A function-typed parameter makes a `fn` a template: one definition, one program per instance,
  keyed by the function named and its captured count; not closures or dictionaries at run time.
- An instance is built on the environment its call stands in: the template's own walk — its
  body's locals and nodes are that state's — moved onto it (`kw.shard` `w_onto`, as a walk
  that admits a declaration moves); not on the environment kept from the template's
  declaration, which it was. There a type declared since was no constant, and the checked
  load refused the instance, `no_realization: … a type argument that is no E type`: a
  library's `List.map` could be taken only at types declared before the library's file was
  read (pin `template_late_type`). The reading of programs alone builds an instance from
  the template's source and was not affected, so no build showed it.
- ★ A law-bearing interface is a `structure` with function-typed fields passed statically (a
  package); not a type class — its laws are erased, its fields static arguments, no dictionary.
- ★ Init's functions get programs by `realize` (a supplied body with equations K proves, or the
  erased view of a non-recursive body); not from the kernel term — `brecOn` hides the recursion.
- Realization equations are `NAME.realize_N`; not Lean's `NAME.eq_N` — the export declares `eq_N`
  for some constants only, and a native theorem of that name collides.
- A `fn` cannot take an admitted constant's name, nor a `def` a program-only `fn`'s (`name_taken`,
  `program_named`) — else a body calls one thing while its equations speak of another.
- Operations that differ at an edge are distinct entries (`Nat.sub` saturating, `Int.tdiv` zero
  at a zero divisor, the kernel's `/` stuck there); not one entry with a mode.
- ★ An `extern` is an opaque constant (a type, no equations), so its callers still get definitions;
  effects are bolt axioms over observables that a `bin` trusts; not an IO monad.
- Deriving writes ordinary `fn` source the loader reads, found at use through a table keyed on
  the closed type; not trusted generated terms and not instance search.
- The int map's lookup and insert (`intmap.shard` `im_find`, `im_insert`) state the recursion
  they have, `(measure (struct m))` — a child of the map at each call; not `(measure k)`, the
  key: an `Int` measure gives a function no definition (`measure_type`), and the key is not
  what ends the walk. Assent: "Good. Let's change the two measure lines and see where that
  gets us." Both are definitions by it.
- A toolchain function that recurses on an integer states a `Nat` measure, `(measure
  (Int.natAbs n))`, and the proof of each descent stands beside it, over a fact of
  `kernel/descent.shard`; not the obligations left pending — every theorem resting on such a
  function would list them, and under the measure `im_split` stated, its key, the one it
  owed is false at -1, which a shift leaves -1; not all 83 such functions at once — first
  the three under which the most others stood (`util.shard` `show_nat_go`, `unify.shard`
  `inst_level_go`, `intmap.shard` `im_split`), to learn what a proof costs. Assent, of the
  three ways put to them (leave pending, prove all, pilot three): "C works -- pilot the three
  largest first. If that works, probably the answer is to fork out the bulk changes to opus
  subagents."
- Chosen in building the pilot, not put to the owner one by one. `im_split` takes over from
  `im_insert` the test that the two keys are the same, and its measure is the two keys'
  distances from 0 together: keys that differ are not both -1, so one comes nearer at each
  call — the function ends at every pair of integers and returns what it returned; not a
  guard that turns a negative key away — the map as written finds and parts negative keys,
  and a guard would change what it returns for them. The facts are a toolchain file of
  theorems alone, which `util.shard` and `intmap.shard` import, so it is in K's closure; not
  in `util.shard` — the int map imports nothing else. A measured function's obligation is
  stated over its type parameters first: over the data binders alone it left a type
  parameter free, K refused the statement, and a measured function with a type parameter
  had no definition (`definition_refused`); `im_split` is the toolchain's one such.
  One committed sidecar was made again with it (`examples/tactic/use_split.auto.shard`): a
  sidecar's key then took in the descent obligations of every module in its file's closure,
  which it no longer does (Proofs and automation, the key's policy part).
- The other integer measures the checker gets to were restated the same way, by three
  agents on disjoint files under one rule — no function's body changes, and the program
  text of the loader's closure stays byte for byte what it was, which it did —: 102
  functions more, 105 in all with 146 obligations, none pending. Assent to that plan: "Good.
  Proceed with the bulk when the pilot lands." Where the plain form did not fit, the measure
  was chosen so that the obligation is true of the function as written; not the function
  changed to fit a measure. A counter tested against 0 is measured one higher. A walk down
  lists is measured by Init's `List.length`, a `Nat`; not by the sources' own `len`, an
  `Int`-counting helper they then had — a fact about it could not stand in `descent.shard`,
  which `util.shard` imports. Two functions that
  call each other, one passing the counter on, take measures weighted so that the pass is
  paid for (`level.shard` `is_geq_core`, `is_geq_offsets`). Seven were left for the entries
  below: `k/inductive.shard` `fresh_univ_name`, whose counter nothing in it bounded, so what
  it would have owed was false; `kw.shard` `w_norm_ty` and `w_norm_tys` and four of
  `k/axioms.shard`, whose descent is by a counter and then by a list's length. One proof of the
  146 as delivered cited `Classical.byContradiction` to turn a `Bool` test into its
  comparison, and two functions listed `Classical.choice` by it; it is a case split on the
  comparison's decision now, and no declaration of the closure lists more than `propext`.
  `init.facts` takes one line, `List.length`: a measure is a part of its `fn`, and the
  table holds what the sources' forms name.
- Two functions that call each other over a term are measured by the term's derived size:
  `(derive Expr size)` beside the type, `expr.shard` `expr_eq` at one above twice its term's
  size and `expr_eq_core` at twice, the 12 descents proven beside them (since 2026-11-27 the
  two are `expr_eq_seen` and `expr_eq_core`, with the tree walk `expr_eq_tree` before them and
  `expr_eq` their caller: "The checker K" below); not the two written
  as one structural function — no body changes, and the program of the loader's closure is
  byte for byte what it was. Assent, of the two ways put to them (this group as a pilot, or
  the types that name each other first): "Good. Let's continue with the expr_eq group of
  functions."
- Chosen in building it, not put to the owner one by one. The Rust reader passes over a
  derivation of `size` written alone: its functions are definitions with no program, and the
  reader named the form unread, which failed its reading of every toolchain root once
  `expr.shard` held one — the first derivation in a toolchain file; one that writes
  functions is unread as before. The loader's reading of a build still makes the size's
  definitions; not passed over there as a `theorem` is — under a second, and no table takes
  a line for it. Four counters the checker came to behind `expr_eq` are restated by the
  forms of the integer measures (`k/tc.shard` `mk_binding_fold`, `k/add.shard`
  `ref_closure_ok`, `k/inductive.shard` `ivia_go`, `tactic.shard` `pat_fits`). Fourteen
  more it came to are left programs: eight in groups whose descent is by a counter and then
  by a list's length, as six were before (`inhabit.shard` `inhabit`, `matcher.shard`
  `mt_compile` and `mt_pat_term`), and the six of `spelling.shard` `sp_instance_go`, a
  group that hands its counter round, which ranks in the measures would pay for. The
  loader's search for a group is left as it is, and the checked load is slower by it
  (Measured; `OPEN.md` §1): ending a walk at the first function read that calls a program
  outside the waiting ones was tried on a scratch loader, gave the same records and took 4 s
  of 107 off, and is not in.
- The search for a group keeps how each reading of a waiting function ended — whole, stopped
  at a name the environment lacks, or not read — under the callee-variables it was read with,
  and takes it again while it holds. The search itself is as it was: its walks, its fuels,
  the waits it records; and what a callee is — waiting, a program, nothing yet — it asks anew
  each time, so a function that comes to wait ends nothing kept. A reading is forgotten when a
  function its form names is read and loaded, when a waiting function it names is, and every
  one at a form that is no function, a `use`, a `trusts`, an import, a fetch from Init and a
  file's end. Not the search made less often, or from the newest waiting function alone:
  which of its looks are idle hangs on its fuel and on the waits it records, and nothing
  showed the same groups would be found. It rests on one thing no load checks: a function's
  definition puts constants under its own name alone, so it changes the reading of a form
  only if the form names it (`OPEN.md` §4). A reading wrongly kept can leave a group without
  its definition; it cannot define one wrongly — a group found is read again in one state
  and K checks it. Assent, of the three ways put to them after `expr_eq`'s group doubled the
  toolchain's check (this, the remaining groups first, that landing taken back): "Let's go
  ahead with trying to fix the group search".
- A requirement key is made by the walk it always was, over names that carry their keys and
  declarations whose parts are kept. For each declaration a walk reaches, its term of the
  sum and the constants it cites, each with its key in the environment, are made once in a
  load (`reader.shard` `ReqNode`, `ReqMemo`, `req_node`); a step of the walk is then a
  lookup and hashes no name. The names, their order and the fuel spent are what they were,
  and whether a name is the load's own is asked of the scope at every step as before: the
  table that answers grows. The memo is one field with K's memo of axiom closures
  (`loader.shard` `Memos`), so it is kept, advanced and emptied where that one is, and on
  the same ground: an entry is a function of the declaration as the environment holds it.
  The reader's own key, at an `auto`, starts from no memo and keeps none — its environment
  holds matchers the load has not admitted. Not the keys of generated equations left out of
  the records: no stored proof is matched against one and it would take nearly all the
  cost, but a record would then say less than `LANGUAGE.md` gives it. Left as they are: the
  file's parts of the key, made again for each theorem, and the repeats among the constants
  a declaration cites. Assent, of the three ways put to them once the keys were measured
  (this, the equations' keys left out, nothing): "Let's proceed with 1".
- A `type` is declared with the types below it that it names. At a `type` whose field names a
  type K does not hold, the loader gathers the types below it in the file that it needs, as
  far as they are read in the scope it is read in — up to the next `use`, `trusts` or import
  — and admits them where it stands: of those not yet admitted, the one that needs the
  fewest with those it needs, as one declaration, again and again. Types that name each other
  are so a block of K's, and a type named above its form is admitted before the one naming
  it. Their records stand there; the program's declaration of each stands where its form
  does, so a program's text is what it was. Each type of a block has its acceptance, its
  `casesOn` — the other types' motives constant, as a nested type's auxiliary ones are — and
  its constructors' injectivity. Not a form written around the types of a group: functions
  that call each other are found without one, and the bootstrap's reader, the formatter and
  the classifier would each have to learn it. Not the sources rewritten to avoid the cycles,
  an arm as a pair inside its term: the language would still not take such types, and the
  loader's state would be a cycle still. Not admitted when the last type of a group is read,
  as functions that call each other are defined: a record's accessors stand between it and
  the next type, and would have no type to be read over. Types that name each other at
  different numbers of parameters are no block and stay programs with the reason
  (`block_parameters`), as does a type naming one below a `use` (`e_only_type`): neither
  loaded as a type of the logic before, and a refusal would take the program away. A
  derivation over a type of a block is refused (`derive_shape`), its size excepted (below).
  Assent, of the
  three ways put to them (this, a form around the group, the sources rewritten): "Agreed
  with updating the loader to handle this (option 1). Proceed."; and after it was measured,
  with the next entry's change in it: "Good, we can land this as built. Proceed with the
  remaining todo items."
- A function waiting for one declared below it is read again once that one has a
  declaration, and not before. After every function that loads the waiting ones are gone
  through as they were; one whose callee still has no declaration is left without a reading,
  on the ground that the reading would end at that callee as it did (`OPEN.md` §4). A
  refusal such a function would have met sooner is met when its callee comes, or at the
  file's end, where every waiting function is read. Not asked for, and put to them with its
  measurements: with the toolchain's types in the logic the checker reads a thousand
  functions more, in files that call forward throughout, and the loader's closure loaded in
  76 s for 36; with this, 49 s. Assent: "Good, we can land this as built. Proceed with the
  remaining todo items."
- Types that name each other have a size, and the functions that walk them are measured by
  it. `(derive T size)` on a type of a block gives each type of the block its size from its
  own recursor and each auxiliary type its from the recursors K names after the block's
  first type (`T.rec_N`), whichever type the form names; they are read off the recursor's
  telescope as a nested type's are, and every other capability stays refused on a block
  (`derive_shape`). One group is restated by them, as a pilot: `prog.shard` `calls_acc`,
  `calls_all` and `calls_arms`, each measured by the size of what it walks, with the 16
  proofs beside them in the fixed lines the toolchain's other descents use (`(rw h) (rw
  SIZE.eq_K) (arith)`). Not structural recursion for a group: of the 113 groups among the
  programs, 46 descend on one parameter per member. Assent, of the three ways put to them once the recursion the
  programs lack was read off the call graph (the groups whose descent is plain restated in
  bulk with the proofs left to the engine; the recursion no measure fits read first, with
  nothing built; this — a block's size and one group, then that reading): "Let's proceed
  with C".
- The toolchain's plainly recursive functions state a measure, and their descents are proven
  in the sources, beside the functions. Where every recursive call is on a part of a
  parameter or a counter less one, and the function was a program because it is a member of
  a group, walks a type that holds lists of itself, matches two constructors deep or counts
  on an integer, it states a `Nat` — a derived size, a list's length, `Int.natAbs` of a
  counter, a rank where a member hands its argument on whole — and each obligation has its
  `fulfills` in the fixed lines (`LANGUAGE.md`, the toolchain's own sources). No body
  changes: the loader's program text is byte for byte the one before, which each batch of
  the work was held to. Not the proofs left to the engine in sidecars beside toolchain
  sources: the engine does not find a share of these (`OPEN.md` §3). A function behind a numeral under a constructor pattern takes a change of its body
  first (below). A fact about a helper that returns a part of its argument is
  proven beside the `fulfills` that cites it, by induction where the helper recurses
  (`classify.shard` `live_arm_lt`). Two stated measures did not descend at their guard and
  are corrected: `template.shard` `inst_equations` and `define.shard` `ctor_locals`. Assent,
  of the three ways put to them (this; the kinds not yet tried piloted first; K's checker
  discussed first) and to the question where the proofs live: "The bulk's proofs can live
  in the sources, and the budget parameter in the eraser's environment walks sound
  reasonable. For K's checker, option 1 sounds reasonable for now. Let's proceed."
- A measure may have several parts, compared part by part. `(measure A B …)` is the pair
  `(Prod.mk A (Prod.mk B …))`, each part a `Nat`; the definer reads the measure's type and
  builds the order from it — Init's `Prod.Lex` over `Nat.lt`, well-founded by `Prod.lex`
  (`define.shard` `measure_order`) —, an obligation is a `Prod.Lex` statement, and a measure
  of one part is built and stated as before. Not one number per function with ranks: a
  descent by a fuel at one call and by a list at another, at the same fuel, has no single
  number — what is met at a lower fuel is computed and can be any size (K's checker's nine
  walks at one depth; `kw.shard` `w_norm_ty`, the first group written so). Not every walk
  spending the fuel: K's checker would give up on a long telescope or argument list that
  the C++ kernel it follows accepts. Not the checker's entry points handed to the walks as
  function values, the form of the Lean kernel written in Lean (`Lean4Lean`, where each
  entry is a field of a record indexed by the fuel): no program holds a function as a
  value, and a record of functions is no shape a call can be specialised at. Not
  an order of the author's choosing: `Nat` parts in sequence are what the sources' descents
  are. The cost: K does not evaluate through a recursive call of such a function, and a
  proof cites its equations (`OPEN.md` §3). Assent, of the three ways put to them for K's
  checker once its 60 functions were read call by call (this, with the checker restated in
  five places; the checker restated alone, its walks spending depth; the checker left a
  program): "For K's checker, option 1 sounds reasonable for now."
- K's checker is a definition of the logic. Its 60 functions that call each other
  (`k/tc.shard`, `infer` to `defeq_step7`) are one group, each measured in three parts: the
  depth, `(Int.natAbs d)`; a rank, the longest chain of calls below the function that stay
  at its depth (0 to 12); and what a walk or a loop of its own descends by — a term's size,
  a list's length, the fields left up to an index, the heartbeats left. The 189 descents
  stand at the end of the file, 169 of them by the rank alone. The code is restated in four
  places for it. The step of the depth stands where the depth is tested (`infer`,
  `whnf_core_c`), so that the guard's result is the step's ground (`rec_guard_ok`); every
  call sees the depth it saw. `reduce_nat` normalizes an argument one level deeper, past a
  test of the depth: not the argument at the depth it has with a fourth part for the
  heartbeat — a nested accelerator is a nesting like any other, the kernel written in Lean
  counts it so, and the term's own nesting was what bounded it. A loop goes round only when
  the heartbeat count advanced, under the limit, since it was entered (`loop_advanced`), and
  is out of heartbeats otherwise: not a count of rounds handed down, that kernel's form — a
  round that spent no heartbeat can only repeat itself, so the test refuses nothing that
  ended, and no signature changes. And `proj_walk_fields` answers `invalid_projection` at an
  index it has passed: it tested the index by equality alone, and its obligation was false
  as it stood — the reading of the checker had taken the counter for a descent. (An index
  is a `Nat` since: from 0 the count is never past it, and the test is the descent's.) Under the checker,
  `level.shard`'s `normalize` and the order it sorts by are definitions with no body
  changed: two facts about the helpers they recurse through and a weight written as a `def`.
  Assent as for the measure above; then, asked what stood in the way next:
  "Let's continue with the next chunk. What do you see as the next blocker?"
- No toolchain function matches a numeral under a constructor. The 21 that did — 29 rows: a
  byte at the head of a list, a constructor's field count, a de Bruijn index, a matcher's
  count of scrutinees — bind the field and compare it with `if`, or ask `starts_with_lit`
  where the row was the whole of a test off the hot path. The logic has no form for such a
  row, each of the 21 was a program nothing read (`no_l_identity`), and 425 programs stood
  above them. Not the definer taught to read the row: a change of the language for every
  file, made in the elaborator, whose own group already elaborates forms it built and is the
  furthest from a definition; and the rewrite is the one the reference gives for a `def` or
  a statement. Two helpers came of it, each for a branch the rewrite would have written
  twice (`elab.shard` `el_pat_var`, `list_mismatch`). The owner, of the two ways: "We can
  restate the 21 patterns. Proceed with that when practical".
- K's walks down a telescope and its three searches are definitions, and with them all of
  K's directory but the reader of an export's lines, a definition by a fact about the JSON
  parser (below). Each
  of the nine walks of the inductive-type checker (`k/inductive.shard`) spends a heartbeat
  at every binder it takes and calls itself only under a test that the count advanced, below
  the limit, since the walk was entered; the heartbeats left are the measure, and each of
  the 16 obligations is the test's own hypothesis (`a_advanced_lt`). The term gives none: a
  walk goes on with a body it substituted into, or with what `whnf` made of that, and seven
  of the nine had stated a structural descent on it. The heartbeat is the guard of the
  checker's three sites taken at a depth that passes (`a_step` over `rec_guard`): not a
  count of the walks' own, so the state's check has no new primitive and a walk draws on
  the budget the block's other checks draw on. The test refuses nothing that ended — every pass adds a heartbeat and
  no step takes one back —, and a block spends one more heartbeat for each binder walked.
  Not a count of binders handed down: `whnf` can unfold a result into more of them, and
  nothing in the declaration states how many. The searches got bounds their code tests. The
  fresh universe name is looked for among one more candidate than there are names taken,
  which always holds a free one; past them it answers nothing and the block is out of
  heartbeats, not a taken name. The auxiliary name of a nested occurrence and the worklist
  of auxiliary types stop at 100,000 (`nested_max`), out of heartbeats: the pin's two loops
  have no bound, and the worklist's measure had named that number without the code testing
  it. `k/refgen.shard`'s table of names recurses on the prefix a row binds, not on a
  helper's answer. One branch of `cit_binders` that tested the parameter count twice for one
  answer tests it once. The design was put with the checker's; then: "Good work. Let's
  continue with K's other walks while CI runs."
- A descent through a helper is a fact about the helper, proven once beside it. A walk of a
  term by its spine goes on with the head `get_app_fn` returned and the arguments
  `get_app_args` returned; `expr.shard` weighs a list of terms at each term's size and one
  (`exprs_weight`, a `def`) and proves that the head and the arguments together weigh what
  the term does, and ten units descend by what follows from it — the head smaller under an
  application, the arguments lighter than the term, an argument smaller than it. Not an
  induction in each of the ten, and not a fuel handed to each walk: the code was right as
  it stood, and what was missing was a statement about two functions. Two shapes had no
  measure and were restated. A function handed a head and its arguments apart
  (`tactic.shard` `tc_show_app`) showed the head by a call back to the printer, which no
  measure pays for when the list may be empty: it takes the constant's name now, and the
  head that is no constant is shown where the term is known to be an application. And a
  function that asked whether the argument list was empty matches on the term
  (`derive.shard` `dv_show_ty`, `dv_ty_s`): a row `(App _ _ _)` says what a variable row
  after `nil` does not. A merge sort's two piles are dealt by one function (`util.shard`
  `halves`), with the fact that each pile of a list of two or more is shorter, and the four
  copies of it are gone; a sort's last row is written out, `(cons _ (cons _ _))`. Not
  another sort — bottom-up, or by a count of elements, whose descents are plainer —: either
  orders equal keys otherwise, and the Init index and a dump are compared byte for byte.
  The unifier's twelve functions, which waited on the walks alone, are measured as K's
  checker is — the depth, a rank, a list's length — with no code changed: the two that test
  the depth and the walk of an argument list state it, and the nine that pass it on to a
  function that steps it state the stepped depth. A function stands below the type its
  signature names; four that stood above it were programs nothing read. The readers that go
  on from what a helper left of their input are measured by the length of the input, on the
  fact that the helper leaves no more than it was given (`initload.shard` `od_block_lines`
  over `take_line`, `sexpr.shard` `read_string` over `take_hex`, `json.shard`
  `parse_string` over `parse_hex4`): with them the whole s-expression reader is a
  definition. The way was the one assented for the bulk (above:
  "The bulk's proofs can live in the sources"); then, with the walks landed: "Good. Let's
  push on to the next chunk while CI runs."
- The JSON parser's three functions take a fuel beside the input, and the fuel is the input.
  A value, an array and an object go on from the rest a call of their own returned, and
  nothing they are given grows smaller at such a call. `json_parse` hands its input down a
  second time; each of the three answers `JErr` where the fuel is empty, a value's call of
  its array or object and an array's or an object's call of itself for the next member pass
  the fuel less a byte, and the measure is its length (twice it, and one more on an array
  and an object, which call a value at the fuel they have). The input left is never longer
  than the fuel, so the fuel is empty only where the input is, which is no value, and no
  answer changes. That was argued and tested when the fuel was built, and is proven since
  (the next entry): the parser before and after agree
  on every sequence of up to six of eleven tokens — 1,948,717 inputs, 1,509,842 of them
  refused —, and the Init replay and the Init index are what they were. Not a count —
  twice the input's length, one less at each call, as it was proposed and first built —:
  the entry would measure its input at every call, and K's reader of an export's lines
  parses each record off the whole rest of a chunk of 20,000 lines. Not the parser left a
  program: the index's builder and verifier and the load on demand waited on it, 21
  functions with its own three. K's reader of an export's lines did not come with them, as the
  proposal had said it would: it goes on from the rest the parser returned, and descends by
  a fact about the parser (the next entry). The owner, of a fuel or the
  parser left a program: "Agreed with giving it fuel -- proceed with A."
- K's reader of an export's lines is a definition by a fact proven of the JSON parser; not by
  a fuel of its own. `process_lines` states the length of its input as its measure, and its
  one obligation is `json_parse_lt`: a parsed value leaves less input than it was given. No
  body changed. The fact is proven in `json.shard` function by function — the blanks, a
  number, a string, a literal (`util.shard`), then a value, an array and an object together
  by induction on the fuel — with each call standing in the target: a result is measured by
  `jres_room`, the length of what it left and one more, 0 for an error, and a block takes
  its function's branches by `cases` on each scrutinee and `reduce`. By the same means the
  fuel's own claim is proven, `json_parse_fuel`: the parse is the same at every fuel as long
  as the input or longer. Not a fuel in `process_lines`: a body of K's directory changed,
  with a row never taken, on a fact not proven. The cost chosen: some 700 lines of proof
  that follow the parser's bodies and are typed again where a body changes. The owner, of
  the fuel, the proof or the reader left a program: "Let's proceed with proving the fact
  that the parsed value leaves less input. This seems like a reasonable point to stress
  test the proof system itself, unless you see a good reason not to."
- The eraser's readings of a type, and the evaluator's of the types an entry states, take a
  depth from their caller and are definitions by it. A type is read into the types it names
  — a type's arguments, an inductive's fields while its eligibility is examined
  (`erase.shard` `l_to_etype`, `ind_eligible` and their three walks), a package's fields
  (`binder_role`, `package_type`, `package_of`, `package_fields`) —, and the next term is
  one K computed or one the environment holds: nothing the function is given grows smaller.
  A caller hands down `(budget_depth)`, 8,192, as callers hand a telescope's walk its fuel;
  `l_to_etype` and `package_type` answer none where it is spent and read on at one less;
  the measure is the depth, then a rank, then a walk's own list or fuel. Not a measure over
  the names not yet seen, which the guard of the first reading suggests: it takes facts
  about the environment's table that are nowhere stated, and the second reading had no such
  guard. Not the two left programs: 316 programs stood above them. The cost chosen: a type
  that names types deeper than the depth is answered as no program type, or no package,
  with no record that the depth ran out — as a constructor of more than 8,192 fields
  already was. In `ev.shard` the depth of the door's reading (`ty_checked`, four functions)
  is the count of the program's declarations and is never spent — an inductive is opened
  while it is not among the seen, and those open are among them —, so no answer changes;
  that is argued, not proven (`OPEN.md` §4). Found on the way: the package reading had no
  guard, and a structure with a function-typed field and a field of its own type, as a
  function's parameter, sent the loader round without end; with the depth the reading ends
  in the time of any load and the function is a program, as over every type that is neither
  a package nor a program type (pin `package_recursive`). Not also a test of the
  inductive's own flag for recursion: the depth gives the same answer. The owner, when the
  walks were put to them with K's checker (above): "the budget parameter in the eraser's
  environment walks sound reasonable", and to go on: "let's continue with the eraser's
  budget". The value handed down, the answer where it is spent and the evaluator's count
  are the builder's, not asked apart.
- The classifier's reader of a written type and of a body is a definition by a fact proven
  of the helper it goes on from; no body changed. A type's reader and a call's hand the
  arguments written to `written_data`, which keeps those that run, and read what it kept:
  a list that is no part of what they were given. The fact is that it is no larger —
  `written_data_room`, by induction on the binders' flags with the call in the target, a
  result measured by `wr_room`, its list's size and 0 for a refusal; `written_data_le` and
  `type_args_le` state it of a result known by its equation —, and with `last_of_lt` it is
  all the reader's 39 functions cite: the two of a type are measured by the size of what
  they hold, the 37 of a body by eight times that size and a rank. Not a fuel handed down
  the reader: a body of 39 functions changed, with a row never taken, on a claim not proven.
  Not the reader left a program: 127 programs stood above it, 65 on it alone. The owner, of
  the six units left and my lean to this one: "Let's continue with the classifier's reader".
- The erasure of a term is a definition by its fuel, and the function that tests a fuel is
  the one that steps it. `erasure.shard`'s 39 functions hand a fuel round. `erase` tested
  it, and 19 other functions handed on one less, at 31 calls, without a test: nothing such a
  function knows of its fuel says that one less is nearer a bound, so no measure stated
  the step. `static_shape` went round on a lambda applied, at one less, with no test
  anywhere on the loop, and through `package_field_shape` on a term it built, at the fuel
  it had. Now `erase` and `static_shape`, the two functions the walk comes back to, test the
  fuel and hand on one less where they go round — `erase` at its three dispatches,
  `static_shape` at its own call and at `package_field_shape` —, and every other function
  hands on the fuel it was given. A function's measure is the fuel, a rank above every
  function it hands the fuel to, and the list it walks. Not the bodies kept under a measure
  staggered between the tester and the rest, as the definer's projection has it:
  `erase_cond` enters `erase` at its own fuel and calls members at it, and `static_shape`
  tests under `erase` at one fuel, which leaves no room for the half steps. Not a size of
  the term for the arguments erased at the caller's fuel: it takes facts about
  `get_app_args`, `drop` and `append`, and the terms the erasure builds must be stepped all
  the same. The cost chosen: what the fuel counts changed — every entry of `erase` costs
  one, where an argument erased through `erase_all` cost none and a lambda's body under a
  static argument two —, and `static_shape` refuses `erased_in_runtime` where the fuel is
  spent, where it read on. The budget is the 8,192 it was, and the deepest body of the
  loader's closure needs the same before and after (Measured). Found on the way: the
  loader's search for a group read a waiting function again for 16 callees at most, and
  `erase_const_at` names 17 members, so the group was never found and each member was
  recorded as waiting on another; the search has the bound of the load's own loop, 1,024
  (pin `mutual_wide`). The owner, of the five units left and my lean to this one, which I
  had described as "three one-token body changes, then the recipe": "Good. Let's proceed
  with the erasure unit". That description was wrong — it counted the three terms built at
  the caller's fuel and not the 31 steps without a test. Which function steps the fuel, the
  refusal in `static_shape` and the search's bound are the builder's, built and then put
  to the owner, who took them: "This works -- we can ratify the fuel discipline. Let's
  proceed with the next units".
- The evaluator's machine is a definition with no body changed, and the join-point pass
  with one row made a function. `ev.shard`'s `ev_call` already tested the fuel and stepped
  it; at one fuel the machine either opens a term into a frame and its first part or
  closes a frame, so its second part is twice the term's size and a weight of the
  continuation's frames (`kont_weight`), and its step into the arm a match picked descends
  by a fact proven of `pick_arm`. Not a fuel spent at every step: the machine's answers
  would change with it, and `ev.shard` is what "run" means (rule 21). `lower.shard`'s
  `lw_jp_named`, `lw_jp_lifted` and `lw_jp_tail` handed one term round, the last on a row
  that matches no shape; the row the first and the last ended on is `lw_jp_app`, which both
  call. Not the rows of `lw_jp_tail` written out one a constructor with a rank that reads
  the term's shape: seven rows and a measure with a case in it, for what one function
  says. The pass before and the pass after compile the loader to one C text. The owner's
  word for both is the one above, "the next units", of a list that named them with the
  loader's re-entry and the elaborator; the weight and the function are the builder's.
  Left where they were, each with a choice that is the owner's and was put to them: the
  elaborator (a depth its callers hand down, as the eraser's, or the size of its source
  with a weight that pays for the three forms it builds), the loader's re-entry (a bound
  on a derivation generating a derivation) and `run_loop` (a bound on a run's externs, a
  fact about the machine's halt, or a program). The owner, of the three and of the
  definer's request below: "On your decisions: 1: depth handed down, 2: do it with the
  elaborator, 3: leave it as a program, 4: do it before the elaborator, and do your
  research first, but mirroring lean's approach is a decent prior." So the elaborator
  takes a depth its callers hand down and the loader's re-entry is bounded with it;
  `run_loop`, a program by that word, is a definition by the first of its three since the
  owner chose it (above: a program's run with effects).
- A function defined by a measure takes evidence about its parameters, and the recursion's
  parameters are packed as Lean packs them where that is needed and as they were where it
  is not. The definer nested the data parameters' types in `PProd` as written, so a type
  that names an earlier parameter (`(hk (<= k n))`) left the tuple's type open — the
  obligation over it was no closed statement (`fvar_in_type`) —, and a proposition among
  the parameters did not fit a pair built at levels 1, 1 (`app_type_mismatch`). Now a pair
  is `PSigma` over its first component where a later type names that component, `PProd`
  where none does, and a proposition stands at level 0. Not `PSigma` at every pair, which
  is Lean's whole packing: the term of every function defined by a measure would change,
  and with it the obligations of 47 proofs in 11 files that spell `(proj PProd …)`, for
  no function that takes it today; where no type names a parameter the tuple is the term
  it was, held on the loader's closure (Measured). Not the evidence moved out of the tuple
  into the result's type (`∀ evidence, RET`): it is not how Lean packs, the prior the
  owner named, and it was not built to compare. Left as it was and written in `OPEN.md`
  §1: a group of functions that call each other takes no evidence. Asked for by the
  `compiler` branch for its buffer loops; the owner's word is the fourth above. Which
  pairs are dependent and the levels are the builder's, on that prior. The owner, asked
  whether the group's gap is to be queued: "We can wait on the group-with-evidence point
  until it's actually needed."
- The elaborator is a definition by a depth its callers hand down, and `elab` alone tests
  it. Its 34 functions took no measure on the source: `elab_list` elaborates the
  constructor chain it built from a list literal, `elab_match_lit` the `if`s it built from
  numeral rows, `elab_type` a head it read as a type. Every member takes the depth last;
  `elab`, which every cycle of the group passes through but a walk of a list at one depth,
  tests it and hands on one less at its 14 dispatches, and the other members hand on what
  they were given — the discipline ratified with the erasure —, so a member is measured by
  the depth, a rank above every member it calls at that depth, and the list it walks.
  `elab_op_at`'s call of itself for `>` and `>=` was the one cycle outside `elab`: the part
  that call reaches is `elab_op_go`, which both call. Callers pass `(budget_depth)`, K's
  8,192, and not a budget of the elaborator's own: K already refused a term nested deeper,
  so one number bounds a term, and the elaborator's refusal (`term_depth`) comes first and
  says what to do. Not a wrapper that keeps `elab`'s three parameters for the 36 callers
  outside the group: the eraser's callers pass the depth where they call, and a caller
  that holds one can hand on its own. The cost chosen: every caller states the depth, and
  a list literal costs a level for each element — 8,190 at most, as K held it (Measured).
  The loader's re-entry is bounded the same way: `load_derive` tests a depth and hands on
  one less, a file's forms are loaded at `(derive_depth)`, 1, and a `derive` among the
  forms a derivation generated is refused `derive_generated`. No capability generates one,
  so the refusal has no pin, and the bound states what the code did; its six functions
  state their measures and wait on the loader's units below them. The owner's rulings are
  the first and the second above, and then, of the plan: "Proceed with the elaborator".
  Which function tests, the budget's being K's, the refusal's name and text, `elab_op_go`
  and the re-entry's depth of 1 are the builder's.
- The proof steps' loops, the producer's ladder, the loader's reading of a `fn` and the
  loader's driver are definitions. Steps moved to the function that tests, by the
  discipline: `reduce_loop` tests the budget and hands `reduce_step` one less, which handed
  it back less one untested; `eng_solve` tests the depth and hands `eng_induct` one less,
  where `eng_induct_on` stepped it three calls on; `settle_missed` tests its fuel before
  anything else — every row of it answered the same at a spent fuel — and a fact says that
  a reading to be made again was given a fuel of at least 1 (`settle_missed_ok`), which
  `flush_fetching` and `load_decl_fetching` descend by as the checker's loops do by
  `rec_guard_ok` — an implementation's check keeps the readings left in its frames and
  states no descent for them. `load_fn_with` and `load_template` each test
  the fuel they step, and state both fuels and a rank. In the reading of a module with its
  imports the depth is stepped where a module is opened, by the function that tests it
  (`path_open` refuses below 0; `load_need` descends by it): a module's forms are read one
  below the depth its import passed, and an import in an implementation's check is opened
  at the depth of a root's module. The base is asked for at the depth of the reading that uses it, and `load_need`
  tests before it steps into the base's source (`(< fuel -1)`): the last file asks for the
  base at -1, so the test turns away only a base that asks for itself. The loop's two
  (`mod_follow`, `load_need`) are measured by the depth plus 2, a rank and the steps left; the
  re-entry's six by their depth, a rank and a list; the loops by their counter.
  `probe_reach` matches on `probe_fn` called at a fuel of 1,024, and its `Nat` measure was
  held back while K's check of its equation did not end; it stands since K takes a stuck
  major apart as written (below, "The checker K and the Init import"). Not the budget
  handed to `probe_reach` as a parameter, so that it is a variable there: that hid the cost
  at one site and left it for the next function that writes a budget as a numeral. The
  owner's words are the ones for the units, and of the cost when it was put to them:
  "Find and fix the blowup problem."; what was built is the builder's.

## Programs and the back end

- A program is read from the source and the types its binders state (`LAW.md` rule 24), so the
  Rust evaluator can come to read every program and the toolchain's own files can become ordinary
  ones; not type inference in the Rust evaluator — the elaborator, the erasure and K's type
  checker, about 19,400 of the toolchain's lines, inside the bootstrap; not
  a seed — the Rust evaluator running the erased form a previous toolchain wrote, so that the
  bootstrap no longer runs the sources. Assent: "Let's adopt it and begin."; and once every
  program the tree writes read the same both ways, "ratify it".
- The classifier writes the entries the erasure writes by sharing its tables (`prog.shard`:
  `realization_of`, `realization_expr`), and types a body before it writes a row's expression;
  not a second copy of the erasure's cases.
- Which written arguments run is read off the head's declared signature — K's constant by the
  roles the erasure reads (`erase.shard` `tele_of`), or the binders of the `fn` being read — with
  `@` naming every binder; not a table of Init's names kept beside the registry.
- A call that leaves a runtime argument implicit is refused by the classifier
  (`unwritten_argument`) and the source writes it: `Byte.decEq` in `std/derive.shard` writes
  `(@BitVec.toNat 8 …)`; not the classifier inferring it, which is unification. Follows rule 24.
- In a load that checks, the classifier passes a written proof over only in a function the
  typed route has read; where its reading is the only one a written proof is
  `unchecked_proof`; not passing proofs over everywhere — a body the logic never read would
  then take a `Fin` on a proof nothing checked (pin `dif_scope`).
- A build's load (`--unchecked`) passes over what is proof — a `theorem`, a `fulfills`, a
  proof written inside a `fn`, the equations of a supplied `realize` with the theorems its
  clause names — and reads each function as the Rust reader reads it; the check of the same
  source is the load without the flag (`toolchain_check.sh`), which also holds the checked
  reading's program to the Rust reader's text. Not checking them in every build — each of
  the 32 roots would prove again what its closure states, the loader's own on the bootstrap
  —; not the load error a `fulfills` was there, the function it names being a program that
  owes nothing; not the proofs kept in files outside every build's closure — a function and
  the proof that it ends would be edited apart. Not a proof written inside a `fn` refused
  under the flag, which is how it was built first — the agent's choice, by the rule of the
  entry above, never ruled —: a file that holds such a function, the library's list file
  among them, could then stand in no toolchain closure. The owner (2026-12-12): "I was under
  the impression it would be implemented such that definitions that used theorems etc would
  still be imported and used, since they still contain a valid program once erased." …
  "Omitting the checked systems when bootstrapping the checker is valid so long as those
  checks are validated elsewhere for that source. My intent was that we could cut the slow
  validation passes when we are suffering from bootstrap inefficiencies, and so long as that
  source was only the content we were already checking in our CI the omission was harmless."
  (Given with its reason: `LAW.md` §6, 43.) A `fn` or a `realize` that takes a function, a
  template, is read from its source under the flag — its signature, and each instance a call
  demands (the entry "An instance is read from its template's source", below); not the form
  passed over and its call refused, which is how the flag was built first and which kept
  every function of the library that takes one out of the toolchain's sources. Such
  a load asks the export for no constant that only a `theorem` or a `fulfills` cites: the
  table the bootstrap reads Init by (`kernel/init.facts`, made under the flag) would else
  take a line for each lemma a proof names, and every new proof would send it to be made
  again. A lemma that a proof inside a `fn` names does take a line, its form being read.
  Said to the owner and accepted as the trust it is: the check a build omits is run by the
  checker built from the same source.
- A function that is only a program builds and reads the registry's rows by the table the
  erasure reads; not the classifier refusing every row's constructor so that the two routes
  could not disagree on a representation (pin `row_e_first` stated that).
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
  twins). Not the elaborator's order followed by every reading, which is how it was built
  first: the classifier and the Rust reader each carried a copy of `elab_args`' passes, a
  lambda's result was whatever that order had fixed by the time the lambda was met, else its
  body's own type, and a change of the elaborator's order — two were made for the sake of
  proofs — would have had to be made three times, the Rust reader, which K runs on, held to
  the habit of a component nothing trusts. Not the same rule without the written result: a
  lambda's body would be searched for whether it states a type, where now its signature is
  read as a named function's is. Not the result written on every lambda: in a proof, a
  statement, a `def`'s value and a `dite`'s branch nothing reads a lambda without
  elaboration, and a goal prints the short form. Not the type arguments written at the call.
  In the body of a `fn` or a `realize` — not of a `def`, a recursive one neither, which is
  read by the same code and is no program — the elaborator refuses the short form of a lambda
  that is a function at run time — a binder that is data, a body that is data — (`lambda_result`),
  so that a load that checks accepts no lambda a build does not read; and it reads a lambda
  that states its result in its first pass, the type being written. A proof or a type the
  body writes is read with that refusal off — an argument at a proposition or at a sort, a
  `let`'s binding at one (`elab.shard` `el_at_type`) —: its lambdas are erased with it and the
  reading of programs alone never meets them; the argument's type is looked at only where its
  source writes a lambda. A derived equality's function writes such proofs — `(congrArg (fun
  ((t T)) (proj …)) h)` —, and the loader's pins `derive_containers` and `derive_params`
  hold it. Its order for everything
  else is its own, and it may refuse a call this rule reads (`OPEN.md` §1); on what it accepts
  the readings agree whatever that order is — the stated types are the true ones — and the
  comparison of their programs holds them to it (`--both`, `parity_test.sh`,
  `toolchain_check.sh`). The owner (2026-12-13), of the two options put to them, the order kept
  or the language changed so that it cannot matter: "I lean towards the second if you think
  that would lead to a cleaner language overall."; and of the change as then recommended:
  "Agreed, let's do it." (`LAW.md` §6, 45.)
- A type the reading holds for a term between its passes stands in the body as read, as the
  typed node with no binder: `(ELam nil T v)` is v held at T. Two things are held so: a
  `let`'s binding at the type it states, and a template's call at the closed type expected of
  it where the template's result is over a type parameter. The pass that settles the
  operators reads the term at T; the term's own type is T (`c_type`, `own_type`); the pass
  that takes instances walks it, and takes a held call's instance at the type arguments the
  arguments state and then T fixes — the substitution the arguments were read by
  (`take_held`, `tm_solve_at`) —; and it is written out as the term (`expand_rows`), so no
  program holds one. Before it, a binding's stated type was dropped where it was read — `(d
  Int (- 1 2))` subtracted as `Nat` does —, and a type argument that only the expected type
  fixed was read off the arguments again with nothing expected: the instance named at `Nat`,
  or refused as open. Not a node of its own in `prog.shard`: ten passes outside the
  classifier would each carry an arm for a form that never reaches them. Not the binding
  settled where it is read: the settling is not idempotent — `(- 1 2)` at `Int` is the bare
  `-`, and read again with nothing expected it is `Nat.sub` — and the variable's type would
  still be lost to the passes after. Not the expected type handed down through the pass that
  takes instances: a second copy of the settling pass's propagation. Not each data argument
  marked with the type it was read at, which was built first: it named the instance where a
  data argument stood at the type parameter and left the call refused where none did. A
  function's type parameters are among the bound names while its body is read (`BdType`:
  itself in a fn, the instance's type argument in an instance), so a binding's type that
  names one is read; a type no E type is read from states nothing, as before.
- Numeral rows and a `let` of several bindings are written by the classifier as the
  elaborator reads them — tests in row order, a let in a let; not the erasure folding its
  tests back into a match.
- A function that is only a program passes a lambda, a constant of the registry or a package:
  the classifier lifts and names as the typed route does, and the instance's program stays
  the erasure of the template's elaborated body; not such a function refused for want of a
  reading in the logic, as it was.
- The reading of programs alone reads the signatures of a file's functions and host calls
  before any of its bodies (`classify.shard` `sigs_ahead`, kept beside the table's
  declarations and found where the table has none: `etable.shard` `es_find_sig`); not a
  function's types from its declaration on, which it had. A call's arguments are read at
  the callee's parameter types and the call at its result type, and a callee declared later
  in the file had neither yet — only its identity and arity were registered ahead —, so an
  argument's operator was settled by its operands: `(f (- (List.length a) (List.length
  b)))`, `f`'s parameter an `Int` and `f` declared below, read `Nat.sub`, which stops at
  zero, where the typed route and the Rust reader read the integer's. A build of a
  toolchain root reads by this reading; the parity test and the kept check compare it with
  the other two and refuse a tree in which they differ. Read in every load, not only
  a build's: a load that checks reads a function the typed route leaves a program
  (`e_only_type`) where it stands, before its callees. A signature that does not read is
  passed over, its own reading saying why; a template's is its own entry already
  (`src_templates`). Not the functions read in the order of their calls: two that call
  each other have no such order. Pin `v3/pins/readings/forward.shard`, held by
  `plain_test.sh` to the Rust reader's text under both loads.
- An instance is read from its template's source where no typed route reads the template — a
  build's load, and the Rust reader always (`classify.shard` `classify_instance`, the Rust
  `plain/read.rs` its twin; `LAW.md` §6, 43: "Anything ev.shard runs is something the rust
  boostrap should learn to do eventually"). The rule is one sentence: the template's binders,
  result, measure and body are read as the `fn` they are with each `(T Type)` binder at the
  instance's type argument and each function-typed binder standing for its shape — a call
  of it is the call of the shape's function at the instance's captured parameters and then
  the arguments, and passed on to a template it is that function applied to those
  parameters. The captured values are the instance's leading parameters, shape by shape; the
  body's names are read in the scope the template was declared in, and the instances it
  takes are named in the taker's. A load that checks still builds an instance as the erasure
  of the template's elaborated body (`template.shard` `build_program`), and under `--both`
  reads it from the source too and compares the two programs. Not the template's body read
  once into a term with a node for a static parameter and instantiated by substitution: an
  operator in the body is settled by its operands' types, which the instance's type
  arguments fix, so the reading wants the closed types anyway. Not the source rewritten to a
  first-order form and handed to the reader of a `fn`: a shape's function would be written
  where a binder of the template can hide its name. Not built: a package, a structure of
  functions passed to a template — its fields are read off the constant's value by K's
  reduction, which the source does not write (`OPEN.md` §3); a template with a package
  binder is the typed route's alone, and under the flag its call is refused. Under the
  flag a static parameter may stand under a lambda, which the check of the same source
  refuses (`template_escape`): a type error is not refused there either.
- The Rust evaluator reads a closure by the classifier's reading written again in Rust,
  function by function, and takes what that reading asks K about a constant of Init from a
  table the loader prints from K (`facts.shard`, `load --facts`); not K or the export read in
  Rust, and not the roles written by an author in the source. For an ordinary closure the
  table is made when a test runs.
- For the toolchain's own closure the table is a file of the tree (`v3/kernel/init.facts`),
  printed by the loader from K, which the bootstrap believes (`LAW.md` §4) and
  `parity_test.sh` has K print again and compares; not the same facts as constants in the
  Rust reader, written by hand where the file is printed. The owner chose the file.
- The Rust evaluator has that one reader, for the toolchain's sources and for any program; not
  a second, flat one for the toolchain (one name per declaration, a citation resolved by its
  suffix), which let a toolchain file be something no ordinary file is. The reader that reads K
  is 3,600 lines where the flat one was 900 — the trust base's engine grew by what reads names,
  modules and views — and `parity_test.sh` holds it to the loader's program on every toolchain
  root. The direction is `LAW.md` §6, 10.
- The Rust reader links every view it loads to its implementation; not only a directory named
  as a root, the loader's rule, which is where the implementation is checked: the Rust side
  checks nothing and a run needs the link. A comparison with the loader names the directories
  to it.
- The Rust reader reads a `structure` of a closure off its form, where the loader asks K
  (`plain/structure.rs`): the constants K holds of it by name, and on its first citation by a
  program form an E type where every parameter is `(x Type)` or `(x Prop)` and every field is
  a proof or at a type a program holds — whether a field is a proof being the classifier's
  own test of a written type, by its head. Not the rule it replaces, by which every structure
  was a package: a function over a structure of data had no program and nothing said so — of
  pin `struct_proj` the reader printed nothing and exited 0, of the new pin 8 lines of 45.
  Not a table of facts about the closure's own structures, printed by the loader as Init's
  constants are: the toolchain's closure is read by a table kept in the tree, and one that
  every edit of a structure must print again would be a generated file where the form states
  the same. Not a reading in silence where the form does not settle what K answers: such a
  structure is named once as unread and a fn with a binder or a result at it is left out —
  a false alarm where the loader reads such a fn by the type's name, and never a line the
  loader does not print. So a package is only what the form shows to be one — every field a
  proof, data, a function over a program's types or a package, one function at least —,
  where the first build took any field at a function type for one and dropped in silence
  what the loader reads: a proof that quantifies over a proposition, a function from a
  proof. And a field whose type names what two declarations answer is no reading, where the
  first build read a later `type` of the file in the place of the imported definition K
  had read: a field of data where K holds a proof, and a wrong line. Both were found by a
  review that ran the two readers on some fifty probes, before the change was pushed.
  With it `make` and `with` over a structure, as `record.shard` rewrites them, and an
  `inductive`'s place among the propositions from the sort it writes. Not built: an
  `inductive` that is data as a program's type — nothing in the tree has one in a program,
  `type` being the data form —, so a structure with a field at one is named as unread; and a
  parameter `(a (Type u))`, which K itself refuses of a structure with a data field
  (`field_universe_too_big`). The owner's word, given for the text type of ruling 61 where
  the reader's limit had shaped the library's design: "If the Rust reader is forcing the
  library into an odd shape, then we should fix the Rust reader first." The design inside it
  is the agent's, reported with the change, the reader being trusted (`LAW.md` §4).
- The runtime's seven cells — a comparison's `True` and `False`, the `Cons` and `Nil` of a
  symbol's bytes, the host's `Some`, `None` and `Pair` — are the constructors of Init's
  `Bool`, `List`, `Option` and `Prod`, by identity, on all three engines; not a prelude of
  the toolchain's own beside Init's types, and not a constructor so named in whatever type
  declares it — a program's own `(Pair …)` is its own, and the back end refused such a
  constructor at another place in its type. A native binary still finds the World's cell by
  the name `World` (`OPEN.md` §4).
- The toolchain writes Init's constructors under Lean's names, opened by name in each file
  (`(use Init.List cons nil)`); not the namespaces opened whole — its own `append`, `take`
  and `drop` would then meet `List`'s and be refused — and not its old capitalised names
  kept (`LAW.md` rule 17).
- K's sources call the library: `append` and `reverse` in `v3/kernel/k` are Init's
  `List.append` and `List.reverse`, run as the programs of `v3/std/list.shard` (2026-12-12)
  — 131 call sites, the first of the toolchain's own helper functions (`kernel/util.shard`)
  to give way to the library's. The owner: "Having the kernel start depending on our
  standard library is something I think we should consider doing now, for that same reason
  about investing in the system. The way I see it, the kernel source is a declaration of
  what logic is required to manipulate, check, and evaluate shard. What that logic is
  written in only matters for how easy it is to maintain and how useful it is -- and having
  it use our standard library is a good dogfooding point if nothing else." (`LAW.md` §6,
  43.) K imports the library's file whole, as any program does; not a file of the library
  made for K — the four programs it needs set apart from the lemmas —, which was built
  first because a build could not read the whole file: the build's read was mended instead
  (the entry on a build's load, above), and K's check and the table of Init's facts carry
  the rest of the file — of the thirty lines the file added to the table's 72, 23 are for
  what K does not call.
  Not the helper file's other functions then: `nth`, `take` and `drop` take an `Int`
  where the library's take a `Nat`, and K's sizes changed type first (ruling 43: `Nat`
  for sizes; a list's length is the library's since, and K's own calls of those three:
  the entries "A list's length" and "K's own files take an element" below). The call is written `List.append`, not opened as `append`: the
  helper file's own `append` stands in every other toolchain file, and a citation two
  visible names answer is refused.
- Two of K's helpers are the library's `List.map` at an accessor (`k/inductive.shard`
  `all_names`, `ctor_names`; 2026-12-13): the toolchain's first calls of a function that
  takes a function, each an instance — `kernel.k.List_map_….of.kernel_k_it_name_0` and
  `….of.kernel_k_ctor_name_0` — that a build and the Rust bootstrap read from `List.map`'s
  source. Chosen so that the reading of an instance from source has a consumer in the
  toolchain, and the one every gate runs: the two are on the path of every inductive type
  K admits, the replay of Lean's library among them. Not a function of the facilities
  (`v3/meta`), which would have kept the new reading off the checker's own path: the
  ruling asks that K be written on the library (`LAW.md` §6, 43), and what is trusted of
  the Rust reader is the same reader either way. The agent's choice of consumer, said to
  the owner with the landing; cheap to take back — two functions of three lines.
- The sizes of `kernel/level.shard` are `Nat` (2026-12-13): a level's offset under its
  successors, a level's depth, the fuel of the comparison of two levels — the first of K's
  modules on ruling 43's "Nat is the natural tool for sizes", and the one module converted
  before the rest is sized: none of its sizes leaves the module but a depth one test reads.
  A size is a length, a count, an index, a depth, a fuel, an offset; not an id (a
  metavariable's number stays `Int`), a kind code, a byte or a sentinel. A `Nat` counter is
  its own measure: the test is `(= k 0)`, the step `(- k 1)`, and the descent Init's
  `Nat.sub_one_lt` at the test's hypothesis; not `(Int.natAbs k)` past `(<= k 0)` with
  `natAbs_pred` over an `arith`, the form the module had (thirteen absolute values, gone).
  `-` on a `Nat` is `Nat.sub`, which stops at zero where the integer went below: each of
  the module's nine steps stands under its counter's test, read one by one; a step that
  did not would be rewritten, not converted. A `Nat` handed where an `Int` is expected is
  the integer it is, in every reading (the depth a level is printed with). The maximum of
  two depths is `max_nat` beside `max_int` in `kernel/util.shard`; not Init's `Nat.max`,
  which has no program — the library's to give when the helper file is folded into it.
  What the change cost is in Measured. K's own counters followed (the entry after the
  next), then a list's length, the indices and counts K's data carries, K's own calls of `nth`,
  `take` and `drop` and the facilities' (the four entries after that); not converted: a
  literal's value (`OPEN.md` §3).
- `Nat.sub` is an operation of the runtime (`rt_nat_sub`), kept under its own name by the
  lowering as `Nat.land` and its like are; not the expression `(if (< a b) 0 (- a b))` it
  was lowered to. An `if` that stands as an operand is lifted to a function of its own
  (the lowering's pass JP), so each `(f (- k 1))` at `Nat` was a call of a lifted function
  — a comparison, a branch, the subtraction, the call's count — where the same step at
  `Int` is one inlined operation; with K's counters on `Nat` that is the step of every
  recursion that counts down. The operation is the expression's: zero where the first
  operand is the less, the integers' difference otherwise, and no test that the operands
  are naturals, as `Nat.land` has none (no typed program reaches another). The six
  division rows stay expressions: nothing has shown one on a hot path.
- K's own counters are `Nat` (2026-12-14): the checker's depth — the budget `infer`, `whnf`
  and `is_def_eq` are given and step down past a guard —, its heartbeats, the depth of an
  axiom closure and the fuels of the reference closure's two walks; what stays inside K's
  directory but for a field of the checker's state (`kernel/expr.shard` `St`). The depth
  is the first part of the measure of the checker's 60 functions as it stands, `(measure d
  RANK …)`, and of their 189 descents the 169 that compare two ranks are untouched; the
  eleven where the depth falls cite the guard's fact, which now says what the step needs —
  `rec_guard_ok`: the depth less one is less —, or are one `arith` past the test. A loop's
  third part is the heartbeats left, `(- LIMIT COUNT)`, a `Nat` difference `arith` reads.
  Nine lines of K's view change type with it — the five calls that take a depth,
  `ctx_new`'s heartbeat limit, the two budgets, `limits` — and no caller changes: the
  facilities hand `(budget_depth)` to fuels of their own that are `Int`, and a `Nat` where
  an `Int` is expected is the integer. Three walks counted down past `(< fuel 0)`, which
  on an integer is a round at zero too: they test `(<= fuel 0)` and their constants are
  one more (`ax_depth` 1,000,001, `ref_fuel` 100,001), the rounds what they were; not the
  constants kept and a round fewer, which no test would show and is not taken for that
  reason. Every `-` on a converted value stands under a test: the checker's eleven steps
  of the depth each under the guard its descent's proof cites, the walks' under their
  own; `block_closure` steps the depth it was handed past `closure_of`'s test alone, and
  at zero answers what the integer did. Left on `Int` by this step, each fed by a size K's data
  carried or by a list's length, both `Int` then: the walks to a field, a parameter or a
  major premise by its index, the fold over a list's length, the auxiliary types'
  worklist and the name tries beside it, the fresh universe name's tries, a block's walk
  — nineteen measures through `Int.natAbs` of 94, twelve of which went with the data's
  sizes (the entry after the next). Left still: the literal arithmetic (`nat_gcd`,
  `nat_pow`, `nat_bytes_go`), whose numbers are a literal's value and no size; and four
  loops in the generator of the reference rows, two of them over sixteen buckets where a
  `let` stands before the comparison of the obligation and `arith` reads no comparison
  through one.
- A list's length is Init's `List.length` in the toolchain's sources (2026-12-14), run as
  the library's program: the helper file's `len`, which counted in `Int`, is deleted, and
  its 520 calls in 57 files — K's, the facilities', the compile system's four and the
  search's — are the library's; `kernel/util.shard` imports `v3/std/list.shard`, so the
  lowest toolchain file stands on the library and the checker's file no longer imports it
  for the rest. The first of three steps the owner released as "the list helpers" and the
  data's sizes (`LAW.md` §6, 43): a length is a size PRODUCED, and a `Nat` where an `Int`
  is expected is the integer it is, so it goes first and almost nothing but the name
  changes; the sizes K's data carries go second; `nth`, `take` and `drop`, which CONSUME a
  size, go last (the second and the third are the entries below; the third came out as
  K's files first and the facilities' after them). Not the four helpers together, as first put to the owner: in K nearly
  every index `nth`, `take` and `drop` are given is a size of the data — a count of
  parameters, a field's index —, and converting them before the data would have put some
  fifty `Int.toNat` into the checker's source for one landing. Not a `Nat`-counting `len`
  kept in the helper file: one spelling a concept, and Lean's name where Lean has one
  (`LAW.md` rule 17).
  What reads differently once a length is a `Nat`, each met by the type check or looked
  for: an equality of a length with a compound `Int` is refused, the first operand's type
  being the second's — written with the length second, eighteen times, by a script; an
  ordering of a length against an `Int` is refused, and `>` is `<` with its operands
  swapped — a counter of the function's own became a `Nat` where it was one (`count_true`,
  `restore_app`'s count of parameters, the position `quot_reduce_rec` reads, whose "neither"
  is 0 where it was −1), and the length was written `(Int.ofNat (List.length …))` against a
  size of K's data or of a matcher's description, six times — the three in K are gone
  with the data's sizes, the three of the facilities stand (`erasure.shard`
  `proj_fn_app`, `erase_matcher`; `realize.shard` `pj_leaves`) —; a difference of two lengths bound by a `let` that states no type
  is `Nat.sub`, which stops at zero where the integer went below, and type-checks all the
  same — the one in the tree, the loader's test of a file name's suffix, now compares the
  lengths before it subtracts; one more states the type it had (`finder.shard`
  `find_site`). That one was looked for: every function of the 32 roots' closures was
  compared as a program before and after, 17 of 10,889 differing beyond the name and one
  in its count of `Nat.sub`. And three functions hand a length less something to a
  function declared below them in the file, whose parameter is an `Int` (`loader.shard`
  `forks_agree`, the search's `add_holes` and `alts_hole`): the reading of programs alone
  had no types for such a callee and read `Nat.sub` there, the parity test and the kept
  check refusing the tree, until it read a file's signatures ahead (the entry on that
  reading, above).
- The indices and counts K's data carries are `Nat` (2026-12-15): a bound variable's index
  and a projection's (`kernel/expr.shard` `BVar`, `Proj`), a term's range of loose
  variables, a definition's height, and a declaration's counts — parameters, indices,
  fields, motives, minors, a constructor's place, the nested auxiliaries
  (`kernel/decl.shard`) —, with every counter of K those feed: the fold over a binding's
  variables, the walks to a projection's field, to a recursor's major premise and down a
  telescope's parameters, the inductive checker's record of a block and its indices over
  the block's types and constructors, the worklist of auxiliary types and the tries for a
  fresh name, the lifting, lowering, instantiating and abstracting of loose variables.
  The second of the three steps (the entry above). Twelve of K's measures through
  `Int.natAbs` are gone — a count is its own measure, and a walk up to a bound descends
  by the difference, which `arith` reads —; seven are left, three in the literal
  arithmetic and four in the generator of the reference rows, on no checking path. K's
  view changes in no line.
  What K no longer tests is a negative projection index (`infer_proj`'s first test, and
  its hypothesis in five descents): none can be stated. What could state one is refused
  at the two places where a number comes in from outside the types. The import reads an
  index or a count of the export as an integer and takes a negative one for no field
  (`k/import.shard` `fnat`: Init's `Int.natAbs` past the test, the one program the
  registry has from `Int` to `Nat`; hostile battery, case 23). The elaborator refuses
  `(proj S -1 x)` where it is written, `bad_projection` as before — K refused the term
  then (pin `proj_negative`). A block declared with a negative count of parameters was
  refused by K before too (probed through the raw entry at −1 and −2): nothing that was
  accepted is refused, and nothing refused is accepted.
  `-` on a `Nat` stops at zero. Every difference of a converted value was read, and every
  function's program compared before and after — 11,388 functions of the 32 roots'
  closures and of eight roots outside the inventory, by the Rust reader: 108 differ, 17
  of them in a count of `Nat.sub`, each a step under its own test or under a check made
  before it. Three are worth a word. A binder's range is `(max rd (- rb 1))`: at a closed
  body the integer went to −1 under a maximum with a range, and `Nat` stops at 0, the
  same maximum. A constructor's count of fields is its binders less the block's
  parameters, taken after its type was checked to end in the type at those parameters,
  which a type with fewer binders cannot (Lean asserts the same there). And the test
  that a nested occurrence's argument is its parameter's variable, `k = offset − 1 − i`,
  is written with no difference, `k + i + 1 = offset`: on `Nat` the difference would
  stop at zero and equal the variable 0 where the integer equalled none — `cu_expr`'s
  tests keep it from there today, and the test does not lean on them. A block's walk
  counted down past `(< fuel 0)`, a round at zero too: it tests `(<= fuel 0)` and starts
  one higher (`block_fuel` at 2), as the three walks of the counters' entry.
  Not a literal's value (`LitNat`): no size, and its conversion is the checker's literal
  arithmetic — `/`, `mod` and the bit operations at `Nat` are other entries of the
  registry than at `Int` —: a step of its own, not released by "sizes". Not the
  facilities' own counters: in `v3/meta` a type changed where it holds one of K's sizes
  (a field's index among a structure's aliases, a constructor's count of fields in what
  the matcher and the elaborator hand each other, a definition's height, the depth an
  alternative's variables are read under), a `Nat` read into an `Int` counter is the
  integer it is, and one count of the E table's stands beside K's as `(Int.ofNat np)`.
  In the compile system three comparisons of an index with an `Int` are written for it
  (`walk.shard` `tw_ends_in`, `tw_tuple`; `stop_walk.shard` `st_same`): an equality
  takes its type from an operand that is a name before one that is compound, and of two
  names from the first — in two the `Int` stands first, and in the third, whose other
  side is a difference, the index is written `(Int.ofNat i)`. What it cost is in
  Measured.
- K's own files take an element, a prefix and a suffix of a list by Init's
  `List.get?Internal`, `List.take` and `List.drop` (2026-12-15), run as the library's
  programs: the 47 calls of the helper file's `nth`, `take` and `drop` in
  `kernel/expr.shard` and K's directory. The third of the three steps (the two entries
  above), and of it K's part alone. In K every index those calls are given is a `Nat`
  since the data's sizes are, and the rename is the whole change but for one site.
  The facilities' calls, 151 in 35 files, were not in it, though the step as it was put
  to the owner had them: a trial of the rename there refused 44 functions at its first
  pass, each handing a list an index that was an `Int` of the facilities' own data, and
  what converting that data takes was put to the owner (the entry below).
  Two sites are rewritten, not renamed. Each takes an element at a difference of two
  indices that the integers let fall below zero, where the helper answered none; a
  `Nat` difference stops at zero and takes the first element — the rename alone loads
  checked and clean and computes that. `cheap_beta_reduce` selects an argument by
  `i − k − 1`, `i` the lambdas stripped and `k` the body's variable: for a variable from
  further out the term is left alone, and the test is written, `(< k i)`, which Lean
  asserts there. `instantiate_go` takes `subst[i − s1]`: a variable below `s1` is kept,
  by the test Lean writes there (`vidx >= s1`); the function's first test, on the node's
  range, says the same of a variable whose node is right, and the answer no longer
  rests on it (both read in `src/kernel/instantiate.cpp` at the pinned tag). A case of
  `expr_test.shard` for each fails on the rename alone. A third difference stands as it
  was: `inductive_reduce_rec` drops `length − nfields` arguments past its test that
  there are as many. What the helpers did otherwise than the library's functions do —
  `nth` answered none at a negative index, `take` and `drop` took a count below zero for
  zero — cannot arise at a `Nat`.
  Every function's program compared before and after, as for the data's sizes: 11,390
  functions, 30 that differ — the 29 of K's that make the calls and the test's list of
  cases —, three of them in a count of `Nat.sub`, the three differences above. What it
  cost is in Measured.
- The facilities' list indices are `Nat`, and the helper file's `nth`, `take` and `drop`
  are gone (2026-12-15): their 151 calls in 35 files — 31 of `v3/meta`, the program
  trees' (`ast/prog.shard`), the tool `prove`, the compile system's walk and the prover
  example's test — are Init's `List.get?Internal`, `List.take` and `List.drop`, as K's
  are. The owner, asked whether the rest of the toolchain's list indices should become
  `Nat` too, the agent leaning to wait: "Let's proceed with the rest of the toolchain's
  list indicies now." (Against the lean, no reason given: a direction.)
  An index is a `Nat` at its source; not an integer converted at each call. The program
  trees, the public data of `v3/ast/prog.shard`: a variable's index (`EBVar`), a type
  parameter's (`ETVar`), the parameter a structural recursion is on (`RecStruct`), a
  declaration's counts (`EInd`, `EFn`, `EExtern`, `ESig`, `ESigType`); and the
  evaluator's linked term with them (`ev.shard` `LBVar`). In the facilities, what holds
  or counts one: the classifier's bound variables and its tables of type parameters'
  types, the matcher's rows, columns and description (`MtRow`, `MtDesc`), the table's
  count of a template's type parameters, the erasure's positions among runtime fields
  and under lambdas, the dump's order of type variables, the back end's position of a
  variable's number. A literal's value (`LNat`, `LInt`) is no index and stays. Two
  helpers join the helper file beside the integers' — `mem_nat`, `index_of_nat`,
  membership and position in a list of naturals, which a set of free variables' indices
  needs —; not Init's `List.elem`, whose equality is an instance.
  Where an integer's sign carries meaning it stays an integer, and the list is asked past
  a test of the sign at `(Int.natAbs i)` — Init's one program from `Int` to `Nat`: an
  equation's number, which is from 1 (`template.shard` `tm_eq_name`, `realize.shard`
  `pj_equation_decls`, `thread.shard` `sv_nth_abs`); a difference of two counts that may
  fall below zero (`etable.shard` `es_newest`, `loader.shard` `kc_lines_of`, the
  search's `tests_of`); the arithmetic's atoms, numbered by integers through its
  elimination and read in one function (`arith.shard` `ar_nth0`); the walk's way
  (`compile/walk.shard` `tw_j_step`, past its own first test). In the search's files,
  by their session's reading: a frame's position is compared and stored as the integer
  it is (`finder.shard` `own_prefix`, `matched_args`, `task.shard` `part_flags`: their
  programs are what they were); a list is asked past a written test (`finder.shard`
  `part_args` — a variable from outside the frame has no origin, as before —,
  `find_site`; `code.shard` `code_var`); and `drive.shard` `prod_rec` and `match_at`
  ask a list and build a variable at a position with no test, resting on where the pairs
  of a hole's `smaller` are made — that session traced each: none is negative, and
  each is inside the frame it was made for.
  Rewritten, not converted: `realize.shard` `args_are_params` says `j = n − 1 − i` as
  `j + i + 1 = n`; `erasure.shard` `proj_fn_app` answers none for a value under no
  lambda before it takes the argument at `k − 1`, which the integers put below every
  index (and compares a length with a count as the `Nat`s they are: the erasure's
  `Int.ofNat` of the length's step is gone, and with the matcher's description on `Nat`
  the two others); `ev.shard` `ty_checked` loses a test that a `Nat` is not negative;
  `lower.shard` `lw_index` answers the position past the last for a variable's number
  that is not in scope, where it answered −1 — out of range either way, and the back
  end's refusal the same.
  What the readings taught: a difference whose FIRST operand is a `Nat` is `Nat.sub` in
  the reading of programs alone and in the Rust reader, whatever is expected of it —
  they have no type from `Int.natAbs` —, and `Int.sub` in the typed reading where an
  `Int` is expected. `(Int.natAbs (- (- (List.length xs) 1) j))` was read two ways, and
  the check of the toolchain's sources and the kept check refused the tree; the length
  is written `(Int.ofNat (List.length xs))` there.
  Every function's program compared before and after, as for the data's sizes: 11,389
  functions where there were 11,390 (the three helpers out, the two in); with the rename
  and the two integer types' names set aside, 37 bodies differ, each read. 21 of them
  hold a `Nat.sub` that was the integers' `-`: a step under its own test, a countdown its
  list bounds, the index of a field found among those before it (`erase.shard`
  `runtime_index`), or a `take` or a `drop` at a difference — a count below zero and
  zero take and drop the same. One asks a list's last element at its length less one
  (`loader.shard` `lean_pointer`): of the empty list both forms answer none. One rests
  on a table of its own file: an operator's instance stands at its count less one, and
  every row's count is at least 1 (`spelling.shard` `sp_class_op`). Five descents are
  one `arith` where a counter is its own measure (`mt_wilds`, `mt_skip_pis`,
  `under_lams`, `placeholder_types`, `params_from`). What it cost is in Measured.
- ★ Init's text functions run as programs the library writes, Init's own definitions on both
  sides — what builds a text and what decodes one (`v3/std/string.shard`; `LAW.md` §6, 43);
  not a path of the library's own for a text from bytes (decode, rebuild with `String.ofList`,
  compare the bytes), which the agent recommended so that no toolchain source would cite a
  function of Init's that decodes: a load that cites one checks Init's UTF-8 theory again
  (Measured). The owner: "I would only accept the shortcut if we expect no regret from doing
  so. Needing to add the proof complexity of the verifier to the kernel module check is cost
  that is amortized by our cache system, and if it ends up with a system that is more easily
  refined and proven to performant low level implementations, then that is what I expect
  matters." The shortcut's meaning of a text from bytes — two passes and a comparison — is
  not what code that validates a buffer in place refines; Init's `String.fromUTF8?` is, its
  validator an index loop over the byte array, and Init holds the proof that the loop decides
  validity. Against the shortcut the same code would owe that proof of a decoder nothing else
  uses. Where the kept checks do not reach, the cost is the cache's to meet
  (`OPEN.md` §3), not the definitions'.
- `(= s t)` at `String` is in the table of decisions, Init's own `String.decEq`; not left
  to be written `(@ite T (= a b) (String.decEq a b) X Y)` at every test of two texts. The
  three readings each hold the row: the elaborator's table (`elab.shard` `decision_of`, the
  name in its kit, so every load fetches it), the loader's reading of programs
  (`classify.shard` `derived_eqs`) and the Rust reader (`settle.rs` `cmp_cond`). The two
  readings of programs read the call only where the closure gives `String.decEq` a program
  (`v3/std/string.shard`): elsewhere the comparison stays the primitive and is refused at that
  type, where a call of a name with no program would have been read and never run (pin
  `if_string_eq`). Said to the owner as "`=` on strings" in the elaborator; that it touches
  the Rust reader, which is trusted, was said with the report.
- Init's loops over a byte array are run as written, and a `String` is made of the pieces a
  scanner cuts out, never of a whole file: on today's engines a byte array is a list, an index
  costs its position, and Init's validator is quadratic in a text's length. Not a linear
  program over the list proven equal to the loop — a proof that serves the list engines
  alone —, and not a buffer in the engines (`SHAPE.md` §5). Assent: "Agreed with your lean on
  the choice -- proceed with stage 1 on that basis."
- A body the library writes for a function of INIT's that makes a `String` gives its
  constructor the proof Init's own definition gives, by the name Init has for it
  (`String.ofList._proof_1`, `ByteArray.IsValidUTF8.append`); not a proof of the library's
  (a function of the library's own gives one made from Init's theorems: below, "A text is
  cut by functions of the library's own"). Where Init builds the same
  value another way the tie is Init's lemma (`List.utf8Encode_cons`), and a decision is tied
  by `Subsingleton.elim` — any two decisions of one proposition are equal —, so
  `String.decEq`'s body is the library's comparison of two byte lists and no transcription of
  Init's instance of a list's equality.
- The program of a test of two texts calls nothing for a byte: the realization of
  `String.decEq` is the `dif` itself over the two texts' bytes written as the projections
  they are, and `Tie.bytesEq` compares two bytes as the projections of a byte's three
  rows; not through `String.decEq`, `Tie.bytes` and `UInt8.toNat`, as it was first written
  — each a function with a program, so a test was four calls and five more a byte
  compared, where the byte lists' own test had made one and one. Found by a consumer: a
  build program of the compile step made 4.4 % more function calls after the facilities'
  text became `String`, 14.5 million such tests among them, most of them the elaborator's
  reading of a class's name against its table (`spelling.shard` `sp_class_op`); with this
  0.9 % more (Measured). A proof that splits on that decision writes the goal's own
  spelling of it, `(@Fin.val (Nat.pow 2 8) …)`.
- A recursion of Init's that is not structural on a value with cells is an own function by a
  measure with its descent proven, the `realize`'s body a call of it and the equation an
  induction (`Tie.digitsCore` for `Nat.toDigitsCore`, whose fuel is a number); not the measure
  on the `realize`: that is a pending obligation nothing can discharge
  (`fulfills_outside_impl`). And a `realize`'s signature names no evidence, so a function of
  Init that needs its own (`Char.ofNatAux`) has no body: its caller builds the value by
  constructors (`Char.ofNat`).
- The side of Init's text that decodes is a file of its own, `v3/std/utf8.shard`; not more
  of `string.shard`: a load that names one of its functions checks Init's UTF-8 theory
  (Measured), and a file that only builds text or compares two does not pay for it. The
  operations it is written over that rest on none of that theory — a byte's `and`, a 32-bit
  word's `or` and shift, a byte of an array at an index, an element added to an array — are
  `string.shard`'s.
- A body of the decoding side follows Init's definition form for form — the index, the test
  of a byte's bits, the bytes after the first each at its index under the evidence of its
  range, the loop on the index after a character — and where it can it IS Init's value, held
  equal by computation: Init's comparisons of 32-bit words unfold to the comparisons of their
  numbers, and its assemblers are written in the byte's and the word's operations, which
  have their programs. Not a program of the library's own over the list of bytes with a
  proof that it decodes as Init does: bit by bit, that proof is Init's UTF-8 theory again.
  Three things are not Init's value and are tied by a theorem each. Init tests two bytes by
  the decision of their equality, which no computation turns into the test of their numbers:
  one lemma for each of Init's three forms (`==`, `!=`, `=`), by cases on the numbers'
  equality. Init's match on a first byte's class hands each row the equation it was taken
  by, and the row for a byte alone builds the character from that equation: the body tests
  the bits, has the equation by a lemma, and the match at a class known is that row. And
  Init's two loops are by well-founded recursion: each is a function of the library's by the
  same measure, the bytes left, equal to Init's by induction on it through Init's own
  unfolding equation.
- A function of Init that takes evidence and whose value does not turn on it has a body that
  takes none (`ByteArray.get`: the element by `List.getD`, a zero byte where the index is out
  of range, which no call with the evidence reaches; `UInt8.utf8ByteSize`; the two loops); the
  theorem of its equation takes the evidence as a binder. Not left without a body as
  `Char.ofNatAux` is, whose value is built from its evidence. `Option.get` is of that second
  kind — its row for `none` has nothing to answer but by the evidence — and
  `String.Internal.toArray`, which Init writes with it, goes by `Option.getD` and an empty
  array no text reaches.
- A byte's and a word's constant in a body of the library is `(UInt8.ofNat 31)`,
  `(UInt32.ofNat 6)`: Init's own form of the numeral, a remainder taken at each evaluation.
  Not the value built by its constructors with a proof that the numeral is in range, which
  runs as the numeral alone and is three lines where this is one; what would make it free is
  a numeral at those types in the elaborator's table, which no one has asked for.
- ★ A text is cut by functions of the library's own, defined on the text's bytes
  (`v3/std/string`: `String.startsWith`, `String.endsWith`, `String.take?`, `String.drop?`,
  `String.dropPrefix?`, `String.dropSuffix?`, `String.splitOn`); not by Init's functions under
  Init's names (`LAW.md` §6, 58, which sets aside 43's "Also Init's pattern functions").
  Each is a function of the text module's view, on the library's own text (`LAW.md` §6, 61
  and 64; Files, modules and views), and in the implementation a definition and its own
  program — one object, no `realize` and no equation to a definition of Init's —, named by
  Lean's word for the idea under the library's prefix.
  Turned down, the first after it was built whole as a trial outside the tree: (1) Init's
  `String.startsWith` and `String.endsWith` by their names. They take their pattern at any
  type with an instance of a pattern class, so neither has a program: the trial gave one to
  the CALL at two texts — rows for the two classes at `String` and `Char` in the fixed
  table of instances; a form `(realize (F x…) BINDERS RET BODY)`, read as a definition of
  the call and an ordinary `realize` of it; one more rule of reading, that a call of a
  function with no program takes the program realized for the types its arguments state,
  held in the load that checks, the reading of programs alone and the Rust reader (60 lines
  there, which is trusted); a rule that a type's parameter which is a value is erased for
  every inductive, so that Init's positions and slices were types of a program, two lines
  of the table of Init's facts changing with it; and 322 lines of library following Init's
  positions, slices and its byte loop by well-founded recursion, which is a PRIVATE name
  of Init's (`_private.Init.Data.String.Pattern.Basic.0.…memcmpStr.go`). It worked — the
  three readings gave one program — and bought two tests. Init's `split` answers an
  iterator, a structure that holds a function, and is no value of a running program
  (`LAW.md` rule 8); its list-answering `splitOn` is marked legacy in the pinned version.
  (2) Init's functions of a plain signature over validated positions and slices (`drop`,
  `take` with `Slice.copy`): the same positions and slices, and they count characters where
  the toolchain's cuts count bytes. (3) No function at all: a text decoded to characters,
  cut as a list and encoded again at every cut. What the trial's proofs of equality with
  Init's two functions would serve — a consumer that wants Lean's theory of them — has no
  consumer; none is in the tree.
- A cut of a text is the piece DECIDED again, and two functions carry it: `String.take?` and
  `String.drop?` cut at a byte offset and answer nothing where the offset is past the end or
  inside a character — the piece handed to `String.fromUTF8?`, whose yes is the evidence the
  text is made with (2026-12-22, with the library's own type). Every other cut is a plain
  function over those two with no proof in it. This sets aside what stood while a text was
  Lean's `String`: a boundary tested by one byte's top bits, the proof that the bytes on
  either side of it are valid made from two theorems of Init's about a valid position.
  Turned down for the library's own definition: that test with a lemma of the definition —
  a valid list cut where a character begins is two valid lists —, which is an induction
  over the definition's rules not written, and would spare a constant: the old test counted
  the text's bytes at every cut, and a prefix taken walks what it takes. The view states a
  cut as the decided piece (`String.take?_is`), so an implementation that tests one byte takes
  this one's place by proving that requirement, and no consumer changes. Not a function
  that takes the evidence of a boundary: a build's read does not read a call that hands
  evidence to a function of the load (`OPEN.md` §1). Not a panic at a bad offset, as Init's
  `pos!` is, and not the offset rounded to a boundary: a cut inside a character is no text
  and the answer says so. That `String.dropPrefix?` never answers nothing where the prefix
  stands is not stated, nobody needing it.
- `String.splitOn` goes on with the text after a separator and descends by a measure, the
  count of the text's bytes, proven in the implementation (`drop?_lt`: what a cut from an
  offset past the start leaves is shorter); not by a fuel, which is a body's own claim that
  it does not run out (`OPEN.md` §4). An empty separator splits nothing. A prefix is tested
  a byte at a time by the view's own definition (`String.isPrefixOf`).
- THE REST OF THE TEXT'S FUNCTIONS (`LAW.md` §6, 66). `String.join` and `String.intercalate`
  are stated by the EQUATIONS of Lean's functions at the level of texts (`String.join_cons`,
  `String.intercalate_cons`), not by a definition over bytes: a consumer rewrites by them,
  and the bytes follow by `String.toUTF8_append`; the empty text is written
  `(String.fromUTF8 nil Utf8.nil)`, which a literal `""` is, its evidence another proof of
  the same proposition. DIGITS ARE READ STRICTLY (`String.toNat?`, `String.toInt?`): a digit
  or more, a `-` first for an integer, nothing else — not Lean's reading, which takes `_`
  between digits (ruling 43) — under Lean's name, the idea being Lean's; each is proven to
  read back what the library writes. THE ORDER IS ONE FUNCTION THAT ANSWERS AN `Ordering`,
  `String.compare`, in the view with its registration, moved from `v3/std/derive.shard`:
  no `Bool` test beside it — the language's `<` has no row for a registered type, and a
  sort matches on the answer. `String.contains` is the bytes' test (`String.isInfixOf`).
  `String.replace` is `new` between the pieces `String.splitOn` cuts, and so states no
  more of where than `splitOn` does. `String.replicate` is a CHARACTER a number of times,
  the text of Lean's `List.replicate`: Lean's own text has no function of that name
  (`String.pushn s c n` is its), so the word is Lean's for lists and the function the
  library's, the name kept by the owner where `pushn` was put beside it (`LAW.md` §6, 66)
  — not a text a number of times, which nothing asked for. Tied to Lean's: `join`
  and `intercalate`. Not: the digits read (they differ by design), the order (unproven:
  bytes compared are characters' numbers compared), `contains` and `replace` (cuts, ruling
  58), `replicate`. The table of Init's facts the Rust reader goes by gains five rows for
  what the view newly cites — `Ordering` and its three constructors, `List.replicate` —, 74
  in all.
- A load that reads programs alone takes a theorem of Init BY ITS STATEMENT: K is handed the
  axiom of the theorem's name and type, and what the proof alone rests on is not fetched
  (`initload.shard` `od_stated`, `loader.shard` `init_fetch`; `LAW.md` §6, 43: "Skip Lean's
  proofs in a build's read"). Chosen because that load passes a file's own proofs over on
  the same ground — the load without the flag checks them, and the replay checks all of
  Init — and because nothing of K changes: an axiom is a declaration K admits by its own
  rule, its closure of axioms names the statement on whatever rests on it, and the policy
  every acceptance is held to permits such an axiom in a load that reads programs alone and
  in no other (`ld_stated`). So an environment that holds a statement gives a load that
  checks nothing: handed one by hand, it refuses the theorem that cites the statement
  (`POLICY`; `loader_test.shard`, which fails with the guard taken out), and a record's
  claim is what it was — what it names under `axioms=` is what the acceptance rests on.
  Not an operation of K that admits a theorem without its proof: K would hold a rule that
  is not Lean's. Not a record kept of what a load checked of Init (`SHAPE.md` §5: only a
  full replay could write it, and it would be believed as a build's outputs are). Not left
  as it was: once a source names a decoder every read of a toolchain root would check
  Init's UTF-8 theory (Measured). The constants K computes on directly are fetched WHOLE in
  such a load too, before anything else (`pin_candidates`): K enables a shortcut only where
  the closure under the name equals its reference kind for kind (`k/add.shard`
  `ref_matches`), and a theorem a pinned definition cites must be a theorem — so K computes
  in a build's read as in the check; not the pin's rule loosened to take an axiom in a
  theorem's place, which is K's. The table of Init's facts prints such a theorem `thm`, as
  the export has it (`facts.shard`): the table of the tree is one text whichever load
  prints it. Known and loud: a reduction that goes through a stated theorem's proof — a
  function of Init's by well-founded recursion, outside the pinned ones, at a closed
  argument — sticks in that load, and a `def` or a type that needs it is refused there
  where the check accepts; none in the tree.
- A string literal is a `String` in the toolchain's sources as in every file, and no rule
  reads a file by its module path; not a byte list under `kernel…`. The owner: "We need a
  path to dropping this, but we can defer the cutover if that makes more sense for
  ordering.", and then "Let's continue with the string-literal cutover."
- Text that is still a list of bytes, `(List Int)`, takes a literal by a conversion —
  `(utf8 "…")`, a definition in `kernel/util.shard` that copies the list a `String` is
  represented by — at every such literal; not only in a function the checker reads, as it
  was while the checker read 131: "convert where checked" would follow each function's
  status as it changes. What is still so: K's own files and the data it is written over,
  the public data, the two views' signatures, the readers of input and whatever bytes from
  input reach (below, "The facilities' text is `String` wherever no bytes reach it"). That
  the toolchain's text is not made `String`, "every function over text would change", was
  the decision here until the owner's ruling (`LAW.md` §6, 43).
- The table of Init's facts names the structure of every projection function it lists
  (`facts.shard`); not the projection's line alone — the Rust reader could not read
  `Array.toList` or `ByteArray.data` without the structure's line, the conversion's own body
  among them.
- A constructor prints under its type's name in the text the two readers are compared by
  (`Prod.mk`, `Tok.TPlus`); not by its last component — Init has several named `mk`, and
  the comparison is evidence only where the text tells declarations apart.
- Two toolchain functions whose `(measure (struct x))` passed no subterm state `(measure (len
  x))`, an `Int`, and stay programs; not a `Nat` measure with its proofs, which nothing in
  the tree needs of them.
- `eval` takes its package root as `--root DIR` and reads `v3` where none is named, as
  `v3/build.sh` does; not the root inferred from the file's path, and not a root required on
  every one of the suite's hundred invocations.
- `load --facts` prints, with the load's own table, that of each implementation it linked; not
  the main line's alone: the fork that checks an implementation is dropped with what it fetched
  of Init, and a closure with a directory module would be read by half a table.
- The Rust reader refuses nothing: exhaustiveness, a view's privacy, the match of an
  implementation against its view, a proof's reader stay the loader's, where the same files
  are loaded; not the language's refusals stated twice.
- Three functions of Init the library ran by their derived view have their bodies written out
  — `BitVec.toNat`, `UInt8.toNat`, `Option.getD` (`std/tie/init_bytes.shard`, `std/list.shard`): K
  proves each and the programs are the same text; not the library put back on the view with
  the view's program handed to the Rust reader in the table, a program no source writes, and
  not the form retired. `(realize NAME (view))` stays in the language, and the Rust reader does
  not read it.
- `ev` is pure: an extern is `EvStuck extern` and only the driver's run performs it; fuel is spent
  at function entry; not effects inside the evaluator.
- A primitive answers a value, a failed guard, or a resource exhausted, decided before the work;
  not after building the result — a shift of zero by 10^12 is otherwise 16 billion steps.
- ★ Bytes are lists in a program — `UInt8` an integer, `ByteArray` its list, `String` its bytes,
  `Fin`/`BitVec`/`Array` their one runtime field, and a `UInt32` and a `Char` their number; not
  packed buffers: no new kind of runtime value. Not a `Char` as the cell its structure would
  be, round a `UInt32`'s cell: the library's text functions hand characters to and fro, and a
  row is what a `UInt8` already is.
- ★ `ev` is a machine with an explicit continuation, at most six parameters per function; not host
  recursion — compiled, a wider function cannot tail-jump: 2.5 GB of stack against 12 MB.
- ★ A binary is the loader's own program lowered (`lower.shard`) and written as C (`cgen.shard`)
  in the loader's process; not source printed for a second front end — 222 s to build, was 2,826.
- The lowered form is still a `Prog`, so `ev` runs it and the lowering is tested without the C
  generator (`load.shard --lowered`).
- C names are the identity mangled injectively (`_` as `__`, other bytes `_xHH`); not short
  names — two identities never collide and no word is reserved.
- The lowering keeps `Nat.beq`, `Nat.ble` and the bitwise five under their own names; not the
  kernel's primitives — they answer Init's `Bool`, and `ev` sticks (`no_arm`) where C does not.
- The lowering reads no measure; the binaries are engines, not proven artifacts — each is
  compared with the Rust evaluator on every test, and the evaluator written in shard is the
  canonical one (`LAW.md` rule 21).
- ★ World threading is checked on the erased program (`thread.shard`), through boxes and helper
  summaries; not read off variable names — a World boxed once and unwrapped twice is used twice.
- An unmet requirement, an unthreaded function, an extern off the roster or an untrusted axiom
  fails the load of a `bin`; not a warning. Requirements speak of the entry's observables only.
- ★ THE CHECKS BEHIND A `bin` JUDGE THE WHOLE PROGRAM OR REFUSE IT (2026-12-29; soundness,
  `LAW.md` §5; `v3/meta/loader.shard` `check_bin`, `v3/meta/thread.shard`). Three ways a
  `bin` was accepted of a program its checks had not judged, each found by the independent
  probe of the one host file and each older than it; a load exited 0 on each. (1) THE WALK
  OF THE ENTRY'S CLOSURE STOPPED AFTER 100,000 STEPS and answered the functions it had
  reached, so the roster, the trusted axioms and the World's use were checked on a part: a
  program of 460 functions called `exit` outside its roster and loaded clean. A step of the
  walk is now a function seen for the first time, the count of the table's declarations
  bounds the steps, and a walk that gives out all the same refuses the bin
  (`closure_unwalked`) — never a verdict on a part. Chosen over: the fixed count kept, with
  a refusal where it runs out, which would have left a limit on a program's size that
  nothing needs. (2) THE TYPES THAT BOX A WORLD WERE A FIXPOINT CUT OFF AFTER 64 PASSES: a
  World under 70 types, declared the outermost first, was a plain value, and a function
  that opened the box twice was well threaded. The bound is the table's count. (3) AN
  EXTERN IS PERFORMED BY ITS NAME, WHATEVER ITS TYPE: `(extern write ((bytes (List Nat))
  (k Nat)) Nat)` was a pure function to the logic and to the check of the World's use, a
  program called it twice, and its proven requirement said the output was one line. A
  roster extern that takes no World as its last parameter is refused (`extern_no_world`).
  Not done with it: the engines still perform such an extern outside a `bin`, where
  nothing is claimed (`OPEN.md` §1, a native build performs an extern by its name). Pins:
  `bin_test.sh` (the 460 functions, made by the test), `v3/pins/loader/thread_carrier_chain`,
  `v3/pins/loader/bin_extern_no_world`.
- `invoke` validates arguments against the entry's types (the checked door) and `ev` stays the
  assumed door; not one validated path — `ev`'s contract is over values, out-of-type ones included.
- The reader keeps no handle across a file's tactic steps: five links saved are ~6.5 ms of a
  1.7 s run, against a handle stale after every definition.

- ★ `Symbol` is an ordinary type, `(type Symbol (MkSym String))` in `kernel/sym.shard` —
  its text, the library's (`v3/std/string`) —, with ordinary operations (`sym`, `sym_str`, `sym_eq`,
  `sym_append`, `sym_of_bytes?`), and no reader or engine knows it (`LAW.md` rule 26); not a built-in stored
  as an interned id, which it was: it had no type in the logic, and nine tenths of the
  toolchain's functions were out of the checker's reach for it. Not the interned id kept
  beside the declaration as an engine's shortcut — rule 26 allows one, but it saved nothing on
  a native load, 5% of the Init replay and 1 to 10% of a load on the bootstrap (Measured), and
  it would need a test that the two forms agree. Assent: "Agreed with removing the engine's
  form of a symbol." Its field is the library's `String` by the owner's ruling that the
  library own the type (`LAW.md` §6, 61: "B, the library should own the type"); not Init's
  `String`, which it was from ruling 43 ("1: yes, we can use Init's String"; "Symbols on
  String first sounds fine.") until every literal became the library's text — Lean's
  `String` is a byte array with a proof in Lean's terms, a third of the check of this
  file was Lean's text realized, and 114 of the 178 rows of the trusted table of Init's
  facts went with it —; and not the list of its bytes, `(MkSym (List Int))`, which it was
  before. A text of bytes from outside is made by the module's decision of well-formed
  UTF-8 (`String.fromUTF8?`), which answers none where there is none. The symbol file
  imports the text module's view and nothing of Lean's; that the module's functions are
  Lean's is proven in a file no program reads (`v3/std/tie/string.shard`). Two symbols are
  compared by the module's comparison (`String.beq`), and a symbol's text is taken apart by
  the module's functions alone. Not a `Name` literal in place of symbols —
  K's `Name` is built of them.
- A symbol is made of other symbols' texts, or of bytes from outside by a function that
  answers none (`kernel/sym.shard`: `sym_append`, `sym_nat`, `sym_int`, `sym_of_bytes?`;
  `kernel/name.shard`: `name_sym`, a name's rendering as one symbol). Built a landing before
  the field became a `String`, so that every output of that landing was byte for byte what
  it had been: a `String` of bytes needs Init's validator and an answer
  where the validator says no, and a place that joins a literal, a symbol and a number has
  no such answer to give — and needs none where it never leaves text. Where bytes come from
  outside the answer is a refusal: the reader's (`bad_symbol`), K's import of a name in the
  export (a malformed record), the Init index's reader of names, the components cut from a
  dotted name. Not `sym_of_chars` kept as the one maker, with some text standing in for
  bytes that are no UTF-8: two inputs would be one symbol (the owner's third point, `LAW.md`
  §6, 43). Converted by one structural rule — the bytes of two joined are the bytes of
  each, a literal's are its symbol's, a number's digits are `sym_nat`'s — in 88 places.
- No spelling stands in for bytes that are no text. While the facilities' printers still
  built bytes, 27 places handed a symbol's maker such bytes in code with no way to fail,
  and a function of the public data spelled them so that they read back — bytes that are
  UTF-8 the text they spell, any others a mark and their numbers (`sym_of_chars`; the
  owner: "This works -- land with the reversible spelling.", `LAW.md` §6, 43). It was kept
  only until the printers gave text and went with its last caller: a symbol of what a
  printer built is `(sym t)`, and a symbol of bytes is made by `sym_of_bytes?` alone, which
  refuses. Turned down when it was built, and still: every printer converted in the
  landing that made a symbol a `String` — nothing could land in stages —; a way to fail
  threaded through pure builders for a failure that a right printer never produces; one
  text standing in for every byte list that is no UTF-8 — two inputs would be one symbol.
- A printer of the toolchain on `String` is written form for form as it was on bytes
  (`meta/dump.shard`, the first: the canonical text of a program): a literal is `"…"` where
  it was `(utf8 "…")`, a join Init's `String.append` where it was the list's `append`, a
  number's digits Init's `Nat.repr` and `Int.repr`, a symbol's text the symbol's own with no
  copy (`kernel/sym.shard` `sym_str`), two texts compared by `=` (Init's decision). Not a
  helper of the toolchain's own for a join of several or for a number (rule 17: Lean's name
  where Lean has one); not a builder that collects pieces and joins them once — a `String`
  is the list of its bytes on today's engines, a join costs its left operand as a list's
  does, and the printers nest to the right as they did (Measured: the printing costs a
  fortieth more natively, a twentieth on the bootstrap). The lines are sorted by the
  library's order of two texts (`kernel/util.shard` `text_lt`, over `String.compare`: byte
  by byte, a prefix first, the order the Rust reader's twin sorts by); not Init's order of
  two texts, which is over their characters: equal to the order of the bytes for UTF-8, but
  a program for it owes that fact of the encoding; and not an order of the toolchain's own
  over the texts' byte lists, which stood in `dump.shard` until the library had its order.
  The view's `program_text` gives the lines as texts; what takes one into a message that
  is bytes still copies at its edge (`loader.shard` `both_cmp`); the table of Init's
  facts, whose printer went with the rest of the facilities' text (below), is sorted by
  this sort.
  The accessor of a symbol's text is a function of the symbol file; not `MkSym` matched in
  the printer, which no file outside the symbol file does. The agent's choices, reported
  with the pilot; the pilot itself is the owner's order (`LAW.md` §6, 43).
- The facilities' text is `String` wherever no bytes reach it, and the places are found
  by following values, not chosen file by file (`v3/meta`, all but its view). A place
  that states a byte list — a parameter, a result, a field — is converted where every
  value that flows into it is text by origin: a literal, a symbol's text, a printed number
  or name, a join of such. A known character put in front of a text, `(cons 46 f)`, is
  such a join — of a literal, `(String.append "." f)` —, and a list of known characters is
  the literal; not left a list because it was written as one: the lines of a load's records
  were bytes for the commas between their names. It stays bytes where a value born or used
  as a list reaches it: bytes from the host (the arguments, a file), a piece a reader cut
  from input, text built of a character that is computed — a digit of a number in hex, a
  byte of the input —, a text taken apart — a prefix tested, a suffix dropped, a length
  asked, a sort's comparison —, and whatever is declared outside the landing (`v3/kernel`,
  `v3/ast`, the two views, their clients). Where a value that is text on those grounds has
  its size asked beside its other uses — a module's prefix, compared with a name's bytes —
  the size is Init's `String.utf8ByteSize`, the count the list's length gave; not a copy
  made to be counted. The file of the Init index (`index.shard`) keeps its rows and its
  keys on bytes, the paddings and the quoted keys it builds among them: they are
  compared with the bytes of the export at every lookup, and built as text they were
  copied there each time (Measured). Where text flows into such a place it is copied
  (`utf8`; `utf8_all` for a list of lines): no conversion runs from bytes to text, so
  nothing stands in for bytes that are no UTF-8 (`LAW.md` §6, 43). Not converted file by
  file with a bridge in both directions — a total function from bytes to text is what that
  ruling refuses —; not held back until cutting a text has a form (`OPEN.md` §3): the
  copies at the edge go as the bytes' side shrinks. The forms are the pilot's (above); a
  number is `Nat.repr` where its type is `Nat` and `Int.repr` otherwise — a negative then
  prints as itself, where `show_nat` printed one wrong byte —;
  an equality used as a `Bool` is `(if (= a b) true false)`, or the library's `String.beq`
  against a literal; an order of two texts is the library's (`text_lt`, above). A function
  that takes its text apart keeps a byte parameter, and so does one that hands its
  parameter on to code that reads bytes: the copy is made once, where the text is made.
  Not every parameter that only text reaches converted — a parameter so converted was
  copied at every round of the searches of the Init index, and a build's read of the
  toolchain cost half as much again (Measured). The table of Init's facts is sorted by the
  program text's sort (`dm_sort`), its own merge sort gone. The places were found by a
  flow analysis the agent ran outside the tree, and every one is checked by the load that
  type-checks the toolchain's sources; the choices are the agent's, the order the owner's.
- A command's arguments and every path are `String`, and bytes become text at a boundary
  that refuses: `kernel/util.shard` `text_of_utf8?`, the one function from bytes to a text
  — the library's decision of well-formed UTF-8, none where it answers no. The boundaries:
  a command's arguments (`v3/std/host.shard` `args_text`: one that is no UTF-8 is a usage
  error, `NAME: an argument is not UTF-8`, exit 2; the owner's assent, `LAW.md` §6, 43); an
  import's path, where the form is read (`loader.shard` `import_form`: `bad_import`); the
  paths a kept check's record and a file's record name, where their lines are cut
  (`kept.shard`, `proved.shard`: a record that names one that is no text is no record); a
  line of `find`'s batch file. A path is cut and made by the library's functions — its
  parts `String.splitOn p "/"`, joined `String.intercalate "/"`, a suffix dropped
  `String.dropSuffix?`, a prefix tested `String.startsWith`, a dotted name
  `String.splitOn s "."` with a component of digits alone read by `String.toNat?`
  (`scope.shard` `name_of_text`) —, and the loader's own splitter, joiner and suffix test
  are gone; the numbers of a command's flags are read by `String.toNat?` and
  `String.toInt?`, a digit or more and nothing else (`load`'s `--fuel` and
  `--instance-budget` refuse another word, where they made some number of it). The host's
  calls stay on bytes (`LAW.md` rules 10 and 26: no engine knows the text type), and a
  program whose text is `String` calls them through the host file's functions over texts
  (`print`, `print_line`, `read_file_at`, `read_range_at`, `write_file_at`); a file's
  CONTENT stays bytes, input not yet read. Not the externs retyped — an engine would then
  store the library's type —; not a validation at each use of an argument — one refusal,
  before anything is read —; not a total function from bytes to a text for a path (ruling
  43's third point). What follows `--` on `load`'s line is not the command's: it is the
  arguments of the program `--run` runs, handed on as the host gave them — a program's
  arguments are bytes on every engine (`plain_test.sh` gives a run one that is no UTF-8),
  so the command cuts its own line at the `--` before it makes texts of it; not every
  argument made a text, which was built first and refused that run. The
  facilities' view states its paths as `String` (`session_start`, `load_file`,
  `file_open`, `check_open`, the session's roots and directories, `sidecar_path`,
  `program_c`) and `name_read` takes a text; its record lines and its messages are bytes
  still, behind K's printers, which every type error's message holds. The places were
  found as before, by following values, with an instrument outside the tree that now
  also follows a demand backwards — a list handed to a place that is text must be text,
  and where bytes reach it a boundary is owed —; every one is checked by the load that
  type-checks the toolchain's sources. The agent's choices, reported with the build; the
  direction is the owner's (`LAW.md` §6, 43, 58 and 61).
- K's printers and the source tree's writer give text. A name, a level and a term
  (`kernel/name.shard` `show_name`, `level.shard` `show_level`, `expr.shard` `show_expr`), a
  verdict's line and the counts (`k/import.shard` `show_verdict`, `show_counts`, both in
  K's view) and a source tree (`ast/sexpr.shard` `show_sexpr`, `source_text`) are each a
  `String`, joined by the library's `String.append` over literals, symbols' texts and
  `String.ofNat` and `String.ofInt`; K's lines are written by `print_line`, and the
  replay's command takes its arguments as texts (`t0: an argument is not UTF-8`, exit 2).
  The owner's word: "yes, K's own files should use std types and methods freely to become
  cleaner code" (`LAW.md` §6, 67). What went: the helper file's digits on bytes (`show_nat`,
  `show_int`); a second walk of a name, on bytes — `show_name` is the text of `name_sym`,
  ONE rendering of a name —; `chars_of_name_last`; the writer's test that what it wrote is
  bytes; and the helper file's own decision of well-formed UTF-8 with its nine descents
  (`utf8_valid`, a literal's guard, asks the library's through `text_of_utf8?`). A PRINTER
  THAT SHOWS RAW BYTES — a string literal in a term, a string token in a tree, the kind of
  a record of the export that did not read — cannot refuse, and writes the text they spell
  where they are UTF-8 and each byte as `\xHH` where they are not (`util.shard`
  `shown_bytes`). So a string token that is no UTF-8 is written with every byte an escape,
  which reads back as the same bytes, where its bytes were written as they stood. That is
  no boundary and no exception to "bytes become a text only where a function refuses":
  nothing takes such a text for a name, a path or a symbol. Not a character made of a
  byte's number — the library answers an option there (`Char.ofNat?`), and a printer has
  nowhere to refuse. A level's normal form orders two parameters' names by the library's
  order of two texts (`name.shard` `name_lt` on `text_lt`: `String.compare`, which the
  view states over a text's bytes — the order the byte lists had; K runs it, and
  `LAW.md` §4 names it). The generator of the reference rows (`k/refgen.shard`) prints
  texts, a symbol's among them escaped over its characters. STILL BYTES in K's files: the
  tree the JSON reader makes, whose strings the accessors give as texts (below); a term's
  string literal (`LitStr`); the import's input. The call
  sites were found as before, by following values: a printed text that enters a message
  which is still bytes is copied there (`(utf8 (show_expr e))`), and some eighty declared
  places of the facilities became text because only texts now reach them — a refusal's
  message in the definer, the matcher, the erasure and the derivation (`DfSkip`, `MtErr`,
  `TrErr`, `DvCsErr`), the derivation's names, and the sidecar's text, a `(Tried String)`
  in the facilities' view (`sidecar_text`). The agent's choices, reported with the build.
- A message and a record's line are text. The answer of a call that can refuse carries
  its message as a `String` (`ast/script.shard` `Tried`), and so do a gap's mark (`Gap`),
  the messages of a load's records (`ast/records.shard`: a reading's error, a load's, a
  classifier's refusal, the verdicts on a World and on the checker's state, a `bin`'s
  failure, a hole, a kept check's outcome), the count of goals written back (`SrcTally`),
  and every refusal type of the facilities that feeds them; the facilities' printer of a
  term and a goal gives text (`meta/tactic.shard` `tc_show`, `goal_of`, `goal_sx`), and
  the view's `record_line`, `facts_text` and `search_lines` are texts, written by the
  host file's `print_line`. The owner's word: "Let's proceed with the next stage"
  (`LAW.md` §6, 68). RAW BYTES SHOWN IN A MESSAGE go through the printer's rule
  (`util.shard` `shown_bytes`, above): a term's string literal, a tactic library's answer
  that did not read, a string of the export's header that is not the pinned one. A GAP'S
  TEXT — what the writer could not write: `?12`, a constant's whole name — is held in
  its tree as a symbol, where it was a string token's bytes: a text stays a text between
  the writer and the one that shows it. A MESSAGE CUT TO A LENGTH is cut at characters
  (`(String.ofList (List.take 600 (String.toList s)))`, the one place: the term a case
  analysis waits at), where it was cut at bytes and could end inside a character; not
  the library's `String.take?`, which cuts at a byte offset and answers none inside a
  character; and not a function of the library for it under the name `String.take`
  beside `take?` with another unit, which is put to the owner. A MESSAGE TAKEN APART —
  the first word of the elaborator's `unknown_constant`, which may be one of Lean's
  spellings; the words of a refusal that may name a constant of Lean's library — is cut
  over its characters (`loader.shard` `msg_words`: `String.toList`, a separator tested by
  its number, `String.ofList`), and the words are texts: a `!` ending by
  `String.dropSuffix?`, a spelling by `String.beq`, a name by `name_of_text`. A KEPT
  CHECK'S RECORD holds the lines its check printed: each is made a text where the record
  is read (`kept.shard`, `text_of_utf8?`), and a record with a line that is none is no
  record, as with its paths. A flattened name — an instance's, from its template and its
  types — is `String.replace` of a dot by an underscore; `@` is cut off a symbol by
  `String.dropPrefix?`; a module's prefix off a citation by the same; a dotted spelling
  is split by `String.splitOn` (`compile/keys.shard` `tw_name`, `search/checker.shard`
  `ck_name`). With them the spelling that stood in for bytes a printer built is gone
  (above). STILL BYTES, and right so: what a program run under the toolchain is handed
  and answers (a tactic library's goal is the text `goal_sx` gives, copied where the run
  takes its arguments), a sidecar's text read (`sidecar_read`), the content of a file
  written (the facts' table and the list of sources are texts, copied where the file is
  written). In the compile step's two drivers the display of a term is still cut to a
  length on a copy (`claim_build.shard` `cb_take`), and two tests of a record's line are
  made on one — those files were edited where a call they make changed its type and no
  further (`LAW.md` §6, 68). The places were found as before, by following values; every
  one is checked by the load that type-checks the toolchain's sources. The agent's
  choices, reported with the build.
- A symbol's text is cut by the library; the C text and a string of the export read are
  text. The owner's word: "2: finish the text port -- proceed" (`LAW.md` §6, 68). NO
  FUNCTION TAKES A SYMBOL'S TEXT APART AS BYTES: a name the toolchain makes is a prefix and
  a number (`elab.shard` `numbered`: `String.dropPrefix?`, then `String.toNat?`, a digit
  or more and nothing else — the same names as before; an unnamed hole by the same
  function), a matcher's by `String.startsWith`, a hidden hypothesis by `String.endsWith`,
  a binder's name of digits alone or with a space by `String.toNat?` and
  `String.contains`, an `@` and a library's root by `String.dropPrefix?` and
  `String.startsWith`, a record's first words by `String.splitOn`. The copy of a symbol's
  bytes as integers (`chars_of_sym`) is gone; where a symbol's BYTES are what is wanted —
  the fingerprint of a form (`sidecar.shard`, by `hash_text` over the text's own bytes: no
  copy, the same number), the numbers a derived `render` writes into source, a comparison
  with words cut from a pin's expectation — the site says so (`(utf8 (sym_str x))`).
  THE C TEXT IS TEXT (`meta/cgen.shard`, `meta/emit.shard`, `ast/prog.shard` `Emitted`):
  a fragment, a name, a file's content and the map of the names are `String`, copied to
  bytes where a file is written (`tools/load.shard`). A name is mangled over its
  characters — a letter or a digit of ASCII as it stands, `_` doubled, any other character
  each byte of its UTF-8 as `_xHH` —, which gives the bytes the walk over bytes gave; a
  name inside a C string by three `String.replace`. Held by the C text of the toolchain's
  own programs, the same byte for byte before and after. A STRING OF THE EXPORT IS READ AS
  A TEXT (`kernel/json.shard`, `kernel/k/import.shard`, `meta/initload.shard`,
  `meta/index.shard`): a key is asked for as a text (`(jget j "name")`), a record's kind
  and each word the import tells apart are texts compared by the text module's decision,
  and a name's component is the text `jstr` gives. THE TREE the JSON reader makes still
  holds a string as its bytes, as a source tree holds a string token, and the accessors
  are the boundary that refuses (`jstr`, `jkind_of_record`: `text_of_utf8?`); `jstr_bytes`
  gives the bytes as they stand for the two strings K does not take as text, a number
  literal's digits and a string literal's bytes. Turned down for now: `(JStr String)` in
  the tree with the refusal in the parser — it edits the parser's functions and four of
  the proofs that follow their shape (a parsed value leaves less input; the answer does
  not turn on the fuel), and the byte types will restate that parser's input and every
  one of those proofs: done then, once. What an export gives whose strings are UTF-8 once
  their escapes are decoded is unchanged.
  Of bytes that are none: a record whose kind is none is malformed as `kind`, where its
  message showed the bytes; the word of a binder, a hint or a safety that is none reads
  as the default, as an unknown word did; a string of the header that is none reads as
  missing. A MESSAGE OF THE INDEX's build and check is a text (`index.shard` `ix_fail`,
  `IxBad`), a row shown in one by the printer's rule, a padded name without its padding
  over its characters; the oracle's path is a text. AN ARGUMENT OF A RUN THAT DID NOT
  READ is shown in its refusal as a printer shows bytes (`ev.shard`, `RunArg`'s text a
  `String`): one that is no UTF-8 as escapes, where it was written raw. STILL BYTES, each
  until the byte types (`LAW.md` §6, 68): raw input as it is scanned — a source file, the
  export and the tree its reader makes, the Init index's rows and what is compared with
  them (a name padded to a row's width, the names the index holds under a prefix), a kept
  check's and a proved file's record as its lines are read and written, a sidecar's text
  —; what goes to and comes from the host, a run's arguments and the trace of a run,
  whose lines escape raw bytes a byte at a time; a string token and a literal of Lean's
  `String`; and the compile step's drivers' message code (above). The agent's choices,
  reported with the build.
- A symbol is written as an ordinary call, `(sym "x")`; not `(quote x)` kept as syntax — a
  form of the readers for one type is what rule 26 removes, and a call needs nothing of them.
  Assent: "(sym "x") sounds reasonable". `(quote x)` and the mark `'x` are refused with the
  spelling to write. The whole change, its four steps put together: "Good. Proceed with the
  symbol change (full 1-4 scope)".
- A function the checker cannot define is a program with its reason, and one whose types do
  not check is refused (`LAW.md` rule 25, ruling 13); not a refusal of every function the
  checker cannot accept — a sketch would need its proofs before it ran; not a program for a
  function with a type error — nothing would then check a program's types.
- The bit-level five (`band bor bxor bshl bshr`) have a meaning in the logic (`LAW.md`
  ruling 16) as operators that take it from an operand's type, as `+` does — Init's
  `Nat.land` and its kin at `Nat`, `Int.shiftLeft` and `Int.shiftRight` at `Int`, and for
  `and`, `or`, `xor` at `Int`, which Init lacks, three definitions of the system's own that
  every file sees — and run as the engine operations they were, by rows of the engines'
  fixed table; not a rewrite of the toolchain's functions over division or over Init's
  `Nat` operations — the operations are wanted in ordinary code; not functions a file
  imports — two spellings; not a form in source that declares a definition's engine
  operation — no second consumer yet. Assent: "Yes, operators by type with the fixed
  table, measure first"; and after the measurement, of the two points put to them — a row
  of the registry speaking for a declaration that is not Init's, and a base of the
  system's own that every file sees — with the smaller consequences: "The two points are
  approved, as well as the smaller consequences -- proceed."
- Chosen in building it, not put to the owner one by one. The base is TEXT inside the
  loader (`ast/base.shard`), read as the module `shard.int` when a file's forms first
  use one of its operators; not a file the loader finds — a load's root is the package it
  loads (each pin is its own), the loader reads no file outside it, and a text of the
  loader's is in every binary's stamp already; not read at every load — on the bootstrap
  each load would fetch and check what the three definitions cite of Init. No file's module
  may be `shard` (`reserved_module`). The three definitions are by cases on an integer's
  two constructors over Init's `Nat.land`, `Nat.lor`, `Nat.xor`, and rest on `propext`
  because Init's own three do: what the owner was told would rest on no axiom does not. An
  expected type of `Nat` or `Int` decides a bit-level operator as it decides an arithmetic
  one, so `(bshl 1 k)` where an `Int` is expected is the integer's; a shift's count is a
  `Nat` at either type, and an `Int` there is a type error (three functions of the
  toolchain convert theirs with `Int.natAbs`). The engines' `bshl` and `bshr` shift by any
  count that is a natural number, as Init's do, where they were stuck past 63; a negative
  count is still stuck. The bare `ediv` and `tmod` stay in the engines' table for the back
  end's own use and are refused in a source with the spelling to write — `/`, which is
  `Int.ediv` at `Int`, and `Int.tmod` (21 and 2 uses rewritten): at a zero divisor those
  are total where the bare ones were stuck. Init's two shifts at `Int` written by name are
  read as the bare operators, by all three readers.
- One statement crosses a module's seam for a function, the same for compiled and for hand-written
  code, and it takes the function's answer on any memory the machine's agrees with on the data
  ranges (`COMPILE.md` §5; the form to build — the tree holds none of it); not the answer taken on
  the machine's own memory, as it was first stated — a compiled caller knows its callee's answer
  on the memory of its own run, which differs from the machine's in the caller's stack frame, and
  the pass's proof of a call did not go through (a callee whose answer is 0 where no word of
  memory is R, met by code that returns 1 when its return address is R, makes the first statement
  false of a compiled caller); not three statements for a function with its contract proven on
  intermediate code, as first proposed — an author would prove on a second language (`LAW.md`
  ruling 19), and every implementation would prove the contract again, where a low form is proven
  against its meaning once; not the low form left out for hand-written code alone — a compiled
  caller needs its callee's answer as a function. Assent, on the report of a trial outside the
  tree: "Good -- this looks good to be the paradigm."
- Chosen in that trial, not put to the owner one by one. The intermediate has no loop statement:
  every path of a body ends in a return or a tail call, and a loop is a function's tail call of
  itself; not `while` — a low form's loop is a function that calls itself last, and with the two
  in one shape the proof that intermediate code computes its low form came out the same for the
  three loops tried, which a `while` would have asked an invariant of each for. A call takes its
  callee's answer and runs no body, so hand-written code needs no intermediate form. The pass's
  theorem is for a module at a time and assumes the seam's statement of each function called from
  outside; not for a whole program. The convention at a seam is the one the trial's hand-written
  code follows (System V: six argument registers, the result in rax, six registers kept); inside a
  module nothing is fixed.
- Nothing an author writes names anything in a file a tool wrote beside the source (`COMPILE.md`
  §5, `LAW.md` ruling 21); not a module of generated lemma statements that sources import — a
  reader would have to trust the generator to know what a theorem says, and making the file again
  would rename what authors cite. A statement an author's text cites comes from a form in the
  source with a fixed name. Assent: "yes, this matches my intent." Not decided with it: a file
  kept or made again by each build — making three stored proofs again cost 2.0 s against 0.4 s to
  replay them, and gave the same bytes (Measured).
- Chosen in building the first pass (`v3/compile/x86/pass.shard`), not put to the owner one by
  one. An expression is evaluated on a stack of nine temporary registers — every register a
  caller does not keep —, the left operand in temporary k and the right in k+1; a tenth
  temporary is refused. Not a push and a pop around each operand — a function's stack need
  would then depend on how deep its expressions are. (Where a function's locals live is the
  next entry's.) The argument registers
  are among the temporaries, which is sound because a call's arguments are constants and locals,
  moved in after every expression before them has been evaluated; the theorem proves it. Every
  function pushes all six registers and pops them, whatever it uses. A compiled file's data is
  what its start-up pushes (`x86/startup.shard`: the words of a description); not a data segment —
  the loaded file's model has one segment, read and executed, and the stack
  (`models/x86/loaded.shard`). The files that state nothing of a target (`ir.shard`, `lo.shard`, a
  function's low form, its code and the proofs above the pass) stand above `x86/`; the
  intermediate still takes its words and its mapped ranges from the x86 model's files, since no
  general form of a machine is designed before a second one exists (`COMPILE.md` §4).
- ★ A function's locals: the first six in registers, the rest in its frame (ruled 2026-11-25,
  `LAW.md` §6, 26). Local i < 6 lives in the i-th register a callee keeps; local i >= 6 is the
  word at the stack pointer and 8 (i - 6) bytes up, read and written by one `mov` with a
  displacement (`pass.shard` `ld_loc`, `st_loc`). On entry, after the six pushes, a function
  with such locals sets rax to zero and pushes it once for each (`slots_in`); before the six
  pops of a return or of a tail call it raises the stack pointer over them (`slots_out`). A
  function of six locals or fewer has neither, and the same bytes as before. A function's
  stack need counts the frame's locals, and a tail call's need is the callee's less the six
  registers and those locals, so a function's tail call of itself still needs nothing. What
  the proof holds of a state inside a function (`stmt.shard` `sim`): the frame's size is as
  it was — the words under the six saved registers, the locals of the frame among them —;
  the stack pointer stands j words up, the frame's locals `sl` stand from it and the saved
  registers after them; the function's locals are the first of the six registers' words and
  then `sl`. An expression's code is given the locals as a predicate (`regs.shard` `locs`),
  word by word: in its register, or mapped to read at its place and equal to the word there.
  One lemma sets a local from rax (`set_loc`), for a let and for a call's result. Chosen
  because the bar is no regrets against C: a function that fits its locals in registers pays
  nothing for the frame. Rejected: every local in a word of the frame — the smaller proof by
  a fifth to a third, as sized before the work, but each read and write of a local a memory
  access in every function, to be undone for speed later, and the register form's proof
  deleted only to be written again. Still a limit: a function takes at most SIX ARGUMENT
  WORDS, the six argument registers; an argument on the stack needs the seam's statement of
  where arguments are (`seam.shard` `args_in`) said again. Chosen in building, not put to
  the owner: the frame's locals are made by pushes of zero — one byte each after five for
  the zero — and not by one subtraction and a store each; they are given back by one `add`
  and not by pops.
- A process's arguments (2026-11-25; the stage ruled in `LAW.md` §6, 24 and 27; what follows
  was chosen in building and not put to the owner one by one).
  *What the model says* (`models/x86/linux.shard` `args_at`): a predicate on a start's
  memory — the count at the stack pointer, an address for each argument, at each address the
  argument's bytes, none 0, and a 0 after them, all from the stack pointer up inside the
  stack's range. A file's theorem takes it as a hypothesis and is for every list of
  arguments. Chosen because it is what a kernel promises and no more: where the strings
  stand, in what order, what follows them, is not said, so no proof leans on a layout.
  Rejected: a start built from the arguments by a function (one layout, the runner's — the
  mistake ruling 25 undid for the stack pointer); the word after the last address, the
  environment and the auxiliary vector (no consumer); that there is a first argument (a
  kernel before 5.18 runs a program with none).
  *How a file reads them*: the start-up is as it was — its one argument is the address of
  word 0 of no data, which is the stack pointer the kernel left — and the function it calls
  loads the count itself. The link theorem (`x86/link.shard` `start_exits_top`) is for a data
  range from the data's first word to any `top` in the stack's range, and gives the answer's
  memory as the start's from the stack pointer up; `start_exits`, for the data alone, is its
  corollary, so no file proven before changed. Rejected: a start-up argument that is a
  loaded word (an instruction, a row kind and a case in three inductions, for what one
  `ELoad` in the entry does); a second range beside the data's (the two are adjacent: one
  range reaches over both, and the proof of `data_ok` for it existed). The range above the
  stack pointer is mapped as the stack is, to read and to write: the model has no
  finer grain, and nothing here writes it.
  *A byte's read*: the model gets `movzx r64, r/m8` and the intermediate machine `ELoad8`.
  Rejected: reading a word and masking it — the eight bytes at an argument's last byte need
  not be mapped by anything the model says. The proof of a load in the pass is stated once
  over the load's instruction (`expr.shard` `lstep`).
  *The program* (`argsum_src.shard`, `argsum_ir.shard`): the sum of the decimal numbers after
  the program's name, in word arithmetic; a byte that is no digit counts as its number less
  48. Its intermediate code is tied STRAIGHT to its meaning under `args_at`, with no low
  form between: a low form that follows pointers takes evidence that names what memory
  holds — the length of a string no code has — and whether a low form may take such a
  parameter is not ruled (`OPEN.md`). Not built: memory whose size the arguments decide,
  and the one size check at the entry that ruling 24 (3) describes — no program here needs
  memory for its arguments.
- Output at the machine's boundary (2026-11-26; the stage ruled in `LAW.md` §6, 24 and 28;
  what follows was chosen in building and not put to the owner one by one).
  *The kernel's answers are an input of a run* (`models/x86/linux.shard`): a run takes, beside
  the processor's state, the list of answers the kernel will give the process's calls and the
  bytes written so far, and a statement about a file is for EVERY list. Chosen because the run
  stays a function — K computes it, the evaluator runs it, the processor is compared with it —
  and "whatever the kernel does" is a quantifier over data. Rejected: a run as a relation with
  a step that may go several ways (nothing runs it); the answers as a function of the call's
  number (a running program holds no function value, `LAW.md` §2, 8, and the runner is one).
  A used-up list answers that everything offered was taken, so the empty list is the kernel
  that never takes less and never fails.
  *What an answer is*: the kernel took a count of the bytes — held to at least one and at most
  what was offered, all for 0 —; it failed, with any error number from 1 to 4095; or it ended
  the process; and the two words it leaves in `rcx` and `r11`. Every answer so stands for
  something a kernel may do, and everything it may do at a `write` has its answer. Rejected:
  one error number (a program that tested for that number alone would be proven and be wrong
  of the others); `rcx` and `r11` as the processor leaves them, the return address and the
  flags (Linux states only that they are destroyed, and the model keeps four of the flags'
  bits). No flag is known after a call that returns. The third kind of answer is not in the
  ruling's words: a write to a pipe nobody reads is answered with a signal that ends the
  process, so a statement naming only an exit would be false of `hello | head -c 3`; the
  processor's run shows it (the shell reports 141).
  *What is outside is not in the processor's state.* `Cpu` is as it was, and no step of the
  processor is given what is outside: every proof over `reaches` — each instruction's rule,
  the frame's laws, every contract, the pass — stands unchanged, and that code which makes no
  call leaves the output alone needs no proof (`laws.shard` `comes_of_reaches`). Rejected: a
  field of the state, which every `reaches` would then have had to say it keeps.
  *`exits` keeps its statement and says more*: for every list of answers the file exits with
  the status having written nothing. No file's theorem in the tree changed its text, and none
  of the generators' output does. A file that writes is stated with `ends`, by an equation:
  how it ends is a function of the answers (`send`, `sends_end`). Chosen over "what was
  written is a start of the text": the equation is what composes — the answers one write
  leaves are the next one's — and the weaker statements follow from it. That general
  consequence is not stated as a lemma; the one for a kernel that takes everything is
  (`hello_run.shard` `hello_exits`).
  *`write` has a rule for descriptor 1 and bytes all mapped to read*; another descriptor and
  bytes not mapped are stuck. Linux answers the second with an error; a model that said so
  would let a proof lean on it.
  *The loop* (`models/x86/write.shard` `write_all`): written by hand, proven once for any
  address it stands at; a failure is told by one comparison — a result above the count offered
  is no count —, and the code then exits with 74, `sysexits.h`'s number for an input or output
  error, so it does not return to its caller. The status is not kept from a program's own:
  nothing reserves a number.
  *The file that writes is written by hand* (`models/x86/hello.shard`), with the model's
  demonstration and trial, and is not compiled. The pass's theorem is of code that returns
  (`reaches`); a compiled function that calls `write_all` may not return, and its run has
  events. An outcome other than a return in the intermediate machine, in the pass's theorem
  and in the link is open (`COMPILE.md` §8) and not ruled; so is the other way, a function
  that fills a buffer the file writes out when it has returned. The text stands in the file as
  the immediate numbers of two instructions the process never comes to: the assembler has no
  line for bytes that are no instruction. Not built: anything read (`read`, `open`), a second
  descriptor, the size check at the entry, memory reserved without being pushed.
- A compiled function that writes (2026-11-26; the platform's function as an ordinary function
  on a modelled World is the owner's ruling, `LAW.md` §6, 29; what follows was chosen in
  building and not put to the owner).
  *A World is a program's own conversation; the model's `Os` is another.* `v3/std/world.shard`
  `World` has of each answer how the call went (`How`, moved there from the machine's model)
  and nothing of the registers a call destroys; the model's `Os` has both. A projection
  (`models/x86/world.shard` `os_world`) and one lemma (`send_put`) join them. Rejected: a
  World that is `Os` — a program's theorem would quantify over the register values of one
  processor. The cost: two functions of one shape, `put` on the platform's answers and `send`
  on the kernel's.
  *A stopped World is a state of the World; a stopped run is an outcome.* In a program a World
  that has stopped (`Failed`, `Killed`) is left as it is by every write, so a function on a
  World is total. In the intermediate machine a call in which the process ends ends its
  caller's run (`Outcome`, `wrun`). Rejected for the machine: a state that absorbs — a loop
  that goes on by what a dead write returns has no answer on any fuel, and its theorem would
  say nothing where a write fails. The two meet at the tie: `tie_put` asks that the rest of
  the program leaves a stopped World as it is.
  *One proof of the pass, over the run with the outside.* The pass's proof is over `wrun`
  alone, and the module's theorem for code that names nothing outside is its corollary. (A
  second run for such code, `irun`, stood beside it at first, every earlier tie stated in it;
  it is gone: see "One run, one rule set" below.) Rejected: a second
  proof beside the first, as the design of 2026-07-09 was built in the tree before this one —
  half of the pass's proof above expressions written twice. `realizes` is restated to say
  where a run COMES to, with what is outside as it was, for every outside; its text therefore
  stands in every statement above the pass, and the seven files' proofs loaded unchanged.
  Given up: nobody can take from `realizes` that the code ran by steps of the processor
  alone. Nothing did but the pass and the link, and both now want less.
  *The link takes an outcome and ONE result.* `start_ends_top` asks, for every memory that
  holds the data, an outcome of the function and that it ends the file in the result named
  (`exit_of out = res`): the memory a function leaves may depend on the memory it was given;
  how the file ends may not.
  *A program's value is a word and a World*, the word the status its process exits with.
  *The failed write's status stays the model's* (`status_io`, 74): a World says `Failed`, and
  what a binary exits with for it is the binding's (`world_res`).
  *The text is data the start-up pushes*, two words: a module has no place for constants. That
  a held word's bytes are known is proven once (`models/x86/bytes.shard` `held_bytes`).
  *The tie is by hand, and the World is in no code.* The intermediate code has no local for
  it: the run has what is outside. Nothing in the language says that a parameter is so
  dropped; the owner was told and agreed in the same word as to the ruling.
  *`write_all` names two things*: the platform's function and the model's instructions. No
  file opens both modules.
- A loop that writes (2026-11-26; the owner chose the stage — "Let's proceed with the program
  with a loop that writes." —; what follows was chosen in building and not put to the owner).
  *The program.* `say` writes each argument after the name on a line of its own: a recursion
  over the arguments on a World. Two writes an argument, the string and then one byte, a
  line's end, from a word the start-up pushes; the length by a loop over the string's bytes.
  One line is a function of its own, so that the tree has a call, not in tail position, of a
  function that writes. Not chosen: one write an argument from a buffer the program fills —
  no code filled a buffer then (`fill.shard` came later, and no program is on it yet).
  *A tie says what the code left in memory* (`models/x86/world.shard` `tied`). A caller reads
  memory after a call, so a callee's tie must say what it left; `greet`'s tie had no caller
  and the relation said nothing of memory. This changes what the entry above chose, and was
  not put to the owner either. (Built as the memory itself, `tied out v m w`; it is a
  condition on that memory since a program stores — "A tie has a condition" below.)
  *One statement of a tie, and a rule a statement form* (`tie.shard`): `ties` of a
  statement's run and `fn_ties` of a function's. The rule for a call of what is itself tied
  (`tie_call`, `tie_ext`) asks, beside what follows where the process still runs, that where
  the process stopped in the callee the caller's World is the callee's. The rule for a call
  that writes (`tie_put`) is that rule on `write_all`'s own tie (`put_tied`); before, it split
  the three ways a write ends by itself. Rejected: each tie splitting a callee's outcome
  itself — `greet`'s tie was 125 lines so and is 40 by the rules.
  *The loop's proof is an induction for whatever is outside.* The statement is for every
  `Os`, so the induction's hypothesis is used on what the line left outside. Where the line
  stopped the process nothing is asked of the hypothesis: the code's run has ended, and the
  meaning's remaining arguments write nothing (the fact the program's build makes of
  `say_each`, from `write_all_dead`).
  *A function that calls nothing outside, inside a program that writes, has the statement of
  one that writes*, its World the World of what is outside as it was (`say`'s first), for any
  outside functions; its caller's rule is `tie_call_same`. (First built as an exact outcome
  `(ORet v m o)` with a rule of its own; replaced when the two runs became one.) `argsum`'s
  digits and `say`'s length are still proofs of one shape, the first in the rules of `iends`.
  *One range for the data and the arguments*: from the pushed word to the top of the stack's
  range (`start_ends_top`, its `top` the range's end). The entry is handed two addresses, the
  word after the data — where the kernel left the stack pointer — and the data's word.
  *What a module with `write_all` as its one outside function needs is stated once*
  (`put.shard` `put_wx`, `x86/put.shard` `put_wx_realizes`, `x86/module.shard`
  `one_out_realizes`); `greet`'s own two theorems for it were removed.
  *The model's runner takes answers and arguments together* (`cases`, the cases between
  arguments `/`), so that a test compares the theorem's right side with the model's run case
  by case in one load.
- One run, one rule set (2026-11-26; the first step of an order the owner agreed to — "I
  agree with the proposed order" —, for a tool that is to write a function's intermediate code
  and prove it; how it is done was chosen in building and not put to the owner).
  *The machine has one run.* `irun`, the run of code that calls nothing outside, is deleted
  with its laws; `iends` and `fn_ans` are definitions over `wrun` — the statement returns the
  word and leaves the memory for EVERY outside, on externals that leave the outside as it was
  — and the eight rules of `iends` are each its rule of `wends`. Every statement above kept
  its text: the views, the six modules' ties, `argsum`'s, and the modules a generator outside
  the tree writes all load as they were. Rejected: keeping two runs and a lemma from one to
  the other — two sets of inversions and fuel laws for one machine, 1,809 lines where 1,135
  now stand. The laws are one file, `ir_laws.shard`; `ir_world.shard` is gone.
  *New work has one statement form*, `fn_ties`, and one rule set, `tie_*`: a function that
  writes nothing is one whose World is the World of what is outside as it was, and a call of
  it is `tie_call_same`. Rejected: an exact outcome `(ORet v m o)` for such a function with a
  rule of its own (`tie_call_ret`, removed) — two statement forms for a tool to choose between.
  Given up: that the outside after such a call is the very `Os` before it; a caller has the
  World of it, which is all a tie states.
  *Why now*: a tool that writes proofs would otherwise write two dialects, and a function that
  calls nothing outside could not be used by a program that writes without a second proof.
  The older ties (`argsum`, the six modules) stay in the rules of `iends` until a tool writes
  them; nothing forces them over.
- A tie has a condition on the memory left, a representation a region (2026-11-27; the second
  step of the same order — a storing program and a long function by hand, to settle what a
  tool is to be given for a function. The owner ruled the form: of "One form. Every function
  states a condition on the memory left; 'unchanged' is the simplest case. `greet` and `say`
  get restated." against a second form kept beside the first, "1: a". The rest was chosen in
  building.)
  *A condition, not a memory.* `tied out v K w`: the code returned the word, left a memory K
  holds of, and left outside what the World is of. Code that stores cannot name the memory it
  leaves ahead of its run; it can say that it is the memory given but for a range, and that a
  result stands in it. The rule for a call of what is tied (`tie_call`, `tie_ext`) gives what
  follows the call ANY memory the callee's condition holds of. The two conditions the tree's
  functions give have names (`tie.shard` `unchanged`, `changed_in`), so that a statement
  writes out no function where it needs none. Rejected: the memory left as a term — a
  function of the arguments written beside the code, which every caller would unfold —; and
  an existential outside the tie — no rule could step under it before the memory was chosen.
  *A loop owes a condition on the memory it was entered with.* After a store its tail call
  gives one on the memory it was called with; the condition is weakened there (`tie_weaken`)
  by the store's own frame.
  *A representation says where its value stands* (`rep.shard`): a relation with a region
  [lo, hi); the lemmas a match on the value gives, in the terms code computes — the word
  loaded, the test's outcome, the rest at the next address —; and one `_keep` lemma: the value
  stands in any memory that is the first outside a range apart from the region. What a run
  may read or write is a fact of its range list (`readable`, `writable`), not a stack's range
  by name. A tie's own text is then a rule a statement, a lemma cited for each load and test,
  and one line for each value carried over a store. Rejected: those facts proven inside each
  tie, as `say`'s and `argsum`'s ties have them — the same arithmetic a third time. `say`'s
  ties are restated in the one form and are NOT moved onto these lemmas.
  *The program.* `up` writes each argument with every character replaced by the next, ONE
  WRITE A CHARACTER, from a scratch word of the file's data in which the code stores the
  character's word. One write a character is the meaning's and not only the code's: a World
  has how each write went, so a program that offered an argument's characters in one call
  would be another function of its World. A buffer filled and written once is here a
  different program, not another representation of this one.
  *Not added*: a store of one byte, division. The program needed neither — the word is
  stored and its first byte written.
- Chosen in closing the first program (`v3/compile/ir_laws.shard`, `calls_lo.shard`,
  `calls_ir.shard`), not put to the owner one by one. The rule of a call that returns
  (`iends_call`) takes the callee's fact as `fn_ans` states it — what a tie proves and what the
  pass's theorem realizes — and the run of what follows the call; the two are given on two
  fuels, and the statement runs both on one, so the rule takes the sum of the two and a run
  given more fuel answers the same (`wrun_more`, by induction on the fuel, a case for each
  statement form). Not a run that hands the callee and the rest a fuel each — the run would
  have to split its fuel, and the pass's proof, which is by induction on the one fuel, would be
  proven again; not a run stated as a relation with no fuel — the run is a function, which K
  and the evaluator compute, and a test compares it with the processor. A function's tie is
  stated for any program that has its callees at the indices its code names, so it names no
  program and is used unchanged where the module grows. The first program's functions are
  over `(BitVec 64)` and are meaning and low form at once; not over `Nat` with bounds — how an
  integer of any size is represented is open on purpose (`COMPILE.md` §8). The function its
  file enters takes three words, two of them addresses it does not use, because the sample
  the tree's files share hands those over (`x86/startup.shard`). What a
  run of a statement says of its parts stood in the pass's proof and now stands with the
  machine (`ir_laws.shard`), since the fuel's law is proven from it. `ir.shard` and
  `x86/startup.shard` hold no proof: the pass reads none, and a file's definitions do not
  import the link theorem.
- The start-up as data (`v3/compile/x86/startup.shard`, `link.shard`; on the owner's ruling,
  `LAW.md` §6, 24; the choices inside it not put to the owner one by one). A file's start-up
  is two values: the words `data` it pushes, the last first, so that the list stands in memory
  with its head lowest; and at most six arguments, each a word or the address of one of the
  data's words. A buffer is a stretch of the data, spare memory a stretch of zeros, a count a
  word: which stretch is which buffer is the file's to say, and the link theorem
  (`start_exits`) knows two lists — not a description of typed buffers, whose theorem would be
  an induction within an induction for the same files. The theorem is by induction on the data
  and on the arguments, over a table known from an address on (`tail_at`): a row is found first
  match first, so the start-up's rows are found whatever the lines appended lay out to. An
  address is taken from the stack pointer when the start-up runs (a move, and eight times the
  index added); not a constant computed from where the model's runner starts the stack
  pointer, as first built — K accepted that start-up's theorem, the model's run exited with the
  status, and the processor's run was killed: the model's start then fixed the stack pointer
  and a kernel does not (the next entry: it no longer does). Every word is moved by the
  ten-byte form, one length for any word; the
  start-up is not tuned for size. `link_exits`, the theorem for the sample of the tree's files,
  is a corollary. The hand-written `dot` stands at one address, its contract being over its own
  rows: it moved with the start-up's length, from 4194489 to 4194547, and the model's trial,
  whose rows they are, has 58 bytes that are never run after its own start-up so that its
  functions stand there; not hand-written code proven for any address, which is the trial's
  proofs written again.
- The stack's place is not promised (`v3/models/x86/linux.shard` `start_at`, `stack_ok`;
  `v3/compile/stretch.shard`; `x86/link.shard`; on the owner's ruling, `LAW.md` §6, 25; the
  choices inside it not put to the owner one by one). A file's theorem is for every start
  `(start_at lo sp hi r f m)` that `stack_ok` allows: the stack's range [lo, hi) begins at or
  above a bound the theorem states — the table's end and the fifteen bytes the processor reads
  past an instruction —; under the stack pointer sp stand the words the file needs — the
  data's, the function's stack need, the return address —; sp is inside the range; and the
  range ends at or below 2^47. No alignment is assumed, none being used. What stands at sp and
  above — the count of the arguments, the arguments, the environment — is not modelled.
  Rejected: the one start the model's runner makes (`runner_start`: eight megabytes under
  7FFFFFFFF000, the pointer a page under the top) as the start of a statement. Under it every
  address of a buffer was a number and a file's evidence was `decide` on that number; K
  accepted the start-up that passed those numbers as constants, and the processor killed its
  file. Checked after the change: that start-up's two facts — its buffer mapped at the
  constant, its buffer held there — are refused for an unknown sp (`decide` does not evaluate;
  a type mismatch) and accepted where sp is the runner's number. `runner_start` stays as an
  instance, for the model's runs. What a file shows of its buffers is stated once, for a
  stretch of a range of words from ANY address b (`start_buf`, `start_apart`, `start_holds`):
  all that is asked of b is that the range ends at or below 2^47, which `start_exits` hands to
  the file's hypothesis about its answer. A file states that its code ends at or below its
  table's end (`X_code_end`), where it stated two comparisons with the runner's stack and one
  of its stack need with the runner's room: the need is now in the theorem's own hypothesis.
  The sample of the tree's files (`sample.shard`) and each view's theorem on it are for any
  address of the data. The model's own trial and its demonstration (`buffers_exits`,
  `demo_exits`) are for every such start too, each proof written again a rule an instruction:
  the trial's seventeen first instructions in stages, the state after each a state of the
  process told by where its stack pointer stands (`v3/models/x86/process.shard`), its
  contract's nineteen hypotheses met by where ten words lie in the stack's range; the
  demonstration by a contract of each of its two functions' code, where it was one
  evaluation. Checked: two of the nineteen as the old proof had them — the stack pointer and a
  buffer's address as numbers — are refused for an unknown start and accepted for the
  runner's.
- Chosen in joining hand-written code through the seam (`v3/compile/lo.shard`, `two.shard`,
  `examples/dot/dot_hand.shard`, the views `dot/` and `sqdiff/`), not put to the owner one by one; the
  first of them the owner ratified on its report (`LAW.md` §6, 22). The answer of a
  function called from outside its module is its low form: the function of the argument words
  and the memory that the intermediate machine's run takes for it is the low form's value where
  the low form's evidence exists, and no answer elsewhere (`ans_on`). Whether evidence exists is
  decided by no program — the definition rests on `Classical.choice`, one of the three axioms a
  theorem here may rest on —, so the evaluator does not run a caller's intermediate code against
  such an answer. Not a function that decides the evidence by computing — a decision would be
  written and proven complete for every form of evidence, and a low form that follows pointers
  takes parameters no code holds (`COMPILE.md` §8), whose existence nothing computed from the
  words decides; not the lists read back out of memory with the meaning applied to them, the
  form tried outside the tree — the hand-written code and the compiled code would be proven
  against two answers, and a caller against one of them. Code proven against another form of
  its answer is brought to this one by a law of the statement (`realizes_sub`: code that
  realizes an answer realizes every answer that says no more): the hand-written `dot` from its
  author's contract over two lists — the lists read out of the machine's memory, which stand
  in the answer's memory too since the buffers are in the ranges, and the low form's value
  there their meaning's by the view's first fact; not by a proof that the low form reads the
  ranges alone, which opens the low form's body —, the compiled `dot` from its run, by its
  tie. A caller's tie is stated for any outside
  functions whose function at the index answers as that answer does, as it is for any program
  with its callees at their indices. `dot`'s contract is stated over its own ten rows, and a
  part of a table is in place where the whole is (`models/x86/part.shard`); the rows keep the
  addresses they were written for — a contract at any address is `dot`'s proof over a variable
  base, and placement is open (`COMPILE.md` §8). The caller is a new function and not the
  trial's `both`: `both` calls `addto`, which writes into its buffer, and no hand-written
  function that writes is at the seam yet. In the file of two compiled modules each goes
  through the pass on its own, the second handed the entry and the stack need the pass answered
  for the first; nothing joins two modules' intermediate code.
- Chosen for a function at a seam that writes memory (`v3/compile/lib/upd.shard`, the views
  `addto/`, `both/`, `total/`), and not ruled by the owner: tried outside the tree, reported
  with these four named as the owner's to rule on, and moved into the tree on "Go ahead and move
  it in" — a go for the move and no ruling on the four. (1) The low form's value is a pair, the
  result word and the memory after — the type the intermediate machine's run takes for an
  outside function's answer, so the answer is the low form with nothing between. Not two
  functions, one for the word and one for the memory — a view would state two signatures for one
  computation; not the memory alone where there is no value — the seam's statement has a word in
  every answer, and there would be two shapes of writer. (2) A function with no value returns
  the word 0. Not any word — the answer is a function of the arguments, which every code that
  realizes it agrees with; so the trial's hand-written `addto`, which leaves in the result
  register what its loop left there, does not meet this answer as it stands. (3) That the
  written buffer lies apart from the one read beside it is evidence in the signature. Not a
  hypothesis of the first fact alone — the answer at a seam is the low form wherever its
  evidence exists, so with apartness outside the evidence every implementation would have to
  give this low form's bytes on buffers that overlap, where the meaning says nothing; and a
  caller that passes one buffer twice is refused at the call and not at its own first fact. (4)
  The view states what the function leaves alone as a law of its own: every byte outside the
  written buffer's words is as it was (`same_outside`), under no hypothesis about what memory
  holds; and the first fact says what the written buffer holds after (`holds`). These are the
  two forms the hand-written contracts on the model are stated with. Not one equation giving the
  memory after — it would name a function that writes a list into a memory, which the model does
  not have. A caller's view states both again of itself, and asks the same evidence of its
  caller: what the view below asks and says of memory passes up through every view above it.
- What a function reads is no law of its view (`v3/compile/lib/two.shard` `reads_on`; proposed to
  the owner as a law added to a reader's view, and on "proceed with the reader's interface step"
  found to need none). A reader's first fact gives its value for whatever lists stand at its two
  addresses, so for the words read out of either of two memories that agree on its buffers'
  words: its value is one in both. Proven once for the signature, with the first fact an
  argument; `dot`, `sqdiff` and `gap` have it as their views stand. Not a law `F_lo_reads` in
  each view — proven behind each view from the body, and from the callee's by each caller above,
  where the first fact already says it. A caller that reads, after a call that writes, a buffer
  the call did not write has the two memories agreeing on that buffer from the law of what was
  left alone and the evidence that the buffers lie apart (`upd.shard` `kept_apart`), and the
  reader's value then one before and after. Not the reader's first fact taken, in the memory
  after, at the list the caller was given — that list may be longer than the count, and beyond
  the count it may lie in the written buffer; not, as first built, at the words read out of the
  memory before, in both memories and at the caller's list — three uses of the fact for one,
  with those lists written out in each.
- Chosen for the programs whose ties are claimed (`greet`, `say`, `up`), and not ruled by the
  owner beyond rulings 32 to 35: (1) the driver is a library (`v3/compile/claim_build.shard`)
  and a build program is its kit and one call, the kit a value of four lists — the rules of
  each statement form, the lemmas, the lemmas that carry a fact to another memory, the source
  functions. Not a function the project passes that makes the walk's context — the kit is
  data, and a function would be the first passed across the library's edge; not one build
  program for the examples with a table of kits — that is a configuration format (ruling 32).
  (2) A call of a function of the program has three rules at a World, tried in order
  (`at_call_pure`, `at_call_kept`, `at_call`), the first two for a callee whose condition is
  that the memory is left as it was: what follows the call runs on the memory the call was
  made on. Not the one rule with the fact `(unchanged m m1)` carried to the memory after —
  carrying asks a region the changed range lies apart from, and that condition names no range;
  not a rewrite of the goal by that equation inside the walk — the walk would know one
  condition's word. (3) The walk's normal form of a meaning takes a value written as a pair
  apart (`pair_world`), so that a claim says "the World of the program's value" and the
  goal a write leaves is still headed by the write. Not the World written out in the claim —
  the claim would restate the meaning's body.
- A PRODUCER OF CLAIMS is a model's session, a brief and a check (`v3/compile/PRODUCER.md`,
  `claim_check.sh`). The frame was agreed by the owner earlier as one word of assent to the
  agent's proposal — a model writes a small claim (the code and how each value is
  represented), never proof text; a fixed step proves or refuses; the model runs when a
  function is written, never in a build — and the agent put two directions after `greet` and
  `say`: a first producer, or the six older programs brought into the claim form first. The
  owner: "Let's knock out 2 quickly then proceed with 1."; told that the six are not quick
  (their ties are the older statement with no World, their loops count on a word by a
  measure, and five are modules whose tie is a law of their view): "that's fine: we can leave
  2 for later and focus on 1 now". Tried outside the tree first: two sessions of a small
  model (Claude Haiku), each handed a meaning it had not seen and the brief, each allowed ten
  runs of the check, wrote the code and the claim of `twice` (four functions, proven at the
  second run) and of `echo` (five, at the third; a design the agent's own hidden one did not
  share). The failed runs were a path the brief left ambiguous, a parenthesis, and one design
  — a list's count tested twice in one function — that the model changed on reading the goal
  the walk left open. The files in the tree are a second pair of sessions' on the brief as it
  stands there. What that does not show is in `v3/compile/README.md`. The order of what comes
  next, the agent's, on the owner's "Agreed with your order, go ahead" (bare assents, both):
  the brief, the check and the two programs into the tree; then a program's file made by a
  fixed step, so that a produced program is a proven file; then the lemmas that nothing is
  written after a stop made by the build; then the walk widened to a loop counted on a word
  and a test no lemma decides — which the six older programs need too. Not the walk widened
  first: every program a producer could then be asked for would still stop short of a file.
- A PROGRAM'S FILE IS MADE BY ITS BUILD (`v3/compile/x86/file.shard`, `start_rep.shard`,
  `file_walk.shard`; `v3/compile/README.md`, "A program's file, made by its build"). The
  agent put three choices to the owner with a first test from outside the tree — one library,
  thirteen lemmas and the walk's search proving the file's theorem of all five claimed
  programs with no hand layer — and its lean on each; the owner: "1: a, 2: a, 3: a -- let's
  proceed." (a bare assent on each). (1) WHO SAYS WHAT THE START HOLDS: written — two
  definitions beside the code, the data words pushed and the addresses handed over. Not
  derived by the build from the hypotheses of the entry's claim — a derivation would have to
  choose a layout, and a producer that wrote the code knows what its entry is handed. (2) HOW
  "the start provides what the entry's claim assumes" IS PROVEN: by lemmas of what a start
  hands over, one for each kind, and the walk's search. Not a fixed menu of slot kinds with
  one theorem by induction over the slots — a new kind would be a change to the menu's type
  and its theorem, where it is now a lemma. (3) HOW THE FINAL THEOREM IS STATED: by one
  definition of the library, a line a program. Not written out for each program — twelve
  lines that differ in four names. Chosen inside it and not put to the owner one by one:
  the start's two definitions and the file's theorem stand at the end of the claim, so a
  producer still writes three files; a program that takes no argument has a statement of its
  own (`file_ends_plain`), so that nothing is assumed of the stack above the pointer, and
  both statements are corollaries of one theorem for one start; what a process ends in is
  the model's (`models/x86/world.shard` `prog_res`, `plain_res`), not each program's own
  function; and THE FILE IS WRITTEN FROM THE ACCEPTED THEOREM — the term from the statement
  K accepted, its bytes read off by the elaborator's reduction, and K asked that the term is
  that list before a byte is written. Not the evaluator run on a writer program, as the
  three hand layers had it — a second statement of which file is meant, in a second run; not
  the bytes as read without K's word — the reduction is the toolchain's, which nothing
  trusts. With the hand layers deleted, a program's file exists only where its build
  program runs, so the cases of a file and the processor's runs moved from the kernel tests
  of `greet`, `say` and `up`, run on both engines, to `v3/compile/test/claim_build.sh`,
  native only (ruling 35); the kernel tests keep the libraries. Choice (1) was then tried
  on a meaning no session had seen, `shout` — each argument, then a mark and a line's end in
  one write: one session of a small model (Claude Haiku), handed the meaning and the brief
  with its section on a start, wrote the code, the claim, the start and the file's theorem,
  and the check proved all five at its first run and wrote the file. The start it had to
  work out — two bytes in one data word, the first the lowest — is a case the brief had not
  stated; it is stated now. One session, a near copy of `say`.
- THE FACTS OF A MEANING ARE MADE BY ITS BUILD (`v3/compile/stop_walk.shard`;
  `v3/compile/README.md`, "The facts of a meaning, made by its build"). What a tie's rules and
  a file's theorem ask of a meaning's functions — that each leaves the World of a process that
  has stopped as it is, and the status the meaning gives — was eighteen lemmas proven by hand
  in five programs' meanings and named by hand in their kits. The agent proposed that the
  build state and prove them, and put one choice to the owner: whether the fact is written
  anywhere. DERIVED: nobody writes it; the build reads each function's type and equations,
  states the fact, proves it, and prints it. Not a line a function in the claim with its
  proof left to the build — the sentence is the same for every function, so writing it gives
  a reader nothing to check and a producer one more thing to get wrong. The owner: "My only
  question is if derived will be flexible enough. Is it actually an adequate approach for
  every function we may want to write in shard, or is the surrounding harness flexible enough
  for an excepting function to implement something else?" The answer given: the STATEMENT is
  general — the tie's rules dictate it, not the function —; the PROOF is a recipe that
  follows the function's own recursion and knows the patterns it was taught, and it stays
  shallow, since the fact holds for every argument and needs no invariant of the data; and
  the ways round exist — the walk uses any lemma a kit names, whoever proved it, and a claim
  may state the fact itself. The owner: "Agreed, let's proceed with option a on that basis."
  So a function the recipe does not cover does NOT stop the build: no fact stated, or one
  stated and its question left with the cause `no_fact_made`, the function named either way;
  K decides each tie as before, and a tie that wants a fact nobody gave stays open. Not a
  refusal of the build at the first function with no fact, as the agent had first listed —
  that would have closed the way round the owner's question was about. Chosen inside it and
  not put to the owner one by one: ONE form a function, the one that composes
  (`forall x w, x = w -> stopped w -> F … x = w`, as `std/world.shard` `write_all_dead`),
  proven by its own induction with every other argument under the `forall` — the two forms
  the hand lemmas had are its instances; the facts are theorems of the module the build makes
  of the claim, read where the claim's first theorem stands, each a question with the hint
  `(stops)`, so that the same step answers a fact an author states; a fact's proof is the
  walk's one search, over the facts made before it; and the kits name no lemma of a stop —
  the outside write's own is the step's. With the hand lemmas deleted these facts are checked
  where the builds run, natively (`v3/compile/test/claim_build.sh`; ruling 35); what the
  recipe covers and what it leaves is held on shapes no program has
  (`v3/compile/test/stop_facts.sh`). The whole was then tried on a meaning no session had
  seen and nothing was proven of, `wrap` — each argument in square brackets on a line: one
  session of a small model (Claude Haiku), handed three functions and the brief without its
  sentence on the meaning's lemmas, wrote the code, the claim and the kit; the build stated
  and proved three facts, and the check filled the four ties and the file's theorem at the
  first turn that got past the count of parentheses. One session, a near copy of `say`.
- A TEST ON DATA IS WALKED BOTH WAYS, A LOOP THAT COUNTS IS TIED BY INDUCTION ON ITS COUNT,
  AND A MEANING'S NUMBERS ARE WORDS OR NATURAL NUMBERS (`v3/compile/walk.shard`,
  `num.shard`, `stop_walk.shard`; `v3/compile/README.md`, "A test on data, and a count").
  The walk tied code only to a meaning whose every choice was a match on a list. Before a
  design was put, two defects of what stood were measured: a build DID NOT END on a meaning
  that counts on a machine word — stopped at 150 s and at 240 s, 4.4 GB after 45 s; the one
  equation of a function that calls itself under a measure rewrites its own result, and the
  normal form had it for a rule (shown by the run: with that equation left out the same
  build ends in 4 s) — which broke the basis of the entry above, that a function the recipe
  does not cover does not stop a build; and a function with five writes in a row was not
  tied, the premise a write asks of a stop being solved three deep. Both are mended and
  pinned (`v3/compile/test/tie_shapes.sh`). The design was put with one choice, what a
  meaning's numbers are: (1) machine words, with the two uses of natural numbers that cannot
  overflow — a byte compared with a constant, a count going down; (2) natural numbers
  throughout, each sum then wanting a proof that it stays below 2^64, where the bounds come
  from a design of its own; (3) both now. The agent recommended (1). The owner: "Let's aim
  for both now -- proceed." A choice with no reason given: a checkpoint, cheap to reopen.
  Chosen inside it and not put to the owner one by one:
  - a test nothing settles is followed in the CODE's order (`tie_at.shard` `at_if`, applied
    where neither rule of a branch closed), and the meaning's `if` is settled in each side
    from what the comparison answered — not the meaning's test split first and the code's
    answer derived from it, the shape of the hand proofs (`examples/dot/dot/tie.shard`), which wants the
    walk to know where a meaning tests before it reads the code;
  - a count's induction is on the measure READ FROM THE FUNCTION (`F.dec_1`), the hint naming
    only the local counted on; the function is opened once inside it. No theorem a side of
    the test (`F_turn`, `F_done`) is stated. The call's descent is a lemma of the library's,
    from what the test's side left among the hypotheses — NOT the function's own descent
    proof used again, which the design as put had said: that proof is stated over the
    arguments packed as one and does not apply by matching;
  - a tail call's rule states the Worlds' equation before it asks for the callee's tie, so
    the tie is asked for at the World the meaning names; and a search that asks what a word
    stands for asks a fact before `rfl`;
  - a word stands for a number by a hypothesis `(= (w64_val x) n)` of the tie, as the
    counted length already did (`lib/len.shard`); BOUNDS ARE THE CLAIM'S HYPOTHESES, in its
    author's words, closed where they can be by linear arithmetic from the tests on the way
    and the words' ranges. So a file's theorem of a program whose tie keeps one is
    conditional on it. No program of the tree has one: every count in them comes from what
    the kernel or a string's end bounds;
  Held: on shapes no program has, a count on a word, on a number down, up to a bound, a sum
  with its bound, and the sum with no bound left open as it must be
  (`v3/compile/test/tie_shapes.sh`); two programs made to files, `skip`, which tests a byte
  of each argument, and `tally`, which counts them (`v3/compile/test/claim_build.sh`). The
  whole was then tried on two meanings no build had run: `digits` — each argument that
  begins with a digit, two tests of a byte one after the other — and `bars` — for each
  argument a row of stars as long as it is, a count taken from a string's length. One
  session of a small model (Claude Haiku) each, handed the meaning, the brief with its two
  new sections and the check: `digits` was proven to its file at the first turn — the
  session made its files from `skip`'s —, `bars` at the second, the first lost to a count of
  parentheses, in four functions of the session's own ordering with the loop that counts
  called from the loop over the arguments. One session each; `digits` a near copy of `skip`.
- THE LOWERING HAS A JUMP FOR EACH OF THE FOUR COMPARISONS (`v3/compile/x86/pass.shard`
  `jcc_not`, `x86/stmt_if.shard`; `v3/models/x86/laws.shard` `cmp_e`, `cmp_ne`). The pass
  knew below and not below and refused a function that tested for the same word, so `skip`
  asked "is the byte 45" as "not below 45, and below 46", and three lemmas read that back.
  The owner, offered it as the next piece: "Let's continue with the x86 step equality". Now
  `jcc_not` answers a condition for every comparison — `ne` for the same, `e` for not the
  same — and the pass refuses none. Chosen inside it and not put to the owner one by one:
  - the proof of a branch is stated AROUND ONE LEMMA, `jcc_not_ok`: after the comparison of
    two words the jump's condition reads the negation of the comparison's answer. The proof
    had a case for each comparison and each way it went, four of them 85 lines each, and
    two more comparisons would have been four more; it is now the lemma's four rows and two
    cases, by the answer. Rejected: the four cases added beside the four;
  - what the model's comparison leaves in the zero flag is proven from the word library
    (`models/x86/word.shard` `w64_sub_same`, `w64_sub_differ`: one word less another is
    zero exactly where the two are the same number);
  - `skip`'s code asks by `CEq` (its file is 1071 bytes, was 1114), and of the three
    lemmas of "is it k" by two comparisons two are removed; the third,
    `test_ltu_false_ne`, stays for what `below 1` says of a count that is not spent
    (`tally`).
  Held: for each of the four comparisons, on a word below, the same as and above the other
  and on two that agree in the low byte alone, the intermediate machine, the model's run of
  the pass's file and the processor's agree (`v3/compile/test/compile_calls_cases_test.sh`,
  `v3/compile/test/calls/cmp_ir.shard`); a count down to zero asked by `CEq` and a test of a number
  asked by `CNe` are tied (`v3/compile/test/tie_shapes.sh`); `skip` is proven to its file
  and run (`v3/compile/test/claim_build.sh`). The brief was then tried on a meaning no build
  had run, `flags` — of each argument that begins with a dash, what follows the dash —: one
  session of a small model (Claude Haiku), handed the meaning, the brief and the check,
  asked for the dash by `CEq` and was proven to its file at the second turn, the first lost
  to a count of parentheses. One session; five of its six functions are `skip`'s. No
  program of the tree asks by `CNe`: that jump is held by the comparisons' test and the
  shape alone.
- A LIST A FUNCTION MAKES STANDS IN A BUFFER ITS CALLER GIVES (`v3/compile/lib/fill.shard`; ties
  of code on it in `v3/compile/test/tie_shapes.sh`). Until here every value a tie spoke of
  was one the kernel left in memory or the file held; the owner, on what was to follow
  `LAW.md` §6 ruling 36 — a representation designed and proven by hand, then functions on it
  proven with no proof written: "Proceed with step 1." The form is C's: the function is
  handed an address inside a region it may write, stores a byte an element, and answers the
  address after the last. Chosen inside it and not put to the owner one by one:
  - the condition is stated FROM THE ADDRESS ON (`wrote m lo hi d l`: the memory given but
    for [d, hi), the bytes of l from d), with no word for what the buffer held before d.
    A function that stores a byte and goes on gets the rest's bytes from d + 1 from its tail
    call, and one lemma (`wrote_cons`) makes its own condition of that; the tie is by plain
    induction on the list read. Rejected: the buffer's contents so far as a parameter, the
    list after the call a list joined to it — every step would then owe a fact about joined
    lists, which no walk's normal form gives;
  - the answer is `(end_of d l)`, a function BY RECURSION ON THE LIST, named among a kit's
    source functions so that the walk's normal form steps it with the meaning — the word a
    tail call's tie has is then the word the function's own tie has, by matching. Rejected:
    `d` and the list's length added, which leaves the walk arithmetic on a length at every
    return;
  - the room a function asks for is stated BY A LIST (`room lo hi d s`: a byte for each
    element of s), the list read: its lemmas then fit the cases an induction on that list
    makes, with no premise about a number. It says nothing of a memory, so nothing carries
    it over a store. What it costs: a function that stores more bytes than it reads
    elements has no way to say so yet;
  - `wrote` holds its own bounds, so a caller that writes the bytes out asks nothing but
    it: the three facts of a write are its lemmas with the count as the two words'
    difference;
  - THE STORE IS OF A WORD, a named shortcut: the intermediate language has no store of one
    byte. The byte wanted is the stored word's lowest (`models/x86/laws.shard`
    `mem_put64_low`), the seven above it fall where the next stores write or after the
    list, and `room` keeps eight bytes past the last. It defers the store of a byte — an
    instruction of the model, a statement of the language, a case of the pass and its
    proof —, after which the eight go from `room`'s body and from `wrote_cons`'s proof and
    nothing stated over them changes. Until then a list cannot be made back to front, nor
    in the place of the one read;
  - not built, and the next thing a PROGRAM on this needs: where room comes from. Nothing
    makes a buffer fit an argument of any length; a program owes a test of a length against
    the buffer's size, or memory whose size it asked for.
  Held: the first fourteen lemmas are accepted on both engines
  (`v3/compile/test/compile_up_test.sh`); a string copied, copied with each character
  changed, copied without its dashes, and a caller that has the copy made and writes it in
  one write are tied with no proof written and no change to the walk; the copy with no room
  promised and the copy said to leave other bytes than it stores stay open, each where it
  is wrong.
  THEN TRIED WITH A PRODUCER (the owner: "proceed with step 2"): a session of a small model
  (Claude Haiku), handed the brief's section, the check and a meaning of five functions no
  example has (`v3/compile/examples/fills/fills_src.shard`: the digits of a string, an underscore for each
  dash, the string and a line's end, and two that write one of those lists in one write).
  Three were proven at its second turn, the first lost to a count of parentheses. Two it
  left, naming the fact that was missing and writing no proof: the line's end is a byte more
  than the string has characters, stored and then answered with no call after. Chosen for
  that, by hand:
  - one lemma more, `wrote_step`: `wrote_cons` of one memory, for a function that stores
    and then answers; its proof is `wrote_cons` applied;
  - room is stated for a list AS LONG AS WHAT THE CODE STORES — the string with the bytes
    after it, `(List.append s (cons 10 nil))` —, and nothing was added for it: where the
    string is a `cons` the joined list stands as one, so `room_store` and `room_tail` meet
    it as they are. Rejected: that `(room … nil)` let one byte be stored, which the eight
    bytes kept for the word store would bear today (the producer's own reading) — the eight
    go with a store of a byte, and a room would then promise what it has not. Rejected too:
    a lemma for a list one longer at its head (`(cons 10 s)`): written and checked outside
    the tree, and not needed.
  A second session, handed the brief with those two things said, changed the room in the
  two ties and the kit by one name, and all five were proven at its first turn. Held: the
  five ties and the two facts the build makes, by `v3/compile/test/claim_build.sh` (a claim
  with no file's theorem: nothing is written, and the test says so); the fifteen lemmas on
  both engines. What this is and is not: one meaning, two sessions; every function a loop
  over ONE string that stores at most a byte a character and at most one after it; the
  miss was of the library, found by the first function that asked for more than its
  examples, and mended in a line because the fact was already there in another form.
- A PROGRAM SHOWS ITS BUFFER HAS ROOM BY A TEST OF A LENGTH (`v3/compile/examples/under/under_src.shard`,
  `under_ir.shard`, `under_claim.shard`, `under_build.shard`; `rep.shard` `buf_rep`,
  `fill.shard` `room_fits`, `start_rep.shard` `start_buf…`). A function that fills takes its
  room as a hypothesis, and so did every caller; an argument is as long as it is, so no
  program stood on a buffer. The owner: "proceed with the length check". Chosen inside it
  and not put to the owner one by one:
  - THE MEANING SAYS BOTH WAYS. `under` writes each argument on a line with an underscore
    for each dash: whole in one write where it is shorter than 64 characters, a character a
    write where it is not. The bytes are the same; which writes are made is part of what a
    program on a World means, so the bound is in the meaning, and a reader of it sees the
    buffer's size. Rejected: a long argument written as it is, or passed over — less code,
    and a program nobody would want; a reserved status for "too long" — a declared failure
    the outside has no part in, which no tie here had a form for then (it has since:
    `short.shard`, `rev`). Not built, and the form
    C would use where the size is not known ahead: memory whose size the program asked for;
  - the buffer is A REPRESENTATION OF ITS OWN (`buf_rep lo hi d j`, j words from the word
    d), handed over by a start as j of the data's words; room is shown from it and a
    comparison of numbers (`room_fits`, `room_fits1`), which the walk closes by arithmetic
    from what the code's test left among the hypotheses. Stated in words, not bytes, so
    that the count a tie names is the count a start's lemma has, by matching;
  - `room_fits1` is for ONE byte after the list read. The general statement — any bytes
    after — wants the length of those bytes as a number the search can compute, and an
    equation whose right side is unknown is answered by the search with the left side as
    written; left until a function stores two;
  - a tie whose room is to be shown states the room BEFORE the string's representation.
    The walk settles a rule's last premise first; with the room last the lemma was asked
    about a string not yet named and the arithmetic had an unknown in it. The examples and
    the brief were changed to that order; the producer's `fills` ties, whose callers have
    the room as a hypothesis, were left as written;
  - ONE REGION for all the program writes. The function that writes a character a call
    needs a scratch word; it is the buffer's first (`buf_cell`), and its condition is the
    buffer's region (`changed_put64_in`). Rejected: a scratch word of its own beside the
    buffer — the function that tests the length would then leave one region changed on one
    side and another on the other, and a condition on two regions is in no rule
    (`README.md`, "Not here": two functions in one chain that write different buffers).
  Held: `under` is proven to its file by its build and run by the model and the processor
  on fourteen cases — arguments of 63 and of 64 characters among them, failures inside a
  line and inside a long argument (`v3/compile/test/claim_build.sh`); on the processor an
  argument of 63 characters is one write and one of 64 is 65. The library's lemmas on both
  engines (`compile/test/compile_up_test.sh`, `compile_file_test.sh`).
  THEN HANDED TO A PRODUCER (2026-12-05; the owner: "proceed with the producer test").
  `under` was by hand, so nothing showed that the brief carries a program on a buffer. A
  session of a small model was handed a meaning no build had run (`v3/compile/examples/nums/nums_src.shard`:
  of each argument its digits on a line, whole in one write where the argument is shorter
  than 24 characters, a question mark on a line where not), the brief and the check, and no
  word on how many functions, how large a buffer, or which data words. It wrote five
  functions, a buffer of four words — the least the room's lemma takes for 24 —, a start of
  the mark's two bytes in one word and the buffer, the five ties and the file's theorem:
  proven to the file at its second turn of the check (125,000 tokens, 18 tool calls, under
  five minutes). The first turn left the function that fills open: its kit was `under`'s,
  which names no lemma for an element nothing is stored of. NO LEMMA WAS ADDED AND NO RULE
  CHANGED; the brief gained the kit of a program on a buffer and the lemmas' premises beside
  the bound. Chosen for the test, by me: a list `under` does not make (elements dropped, a
  last byte), another bound, and an answer to a long argument that stores nothing — so that
  the function that fills, the buffer's size, the data and the hypotheses of a second read
  region could not be copied. What it did copy, as the brief tells a producer to: the
  length, the loop over the arguments and the entry are `under`'s. Not shown by it: a long
  argument handled with a scratch word in the buffer (`under`'s way, by hand only); a buffer
  that is not the data's second word (`start_buf_apart_r` is held by the library's test
  alone); more than one session.
- HOW MEMORY IS ALLOTTED IS A LIBRARY'S; THE FILE'S STEP NAMES NO REPRESENTATION (2026-12-05;
  `LAW.md` §6 ruling 37). On a proposal for data a program builds (a region with a mark;
  `arc-2026-11-20/region_page.md`, not ratified) the owner's reservation was that no scheme
  for allotting memory take up space in how shard is compiled. Read against the files, the
  line held but in one place, made the same day for `under`'s buffer: the step that proves a
  file's theorem named four representations (`fw_rep`) and held the list of the lemmas of
  what a start hands over (`file_lemmas`, the buffer's seven among them). And
  `x86/file.shard` imported `rep.shard` and used nothing of it. Put to the owner with two
  more questions, each with a lean; the answer: "yes to all three, proceed with the file-step
  fix" (a bare assent to stated leans: checkpoints, cheap to reopen). The three: the leak is
  mended before the region library is begun; a zero-filled segment of fixed size declared in
  the executable is acceptable as the first source of raw memory (the platform's, not a
  scheme's: it hands over an address and a size); a second, different way of allotting
  memory is built against the same compile system between the region library's first
  program and the tree, as the evidence that the line holds.
  - Chosen: WHAT A START HANDS OVER IS A PART OF A PROJECT'S KIT (`claim_build.shard` `CbKit`,
    its last field; `file_walk.shard` `FwStart`: the lemmas, and the names of the
    representations they give, which the step solves first). The pieces for the libraries
    here stand beside them (`start_kit.shard`: `start_words`, `start_bufs`, joined by
    `start_with`; `start_none`), and each of the seventeen build programs names its own.
    Rejected: the lists copied into each build program — thirty names in fourteen files, and
    a producer's to get wrong; a registry the step reads — the step would again know where
    libraries are.
  - THE LINE IS A TEST (`compile/test/compile_file_test.sh`, by reading the files): the compile
    system's own files import nothing but each other, the machine's model and the toolchain,
    and the steps of a build name no constant of `v3/compile` but a tie's rules, the
    numbers' lemmas and the file's theorem, and no representation by its bare name. A file
    joins the list by an edit of the test. Tried on a planted name and a planted import:
    both refused.
  - Held: a program on a buffer whose kit leaves the buffer's piece out has its file's
    theorem LEFT OPEN at a premise of the entry's tie (`nums`, tried once by hand; not a
    standing test — a build of five minutes for it was not thought worth a place in CI).
  - NOT SHOWN, and where a second library would press: a tie's answer is a term, so an
    address is a function of what is known; a failure after part of the output is in no
    tie's outcome (out of memory decided once at the entry needs none); what a view states
    of the representation of a value that crosses a seam (`COMPILE.md` §8).
- A REGION WITH A MARK: THE FIRST LIBRARY IN WHICH CODE ALLOTS, AND WHAT THE WALK NEEDED FOR
  IT (2026-12-05; the owner: "Let's continue with stage 1"; `v3/compile/lib/region.shard`,
  `v3/compile/examples/rev/rev_src.shard`; `v3/compile/README.md`, "A region with a mark"). Built of the
  proposal's first stage: the region, its mark in its first word, a chain of two-word cells
  as the first value of linked parts, room as a hypothesis shown once from a count, the
  address of what is built a function of the mark and the list. Chosen:
  - THE KILL-TEST FIRST, the library's lemmas assumed (`axiom` under `trusts`; `sorry` is
    refused where cited): the function that follows a chain was tied by the walk as it
    stood; the one that builds — three stores, then a call of itself — did not finish in
    ten minutes and 14 GB. Two causes, measured, neither a region's:
    (1) a rule's premise that asks what an expression of locals is was answered by `rfl`
    with a LOOKUP in the whole environment, so a store's memory held the environment twice
    and a term doubled at each statement; (2) a kit lemma whose conclusion names a memory as
    stores, tried on a goal with other stores, was refused only after the view's `apply`
    unfolded both memories (`perf`: 76 % of the time under `goal_step` → `unify_fallback` →
    K's `whnf`). Changed in `walk.shard`, for any program: a statement's words are READ OFF
    THE ENVIRONMENT's term before `rfl` checks; and STORES ARE MATCHED AS WRITTEN before a
    lemma is tried. One store 68 s → 10 s; three stores, not finishing → 10 s; the fifteen
    older claims fill as before and their files are the same bytes.
    Rejected: the library bent round the walk — a lemma a store and a keep a
    representation, so that no conclusion names two stores: three times the lemmas, and the
    cost would have met the next library the same; a pre-match of whole conclusions as
    written, every constant rigid — it would refuse a lemma where the goal's term computes
    to the conclusion's, and only stores were measured to cost; the change made in the
    view's `apply` — the toolchain's, not this arc's to edit: the cost and its case are in
    `OPEN.md` §1 (a lemma refused only after both sides are unfolded); its session was not
    live to be told.
  - `tie_at.shard` `unchanged_gives`: a callee that changes nothing, tail called after a
    change. No rule had it.
  - THE LIBRARY: 25 lemmas, accepted at the first checked load after the two inductions
    (`chain_at_keep`, `chain_at_widen`) were; a cell's allocation is ONE lemma on the three
    stores as the code makes them (`chain_push`), with the frame and the condition's step
    stated the same way — the walk's carrying of each hypothesis over each store fails
    there, fast, and the tail's premises close at depth 3.
  - `rev` BY HAND, seven functions, proven to its file at the first turn of the check. The
    store that makes the buffer a region stands in a function of its own, before the one
    that builds and follows: one function with a store and then a call that changes the
    memory would want a condition carried over two changes, which the walk does not do.
  - Its meaning first said both ways — sixteen arguments or more, nothing written —, the
    file's theorem then taking one status of a program whatever its arguments. That is
    mended and `rev`'s source says nothing of memory: the entry below, "A PROGRAM'S STATUS
    MAY DIFFER WITH WHAT IT IS HANDED".
  Not shown: a producer's program on a region (no section of the brief yet); a second type
  of value — the chain's lemmas are by hand and its own; raw memory other than the file's
  data words (the zero-filled segment the owner agreed to as the first source is not
  built); a region given back; a second way of allotting.
- A PROGRAM'S STATUS MAY DIFFER WITH WHAT IT IS HANDED; A FILE THAT REFUSES SOME INPUTS SAYS
  SO IN ITS THEOREM (2026-12-05; the proposal's item 5, in the stage the owner released;
  `v3/compile/x86/file.shard`, `v3/compile/file_walk.shard`, `v3/compile/short.shard`,
  `v3/compile/examples/rev/rev_*.shard`). `file_ends_as` always said a file ends as its meaning says,
  status and World; the theorem a build applies for it (`file_ends_intro`) asked that the
  meaning give ONE status whatever its arguments (premise `hs`) and the entry's tie to that
  word. So a program that ends with 0 or with 75 had no file's theorem. Chosen:
  - THE PREMISE IS GONE, for any program: the entry's tie is asked to the status and the
    World the meaning gives of the start's arguments and World. A tie that says a closed
    word — every program before — is fitted by one lemma (`fn_gives_word`): the file's step
    applies the tie with its word unknown, then shows that word to be the meaning's status,
    by computation or by the status fact a build makes, as `hs` was shown. A change to the
    compile system's own files, stated of no way to allot memory (ruling 37). With it the
    build's facts (`stop_walk.shard`) pass over a function whose status is not one closed
    word — they noted it as a function with no fact, and a note is a failure of a program's
    test; nothing is wanted of it now.
    Rejected: the status a function of the arguments, an unknown the tie settles — the
    unknown is made outside the scope of the arguments, so settling it wants a unifier of
    patterns, and a status may depend on the World too (a program that reads); a second
    theorem beside the first — two ways through the file's step for one statement.
  - THE WRAPPER (`short.shard` `or_short NEED LIMIT STATUS MEANING`): the meaning where what
    the arguments need is under the limit, else the status and the World as it was. The need
    is a NUMBER the lowering states of the arguments (`rev_ir.shard` `rev_need`: a cell of
    each argument after the name), so the wrapper's test is a comparison of numbers — the
    form of a meaning's test the walk settles from the code's (`walk.shard`, "a meaning's
    test, settled") — and nothing in the walk changed. The source says nothing of memory;
    the theorem says exactly which inputs are refused. `rev` was proven so at the first turn
    of the check; sixteen arguments give 75 on the processor.
    Rejected: `fits` a proposition with its decision as a parameter — every use carries an
    instance, and the walk's settling reads comparisons; a Boolean — the walk would want a
    lemma from a comparison's answer to each such function; the need in bytes of the region
    (`1 + 2 k` words against 31) — the arithmetic from the count the code tests to that form
    is one more step of the settling for no gain to a reader: the limit is in the units of
    the input, and the room's own arithmetic is `chain_room_fits`'s, shown where the cells
    are built.
  Not shown: a wrapper for a program of no argument; a need that is not a count the code
  already has (a sum of lengths); a status reserved by a convention across programs — 75 is
  `rev`'s own choice, 74 the platform's for a failed write.
- TWO PRODUCERS' PROGRAMS ON A REGION, ONE HELD OUT (2026-12-05; the stage's test:
  `v3/compile/examples/back/back_*.shard`, `v3/compile/examples/sift/sift_*.shard`; `PRODUCER.md`, "A value built in a
  region"). Each a session of a small model handed a meaning, the brief and the check, with
  "room for at least N arguments" and the region's size left to it. Chosen by me and not put
  to the owner: the two programs — `back`, `rev`'s chain with `wrap`'s brackets, and `sift`,
  `rev`'s chain with `skip`'s test of a byte in what the follower calls, which no example
  and no producer's program does; `rev` itself is the brief's example by hand, where the
  proposal had a producer write it.
  - `back`: one session, 147,764 tokens, 33 tool calls, six minutes, ONE run of the check,
    which passed (11 questions, K accepted 16, a file of 1536 bytes); a region of 21 words
    and the limit 11, from the brief's bound.
  - `sift`: one session, 132,732 tokens, 24 tool calls, eight minutes; the first run of the
    check passed (13 questions, K accepted 18, 1938 bytes; a second run only after the
    formatter); a region of 39 words and the limit 20; the kit is `rev`'s with the one lemma
    a test of a byte asks for.
  No lemma was added, nothing of the walk or the library changed, and no proof is in either
  claim. Verified by reading the files, running the check again and running each file: the
  last count the region has room for is turned over, the next gives 75.
  What the sessions said of the brief: it does not say the files are kept in the tree's
  format (added to its rules); where the data words' addresses stand among an entry's
  parameters is the producer's choice and it does not say so (left: any order is proven).
  NOT SHOWN: a value that is not `region.shard`'s chain of strings — both programs build
  the same value with the same builder, copied from `rev`, and differ in what follows the
  chain; a builder a producer wrote (one that leaves strings out wants a lemma the library
  lacks, room for fewer cells than strings); a region larger than words the start-up pushes.
- A POOL OF BLOCKS WITH A FREE LIST: THE SECOND WAY TO ALLOT, AND WHAT IT SHOWED OF THE LINE
  (2026-12-05; the owner, on being put where a region's memory comes from as options: "We
  can defer the decision for now -- continue with the second allocation scheme.";
  `v3/compile/lib/blocks.shard`, `blocks_reg.shard`, `v3/compile/examples/thrice/thrice_*.shard`;
  `v3/compile/README.md`, "A pool of blocks with a free list"). The evidence ruling 37's line
  wanted: a second, different library against the same compile system, and one program on
  both.
  Chosen by me and not put to the owner:
  - A POOL — blocks of one size, a free list threaded through the free ones, allocate the
    first free block or a fresh one, free by pushing — because it is the smallest scheme
    that gives memory back ONE OBJECT AT A TIME and uses it again, which a region cannot,
    and a heap of several sizes is pools.
    Rejected: "boxes", a uniform layout with a header — a question of how a value stands,
    not of allotting (`LAW.md` §6 ruling 36 keeps it off the path as the one layout); a heap
    with split and merge — the pool's proof and arithmetic on sizes, no new question for the
    compile system; a free list threaded at the start — a loop tied by a count with the free
    list in the tie's CONDITION, where the walk settles no test (a change to the walk), or
    links known at build, which addresses are not.
  - IT STANDS ON THE REGION LIBRARY (ruling 24: a heap is a library over a region): fresh
    blocks come at the region's mark, the head word under the mark's word, so that what the
    region built and the pool's blocks are apart by range.
  - THE STATE IS PIECES THAT LIE APART (since 2026-12-19; the entry "Writes in place"
    below): the head's word, the mark's, the free blocks — a COUNT of them, no address —,
    the memory above the mark, and a chain of cells beside it; an address a function makes
    is SOME word, its tie's answer a relation.
    TURNED DOWN AFTER IT WAS BUILT AND PROVEN: the state as ONE PREDICATE of the whole
    memory (`pool_st`), with the free blocks and a chain's cells as LISTS OF ADDRESSES no
    code holds and every address the code computes a FUNCTION of that state (`palloc_adr`,
    `pbuilt`, `pfreed`). It showed what it was built to show — the tie's form held with a
    word and a condition that are terms, and the leak the proposal listed third, a free
    list wanting "some address that holds the value", did not open; nothing of the compile
    system changed for it —, and it did not scale: that two blocks lie apart was shown pair
    by pair, every store's effect on every part of the state was a lemma of its own (77
    theorems for the pool and one chain), a second chain in the state was not sayable, and
    a tie named every cell's address. The pool, its room and its chain are 39 theorems on
    the pieces (`blocks.shard` 31, `blocks_reg.shard` 8), over 57 that serve any layout;
    `thrice`'s code and file did not change; its build's run is 86 s where it was 213, and holds
    6.3 GB where it held 5.8.
    Rejected in the first form and still: room as a count less the free blocks — a
    difference of naturals in every lemma; it is said with both sides added to.
  - `alloc` A FUNCTION OF ITS OWN, because its test is a test of a list (the free blocks),
    and the walk splits a tie on one list: its callers go by its tie.
  - `thrice` BY HAND, on both libraries in one buffer: a chain of the region's, then the
    pool made above it, a chain of the pool's built, followed and freed, and again from the
    freed blocks. Proven to its file at the first run of the check. One lemma of its
    MEANING by hand (`thrice_len.shard`): the room of the second build wants the length of
    a list turned over, which no build's facts state.
  WHAT CHANGED OF THE COMPILE SYSTEM: nothing for the first form; for the form it has, the
  walk's reading of a fact made of pieces, which names no library (the entry "Writes in
  place"). `region.shard` gained one lemma (`chained_reg`: the mark a builder leaves).
  NOT SHOWN: a producer's program on the pool (no section of the brief); a pool with more
  than one chain — sayable now, and in no program —, or a chain not of strings; a block of
  another size; a scheme that fails
  after part of its work — a check at each allocation — which would want a tie's outcome to
  carry a failure (the proposal's leak 4, still to be met); two libraries in two ranges —
  both stand in one buffer here, and a function that changes two ranges has no condition to
  say so.
- A FUNCTION THAT CALLS ITSELF AND GOES ON: THE DEPTH OF A RUN, AND A STACK NEED THAT GROWS
  WITH IT (2026-12-06; the owner: "Good. Let's continue with recursion in the pass", and of
  three ways to show a program has the stack — a proven bound with one check at the entry, a
  check at every such call, the kernel's guard page — chose the first, the one recommended:
  `LAW.md` §6 ruling 38; `v3/compile/README.md`, "A function that calls itself and goes on").
  Chosen because: no instruction is spent at a call (the bar is no regret against C); the
  theorem says for which inputs the program runs, where a check at each call or a guard page
  leave "or it fails" with the inputs unnamed; it is what ruling 24 (3) says of memory. Not
  chosen: the check at each call (a comparison and a branch a call, and a theorem that names
  its inputs only if the bound is proven anyway); the guard page (an assumption about one
  kernel, nothing on a machine with none).
  Chosen by me inside it, and not put to the owner:
  - THE STACK IS THE PROCESS'S OWN. The file's theorem assumes a stated number of words under
    the stack pointer at the start, as every file's theorem did with a small number; now the
    number has the words a level times the depth in it. Not chosen: a stack of the program's
    own in a segment the executable declares — it waits on where a region's memory comes
    from (ruling 37, deferred). The cost: where a kernel gives less than the theorem assumes
    the process is ended by a signal, outside what the theorem covers (seen: `nest` at its
    depth under a 72 KB limit).
  - A CALL THAT MAY NEST IS MARKED (`CRec`), and a run's depth counts only those. Not chosen:
    counting every call of a function — every tie in the tree would then state a depth, and
    the pass could bound none of them alone; or telling such a call by its callee's index —
    the run of a statement does not know which function it stands in. The cost: whoever
    writes the code marks the calls, and a `CFn` call of a later function is refused.
  - THE DEPTH IS THE LAST WORD OF A TIE (`fn_ties_in … D`), and `fn_ties_at` is the same at
    0: no claim in the tree changed, and the twelve rules keep their names and the order of
    their premises. Not chosen: a depth in every tie.
  - THE NEED IS TWO NUMBERS: a static need and THE WORDS A LEVEL, one a module. A function
    at the depth d is realized with `need + bw * d` words. Not chosen: a need computed anew
    for each depth (the pass run d times in K, and its listing shown the same each time).
    The pass is proven for ANY words a level and ANY table that agrees with its answer;
    which it takes is a choice checked by the pass's own second run, not proven.
  What it cost, measured: the walk's search changed by nothing — the scratch test before any
  edit tied a function that calls itself with the walk as it stood, and what was added are
  rules (`in_fn`, `at_rec*`, `at_call_in*`, `at_tail_in`) and one lemma of lists
  (`len_falls`). A PRODUCER'S PROGRAM, HELD OUT, was proven the same day: `mirror`, a small
  model's from the brief's new section and `nest`'s files, whose function writes before its
  call of itself and after — at its second run of the check, no proof written, no lemma
  added (94,841 tokens, one session). The pass's proof (nine files) was carried by threading the depth, the table
  and the words a level through its statements, the arithmetic changed at the call, the
  tail call and the function's entry; the module's theorem is the old induction inside one
  on the depth. `nest` — four functions, the entry's check, the file's theorem within the
  depth 999 — was proven at the first run of the check.
  NOT SHOWN: a tail call of a later function, or a tail call that may nest; a depth that is
  not shown to fall by linear arithmetic (a tree's height); the words a level of each cycle
  of calls apart; a function that calls itself twice; the check of the entry by
  anything but a count of arguments; a recursion whose depth the input does not bound unless
  the meaning counts it.
- A SPLIT IS ON A LOCAL OF ANY TYPE, ITS CASES READ FROM THE TYPE (`v3/compile/walk.shard`
  `tw_arms`; `stop_walk.shard` `st_shape`). The walk's `(induct X)` and `(cases X)` had the
  two cases of a list written into them, and the build stated no fact of a function that
  matched on anything but a list. A tree of a meaning's own type (`sx.shard`: no item, a
  word and the items after, a sub-list and the items after) wanted an induction with two
  hypotheses. The cases are now read from the recursor of the local's type, which the
  session holds: after its motive a premise for each constructor, whose binders are the
  fields and then a hypothesis for each field of the type itself. Chosen over the hint
  naming the constructors and their fields — a producer would write per theorem what the
  type already says — and over a call of the view that answers a type's constructors (a
  change of the toolchain's interface for what `statement_of` already gives). The names a
  case binds are the walk's (`c`, `r`, `c3`…; `ih`, `ih2`…): a list's are what they were.
  It is a change of the compile system's own, stated for no layout: `tree.shard`, the
  library that says how such a tree stands in memory (blocks of four words), is named by a
  kit and by nothing of the walk. What it bought, measured before the library was written
  (a scratch test, then `test/tie_shapes.sh` `shapes_tree`): a function that walks a tree —
  itself called for a sub-list, a call that may nest, and by a tail call for the items
  after — tied within the depth of the tree's brackets at the first run, the fact of its
  meaning in a stopped process made by the same induction, no proof written. The depth's
  descent (`ht`, a maximum) is three lemmas of the type the kit names; the walk closes the
  comparison with them and did not change for it. `Nat.max` has no realization, so the
  maximum is the library's own `top`.
  NOT SHOWN: a tree built; a nested type (`OPEN.md` §3); the type's lemmas made by a step.
- A COUNTED FUNCTION IS OPENED AT EVERY PLACE THE GOAL APPLIES IT TO THE TIE'S ARGUMENTS
  (2026-12-06). Inside a count's induction the walk rewrote a counted function's one equation
  at the FIRST place the goal applied the function, which is all there was while a counted
  meaning stood in a tie's World alone. A function whose VALUE the tie names twice — its word
  the address of what was built, its condition what was built — was opened in the word and
  left closed in the condition, and no lemma's conclusion fits a condition that names a
  function unopened. Now each counted function of the build's source functions is opened at
  the arguments its first application in the statement has, at every place the statement
  applies it to those; the arguments of all are read before any is opened, since one opened
  shows the calls its body makes of the others, and those stay closed — they are the
  induction's hypothesis' (`walk.shard` `tw_once`). With it the number fact a tail call of
  itself wants where a tie's depth is its count, `(<= (- n 1) n)` (`num.shard` `pred_le`,
  among the walk's own number lemmas). Stated for no layout of memory. Chosen because a
  reader of a text into a tree — two functions of the meaning on one fuel, the tree and the
  text left — was tied with no proof once it stood, and stayed open at each return before.
  Rejected: a condition written so that it names the function once (a pair of the two
  results): the tie's word names the tree too.
- A TREE BUILT AND READ FROM A TEXT (`v3/compile/lib/grow.shard`, `scan.shard`, `text.shard`;
  `examples/tree/`; 2026-12-06). The choices are the agent's but the last, each a library's
  or the example's and none the compile system's (`LAW.md` §6 rulings 37 and 39):
  - THE MARK'S WORD STANDS ABOVE THE BLOCKS, and a block is allotted after its node's parts.
    Chosen because what a builder from a mark changes is then one range, so a tree built by
    a first call of a function stands over the second call's build by one frame lemma.
    Rejected: `region.shard`'s layout, the mark's word below the cells and the whole chain
    restated at each step — two builds whose memories are not known cannot restate it.
  - A SECOND RESULT GOES THROUGH MEMORY: a cursor, a word of the region, and the meaning is
    two functions. Rejected: a meaning that returns a pair — the walk has no normal form for
    a pair taken apart under a count, and a tie has one word.
  - ROOM IS ASKED OF THE INPUT — a block a byte of the text — and what a reader leaves says
    it made no more blocks than it read bytes. Rejected: room asked of the result (the tree
    read): the hypothesis would name the meaning's function, which the walk normalizes in
    the goal only, and the entry would want a lemma written for each reader.
  - THE FUEL IS IN THE CODE, counted down a call. Chosen because the code's recursion is then
    the meaning's own and no tie asks that the fuel suffices. A shortcut: C would not carry
    it. Rejected for now: a reader with no fuel, tied by a lemma for each reader that what a
    call leaves unread is shorter than what it was given.
  - A WORD IS ONE BYTE, and the region is 66 words, room for a text under sixteen bytes: the
    least that shows the shape.
  - THE ENTRY IS FIVE FUNCTIONS, so that each tie asks of the walk one lemma from what it
    holds; the two ties between the entry's and the region's state the value in the form the
    entry's has once its arguments are taken apart, since a wrapped form names an argument
    (the program's name) that the opened form has dropped and nothing can find again.
  - THE MARK'S REPRESENTATION SAYS THE MARK IS ABOVE 0, where the scratch form said the
    region's base is: an entry has no fact about where the start's buffer stands, and the
    blocks begin at the buffer's second word.
  - THE MEANING TESTS BYTES AND DOES NOT MATCH ON THE TEXT: the owner's, with its condition
    (ruling 39). Rejected for now: a second split inside a count in the walk.
  Measured: the nine ties and the file's theorem filled at the build's fourth run — the
  three before it wanted a lemma for the two stores that make the region and the two ties
  restated —, with no change of the compile system in this step; 68 lemmas by hand, all the
  type's or the library's. A copy of a tree, the builder with no reader, was tied the same
  way outside the tree and is not kept.
- A PRODUCER'S PROGRAM ON A TREE, HELD OUT (2026-12-06; the stage's test:
  `v3/compile/examples/mend/mend_*.shard`; `PRODUCER.md`, "A tree read from a text and built
  in a region"). One session of a small model (Claude Haiku) handed the meaning, the brief
  and the check, with the bound — a text of twelve bytes or more is refused — and "the
  smallest region"; how many functions, which data words and every number were left to it.
  Chosen by me and not put to the owner: the meaning, `mend`, a text written back on one
  line with what parts two items dropped and each list closed. It differs from `tree` where
  a copy would hide the result: other brackets; TWO bytes passed over, so one more test in
  the reader; a walker that writes before and after its call that nests and takes no depth;
  a write after the walk, so the function that reads and walks is two calls, a write and a
  return where `tree`'s is a call and a tail call; three data words; another bound.
  - The session: 185,201 tokens, 39 tool calls, 27 minutes, most of them four runs of the
    check at six to seven minutes each. THE THIRD RUN PASSED (12 questions, K accepted 17, a
    file of 2,721 bytes); the fourth, after the formatter, the same. Eight functions; a
    region of 47 words, the mark's word 360 bytes in, from the brief's bound.
  - The two runs that did not pass: a name of the meaning, `wr`, that a `use` line of the
    claim also brings (the reader's error named both; it wrote the name with its module);
    and a list of 40 data words where 50 were meant, which left the file's theorem open at
    the entry's argument block. Neither was a fault of a tie. Both are in the brief now.
  - NO LEMMA ADDED, NO CHANGE OF THE COMPILE SYSTEM OR A LIBRARY. The kit is `tree`'s with
    the names changed.
  - Verified by the agent that ran the test: no proof text in the three files; the check run
    again (the same line; 384 seconds, 40 GB); the file run by the processor on words and
    lists, lists left open, a `]` that closes nothing, eleven lists one inside another,
    twelve bytes (75), a full device (74).
  - WHAT IT DOES NOT SHOW: the reader's code and the five functions from the entry are
    `tree`'s with bytes, indexes and numbers changed, as the brief tells a producer to write
    them. A reader of another shape — a word of several bytes, a second kind of node — or a
    tree of another type wants lemmas by hand first, which no producer was asked for.
- THE MODEL'S RUN OF A FILE'S CASES IS THE RUNNER BUILT AS A PROGRAM (2026-12-09;
  `v3/compile/test/claim_build.sh` section (4), `cases.sh`; found from the main session's
  reading of CI's `native` job, the mend chosen in building and not put to the owner).
  `claim_build.sh` builds `v3/models/x86/run_main.shard` natively for each program it checks
  (`v3/build.sh … --native`: 8 seconds, a load of the model's thirteen modules and a compile;
  it links no view of the toolchain) and runs the file's cases with that. Measured on the dev
  box: `thrice`'s fourteen cases 4 seconds for about 980 under the loader's `--run` of the
  runner, `mend`'s fifteen 1 second for about 1,250, `sift`'s 2 for about 930, every line as
  expected; `claim_build.sh thrice` whole 587 seconds for 1,954. On the runner that one
  process was 3,170 seconds, longer than the program's build and run together, and
  `thrice` was the `native` job's last step to end.
  Chosen because the loader's `--run` evaluates the runner — the model interpreted by an
  interpreter — and nothing in what the test holds asks for that: each case's line is held
  to the theorem's right side evaluated and to what was expected, and the four-argument
  run to the processor's. The kernel's own tests of the model (`x86_test.sh` and its
  kin) still run it under the loader on both engines.
  Rejected: the cases split over several starts of the loader (the main session's
  suggestion: a start is 20 seconds and 1.3 GB, the runs stay interpreted — `thrice` 265
  seconds with a start for each case and all fourteen at once); the theorem's side and the
  model's run side by side (the first is 6 seconds).
  Beside it, on the bootstrap suite, where no built runner is to be had:
  `compile_argsum_file_test.sh` starts the runner once for its seven lists (`cases`) where
  it started it seven times (`args`), and `compile_calls_cases_test.sh` once for its three
  modules' files where it started it three times.
- A LOW FORM IS A MODULE'S OWN; WHAT CROSSES A SEAM IS STATED AGAINST THE MEANING (2026-12-10;
  the owner's ruling, `LAW.md` §6, 41, with their words; `COMPILE.md` §5). It makes the form
  of (1) in the entry of the library behind a view, below, the form of a seam, and replaces
  the sentence of ruling 22 — a caller's proof is given the value of the callee's low form.
  Chosen because a view hides a low form's body: a caller had its name and two laws, and
  could do no more with them than chain them into the one fact now published. Of the two
  things a low form did at a seam, standing for the callee as a function is done for
  compiled code by the outcome of its run ((2) below), once for every library; and being
  what a caller's own low form calls matters only to a caller that keeps one. And because of
  what the other way costs: a low form of an exported function is written by hand, no tool
  deriving one, and wants one of each function it calls — for the formatter's two libraries
  about ninety functions, where a build makes the proofs of a meaning and its code with
  nothing written.
  What it costs, said to the owner before the ruling: how a value that crosses stands in
  memory is part of the interface, so a library that changes the layout changes its view;
  two implementations of one function share nothing unless the module keeps a low form
  inside, which it may; and what a function leaves of memory has to be said in the fact its
  view states — for a callee that writes, not yet built.
  Rejected: a low form published for each exported function (the form of `dot`, `sqdiff`,
  `gap`, `addto`, `both`, `total`: its signature and two laws) — for the reasons above; and
  a low form published where a module has one and not otherwise — two forms of a seam, and
  a caller's proof that differs by what it calls.
  Not tested in the form, and said so: hand-written machine code as a library's function
  (`write_all`'s answer is written by hand over words and memory, `put.shard` `put_ext`);
  a hand-proven caller that keeps a low form and calls a library. Not ruled: (2) and (4) of
  the entry below. The six modules of the earlier form are retired since (`LAW.md` §6, 51;
  "THE SIX MODULES OF THE EARLIER FORM ARE RETIRED", below).
- AN EXECUTABLE IS WRITTEN ONLY OF A THEOREM K HOLDS ON NO PARAMETER (2026-12-10;
  `v3/compile/claim_build.shard` `cb_held`, `lib_build.shard` `link_build`,
  `test/seam_link.sh`). As first built (the entry below, (3)), a program's build wrote its
  file on any accept; `tell`'s file theorem is accepted on the library's law, a parameter;
  so a program built against a library whose code is wrong was accepted, exit 0, and its
  file — wrong on the processor — written. The builder found it by a fault run and reported
  it as a choice: a gate must hold the library's build beside the program's. The owner:
  "The fact that 2 happened tells me we have a disconnect. How did we build a full binary
  where it's end-to-end check passed while a subcomponent of it did not have closing proofs?
  Why is it not a full end-to-end check?" — and, to the change put to them, that an
  executable is written only by a run in which K holds the file's theorem with no assumption
  left: "Yes, go ahead and make that change".
  Now: a build asked for a file of a theorem that rests on a parameter writes none, says
  which law, and exits 1; the session that holds a program and its library (`link_build`)
  writes the file, after the link's record of the theorem on no parameter, where no law is
  left pending and the session holds no failure. `tell`'s executable is written by
  `tell_link.shard`.
  Chosen because a theorem on a parameter is true whatever the library's code is, and
  neither an exit code nor a file on a disk says which kind of accept it came from: the
  build's word was more than K held.
  Kept: the program's build alone, as the caller's half — a caller is proven from the view
  with the library's proofs unopened, which is what the seam's test measured.
  Rejected: the write left with the program's build and a gate that runs the library's build
  beside it (what was built first — the fact was in two runs' outputs and in no tool); the
  program's build proving the library's law itself (a dependent would make every library's
  proofs in its own session, which a view is there to spare — and the link's session does
  exactly that, once, where a file is wanted).
  Cost, and what is not designed: the link's session makes the library's proof again (65 s
  and 5.9 GB, for the program's own 48 s and 4.7 GB). The toolchain's link takes no kept
  check of a library in its place (`session_linked`: `link_kept`) — it puts the law's PROOF
  where the parameter stood, and a kept check holds none — so what spares a large library's
  proofs in each dependent's link is open.
- A LIBRARY BEHIND A VIEW, BUILT ON ITS OWN AND LINKED BY A BUILD: THE FACT AT THE SEAM IS A TIE
  WITH THE CODE TAKEN OUT (2026-12-10; `v3/compile/ext_at.shard`, `x86/file2.shard`,
  `lib_build.shard`, `examples/tell/`). The owner, on aiming at shardfmt compiled or at how
  libraries must interact first, and then on the order put to them — the seam's test, then
  shardfmt's root, a representation from a type's declaration, its libraries —: "Agreed,
  let's proceed." (an assent to the order; what follows was the builder's. Since ruled by
  the owner: (1)'s form, a seam with no low form — the first entry above; and of (3), where
  a file is written — the second. (2) and (4) are still the builder's.)
  The test is test A of `docs/LIBRARIES.md` §8, a proposal that is not ratified.
  Chosen:
  (1) WHAT A CALLER IS GIVEN of a function outside its module is `ext_ties_at`: the outside
  function answers an outcome that is the value's — a function's tie (`fn_ties_at`) with the
  program and the code taken out. A library states it once, as a definition of its view over
  its meaning and a representation (`count_at`: where a string stands, the count the meaning
  gives), and a caller's tie takes it as a hypothesis. Chosen because a walk closes a call by
  it as it closes a call inside a module — one rule, the callee's fact a premise — with no
  proof written and no change to the walk (measured: three ties at the first run), and
  because the platform's `write_all` is already of that form (`put_tied`). IT HAS NO LOW
  FORM BETWEEN, which ruling 22's sentence asked for and ruling 34's leave did not reach —
  the owner has since ruled it the form (the first entry above). Rejected: a low form for
  each exported function (`lib/two.shard`'s way: one statement a signature, and the first
  fact by hand — what these builds exist to avoid).
  (2) THE ANSWER OF A COMPILED FUNCTION CALLED FROM OUTSIDE is its run's outcome where it has
  one (`run_ext`), by `Classical.choose`, as `lo.shard`'s `ans_on` is by a decision nothing
  computes; a run has one outcome (`wends_one`), so a function's tie is that answer's
  (`ext_of_tie`) and code that realizes the run realizes it (`ext_realizes`). Rejected: an
  answer defined from the library's contract — the pass's theorem is of the run, and a
  second statement would want a proof for each library.
  (3) THE LAW IS THE TIE, AND ITS PROOF IS THE LIBRARY'S BUILD'S: `(fulfills count_tied (auto
  walk …))`, answered in the fork that checks the directory (`check_open`). A dependent's
  theorem rests on it as a parameter, and K accepts it whatever the library's code is; the
  library's own build, or the link in the logic in one session (`link_build`), is what
  finds a wrong library — and the file is written by the link's session alone (the entry
  above, the owner's). Rejected: the dependent's build
  proving the library's ties again (what every example did: the length loop stands in
  eighteen); a hypothesis in the file's theorem in place of a parameter (it would pass up
  through every dependent's statement).
  (4) THE LINKED FILE IS FOR ONE LIBRARY (`x86/file2.shard`: `write_all`, the library, the
  program), its theorem the module's theorem used twice. Not built: the link over a list of
  modules that `docs/LIBRARIES.md` §4.3 proposes — left for a program that has two (the
  formatter's root). The forms of a file's theorem a build knows became a table a kit
  extends (`file_walk.shard` `FwForm`), so a second form is a library's piece and no change
  to the build.
  Measured (dev box, single runs): the library's build 10 s, 1.4 GB; the program's 47 s,
  4.7 GB (`say`'s, one module: 46.5 s, 4.8 GB); the link's session 61.5 s, 5.2 GB; the file
  819 bytes, `say`'s byte for byte. By hand, once for any library: `ext_at.shard` 257 lines,
  `x86/file2.shard` 467 (200 of them the theorem's proof), `lib_build.shard` 139.
- THE PRODUCER'S CHECK LOADS THE BUILD PROGRAM CHECKED (2026-12-09; `v3/compile/claim_check.sh`).
  The owner: "Go ahead and make claim_check.sh checked". The check builds a program's build
  program as the gate does (`v3/build.sh … --native`, a checked load against the view) and
  no longer `--unchecked`. Measured on the dev box, on the toolchain's kept checks: the
  build 32 seconds and 3.4 GB, for 22 seconds and 2.6 GB read as programs alone; a turn of
  the check 76 seconds for `greet` and 391 for `mend`.
  Chosen because the reading of programs alone was there for its time — three minutes
  checked, before a directory's check was kept — and what it cost stays: it builds what a
  checked load refuses. A kit with a text where a list of lemma names stands was built and
  its run ended `rt trap: inexhaustive match in kernel.sym.chars_of_sym`; checked, the
  build is refused in 24 seconds with `type_mismatch: expected (List Symbol), found (List
  Int)`. And a change to a file every build program is made of (`walk.shard`) passed this
  check and failed each of the gate's twenty-one builds, an hour later (2026-12-06). The
  rule that an ordinary root is never built `--unchecked` (below, of a build's reading)
  now has no exception in this tree, and `v3/build.sh` has no flag for one.
  Rejected: both readings kept, the fast one for the loop and the checked one before a
  gate — ten seconds a turn saved, and a second answer to "does it build".
- The runtime's collector keeps a collection's marks: a cell that outlived one collection is
  not read by the next, which marks from the roots through the cells made since and stops at
  a marked one; a full collection, which forgets the marks and reads every reachable cell,
  runs when the marked bytes have doubled since the last full one, and is the one that frees
  what died among the marked. A collection is due by the bytes allocated since the last —
  twice the marked bytes, 64 MiB at the least — and runs at the first request no free list
  serves, so what a sweep freed is used before the heap grows (`rt.h`). Not the collector
  before it, which collected by the heap's growth and marked everything each time: its heap
  grew by one spacing at every collection, whatever stood on the free lists, and a binary
  held ten times its live data. Not that collector with the trigger alone changed, which was
  what the agent first proposed and the owner first agreed to: it holds the memory and pays
  15% to 64% more time, every collection marking the long-lived data again (Measured). The
  owner, to the three — leave it, the trigger alone, this one —: "Let's proceed with the
  collector that keeps survivors marked". It rests on one rule of whoever fills a cell, the
  generated C and the runtime's own builders: every field is stored before the next
  allocation and none a second time — a marked cell then names marked cells only. The
  generated C broke it in one form, a numeral outside 63 bits written straight into a
  constructor (the numeral's cell was made after the constructor's, between the stores);
  such an operand is now bound before the cell is made (`cgen.shard` `cg_ctor`, `cg_binds`;
  `v3/pins/emit/big_field`, which the form before fails on this collector). Chosen inside it
  and not put to the owner one by one: the marks as a second bitmap beside the cell starts';
  a tag of its own for a cell on a free list, so that a stale word marks nothing; the two
  constants; no upper bound on the spacing, where the collector before stopped at 2 GiB. Known
  and left: a sweep walks every cell of the heap at every collection and is most of a
  collection's time (`OPEN.md` §3). And the room it leaves: a collection is due after an
  allocation of twice the marked bytes, so the heap reaches three to six times the live data
  — the run of the compile step's largest build program holds 35 GB for 8 GB live. The
  owner, to the two — leave it; a collection due sooner, for less memory and more time, the
  time not measured —: "Leave the collector as is" (2026-12-06; the agent's lean, no reason
  given: a checkpoint). So the compile step's build programs go three side by side on the
  development machine (`OPEN.md` §1, §3).
- A run that fills the runtime's region to its last byte goes on (2026-12-11). It did not:
  a full collection forgot the marks by clearing one byte more than the bits of the cells in
  use take, and with the region filled to its end that byte lies past the mark bitmap — it
  is the first of the start bitmap, which the next mapping holds, and carries the bits of the
  region's first eight slots: the five cells the runtime keeps (true, false, nil, none, the
  unit World). Those were then no cells to the collector, were swept and handed out again,
  and the program ended at the first `match` on an empty list (`rt trap: inexhaustive match
  in kernel.util.byte_ints`), or would have computed on with a false that is true. Found on
  `mend`'s build program, whose run with the link (the landing above) holds 12 GB live at a
  heap of 61 to 64 GB: read under a debugger at the trap — the region at its end, the start
  bitmap's first byte zero, the five cells under the free tag. Whether a run reaches the
  last byte turns on where its collections fall, and a path among its arguments one
  character longer moves every one of them, so the same binary on the same sources passed
  from one directory and failed, each time, from another. The owner, to the three —
  the fault to the session that has the toolchain; found and fixed in the compile session;
  the test's directory named otherwise —: "Go ahead and look for the runtime fault and fix
  it here." Now exactly the marks' bytes are cleared (`rt.h` `rt_gc`), and
  `kernel/test/rt_heap_end_test.sh` holds the region's end on the runtime compiled over a
  region of 1 MiB (`RT_HEAP_CAP`, a macro for that): five of its checks fail on the runtime
  before. Chosen by the agent beside it: `rt_alloc` is marked never to be inlined — the
  collector's roots are the stack and the registers as that call's entry saved them, which
  an inlined copy inside a function of `main.c` holding a value would not be; the compiled
  runtime is the same instructions with and without the mark today. Known and left, the
  room being the owner's to change ("Leave the collector as is"): a run at the region's end
  lives by full collections — `mend`'s took the time it took before — and ends as `heap
  exhausted` once one size of cell has none freed, whatever stands free in other sizes. The
  compile step's three largest build programs ended there or near it that day — `tree`'s
  heap 32 bytes short of the last byte, the fault one small cell away, `mend`'s at the last
  byte or at 61 GB as its collections fell, `thrice`'s at 62 GB —; their heaps reach 48 to
  55 GB since their buffers are rooms ("A room is left by a file's start, not pushed",
  below; `OPEN.md` §1, §3).
- A body's constants are lifted to functions of no parameters, and a binary computes a function
  of no parameters once (2026-12-12). An application with no variable in it — a literal's
  cells, `(sym "Nat")`, a name built from literals — was built again at every use: in a
  checked load and in the run of a build program a third to two fifths of all cells allocated
  were such literals' bytes (Measured), K asking "is this constant `Nat.add`?" by building the
  name. Now the lowering lifts the largest such application in a body to a function of no
  parameters (`lower.shard`, pass K); the generator gives a function of no parameters that
  reaches no extern a slot — the body runs at the first call, and every later call answers the
  slot (`cgen.shard` `cg_reach`, `cg_once`) —; and the slots are roots of the collector
  (`rt.h` `rt_once_bind`). The owner, to four options put after a survey of where evaluation
  time goes — this; a cheaper memory system; pairs and K's state without cells; text packed in
  the Rust evaluator —: "Let's go ahead with building 1" (bare assent: a checkpoint). Not in
  `ev` and not in the Rust bootstrap: `ev` defines a run and has no slot — a call of a function
  of no parameters evaluates its body, so the restricted form runs under it as before —, and
  the bootstrap's time is its own dispatch (the same idea there measured 5% on the loader's
  emit). Not decided in the generator from the bindings of a body, which is what the measured
  prototype did, a slot for every closed binding: which term is a constant is a judgment on
  the program, and the generator only transcribes; lifted in the lowering, the judgment is in
  a `Prog` that `ev` runs (`lower_test.sh`), and the generator's rule is one sentence about a
  function. Not a slot for a function that reaches an extern: its calls are the program's
  effects (`v3/pins/emit/once`). Not one function for equal constants at several places —
  every `(sym "Nat")` has its own function and slot —: sharing them needs a table of terms by
  structure in the lowering, and the measured gain is there without it. Not a table the
  runtime fills as slots are first used: a slot a function at the function's place, as the
  call counters are laid, needs no call and has no bound of its own. What it changes for a
  program: the value of a function of no parameters is held to the end of the run, where it
  was dropped after each use; and of `rt.h`'s rule that the generated text keeps no value
  outside its functions the slots are the one exception. The loader's functions went from
  13,845 to 19,960, its C text from 27.7 to 29.5 MB, its binary from 8.1 to 10.7 MB; the C
  compile takes what it took.
- What the kernel is taken to promise of `open` and `read`, and where a file is read to
  (2026-12-10; chosen for a test outside the tree, `LAW.md` §6 ruling 42, and in the tree
  since the landing below: `v3/os/world`). Of the calls: the form of `write` (ruling 28). In a process that runs, `open`,
  to read, returns a descriptor — a number below 2^31; there is then a file at the path,
  what it holds is bytes, and the descriptor has all of it to give —, or fails with an
  error's number, or ends the process; `read`, of an open descriptor, gives a count of the
  bytes it has yet to give, from the first — at most as many as were asked for and as are
  left, at least one where one was asked for and one is left, so none only at the end of the
  file —, and the descriptor then has the rest, or fails, or ends the process. A World shows
  what the file at a path holds and what an open descriptor has yet to give, so a theorem
  can say of a program's output that it is the file's content. Not a World that shows
  nothing of files, the bytes read being an input of a run as the kernel's answers are: a
  theorem could then say "what it read" and not "the file". Of the room: a stretch of the
  words a file's start pushes (`v3/compile/x86/startup.shard`), and a program that refuses a
  file that leaves no byte of the room free; memory from the kernel at run time later. The
  owner, to the two as the agent's leans: "Agreed with the leans -- proceed." (no reason
  given: a checkpoint). Chosen inside it and not put to the owner one by one: the kernel
  may end the process at any call that takes an answer, `open` and `read` as `write`; the
  descriptor's number is the answer's, any below 2^31 — the model predicts none —; a call
  the model has no rule for is stuck, not failed: a `read` of a descriptor no `open` of the
  run returned, an `open` with other flags than to read, a path with no 0 among its first
  4096 bytes or not mapped; a file is taken as it is when the process starts and nothing in
  the model changes one — that nothing else writes a file while it is read is part of what
  is promised —; a run's input from outside is a kernel, its answers and its files, where
  it was a list of answers; no `close`. And two promises that hold whatever else is so,
  found wanting when a program had to write what it had read back from memory: what a
  `read` gives is bytes, each below 256, and never more of them than were asked for. In the
  model both hold by construction — what a file holds and what a read gives are taken as
  bytes. Known and left: the room is 64 words in the test, each pushed by eleven bytes of
  start-up code, and the build of that file's theorem holds 20 GB; a start that reserves
  room without pushing it is a proof of the start-up's own, not written (`OPEN.md` §2).
- The form of a linked file: a list of modules, each naming what it imports (2026-12-10;
  built for a test outside the tree, and in the tree since the landing below:
  `v3/compile/lnk.shard`, `v3/compile/x86/file.shard`). A library is one compiled
  module, and the functions of it a dependent can call are those its claim or its view says
  something of; a module names each outside function it calls as a pair — the position in
  the file of the part that has it, and the function's index there —; a file is the system
  call's code, then each library's module after what it calls, then the program's; and the
  file's theorem is proven once, by induction on what stands before a module: every function
  of every part realizes its answer, the stub by its own theorem, a module by the module's
  theorem with the parts below it as its outside functions. The owner, of the agent's remark
  that the linked form took one library function: "libraries with more than one externally
  visible function are somewhat important. When do you think we should fix that?" — and, to
  that design with the order "this, then the tree's programs onto the interface, then a
  start that reserves a room": "Agreed, proceed." (no reason given: a checkpoint). Not: every
  library's code joined into one module for the pass — a library's ties would be made again
  for each program, and its calls renumbered —; not an object that names its own libraries
  as values, a tree — a module two others use would be laid out twice unless parts were
  compared. Chosen inside it and not put to the owner one by one: the system call's code is
  position 0 and is imported like any other part, so "a module's outside function 0 is the
  kernel" is said by no file's form (a program that calls no system call imports none); a
  position is a number, written in the one statement that knows the order, a file's; a
  program carries the WHOLE of each module it imports from, as a C program carries an object
  file — the test's `say` holds the read loop it never calls, 268 bytes of its 1288 —; what
  an outside function of a program IS in a file — the system call, or a library's function
  run on that library's own outside functions — is settled by computation on the file as
  written, so a build is handed no lemma of it, only each imported function's own lemma that
  an outside function which answers as its code runs is what a caller is given; the rule of a
  call of a library's function is one for any such function, the function's fact a lemma of
  its library, except where the meaning tells an argument that the words passed do not — the
  bytes of a `write_all` —, which keeps a rule of its own; the platform's two functions are
  one module, and the pieces of a kit that prove its ties are stated once. Known and left: a
  library function whose run opens a call that may nest does not cross a seam — an answer
  there is a run at the depth 0, and the pass is told one stack need for an outside function,
  not one a level —; the libraries of the test are cited by name, not behind views of their
  own, and the program that links takes one view's directory; the session that links makes
  every library's ties again, so its time grows with them (`say`, with the platform's two
  functions where it had one: 116 s and 14 GB for 82 s and 9 GB on the form of one function); nothing leaves out a function or
  a module that nothing calls.
- The landing of the kernel's view: every program of `v3/compile/examples` on it
  (2026-12-10). The owner, to the question whether moving the tree's programs onto the
  kernel's interface and the list form was released: "Good. Let's land this and update the
  tree's programs." What follows was chosen by the agent inside that and not put to the owner
  one by one.
  THE PLATFORM'S MODULE STANDS BEHIND A VIEW OF ITS OWN (`v3/compile/plat/io/`), its two
  loops' ties the view's laws — in the test outside the tree it was a claim cited by name.
  Because a program's claim that imports a file of pending proofs does not load alone, and
  the gate holds that a claim alone loads with its theorems pending and nothing refused;
  behind a view the ties are parameters of a program's theorems, as a library's law is. So a
  session that links checks two directories for every program, the kernel's and the
  module's, and three for `tell`; the program's kit holds nothing of the module's — the
  module's kit is the libraries' kit of the session (`lib_build.shard` `link_build`,
  `kit_join`).
  THE VIEW AND THE PLATFORM'S FUNCTIONS STAND IN `v3/os/`, not `v3/std/`. The view's second
  part names the x86 model's state, so its files import the model; `v3/std` imports nothing
  but itself, and its test holds that (`kernel/test/std_test.sh`). Not: the view split in
  two, a program's part in `std` and the model's part by the model — one implementation
  would have to give both, and a view over another's type is not designed (`OPEN.md` §2).
  THE FILE'S FORM IS ONE: `v3/compile/x86/file.shard` became the list form, under the three
  statements the tree had (`file_ends_as`, `file_ends_deep`, `file_ends_plain`) with two
  arguments more — what stands before the program, and its imports —; the form of one
  module and the form of one library (`x86/file2.shard`) are gone. The program's module is
  taken at the depth its statement names; a library's function is a run at the depth 0.
  ONE BUILD PROGRAM A PROGRAM: `NAME_build`'s `main` builds the claim and, where the views'
  directories are named on its command line, checks them, links and writes the file; with
  none named it checks the ties against the views and writes nothing. Not a second program
  that links (as `tell` keeps, `tell_link`, for its test of the caller's half alone): two
  binaries a program for one session's work.
  GONE WITH THE WORLD RECORD: the hand-written loop of `write_all` on the machine's model and
  the file `hello` proven with it (about 2,200 lines: `models/x86/write.shard`'s loop,
  `hello*.shard`) — `say`'s file holds what `hello`'s test held, and
  `kernel/test/x86_write_test.sh` now holds the calls' rules and every law of the view
  proven of the model —; and the `sample_…` theorem of eleven meanings, which evaluated the
  meaning on a World record by `rfl`: a meaning over an opaque World is evaluated where the
  model is linked, which the tests do for each program's cases (`test/says.shard`, with the
  view's directory a root of the load). For `say` and `show` a theorem from the calls' laws
  says what is written (`say_says.shard`, `show_says.shard`); the other programs have none.
  WHAT IT COSTS, measured: every program's file is 469 bytes larger — the system call's
  code and the module's two compiled loops stand where a hand-written loop of fifty bytes
  did, and the read loop, 268 of them, is carried by programs that never read —; and a
  program's run holds about twice the memory and takes about twice the time its build
  alone did, since the session checks each theorem once against the views and once more
  linked, and proves the module's laws again (`OPEN.md` §1, §2).
- A room is left by a file's start, not pushed (2026-12-12). Where a buffer's memory comes
  from the owner had settled for now as "space reserved in the executable for now, with a
  size check at entry, and memory from the kernel at run time later" (2026-12-10, assent to
  the agent's lean), and the first program that reads had its room as 64 zero words of the
  start's data, each a `mov` and a `push`, eleven bytes of file. The owner, to "the next
  step in the agreed order is the start-up that reserves a room": "Proceed with the
  reserving start-up once the pipeline is green." What follows was chosen by the agent
  inside that and not put to the owner one by one.
  THE ROOM IS STACK: `nroom` words under the stack pointer the kernel left, made by one
  `sub rsp, 8·nroom` that runs before the data's pushes — so the data stands lowest, the
  room above it, the kernel's block above that, and an address handed to the entry is
  numbered through all three (`x86/startup.shard`). Not a second segment of the
  executable, which the file's header, the loaded-file lemma and every address of the file
  layer would move for; not the instruction after the pushes, which would number the room
  below the data and move every data word's address in the lemmas that hand them over.
  NOTHING NEW IS ASKED OF THE KERNEL IN KIND: a file's theorem already states how many
  words of stack it assumes under the stack pointer (`stack_ok`), and that number grows by
  the room. It is asked in amount: the lexer's theorem assumes six mebibytes, and under a stack
  limit below that the kernel ends the process at the room's first touch — a segmentation
  fault, of which the theorem says nothing because its assumption is not met.
  NOTHING IS SAID OF WHAT A ROOM HOLDS: a buffer's and a region's ties asked only where it
  lies (`buf_rep`), never that it was zero.
  NO INSTRUCTION FOR NO ROOM, so a file without one is byte for byte what it was; the
  instruction's length is written by arithmetic (four bytes below sixteen words, else
  seven) and a file's layout, a computation K runs, is where it is held to the assembler's.
  THE ROOM IS AN ARGUMENT OF EVERY FILE'S STATEMENT, after the data:
  `(file_ends_as DATA ROOM ARGD LNK PROG IMPORTS I MEANING)` and the two beside it — 0 in
  fifteen of the twenty-four files.
  THE EIGHT PROGRAMS WITH A BUFFER OR A REGION OF PUSHED ZEROS HAVE A ROOM FOR IT NOW
  (`under`, `nums`, `rev`, `back`, `sift`, `thrice`, `tree`, `mend`): their data keeps its
  first words, the statement names the count, and no tie, no code and no handed address
  changes, the numbering being the same. Not asked for; done because pushed zeros were the
  stand-in for this.
  Measured, each build program run alone on the tree's sources (`OPEN.md` §1): `show`'s
  file 1652 bytes for 2349, its run 120 s and 18 GB for 237 s and 32; the eight files 40 to
  719 bytes shorter (`tree`'s 2703 for 3422); and the three largest runs a fifth to a third
  shorter and off the end of the runtime's region of 64 GB — `tree`'s 434 s for 629 with a
  heap of 55 GB for all 64, `mend`'s 436 s for 568 with 48 GB for 61 to 64, `thrice`'s 458 s
  for 582 with 50 GB for 62.
- Types of a meaning's own: a layout said by a description, a tie whose answer is a
  relation, an allotting library behind shared names (2026-12-12 and 13). Put to the owner
  as a page with three decisions — a default layout (a value one word; a constructor
  without fields a small number; one with fields the address of a block, a word a field, a
  tag word first where the type has more than one such constructor); one layout for each
  use of a type with a parameter; the test, the formatter's lexer with its source
  unchanged —: "1: yes, 2: yes, 3: yes. My only contribution is to push the infrastructure
  we build here to be general. Don't marry it to the region system unless you must."
  (Three bare assents and a steer given with content.)
  FOUR CHOICES met in building it, put to the owner by name: "The four choices look good --
  proceed." (a bare assent: checkpoints).
  (1) A TIE WHOSE ANSWER IS A RELATION, beside the tie there was (`v3/compile/tie_r.shard`):
  the code returned SOME word and left a memory that a relation holds of together. A change
  of the compile system's own, and additive: `tie.shard`, `tie_at.shard`, the pass and the
  file's theorem are as they were, and the tie there was is the case of one word and a
  condition. Chosen because a tie stated its result word as a TERM, so a function that
  returns an address had to state it as a formula of the mark, which follows the code's
  order of allotment and marries every claim to one way of allotting. Turned down: "there
  is a word" stated outside the tie, which does not compose — after a call the caller's
  word may depend on the memory the callee left.
  (2) AN ALLOTTING LIBRARY BEHIND SHARED NAMES (`lib/heap.shard`: `heap`, `used`, `cap`,
  `grown`, `fresh`, `built`): what a claim says of memory handed out is said in these names,
  and a second library that gives them serves a claim whose text differs in its import
  alone. Behind them today: a region with a mark, nothing given back.
  (3) A BLOCK IS BUILT BY A CALL of a builder function, which allots, stores and returns the
  address: a call an allotment, where C has none. Chosen because a call's tie puts "this
  value stands at this address" among the facts held, where a block's bare stores would be
  read again at the return, deeper than the walk's search goes.
  (4) THE MEMORY A VALUE STANDS IN IS A RANGE that only grows: a value stated once stands
  in every later memory. So not a library that uses a freed block again, for values so laid
  out.
  THE STEP THAT MADE A TYPE'S LEMMAS WAS FIRST BUILT AS A GENERATOR OF SOURCE TEXT, and the
  owner turned it down on reading it: "I don't like that the generator seems to be emitting
  strings. I should have been checking earlier steps for this, but why isn't this using the
  standard metaprogramming approach of using the shard kernel as a module?" (`LAW.md` §6,
  31.) It broke a second rule, which the agent had under-reported: the claim written by
  hand named lemmas the step made, and the code called builders it made (`LAW.md` §6, 21).
  The owner: "exactly what we are generating, if and how we are persisting it, and what its
  role is in a compiled program is something that we really have to get right. One
  principle we have been working with so far is how written shard files never depend on a
  definition written in a sidecar file, that way the engineering only goes one way. The
  agent sketches the structure and the scene, and the missing definitions get filled in the
  blanks. This generator goes the other way, but for reasons that seem valid on the
  surface. The other approach that I can see working well in shard is when structures are
  completely autogenerated, and you never need to reference a generated structure with
  hand-written code. We can also have spans that are entirely defined by the build program
  execution -- synthesizing and structuring shard definitions to complete the build
  process." Nothing of the generator is in the tree.
  THE LAYOUT AS DATA is what stands in its place (`lib/shape.shard`): how a value stands is
  said by a DESCRIPTION — a number, or a block of fields —, the lemmas a walk wants are
  stated of descriptions and proven once, by hand, and a type brings ONE function from its
  values to descriptions, written in source. Nothing is made for a type, a claim names only
  what a source file states, and the page's second decision (one layout a use, as a
  template is) is replaced: a list of tokens and a list of bytes are two functions. Of the
  route and of a project file that says what to read before designing: "Agreed with both
  decisions -- run the test of that route and build the CLAUDE.md." The test held in form
  and cost twenty times the generated lemmas in time; of three options: "Go with 1 -- pin
  the cost, bounded to half a day." The cost was one lemma whose conclusion named a
  computed word, which the unifier computed on every goal it was tried on (`OPEN.md` §1);
  restated with the word a variable and an equation as a premise, the cost went. The
  owner: "We can adopt that cure as a workaround for now, but I think we will need a
  deeper fix in search eventually. Go ahead with adopting the route and carry the lexer on
  it." (The first half given with its reason: the restated lemmas are a workaround, and
  the fix in the search is owed — `OPEN.md` §1 —, not built.)
  A HINT OF A CLAIM, `(open F…)`, came with the lexer's `step` (`claim_build.shard`): the
  functions of the meaning one tie's walk opens beside the kit's. A function that has code
  of its own is opened in its own tie and stays as written in the tie of code that calls
  it; one list for a whole claim cannot say that. Put to the owner against the alternative
  that changes nothing, a callee's tie that states the function's body as text: "Keep the
  hint; go ahead and land on compiler". (A choice among two put, no reason given: a
  checkpoint.)
  THE AGENT'S, inside these and not put one by one: a description of every number is one
  form, `(SNum n)`, whoever holds it; a library's
  rule of a tail call that reads the value from the caller's relation
  (`heap.shard` `rat_tail_built`), since a walk finds a callee's unknowns from the facts
  held and never from the goal; and under an open goal the build prints the facts the goal
  holds. The lexer's code as it then stood — every value a block of the layout library's,
  a function cut into a piece where it tested, what a piece allots stated exactly — is
  gone, and (3) and (4) are no longer how the lexer's values are made: "The lexer as a C
  program has it" below. The layout library stands, and no program is on its blocks.
  Measured (2026-12-13, the dev box, the tree's toolchain, the lexer's build program on
  its claim): eighteen ties filled and accepted, the kernel's view checked and each tie
  linked on no parameter, in 376 s and 2.3 GB, after a checked build of 31 s. Three faults
  planted by hand were each left open: a token made with a wrong tag, two arguments of a
  call exchanged (3.5 minutes on the ties it rests on), a tie that claims less room than
  its code uses (20 minutes: a search that fails runs every depth). Where the time goes:
  `OPEN.md` §1.

- The lexer as a program: a span of bytes, the room a number of the program, a listing's
  place decided in one walk of the table, and what is written held to the meaning run by an
  engine (2026-12-13). Asked what followed the lexer's ties — the search's fix, which the
  agent leaned to; the lexer as a program; the parser —, the owner: "Let's work on the lexer
  as a program next." (A choice among three, against the lean, no reason given: a
  checkpoint.) All below is THE AGENT'S, built and reported, none put to the owner one by
  one. How the program's code stood then — a loop that handed a move on, a list of bytes
  copied into one block — is the entry after this one's to say, with why it went.
  THE INPUT IS A SPAN (`lib/span.shard`): bytes from an address, their count a word, IN
  memory the allotting library has handed out — the file is read into the room's first
  bytes and the mark starts above them —, so a span is kept over a later memory by the
  library's own `grown`, and no fact that two ranges lie apart is asked. Turned down: the
  file's bytes copied into a list of cells first (sixteen bytes more a byte, a pass more).
  THE ROOM IS A NUMBER OF THE PROGRAM, the comparison at the entry of the bytes read with
  it (`LAW.md` §6 ruling 24). A room the input sizes and memory given back are the owner's
  deferred decisions (`LAW.md` §6 rulings 24 and 37), not taken.
  A LISTING'S PLACE IN ONE WALK (`x86/code.shard` `placedw`, `placedw_ok`). A file's theorem
  had a premise K evaluates, `placedb`, that sought each instruction of a listing from the
  table's start: the square of a listing's length, each seek evaluating the table again.
  It is where a build's memory went (`OPEN.md` §1) — 56 GB for a file of 1.9 kilobytes,
  and past the runtime's 64 GB region for a file of 6.4. `placedw` reads the table on
  from where it stands; it is proven to give the same `placed`, and the four theorems of
  `x86/file.shard` ask it. No statement of a file's theorem, of a tie, of the pass or of
  the intermediate language changed. Turned down: an engine's run standing for K's
  computation (`COMPILE.md` §9, agreed and not built) — not needed for this. Each
  premise of the file's theorem alone, by K (2026-12-13): the pass 40 s and 1.3 GB with the
  load; `placedb` 45 GB at four minutes, not ended; `placedw` 68 s and 2.2 GB.
  WHAT IS WRITTEN is a line a token (`examples/lex/lex_show.shard`): a stand-in for a
  formatter's printer, chosen to make the lexer's answer visible and comparable, not for
  its form. It is built as the lexer builds a token's bytes — back to front on an
  accumulator, turned once by the lexer's own `em`. Turned down: a write a byte (`up`'s
  way: a system call a byte); a write a token.
  THE MEANING SAYS `as_bytes`: `(write_all (as_bytes (em (toks_out ts nil) nil)) w)`. The
  kernel's view appends what a write is handed, as given (`os/world` `sys_write_live`), and
  the theorem is of each number's lowest byte. That a token holds nothing but bytes of the
  file read — under which `as_bytes` is the identity here — is a fact of the lexer that is
  not stated of the meaning; of what stands in memory it holds by construction
  (`lib/recs.shard` `bytes_on_as`).
  THE TEST: what the proven file writes on the processor is held, byte for byte, to the
  meaning's two functions run as an ordinary program on the host
  (`test/lex_ref.shard`) — the unproven chain against the code proven of the same
  functions —, and that reference to lines written out in the test for one small source.
  Turned down: a case on the model (its runner gives a kernel no file; a file system in
  the runner is the model's work, not this step's).
- **The lexer as a C program has it: splits in a row, a test the code did not make, lists as
  linear memory** (2026-12-18; `LAW.md` §6 ruling 46). The owner, of a ranking the agent put
  for what scaling memory takes and of its first step: "This matches my notions, and I
  agree with rewriting the lexer first. I expect it was forced into the shape it has now by
  limitations in the system, and it is reasonable to focus on the worst of those first."
  All below is THE AGENT'S, built and reported, none put to the owner one by one.
  WHAT HAD FORCED THE SHAPE, read from the code. The lexer allotted 48 bytes an ordinary
  byte: a cell for the byte, a fresh block for the state, a block to hand a step's answer
  back in. (a) A TIE WAS SPLIT ONCE, and `lex_bytes` wants two splits — the bytes, then
  the state: so the state could not be the loop's locals, and the loop was pieces of code,
  a piece a split. (b) Pieces must hand the state BACK — the pass compiles a call only of
  a function before the caller, so a piece cannot tail-call the loop —, and a function
  answers one word: so the state and a step's answer were blocks. (c) The layout library
  says words and blocks, so a token's bytes were cells. THE WORST IS (a): it is upstream
  of the other two, and it is the proof step's, not the machine's.
  LIFTED, in the walk and the claim's builder alone — no tie's form, no intermediate
  language, no pass (`v3/compile/walk.shard`, `claim_build.shard`):
  SPLITS IN A ROW. A claim names its splits in the order they are made, each case of one
  split by the next, an arm's fields named for a later split: `(induct cs) (cases st
  (LStr s esc)) (cases esc)`. A later split's local is introduced with the goal's leading
  binders as far as it and no further, so what the statement assumes of it is split with
  it; a case without the local is walked as it is. Turned down: the meaning cut by hand
  into a function of a tag number with a lemma that it is the lexer's (the tree's way
  until now: the limit stays, and each program pays for it).
  A TEST THE CODE DID NOT MAKE. In an atom the code compares the byte with ten delimiters
  and each arm does what the meaning's `step_none` does of that byte; the meaning tests the
  byte again there. A walk settles a meaning's test from the same comparison made by the
  code and, where no fact does, by linear arithmetic over the goal's hypotheses — here the
  equation a branch learned of which number the byte is (Proofs and automation, "A
  MEANING'S TEST NO FACT SETTLES IS GIVEN TO ARITHMETIC").
  Turned down: the test made again in code, its dead side walked and proven (code and
  proof for a branch never taken); the meaning REWRITTEN by the equation learned (a later
  fact stated of the variable — a byte the code writes — would no longer match the goal:
  every program that tests a byte against a literal would be at risk); a helper that
  answers a Bool tested as a call (the walk's tests are of numbers — `tie_tests`, a fixed
  table —: not built, so `is_delim`'s compares stand in the loop).
  HOW THE VALUES STAND (`v3/compile/lib/recs.shard`, by hand once; `examples/lex/
  lex_rec.shard`). The state is three words of the loop — a tag, the open token's first
  address, the byte before; the open token the input's bytes from that address up to the
  byte read; a token a record of three words, its bytes named where they stand in the
  input; the tokens an array of records open at the allotting library's mark, pushed by the
  layout library's block of three under a second tie. Chosen over: the tag and a length
  PACKED in one word (the walk's arithmetic has no shift and no mask); the tag as a TERM
  of the state among a tie's arguments (a caller's walk would have to read a function
  backwards: it is a word with a fact about it); the last byte of an atom LOADED from the
  address before (a load the tie cannot show safe for the empty atom it quantifies over);
  records in a buffer of their OWN beside the heap (a second range and its facts, where
  the mark already gives "nothing above"); records LINKED (a word more a token, and the
  order turned by a copy). The tokens are held last-first by the meaning and are the array
  in order: `rev_toks` and `em` of a token's bytes are no code.
  THE TEXT WRITTEN is pushed a byte at a time at the mark (`rbtop`, `byte_push`), so the
  meaning of what is written stands as it was. Chosen over: a line's block allotted and
  filled by stores below the mark (not a memory that only grows: it wants the rule for
  writes in place, not built); the older form of a list made in a buffer (`fill.shard`:
  no rule there joins what a call wrote to what follows). It costs a call a byte written.
  THE ROOM: two records a byte at most and one, 48 bytes a byte and 24 — a run allots at
  most one a byte, and the bound that says so was not taken: it wants a count carried
  through each arm's arithmetic —; the lines at most four bytes a byte read, by the hand
  proof there was with a token's weight its bytes and three (`lex_width.shard`); so the
  entry compares the bytes read with 118000, where it was 16384.
  WHAT WENT: `lex_cut.shard`, `lex_sh.shard`, `lex_show_room.shard` and `lib/flat.shard`
  (the cut meaning, the cells' descriptions, what each piece allots and its bound, a list
  of cells copied into a block). The layout library's blocks have no program on them now.
  NOT LIFTED, and wanted by a parser: one result word, six argument words, the pass's
  order of calls, a store of one byte.
  Measured (2026-12-19, the dev box, the lexer's build program on its claim, the two views
  checked and linked, the file written): 20 questions filled — seven facts, twelve ties,
  the file's theorem —, the file 6,954 bytes for 7,774, 1,190 s and 20 GB where the code
  before it took 532 s and 25.5: fewer and larger ties, the loop's alone 16 minutes of the
  20 — 7 on a kit of its own lemmas alone, the walk the same (`OPEN.md` §1). The
  file on the processor, of the tree's 1,073 sources below 118,000 bytes (5.9 megabytes):
  each written as the meaning run by an engine writes it, 24 bytes allotted a token — 6.0
  a byte read — and 1.3 a byte read for the text, where the code before it allotted some
  150 a byte read and 33 a byte written; the largest, 116 kilobytes, in 4 ms. Every hand
  proof of the two new libraries' files was accepted at its first checked load but for
  names not in scope; the walk filled each tie at its first run but the loop's end (two
  functions opened that the result is stated with) and the close of one whose lemma left a
  word free (`OPEN.md` §1).
- **Writes in place: memory said as pieces that lie apart, a library; the walk reads a fact
  made of pieces and names no library** (2026-12-19; `LAW.md` §6 rulings 46 and 47). The
  owner released the step ("Good, let's start with step 2"), took the form on its report
  ("Form A sounds good") and gave the place its direction: "my default position is that
  stuff like this should not be built as an assumption in the compiler when it can be
  reworked to be one of many libraries that do the same." All below is THE AGENT'S, built
  and reported; of it the owner chose the form among three and ruled the place.
  WHY THE POOL OF ONE PREDICATE DID NOT SCALE, read from the library it was: its state was one
  predicate of the whole memory with the blocks' addresses as lists, and that two blocks lie
  apart is shown pair by pair — every store's effect on every part is a lemma, and a second
  chain is not sayable. A write into ONE structure was never the difficulty (a lemma over
  the stores as written, from the fact about the memory before); every OTHER fact proven
  again, by hand and per layout, was.
  THE FORM (`v3/compile/lib/own.shard`). A piece is some addresses and a memory that holds
  its bytes there; `(star A B)` is two parts apart, EACH WITH A MEMORY OF ITS OWN that is the
  whole's on its addresses; `(own lo hi m A)` is a piece inside [lo, hi) whose memory is m's
  there. So nothing is asked of B when A's bytes change, and the store is one lemma for any
  rest. Chosen over: partial maps from addresses to bytes joined where disjoint (the usual
  model: equality of functions, and option cases at every step of the algebra's proofs);
  predicates of the whole memory with a stated footprint (each piece then owes that it
  reads nothing outside its footprint, and a rest that is a parameter would owe it as a
  premise of every tie); facts about the whole memory with footprints stated beside them
  and their apartness as facts between pairs (the second form put to the owner: the pool's
  difficulty again, and found by search). An `own` that MAY LET A PIECE GO (`own_drop`: it
  says of SOME piece inside the range) over one that says of the whole range exactly: a
  region that gives nothing back is then said with no lemma, and nothing built needed the
  other.
  A TIE SAYS "FOR ANY REST", the rest a parameter of the theorem. The intermediate
  language's run lets code write wherever a run may, so "it touched nothing else" is no law
  of the language. Turned down: a run that keeps what a function may write and stops
  outside it, which would make the rule a theorem of the language once — a change of the
  machine every pass theorem is proven over, for what a parameter states.
  AN ADDRESS IS SOME WORD (the relational tie), and a pool's state is A COUNT of free blocks
  — a list of units, so that a tie splits on it —, where the pool of one predicate has the
  addresses as lists and its ties name the address an allocation gives as a function of
  them. A function that frees a chain would otherwise have to name the cells' addresses.
  A PIECE'S LAST ARGUMENT IS ITS ADDRESS: a piece without it is what a function is said to
  make, with no lambda in a claim, and it is the key a walk finds a piece by.
  WHAT A LEMMA THAT OPENS A PIECE SAYS: the words the piece hides are NAMED AS THE MEMORY'S
  OWN LOADS, so opening binds nothing and is one lemma applied forward; turned down: an
  existential opened in the walk (new locals at a point of the walk that has no rule for
  them). It concludes under the fact's other name, `opened`, by which a walk tells a lemma
  to apply forward from one to apply to a goal.
  THE WALK (`walk.shard` "facts said as pieces"). A goal of the fact's head is read, not
  searched — a fact applied to a description it does not fit is refused only after both are
  unfolded (`OPEN.md` §1), which a kit of lemmas would pay at every piece; pieces are
  followed BY THEIR PLACE, never by their term (a term of one opening of a goal is no term
  of the next: two errors of the build were that); a piece is opened BEFORE a statement is
  walked, since a store must find its word as a piece of the fact on the main goal; a piece
  wanted and not held is made by a lemma that concludes it, the goal first CUT where it
  wants more — so no statement with an unknown is ever stated. THE NAMES ARE A KIT'S
  (ruling 47): a row of the rules' table made by `tie_pieces`, the channel a library's own
  rules of a call already take; with no row the walk does what it did. Turned down: the
  library as a file of the compile system that the walk names (as first built: the test of
  ruling 37's line failed on it, rightly); the matcher itself outside the walk (a step of a
  walk's search cannot be handed in: shard has no function values at run time, and the
  search's recursion would have to take it as a template's parameter throughout).
  WHAT STANDS OUTSIDE THE RANGE AND IS POINTED AT — the strings of a chain's cells — is said
  in a memory the description NAMES (`schain slo shi mS l a`), and a tie holds beside it that
  the memory now is that one but for the range (`changed_in mS lo hi m`). A piece cannot
  say it of the memory now: a piece's memory is its own addresses', and the rest of a store's
  lemma is left as it stands. Turned down: the strings said in the memory now and moved at
  every store by a lemma of the chain (a word loaded in one memory and a lemma about another
  do not meet as written, and the chain would be restated at each store). So that fact must
  reach every later memory, and the walk carried no fact of TWO memories: the row names its
  head (`since`) and such a fact is restated with the memory now as its later one, proven by
  the kit as any carried fact is. Turned down: a lemma shaped for the count of a function's
  stores (it would be written again for the next function), and a deeper search for every
  premise.
  A CUT TAKES NO LEVEL of the search's depth and eight of its count of steps: a description
  that wants two pieces made — a pool closed again and a chain's new first cell — is cut
  twice with a lemma's premises under each, and at a level a cut the second never closed.
  THE OLDER LIBRARIES STAY AS THEY ARE and meet this one at a range's bounds (`own_out`,
  `own_keep`): in `thrice` the argument list, the line's end and the region's chain are
  facts of the whole memory carried by their own lemmas, the pool and its chain pieces of
  the range, and one lemma each way takes a string from the one to the other
  (`argv_head_back`, `schain_elem_now`). First the list too was said in the memory the
  chain names; with the older library's lemma that carries it in a kit, its load was
  settled in the memory now and no longer met the chain's lemma — so the list is said
  where the older library says it. The pool of one predicate (`lib/pool.shard`) is gone:
  `thrice` stands on this library ("A POOL OF BLOCKS WITH A FREE LIST" above).
  A LIBRARY'S RULES OF A CALL ARE TRIED BEFORE THE GENERAL ONES (`walk.shard`
  `tie_rules_rel`): the general rule of a call closed on a callee tied with this library's
  condition and left that condition as one folded hypothesis, which no walk reads; the
  library's rule (`at_call_left`) hands on the two facts it is made of.
  Measured (2026-12-19, the dev box): `own`'s build program on its claim — seven ties
  filled, K accepting each, 13 s and 1 GB; the library's 79 theorems each accepted at its
  first checked load but for parentheses and a projection applied to arguments; a caller of
  `alloc`, `free` and a chain given back each tied at the first run that had its lemmas,
  `free` with no lemma added. The builder did not: its tie stayed open for three causes —
  the cut's level, the fact of two memories not carried, and a bound its claim had left
  out —, and a guess at the first alone was wrong; they were found once the walk's report
  of an open goal said which premise of a hypothesis that applies does not close
  (`tie_explain`). The lemmas: 43 of the form and 14 of a tie, for any layout; 39 for the
  pool, its room, its making beside a region and the chain, where the pool of one predicate
  had 77 for the pool and one chain. `thrice` on it: thirteen ties and the file's theorem,
  the follower that frees and writes tied at its first run, the run of its build 86 s.

- **MEMORY FROM THE KERNEL: the mapped ranges are the processor's state, in two lists; what the
  model takes `mmap` and `munmap` to promise** (`LAW.md` §6, 48 to 50). THE STATE
  (`v3/models/x86/x86.shard` `Cpu`): `segs`, the ranges a process was started with — its
  file's and its stack's —, and `maps`, the ranges the kernel has granted since, the last
  first. An access must lie in ONE range of either (`may`); code is fetched from `segs`
  alone. No step of the processor changes either list (`laws.shard` `reaches_maps`,
  `reaches_segs`, by the cases of an instruction): `maps` is changed by the kernel's two
  calls and by nothing else. Chosen (ruling 50, over ONE list that `mmap` adds to) because
  the frame laws and the contracts of hand-written code rest on "what is mapped is the same
  before and after a function's code": with two lists that stays true of `segs` as it is
  stated, and the model's own proofs stood but for three lines; with one list the invariant
  is "the ranges not granted on request are the same" and every such proof is redone.
  `mmap` (9) has a rule for a request of new memory where the kernel chooses (rdi 0), to
  read and write (rdx 3), private and of no file (r10 34, r8 -1, r9 0), of a length that is
  a positive multiple of a page; by the kernel's next MEMORY answer — a fourth part of what
  is outside a process (`Os.mm`), which a program's World does not show
  (`v3/os/world` `os_world_mm`): a meaning never asks for memory —: the address it names,
  where a range of that length may be granted there (`free_at`: a page's address, not below
  65536, ending at or below 2^47, clear of both lists) — the range is then the first of
  `maps` and holds zeros —; "no memory" where it may not, so that EVERY list of answers is
  a kernel; the answer's own error; or the process's end. `munmap` (11) has a rule for the
  WHOLE of a range `mmap` granted and for nothing else; it removes the range and returns 0,
  or fails and changes nothing, or ends the process. The agent's choices inside the
  rulings, said to the owner and assented to afterwards in one line (`LAW.md` §6, 52:
  checkpoints): that `munmap` may fail (Linux can: a
  mapping it merged is split at the limit of a process's mappings) and may end the process;
  that an answer naming no grantable address is "no memory"; the narrowness of the two
  rules; and that a program which asks for memory may so be ended by the kernel, which its
  file's theorem says. Not modelled: a kernel that grants a range and ends the process when
  a page of it is first touched (48); a fixed address or a hint; a file mapped; a range
  grown in place, given back in part, or reserved and committed as it fills; a change of
  permission.
  THE INTERMEDIATE MACHINE CARRIES THE RANGES AS STATE (49): an outcome that returns names
  the ranges left (`linux.shard` `Outcome`), a run is AT ranges and goes on at those a call
  left, an outside function is called at the ranges of the moment, and the machine knows
  neither call: each is a case of the kernel's one outside function (`v3/compile/sys.shard`
  `sys_ext`). It keeps ONE list, a granted range told by the permission 14. The ties that
  existed (`tied`, `tied_r`) mean "the ranges left as they were": no rule's statement and
  no claim changed but in the type of an outside function. A tie whose relation is of the
  ranges too (`tie_g.shard`) was needed INSIDE any function that maps and unmaps — what
  follows an `mmap` is entered at more ranges and must leave the function's —, where the
  agent had first said only a function that returns with other ranges needs it; the tie
  that may end early is built on it (`tie_f.shard`), its function form unchanged. What a
  function that mapped, wrote and gave back leaves of memory is `kept_on`: the memory given
  on every address the ranges hold (`map.shard`) — not "unchanged": the bytes it wrote stay
  where no range is.
  THE SEAM'S STATEMENT (`x86/seam.shard`; the sentence is `COMPILE.md` §5's, agreed in
  ruling 50): the data ranges `ds` are fixed, the ranges of the moment are `Cpu.maps` then
  `ds` (`ranges_at`), an answer takes them and says which it leaves. `ds` must COVER what
  the process was started with — the rest of it stands in `ds` at no permission (`maps.shard`
  `shut`; `link.shard` `rest_rs`) — and hold no range that may be given back (`data_ok`):
  the kernel's verdict on an address must be the same by the intermediate machine's ranges
  as by the processor's, or the system call's code does not realize its answer. Turned
  down: the ranges recorded a second time with what is outside a process (the first design:
  a form into which memory given back could never fit; ruling 49); the intermediate ranges
  as the data part alone (a range would be "free" there that the processor's kernel
  refuses). `kept_mem` is asked only of bytes the process's own ranges hold; a table of
  code stays in place by the bytes mapped to EXECUTE (`seam_laws.shard` `same_code`), since
  a granted range may begin within the fifteen bytes past the code that no range need
  hold; a granted range lies clear of a frame because it holds no address the process's own
  ranges hold and two stretches that share no address lie one after the other
  (`maps.shard` `apart_words`).
  THE SYSTEM CALL'S CODE IS ONE, THREE INSTRUCTIONS LONGER (`x86/sys.shard`): r10, r8 and
  r9 are set to what a request for memory has before EVERY `syscall`, which no other call
  reads; a file is 22 bytes longer and each call three instructions slower. Turned down: a
  second piece of hand-written code for `mmap` (a second proof at the seam and a second
  entry before every program); the three taken from the program (a function takes six
  argument words, and the model has a rule for these values alone).
  THE FILE OF A PROGRAM THAT MAY END EARLY (`x86/file_or.shard`): the link theorem and the
  file's theorem are proven with what a file ends by left to the run (`start_ends_some`,
  `file_ends_some`), the theorems for a result named ahead following; a program tied in the
  form that may end early has its file end as its meaning's status says on SOME World on
  the way to the meaning's (`file_ends_plain_or`). It is a form of the file's step's OWN
  beside the three (`file_walk.shard` `fw_forms_own`; a form now carries the two lemmas its
  tie premise is met by), and `tie_g.shard` and `x86/file_or.shard` are among the compile
  system's own files, which the test of the line names
  (`v3/compile/test/compile_file_test.sh`): they name no representation and no way to
  allot, and `COMPILE.md` §6's statement of a binary has the declared failure. The agent's
  choice, put to the owner after it was built and assented to in one line (`LAW.md` §6,
  52: a checkpoint). Turned down: the form brought by a program's
  kit, as a library that lays a file out another way brings its own — this one lays
  nothing out another way. `map.shard`, the rules of the two calls in a tie, is NOT of
  them: a kit hands its names over, and it stands in for the platform's module over the
  two calls that ruling 49 names and no consumer has shaped.
  WHAT HOLDS THE FILE OF SUCH A PROGRAM (`v3/compile/test/cases.sh`, `scratch`): which end
  its theorem allows a run comes to is by the kernel's memory answers, which a World does
  not show, so no case is the theorem's right side evaluated; the model's run is held on
  thirteen kernels that answer requests for memory (the model's runner reads them after a
  `:` of a case, `models/x86/run_main.shard`), each end one of the three the theorem
  allows; and the processor's under limits on the process's address space
  (`ulimit -v`), where a real kernel refuses the page: 42 where it grants, 75 where it
  refuses, nothing else once a process starts. Both ends of the theorem are so seen on a
  real kernel.
  Measured (2026-12-19, the dev box): the model's change, 80 lines and the trial's nine
  stored proofs made again; the pass's proof (`x86/`, 15,900 lines) ported in one sitting,
  the uniform part — a binder, three hypotheses, the conclusion — by a script and the rest
  by hand, each file accepted at its first or second checked load; `up`'s claim, the walk,
  the file's step and its build program unedited, its nine questions filled and its file's
  theorem linked on no parameter, the file 22 bytes longer and run by the model and the
  processor as before.

- **THE PLATFORM'S MEMORY MODULE: a compiled module behind a view, publishing what a call
  does** (`LAW.md` §6, 49 and 53; `v3/compile/plat/mem_ir.shard`, `plat/ma.shard`, the view
  `plat/mem`). The sentence is the owner's by assent (53): asked for n bytes at any ranges,
  an address and one new range of whole pages there, zeros in it, before the ranges there
  were — or 0 and nothing changed; a granted range given back and the ranges without it —
  or a failure reported and nothing changed; either may find the process ended by the
  kernel. A FAILURE IS ANSWERED and the module ends no process: a caller decides (turned
  down: the module exits with a status of its own — it saves each caller a test and takes
  the decision from every program). THE RANGES ARE NAMED EXACTLY (turned down by ruling 49:
  "at least what you had"). The agent's choices inside the sentence, not put to the owner
  one by one: `get` answers 0 for a count of 0 or above 2^47, by ONE comparison — n less
  one, as a word, below 2^47; the count is rounded up to whole pages in the module, by the
  low twelve bits (n and 4095, less what of that is no whole page), and `put` takes the
  SAME count a `get` was asked for and rounds it the same way — the model's `munmap` has a
  rule for the whole of a granted range and its exact length —; `put` answers 1, not the
  kernel's error, where it is not done; the World is as it was after either. WHAT IS
  PUBLISHED IS A RELATION, not a tie against a meaning (ruling 41's form): a meaning never
  asks for memory (ruling 49), so the two functions have none to be stated against — the
  laws tie the code to the relations `mem_gave` and `mem_gone`, of the word, the memory and
  the ranges a call leaves, at a World on the way, under any status. FOR THAT a function's
  tie that names the ranges it returns at (`v3/compile/tie_f.shard` `fn_ties_gin`), a
  return's rule for any relation, and what a caller is given of an outside function tied so
  (`v3/compile/ext_f.shard`) are the compile system's own: they name no way to allot, and
  the test of the line names `ext_f` among its files — the agent's choice, as `tie_g` and
  `x86/file_or` were (52). The walk's change is two rows of a table. A caller's facts about
  the module are AT EVERY RANGES (`gets_at wx j`, `puts_at wx j`): its ranges are not what
  they were after a call, where the older libraries' facts are stated at one. Met in
  building it: the pass takes only a local or a numeral as a test's operand, so the
  comparison's word is a local of its own — and a module the pass refuses is told so only
  by its file's theorem left open (`OPEN.md` §1), here after every tie was proven.
  Measured (2026-12-20, the dev box): the module's two laws filled by the walk at the first
  run, 14 s; `scratch` on it — its first tie from the module's facts alone — five questions
  filled at the first run that had the view imported, the link on no parameter, 34 s; the
  file 1141 bytes where it was 701. A copy of the module whose `get` answers an error's
  word as an address is left open by its own build at the relation of that return.
  A LOOP WHOSE RANGES CHANGE FROM ROUND TO ROUND (`v3/compile/examples/hop`: a page held,
  a new one asked for, the held one given back, n times) was tied before the reader of
  ruling 53 was begun, as the test of the form the reader's loop needs. What it settled:
  the hypothesis of a round is "the range held may be granted beside the rest `R0`", with
  the function entered at that range and then `R0` — a new range granted beside both may be
  beside `R0` alone, and the held one given back is the second of the ranges
  (`plat/ma.shard` `grantable_under`, `seg_out_second`), so the next round's hypothesis is
  this one's at another range; the call of itself is a tail call of a function tied by a
  relation of the ranges, with a rule of its own (`tie_f.shard` `fat_tail_g`: the callee's
  relation gives the caller's, `gives_g`). FOUND BY IT, a limit of the walk nothing had
  met: the meaning's tests were read off "the eighth and the tenth argument" of a tie's
  goal whatever its head, and in a tie whose answer is a relation the tenth is the depth
  and the World the ninth — a test in such a tie's World was never settled
  (`walk.shard` `tw_goal_tests`, now by the head). And of a claim's hint: `(count n)` asks
  that the statement apply a function of the meaning that calls itself under a measure, so
  a loop with nothing to say of the World still has a meaning that counts
  (`hop_src.shard` `idle`). Measured: the tie filled in 13 s; 21 checks in the sweep.

- **A WHOLE FILE READ INTO MEMORY THAT DOUBLES: the reader's module behind a view, and `show`
  on it** (`LAW.md` §6, 53 and 54; `v3/os/whole.shard`, `v3/compile/plat/whole_ir.shard`,
  `plat/wh.shard`, the view `plat/whole`). THE MEANING is rounds of a fixed count:
  `(read_all fd 65536 w)` until a round gives fewer bytes than it asked for (ruling 53's
  option 1; no count in it turns on where the bytes are kept). The agent's choices, not put
  to the owner one by one:
  THE BYTES AND THE WORLD ARE TWO FUNCTIONS of the same rounds (`read_bytes`, `read_world`;
  `read_whole` is the pair): a tie's World and its relation then normalise to a test each,
  and what the rounds do after a stop is one fact. THE ROUNDS ARE BOUNDED BY A LIST, as
  `read_all`'s are, of 2^47 for the whole file — one no run reaches, since a round that goes
  on has read 65536 bytes and no granted range ends above 2^47; so a caller is asked
  nothing of the file's size. With no round left the meaning reads ONE LAST ROUND, so that
  the code's read is the meaning's in that case too, and the case itself is closed by a
  lemma that settles the code's test there (`wh_spent`: the bound says the bytes read are
  2^47, and a buffer's range says they are not) — the form `plat/wl.shard` `wl_done_nil` has
  for a loop whose bound is its count. Turned down: a count as the bound (`(count n)`): the
  proof step denies a test of the meaning that the code did not make only where an equation
  was learned in the branch, so a bound the code never tests is never settled; a bound by
  what the descriptor has left to give (it needs the file to be shorter than the bound,
  which a caller would have to show of every file). As written the meaning is NOT RUNNABLE
  BY AN ENGINE — a list of 2^47 —, as `read_all`'s is in the small; a count with a lemma
  that the two agree is the mend when a host implements the World (`OPEN.md` §2).
  THE CODE is four functions over four outside functions (the kernel's call for the exit,
  the memory module's two, the platform's `read_all`): a copy of words, the buffer made
  roomy, the rounds, the entry. THE BUFFER: the count asked for in its first word, the
  count of bytes in its second — stored at the return —, the bytes from its seventeenth
  byte; the first is 131072 bytes; where fewer than 65536 are free a range of TWICE the
  count is asked for, the WHOLE old count copied a word at a time (the buffer is within a
  round of full when it grows; the intermediate language has no store of one byte, so a
  byte's copy was never to be had: `LAW.md` §6, 54), the old range given back. THE READER
  EXITS WITH 75 ITSELF where the kernel has no memory or does not take a range back (ruling
  49's default for a module above the memory module): what a caller is given has that
  status in it, so a program that calls the reader declares 75 as its own failure too —
  turned down for now: a status the caller names, which the code would have to be handed.
  WHAT IS PUBLISHED (`wholes_at`, at every ranges): on a descriptor that is open, the
  address of a buffer — one new range before the ranges it was called at, which may be
  granted beside them — that holds all the descriptor had left to give, their count in its
  second word, the memory as it was on all that was mapped, at the World the rounds leave;
  or the process stopped on the way. ONE LAW, the entry's tie; the ties of the three
  functions under it are the implementation's own theorems, proven by the same build and
  stated by no view — where the platform's two older modules publish their loops' ties.
  WHAT THE COMPILE SYSTEM GAINED, each general and none naming the reader: a call of a
  module's own function tied by a relation of the ranges (`tie_f.shard` `fat_call_g`); a
  call of an outside function so tied that leaves another World (`ext_f.shard`
  `fat_ext_gw`); the kernel's `open` taken by what it answered, and an exit the meaning
  makes, in a tie that may end early (`sys_f.shard`, counted among the compile system's own
  files as `sys.shard` is: the agent's choice, the test of the line edited for it); the
  file's form for a program of its arguments that may end early (`x86/file_or.shard`
  `file_ends_as_or`, a row of the file step's forms). And of the platform: that an open
  descriptor is still open after the rounds where the process still runs
  (`os/read.shard` `read_go_open`), that reading writes nothing (`os/grows.shard`), the two
  functions' facts at every ranges and the rules of a call of each in a tie that may end
  early (`plat/io_ir.shard` `reads_any`, `writes_any`; `plat/io_f.shard`).
  MET IN BUILDING IT, each a limit of the proof step that shaped a rule and none worked
  around in the program: a fact of a LIVE World — the descriptor is still open after a
  read; an `open` answered a descriptor below 2^31 — cannot be a premise a build solves,
  since a tie's continuation is stated at a World and its liveness is known only inside
  the rule; so such a fact is proven inside a caller's rule and handed to what follows
  (`fat_read_by`, `fat_sys_open_by`). A rule whose premise names a call's words with
  structure gets an unreduced lookup in the environment for a word it leaves unknown, and
  a lemma's conclusion then fails to match what follows; the rules here state the words as
  one premise and what they are as another. A folded relation after a call is useless to a
  walk, so the buffer made roomy and the reader each have a caller's rule that hands the
  relation's parts on as hypotheses (`fat_ensure_by`, `fat_whole_by`), as the memory
  module has. A session that links a program with several libraries is handed ONE kit for
  them, since two kits joined give the first one's rules where both name a form
  (`plat/whole_kit.shard` `whole_link_kit`).
  `show` WAS CONVERTED, not twinned: it reads a file of any size where it read at most a
  mebibyte into a room its start left, and its status 3 for a file too large is gone. It
  GIVES ITS BUFFER BACK before it returns — the count loaded from the buffer's first word
  —, since the file's form asks that the entry leave the ranges it was entered with; a
  form for an entry that keeps memory to its end is not built (`OPEN.md` §2).
  Measured (2026-12-20, the dev box): the module's pass probed before any tie; its four
  ties filled by the walk — the copy and the buffer made roomy at the first run, the
  rounds and the entry at the third, after one fact of growth and the two rules restated
  — in 9, 12, 110 and 14 s, the law discharged; about 1,700 lines of lemmas by hand
  (`plat/wh.shard`), every one accepted at its first or second checked load. `show` on it:
  nine questions filled at the first run, 99 s; its link with the four views on no
  parameter, 6 min; the file 3,143 bytes where it was 1,674. On the processor: files of 0
  to 40,000,000 bytes written out byte for byte, among them 65535, 65536, 65537 and the
  three about the first buffer's 131056; 1 and 2 as before; under a limit on the address
  space, 75 and nothing written, or 0 and the whole file, nothing else once a process
  starts.

- **THE LEXER ON THE READER: an input in a region of its own, an entry that keeps its memory**
  (`LAW.md` §6, 46 and 53; `v3/compile/examples/lex`, `v3/compile/lib/span.shard`,
  `lib/recs.shard`, `lib/heap_f.shard`, `v3/compile/x86/file_or.shard`). The lexer reads a
  file of any size: its meaning reads the file whole (`os/whole.shard`), its code calls the
  platform's reader, and its tokens and lines stand in a range its entry asks the memory
  module for. The agent's choices, none put to the owner one by one:
  THE INPUT STANDS WHERE THE READER LEFT IT, and the libraries were restated for it. A span
  of bytes had been memory the allotting library handed out — below its mark, so that it was
  kept over a later memory with no fact that two ranges lie apart, and a program read its
  file into the library's own room. With the reader the bytes stand in the reader's range
  and the tokens in another, in an order the kernel chooses. So a span has A REGION OF ITS
  OWN beside the library's (`span_at slo shi lo hi m q k bs`; `beside`: no address of the one
  is the other's, and it ends where a process's addresses do): the fact that the regions lie
  apart is part of the span, stated once where it is made, a keep lemma asks nothing beyond
  the library's later memory, and a tie that reads input bytes states one hypothesis more —
  the span's region is readable. An open token, a record's bytes, the array and the records
  read in order carry the region (`rsl`, `rec_in`, `rtop`, `frecs_at`, the lexer's `lexed`).
  Turned down: ONE RANGE BY A COPY — the entry asks a range for the file's bytes and the
  tokens together, copies the bytes into it and gives the reader's buffer back: no library
  changes, and a copy a C program does not make; the limit "an input stands in the
  allotting library's memory" would stay for every program that reads from two places
  (ruling 46: a limit that forces a program's shape is lifted, not worked round in the
  program).
  THE TOKENS' RANGE IS ONE REQUEST, SIZED BY THE BYTES READ: 56 bytes a byte and 64 — the
  records' proven room, two a byte at most and one (48 n + 24), the lines' four bytes a
  byte with the eight a byte's store wants, and the library's handle, its last word. No
  comparison is made at the entry: the range is granted or the status is 75. It is the
  proven bound, not what a run uses — a run touches some six bytes a byte read —, and a
  kernel that counts address space refuses a large file sooner than a C lexer with a vector
  that grows would be refused; an allocator that grows is left to the parser, which needs
  one (ruling 53's scoping, answered by no word).
  NOTHING IS GIVEN BACK: the reader's buffer and the tokens' range are the process's to its
  end, as a C program's are at its exit. FOR THAT the file's form takes an entry tied by a
  relation of the ranges: what a file ends by reads the WORD an entry returns, so
  `fn_gives_or` is "tied by SOME relation of the memory and the ranges left that fixes the
  word" (`x86/file_or.shard`), met as before by a tie that leaves the ranges as entered, and
  by a tie stated with the word alone (`tie_f.shard` `word_only`; `fn_gives_or_kept`). The
  sentence of a file's theorem is unchanged (`file_ends_as_or`). A build is told that its
  entry keeps memory by a form of its kit (`start_kit.shard` `start_keeps`), which stands
  before the file step's own of the same head: no line of `file_walk.shard` changed.
  Turned down: the entry gives both ranges back before it returns, as `show` does — two
  system calls and a failure more, for a statement nobody reads.
  THE ENTRY IS TIED IN THE FORM THAT MAY END EARLY, the status 75 its declared failure —
  the reader's (no memory for the file) and the entry's own (none for the tokens); the
  lexer's first eight functions are tied as they were. A call of the lexer's loop from the
  entry is the allotting library's rule for a caller that may end early
  (`lib/heap_f.shard` `fat_call_built`).
  THE STATUS 75 CHANGED ITS MEANING for `lex`: it was "the file does not leave a byte of the
  room free" (118,000 bytes), a comparison of the meaning's; it is the kernel's refusal of
  memory, which the meaning does not have and the theorem leaves to the run.
  MET IN BUILDING IT: a kit lemma of the entry that concluded a comparison of a computed
  count was tried on every comparison of the lexer's loop, each refusal a computation, and
  the loop's tie — sixteen minutes — had not ended after twenty-eight; restated with the
  count a variable and the grant its last premise (`lex_kit.shard` `lx_room_hi`; `OPEN.md`
  §1, lemmas stated for the search).
  A span that names no handle left the handle of a number's fact undetermined: the loop was
  reported filled and refused at the close (`OPEN.md` §1); the span's lemma of its first
  byte takes the library's fact as a premise. THE MEMORY MODULE'S TWO RULES OF A CALL were
  restated with the call's words as one premise and what they are as a second
  (`plat/ma.shard` `fat_get_by`, `fat_put_by`), as the reader's were: the count asked for
  is then the word as the code computed it, where it stood as a lookup left unreduced and
  the lexer's lemmas of that count were refused before any unifier saw them — a change of
  two rules every caller of the module is walked by. THE FILE IS THE FIRST OF MORE THAN
  EIGHT THOUSAND BYTES, and K's evaluation of a list nests as deep as the list is long,
  to a depth of 8192, the default of Lean's kernel. THE EXECUTABLE IS NOT WRITTEN: the
  build's reduction of what the file function answers gives out before an answer, and the
  engine's run that is to compute such a file's bytes is not built (the entry below;
  `OPEN.md` §1). The lexer's runs on the processor wait on it — it had an executable of
  6,954 bytes and 169 checks before this step, and has neither now.
  HOW THE ENTRY WAS ITERATED: the lexer's loop takes a build twenty minutes, and the entry's
  four ties come after it; they were tried in a minute a run against a view made for the
  purpose, of the three ties below them as laws — files that were not kept.
  Measured (2026-12-20, the dev box, beside other sessions' builds): the pass probed on the
  module before any tie; the hand files accepted at their first or second checked load;
  the claim's nineteen questions — six facts of the meaning, twelve ties, the file's
  theorem — filled at the fourth run, the loop's tie in 21 to 25 minutes where it took 16
  on a quiet box the day before; the link with the four views on no parameter, 348
  theorems, 28 minutes in all and 43.7 GB at its peak (20 GB before: the three modules'
  proofs are made again in the link). The entry's four ties alone, against the view made
  for the purpose: under a minute a run, three runs.

- **A FILE'S THEOREM IS OF WHAT THE FILE FUNCTION ANSWERS; a long file's bytes are an
  engine's** (2026-12-20; `LAW.md` §6, 55: the owner's "Agreed with option 1, and restate
  the theorem right after"). A file's theorem was of the term `(pf_file …)`, and its proof
  took fourteen closed facts of the assembled file as premises K evaluated — the pass
  answers, the assembler answers, the table of the loaded instructions is the table of the
  parts and the listing, every row in the code's range, every listing in the table, the
  image inside the range —; the build then read the term's bytes by K's reduction and
  asked K that the term is that list. Each of those walks the output, and K's evaluation of
  a list nests as deep as the list is long, to a depth of 8192: the lexer's file, 8,481
  bytes, was the first past it. BUILT OF THE RULING, the second part first (the first
  waits on a call of the toolchain's view, below): the fourteen facts are ONE CHECK THE
  FILE FUNCTION MAKES (`x86/file.shard` `pf_ok`, a list of fourteen computations that must
  all be true), `pf_out` answers the file's bytes where it passes and nothing otherwise,
  and the five statements (`file_ends_deep`, `_as`, `_plain`; `x86/file_or.shard`
  `file_ends_plain_or`, `_as_or`) are redefined: for whatever bytes `pf_out` answers, a
  process started from them ends as the meaning says. The theorems a build applies take
  which function the entry is and the entry's tie, and nothing else; that an answer gives
  the facts is proven once (`pf_out_some`, `pf_ok_facts`), and the theorems from the facts
  stand under them as they were (`file_runs_*_facts`). No claim changed: a statement's
  head and arguments are what they were. The agent's choices, none put to the owner one
  by one: THE STATEMENT QUANTIFIES THE BYTES AND KEEPS THE NUMBERS AS FUNCTIONS — "for all
  bs, if `pf_out` answers `some bs`, then …" with the code's end and the entry's stack need
  still `pf_chi` and `pf_need` of the code, where the answer could have carried them: one
  thing is then read off an answer, the bytes, and a reader who wants the stack's words
  asks the same engine. THE CHECK IS THE PREMISES AS THEY STOOD, one computation each, and
  the stages that answer are tested by whether they answer (`is_some`) with a lemma that
  what they answered is what the file's functions take from them; two tables are compared
  row by row (`rows_eq`, over the equality the model derives for an instruction), where K
  had compared them by `rfl`. A THEOREM OF A CODE THE FUNCTION ANSWERS NOTHING FOR SAYS
  NOTHING, and is accepted: what refuses such a program is the build, which reads the
  answer and writes no file (`claim_build.shard` `cb_answer`), where the file's step had
  left the theorem open at the failed fact — held by a test of the check on a small
  program, bytes for its file as claimed and nothing with a seventh argument word
  (`test/file_check.shard`). K'S OWN WORD ON A SMALL FILE IS KEPT: the build asks K that
  `pf_out`'s term is `some` of the bytes read, for which K now runs the check as well.
  THE COUNT K COULD MAKE IS GONE with the premise it met (`count_by`, `image_fits`, the
  kit's piece `start_long`). *Why this and not K alone*: every place that walks the
  output would need a restatement in a shape K's evaluation can follow, in the model's and
  the pass's own definitions — the limit forcing a shape that ruling 46 says to lift —;
  K's work was 42 seconds on a file an engine computes in 8 milliseconds; and Lean's own
  kernel has the same limit and no answer to it inside. Turned down with it, as put to
  the owner: K only, patched place by place; K only, each module's bytes checked by K
  and the file assembled by proven lemmas — no new belief and a cost that grows with the
  size alone, but large proof work in the assembler's and the link's theory, hours of K
  for a megabyte, and results kept between builds, which is open —; a deeper K, which is
  sound and moves the limit without touching the time. THE FIRST PART, built on a call
  the main session added to the toolchain's view for it (`program_value`: a function's
  value by `ev`, what the function reaches linked and nothing else, no effect performed —
  `program_run` is a command's run and returns nothing, so an entry that wrote the file
  itself would have given the build no bytes to compare; `META.md` §4.6): the build adds
  the file function's term to the module it makes in memory as `(fn the_file () (Option
  (List Nat)) TERM)` and asks for its value, of every file. WHERE K READ THE BYTES AND
  ACCEPTED THEM the two are compared: the same, and the file is written on K's word with a
  line saying the evaluator agrees; a difference, and nothing is written — one of them is
  wrong (`LAW.md` rule 21). WHERE K'S REDUCTION GAVE OUT the evaluator's bytes are
  written and the build says, in a line of its own, that they are the evaluator's word and
  that K was not asked. The agent's choices in it: WHOSE WORD IS TAKEN IS DECIDED BY
  WHETHER K CAN READ THE ANSWER, and by no flag — a file is K's wherever it can be, and no
  project chooses the weaker word for a file K reads; WHERE THE EVALUATOR GIVES NO VALUE
  for a file K did read, the file is still written, on K's word, and the line says that
  nothing was compared — a project's build is not stopped by the evaluator where K's word
  stands, and the sweep, which asks for the comparison's line of every such program, is
  what would show it; the run's fuel is the loader's own default; a value that is no
  option of a list of numbers under 256 is no value. NOT SHOWN: the comparison failing —
  no test plants a difference between K and the evaluator. WHAT IS THEN BELIEVED of a long file and is not of a short
  one: that the evaluator computed the file function — the step from a definition to its
  program, and the engine —, both on `LAW.md` §4's list for today's binaries and in
  `COMPILE.md` §7, ending when the compile system compiles the file function itself.
  Measured (2026-12-20, the dev box): the restated library accepted by K at its first
  whole load, the lemmas of the check among them; `up` end to end — its theorem, K's
  check that the function answers its 1,347 bytes (9 s, 3 s while the theorem held the
  facts), the file the same bytes as before; the same term run as a program, by a native
  binary and by the loader's evaluator, gives K's bytes of `up` and of `show` and the
  lexer's 8,481, which pass the lexer's 54 cases on the processor — of three single-bit
  faults planted in that file the cases caught one, so a run of a file does not stand in
  for the equality of its bytes. With the first part: `up`'s build compares and writes in
  under a second after K's accept; the lexer's writes its file of the evaluator's bytes,
  and the sweep's row for it holds 183 checks, its cases on the processor among them
  (169 while its file was K's and stopped at 118,000 bytes of input).

- **A LIST OF ANY TYPE AS RECORDS, ITS LEMMAS STATED ONCE: the type's function a parameter
  of each lemma** (2026-12-22; a trial the owner released, "Agreed, run the two trials", of
  whether the facts of how a type stands can be stated once for every type;
  `v3/compile/lib/recs_as.shard`; `FRONT.md` §2). What is chosen is the agent's, reported
  with the trial.
  - CHOSEN: THE FAMILY IS A LIBRARY'S, GENERIC IN THE TYPE BY A BINDER THAT IS A FUNCTION.
    `(recs_as T f … xs)` is `recs_at` of `(List.map f xs)`. Each lemma takes `T` and `f`
    first and is stated of a list written by its constructors, so what a tie holds after
    its induction and its split fits a lemma's premise as written, and the type's function
    stands applied in the conclusion (`(Prod.fst (f t))`), where a computation settles
    it. The parser's loop over the lexer's tokens is tied on it: every one of the
    module's 21 questions found, 59.13 thousand million function entries where the same
    run on the tokens' own family was 57.20 — three parts in a hundred more.
  - Not chosen: the tokens' own family as it stood (`toks.shard`, eight lemmas, and five
    in `tok_at.shard`, one a kind of token that has bytes) — text for one type that a
    library states once —; and a family over `recs_at … (recs_of ts)`, the type's own
    recursive function in the hypothesis, which leaves the unifier to compute that
    function wherever a lemma is tried (`OPEN.md` §1, what a refused lemma costs): not
    tried.
  - CHOSEN: THE VIEWS AS THEY STOOD. The lexer's view and the parser's still publish
    `toks_at`, and the parser's entry hands its loop the tokens as `recs_as` by one lemma
    (`toks.shard` `toks_as`). NOT DONE: the views restated on `recs_as`, after which
    `recs_of` and `toks_at` would go — four files of kept proofs to fill —; and `lex`'s
    own loop over the records, tied on a meaning restated over records
    (`lex_out.shard` `recs_out`), which an induction on the tokens through this library
    would spare.
  - WHAT IT DOES NOT SHOW. One type stands on the library, which is as long as what it
    replaced for that type — 253 lines for 254 —: it pays at the second type that stands
    as records, and the tree has none. A layout with addresses in it — a node a block, a
    list linked through its nodes, the formatter's tree — is not tried, nor one that code
    is still writing.
- **`lex` OVER THE LEXER'S MODULE: a program that reads another module's tokens by their
  layout, and keeps the bound of what it writes** (2026-12-22; `LAW.md` §6, 63: the
  owner, "Go ahead with converting lex to use the lexer module"; `v3/compile/README.md`,
  "Types of a meaning's own"). The direction is the owner's; what is chosen inside it is
  the agent's, reported with the build.
  - CHOSEN: THE MEANING AND THE FILE'S THEOREM AS THEY STOOD. `lex`'s meaning
    (`lex_main.shard`) is untouched and its file's theorem has the form it had: it ends
    as `lex` says, or with 75 where the kernel had no memory.
  - CHOSEN: THE TEXT KEEPS ITS PROVEN BOUND. A push of a byte has its room by a
    hypothesis, met from the bound proven by hand of the lexer's meaning (four bytes a
    byte read, `lex_width.shard`), and tests nothing. Not chosen: `flat`'s tested push
    (`lib/heap_f.shard` `made`), which would have spared the bound and put "or 75 where
    the text does not fit" into a theorem that does not say it today.
  - CHOSEN: ONE REQUEST, CARVED, as `flat` has it: seven units of eight bytes a byte read
    and 4096 — six for the tokens, the lexer's proven need and more, one for the text —,
    the same fifty-six bytes a byte read the program asked for before. The text's
    allotting library is started in its own part; the lexer's, inside the tokens' part,
    is the module's matter and the program's proofs do not name it.
  - CHOSEN: THE LINES' LOOP READS RECORDS IN A RANGE OF THEIR OWN (`lib/recs.shard`
    `recs_at`, with the lemmas a walk had of records under an allotting library's mark,
    in the same shapes). The view hands the tokens (`toks.shard` `toks_at`); the loop's
    tie is by induction on records, so the tokens are handed it as their records
    (`toks_recs`), and what the text's growth leaves of them is carried by where the two
    ranges lie. Not chosen: an induction on the tokens themselves through the layout
    file's own lemmas, which wants the meaning's `recs_of` opened at each step and was
    not tried.
  - CHOSEN: THE LEXER'S CODE STANDS IN THE MODULE'S FILE (`lexer_ir.shard`), and the
    program's lemmas of what it writes in a file of the program's (`lex_out.shard`), out
    of the file that says how the module's loop holds its values (`lex_rec.shard`). So
    the loop's names moved and the module's kept proofs of the loop and the law were
    found again.
  - Mended on the way, each a lemma one program's kit had borrowed from another's files:
    a path's length as the code counted it (now `lib/path.shard` `path_len_is`), a file's
    bytes as a span in the reader's buffer, their count, and a range still readable under
    one granted after it (now `plat/carve.shard` `whole_span0`, `whole_len_lt`,
    `readable_under`), and the lexer's turning of bytes (now `examples/lex/lex_em.shard`).

- **THREE MODULES, ONE PROGRAM: the lexer and the parser each behind a view, the layout of
  what crosses published, and a module handed its memory by its caller** (2026-12-22;
  `LAW.md` §6, 56, 57 and 63; `v3/compile/README.md`, "Three modules, one program"). The
  owner ruled the layout of the lexer's tokens public, "as the pathfinder", and, shown
  the build, called the tree's "fine for now" and had `lex` converted; the rest here is
  the agent's, reported with the build, and each cheap to reopen.
  - CHOSEN: THE TREE IS PUBLISHED AS THE TOKENS ARE. The parser's view states that the tree
    it leaves stands as a printer in another module reads it (`examples/flat/cst_at.shard`
    `nds_rep`, no deeper than a thousand), by the reading the owner assented to for the
    tokens. Built on the agent's reading alone, then put to the owner with the build:
    "the tree publishing by its layout is fine for now" (a checkpoint).
  - CHOSEN: A MODULE IS HANDED ITS MEMORY. Each entry takes a range as two words and does
    what it likes inside it — the lexer starts its allotting library there, the parser the
    place it takes blocks —, and its view states the room it needs as a premise of its
    caller's (`lexer_at.shard` `lx_need`: 48 bytes a byte and 32; the parser: a word, every
    block after it tested). So the lexer's module calls nothing outside itself and cannot
    fail, and the parser's calls only `exit`. This is ruling 24's first answer, which
    ruling 37 made the first library's and not the compile system's. Not chosen: each
    module asking the platform's memory module itself and publishing the range it leaves,
    as the reader of a whole file does — a view whose ranges change, a second import a
    module, and the policy of how much to ask hidden where a caller cannot size it.
  - CHOSEN: ONE REQUEST, CARVED. The program asks the platform once, for ten units of
    sixteen bytes a byte read and 4096, and hands on its parts: three units to the tokens
    (the lexer's proven need and more), six to the tree, one to the text
    (`v3/compile/plat/carve.shard`). One grant's facts and one list of ranges for all that
    follows. Not chosen: a request a part, each its own range — three grants to keep apart,
    a list of ranges that grows under every later tie, and each earlier fact carried over
    the zeros of each new range. The sizes are the agent's: no bound is proven of the tree
    or the text, each allotment is tested, and the file's theorem says "or 75".
  - CHOSEN: ONE HOLDER OF THE LEXER'S CODE. The module `examples/lex/lexer` holds the
    loop and its ties, and the program `lex` calls it across its view as `flat` does (the
    entry after this one). Set aside: the module as a SECOND holder, as it was first
    built — `lex` keeping the loop in its own module with its own ties, the loop's tie
    proven twice and its kept proof, six megabytes, standing twice —, which was chosen
    for the size of the rewrite and not on its merits, and which the owner, shown it,
    ended: "Go ahead with converting lex to use the lexer module".
  - CHOSEN: A LINE A NODE AT THE TOP (`flat_main.shard` `flat_tops`). The formatter's flat
    printer prints a node, and a list of nodes on one line; what `flat` writes of a whole
    source is each top node by that printer and a line's end, which is no function of the
    formatter's. A comment inside a list is printed where it stands, as that printer does.
  - CHOSEN: A LAW'S RELATION NAMES ITS VALUE BY THE TERM. The parser's law first named the
    parse's answer by a variable with an equation, as the loop's tie under it does; its
    callee's fact spells the term, a walk rewrites by no equation, and the law was left
    open at its return. Stated with `(parse ts …)` itself it closes.
  - CHOSEN, in the build's library: A DIRECTORY CHECKED UNDER ITS OWN KIT
    (`lib_build.shard` `link_build_by`). A session that links searched every directory's
    laws under one joined kit; `flat` links six directories of three kinds, and its build
    program names the lexer's kit and the parser's for theirs. A replay does not search and
    is as it was.
  - Found on the way: an entry's ties state the system call's hypothesis at every ranges,
    and the printer's, which stated it at the ranges of the call, were restated so (the
    exit's rule is then `map.shard` `fat_exit_any`); a tie's hypotheses are settled the
    last first, so the numbers of the words a callee is handed stand last; and the rule of
    a call of the lexer has the two words' numbers before the span, which then says which
    part of the range (`plat/carve.shard` `span_in`).
- **THE PARSER IS TIED ON MEMORY SAID AS PIECES; its answer is a variable of the loop's
  tie, and a step of its meaning a lemma** (2026-12-21; the third step of the slice of
  `LAW.md` §6, 56, on ruling 57). A kill-test first: the list turned round in place
  (`ps_rev`), two lists that lie apart, was tied by the walk as it stood. Then the rest —
  twenty ties, no proof written (`examples/flat/parser/parser.shard`, the implementation of the parser's module). *Chosen in it*, each
  the agent's: the tree and the open frames each ONE description by recursion, a node's
  bytes in a memory the claim names (`cst_own.shard`); the place blocks are taken hides
  its mark, so no tie states what a function leaves of it — where the pool's ties state
  the mark and the count after (`lib/blocks.shard` `ptop`), which for a parser would be a
  second copy of the parser counting blocks —; an open frame carries how many frames
  stand from it down and that its nodes are within the limit at that depth, so the tree
  left is no deeper than the limit BY THE TIES, the limit being the code's own test
  (ruling 57's "not ruled": a thousand, the agent's number); a function that answers
  frames answers an option; the parse's answer is A VARIABLE of the loop's tie with an
  equation, and the loop's step a lemma of each kind of token
  (`parse_mean.shard`) — the walk never opens `parse`, and a tail call's relation is the
  caller's as written —; where the source tests what the code holds in a word the tie is
  of a function that matches, proven the source's (`pc_is`). *Not chosen*: frames as a
  fact of the whole memory with a keep a store (the lists turned and the lists built
  share blocks, and that they lie apart would be shown pair by pair); a depth counted by
  the meaning (the formatter's parser has no limit: the bound is the code's, and the
  theorem says "or ends with 75"); the tie stated of `parse` itself with the walk opening
  it (the hypothesis of the tokens after does not unify with a `match` on what a closing
  function answered). THE CODE CHANGED for the ties, twice: an offset is written out
  where a helper function stood inside an expression, which a walk does not read; and
  `push_blank` is two functions, its case of a blank line after a blank line apart — a
  hint's splits are made in every open case, and the one function's tie split 144 ways
  and ran nine minutes where the two take a minute each. WHAT THE WALK ASKED is in
  `v3/compile/README.md` ("A tree built in place…"): its search's depth of three, the
  order a lemma's and a rule's premises are taken in, a piece found only by its address
  as written. MEASURED: twenty theorems filled in five and a half minutes, linked on no
  parameter; the loop and its entry at the first run; the limit made a thousand and one
  leaves three ties open, a wrong kind of node one.
- **A NODE OF NO BYTES SAYS NOTHING OF ITS TWO WORDS FOR THEM** (2026-12-21; found by the
  parser's ties). The standing tree's description (`examples/flat/cst_at.shard` `nds_at`)
  asked of EVERY node that its bytes' address lie in the input; a parser leaves 0 there
  for a list, a quote and a blank line, so the printer's six ties were proven of a tree
  no parser builds — and the engine's run of the code against the meaning
  (`test/flat_code.shard`) was the same either way: it compares values, not a
  description. Now the bounds and the bytes are said only of a kind that has bytes
  (`cn_text`, `nd_text`); the printer's ties are proven on it again, unchanged. *Not
  chosen*: the parser storing an address of the input for such a node (code shaped by a
  description, and no C parser's); the bounds asked where the count is not 0 (an empty
  string's address is in the input and the printer's copy loop is tied on that).
- **THE PROOFS A BUILD FINDS ARE KEPT AS TEXT BESIDE THE CLAIM AND RUN AGAIN BY EVERY
  BUILD; A FILE OF THEM IS WRITTEN ONLY BY A RUN ASKED TO FILL IT** (2026-12-22; `LAW.md`
  §6, 62; `v3/compile/claim_build.shard`, "the proofs kept for a module";
  `v3/compile/README.md`, "The proofs a build keeps"). The session that writes an
  executable proves every law of the views it links (ruling 40), and a proof was a search:
  the lexer's build 874 s, 533 of them its loop; the reader's loop, 151 s, searched again
  in every program linked with the reader; a program on the lexer and the parser would have
  searched eighteen of its twenty minutes for proofs other builds had found. The owner:
  "Keeping found proofs sounds like a good idea overall here, and was the intended shape
  for these kinds of things in shard."
  - CHOSEN, the form: the sidecar's own — `(proof-for NAME (req S D P E) (by (exact
    TERM)))`, read and written by the view's `sidecar_read` and `sidecar_text` —, TERM the
    term the walk filled, its leading binders taken off for the theorem's hypotheses and
    written as source by `term_source`, which reads its text back before it answers. An
    entry is found by the key of an `auto` (`proving_key`) and run by `theorem_by`, and a
    fill answers a question WITH the text, so what is kept is what K accepted of it. A
    BUILD tries no entry under another key; a run asked to FILL runs the entry kept for
    the same statement under another key before it searches, and keeps it under the
    present key where it closes the goal (`cb_rekey`: Proofs and automation, the key's
    policy part — the change of the key's form that made every kept proof stale once is
    why; as first built a fill searched for whatever no entry's key answered). It is
    what `META.md` §8.3 foresaw for a prover whose proofs are kept, and needed nothing of
    the toolchain but a mend (below).
  - CHOSEN, the place: beside the claim, `NAME_claim.kept.auto.shard`, and beside a view's
    implementation, `DIR/DIR.kept.auto.shard` — NOT the claim's sidecar path. The agent's,
    against the letter of its own recommendation, which the owner had assented to (kept
    "in each claim's `auto` sidecar"), and reported so: the stock loader reads
    `FILE.auto.shard` for `FILE.shard`, a kept proof
    cites the facts the build states of the meaning, which stand in no file, and a plain
    load of a claim would turn its theorems from pending into a read error
    (`test/claim_build.sh` asks that they are pending). The name ends in `.auto.shard`, so
    every gate that passes a sidecar over passes these.
  - CHOSEN, who writes: nobody but a run asked to. The owner's steer: "the auto emission
    should not be automagic, but something the build process and dev workflow has control
    over. Filling one or more auto files should be deliberate rather than an accident of a
    build." So a build program runs three ways — a REPLAY with no flag, which searches
    nothing and writes nothing and fails on a proof that is missing (`kept_missing`) or no
    longer runs (`kept_refused`); `--find`, the run of before; `--fill`, which replays what
    fits, finds the rest and writes the ONE file of the module it was given —, a link's
    session fills no library's file, and `v3/compile/fill.sh` is the command of the dev
    workflow. A proof found whose text does not run is left pending (`found_not_kept`), not
    sent to K as a state: a fill that cannot keep must say so. `--kept FILE` is for a test.
  - CHOSEN, what is not kept: the facts a build states of a meaning. They are no question
    of the source, a fixed step proves them in seconds, and no file names them.
  - NOT CHOSEN: THE TERM WRITTEN OUT AS DATA, the agent's first recommendation — rebuilt by
    the public constructors and handed to K by `exact_term` it replays at K's own speed
    (the lexer's 27 proofs in 5.4 s against 873 s of search, 54 of 54 accepted, a wrong
    term refused each time) and with its distinct subterms written once it is a fifteenth
    to a twenty-seventh of the text. It was recommended on a figure — a text of 0.7 MB
    replayed in 20 s, its search 15 — and the owner asked where the figure came from: "If
    it's just the tax from poorly optimized compilation of the build program, then I would
    not base core design decisions assuming that penalty." It came from two passes of the
    elaborator over every unknown a state had made, one at each binder closed and one at
    each term finished: nine tenths of a replay's time — 0.7 MB run in 1.9 s with both
    off where it had taken 20 —, the stock loader paying the same 22 s for that proof.
    Mended on `main` (`v3/meta/unify.shard`: the open unknowns kept apart), the
    text replays in time that goes with its size. So the form is the one the documents
    have, and `META.md` §3 stands: a checked term is never stored. Not the walk's steps
    as a script: nothing records them, and the cost of running one is not measured. Not a
    link over a record of a module's own build: the executable's theorem would rest on a
    check made in another process (ruling 40; ruling 60 leaves it unruled, and the owner
    has parked records). Not the claim's true sidecar path (above). Not a key that takes
    in what the proof cites: the stock key is used as it is, and a lemma restated breaks
    the script and is told so.
  - WHAT IT COSTS, measured (the dev box, one run each; seconds move with what else runs):
    in the tree 37 files, 231 proofs, 27.9 MB of text — the lexer's 11.1 MB (its loop's
    proof 6.2, `lx_rec_out_tie`'s 4.4), the parser's 10.1 MB, the other thirty-five 6.8 MB
    together —, 0.8 MB under gzip, a term's repeated parts being most of its text. The
    lexer's build program alone on its claim and four views: searching, 874 s, 152.1e9
    function entries and 8.0 GB at most (the day before, on the toolchain before its
    mend); replaying, 129 s, 26.1e9 and 11.5 GB — the replay of an entry elaborates its
    text whole. The parser's: 57.9e9 entries searching, 12.4e9 replaying, 67 s. A row
    of the sweep with its cases and its link
    (`test/claim_build.sh`; a row's run, asked to fill and then replaying): `lex` 1,113 s
    and 186, `flat` 141 and 18, `tree` 170 and 91, `mend` 173 and 103; a small program's
    about 75 either way, its run being its cases and its link and not its search; `show`
    256 and 261, its own questions small and the reader's loop under it replayed in both.
    All thirty-three rows replaying: 3,409 checks, where the sweep that searched had
    3,329 — two more a program, that nothing was searched for but the meaning's facts and
    that no kept file was written or changed; three at `tell`'s link; and thirteen on
    `own`, of a build with no kept proofs, of one with two questions given each other's,
    and of a fill at a file of the test's own, replayed. CI's figures are `OPEN.md` §3's.
    A FILL pays the search and then the writing: the parser's build program searching
    only, 225 s over its twenty questions, 57.9e9 entries and 3.9 GB; asked to fill a file
    elsewhere, side by side with it, 435 s, 112.2e9 and 10.5 GB, the file written byte
    for byte the tree's — some 20 seconds a megabyte of text for the writing and the one
    replay, and no worse for the lexer's two proofs of 6.2 and 4.4 MB (its row's run
    1,113 s asked to fill, its search 874). A figure first read as "past linear" —
    2.2 MB written
    in 147 s — was the machine's load that hour.
  - KNOWN AND LEFT: CI's sweep, replaying, does not show that the walk still FINDS a
    claim's proofs — `V3_CLAIM_WAY=find test/claim_build.sh` does, which CI runs where the
    toolchain, the walk or its prover changed (Build and gates, "THE SWEEP ASKED TO FIND"),
    and the tests of the walk itself still search; the kept text holds nothing
    shared and a claim's names constants in full — 28 MB in the tree, under 1 MB
    compressed —; a fill holds two to three times the memory of its search, the text of
    a large term built whole before it is run; a change of a definition that every tie's
    statement reaches leaves every kept proof unread, and they are filled again by one
    command, at the cost of the search.
- **A PIECE AT ANY PLACE IS BROUGHT TO THE FRONT BY ONE LEMMA, and a proof that
  rearranges a description is a composition with nothing written out** (2026-12-21;
  `LAW.md` §6, 59). The parser's descriptions have up to fifteen pieces, and the library
  had a lemma for each place a piece can stand at, two to twenty, a walk picking the one
  of the place; the proofs of those, and of the frames' and nodes' lemmas in
  `examples/flat/cst_own.shard`, had been expanded from a pattern by a script in the
  session that made them — 4,281 lines, against the owner's word on such scripts — and
  were put to the owner as a missing means. A trial before any building showed what was
  missing and what was not.
  - CHOSEN, for the walk: ONE lemma, `own_pick_at lo hi m xs p R`, from
    `(own lo hi m (stars xs (star p R)))` to `(own lo hi m (star p (stars xs R)))`, where
    `stars xs R` is the pieces of a LIST in a row before R, a definition by the list that
    the checker unfolds to the stars a claim writes (`v3/compile/lib/own.shard`, 25 lines
    with its proof by induction on the list). A kit's row names that one lemma where it
    named a list of them, and the walk states the same fact as before and proves it by the
    lemma applied to the pieces before the place, built as a list term
    (`v3/compile/pieces.shard` `tw_pick_by`). No place is past reach. Measured on the two
    build programs that move the most pieces, a lemma a place against the one lemma, the
    same binaries otherwise: `own` 2.92 → 2.89 thousand million function entries, the
    parser's twenty ties 62.84 → 62.02 (1.3 % less), every tie filled and what each build
    prints the same but the count of declarations.
  - CHOSEN, for a proof by hand: the library's lemmas that such a proof composes take
    their descriptions as IMPLICIT binders, a lemma that takes a function has a form with
    the FACT FIRST (`own_map`, `own_as`: a script's blocks run in order, and a function's
    block before the fact's leaves the description unknown — `witness_open`), and the
    lemmas of a grouping are stated of a range's description as well as under it
    (`own_flat3` …). So written, `oframes_parts` is 16 lines of proof where it was 206,
    and the twenty-seven proofs a script had expanded are rewritten by hand, 1,782 lines
    of proof to 214 on some 220 lines of lemmas added once; a definition in a piece's place — a frame's six words, a node's
    five, a list's first node — unfolds under an implicit lemma and wants no lemma of its
    own. The lemmas by place that proofs by hand still call, the second to the seventh,
    stay.
  - Three things the rewriting met, each the elaborator's: a term whose implicit argument
    only the GOAL fixes is given by `apply`, which meets the goal first, where `exact`
    reads the arguments first and leaves it unknown; a `rw` inside a block of an `apply`
    that still holds an unknown is refused (`rw_motive`: `OPEN.md` §1), so the rewritten
    fact is stated by a `have` before the lemma is applied; and an existing call that
    writes every argument of a lemma whose binders became implicit is marked `@`.
  - Not chosen: the walk composing the move from two lemmas a place (`star_swap` under
    `star_mono_r`), which takes the lemmas by place away and pays some four steps for each
    place passed; the one lemma costs what a lemma by place did.
  - Not chosen: A RECORD OF SEVERAL WORDS HELD AS ONE PIECE through its stores, a frame's
    six words `(frame6 … a)` never opened. Tried on a record of two words with the three
    lemmas a store into its second word asks for in the kit — the word mapped, the memory
    changed inside the range only, the record with the word stored —: the store is
    walked, and the fact is not carried over it, since a store finds a word's piece by
    its address as written and the record stands at another; the tie is left open at one
    store. It would take the store's carry applying a kit's lemma forward, as a lemma
    that opens a piece is applied, and three lemmas a field for each record. What it
    would buy is fewer pieces a description, a matter of a walk's cost and not of what
    can be proven: not measured, not built.
  - Not chosen: a build that proves a claim's lemma about pieces which is no tie. A walk
    has no rule for such a statement and leaves it at once; reading two flat descriptions
    against each other would be a few lines, and the lemmas in question unfold a
    definition and take hidden words and facts apart, which is a prover of its own. With
    such a proof six to sixteen lines by hand, nothing asks for it.

- **THE SLICE'S MEMORY IS SIZED FROM THE INPUT AND EVERY ALLOTMENT IS CHECKED; a builder
  that tests its room is tied by a relation with no count** (2026-12-21; `LAW.md` §6, 57:
  the owner's choice among three). TURNED DOWN there: one request sized by a bound proven
  by hand, as the lexer's (`built` with its count, a room a hypothesis of every tie, a
  file of width lemmas for the program) — the program never fails for memory, and the
  bound is a proof by hand for each program —; and memory that grows as it fills, for
  this slice — the same theorem, each tie restated to let the mapped ranges change.
  BUILT of the choice, for the text the flat printer makes: the push tests the mark
  against the handle's address and ends the process with 75 where a store's eight bytes
  do not fit, else ends in the allotting library's push; that push's room is read off the
  test (`lib/heap_f.shard` `room8_tested`); and since nothing counts what was handed out,
  the relation of a builder so made is `made`, `built` without the count, with its rules
  of a call, of a call that may nest and of a tail call. No tie of the printer has a
  hypothesis of room. The agent's choices inside it, said to the owner as made "unless
  you object" and answered by no word: THE DEPTH — the printer's ties are within a depth,
  for a tree no deeper (ruling 38: a proven bound), and the bound is made true where the
  tree is BUILT: the parser's code opens a frame only under a limit of a thousand open at
  once and ends with 75 past it, each frame holding how many stand from it down (a count
  kept beside the loop would not do: a node pushed through quotes closes their frames
  inside a callee); one status, 75, for no room for a block, no room for a byte and too
  deep. *Why the limit is where the tree is built and not a test at each nesting call*:
  ruling 38 turned the test at a call down, and the entry does not know a tree's depth
  before it is parsed.
- **A FILE'S FORM FOR A PROGRAM THAT MAY END EARLY TAKES A DEPTH, and the form of no depth
  is its depth 0** (2026-12-21). The slice's program both ends early — memory, the limit
  on open frames — and calls a function that calls itself and goes on, and
  `x86/file_or.shard` had no form with both. *Chosen*: the one theorem generalized —
  `fn_gives_or` takes the depth an entry's tie is within, `file_ends_deep_or` states the
  stack as `x86/file.shard` `file_ends_deep` does, and `file_ends_as_or` is its depth 0,
  as `file_ends_as` is of `file_ends_deep`. *Turned down*: a fourth form beside the three
  with a proof of its own, 280 lines said twice. The two programs on the old form, `show`
  and `lex`, went through with their claims as they stood (106 and 183 checks). No
  program states the new form yet.
- **CODE IS RUN AGAINST ITS MEANING BY AN ENGINE BEFORE ITS TIES ARE PROVEN**
  (2026-12-21; `v3/compile/test/flat_code.shard`). The intermediate machine's run is a
  function, so an ordinary program runs a module's code on a memory it lays out and
  compares what is left with what the meaning's functions give. Built for the slice's
  three modules — the lexer's loop, the parser, the flat printer —, the tree read back
  from its blocks by the test's own reader, so that what the flat text does not show (a
  blank line, a comment's kind) is compared too. *Why*: a wrong store in hand-written
  code was found only by a tie left open, minutes into a build, with a goal to read; here
  it is a line of two texts in seconds. The parser's sixteen functions and the printer's
  four agreed with the formatter on 723 sources at the first run; two faults planted in
  the parser were each shown. *What it is not*: a proof — nothing rests on it, and a file
  is written of a theorem as before (`LAW.md` §6, 40) —, nor fast: the memory is a list
  of stores, so it is run on small sources. The precedent is the first program's run of
  the pass's code against the intermediate machine (`test/calls/calls_cases_main.shard`).
- **THE FLAT PRINTER IS TIED OVER A TREE THAT STANDS; what the walk wanted for a type that
  holds a list of itself** (2026-12-21; the second step of the slice of `LAW.md` §6, 56).
  The layout is by hand for this one type (`examples/flat/cst_at.shard`), as the lexer's
  records' first was: a node five words, a list linked through its nodes. *Chosen in it*:
  ONE definition of "a list stands", by a measure, with the node's case inside it — a
  `def` cannot call a `def` that calls it back —; the kinds' differences as three
  functions of a node, so that a block's, a load's and a keep's lemmas are stated once;
  and, for what a search reads, a lemma FOR EACH KIND beside the general one, whose bytes
  are a variable with an equation as a premise — the unifier does not find the node of
  `(cn_bytes ?n)` from its bytes, and the instances keep a walk's terms free of an
  unreduced `(cn_bytes (CStr s))`. FOUND IN TYING IT, each a line a later tree will meet:
  a keep stated with `same_outside` wants the lemma from `changed_in` among the keeps,
  and one over the allotting library's `grown` wants nothing; a keep carries a hypothesis
  and is NOT tried on a premise, so a word loaded before an allotment and used after
  wants a lemma of its own (`nds_next_g`); `tie_rules_fail` has no place for a library's
  rule of a call that may nest, and a kit puts a pair of that key in front of the table;
  and — the one change of the walk — a split by cases of a type whose recursor has
  several motives handed the `cases` step a name too many (`walk.shard` `tw_motives`).
  *Not chosen*: a layout by description for nested types, proven once for every type
  (`lib/shape.shard`'s way) — it waits for a second such tree —; the walk's own induction
  on a nested type, which nothing here needs: the induction is on the depth. MEASURED:
  six theorems filled in 80 s, each linked on no parameter; four of the six at the first
  run; a wrong byte planted in the node's code leaves its tie open.
- **FUNCTIONS THAT CALL EACH OTHER ARE TIED BY AN INDUCTION ON A BOUND, the one's tie from
  the other's as a hypothesis; a case that cannot be is closed by a lemma of `False`**
  (2026-12-21; the first step of the slice of `LAW.md` §6, 56). The pass compiled a cycle
  already, where the call of the later function is one that may nest (ruling 38's build:
  `x86/pass.shard`'s table of all a module's functions, `x86/module.shard` `wmodule_deep`).
  What no program had was a cycle's TIES: a walk's induction hands a function its own tie
  for the smaller value and nobody else's. BUILT (`examples/duo`, two functions by a measure
  in the meaning): each is tied WITHIN A DEPTH D FOR EVERY VALUE NO DEEPER THAN D; the one
  called at no cost of depth is tied from the other's tie AS A HYPOTHESIS of its theorem;
  the other by induction on D, its call that may nest closed by the first theorem at the
  depth below, that theorem's hypothesis the induction's. A kill-test before any change:
  the walk as it stood filled both but for ONE case, the induction's zero case of a value
  with a part — a list with an element, no longer than 0 —, which no walk of the code
  closes (the call has no run at the depth 0). So ONE CHANGE OF THE WALK, which names no
  library (`walk.shard` `tw_cannot_be`): at the last case of a claim's splits, where the
  kit holds a lemma that concludes `False`, the case's goal is taken from `False`
  (`False.elim`) and `False` handed to the one door; a kit with no lemma of `False` is asked nothing, so no program
  that stood takes the path. `num.shard` has the lemmas such a kit names. *Chosen because*
  it is the least that ties a cycle: no new form of a claim, no theorem a build makes that
  an author did not state, and the two ways a callee's tie was already found — a
  hypothesis, a cited theorem with premises — carry it. *Its reach, and what was not
  chosen*: the scheme asks for ONE function that every cycle of the group passes through;
  a group with no such function wants its ties proven by one induction together — the
  nested recursor's motive for each type, or a strong induction on the meaning's own
  measure, the callee's tie at a smaller measure closed by the meaning's descent facts —,
  a build that proves several of a claim's theorems at once: not built, not designed
  (`OPEN.md` §3). Two refusals of the toolchain shaped its first form and are mended — an
  `apply` of `False.elim` where the target is a `forall`, as a tie is under its definition,
  and the `n` of `(Nat.succ n)` not found in a numeral —: a lemma of `False` at each head a
  tie has and a depth written `(- 1000 1)` stood in for them and are gone
  (`num.shard` `below_succ`: the depth is the numeral).
  MEASURED: `duo`'s seven theorems filled and linked in 69 s, its file 1,538 bytes, K's
  word; on the processor a text of 999 bytes, 500 levels of the call, and a thousand
  refused with 75; a wrong constant planted in the second function leaves its tie open and
  no file is written. The agent's choices, none put to the owner: the form of the
  induction, the lemma of `False` as the way a case is dismissed, the names.
- **THE SIX MODULES OF THE EARLIER FORM ARE RETIRED** (2026-12-20; `LAW.md` §6, 51). Gone
  from the tree: `examples/dot`, `sqdiff`, `gap`, `addto`, `both` and `total` — each a
  module behind a view that published a low form, their files linked by hand —, their seven
  tests, and what only they used: `lo.shard` (a low form's reads and writes with their
  evidence, and `ans_on`, the answer where evidence exists), `lib/two.shard` and
  `lib/upd.shard` (the answer at a seam for two buffers read, and for two of which the
  first is written), `lib/sample.shard`, and four lemmas of `stretch.shard`. *Why*: the
  seam's statement of ruling 50 takes an answer at the ranges of the moment; every claim a
  build proves went through it as it stood, and these did not; the port was hours of proof
  by hand over some twenty-five files with a choice in it — the hand-written `dot`'s
  contract in the model asks that its buffers lie in the ranges a process was started
  with, and the seam lets a caller hand it one in memory the kernel granted: restate the
  model's contract, or take the old answers at the starting ranges alone, which is not the
  form the pass's theorem asks of a callee. Turned down: that port; and files kept in the
  tree that no test loads. WHAT WENT WITH THEM, which nothing else in the tree shows:
  hand-written code other than the system call's met through the seam's statement, and one
  caller linked in one file with hand-written instructions and in another with the
  compiled module; a writer's view in the earlier form, with the law of what is left alone
  and the evidence handed up a chain of callers; a module that keeps a low form;
  `COMPILE.md` §8's second program as it is stated there, a sum of products over two
  buffers from its definition over lists — said to the owner after the answer, not before;
  and the link from the command line at the size of a program on the bootstrap, the
  feature itself held by the loader's pins (`view_link` and its three variants,
  `view_evidence`, `view_evidence_differs`), `toolchain_check.sh` and `kept_test.sh`. The
  entries of this document that name those files record what was chosen and measured in
  that form, and their reasons stand for whoever builds hand-written code at a seam or a
  writer's view again; the files are at commit `04b80f5f`. Kept: the model's own trial
  (`v3/models/x86/buffers*.shard`: three contracts and their file's theorem), `calls` and
  `argsum`, ported to the seam as it is, and `x86/seam_laws.shard` `realizes_sub`, the law
  by which a contract of another form meets the statement, with no use. Edited with it by
  agreement with the main session, whose files they are: two names out of `v3/test.sh`'s
  order list, and seven rows and a name out of `docs/KERNEL.md`.

## Proofs and automation

- ★ A proof block is a certificate: a step is a function of its node and the goal, replay searches
  nothing; not tactics that read an ambient lemma set — an entry carries its rules.
- ★ `auto` delegates: the build replays the block in the machine-owned sidecar `FILE.auto.shard`
  and only `prove` searches; not search at build — a missing or stale entry is `PENDING`.
- A sidecar entry is keyed `(req S D P E)`: statement, cited declarations' identities, policy,
  environment; not the statement's hash alone — a cited body can change under its name.
- ★ THE KEY'S POLICY PART IS THE AXIOMS A FILE TRUSTS, AND NO PARAMETER A FILE CAN SEE
  (`loader.shard` `req_ctx`; `LANGUAGE.md`, the key's table; pin `auto_param_seen`). As
  first built it was also the NAMES of every parameter the file could see when the theorem
  was read — each function and requirement of every view in its closure, each descent
  obligation of every measured function above it, used or not. So one more `sig` in a view
  staled every stored proof of every file that could see the view: all 249 proofs the
  compile step keeps were `kept_missing` the day a library file they import came to hold a
  string literal, their statements unchanged; a toolchain module that gained a measured
  function staled the sidecars above it; an entry's key turned on where in its file the
  theorem stood; and a library file was shaped round it (`v3/std/bytes.shard`, which
  imported no module so that the proof libraries above it saw no view). The owner, to whom
  it was put before the rest of the text port — the port adds functions to the text
  module's view, and lists are the next module, which every proof library sees —:
  "Agreed, start with the stored-prood key mend and missing text functions." (a bare
  assent to a recommendation: a checkpoint). Chosen because the names added nothing a
  check rests on: a parameter the STATEMENT cites is in the key already, by its name in
  the statement's hash and by its identity in the walk of what the statement reaches; the
  block is replayed and K checks the term whatever the key says, and the assumption policy
  is asked at every acceptance (rule 20). What is given up: where a parameter that only
  the PROOF cites goes or is restated, the entry is no longer `auto_stale policy`,
  pending: its block is replayed and refused, a read error of the file and a
  `kept_refused` of a build — as a lemma restated has always broken a script that cites
  it. Not the parameters the statement REACHES as the policy part: that says twice what
  the statement and its deps say. Not the parameters the PROOF cites: the key is of the
  question, made before any proof is read, and a kept proof is found by it.
  THE CHANGE STALED EVERY ENTRY MADE UNDER THE OLD FORM where a parameter was in sight,
  279 of the tree's 362, once; and a tool asked to write proofs now RUNS THE ENTRY IT
  HOLDS FIRST: `prove` replays the block the sidecar has under the proof's name whatever
  its key (the view's `proving_held`), and keeps it under the present key where it closes
  the goal — a re-key, the text the same and nothing searched —, as it already did for an
  entry of an older schema; it looks for a script only where there is no entry or the
  entry no longer runs. Not a search for each stale entry, which `prove` made before: what
  is found would turn on the engine of the day, where the stored block is a certificate
  that needs only K's word again (rule 14). Not a tool that rewrites the numbers in the
  files: a generated file is written by the run that checked what it holds. A build tries
  no stale entry, as before: it reports it.
- ★ A new tactic is an ordinary `fn` over text (the goal in as one form, steps out), named by
  `(auto (tactic M.FN))` and replayed before acceptance; not a metaprogram over `Expr`.
- Where the unifier solves `?m x… := v` by abstracting the locals x… from v, every
  metavariable still open in v that could yet be given those locals is raised over them
  first: a new one, closed over them, applied to them in the old one's place
  (`unify.shard` `raised`; Lean's `elimMVarDeps`). Not left as it was: the value then kept
  the locals of one opening of a goal once the open one was settled, and a sibling goal,
  which opens the same binders under locals of its own, was refused for it — a rule applied
  by name with a word left to unification, the word settled in the first premise's block and
  read in the second (pin `by_witness_scope`; found by the first linked prover's tests).
  And not refused, as a binder that closes refuses what was left open under it
  (`mc_drop_fvars`): there the local is gone, here it is in scope still and the value may
  rightly depend on it — as a function of it. A step that closes what it leaves open over
  its context (`tactic.shard` `witness_close`) leaves a witness that is open already as it
  is; it closed an outer step's a second time.
- The metavariables still open are listed apart in the unifier's state, newest first, and
  the two passes that ask every UNASSIGNED one something walk that list: a binder that
  closes, which takes its locals from their telescopes (`unify.shard` `mc_drop_fvars`,
  at each `el_close`), and a term's end, which gives an instance its table's term
  (`elab.shard` `el_solve_instances`, at each `el_finish`). An assignment is never taken
  back, so each pass first drops from the list what was assigned since it was last gone
  through (`mc_settle_open`); what a pass does to an unassigned one is as it was. Not a
  walk over every metavariable the state ever made (`mc_ids`), as both were: reading a
  term of M unknowns then cost M lookups at each of its binders and types, the square of
  its size, and a proof written out as text — what `term_source` gives and a sidecar
  keeps — replayed in 20 s where K accepts the term in 0.2 (Measured; found by the compile
  session's profile of a tie's text). Not a walk that stops at the first metavariable older
  than the scope a binder closes: a local's id and a metavariable's are of two counters,
  so the state would hold, for each local, the count it was opened at; and an outer binder
  would still meet every unknown made under it, assigned or not. And not the locals left in
  the telescopes with the test made where a telescope is read: the same locals are closed
  more than once and stay in use between — a function's value and then its type
  (`elab.shard`), a goal's context while its hypotheses are still open (`tactic.shard`) —,
  so whether a local is out of scope turns on which metavariable asks and when it was
  made. `mc_ids` stays for the one reader
  that wants every goal made, assigned or not (`source.shard` `src_goals`).
- `apply` of a lemma whose conclusion has no fixed head — a variable the lemma binds, an
  unknown: `False.elim` — tries each count of binders from the one the two arities give up
  to all of them, and takes the first at which the conclusion unifies with the target
  (`tactic.shard` `apply_opened`; Lean's `apply` tries the same range); not that one count
  alone, at which `False -> ?C` stood against a target that is a `forall`, or a `def` of
  one, and was refused where the unknown takes the target whole (pin
  `apply_open_conclusion`). A lemma of a fixed head is tried at the one count as before,
  so nothing that was refused there costs a second try. Found by the compile step, which
  had stated a lemma `False -> tie` at each head a tie has.
- A numeral that stands against `Nat.succ x` in the unifier is the successor of the numeral
  before it, so x meets that numeral — `Nat.succ ?n` against 1000 gives ?n its 999, as
  Lean's unifier does (`unify.shard` `lit_as_succ`, where the two sides are taken to head
  normal form: K's leaves a numeral as it is); not refused, which made a hypothesis at a
  numeral bound unusable for a lemma stated at `(Nat.succ n)` unless the bound was known
  before the step (pin `unify_succ_numeral`). K holds the two spellings of the number one,
  and checks the term the step builds as it checks any. Found by the compile step, which
  had written a depth as `(- 1000 1)`.
- Whether a premise an `apply` or a `rw` leaves open is a proposition — a goal — or a value to
  be found is K's answer where K can type the premise's type, and where it cannot, because
  the type holds a metavariable K would have to look into (`(K m)` as a binder's type, K a
  predicate left to unification), the sort is read without K: under the binders, the
  conclusion's, by the unifier's light walk (`tactic.shard` `premise_is_prop`). Not K's
  answer alone, with "cannot say" read as "a value": such a premise was closed as a witness
  and the step opened no goal for it — every rule with a callee's postcondition, in the
  first linked prover (pin `by_premise_unknown`).
- A goal that is opened has its hypotheses in scope and no other name (`tactic.shard`
  `tac_open`, over `scope.shard` `cx_unbound`); not also what every earlier opening bound. A
  goal is closed over its context, so the older names were other openings' locals, which
  nothing in the goal can mention; kept, they were copied into the telescope of every
  metavariable made afterwards and walked at each scope check. A step opens its goal anew, so
  a proof paid by its steps times its hypotheses, and a prover carrying one state through a
  search by every goal it had opened (the compile step's first prover: 11 ms a refused
  `apply` after 400 openings, nothing measurable after none). Measured on the dev box, idle:
  the loader pins' test 93 s before, 62 s after; the checked load of the loader's own closure
  223 s both — its proofs are a few steps each.
- A solved unknown that stands applied to arguments is replaced by its value applied where
  the value is a function (`unify.shard` `inst_beta`, in `inst_mvars`; Lean's
  `instantiateMVars`: `f.betaRev args` where f was a metavariable and is a lambda); not by
  the value in the head's place with the application left around it. A value found for an
  unknown of a goal is held as a function of the goal's locals (`?m := ?W ctx`,
  `?W := fun ctx => v`), so every place it was used read `((fun ctx => v) ctx)`, the types of
  the whole context written out: in the goals a prover is handed, in the text of refusals,
  in the terms K checks. A premise whose sibling had settled the middle term of `Nat.le_trans`
  was `(<= ((fun ((a_1 Nat) (b_1 Nat) (c_1 Nat) (h1_1 (<= a_1 b_1)) (h2_1 (<= b_1 c_1))) b_1) a b c h1 h2) c)`
  and is `(<= b c)`. Reported with a profile by the `compiler` session: an open goal of its
  prover printed to tens of kilobytes, and a refused `apply` cost about 30 ms, most of it
  the building of its message. An unknown solved to an unknown is followed to its value
  (`mc_solved`).
- A search for programs and data is a tool beside the build (`find`, `v3/search/`), as `prove` is
  for proofs, with a machine of its own that reads `ev.shard`'s linked program and stops where a
  run reads something undecided; not unknowns carried by `ev` itself — the canonical evaluator
  stays the one that decides what a program does, and every answer is replayed under it before it
  is printed. What is found is printed as source text; no tool writes a source file. (Built
  2026-11-26 under "I think this should be good to push and implement": both choices were leans
  given without the owner's reasons — checkpoints.)
- What a search finds is a value: for code a source tree, for a goal's unknown the value
  itself (`Val`) with its type; not text, which the search's own writer of sidecars parsed
  again (`owner_pairs`) and any other caller would have. Supersedes "printed as source text"
  above for the library; the command still prints, by the one writer of text.
- The search is a library (`v3/meta/finder.shard`: a problem asked of a loaded program, the
  answer a value) and `find` the command over it; with `--write` what was found for the holes of
  functions' bodies goes to their files' sidecars (`LAW.md` §6, 30, the owner's ruling with its
  reason). Not written: a function named by `--hole` — it has no blank in a source file to stand
  in; its definition is printed for its author to place.
- A goal of the search may call functions its ASKER answers (told functions: `finder.shard`
  `ask_telling`, `find_told`; `narrow.shard` `SAsk`), for a judge the asker holds compiled where
  the goal is the outline of what is judged; not the judge written in the goal — the machine runs
  one two to three hundred times slower than the judge compiled (`v3/search/README.md`), and no
  value of the toolchain's stands in it —, and not the search calling a function it is handed:
  the caller drives (`META.md` §3, rule 3), the search answers with the call and itself in hand
  and goes on when told. The search keeps no table of answers — a round asks again what the
  rounds before it asked, and the asker keeps what it answered —; a run keeps what it was told,
  and the replay under `ev` is answered from that, so `found` there claims `ev`'s yes given the
  asker's answers, and what the answers stand for is the asker's to have checked: `findproof`
  hands its proof to K. In the view it is six calls over two opaque values (`search_ground`, a
  program linked once; `search_start`, `search_asks`, `search_told`, `search_found`,
  `search_lines`; `META.md` §4.6): a search of a goal's values, by names, for the consumer
  that asks; not `META.md`'s sketch of `search` over `Ask` and `FindRes` — the answer with
  code, which nothing outside the toolchain asks for. Three of the six are programs alone
  (`search_ground`, `search_start`, `search_told`: the search's library has no definitions), so
  nothing of a client is proved through those. The compile step's walk asks it in every
  build (below, "THE WALK'S SIDE GOALS ARE THE SEARCH'S") — the judge's ways and depth are
  `judge.shard`'s ("the ways under the search's control"), and the walk asks for one round,
  depth first, over an outline that takes a way or skips to the next: the first way that
  goes through is the one taken. Not the smallest
  path first, which the search does by default: asked so, it applied every way of every state
  on the way to a path, and a tie with many premises, each closed by more than one fact, was
  left open by it where one round, depth first, filled it
  (six of the eighteen questions the lexer's build then had). So a search has a FIRST size
  bound beside its last (`Ask.first`, `--first`, the view's `search_start`). (Built 2026-12-13 on "start on the outline search with the compiled judge"
  and, the switch, on "commit and add the switch on this branch"; the view's calls on the main
  session's word that neither file was in hand; every choice in this entry is the builder's
  and none was put to the owner one by one: checkpoints.) REOPENED by the owner 2026-12-22,
  with a reason: "The compiled judge sounds like it was a mistake. Having the process that
  runs the whole task be compiled sounds like something I would have approved -- so I may
  have misunderstood the proposal. That evaluation being originally slow is part of the
  general shard execution tax we pay everywhere right now, and is something that we can
  expect to get better." The words assented to, "the outline search with the compiled
  judge", were the builder's, and meant a judge OUTSIDE the search's machine, which the
  search cannot see into and asks by numbers. What the owner had taken them for, in their
  words: "The program that runs the search process should be compiled, but obviously the
  code it evaluates at runtime is interpreted in some form by that process. I don't think I
  ever described the subject code that we explore in a white-box manner as compiled." The
  builder's reading of that: the judge is to be subject code the search's machine runs,
  and that machine's speed a cost to be paid down. What that judge is, put to the owner as
  two forms — A, "Proof actions written in shard for the search (apply a lemma, rewrite,
  split a case), which the engine explores white-box. The real elaborator and checker then
  replay whatever it finds."; B, the toolchain's own elaborator loaded as subject code,
  which the machine cannot do today (it makes no host call, and a proof state the compiled
  toolchain made cannot be handed into it) —: "A is the intent I have been trying to push
  for the whole time. Go ahead with the proposal." (Given with its reason: the direction
  stands until the owner reopens it — `LAW.md` §6, 65, with the order of work the owner
  then agreed: small proofs and `auto` first, the compile step last, this entry's judge
  and `prove`'s ladder each kept until a checker run by the search passes a stated test.
  The judge outside the machine is what every search for a proof in a build runs until
  then.)
- A walk's search leaves out two kinds of work, and finds what it found (`v3/compile/keys.shard`,
  "a premise no application settles"; `judge.shard`, "a goal that stands alone"). WHERE NO LEVEL IS LEFT for
  a premise, a lemma that must leave one is not applied: an application there is thrown away
  whatever it leaves, and it was made all the same — unified, and often refused only after
  the unifier had computed both sides. A lemma must leave a premise where it has a binder
  written out whose type is a proposition and which nothing after it names: no unification
  settles that binder, and `apply` opens it wherever the target has fewer binders than the
  lemma has from it on (`v3/meta/tactic.shard` `apply_checked`). Read once a lemma where a
  walk's kit is keyed, the binder's sort asked of the checker; a sort it does not answer as
  written leaves the lemma tried as before. Not of a hypothesis: its type would be read at
  every goal, and what the hypotheses cost there is refusals. A GOAL WITH NO UNKNOWN in its
  target or in a hypothesis's type is closed alone: the goals after it go on from its first
  proof and no other proof of it is looked for where they fail — no proof of it settles an
  unknown of theirs —, and where it fails it is kept with its depth and not searched again in
  that search at that depth or a lesser one. Two goals are compared with a hypothesis of the
  one standing where the same hypothesis of the other stands, since each opening of a goal
  gives its hypotheses locals of its own. Not a goal that holds an unknown: whether it closes
  turns on what the goals around it take the unknown for. Not kept from one search to the
  next — one settling of a test, one premise of a rule —: the next has another hypothesis.
  What is found is the first path the search found before, by the same steps; a search
  takes fewer on the way, so one that ran out of its count may now end, and none that ended
  now runs out. The first is of what is tried on a goal; the second is the judge's, in the
  form of one way of a state (below, "ONE WAY OF A STATE").
  Not built beside them, each put to the owner as an option that CHANGES what is tried: a
  lemma or a hypothesis refused as it is written, before the unifier runs — it would refuse
  one that fits only after a definition is unfolded (`OPEN.md` §1) —; a test of a meaning
  that failed in a branch not tried again in the branches under it — a hypothesis added
  there could settle it. (2026-12-14, on "Commit the measurement edits, and continue with
  option A from walk.shard", option A as put to the owner: "Two exact prunings in the
  solver's steps: at the last depth, skip a lemma that must leave premises; within one
  attempt, do not search a failed goal twice". That a goal is closed alone with no way back
  into it, which the second needs to know a failure for the goal's own, is the builder's and
  was not put to the owner: a checkpoint. Measured in "Measured".)
- Two more kinds of work a walk's search leaves out, and one door for every goal a walk
  does not walk (`v3/compile/judge.shard`, "a
  goal computation refutes"; `keys.shard`, "a premise no fact closes"; `walk.shard`, "the
  one door"). NO FACT IS TRIED
  ON AN EQUATION OF TWO DIFFERENT NUMERALS: a goal with no local and no unknown in it whose
  two sides compute to different natural-number numerals. Every lemma that concludes of a
  word's number was applied to such a goal, and the premises of each that went through
  were searched. `rfl` is tried as before. Not exact as the two above are: where a goal's
  hypotheses contradict each other such a goal has a proof by them, and no fact is tried
  for it; no build of the tree is moved. A LEMMA WITH A PREMISE ONLY A FACT CLOSES is not
  applied where no hypothesis of the goal and no lemma of the kit has that premise's key: a
  sure premise (above) whose statement is a constant applied, and no equation, comparison
  or denial — which a computation may close — and no fact that is read. Its goal has the
  hypotheses of the goal the lemma was applied to and is closed by a fact whose key fits or
  not at all, so the application is thrown away whatever else it leaves; nothing is found
  or missed. The premise's key is read AS ITS GOAL WILL HAVE IT — the premise, closed over
  the binders before it, made a goal and opened —, not off the lemma's statement: the
  toolchain states a goal in its one spelling (`v3/meta/spelling.shard`: `Ne a b` is
  `Not (= a b)`), and a key read off the statement left `Nat.pos_of_ne_zero` out where a
  hypothesis `(Not (= n 0))` closes its premise (the search's sixteen theorems,
  `v3/search/README.md`, lost one and showed it). Asked of a lemma's OWN premises alone.
  Not: whether the lemmas that conclude a premise have premises that close — the lemma of a
  program's entry whose premise another lemma of the entry concludes is tried as before —,
  since which of a lemma's premises an application opens turns on the binders its goal's
  statement unfolds to, which is known at the goal and not at the lemma. Both are of WHAT
  IS TRIED ON A GOAL (`tw_refuted`, `tw_fit_hyps`, `tw_fit_kit`), which the judge's ways and
  what settles a test read from the same functions. THE ONE DOOR: the premises of what
  settles a meaning's test, the file's facts and
  the cases of a fact of the meaning go to `tw_solve` as a rule's premises do, and so to the
  search. What settles a test — which
  hypothesis, which lemma that reads a comparison back — is the walk's choice, the first
  whose premises close, as a rule of a form is; its premises go through the door with one
  count of steps for all of them and the goals that failed alone kept from one to the
  next (`tw_solve_on`). (2026-12-20, on "Good, let's proceed with steps 1
  and 2", the steps as put to the owner: "Both prunings go into the shared list of what may
  be tried, not the solver's loop" and "Route the three bypasses through the one door".
  The second pruning was put as "a lemma is not applied where nothing in the tie could
  ever supply one of its premises" and is built narrower, as said above; that the first is
  applied where a test is settled too, and the door's form, are the builder's:
  checkpoints. Measured in "Measured".)
- A fact said as pieces is WAYS A SEARCH TAKES
  (`v3/compile/judge.shard` `tw_piece_ways`, `tw_way_step`, `tw_way_left`): the fact READ
  where a hypothesis describes the same range of the same memory; a piece MADE by a lemma
  of the kit where the goal wants one piece and any rest; else the goal CUT at the first
  piece it wants that no fact has — a cut's two goals at the goal's own level, eight of a
  search's count of steps. Not functions of a loop's own, each of which searched on from
  what it did, as the walk's own solver had them: a judge has no such way, a goal of
  the fact's head was searched there as any goal, and a build on the search left a
  program on such a library open — `own` six of seven questions, `thrice` ten of nineteen.
  Not the reader handed to the walk BY THE LIBRARY, as a function
  of the library's own — what the owner's default asks of such a mechanism (`LAW.md` §6,
  47: "should not be built as an assumption in the compiler when it can be reworked to be
  one of many libraries that do the same") —: tried and not possible as the toolchain
  stands. A function passed down makes every function it passes through a template — 72
  stand between a build program's entry and a goal's ways, in five files —, and the load
  that checks a build program's types refuses a template that calls itself with no
  measure, and templates that call each other with one; the reading that takes them
  checks no types (`LANGUAGE.md`, "Functions as arguments: templates"). And the walk
  cannot hand the goal back to its caller instead (`META.md` §3, rule 3), below a rule's
  premise: it is a recursion, not a value held at a call. So the library's are the names,
  a row of a kit, and the procedure is the walk's, as ruling 47 records it. What would
  lift it is the toolchain's and not asked for: a template that is a program alone under
  the load that checks types, or a view whose implementation the linking program chooses
  (ruling 42 leaves a second open). (2026-12-20, on "Agreed with the recommendation --
  let's proceed with that.", the recommendation as put to the owner: commit steps 1 and
  2; "Test first whether a library can hand the walk a procedure at all"; "Otherwise,
  re-express the reader as three ordinary moves in the shared list: read the fact, make a
  missing piece, split the goal in two. Nothing calls into the solver's loop."; and, at
  the step that deletes the solver's loop, the prover moved out of the compile system
  into a library of its own — "yours to decide then". A bare assent: checkpoints. The
  ways' form — a way's cost and the level of what it leaves read from the way — is the
  builder's.)
- A goal that stands alone is ONE WAY OF A STATE under the search (`v3/compile/judge.shard`
  `tw_j_alone`, `tw_judge_at`, `tw_hunt_from`). Where a state's first goal has no unknown in
  its target or in a hypothesis's type, the judge answers the outline that the state has one
  way, and that way's step is a search of the goal's own: the same outline asked of a judge
  whose one state is that goal, its ways the goal's own, on the count of steps and the
  failed goals of the judge that asked; begun and run to its end before the search that
  asked is answered, the state after being the goals left, on from the first proof found.
  So the search has no way back into such a goal; where none is found the goal is kept with
  its depth, unless the count ran out, and one kept is not searched again — in that search
  or in the next of the same question (`tw_solve_on`). Without it the search did a sixth
  more work on the lexer's build than a loop that closes such a goal alone and goes on
  (Measured). Not a
  fourth function the outline asks, nor a mark in a path: the outline is as it was
  (`outline.shard`) — that a goal is closed alone is what a judge's step does, and no shape
  of what is unknown. Not a loop of the walk's own called from the judge: the search inside
  is the search. Not the judge telling from the order it is asked in that a goal's ways
  are spent: the search inside says so, a path or none and the count left. A search begun
  and ended while another is held at a call is what a search as a value gives (`META.md`
  §3, rules 3 and 4); the view is as it was. What `findproof` prints of a search changed
  with it: a theorem's statement has no unknown, so its path is one step and the paths of
  the searches inside it are not printed; the judge's counts are its own with theirs — the
  ways applied and those that went through the numbers they were, the calls answered more
  (`v3/search/README.md`).
  (2026-12-21, on "agreed on all three -- proceed", the second of the three as put to the
  owner: "the search's side closes such a goal by a small search of its own, as a single
  move, and keeps the failures", with its test, "every output stays identical, and the
  lexer's extra work falls from 17.5 % to within 3 %. If it does not, I drop it and tell
  you." A bare assent: a checkpoint. That `findproof`'s printed path loses its steps was
  not put: a departure from "every output stays identical" for that program's own records
  of a search, reported with the build.)
- THE WALK'S SIDE GOALS ARE THE SEARCH'S, AND THE WALK HAS NO SOLVER OF ITS OWN
  (`v3/compile/walk.shard`, "the one door"; `claim_build.shard` `cb_start`,
  `lib_build.shard`): every session a build of the compile step starts — a claim's, a
  library's own check, the session that links — holds the outline's program, and each walk
  gives its side goals to the toolchain's search. A walk's context HOLDS its search
  (`TwCx`; `tie_cx` takes it), so there is no walk without one. Not a loop of the walk's
  own beside the search — the one the judge's ways and control were first read from —: the
  two took the same steps at the same work (Measured), and two copies of one control are
  kept in step by hand for nothing. It stood behind a switch, `--solver`, for one pipeline
  after the search became the default — the search had then run twelve of the sweep's
  twenty-nine programs, and a run with the switch would have told a claim at fault from
  the search —, and went when the whole sweep had passed on the search. Not the search
  behind a switch, off by default, as it stood while it cost a sixth more work on the
  lexer's build, until a goal that stands alone was one way of a state (above). WHERE A
  SEARCH CANNOT START — the outline's program is not in the session, or does not link — a
  question is left, `question N: LEFT OPEN — no search: WHY`, and the build fails as for
  any tie left open; nothing stands in for the search. A filled question's line reads
  `question N: filled by the walk`, as it did, so the tests that hold the line by its text
  stand unedited. `--search` and
  `--solver` are no switches: a word that begins `--` and is none is refused with the
  usage, before anything is built; `findproof` has no `--by`. (2026-12-21, on "yes commit,
  and go with your recommendation for step 4", the
  recommendation as put to the owner: "Flip, then delete (recommended). Make the search the
  default, with the solver kept behind a switch for one pipeline. Once the full sweep is
  green on the search, delete the solver's loop and move the prover out of the compile
  system into a library of its own under `v3/search/`." A bare assent to a recommendation:
  a checkpoint. The builder's, not put to the owner one by one: that a context holds its
  search and a question with none is left with why; what a question's line says; the
  refusal of an unknown switch.)
- THE WALK'S PROVER IS THREE FILES OF ITS OWN INSIDE THE COMPILE SYSTEM, each importing the
  one before: `v3/compile/keys.shard` (a fact's key, a kit's lemmas keyed, what is tried on
  a goal), `pieces.shard` (what a search does with a fact said as pieces) and `judge.shard`
  (the ways, and the judge the toolchain's search asks); `walk.shard` is the walk over them,
  with the rules' tables, the one door and what a walk itself does with such a fact. A move
  of text: no name changed, and a build prints what it printed at the count of function
  entries it had (Measured). Not a library under `v3/search/`, as the step that deletes the
  solver's loop was first put: three of the prover's ways know the compile step — the words
  of an intermediate-language expression read off the environment (`judge.shard`
  `tw_words`), a machine word's range handed to arithmetic (`tw_sums`), a memory's stores
  matched as written (`keys.shard` `tw_may`) —, and the first is taken at every level of a
  search: a kit's lemma of a load asks what the address's expression is (`lib/rep.shard`
  `str_load`, `lib/heap.shard` `heap_load`), so it is no step a walk could take before the
  door. A library is handed no procedure by its caller (above, "A fact said as pieces is
  WAYS A SEARCH TAKES"), so a prover outside the compile system would carry those ways, or
  take them as data — two of the three can be rows of a kit, the reader of an expression
  cannot —, or ask its caller for a goal's further ways by a protocol that rewrites the
  judge; and the one client that would use a prover without them is `findproof`, a test of
  the search. No design without a consumer (`LAW.md` §5). What the files give now: who
  works on the search reads 1,700 lines where the file was 3,450, and the compile session's
  edits — the rules' tables, the splits — stand in a file the search's do not. Not
  `prove.shard` for the third: `v3/tools/prove.shard` is the toolchain's. The three stand
  among the compile system's own files in the test that holds ruling 37's line
  (`compile/test/compile_file_test.sh`), and among the steps of a build that name no
  library. (2026-12-21, on "Go ahead with the commit. Option 1 looks
  reasonable for the next piece -- let's continue.", option 1 as put to the owner: "Files
  of its own inside `v3/compile/` (recommended). After the solver's loop is deleted (about
  240 lines), split `walk.shard` (3,450 lines) into the walk (about 1,550), the prover with
  its kit (about 1,100) and the pieces reader (about 700). No behaviour change; the test is
  identical output and work counts. `findproof` keeps importing the prover from the compile
  system." An assent to a recommendation: a checkpoint. The builder's departures from it as
  put, reported with the build: the split was made BEFORE the loop was deleted and before
  `compiler` was next merged into `main` — of that branch's edits one function,
  `tw_fresh`, stands in a file that moved —; a piece opened and
  a fact carried over a store stay in the walk's file, their one caller's, so the pieces'
  file is 475 lines and the walk's 1,948; and the prover is three files, its kit one of
  them, where two were named.)
- A SEARCH FOR A PROOF IS HELD BY ITS COUNTS, AND A BUILD'S COST IS MEASURED ON A BUILD
   (`v3/search/test/findproof.sh`, `cost.sh`). `findproof` runs once over 21 theorems — the
   search's own chains, the same kinds of work at hundreds and thousands of ways
   (`test/proofs/wide.shard`), eleven lemmas of the compile system stated again — and each
   is a line of `expected_proofs.txt`: K's verdict on the proof found, the search's, and
   the judge's counts (calls answered, ways applied, how many went through, states made).
   The counts are the search's work in its own units: they move with what a search tries
   and with its order, and with nothing else. Native only, beside the compile step's three
   under the same pass of CI's `native` job. Not the seconds or the function entries of
   that run, which move with every change of the toolchain. Not a theorem of middle COST in
   that set, which is what was to be built: a way applied to a small statement is cheap,
   and a kit's size does not show on one (Measured, "What a kit costs a small statement")
   — what a kit costs is what its lemmas that fit cost on a tie's goals. So the cost of a
   change is read on real builds, by `cost.sh`: a build program's run with the moment each
   line was written and the runtime's function entries, each question's seconds, the whole
   beside an earlier run's. Not the judge's counts printed by a build: a tally would be
   threaded through every function of the walk between its door and a question's end. A
   question's cost in function entries, which the runtime could say at each line written,
   is not built: `v3/kernel/rt.h` is the toolchain's. (Built 2026-12-21 on "Let's proceed
   with the original "What I would do next" scope and order you outlined", the first of
   that order as put: "Instrument first: put a mid-size cost case into `findproof`'s set and
   give it a gate." The departure, reported with the build: the cases of middle size are
   builds measured by a script, and the gate's new theorems are of middle size in ways
   applied, not in cost. Every choice here is the builder's: checkpoints.)
- LEMMAS OF SOME TIES ALONE: A MODULE'S KIT IS THE SCOPE, AND NO ROWS IN A BUILD PROGRAM.
   A lemma in a kit's list is tried on every goal of every tie its key fits, the ties of
   other functions' code among them: a third of the lexer's loop was lemmas of the code
   that writes its tokens out and of its entry (Measured, "The lexer's loop under parts of
   its kit"). What keeps a lemma from a tie it does not serve is the module — code whose
   proofs are costly stands behind a view with a build and a kit of its own
   (`v3/compile/examples/lex/lexer`, `examples/flat/parser`; `LAW.md` §6, 63), and the
   lemmas of the program around it are not in that kit. NOT ROWS IN A BUILD PROGRAM by
   which a list of lemmas serves named ties, `(kit_serves MODULE TIES LEMMAS)`, which
   were built (2026-12-21, on "Let's do 1 first", option 1 as put to the owner: "Explicit
   scopes (recommended). A program's build file says which proofs a group of lemmas
   serves; other proofs do not see them." An assent to a recommendation: a checkpoint)
   and took a fifth to a quarter off the lexer's build, the same lines printed (Measured,
   "Lemmas of some ties alone"): when the lexer's loop became a module no build program
   of the tree had a row, and the rows went with what served them alone — the refusal of
   a row that names a theorem its file does not ask, and the reading of a question's name
   off the forms a build hands in. No design without a consumer (`LAW.md` §5). (Taken
   out 2026-12-24 by the builder under that rule. That the rows had no caller was
   reported to the owner by the compile session and by the search's, and no word
   answered: the removal is the builder's, and cheap to reopen.) Within
   one claim every tie tries the whole kit still (`OPEN.md` §1). What was chosen in
   building the rows stands as reasons where a claim of many ties under one kit asks for
   them again: the rows in the build program and not a hint on the tie, `(kit NAME…)`
   over groups a build program names — a claim stays code, statement, split, `uses` and
   `open`, read without its build program, and the producers' brief is as it was —; not
   a tie that lists its lemmas by name, twenty to forty names a tie, most of them shared;
   a row names its tie, no group with a name; a row that names no theorem asked is
   refused before the file's first question, and not passed over in silence; a row's
   lemmas stand after the kit's own; the facts a build makes of a meaning take none; and
   a question's name is wanted from the view's call, which asks with a goal and hints
   and no name. Not the search's own doing: what it could leave out exactly, and that
   the order of a lemma's premises is not the cost, are in Measured ("The lexer's loop
   under parts of its kit").
- A MEANING'S TEST NO FACT SETTLES IS GIVEN TO ARITHMETIC, AND WHAT SETTLES A TEST STAYS THE
   WALK'S CHOICE (`v3/compile/walk.shard`, "a test the code did not make": `tw_settle_one`,
   `tw_summed`). In a branch of a test of the code, a test of the meaning is settled by a
   hypothesis or by a lemma that reads a comparison back — the walk's choice, their
   premises through the door (above, "THE ONE DOOR") —; where neither the test nor its
   denial is settled so, each is given to linear arithmetic over the goal's hypotheses, the
   test first: one certificate sought, outside a search and its count of steps. Not on the
   denial alone and only once the branch had learned an equation, as it stood: that gate
   spared a certificate sought at every test nothing settles — a search's work in every
   build, when every build searched —, and it left a meaning that tests what the tie's
   hypotheses decide and no instruction compares — a bound, a count not yet spent — with
   its `if` standing and its tie open; the reader of a whole file bounds its rounds by a
   list for it (`OPEN.md` §1). Without the gate the lexer's build is 0.24 % more work and
   prints the same lines (Measured), and a build replays what a find found
   (`LAW.md` §6, 62). NOT THE TEST HANDED TO THE SEARCH AS A GOAL, which is what "the walk's
   remaining choice under the search" was to be. Tried: the lemmas that read a comparison
   back set before the kit's, arithmetic a way of the goal, one call of the door. It found
   what is found in thirteen programs whose meanings test, at up to 1.4 % more work, and
   LOST the lexer's loop, left open after five times its time with tests of the byte
   unsettled — arithmetic, the last way of a goal inside a search's count of steps, had no
   turn —; and with arithmetic kept outside the search, as it is, it found everything at
   twice the lexer's work (Measured). A test of a meaning must mostly FAIL, and fast — some
   1,375 attempts in that loop when they were counted, of which 70 settled —, and a search
   tries every lemma of its list whose head fits: a test that is an equation of a local and
   a numeral has no head but `=` (`OPEN.md` §1, the row of the walk's search). So the
   eighteen lemmas stay a list of the test's own, tried by the walk, until a search no
   longer pays for every lemma a head lets it try. Not an equation PROVEN by arithmetic:
   `tw_sums` gives a comparison or a denial, and nothing asks for more. (2026-12-22. Put to
   the owner with the trial's figures as two recommendations — "Leave the walk's choice
   where it is" and "Lift the gate on arithmetic" —, then as the second of three pieces in
   an order, "The small walk change: arithmetic tried on any test in a program's meaning
   that nothing else settles": "Agreed, let's take those in that order." A bare assent to a
   recommendation: checkpoints, the merge not built among them. The builder's, not put to
   the owner one by one: the order — a fact before arithmetic, the test before its denial.)
- WHAT A SEARCH FINDS AGAIN OF WRITTEN PROOFS IS MEASURED, AND THE TWO FINDERS OF PROOFS STAY
   TWO (`v3/search/findproof.shard`, `--measure`; `v3/search/test/refound.sh`). The measure:
   a file read in the session that shows written proofs too (the view's `session_stating`),
   each theorem's statement asked of the search with the theorems of the same file before
   it as its lemmas, the latest first, at the walk's depth and count of steps; the question
   then answered as a build answers it (`theorem_counted`, its flag saying here that the
   SEARCH found a proof), so the written proof stands and nothing is closed by what was
   found. A path counts where the state it ends in holds a term for the goal (`goal_term`);
   K is not asked, which would take the search's proof in the written one's place. Not the
   lemmas a written proof cites, as the eleven of `test/proofs/lib/` have them by hand: the
   view shows a question's goal and hints and no script. Not every theorem in scope: a
   search pays for each lemma a head lets it try. The script runs a process a file — a file
   an earlier one imported is read as its import and asks nothing. WHAT IT SAYS: of the
   compile system's written lemmas a chaining search finds one in sixteen again, `prove`'s
   engine about as few, and the two mostly different ones (Measured). So ONE FINDER — the
   engine's rungs as ways of the judge, or lemma chaining as a rung of the engine, the
   fourth of the pieces first listed for the search — is not built: what it would be for,
   a library's lemmas left to `auto`, is a tenth reached by both together, and a way added
   to a search is tried on every goal its head fits (above, "A MEANING'S TEST NO FACT
   SETTLES IS GIVEN TO ARITHMETIC"; `OPEN.md` §3). (2026-12-22, the third of three pieces
   put to the owner in an order, "A measuring mode for the search's proof tool, as the
   first step of item 4": "Agreed, let's take those in that order." A bare assent: a
   checkpoint. That one finder is not built is the builder's reading of the measure, put
   to the owner with it and not ruled.)
- A PROOF IS LOOKED FOR BY A CHECKER WRITTEN IN SHARD THAT THE SEARCH RUNS — a trial beside
   the judge (`v3/search/proof/`, `v3/search/checker.shard`, `findproof --checker`;
   `LAW.md` §6, 65). The checker is subject code: the search's machine interprets it and
   holds every value it works on. THE UNKNOWN IS A TREE, at a goal a pick among the ways
   the checker lists for it over the proofs of what the way leaves; not the outline's path,
   a list, in which every later pick stands after every earlier one and nothing shows the
   machine which parts of a proof have nothing to do with each other. A PICK, taken or
   skipped, not a fact named by its number: a number is tried at every fact, a pick only at
   those the checker found to fit. The proofs under a way are Init's list, whose empty
   constructor the machine tries first where the checker reads a proof — one branch that
   answers no at once for each goal a way leaves —; not a list of the checker's own with
   the cell first: the part of an answer nothing read is closed by a type's first
   constructor, and an answer would carry trees nobody asked for. WHAT A PICK WAS IS SAID
   BY THE CHECKER (`check.shard` `resolved`, run by the evaluator on the proof found); not
   worked out again by the asking program, which would hold the list of a goal's ways a
   second time, compiled. THE PROOF IS RUN AGAIN by the steps the judge takes —
   a hypothesis by its place (`apply_term`), a lemma by its name (`goal_step`), the goals
   left the last first —, so that a proof is the judge's term for term where both find one,
   and a difference is the checker's to explain. THE TRANSLATION: a constant is its name,
   whatever its universes — the checker may then accept a match the toolchain refuses,
   which the replay would show and has not —; a binder of a fact is a variable where
   something after it names it and else a premise, by nothing but that — a binder nothing
   names whose type is no proposition becomes a premise no fact closes, and the fact leads
   nowhere —; a lemma's statement is made a goal and opened before it is read, since a
   goal is in the toolchain's one spelling and a lemma in Init's; a lemma is found by the
   name its author wrote, read in the proof state's scope. THE PROBLEM IS GIVEN AS A VALUE
   (the view's `search_given`: the goal's first arguments, each held to its parameter's
   type by a check of the value against the program's types before anything runs); not a
   module made in memory for each question, with the problem a function of no parameters:
   the checker's program is a session's of its own, linked once, and a question would link
   it again. That a session holds the checker's program is told by a search begun with a
   budget of one function entry: the view links what a goal reaches whether or not the
   session holds the goal. THE CHECKER'S FILES ARE PLAIN FILES outside the toolchain's
   directory, and no module behind a view: the machine runs their code, and nothing is
   proven against them (`LAW.md` §6, 64, is of the library). Its functions that recur
   through a table or call each other are programs with no definition — matching follows
   what a variable is bound to, and nothing states that the table has no cycle —, so
   nothing can be stated of the checker until they have measures; nobody asks. NOT IN A
   CHECKER, and not to be: a goal that failed kept from one branch to the next, and a goal
   that shares no unknown with the others proven once — each needs what subject code
   cannot keep, and is the machine's (`OPEN.md` §3). (2026-12-22, on "Agreed with both
   decisions, let's begin.", the first stage as put to the owner: "The trial. Adds files;
   changes nothing that exists. Plain terms, the four actions, the translation, the replay,
   and the checker as a second mode of `findproof`." Every choice in this entry is the
   builder's: checkpoints. Departures from the stage as put, reported with it: one call is
   added to the view and three files of the search's library changed for it, where "adds
   files" was said — the proposal named the call as a recommendation —; "introduce a
   binder" is no action a search picks: a goal's leading binders are introduced where it is
   made ready, as the judge does; and the measurement on a goal of the lexer's loop was made on every search of the lexer's
   build, by a probe outside the tree. Measured in "Measured".)
- A CHECKER'S PREMISE MAY BE QUANTIFIED, AND A GOAL CARRIES ITS OWN HYPOTHESES
   (`v3/search/proof/term.shard`, `fact.shard`, `check.shard`; `v3/search/checker.shard`;
   the entry above, widened). A BINDER IS A TERM — "for every x of this domain, the body",
   a quantified statement and an implication alike, the body naming its binder by how many
   binders out it stands —; not a quantified part as a token, which left out every lemma
   with such a premise (`v3/compile/lib/own.shard`'s). AN APPLICATION IS OF ONE ARGUMENT;
   not a head over the list of its arguments: a description applied to a memory, `(A d
   mh)`, is to match `(star B C d mh)` with `A` the description, which plain matching does
   part for part where a list would have to be cut — and no function is made up for a
   variable, so what goes through is what stands written. A STATEMENT IS HANDED OVER, AND
   WHAT A FACT OF IT IS IS THE CHECKER'S (`fact.shard` `fact_of`, `opened`): which leading
   binder is a variable, which a premise, what it concludes and its key; not facts made by
   the asking program, as they were: a hypothesis a goal INTRODUCES is made a fact by
   subject code, and the rule would stand twice, once compiled. The facts of a theorem's
   own hypotheses and lemmas are made once, before the proof is read. A GOAL IS MADE READY
   AS THE JUDGE MAKES ONE (`fact.shard` `ready`): its leading binders introduced, each
   whose domain is a proposition a hypothesis at the next place, the latest first; what a
   way leaves is proven under the hypotheses of the goal it was taken on. A LOCAL A GOAL
   INTRODUCES IS ONE NO OTHER GOAL HAS (a count in the table), while a hypothesis is still
   said by its place, which is how the proof is run again; not the place for both: two
   premises of one fact each introduce at the same places, and a variable settled in the
   one with its local would match the other's. A variable stands for no term that names a
   binder it is not under. WHETHER A BINDER'S DOMAIN IS A PROPOSITION is asked of the
   toolchain by the asking program (the sort of the domain under the binders before it),
   and said on the binder; not asked where the domain ends in a sort, nor of the leading
   binders of a fact's statement, which no goal introduces. (2026-12-22, on "Let's proceed
   with 2a", the first of three actions put for it: "Quantified premises. Plain terms get
   a binder, so that a premise may be 'for every x, if A then B'. Proving one introduces
   fresh locals and hypotheses for that goal alone, which makes a goal carry its own
   hypotheses. Applications are kept curried". A bare assent to a recommended order: a
   checkpoint, and every choice in this entry the builder's. Measured in "Measured".)
- A CHECKER RUNS A FUNCTION BY ITS OWN EQUATIONS, HANDED OVER AS DATA
   (`v3/search/proof/run.shard`; `v3/search/checker.shard`, "the functions' equations").
   The toolchain's `apply` and `rfl` let K evaluate two terms that do not fit as written;
   a checker that is subject code has no K. So: WHERE TWO TERMS DO NOT MATCH AS WRITTEN,
   EACH IS REWRITTEN AT ITS HEAD by a rule — one defining equation of a function, "for
   arguments of these shapes the function is this" — until none fits, and they are
   matched again; in the one matcher every action uses, so that a fact applied and an
   equation closed compute alike, as `apply` and `rfl` do. Not an action of its own that
   a search picks ("compute here"): the toolchain's steps compute inside the step, and a
   proof would hold picks the proof run again has no step for. Not the two sides brought
   to a normal form first and compared: a term is run only as far as its head, an
   argument only where a rule's pattern asks what it is, and nothing where the terms
   already fit. A RULE NEVER SETTLES A VARIABLE OF THE SEARCH: a pattern fits an argument
   that is one only where the pattern is a variable of its own — rewriting, not a choice
   of case. A FUNCTION SHORT OF ITS ARGUMENTS — a description not yet applied to its
   memory — is compared by giving both sides a local of the comparison's own, which no
   variable may stand for. THE RULES ARE THE EQUATIONS THE SESSION HOLDS
   (`NAME.eq_1`, …, as the toolchain's `reduce` takes them), of every constant a problem
   names and every constant those name in turn, AND ONLY THOSE K CLOSES BY `rfl`: an
   equation of a function defined by a measure is a theorem K does not compute through,
   and a rule of it would have the checker accept what the step run again refuses. Not
   the kernel's own evaluation written again as subject code — definitions' values,
   recursors, projections, literals —: that is K a second time, where the owner's choice
   was proof actions written for the search; what such a design would reach and this does
   not is said below. WHAT HAS NO EQUATION IS NOT RUN, and the checker finds less than
   the judge there: a `def`, to which the definer gives none; the base library's
   functions; arithmetic on numerals. (2026-12-22, the second of the three actions of
   "Let's proceed with 2a", as put: "Computing. An action that runs a function by its own
   defining equations, which the asking program hands in as data for every function a
   problem names." Departures from that sentence: it is no action a search picks; and "for
   every function" is every `fn` — a `def` has no equations, which the builder had not
   checked when it was put. Every choice in this entry is the builder's: checkpoints.
   Measured in "Measured".) TRIED AND NOT KEPT (2026-12-23): a `def` run by its
   UNFOLDING, its value read through a call added to the view (`value_of`, the main
   session agreeing) and stated as the definition's one rule. It found what it was for —
   `lib/recs.shard` `rbtop_any` and the tests' two theorems over a `def`, each the judge's
   term — and lost five of the 38 written theorems the checker had: four at the budget,
   where a comparison that fails now unfolds definition under definition (each side is
   run to its head, then every pair of arguments the same way, eight deep), one to a cause
   not found; the 732 took 59.7 million entries where they take 23.5, fifteen questions
   at the budget where six are. Unfolding only the definitions a problem itself names
   gave one of the five back. So a `def` is not run, the call is not in the view, and
   what a `def` wants is said in `OPEN.md` §3: K's own way, a definition at a time.
- A CHECKER'S ARITHMETIC SAYS WHAT THE TOOLCHAIN'S STEP WILL ANSWER, BY THE STEP'S OWN
   READING WRITTEN AGAIN (`v3/search/proof/sum.shard`; `v3/search/checker.shard`, "what
   arithmetic is handed"). Arithmetic is the last way of a comparison that is no equation
   and of a denial, where nothing in the target is undecided — the judge's rule
   (`v3/compile/judge.shard` `tw_sums`) —, and the proof run again runs the toolchain's
   `arith` over the goal's hypotheses, which finds its own certificate. So the checker
   builds no proof and keeps no weights: it PREDICTS the step. The prediction has to be
   the step's on every goal a search meets, not only where a proof ends: a yes where the
   step refuses is a proof refused, and a no where the step closes a premise sends the
   search on to another proof than the judge's, or to none. So the file follows
   `v3/meta/arith.shard` part for part — which statements are rows, a side as a linear
   combination of atoms, what an atom brings, Fourier–Motzkin elimination with the step's
   bounds, the stages for an absolute value and for a truncated difference — over plain
   terms. NOT ONE SOURCE FOR BOTH, as was put to the owner ("the toolchain's own
   elimination procedure … in a file of its own, so that one source is compiled into the
   toolchain and loaded as subject code"): the elimination is two hundred lines of pure
   integer code, but it stands inside the sealed directory `v3/meta`, which a plain file
   cannot import, and most of what must agree is the READING, which is written over the
   toolchain's terms and builds a proof at each node. A second copy, then, held to the
   first by the gate: every proof the judge's term for term, none refused, and of the
   written theorems neither finds none found by the checker alone. Not a weaker reading
   that is merely sound (fewer shapes, no stages): it would refuse where the step closes.
   THE CONSTANTS ARITHMETIC READS HAVE FIXED NUMBERS, the first of every problem's table
   in an order the file states; not handed over as a record of twenty-two fields, which
   every function of the file would take apart. A FUNCTION WITH A BOUND IS DATA: the
   function's constant and the statement of the lemma "every application is below K",
   which the checker states at each application the target and the hypotheses hold; that
   a machine word's number is such a function is said by the program that asks
   (`findproof.shard` `word_bounds`), not by the checker or its asker. WHEN THE PROOF IS
   RUN AGAIN the step is handed that lemma at each such argument in the order the judge
   takes them, so that the term is the judge's. (2026-12-22, the third of the three
   actions of "Let's proceed with 2a". The departure — a second copy and not one source
   — is the builder's and is reported with it; every choice in this entry is the
   builder's: checkpoints. Measured in "Measured".)
- ★ `simp_only` rewrites by the lemmas listed (256 rewrites) and `reduce` runs functions by their
  equations (2,000 rewrites, 64 unfoldings); not one `simp` over a database.
- `(reduce (using FACT…))` takes its facts in order and finds none itself; it holds the functions
  the facts speak of until their arguments are rewritten; an unused fact is refused.
- ★ `rw` matches its left side by structure, never up to K's conversion; `(occ K EXPECT)` guards
  which occurrence — a moved source fails at the step, not later.
- A rewrite's motive goes through K's checking inference; not infer-only — under a dependency
  (`Fin.mk v h`) the motive is ill-typed and K refuses the whole proof, naming no step.
- ★ `arith` is a Farkas certificate through `Lean.Omega`'s lemmas, K's conversion doing the
  sums; not reflection and not `omega`: no case split, `≠` no row, `Nat` subtraction an atom.
- `reduce` lets K's whnf fire on closed subterms only and waits at an open discriminant; not
  everywhere — K turns `a + 8` into eight successors; a forced tag test ran ten minutes, 69 GB.
- `reduce` opens a `let` by hand where K's whnf ran past it, the body at the value in one
  step; not the `let` left standing — over a case analysis K's whnf goes on into the row and
  its `if` on an open condition, a stuck eliminator that reads as no progress, and every
  case step under the `let` then waited on its variable for good: a function whose body
  opens with a `let` could be unfolded and taken no further (pin `reduce_let`). Found and
  built while the JSON parser's facts were typed, which need it, and put to the owner after:
  "Keep the reduce change".
- `reduce` leaves the calls of the functions a step names as written, `(reduce (keep NAME…))`,
  as if each were a variable: no equation of the function at such a call, no step of K's on a
  closed term it stands in, a case step waiting where it stands in the discriminant; its
  arguments reduced, a rule of `using` rewriting it. Not a variable written in the theorem for
  the argument the equation would match on, its shape a hypothesis (the statement then carries
  what only the proof wants, and every caller passes an `Eq.refl`); not the call unfolded and
  folded again by its equation reversed (that holds where one equation fired once). The owner:
  "build the folded-call option". Its shape is the builder's: named per step and by
  function, not a form of its own over a block of steps (a seventeenth form) nor the call's
  own term; `keep` before `using`; a name no call of which the run met refused
  (`reduce_keep_unused`), as a rule that rewrote nothing is — so a keep cannot be written on
  every step of a block, only where the call stands. Put to the owner, per step or a block's
  form: "The per-step shape can stay for now" (the order and the refusal were not asked
  apart).
- ★ A closed example at program size is a test on the binary; not a theorem by `rfl` — K's
  evaluation through a measured definition ends near depth 40 to 200 (see Measured).
- A long run is split into lemmas; not one theorem — K's budget (10^8 ticks) is per declaration.
- ★ Init is the library: a statement Init has is cited by Init's name and `v3/std` holds only
  what Init lacks; not a native copy of list and arithmetic lemmas.
- An application's written arguments are read in three passes — the bare names of locals and
  the values already elaborated, then the result type against the expected type and the
  compound arguments, numerals last — and an argument whose parameter's type names a
  parameter that was written out waits for the pass that reads that one (`elab.shard`
  `slots_order`); not the passes alone. Under them a hypothesis about `c` settled a
  parameter written as `(bump c)` to `c` wherever the two agree by unfolding, and the next
  argument, about `(bump c)`, was refused against the wrong instance, with a message that
  named neither cause (pin `arg_written_first`). Not every written argument left to right,
  as Lean reads them: a local read first is what lets the expected type meet an
  eliminator's `?motive t` as a pattern, and a numeral read last takes the type the other
  arguments fix. A numeral whose own parameter's type is still open is not waited for: read
  first it would be a `Nat`. The owner, of the defect put to them with this fix and with
  its record alone: "Let's fix the order".
- The expected type, held against an application's result type before the written arguments
  not yet read, settles the binders the elaborator fills and never a parameter that was
  written out: such an argument's placeholder is replaced in the result type by a
  metavariable of its own, which takes what the expected type makes of the parameter and
  is unified with the argument when that is read, best effort (`elab.shard`
  `expected_first`, `elab_slot`); not every metavariable of the result type. First-order
  unification goes through a function as if it were one-to-one: a lemma that states its
  parameter under `Prod.fst` and is given `(bump p)`, at a goal about `(Prod.fst p)`, had
  the parameter settled to `p` and the `(bump p)` that was written refused
  (`argument_mismatch`; pin `arg_written_kept`). The order above uncovered it — a
  hypothesis that is a bare name no longer settles the parameter first —, and with the
  hypothesis a compound term the loader before that order refuses the proof too; reported
  by the `compiler` session with a reproduction. Not Lean's rule, no propagation where the
  result type names a written argument not yet read (`propagateExpectedType`): Lean
  postpones what it cannot read yet, and here the expected type is what tells a
  constructor from Init's class of its name under `(Eq.refl (Add …))` (pins
  `ctor_expected`, `match_def`, refused under that rule). Not the metavariable without its
  unification with the argument: an outer unknown that took the result type before the
  argument was read is left over a metavariable nothing solves (`json.shard`
  `parse_hex4_le`, `unify_stuck`). Not left as it is, with the fact stated by a `have` and
  used by name: the next proof of the shape meets the refusal again. The owner, of the
  rule put to them with what it moved in a scratch copy and with leaving it documented as
  the alternative: "Go ahead and build the candidate".

## The checker K and the Init import

- K implements the pinned Lean kernel rule for rule (structure eta, nested inductives, literals,
  lazy delta, `eagerReduce`); not a smaller theory — the gate is all of `Init`, verdict for verdict.
- Two terms are compared (`expr.shard` `expr_eq`) as trees for up to 8,192 nodes, and past that
  again from the start with a table of the pairs of identified nodes already found equal; not
  the tree walk alone — a term is a graph, and two unfoldings of one definition are two graphs
  of one structure under other ids, whose tree is the number of paths: a function of 32 lets,
  each value used twice, cost 46 billion instructions to define and one of 40 minutes (the
  pinned kernel has pointer equality and its `m_eq_visited` there). Not the table on every
  comparison — 3.7% of an ordinary load against 1.1% with the budget before it (62.6 against
  61.9 billion instructions on the compile arc's `tie.shard`). Not one id for one structure (a
  table of nodes in the checker's state): every function that builds a term would change. A
  pair is noted only after its structure was walked to the end, and found by both ids and the
  hash the two bear — the rule that an id is confirmed by its hash; the answer is the tree
  walk's on every input, and `expr_test` holds it on graphs of 10^18 paths, equal and unequal
  under equal hashes. (2026-11-27. The owner's word, given to the compile arc's session on its
  two findings: "1: a, 2: a. -- proceed", 2a being that this session fix both. The shape is
  this session's: a checkpoint.)
- ★ Where a structure's recursor meets a major premise that reduces to no constructor, K takes
  the structure apart as the projections of the major as it was written; not, as the pinned
  kernel does, as the projections of what reduction made of it (`k/tc.shard`
  `to_cnstr_when_structure`). The two terms are convertible and the same rule fires, so the
  rules are Lean's and the Init replay holds the verdicts to Lean's as before; what is given
  up is the pin's order at this one line, and with it a term's cost being Lean's there.
  Lean's choice loses the call: a function's call that reduction unfolded and left stuck is
  replaced, on both sides of a comparison, by its unfolding, and where the two sides spell an
  argument differently the unfoldings are compared part by part. A function defined by a
  measure and by itself reads its parameters out of the tuple of its arguments
  (`define.shard` `pj_wf_go`), so the two sides of its unfolding equation do spell them
  differently; with the matched call's result a pair, the callee measured and its fuel a
  numeral, the comparison went down the callee's recursion a level for each unit of the
  fuel, each level reducing an accessibility proof — the square of the fuel and more
  (Measured). Kept as written, two calls are compared by their arguments. Not the definer
  giving such a function the shape a group has — the arguments taken apart by their
  recursor, as Lean's own definitions by well-founded recursion are, which spells a
  parameter alike on both sides and is free of the cost today (Measured): K would stay the
  pin, but 278 obligations of 174 functions would be restated over the parameters by name, a
  group takes no evidence yet (`OPEN.md` §1), and it closes this source of two spellings and
  not the next. Not the budget handed down as a variable (above, "Definitions and
  recursion"). The owner, of the cost put to them with the three: "Find and fix the blowup
  problem." — which of the three is the builder's, and a checkpoint.
- ★ A theorem's body is delta-reducible in K; not opaque to unfolding — the pinned kernel's
  `has_value` is "definition or theorem", and Init checks under that rule. `opaque` never unfolds.
- ★ Native reduction (`Lean.reduceBool`), `unsafe`, `partial` and mutual definition blocks are
  refused as unsupported; not admitted under an extra axiom.
- Axiom closures are a least fixpoint with the memo outside the environment; not Lean's
  order-dependent `collectAxioms` memo — the oracle `v3/axioms.lean` computes the same relation.
- The walk of a block's members for an axiom closure (`k/axioms.shard` `block_reach`) is given
  the fuel it can use, a call for each member and for each name a member cites inside the
  block (`block_fuel`); not four calls a member, a guess a dense block passed. Six types of
  two constructors each, every constructor taking all six, need 90 calls where they had 73;
  the walk answered what it had seen, and a type's closure lacked the axiom its own first
  constructor cited. No false theorem came of it: an assumption was not named on what rests
  on it (`LAW.md` rule 2). Found reading the file for the sizes' conversion; Init holds no
  such block, the replay comparing every closure with Lean's. That the fuel is enough is an
  argument in the function's comment, not a theorem: a call with a name on the front takes
  one off, and names go on only where a member is first seen. Not chosen: a walk with no
  fuel, by a measure over the members not yet seen — a proof of a kind K's source carries
  nowhere —; an answer of "unknown" where the fuel ends, as the closure's depth has
  (`ax_depth`), which nothing reaches on this fuel.
- ★ K's raw entry rebuilds every submitted node and believes no cached id, hash, range or flag;
  not the caller's annotations — two literals wearing one id make `0 = 1` a theorem.
- The rebuild makes each distinct structure once, by structural hash; not from the submitted ids
  (62% of nodes carry none, and the load is slower) and not modulo binder names.
- ★ One environment, one counter: K has no operation over two environments; not a checked
  transfer from a pre-checked Init — ids are unique per counter; a transfer admits `(p : Prop) → p`.
- K's sources are held to linear use of the checker state by a gate (`load.shard --state`); the
  layers above reuse states by design and are safe only through the rebuild.
- K's view finds an entry at a key the caller holds (`env_find_at`) beside `env_find`, so that
  resolution hashes a citation's bytes once for all its candidates; not a hash the engines keep
  for each symbol — one more name every engine would know (`LAW.md` rule 26) — and not an index
  of what a file sees by a name's last component, the larger change while Init's names are
  fetched on demand. The bucket is searched by name: a key that is not the name's finds nothing.
  The owner saw the function: "commit and push with env_find_at as shown".
- ★ `Init` loads on demand: the export is indexed once and a module's cited closure read by range
  and checked; not the whole export per load, not a cached or serialized environment.
- A load that checks takes a theorem of Init BY ITS STATEMENT where the replay's record
  stands for the export (`init.ndjson.replayed`, written by `v3/t0_full.sh` when a full
  replay passed), and states the axioms of the theorem's own closure in its place
  (`initload.shard` `od_licence`, `od_taken`; `loader.shard` `init_fetch`, `stated_out`;
  `LAW.md` §6, 43: "L2 -- proceed."). Chosen because a proof of Init was checked again by
  every load that named it — half the load of a small file, twelve of the thirteen seconds
  of a function over text (Measured) —; because Init has no view a kept check could stand
  behind (the owner: "The Lean Init may make sense to be a special case due to the lack of
  view points in it specifically"); and because nothing of K changes: K is handed an axiom,
  as in a build's read. NOT the receipt this entry held before — a list of declarations
  whose typing judgments a load skipped: that load still walked and ingested every proof,
  which is the cost, and it saved a tenth to a fifth; by statement the proof is not read.
  Not with no record at all (the other licence put to the owner): the export is believed
  to be Lean's Init either way, but a load would then rest on Lean's check of the proofs
  and not on K's; the record says K accepted them, in another process — the kept check's
  rule. Not K's environment written out and read back (`OPEN.md` §3). Its parts:
  - The closure a record states for such a theorem is the one Lean's oracle lists
    (`init.axioms`), written into the theorem's row of the index when it is built
    (`index.shard`); the replay holds K's closure of every constant equal to the oracle's,
    and its record names the oracle's bytes. Not the theorem named on the record as an
    axiom, as a build's read names it: the record would differ from that of the load that
    checks every proof, and say less than is known. Not K's own closures printed by the
    replay into its record: only the index's pass knows a record's ordinal, and a table by
    name would be a second sort held to the index's. A theorem whose closure names an axiom
    outside the three, or that the oracle does not list, is read whole.
  - What a load reads WHOLE whatever it takes by statement is a fixed set, fetched first:
    the constants K computes on directly, the definer's kit, the three standard axioms
    (`init_whole_first`). It was put to the owner as a rule on statements — every theorem
    that concludes in `Acc` or `WellFounded`, with all it rests on — and is not built so.
    K's unfolding of an accessibility proof goes through theorems that conclude in neither,
    so "whole" has to reach everything such a proof rests on; a theorem an environment
    holds by its statement cannot be made whole afterwards (one environment:
    `already_declared`); so how a theorem is read would turn on which file's fetch reached
    it first, and with it what K computes — a load's records on the order of its files
    (`CHECKS.md`, the lesson of a module's meaning by load order). A rule on statements
    that is free of the order needs, for each declaration, whether an accessibility proof
    reaches it — a bit computed over the whole export, which nothing in the tree asks for.
    Where the kit falls short it is loud: a function of Init's by well-founded recursion
    over a relation the kit does not reach does not compute at a closed argument, and
    `--init-whole` accepts what needs it.
  - A record's names stand in the order of their text. Not the order K met them in, which
    they had: that order turns on which proofs K read, and the two loads' records are to be
    the same bytes. Every load prints so, by statement or not.
  - A load compares byte counts — the record's, for the export and for the oracle, with the
    index header's —, and `init_index.sh` compares the sha256 the record names, once for
    each state of the three files, and sets a record of other bytes aside; `v3/export.sh`
    removes the record with the export. Not a hash taken by the load: a program on the
    bootstrap cannot hash 348 MB, and a host call for it is a change of the trust base for
    what a script does in a fifth of a second. So between the script and a load nothing
    compares the bytes, and the directory is believed as a build's outputs are (`LAW.md`
    §4). What was put to the owner — "a load takes proofs by statement where that record
    names the export it reads" — is held by the byte counts and by that script.
  - `--init-whole` is the load that checks every proof, and CI's check of the toolchain's
    sources runs under it. CI's suite jobs go by statement too. Each gate job builds its own
    export, so the `replay` job keeps the record it wrote in the runner's cache, and a suite
    job puts it beside the export it built where the record names that export's and that
    oracle's byte counts and sha256, and nowhere else (`bin/ci_record.sh --replayed`;
    `KERNEL.md`, "Build and gates"; the owner: "yes the CI's jobs can go by statement
    too"). Chosen because a load on the bootstrap pays most for Init's proofs — half of a
    small file's 28 seconds, and minutes a load once a toolchain source names Init's
    validator of a text — and the suite on the bootstrap is the pipeline's hour. It was
    first built the other way, every load of a pipeline whole, because the two suites would
    differ by the `INIT:` line whenever one job found the record and the other did not, and
    because CI is where the slow check belongs (`LAW.md` §6, 14). Measured since: no
    entrypoint's kept output holds that line, and the suite's outputs with a record and
    with none are the same under the comparison as it stands (Measured), so nothing is
    normalized for it; and the slow checks stay: the replay, the check of the toolchain's
    sources under `--init-whole`, and a pipeline that is not a push's, which uses no record
    (`glab ci run -b main`). What it adds to what is believed: on a development machine the
    export a load reads is the file the replay read; in CI they are two builds of it, held
    to be one by a hash. `SHAPE.md` §5 turns down a hash as an authority for identity in
    the system, and a record's stamp was agreed as a line's key and no more (Build and
    gates); here a hash stands for the identity of a file between two jobs, and `LAW.md`
    §4 says so (the owner, of the two ways put: "We can keep the sha256 as the link.").
    Not the export itself carried by the cache, which would make the two one
    file: every job would then read a kept export where it builds its own, and an export
    built again that hashes as the one replayed is the better evidence of what it is. The
    record is of an export and not of a commit, as on a development machine: the suites of
    a pipeline that changes K go by an earlier job's replay, and the pipeline runs its own
    beside them. The `replay` job steps aside only where a record is kept, so that a lost
    one costs a replay and not every later pipeline its speed. The path by statement is
    held in every pipeline, record or none, by a test that writes a stand-in record itself
    (`init_stated_test.sh`): that the two loads give the same records does not turn on
    whether the replay ran.
  - The command says what it took on a line before the counts (`INIT: N theorems by
    statement …`); not a record among the load's records, a new kind for every reader of
    them, and not on the counts line, whose end the tests anchor on.
- Every file sees all of Init; not a horizon by position in the export (`(import Init NAME)`)
  — a horizon is raised lemma by lemma, and what the toolchain builds on by name was not held
  to it, so a file's records depended on the other roots of a load.
- No line says that a file sees Init; not an `(import Init)` line that some files write and
  others do not — there were two languages by it, and the owner asked "why does the file
  need marking at all?". The line is refused with the instruction to delete it (`bad_import`);
  not read as nothing, which keeps a spelling that means nothing in the sources.
- A load given no export loads no file (`init_unavailable`); not a file read without Init
  where it cites none — that reading was the second language.
- What a file is given of Init is its own demand; not whatever the process loaded — records must
  not depend on load order. A name missed is fetched and the declaration read again. A
  `realize`'s head is registered after the file's demand is in, for the same reason: before
  it, its target resolves only where the process holds it already.

## Build and gates

- Every suite entrypoint runs on the bootstrap and on the binaries and the outputs are compared
  byte for byte; on a difference the back end is fixed and rebuilt, the binary never patched.
- ★ The shim `v3/bin/eval` exits 70 on a missing or stale binary; not a silent fallback to the
  bootstrap — a missing binary must not count as native coverage.
- ★ The loader's binary emits every root but its own (`v3/build.sh --all`): the bootstrap
  builds the loader, the loader's binary the other 28; not the bootstrap for every emit — a
  rebuild after a toolchain edit waited on 29 interpreted emits, and on the dev box the
  binary emits the loader's closure in 10 s where the bootstrap takes 128 (`LAW.md` ruling
  14). Not the previous loader's binary as the seed of the next, which would make the loader's
  own rebuild 80 s for 177: a stale binary would be run on purpose, an edit of the compiler
  would need a second round, and a change of the language the toolchain is written in could
  not be read by the old binary. What a binary-emitted root rests on is checked
  (`v3/build.sh --tie`): the C text of each root under the other engine, byte for byte.
- A build reads a toolchain root `--unchecked`: every `fn` a program alone; not the checked
  load on every build — with `Symbol` an ordinary type the checked load of the loader's
  closure is 41.6 minutes on the bootstrap for 4.4 (Measured), and the switch already takes
  the emit from 144 s to 108. Assent: "We can do that in any case, and add a runtime switch
  for the compiler to enable or disable checking." A build then compiles a function a checked
  load would refuse, so the check is a load without the flag (`toolchain_check.sh` loads
  every toolchain root so), and `parity_test.sh` holds the build's program to the bootstrap
  reader's text.
  An ordinary root is never built `--unchecked`: its contract is what the check proves.
  `v3/build.sh` has no flag for it (2026-12-09). The owner: "Agreed with the merge and
  removing the unchecked flag and related tests and docs." The flag it had, for a root
  outside the inventory, was there for a build program's six-minute checked build
  (2026-12-01); on the toolchain's kept checks that build is half a minute, and the flag's
  last user, the producer's check, builds checked (above). With the flag gone the build
  refuses a word that begins with `--` and is no flag of its own, before anything is built
  (`build_test.sh`, case 8) — the session's addition, not asked for: the words after OUT are
  roots on the loader's command line, and that command has an `--unchecked` of its own,
  which an unknown word passed through would have reached.
- The check of the toolchain's own sources — every root loaded checked, nothing refused, its
  program the bootstrap reader's text — runs on the loader's binary (`toolchain_check.sh`,
  CI's `native` job); not on the bootstrap, where it is the loader interpreted running the
  checker over the sources it is written in: with `Symbol` an ordinary type that load is
  41.6 minutes for the loader's closure alone (Measured). It was `parity_test.sh` on both
  engines; that test now compares the reading of programs alone, and so does every test
  that runs or dumps a toolchain root (`route2`, `lower`, `k_clients`, `state`, the native
  tie's three). The two engines are compared on a part, the eight roots under 400
  declarations (`LAW.md` rule 21, as for the replay): two more, K's own tests of its checker,
  are half a minute each on the binary and many times that on the bootstrap. Step 1 of the `Symbol` change as put to
  the owner, who answered the four steps together: "Good. Proceed with the symbol change
  (full 1-4 scope)".
- The emit tie runs on every pipeline, in CI's `native` job; not a job started by hand, the
  owner's first choice ("I would make the trust path on CI something we trigger manually on
  occasion.") and reversed by them: "So long as it is not the limiting factor, you may add
  the --tie to the standard CI. I am reversing the decision to make it a separate CI task for
  while other actions take longer." CI builds every root on the bootstrap, so the tie there
  is the binary emitting each root again, seconds a root; if it becomes a pipeline's longest
  step it goes back to a job started by hand.
- The C text is a translation unit a file, the files compiled side by side and linked
  (`v3/build.sh`, THE COMPILE); not one unit for the whole program — `cc -O2` on the loader's
  text was 66 s in one process, the larger part of what an edit of the toolchain waits for
  after the emit. The owner: "we can try parallelizing the C compilation to speed things
  up". A function and a symbol's variable are then external names of the program, and the
  runtime is compiled once, in `main.c`'s unit, its short paths inline in every unit; the
  binary runs as fast (Measured). Under `--all` the compiles of all the roots in flight share
  one count (`V3_CC_JOBS`, by default the machine's processors); not a count for each root,
  which would be that many compiles for each of the roots in flight.
- A binary's stamp covers its sources, the toolchain's, the runtime, the flags and the
  implementation directories behind its views; not the emit's source list alone, which names views.
- Files a tool writes (`*.auto.shard`, `k/accel_pins.shard`) are outside the format gate: their
  tests compare regenerated text byte for byte.
- The loader pins run in one process on one Init base, re-rooted per case; not Init loaded again
  for each case — 33 to 42 s against 783 s.
- What a gate runs that is independent runs side by side: the byte-tie's workloads
  (`V3_TIE_JOBS`), 24 of the suite's entrypoints at a time on CI, the Init replay in a job of
  its own; not one after another — the tie was 59 of a pipeline's 88 minutes with one core of
  64 busy. What is compared is unchanged, and a log's order does not depend on the count. The
  owner: "go ahead with the two CI changes".
- The suite starts the entrypoints that take longest on the bootstrap first (`v3/test.sh`,
  `first`, by their seconds on the runner); not the list's order, in which an
  entrypoint of 57 minutes that started 19 minutes in ended last and the suite was 76
  minutes for a longest entrypoint of 61 (Measured, #907; 61 minutes with the ten first,
  #911). The list is a hint kept by hand:
  stale, it costs time and changes no result, and the log is in the list's order either
  way. Not the last run's seconds carried from one pipeline to the next, which would keep
  itself: a cache between pipelines for ten names. The session's own choice (2026-12-09),
  built before it was put to the owner.
- The Init replay runs where no replay of the files it reads is on record
  (`bin/ci_record.sh`, the pass `replay`): a replay that passes writes the stamp of its commit's files —
  every one but documents and `v3/compile/`, and the image's compilers — into a record the
  runner's cache carries, and a `replay` job whose commit has that stamp ends in seconds and
  names the job that ran it. Not a replay on every push: one process of 44 minutes and one
  of the runner's four places, for a push that changed nothing it reads — 17 of the last 60
  code pushes, with the compile step's tests where they are now. Not the push's diff, as a
  documents-only push is told (`bin/ci_docs_only.sh`) and as it was put to the owner: a push
  that follows one whose replay failed, was cancelled or is still running would step aside
  with no replay of its tree behind it, and its green would say nothing about the tree; on
  the record a green says the replay passed on these files, in the job named. What the stamp
  leaves out is a list of two, so a new file is read as an input until it is named, and each
  replay that runs checks the sources of K's binary against the list before it writes. Not
  the list of files the replay opens (81, Measured below), under which five more of the 60
  would step aside: a file the replay comes to read would have to be added by hand, and
  nothing would say so. A record that is lost — two replays ending side by side — costs one
  replay. The owner, asked whether the replay should step aside on pushes that cannot
  change it: "Go ahead with the replay stepping aside too" (2026-12-09); the record in
  place of the push's diff is the session's choice, built before it was put to him.
- Every pass of the gate runs where it has not passed on the files it reads before, and the
  toolchain a pipeline built is kept for the next pipeline of the same files
  (`bin/ci_record.sh`; `KERNEL.md`, "Passes on record"); not every pass on every push. Of 74
  code pushes counted, 38 were a push to the compile step alone or a merge of `main` into
  `compiler` — the toolchain's passes run again on files a pipeline had passed — and 11 a
  merge of `compiler` into `main`, the very tree a pipeline had passed; a pipeline alone on
  the runner is 80 minutes, and its compile sweep waits 24 for the build and the kept checks
  (Measured). The replay's record, made general: a pass, a stamp, a line that names the job.
  Two stamps and no more for now: `toolchain`, which leaves out documents and `v3/compile/`,
  for the replay, the build with its tie, the check of the toolchain's sources and the
  byte-tie gate; `tree`, every file but documents, for the suites and the compile step's
  build programs. Not a list of the files each pass opens: under the replay's rule a file is
  an input until a list names it out, and what a pass read is checked against the list when
  its record is written. A finer key — an entrypoint of the suite or a build program by what
  it reads and looks for — is not built: a build program's run opens its claim's closure
  and the views' directories and looks for files that are absent, none of them in its build's
  list of sources. Not running less on some pushes, which was put to the owner beside these
  and not answered. The owner, to the compile session, which measured where a pipeline's
  time goes and put the options: "Agreed with the two record-and-reuse options."; and of the
  design as put here, three points named as theirs: "Agreed with the CI design." (2026-12-19;
  an assent to a stated design: a checkpoint). The three:
  - A pipeline's binaries may be an earlier pipeline's. CI built every root on the bootstrap
    in each pipeline so that no binary of a pipeline rests on another; that still holds
    within a pipeline, and the kept toolchain is one a named job built on the bootstrap and
    tied, on the same files — used only where its stamp is the commit's and that pass is on
    record, and `v3/build.sh` holds each binary to its own stamp. Not a toolchain keyed by
    the sources of each binary alone: the compilers of the image move, and the stamp has them.
  - The two suites and their comparison have one record, written by the comparison. Not a
    record a suite: a suite that steps aside keeps no output, and a comparison with one side
    missing could not run. Where one suite passed and the other job failed, both run again.
  - A stamp is a hash. It picks a line of a record and nothing more — the line names the
    job, whose log holds the pass —, as the replay's has since 2026-12-09; `SHAPE.md` §5
    turns down a hash as an authority, and the files' identity here is git's.
  Chosen while it was built, not put to the owner one by one: a record file and a cache key
  for each job that writes, the runner's cache being one file a key and the last writer's
  (one file for all would lose a job's lines at every pipeline); the `native` job's record
  and the kept toolchain — one cache, a job being allowed four and that job reading two
  more — saved whatever the job's result, written by the script for what passed alone; a record that is refused — a pass read a file its stamp leaves out — fails
  the job; nothing asked and nothing written outside a CI job, so `v3/native.sh` on a dev
  box runs every step.
- Before a push the dev box runs the checks a change can move, and the pipeline runs the
  whole gate after it; not the whole gate on the dev box first — 40 minutes before every
  push, most of it over what the change cannot reach. For a measure or a proof beside a
  toolchain function, the loader's program text against the last build's and the checked
  load; with a `def`, a `derive` or a new citation of Init, the table of Init's facts
  (`parity_test.sh`); for a changed body, the build and the tests of its area, and for K the
  Init replay (`LAW.md` ruling 17; which checks count for which change is this file's reading
  of it). For a change to how a source is read or type-checked — the classifier, the
  elaborator, the Rust reader — the tests of its area are the loader's pins and the other test
  programs of `v3/meta/test` on the binaries (`v3/bin/eval direct
  v3/meta/test/loader_pins_test.shard`, three minutes; `loader_pins_list_test.sh` holds the
  list of pins and runs none), then the suite on the binaries (`V3_ENGINE=native
  v3/test.sh`); and the build itself, which reads the toolchain's sources as programs alone
  and refuses what the checked load of the same sources accepts — a pattern variable that
  shadows a function an import brought in (`pattern_name`).
- The toolchain's sources (`v3/kernel`, `v3/ast`, `v3/meta`) are changed in the main worktree, and the `compiler`
  branch asks there for what it needs of them; not edited on both branches. The owner, to
  that branch's session as it relayed them: "pass a message to the agent working in the
  main branch on the toolchain fix. Let's treat that agent as the main kernel editor"; and
  here: "I figured it would be best to concentrate kernel changes here".
- Work on the toolchain's speed is taken where it slows the bootstrap, and stands behind work
  on the core algorithm otherwise; not a cache made for the toolchain's own check alone. The
  owner, of a record that would have let a build skip the toolchain's check: "I
  don't think this is the right approach. Check operations being slow is a global issue for
  shard, and adding a cache on this specific part of it likely adds complexity that is too
  specific."; and of the costs a profile of the check then showed: "These are things that
  normally I would consider slating for implementation optimizations over the core
  algorithm. However, since this is slowing down the bootstrap process, let's go ahead with
  the changes." And later, of what the refusal covers (2026-12-08): "the original point was
  to not build a one-time use cache just for the kernel checks".
- A library's check is kept and used again — the outcome of the check of a directory behind
  its view, for any such directory, used by a later load that reads the same bytes, where the
  caller asks for it (the loader's `--kept`, `LANGUAGE.md` "A kept check") — and a build that
  rests on a kept check counts as checked; not every build checking every library it links
  again, and not the checker's environment kept (K's state written out and read back: it is
  what a later check would continue inside, `OPEN.md` §3). CI's check of the toolchain's
  sources (`toolchain_check.sh`) uses none. The owner: "if normal daily use of shard in a
  project involves running the same heavy pass multiple times, then a cache of some kind
  seems necessary"; and: "Agreed with building the library record then, and that a build
  that rests on such can count as checked." Three choices of its form were put to the owner
  (2026-12-08), who answered "Agreed with your leans, let's build it.":
  - The kept check is the directory checked on its own, from a fresh start; not the check a
    load makes in a fork of itself, which begins from whatever that load held when it read
    the view, so that its outcome is a function of the consumer as well. A load that keeps
    checks therefore runs the check on its own where no record stands, a few seconds more
    than the fork's.
  - A load that rests on a record prints the check's own lines after one line that says so;
    not one line in their place. What a load prints with and without a record can then be
    compared whole, which is the test.
  - The record keeps no programs: a build reads them again, as programs alone, from the
    record's copy of the files. A directory whose functions do not read so — a proof inside
    a function's body — has no record and is checked by every load (`OPEN.md` §3); not a
    text of programs written and read back, which nothing in the system reads yet.
  Chosen while it was built: a record is valid by the bytes of every file the check read or
  looked for, and no hash stands in for them; it is written only where the reading of
  programs alone gives the program the check gave, compared then, and it keeps the order
  in which the check declared them — the two readings differ in that where a function calls
  one written below it, and the C text of a build is to be the same bytes with a record as
  without; a module that the
  consumer's load and the kept check both read is compared by its hash, as a fork's is; and
  the link refuses a session that rests on a kept check, where it would otherwise find
  nothing to link and say nothing.
- ★ A plain file's proofs are taken as checked under a record of the file's check — which
  bytes a load checked, each file by its size and SHA-256, and which theorems K accepted,
  each with the axioms it rests on —, kept in a directory a load is given and used by a
  later load that reads the same bytes (the loader's `--proved`, `LANGUAGE.md` "A file's
  proofs taken as checked"; `LAW.md` §6, 60); the source is the one artifact, and a load
  without the flag checks every proof. Not a library distributed as a second artifact, its
  terms and statements written out beside a record as Lean's export is: the agent's sketch,
  and the owner: "I would rather not maintain a duplicate copy of the source, or worry yet
  about the burden of removing material from library elements distributed to a user. The
  additional runtime tax of parsing a shard file that contains proof work you are not
  interested in should not be a significant tax in the long run." Not K's environment
  written out, which is not released (the entry above). Not one process that serves several
  loads: it would spare the same proofs and keep nothing between two runs of a tool. Four
  choices of its form were put to the owner with the trial's measurements (2026-12-21), who
  answered "This looks good. Let's land the trial on main as built":
  - A file is named by its size and the SHA-256 of its bytes, and no copy is kept; not the
    bytes themselves, as a kept check holds them. A kept check needs its copy — a build
    reads the programs from it, so that nothing of the tree is read between the comparison
    and that reading —, and a load by records reads the file itself, once, and digests what
    it read: a copy would only be compared. The records of the library's thirteen files are
    28 KB where a copy would be the library again. What it costs: a digest stands for bytes
    (`LAW.md` §4), as it does for the export between two jobs of a pipeline.
  - The records stand in a directory that any checking load fills, as a kept check's do;
    not beside the source, tracked and written by a release step or by CI. Beside the
    source a record would be a file every edit of the source stales and a tool must write
    again (rule 16's sidecar is for what a source asks for), and "who wrote this record" a
    question of the repository's. The directory is the caller's, believed as a build's
    outputs are. A record carried with a distributed library, written by its CI, is the
    owner's stated direction — "libraries should be distributed with the expectation that
    they are checked with CI and may optionally be checked at the point of use" — and is not
    designed: what a consumer then believes is the open part.
  - The key of a statement (`req=`) still walks through every declaration the statement
    reaches, proofs among them, and a record carries, for each theorem, the load's own
    declarations its proof cites (`uses`), so that a load which passes the proof over gives
    every later statement the key the checking load gave; not a key that stops at a
    theorem's statement, which would make records smaller and every stored proof in the
    tree stale once, and would let a proof stored against one proof of a lemma be read as
    fresh under another — harmless, since a stored proof is checked when it is replayed, but
    a change of what "stale" means that nothing asked for.
  - Plain files only: no record of a view, of an implementation, of a file inside a sealed
    directory, or of a file that sees a view. A view's parameter is a constant of the
    consumer's load, and a theorem checked against it rests on what that load made of the
    view; a record valid for such a file needs the view's identity in it, and a claim's own
    files are where that matters. Not designed; the libraries under a claim are plain.
  Chosen while it was built: a record names a theorem only where its form read as that one
  theorem, K accepted it on Lean's three axioms and it rests on no parameter — anything
  else is checked by every load; a record is written at the end of whatever load read the
  file whole, and not from a fresh start as a kept check is — a file's reading does not
  turn on what was loaded before it but through its imports, which the record names —; the
  statement is read again from the source by every load and held to the record's key, so a
  loader that reads a statement otherwise checks the proof; the base, which is the loader's
  own text and no file, is named by the digest of that text; a load that fails in a file
  writes no record of it; and, added after the owner's answer, the link refuses a load that
  took a theorem so (`link_proved`), where the command had only refused the two flags
  together: a `LINK` record is what an executable's file is written on (`LAW.md` §6, 40),
  and whether it may rest on records is the owner's to say.
- CI's `native` job runs its steps at the same time once the toolchain is built
  (`v3/native.sh`); not one after the other, which made a pipeline 3 h 58 for a job whose
  steps read nothing of each other and which ran one to four processes on its 32 cores for
  2.4 of those hours (Measured, #898). Each step's output is held and printed in a fixed
  order, and every step runs to its end whatever another's result. With it:
  - The kept checks of the toolchain's two views are made once, beside the build, as soon as
    the loader's binary stands (`v3/build.sh --keep`: the two directories loaded alone); not
    left to the first build that finds no record — the compile step's builds start at the
    same moment, each finds none, and each makes the two itself.
  - The native tie does not run the loader pins' harness; not the same comparison twice a
    pipeline — the harness is an entrypoint of the suite, the suite's two runs are compared
    entrypoint by entrypoint (`suite_tie.sh`), and under the bootstrap it is one process of
    54 minutes on the runner. What went with it: the tie compared the two streams apart with
    nothing normalized, where the suite's comparison takes them as one text and reads a count
    of seconds as one.
  - The Rust evaluator is built with `panic = "abort"`: an internal error of the evaluator
    ends its process at once (a shell's exit 134, where an unwound panic gave 101), and
    whatever runs on it takes 15 to 21 % less time (Measured); not link-time optimisation
    or one unit of code generation, which change nothing that was measured, and not a build
    guided by a profile, which is 3 % more for a second build and a training run in every
    job.
  - The four steps that start when the build ends have the job's 32 cores between them —
    14 roots of the toolchain check, 10 entrypoints of the suite, 4 workloads of the native
    tie, 4 roots of the emit tie —, and the compile step's three scripts come on top, at
    the ordinary priority where the four run under `nice`: the job is as long as its
    longest chain of single processes, a build program of the compile step. Not every step
    at the count it has alone with `nice` to order them, which was built first (`dd8cf00a`):
    the runner's limit is on all a job's processes together, a process at the ordinary
    priority is stopped with the rest when they ask for more, and with 24 to each step every
    process took two to six times its seconds (Measured, #903).
  Put to the owner as a list with what each takes off a pipeline (2026-12-09), who answered:
  "Go ahead with your lean". On the same list and not built: a job of its own for the
  compile step (it would build the toolchain again or carry it as an artifact, and running
  the steps at the same time gives what it would); the replay stepping aside on a push that
  changed nothing its binary is built from; a newer push cancelling a pipeline that is
  running. What remains long is in `OPEN.md` §3.
- The loader asks its account of proved obligations about a name once, as the name enters a
  closure, and each round of the replacement reads what was found (`loader.shard`
  `dis_marks`, `discharge_marks`; the link's `link_proved` on the same list, an obligation
  whose proof does not enter left in it with its mark cleared); not a lookup of every name
  at every round. The lists are the ones the rounds made before, by the same steps in the
  same order — a count names its obligation, so the one proved last is found and taken out
  by number —, and the records of a load are the same bytes (Measured).
- A change that makes K's source more complex for speed waits for a doubling of the checker's
  throughput. The owner, asked whether to keep a hash in each name or to index K's join of
  two closures of axioms: "test both approaches to making names cheap. Chasing 10%-scale
  efficiency gains now at cost of making the core kernel source more complex before our
  lowering process can make those proper refinements is not worth it, but if we can ~double
  our checker throughput then I am willing to entertain them now." Both were measured and
  neither is built: together they take a fifth off a checked load of the toolchain and
  nothing off the Init replay, and names at no cost at all would take a third off the load
  (Measured). The agent's reading of "proper refinements": a fast representation of a name
  is the lowering's to make, proven to refine the plain one, not K's source's to carry. The
  owner, with the measurements: "leave names alone" (2026-12-06).
- THE SWEEP ASKED TO FIND IS A PASS OF ITS OWN, RUN WHERE THE WALK, ITS PROVER OR THE
  TOOLCHAIN CHANGED
  (`bin/ci_record.sh`, the pass `finds` and the stamp `prover`; `v3/native.sh`, the step
  `find_sweep`). A build replays the proofs kept beside a claim (`LAW.md` §6, 62), so the
  pass `claims` shows that the kept proofs are proofs and not that the walk still finds
  them. `finds` is the same build programs asked to find
  (`V3_CLAIM_WAY=find v3/compile/test/claim_build.sh`), in the `native` job after `claims`
  has ended — the two start their programs by the same bound of memory —, under a third
  stamp: the toolchain's files and eleven of `v3/compile/`, the walk, its prover and its
  outline, the two other walks, the two drivers of a build and the kits every program
  shares. So a push that changes one of those searches for every proof again, some eighty
  minutes on the runner on top of a job that then runs every pass anyway, and a push that
  changes a program, a library or a document replays alone. Not a run on request alone,
  which is what stood: a trial of the search lost one proof, the lexer's loop, while
  thirteen other programs and the tests of the walk passed (Proofs and automation, "A
  MEANING'S TEST NO FACT SETTLES IS GIVEN TO ARITHMETIC"), and a change of the
  toolchain's unifier is no change of the prover's own files. Not a nightly run: a loss is then a day old and of several
  pushes. Not the stamp of every file a find reads, the `tree` stamp: every push would
  search, and what a kept proof spares CI is gone. Not a job of its own: it would build the
  toolchain and the kept checks again or carry them, and start a second sweep beside the
  first. What the stamp leaves out, known: the kit of ONE program (`OPEN.md` §3). When a
  record of the pass is written each of the eleven files must be in the commit, so that one
  renamed does not leave the stamp in silence. (2026-12-22. Put to the owner as three
  options — on request only; "A CI pass that runs the find sweep when its inputs change
  (recommended)"; a nightly sweep —, then as the first of three pieces in order, "A CI pass
  that runs the full find sweep whenever the prover's files or the toolchain change, worked
  out with the main session": "Agreed, let's take those in that order." A bare assent to a
  recommendation: a checkpoint. The main session's, whose files these are: a step inside
  `native` and not a job, no existing pass's stamp changed. The builder's, not put to the
  owner one by one: which eleven files; that the drivers and the shared kits are among
  them. Said to the owner with the recommendation and wrong as said: "A push that touches
  only a program or a library does not run it, since its author had to fill, and so
  search, that claim already" — a fill searches only what no kept proof answers, which is
  the gap above; corrected to them the same day.)

## Layout

- ★ The toolchain's sources stand in three directories: `v3/kernel/` (K and the data it is
  written over: the trust core), `v3/ast/` (the public data: source tree and reader, program
  trees and registry, base definitions) and `v3/meta/` (every other facility, one module sealed
  behind a view, the loader refusing an import of a file inside from outside); not one flat
  `v3/kernel/` — nothing there said which functions another program may call, and the name
  claimed the trust core for 47,000 lines of which K is 12,800 (`META.md`, ruling 31).
- Not `v3/kernel/` sealed where it stood: tests outside import K's own view, and a view nested
  in a sealed directory is private to it.
- The public data in a directory of its own, not beside K: what lies under a sealed directory
  is private at any depth, so a type a consumer builds or matches on must stand outside
  `v3/meta/`; beside K it would put the untrusted reader in the trust core's directory.
- The search's library moved in with the facilities; not left in `v3/search/` importing the
  loader's and the evaluator's files, which the seal refuses.
- The dump names a function by what lies past the prefix it shares with its module, its last
  component always; not by that suffix alone — `elab` of `meta/elab.shard` shares all of its
  name with its module and printed as nothing.
- ★ The formatter is not trusted: `fmt` returns text only if the loader's own reader reads it as
  it read the source; not a second reader written for the formatter.
- The formatter is an ordinary program over Init's types with a proven `bin` contract; not
  kernel-scope code — that has no L meaning, so nothing could be stated about it.
- `shardfmt` reads one file and writes standard output; in-place rewriting is `v3/fmt.sh --fix`;
  not a mode of the binary — it would add an observable and its bolts to the proven contract.
- ★ Layout breaks at structure, 100 columns the backstop: a head keeps the arguments that fit, a
  `match` or an else-`if` chain never prints flat; not "80 columns, one argument a line" (+78%).
- Not a wider line alone either: it puts a whole nested `match` on one line, the worst shape to
  edit. The measures are edit locality, lines read and predictable rules — the readers are agents.

## Measured

Figures that still calibrate the decisions above. On the development machine (24 cores, 125 GB)
unless said. "Native" is the compiled loader; "bootstrap" is the Rust evaluator. Several are single
measurements; measure again before building on one.

- Init export: 6,490,422 lines, 57,977 declarations. Full replay by K: native 540 s at 28 GB
  peak (2026-12-06; 4.0 GB of it live data at the most a full collection found); bootstrap 4,591 s at 8.0 GB (one theorem of it takes about 25 minutes).
- K's nodes with ids, cached hashes and memo tables: export chunks 0–4 check in 7.8–18.6 s each,
  flat in the DAG size; as plain trees 13 / 28 / 48 / — / 118 s.
- K's limits per declaration: 10^8 ticks, depth 8,192. One evaluator-run proof as a single theorem
  elaborated in 365 s native and was refused `exhausted`.
- Init on demand: a module's cited closure is under 1% of the export; the index builds in 36 s and
  verifies in 36 s native, and in ten minutes on the bootstrap; its rows are 64 / 218 / 9 bytes.
- Skipping Init's typing judgments (a receipt, built and removed): calc 9 s against 10 s,
  `std/bytes` 20 s against 25 s. Over 3,523 declarations: parse 9.2 s, tables 13.1 s, check
  47.2 s — the walk and the ingestion are the cost, which a theorem taken by its statement
  does not pay.
- Init for one file: a file with one theorem loads in 1.7 s native (the toolchain's fixed names
  and what they depend on, about 1,400 declarations); `calc_bin` in 2.9 s, `calc_spec` in 2.5 s.
- Compiled `ev`, functions over six parameters: 2.5 GB of stack on K's `nested_test`; else 12 MB.
- K evaluating a closed call through a measured definition by `rfl` (a probe, not in the tree):
  depth 40 in 2.4 s, 200 in 7.8 s, 1,000 over 120 s, 4,000 `unify_exhausted`.
- Proof-layer budgets: `reduce` 2,000 rewrites and 64 unfoldings; `simp_only` 256 rewrites; `arith`
  512 derived rows; templates 1,024 instances per load. The longest run measured: 906 rewrites,
  a run lemma of the imp model (the previous generation's intermediate machine, `V2.md` §5, as
  `v3/models/imp` held it).
- `(reduce (using …))` on the imp model's two proofs: `len.shard` 56,452 to 25,921 bytes,
  `app.shard` 181,204 to 55,387; their closures check slower, 29.3 s against 23.6 and 34.5
  against 30.9.
- A 906-rewrite proof is 4.05 million nodes as a tree, 50 thousand distinct. Each structure built
  once at K's raw entry: the imp model's root 33.2 to 26.8 s, peak 8.3 to 3.3 GB; 11.2 million node
  visits remain. Sharing read from submitted ids instead: 62% of nodes carry none; 17.0 to 23.6 s.
- A case step forced at an open discriminant: ten minutes and 69 GB; waiting at it: 15 s.
- Roots, native load: the std root (ten files) ~6 s, ~92 s on the bootstrap; the formatter's
  contract ~3 s.
- Linking a program: native 4.4 ms at 1,000 functions, 24 ms at 5,000 (linear), an invocation
  0.02 ms; bootstrap 33 ms and 0.1 ms. One tactic-library step: 1.3 ms link, 2.5 ms run.
- Back end: the loader's own closure (9,174 declarations) loads, lowers and generates in
  128 s on the bootstrap as a build reads it, its C text compiles in 8 s
  as 32 units side by side (the compile of the C text, below), binary 7.2 MB;
  all 29 roots on the bootstrap were 246 s at 24 jobs before the literals were converted
  (the build's chain, below; not measured since). It was 340 s
  and 460–550 s before resolution hashed a citation's bytes once (above), and
  34 s and 146–217 s while the toolchain stood on a prelude of its own: the loader checks
  some 290 of its own functions as definitions, and Init's fixed kit, on every load of a
  toolchain root — 11 s for its own closure natively, where it took 4 s.
- Init's fixed kit, which every load reads once in a process: 2 s natively, 26 s on the
  bootstrap, for a file of one function.
- The toolchain's string literals: 5,175, of which 841 stand in the 131 functions the checker
  reads and are converted (`utf8`). Over the 29 roots 372 functions are definitions, 305
  before those were read; a load of a one-function file takes the same 2 s and 26 s.
- The two readings (`load --both`) over what the examples, the library, the formatter and the
  imp model write — 473 functions, the 65 lambdas they lift, 12 supplied `realize` bodies: 550
  programs, each one text both ways. Over the pins' 341: 340, and one the classifier does not
  read (a package's field at its constant). Of the 473 functions alone, as the classifier came
  to read more: 341 the same, 10 different and 122 not read; 370, none and 103 once it took
  an operator's entry from its operands; 402, none and 71 once it read what is written and
  erased; 473 once it read a function as an argument. One function of the 473 left a runtime
  argument to the elaborator (`Byte.decEq`: `BitVec.toNat`'s width, an implicit binder of
  type `Nat`). No load of the 545 roots changed with the last step.
- The Rust evaluator's reader over the same 59 roots, against the loader's program (the
  canonical text, the formatter's two directories linked on both sides; 773 lines: 705
  functions, 62 types, 6 externs): 501 lines the same, none different, 272 functions not read
  — 80 instances, 65 lifted lambdas and the 76 functions that call a template; the 43 functions
  derivations write and 8 that call one. 51 of the 59 roots read whole, the imp model's 174
  declarations and the formatter's binary, 173, among them. calc's closure, 59 declarations:
  read and run over five inputs in 4 ms, where the loader's load of it takes 39 s on the
  bootstrap. Over the 29 toolchain roots, 146,322 declarations, its text is the loader's; it
  reads the loader's own closure, 9,161 declarations by the table of Init's facts, in 0.29 s.
- Suite: 52 entrypoints, eight at a time: 1,061 s on the bootstrap (7,725 s of entrypoint
  time), 212 s on the binaries (1,265 s); it was 740–870 s and 135–150 s while the toolchain
  stood on a prelude of its own, and 1,014 s and 204 s while a file that cited nothing of
  Init loaded without it. The parity test loads its 29 closures eight at a time, 655 s on
  the bootstrap and 86 s natively: one after another they took 64 minutes on the bootstrap.
  Loader pins on one shared Init base, each case loaded twice: 21 s native, about 190 s on
  the bootstrap. The native tie: 1,336 s, 858 s before every load read Init.
- Formatter binary: 591 sources in 3.8 s, a 26 MB file in 9.2 s. Reformat at 100 columns: 46,669
  to 65,525 lines over the gated tree, +40% (80 columns and one argument a line: +78%).
- The engine closes 54 of calc's 100 claims unaided.
- `Symbol` as an ordinary type, on a scratch loader (2026-11-16; the loader built by the
  present one, a function the checker refuses kept as a program with the refusal, and a typed
  stand-in for every function without a definition so that each is judged on its own). Over
  the 29 toolchain roots, 9,570 functions, of which 4,792 are the generated rows of
  `k/accel_pins.shard`: 372 definitions as the tree stands; 6,682 with `Symbol` ordinary and
  no source changed; 6,896 with two types moved above their first use; 7,371 with three more
  moved and the three arm types of the program representations written as pairs (133
  sites). Types in programs only: 293, 97, 66, 19. Of the 4,778 written functions 3,283 are
  then definitions. The 2,199 left: a string literal used as bytes 1,361 (704 of them
  generated rows); behind the loader's state 290; an integer measure 189; a group without a
  measure on every member 173; a bare bit or division primitive 47; a recursion with no clause
  34; a `match` whose type must be written 33; a stated structural recursion that is not one
  20 (9 in K: `open_pis` recurses on an instantiated body); a callee still without a definition
  31; others 21. By file, definitions of functions: `prog` 40 of 49, `lower` 20 of 60, `cgen`
  33 of 84, `erasure` 103 of 151, `ev` 95 of 140. Time, native: the two loads that cover the
  roots 1,803 s and 2,098 s, where the present loader takes seconds; in five profiles K is at
  most 0.2% of it and the elaborator 0.7%, the rest the list of functions waiting on a later
  declaration and the runtime's symbol table (`OPEN.md` §1). With the generated rows put in an
  order where none cites a later one, and nothing else changed, the first load's K root takes
  53 s for 1,754 s and the second load 125 s and 6.3 GB, where the present loader takes 16 s
  on the same roots; a profile of that whole load: allocation 33%, name hashing
  (`name.shard` `mix`, a call a byte) 27%, maps 10%, the symbol table and a symbol's bytes
  8%, K's own functions and the elaborator under 2% each, the waiting list nothing. The
  present loader's 17 s on those roots divide the same way: allocation 33%, name hashing 21%,
  the symbol table 10%, maps 8% — the table was then searched one symbol after another; found
  by a hash of the text (`rt.h`, `rt_intern`) the same load takes 13.4 s for 16.7 s, its output
  the same; with a citation's bytes hashed once for all the names it may stand for
  (`scope.shard` `scope_keyed`, K's `env_find_at`) 9.4 s, and under the Rust evaluator the load
  of `elab.shard` with K's directory 67 s for 99 s. Of the 9.4 s: allocation and collection
  48%, each file's demand of Init 28% (its candidates rendered and compared as text, the index
  searched over lists of bytes), the environment's probes 11%, the primitive table built again
  at each lookup 6%. Nothing was run with the ordinary `Symbol`, and the Rust reader was not
  changed.
- A symbol as the engines' interned id against a symbol as an ordinary cell holding its bytes
  (2026-11-16, scratch trees; same sources, same inputs, the outputs identical in every pair).
  Native, a loader that has the checker read every toolchain function, over 24 roots and K's
  directory: 136.8 s and 6.29 GB interned, 134.7 s and 5.51 GB ordinary. Native, K's replay
  of the whole Init export: 484 s of CPU and 26.6 GB interned, 510 s and 27.7 GB ordinary. On
  the bootstrap, the toolchain's sources rewritten to an ordinary `Symbol` and the Rust reader
  made to forget the built-in: `loader_test` 449 s to 468 s, `loader_pins_test` 210 to 230,
  five more tests that link the loader 1 to 6% slower, the loader over the std root 116 to
  123; `ev_test`, small and all symbols, 4 s to 8 s. Of 705 million dispatches of one loader
  run, 3 million are the three symbol primitives.
- The build's chain (2026-11-17, dev box). The loader's own closure, 9,182 declarations with
  K's directory: emitted on the bootstrap in 144 s as a checked load and 108 s `--unchecked`
  (two runs side by side); by the loader's binary in 10 s, the C text — 34 files, 366,000
  lines — byte for byte the bootstrap's; `cc -O2` on it 69 s, one process over 31 parts, and
  the binary byte for byte the one built from the bootstrap's text. `v3/build.sh --all`, 24
  roots at a time: 29 binaries in 288 s — the loader's emit 107 s and its `cc` 67 s, then an
  emit of 11 to 32 s and a `cc` of up to 81 s for each other root. `v3/build.sh --tie` on
  that build, the bootstrap emitting 28 roots again and the binary the loader's: 174 s, 29
  the same. With every root on the bootstrap (`--all --bootstrap`, what CI builds) 246 s,
  and the tie after it, the binary emitting each root again, 61 s. At 8 roots at a time, the
  script's default: the chain 336 s and 19 minutes of CPU, every root on the bootstrap 397 s
  and 47 minutes — the chain waits for the loader before it starts the rest, so with a core
  free for every root the bootstrap's build is the shorter. On CI (#733, read from the
  `native` job's log): the build 591 s where it was 703 (#729), the tie 81 s, the job 1,766 s
  for 1,783; the pipeline's longest job is `v3`, 1,845 s. The checked and the unchecked reading of the loader's closure gave C text in
  another order (88 of 9,177 functions: a checked function that cites a later one is settled
  later) and, order set aside, two functions in another shape: `kernel.util.is_ws` and
  `is_digit` passed a comparison to `bool_or` and `bool_and`, declared below them, and the
  reading of programs alone does not make such a comparison a `Bool` (`OPEN.md` §1). The
  two helpers now stand above their callers, and the three texts — the bootstrap reader's,
  the checked load's, the unchecked load's — are one for every root.
- The compile of the C text (2026-11-17, dev box, gcc 16.2, 24 processors). The loader's
  text, 367,000 lines: `cc -O2` on it as one translation unit 66 s; as 32 units 73 s of CPU
  one after another, 11.7 s at 8 side by side, 7.4 s at 24, the largest unit 4.9 s alone. The
  binary of the units against the binary of the one unit, on the checked load of the
  loader's closure, six runs each: 7.75 s and 7.71 s of CPU, the outputs identical; 6.4 MB
  for 5.6. The loader's own rebuild is then 117 s for 174 — the emit 110, the compile 7 —
  and `v3/build.sh --all` 206 s at 8 roots at a time and 207 s at 24, for 336 s and 288 s.
  With the allocator's reuse of a freed cell inline in every unit as well, the same load was
  5% shorter in three runs and the binary 8.2 MB; not built. On CI (#736, read from the
  jobs' logs): the build of the 29 binaries 428 s where it was 591 (#733) — the loader's emit
  383 s, its compile 40 s —, the `native` job 1,610 s for 1,766 and `replay` 1,737 s for
  1,781; the pipeline's longest job is `v3`, 1,864 s, which builds nothing of the inventory.
- The ordinary `Symbol` as landed (2026-11-18, dev box). The loader's closure, 8,834
  functions: the checker holds 2,438 as definitions where it held 320, reads the types of
  4,963 more, and does not read 1,433. The first checked load of the rewritten sources
  refused 24 functions at their own text and 854 as their callers: a `match`, a list
  literal, a comparison or a negative numeral bound by a `let` that stated no type (17), a
  constructor with its type's name in such a `let` (4), Expr's constructor `Sort` read as
  the form, a helper of K's view used at another type, and one function with more
  program-only callees than the loader read again for (the bound was 16; it is 1,024). The
  checked load of that closure on the loader's binary: 63 s alone, 8 s before; 299 s while
  K's 4,800 generated rows stood in an order where a row cited later ones. All 29 roots
  loaded checked, 12 at a time, with the eight small ones on the bootstrap too
  (`toolchain_check.sh`): 226 s, 73 s before. The loader's emit on the bootstrap 127 to
  130 s for 107 to 110 — the 3,600 literal conversions —, `v3/build.sh --all` 238 s for 206.
  The emit tie 184 s; the native tie 314 s for 216; the suite 255 s on the binaries for 230
  and 982 s on the bootstrap for 905. The table of Init's facts the bootstrap reads the
  toolchain by is 36 lines for 155: a quoted name was a symbol of the source and counted as
  a citation of Init. The Init index built by the bootstrap from the rewritten driver is
  byte for byte the one it replaced. On CI (#739 against #738, read from the jobs' logs):
  each of the three long jobs built the Init index again on the bootstrap, the driver's
  text having changed, 1,548 s in `native` and within 15 s of that in the other two; that
  set aside, `native` 2,255 s for 1,707, `v3` about 2,180 s for 1,830 and `replay` about
  1,850 s for 1,786, so the pipeline's longest job is `native` and a pipeline is 38 minutes
  for 31. In `native`: the build 521 s for 439 (the loader's emit
  469 s for 395), the emit tie 51 s for 43, the toolchain's check 329 s for 146 at 24 roots
  at a time, the native tie 758 s for 485, the suite on the binaries 445 s for 441. The
  native tie is as long as its longest workload, the loader pins' harness on the bootstrap:
  700 s for 446, and 56 s for 37 on its binary; the tie's other workloads are within 10%
  of what they were. In `v3` the suite's longest entrypoint, the load of the imp model, is
  2,017 s for 1,680. Where the harness spends it, by the runtime's counters on its binary
  (dev box, 17 s, 3,231 million calls): `int_list_eq` 209 million, the first of all;
  `byte_ints`, a literal's conversion, 153; `chars_of_sym` 121; `sym_eq` 48; `utf8` 27;
  `sym` 16 — a symbol is compared byte by byte, and a `(sym "x")` is built at every
  evaluation.
- What stands between the toolchain's functions and a definition (2026-11-18, the checked
  load of the loader's closure, each function without one followed through the callee its
  record names to the function the chain starts at). Of the 8,834 functions 4,792 are the
  generated rows of `k/accel_pins.shard` and 4,041 are written. Written: 1,450 definitions,
  1,203 type-checked without one, 1,388 not read; K's own 630 are 259, 371 and none, the
  3,411 outside K 1,191, 832 and 1,388. K's `whnf`, `infer`, `is_def_eq`, `env_find` and
  every constructor of a term (`mk_app`, `mk_const`, …) are among those without one; what K
  has as definitions is accessors, small predicates and the names of constants. Where the
  2,591 written ones without a definition start: 1,388 at a signature that names one of 95
  types the checker does not read (52 `bad_binder`, 43 `bad_shape`: two types declared below
  their first use, `Gen` in `elab.shard` and `Req` in `reader.shard`, and four groups of
  types that name each other); 905 at one of 41 functions that use a
  primitive with no form in the logic (`band`, `bshr`, `ediv` on an `Int`) — `name.mix`,
  the hash of a name, 276; `intmap.im_find` 270; `util.show_nat_go` 206; `json.parse_int`
  37 —; 280 at a recursion the checker does not take as written (`group_measure` 138,
  `measure_type` 120, the `realize_` reasons 21). All 3,804 generated rows without a
  definition start at `name.mix`. A chain names the first callee without a definition, so a
  function counted at one start may meet another behind it. With each function judged on
  its own — a stand-in constant for every callee without a definition, the two types moved
  and the literals converted — the scratch loader gave 3,283 of 4,778 written functions a
  definition, 69%.
- The two types moved above their first use (2026-11-18, the same load): 331 functions more
  are read — written, 1,525 definitions, 1,459 type-checked without one, 1,057 not read; 64
  types are programs only. The checker refused eleven of the functions it then read, ten
  for a `match` in a place that gives it no type (bound by a `let` with no type stated, a
  scrutinee, a condition, an argument of `append`) and one for a constructor that has its
  type's name; they state the type now. The 64 types stand behind four groups that name
  each other, which no order of declarations reads: `prog.shard` `ETerm` and `EArm` (43
  types behind them), `lower.shard` `LwE` and `LwArm` (13), `ev.shard` `LTerm` and `LArm`
  (10), and the loader's `Load`, `Module` and `ForkPt`. The checked load of the loader's
  closure is 116 s for 68, and all 29 roots, 12 at a time, 380 s for 226.
- The bit-level operators with a meaning, on a scratch loader (2026-11-18; nothing of it is
  in the tree). The scratch: `and`, `or`, `xor` on `Int` as three definitions over
  `Nat.land`, `Nat.lor`, `Nat.xor` by the operands' signs; `band bor bxor bshl bshr ediv`
  read by the elaborator as operators — those three at `Int`, `Int.shiftRight`,
  `Int.shiftLeft`, `Int.ediv` —; five rows that run them as the engine operations they are.
  The checked load of the loader's closure: 6,498 definitions for 2,513 — all 4,792
  generated rows for 988, and of the written functions 1,706 for 1,525 (K's own 306 for
  259); the name hash and every constructor of a term are definitions. The load takes 114.9
  s for 114.7: no longer. The program it yields is the Rust reader's text at every use of
  the five bit operators; the bare `ediv` comes out as `Int.ediv`, in nine functions. What
  the scratch met: a row of the registry speaks for a constant of Init alone
  (`erasure.shard`, `erase_const`), so the three definitions were first accepted and still
  left `band` a program; Init's shifts take a `Nat` count, and three functions pass an
  `Int` they computed; the definitions as written rest on `propext`, by their `if` on a
  comparison of integers, and 8,187 accepted declarations with them. With the int map's
  lookup and insert stating the measure they have — the map, a child at each call — 6,568
  definitions, written 1,776 (K's 335). What the rest then starts at: 1,057 the groups of
  types that name each other; 731 an integer measure (`util.show_nat_go` 273,
  `unify.inst_level_go` 169, `intmap.im_split` 101 — which does not end on a negative key
  as written); 344 a group of functions that call each other (`expr.expr_eq` 227); 78 a
  numeral under a constructor pattern.
- The bit-level operators as landed (2026-11-18, dev box). The checked load of the loader's
  closure, 8,853 functions: 6,512 definitions for 2,513 — every generated row of
  `k/accel_pins.shard`, and of the 4,061 written functions 1,720 for 1,525 (K's own 630:
  306 for 259) —, 1,261 type-checked without one, 1,080 not read; in 116 s for 115. 8,062
  of its accepted declarations list `propext`. What the functions without a definition
  start at: 1,059 the groups of types that name each other; 947 an integer measure — 490
  of them the int map's lookup, which recurses on a child of the map and states `(measure
  k)`, 233 `util.show_nat_go`; 208 a group of functions that call each other; 76 a numeral
  under a constructor pattern. The three readings of every toolchain root — the Rust
  reader's, the loader's of programs alone, the checked load's — are one text; one use of
  `/` read otherwise in the loader's own, its first operand a function declared below
  (`OPEN.md` §1), and the two constants stand above it now. All 29 roots loaded checked,
  12 at a time: 402 s for 380. `v3/build.sh --all` 267 s, the emit tie 314 s, the
  native tie 321 s, the suite 234 s on the binaries and 1,021 s on the bootstrap. On CI
  for the type move before it (#743 against #739): `native` 2,419 s for 2,255 — the
  toolchain's check 505 s for 329 —, `v3` 2,203 s, `replay` 1,851 s: a pipeline is 40
  minutes. For this landing (#745): `native` 2,469 s — the build 529 s, the toolchain's
  check 508 s, the native tie 789 s —, `v3` 2,231 s, `replay` 1,860 s.
- The int map's lookup and insert on the map's structure (2026-11-18, dev box, a loader built
  from the tree). The checked load of the loader's closure: 6,578 definitions for 6,512 — of
  the written functions 1,786 for 1,720 (K's own 335 for 306) —, 1,195 type-checked without
  one for 1,261, the same 1,080 not read; in 116 s, as before. The lookup was the first
  function without a definition under 490 functions, and 66 gained one: the others call a
  second such function. What the functions without a definition start at now: 1,059 the
  groups of types that name each other; 733 an integer measure — `util.show_nat_go` 273,
  `unify.inst_level_go` 169, `intmap.im_split` 101 —; 347 a group of functions that call
  each other (`expr.expr_eq` 227); 78 a numeral under a constructor pattern
  (`json.parse_int` 38). The three readings of every toolchain root are one text.
- The pilot of three integer measures (2026-11-18, dev box, a loader built from the tree).
  The checked load of the loader's closure, 8,854 functions: 6,786 definitions for 6,578 —
  of the written functions 1,994 for 1,786 (K's own 376 for 335) —, 987 type-checked without
  one, 1,081 not read, no obligation pending; in 77 s for 116. The same loader on the
  sources before takes the 116 s: a checked function is read again for each callee that is
  a program only (`OPEN.md` §1), and `show_nat`, the int map's insert and `inst_level` are
  callees of hundreds. What it took: eight facts (43 lines); six proofs — one step after the
  introductions for the two counters' and the digit's obligations, a case split and two
  citations for the two keys'; the two changes of the loader (a build passes proofs over, an
  obligation is stated over type parameters). What the functions without a definition start
  at now: 1,060 the groups of types that name each other; 425 an integer measure, which 96
  functions state (`unify.inst_go` 170); 427 a group of functions that call each other, 91
  functions (`expr.expr_eq` 244); 82 a numeral under a constructor pattern. 9,022 accepted
  declarations list `propext`. All 29 roots loaded checked, 12 at a time: 258 s for 402; the
  suite 229 s on the binaries and 983 s on the bootstrap, for 234 and 1,021. On CI for the
  int map's two lines before it (#746): `native` 2,469 s, `v3` 2,192 s, `replay` 1,871 s.
- The bulk of the integer measures (2026-11-18, dev box, the pilot's loader). The checked
  load of the loader's closure, 8,855 functions: 7,011 definitions for 6,786 — of the
  written functions 2,219 for 1,994 (K's own 403 for 376) —, 762 type-checked without one,
  1,082 not read, no obligation pending; in 66 s for 77. The 96 functions restated were the
  first without a definition under 425 others, and 225 functions gained one: most of the
  others stand under `expr.expr_eq` now, with 349. What the functions without a definition
  start at: 1,061 the groups of types that name each other; 569 a group of functions that
  call each other, 93 functions; 88 a numeral under a constructor pattern; 74 a recursion
  the checker does not take — on no part of the structural argument, or with no measure —;
  16 an integer measure, the seven left. 116 functions more state an integer measure where
  the checker does not get to it: 57 behind a callee that is a program, 52 behind a
  signature it does not read. 9,756 accepted declarations list `propext`. The three agents
  took 17, 21 and 29 minutes and 152, 104 and 202 tool calls. An edit of `index.shard`,
  proofs alone, sends the Init index to be made again by its stamp: 11 minutes on the
  bootstrap here. All 29 roots loaded checked, 12 at a time: 235 s for 258; the suite 225 s
  on the binaries and 920 s on the bootstrap. On CI for the pilot (#747): `native` 2,447 s —
  the toolchain's check 363 s for 508 —, `v3` 2,199 s, `replay` 1,868 s. On CI for the bulk
  (#748): `native` 4,068 s, `v3` 3,770 s, `replay` 3,456 s, each with the Init index made
  again first, 1,582 s on the runner; `native` without it 2,486 s — the build 533 s, the
  toolchain's check 335 s, the byte-tie 967 s for 897 and for 789 before the pilot. The
  byte-tie waits for the loader pins' harness on the bootstrap: 899 s there for 833, and
  343 s for 333 on the dev box, where it did not grow. So a pipeline is as long as it was:
  what the toolchain's check gave back the byte-tie took on the runner.
- `expr_eq`'s group a definition (2026-11-18), on the binaries: of the loader's 8,855
  functions 7,122 are definitions for 7,011; of the 4,063 written, 2,330 for 2,219; of K's
  own 630, 460 for 403. A first count had 349 functions at or behind the group; 111 took a
  definition, 93 by the group alone and 18 more by four counters it uncovered. 165
  obligations of 111 functions, none pending; 10,297 accepted declarations list `propext`,
  none `Classical.choice`. What the 1,733 without a definition start at: 1,061 the types
  that name each other; 247 a group of functions that call each other with a structural
  clause or none, 95 functions in 43 groups; 195 six groups the loader reports as each
  member waiting on the next, five of them over an integer depth or fuel — the unifier's
  `assign` 83, K's `infer` 50, `whnf_core` 38 and `is_def_eq` 15, `sexpr.shard` `read_expr`
  5, `record.shard` `rewrite` 4; 89 a numeral under a constructor pattern; 83 a recursion
  the checker does not take; 53 an integer measure, 21 functions. The checked load of the
  loader's closure is slower by it, 107 s for 71: K's directory 78 s for 31, `k/tc.shard`
  alone 63 s for 18 — every count of the reader and the elaborator there some 3.5 times
  what it was, 53,122 readings of a function for 17,754, nearly all of them the group
  search's (`probe_fn`, 51,366 calls for 15,824); a build's reading of the same closure, 8 s,
  is not changed. All 29 roots loaded checked, 12 at a time: 467 s for 235. The byte-tie
  563 s for 363: it waits for the loader pins' harness on the bootstrap, 537 s for 343 (on
  the binary 25 s for 19) — three of its pins load K's view, and with it `expr.shard`,
  checked; how much of the 194 s is theirs is not measured. The suite 237 s on the binaries
  and 974 s on the bootstrap, for 225 and 920. On CI (#750): `native` 3,107 s for 2,486 —
  the toolchain's check 524 s for 335, the byte-tie 1,386 s for 967, its harness on the
  bootstrap 1,296 s for 899 —, `v3` 2,126 s, `replay` 1,892 s: a pipeline is 52 minutes
  for 41.
- The search for a group keeping its readings (2026-11-18), on the binaries: the checked
  load of the loader's closure 44 s for 107 (71 before `expr_eq`'s group was a definition),
  `k/tc.shard` 6.6 s for 59; all 29 roots loaded checked, 12 at a time, 151 s for 467 (235).
  The loader before it and the loader with it, on the tree before it, record for record and
  exit for exit: the 29 toolchain roots, 4,171 s of load for 1,355; and each of the 542
  source files of the pins, the examples, the library and the tools loaded as a root — 317
  load, 225 fail, alike; the 11 files of the imp model were not among them. Each of four
  rules that forget a reading has a pin that fails on a loader built without it
  (`mutual_forward_after`, `mutual_callee_settles`, `mutual_type_between`,
  `mutual_use_between`); the rules at a `trusts`, an import, a fetch
  from Init, a file's end and in a directory's implementation have none — each drops every
  reading kept. The loader's closure with it: 8,878 functions, 7,134 definitions, 12 of the
  23 the change adds among them; 44 groups without a measure, the pair that collects the
  names a form cites one of them. The gate: the byte-tie 534 s for 563 — still not the 363 s
  it was: it waits for the loader pins' harness on the bootstrap, 510 s for 537 (343 before
  the group), which this does not touch; a checked load of `expr.shard` on the binary is
  4.6 s for 3.4 by the group's definition and its proofs, and three pins load it. The
  suite 225 s on the binaries, 946 s on the bootstrap. On CI (#752): `native` 2,840 s for
  3,107 (2,486 before the group) — the toolchain's check 280 s for 524 (335), the byte-tie
  1,362 s for 1,386 (967), its harness on the bootstrap 1,274 s for 1,296 (899) —, `v3`
  2,114 s, `replay` 1,866 s: a pipeline is 48 minutes for 52, and 41 before the group.
- Where the byte-tie's time since `expr_eq`'s group went (2026-11-18), on the bootstrap. The
  loader pins' harness on the tree before the group and on today's, side by side, each
  line's time taken: 362 s and 522 s, and every case as long as it was but the three that
  load K's view (`k_client_reach`, `k_client_admit`, `k_client_transfer`) — 33 s each
  before, 60 s now, each loaded twice: 163 s of the 160. Such a load is 14 modules, K's
  directory not among them; it accepts 1,482 declarations for 1,172, all 310 new ones in
  `expr.shard`, 229 of them theorems: 182 the equations of `expr_eq_core` (121, one for each
  pair of constructors) and `ing_is` (61). One of the three loaded alone by `load.shard`,
  30 s of each figure the evaluator's start: 65 s with `expr.shard` as it was, 65 s with the
  size derived and nothing measured by it, 89 s with the group measured and its proofs
  absent, 93 s with them. With no key made for an accepted theorem, on a scratch loader:
  60 s before the group and 68 s with it, where the same batch had 68 s and 96 s — of the
  28 s a load, 21 are the keys of the new theorems, 8 their definitions, their checks and
  their proofs. The count of calls says the same: 825 million more with the group, some
  two thirds of them the hashing of names from their bytes; `req_walk` takes 1,034,000
  steps for 309,000 and reaches a declaration some 50,000 times for 22,000. A walk that hashes a name
  once a step and asks what it has seen first, on a scratch loader: the same records, 85 s
  for 96. On the binary, the loader's own closure loaded checked: 47.5 s, and 33.3 s with
  no key made, 11,469 of them. Nothing is changed in the tree.
- The keys by a walk that keeps each declaration's part (2026-11-18). The loader before it
  and the loader with it, on the tree before it, record for record and exit for exit: the
  29 toolchain roots, and each of the 557 other source files loaded as a root, the imp
  model's 11 among them — 332 load, 225 fail, alike. Three loads side by side, each way:
  one load of K's view on the bootstrap 61 s for 86, and 57 s with no key made — the keys
  4 s for 28; the loader's own closure checked on its binary 38.2 s for 49.3, and 35.1 s
  with no key made — 3 s for 14. What they still cost there is lookups at a key, the
  comparison of names in a bucket, and the hashing that is left (a statement's own
  constants, a file's parameters). `loader_test.shard` holds the key of `main.three_rfl`
  beside that of `a.two_rfl`, a walk that meets in the memo what another file's walk left;
  a loader whose memo answers a wrong part fails both. The gate: all 29 roots loaded
  checked, 12 at a time, 128 s for 151; the byte-tie 383 s for 534, its harness of the
  loader's pins 362 s on the bootstrap for 510 and 20 s on the binary for 24 — 363 s and
  343 s before `expr_eq`'s group was a definition; the suite 231 s on the binaries and
  979 s on the bootstrap, for 225 and 946. The loader's closure with it: 8,892 functions,
  7,147 definitions — 14 of the 15 functions the change adds, `req_deps` gone —, loaded
  checked in 36 s alone for 44. On CI (#755): `native` 2,426 s for 2,840 (2,486 before the
  group) — the toolchain's check 218 s for 280 (335), the byte-tie 1,016 s for 1,362 (967),
  its harness on the bootstrap 944 s for 1,274 (899) —, `v3` 2,189 s, `replay` 1,846 s: a
  pipeline is 41 minutes for 48, as it was before the group.
- The toolchain's types that name each other, in the logic (2026-11-18). Of the 64 types of
  the loader's closure that were programs only, four groups name each other — `prog.shard`
  `ETerm` and `EArm`, `ev.shard` `LTerm` and `LArm`, `lower.shard` `LwE` and `LwArm`,
  `loader.shard` `Module`, `Load` and `ForkPt` — and the other 55 only name one of them; of
  the 1,070 functions unread for such a type, 996 rest on the first group. K took the shape
  before anything was built: a block of two with one under `List`, declared by hand (now a
  case of `nested_test`). With the groups admitted where their first type stands, no source
  form of a type moved, and the closure is 8,940 functions for 8,892: 7,641 definitions for
  7,147 (written, 2,849 for 2,355), 1,265 type-checked programs for 654, 34 unread for
  1,091, no type a program only. Of the 1,070: 460 definitions, 599 type-checked programs —
  540 for a callee that is a program, 26 in a group without a measure, 16 at an integer
  measure —, 6 unread still, each a function above the type its signature names, 5 replaced.
  Their first reading met 16 matches with no type from their position and 7 constructors
  written as their type's name in a `let`, each rewritten, and one error: `reader.shard`
  `read_decl_autos` gave an empty list for the producers of a `def`, an `abbrev` and an
  `opaque`. One comparison bound at `Bool` read as another program than the bootstrap's
  until written `(if c true false)`; the toolchain's check found it, in ten roots. The
  checked load of the loader's closure on its binary: 76 s with every waiting function read
  again after each function that loads, where it was 36 s before the types — the definer's
  reading of a function called 68,484 times for 24,249, the loading of one 45,017 for 16,932
  —, and 49 s with a waiting function left unread while its callee has no declaration; 5 s
  of the 49 are the keys, 12,628 of them. The loader with that and the loader without, on
  the tree as it is, record for record and exit for exit: the 29 toolchain roots and each of
  the 557 other source files. The loader before the types and the loader with them, on the
  tree before: 551 of the 557 other files alike; the 6 others are pins that made a
  program-only type by naming a type declared below it (`type_e_only`, `impl_e_only`,
  `route_sig_callee`'s view and root, the readings' two fixtures), which now name one below a
  `use`. Each of the seven new pins fails on the loader before the types. The gate: all 29
  roots loaded checked, 12 at a time, 166 s for 128; the emit tie 320 s for 290; the
  byte-tie 402 s for 383, its harness of the loader's pins 380 s on the bootstrap for 362
  and 22 s on the binary for 20; the suite 241 s on the binaries and 1,048 s on the
  bootstrap, for 231 and 979. On CI (#757): `native` 2,463 s for 2,426 — the build of the 29
  binaries 553 s for 523, the toolchain's check 261 s for 218, the byte-tie 990 s for 1,016,
  its harness on the bootstrap 916 s for 944 —, `v3` 2,160 s, `replay` 1,835 s: a pipeline is
  42 minutes for 41.
- A size for types that name each other, and the recursion the programs lack (2026-11-19).
  Read off the call graph of the loader's closure (8,940 functions, 1,299 of them programs)
  by the shape of each recursive call: 455 programs do not recurse and wait on a callee, 13
  have another reason, 205 recurse as the checker takes it and wait on a callee, and 626
  recurse and lack something, in 220 units — 164 (297 functions, some 770 calls) where every
  call is on a part of a parameter or a counter less one, 13 (64) by a counter and then a
  list, 43 (265) where that reading saw no descent. Of the 113 groups among the programs, 46
  descend on one parameter per member. With `(derive ETerm size)` and the three walkers
  `calls_acc`, `calls_all`, `calls_arms` measured, 16 proofs: 8,944 functions, 7,653
  definitions for 7,641, 1,291 programs for 1,299 — the three, `calls_of`, and four of the
  loader's that waited on it alone; four functions the change adds —, 181 obligations of 114
  functions for 165 of 111. The checked load of the loader's closure, the sources before
  against the sources after on one development loader, twice: 57 and 54 s against 58 and
  52 s. The engine on the 16: 15 unaided, in 3.5 s with the load; the entries it wrote for
  the rows with a wildcard did not read back — the binder's name, `_ wildcard`, stood in
  `intro` as two —, which `engine.shard` `binder_name` now names by position. The 43 units
  read one by one are in `OPEN.md`; of its first kind, the classifier's `c_type` and its
  eight, with the four pairs under them, restated in a scratch tree: all 17 defined, 25
  programs of `classify.shard`'s closure fewer, 40 obligations, the engine 33 of them — six
  of the seven left close by the fixed lines once the two hypotheses of a row under two
  matches have different names, which the engine gives the same; the seventh needs a lemma
  about `live_arm`. The gate: all 29 roots loaded checked, 12 at a time, 154 s for 166; the
  emit tie 361 s for 320 and the byte-tie 430 s for 402, both with scratch loads running
  beside them; the suite 269 s on the binaries and 1,027 s on the bootstrap, for 241 and
  1,048. On CI (#760): `native` 2,487 s for 2,463 — the build of the 29 binaries 548 s for
  553, the toolchain's check 269 s for 261, the byte-tie 1,007 s for 990, its harness on the
  bootstrap 934 s for 916 —, `v3` 2,149 s, `replay` 1,850 s: a pipeline is 42 minutes for 42.
- The plain recursion restated, and a measure in several parts (2026-11-19). Read off the
  call graph at the commit before (8,944 functions, 1,291 of them programs): 120 units (257
  functions) where every recursive call is plain and nothing under the unit lacks anything,
  and 49 more that stand above a unit of another kind. Restated bottom-up by file in nine
  batches, each a set of files in a worktree of its own, held to the loader's program text
  byte for byte and to a checked load with nothing pending: 281 functions and 741
  obligations in 36 files, 16 of the functions in the six groups measured in several parts.
  Now 8,958 functions — 14 the definer's change adds —, 8,133 definitions for 7,653, 825
  programs for 1,291, 922 obligations of 394 functions for 181 of 114; in K's own directory
  151 programs for 170. The definer's change alone, over the loader's closure on one
  development loader: no record of another module differs but the wording of one refusal,
  in 38 records. One stored proof file stood on modules that gained obligations and was
  written again (`v3/examples/tactic/use_split.auto.shard`: the policy part of six keys).
  The gate: the 29 binaries built in 258 s; all 29 roots loaded checked, 12 at a time, 200 s
  for 154; the emit tie 317 s and the byte-tie 419 s, for 361 and 430 with scratch loads
  beside them and 320 and 402 before that; the suite 242 s on the binaries and 993 s on the
  bootstrap, for 269 and 1,027. The batches' workers: nine, each 139 to 219 thousand tokens
  and 9 to 23 minutes, none restarted for its work; the first six were started twice, their
  worktrees having been made at the pushed commit and not at the one their brief named. On
  CI (#762): 44.8 minutes, the `native` job 44.1, `v3` 35.4, `replay` 31.1.
- The level functions and K's checker restated (2026-11-19). Read off the call graph, 588 of
  the 825 programs stood above `level.shard`'s three; defined, they took 10 functions out of
  the programs, and K's 60 then stated a reason of their own (an integer measure). By what
  the rest lacked, the programs standing above each kind and those it alone kept: a numeral
  under a constructor pattern 425 and 72 (21 functions); a fact about a helper 414 and 148
  (64); a walk of the environment with no bound 316 and 79 (13); K's checker 149 and 73
  (60); K's other walks and searches 84 and 8 (13); the elaborator's group 182 and none; the
  erasure's 114 and none. With the checker: 8,960 functions, 8,218 definitions for 8,133,
  742 programs for 825, 1,120 obligations of 457 functions for 922 of 394; in K's own
  directory 78 programs for 151. The checker's 189 obligations were stated by the loader at
  the first load with the measures on, and its proofs checked at the first load with them
  written; K's directory loads checked in 26 s for 18 on the development loader. The gate on
  the dev box: the 29 binaries built in 281 s; the Init replay 413 s, 57,977 accepted and
  none exhausted under the checker's new tests; all 29 roots loaded checked in 255 s for
  200; the byte-tie 484 s; the suite 250 s on the binaries and 1,138 s on the bootstrap.
  One step failed and was mended: the table of Init's facts lacked `Nat` and its two
  constructors, which the weight's `def` cites (`parity_test.sh`, 399 s on the bootstrap).
  On CI (#763): 47.9 minutes, the `native` job 47.9, `v3` 35.9, `replay` 31.2.
- The numeral rows restated (2026-11-19). 742 programs before; 686 with the 21 functions'
  bodies changed — 56 out, the 21 and those that waited on them alone —, and no function
  refused for the row any more; 672 with the six units that opened to the forms already in
  use (14 obligations, no body changed). With them 8,962 functions, 8,290 definitions, 1,134
  obligations of 464 functions. Checked on the dev box before the push, by ruling 17: the
  29 binaries built in 279 s, all roots loaded checked in 422 s beside the suite on the
  binaries, 386 s, 52 entrypoints; then for the six units the loader's program text against
  that build's, byte for byte. On CI (#764): 77.2 minutes for the pipeline before's 47.9 —
  `native` 76.1, `v3` 62.1, `replay` 57.7; the `v3` job's build of the Init index took 27
  of them. The cause was not found: the runner is a pod of the cluster, not the dev box,
  and the next pipeline ran beside this one only for its last 25 minutes.
- K's walks and searches (2026-11-19). 672 programs before, 616 after: the 13 functions and
  those that waited on them alone. Now 8,965 functions, 8,349 definitions, 1,153 obligations
  of 476 functions; of the functions of K's directory one is a program, for 57. Checked on
  the dev box before the push, by ruling 17: the 29 binaries built in 296 s; then side by
  side the Init replay, 661 s for 413 alone — 57,977 accepted and none exhausted with a
  heartbeat spent at each binder, the bootstrap and the binary byte for byte on its first
  100,000 lines —, all 29 roots loaded checked in 477 s, and the suite on the binaries, 354
  s, 52 entrypoints. The state's check judges 322 functions of K with the twelve primitives
  it had, and the generator of the reference rows prints the committed table byte for byte
  (`t0 --pins` over the export's first 36 chunks, 105 s on the binary). The first build
  failed 11 of the 29 binaries on the user's quota of `/tmp`, where the compiler writes its
  temporary files; with `TMPDIR` on the home disk it built. On CI (#765): `native` 48.6
  minutes, `v3` 61.9, `replay` 27.4 at its second run — the first ended in 28 s at the
  checkout, the runner's pod not resolving the GitLab host, and the job was run again.
- The helper facts (2026-11-19). 616 programs before, 471 after: 29 units (a function, or a
  group) and those that waited on them alone. They opened in three rounds, each read off a
  load of the whole closure: the fourteen units of the facts and the two readers of a
  proposition, 543 programs left; the unifier's twelve and nine functions with an integer
  counter that had stood directly above, 479; one more counter and two functions above
  their type, 471. Now 8,963 functions, 8,492 definitions, 1,319 obligations of 522
  functions; three functions are not read, for 13. Checked on the dev box before the push,
  by ruling 17: the state's check; the 29 binaries built in 264 s; then side by side the
  Init replay, 661 s, 57,977 accepted and none exhausted, all 29 roots loaded checked in
  500 s for 477, and the suite on the binaries, 337 s, 52 entrypoints. The Init index as
  the tree's sources write it under the bootstrap is the one the binary built before the
  change writes, 19,208,769 bytes, byte for byte. Then the three readers and the
  s-expression reader's four functions and its loop over a file, which they opened: 461
  programs, 8,502 definitions, 1,340 obligations of 530 functions; one row restated
  (`od_block_lines`, `(cons _ _)` for `_`), no other body changed. Checked the same way:
  the build 263 s, the replay 663 s, the roots checked in 506 s, the suite 345 s — where
  the tactic library's test failed, its `solve` a definition now and the example's sidecar
  stale by the library's fingerprint, and passed with the expectation and the sidecar
  renewed. On CI: #766 82.3 minutes (`native` 81.0, `v3` 62.4, `replay` 57.3); #767, which
  started while it ran, 64.5 (`native` 54.2, `v3` 63.9, `replay` 31.3).
- The JSON parser's fuel (2026-11-19). 461 programs before, 440 after: the parser's three
  functions, the two walks of the index's builder and the walk of the load on demand, which
  stated a counter (`ix_scan`, `ix_lines`, `od_walk`), and the 15 that waited on those. Now
  8,964 functions, 8,524 definitions, 1,349 obligations of 536 functions, and no function
  the checker does not read: the type a run ends as stands above the first signature that
  names it (`ev.shard` `RunRes`), and the three that were unread wait on the evaluator's
  machine. Checked on the dev box before the push, by ruling 17: the state's check; the 29
  binaries built in 270 s; the Init replay alone, 424 s for 413, 57,977 accepted and none
  exhausted; then side by side all 29 roots loaded checked in 529 s and the suite on the
  binaries, 371 s, 52 entrypoints. The Init index as the new binary writes it is the one
  the tree's sources wrote before the change, 19,208,769 bytes, byte for byte. On CI: #768
  80.6 minutes (`native` 79.9, `v3` 61.9, `replay` 57.6), the replay itself 1,442 s for
  #767's 1,498. Of the `native` and the `replay` job 26 minutes each are the Init index
  written again before the binaries are built, a source it is stamped by changed; #767
  found it in the cache.
- The JSON parser's facts (2026-11-20). 27 theorems and 3 definitions, 716 lines with their
  comments: 678 in `json.shard`, which had 432, and 38 in `util.shard`; the obligation of
  K's reader is 5 lines. A checked load of `json.shard` alone 3.0 s before, 5.3 s after.
  Now 8,965 functions, 8,526 definitions, 439 programs, none in K's directory, 1,350
  obligations of 537 functions. The program text is the one before but for `reduce`'s
  search for a step and the one function it gained (`tactic.shard` `find_redex`,
  `zeta_once`). Checked on the dev box before the push, by ruling 17: the state's check;
  the 29 binaries built in 260 s; then side by side all 29 roots loaded checked, 148,356
  declarations in 503 s for 529, and the suite on the binaries, 341 s, 52 entrypoints. The
  Init replay was not run: the parser's program and that of K's reader are what they were.
  On CI: #770 65.9 minutes (`native` 65.2, `v3` 40.6, `replay` 31.2), both jobs finding the
  Init index in the cache; the replay itself 1,458 s, 57,977 accepted and none exhausted;
  all 29 roots loaded checked in 499 s; the byte-tie 2,167 s for 82 checks.
- `reduce`'s kept calls (2026-11-20). Nine functions more in `tactic.shard` (3,366 lines for
  3,274), each a definition: 8,974 functions, 8,535 definitions, 439 programs. In `json.shard`
  the four step theorems that took a variable for the fuel and its shape as a hypothesis state
  the fuel as it is, and the three rewrites that folded a literal's call again are gone: 15
  keeps, 8 of the value's call and 7 of the literal's, 1,082 lines for 1,110, its checked load
  alone 5.4 s for 5.3. The program text is the one before but for the step elaborator's
  functions the option touches and the engine's printer of a step. Checked on the dev box
  before the push, by ruling 17: the state's check; the 29 binaries built in 277 s, the Init
  index the one before byte for byte; then side by side all 29 roots loaded checked, 148,464
  declarations in 510 s for 503, and the suite on the binaries, 383 s, 52 entrypoints, the
  loader's pins 350 directories. The Init replay was not run: nothing of K's directory or of
  a program K runs changed. On CI: #772 66.3 minutes (`native` 65.1, `v3` 39.4, `replay`
  31.4).
- The eraser's depth (2026-11-20). 113 programs became definitions: 8,974 functions, 8,648
  definitions, 326 programs — 281 for a function they call, 45 in four groups (the
  elaborator's 34, the evaluator's machine 4, `lw_jp` 5, the classifier's reader of a
  written type 2). The 13 functions that take the depth state 25 obligations; above them
  29 functions that stated an integer, a structural clause in a group, or nothing were
  restated by the fixed lines with no body changed — the definer's projection of a body
  (`define.shard` `pj_term`, 12 functions, 35 obligations) and the split of its equations
  (`realize.shard`, 4), the classifier's pattern readers (4), the erasure's patterns and a
  constructor's fields (3), `facts_closure`, and five of `erase.shard` —: 88 obligations in
  all, 1,438 of 579 functions now, each accepted as first typed. The program text differs
  in 34 functions, those that take a depth or hand one down. The file that never ended
  loads in 2.3 s, the time of the same file without the field of its own type. Checked on
  the dev box before the push, by ruling 17: the state's check; the 29 binaries built in
  271 s, the Init index the one before byte for byte; then side by side all 29 roots loaded
  checked, 148,464 declarations in 520 s for 510, and the suite on the binaries, 393 s
  for 383, 52 entrypoints, the loader's pins 351 directories. The Init replay was not run:
  nothing of K's directory changed. On CI: #773 66.4 minutes (`native` 65.6, `v3` 40.2,
  `replay` 30.9).
- The classifier's reader (2026-11-20). 65 programs became definitions: 8,974 functions,
  8,713 definitions, 261 programs — 218 for a function they call, 43 in three groups (the
  elaborator's 34, the evaluator's machine 4, `lw_jp` 5) —, 1,535 obligations of 618
  functions. Eight theorems and a `def` beside `written_data`, some 100 lines; 97
  obligations of the reader's 39 functions, 94 of them the body's: 48 by `(arith)` alone,
  43 by the row's equation, `(reduce)` and `(arith)`, 3 by a fact (`written_data_le` twice,
  `last_of_lt`), each accepted as first typed. The fact itself was refused twice before it
  stood: its function's equations are per innermost row, and `reduce` computed the closed
  symbols its conditions name before `cases` could name them (`LANGUAGE.md`, "A fact about
  what a function returns"). `classify.shard` is 3,994 lines for 3,740. No program changed: the
  loader's program text is the one before byte for byte and so is its binary. Checked on
  the dev box before the push, by ruling 17: the 29 binaries built in 269 s, the Init index
  the one before; the loader's closure loaded checked, 58 modules with none pending; the
  suite on the binaries, 377 s for 393, 52 entrypoints. The checked load of all 29 roots
  was started beside the suite and stopped unfinished when the machine ran short of memory;
  it was left to CI. The state's check and the Init replay were not run: nothing K runs
  changed. On CI: #774 70.7 minutes (`native` 70.0, `v3` 39.1, `replay` 30.8), the checked
  load of all 29 roots in it.
- The erasure (2026-11-20). 58 programs became definitions: 8,974 functions, 8,771
  definitions, 203 programs — 160 for a function they call, 43 in three groups (the
  elaborator's 34, the evaluator's machine 4, `lw_jp` 5) —, 1,655 obligations of 658
  functions. The group's 117: 6 a step of the fuel, 14 a shorter list, 97 a lower rank at
  the same fuel, each accepted as first typed. Above it the loader's `build_demands`
  stated an integer and states its fuel and its list (3 obligations); seven functions of
  `loader.shard` waited on it alone. What the fuel counts was measured by lowering the
  budget in a scratch loader and loading the loader's closure checked: at 128 levels one
  function is refused (`k/accel_pins.shard` `accel_ref_closure`, 20 nested `if`s around a
  list of 158 names), at 192 none — before the change and after it, of 8,192. The closure's
  program text differs in 24 functions: 23 of `erasure.shard`, and the search's
  `probe_reach`. The checked load of the loader's closure takes 253 s for 192, timed side
  by side: the 58 definitions, not the search, which timed 254 s at a bound of 20 and
  256 s at 1,024. `erasure.shard` is 2,685 lines for 2,183. Checked on the dev box before
  the push, by ruling 17: the 29 binaries built in 272 s, the Init index the one before;
  the loader's closure loaded checked, 58 modules with none pending; the state's check, 36
  checks; the suite on the binaries, 265 s, 52 entrypoints, the loader's pins 352
  directories. The checked load of all 29 roots was not run on the dev box and is CI's: it
  was stopped there for memory at the step before, and was not started again unasked. The
  Init replay was not run: nothing of K's directory changed.
  On CI: #778 `native` 81.8 minutes for #774's 70.0, the checked load of all 29 roots in
  it; `v3` 44.7.
- The machine, the join-point pass and the loader's account (2026-11-20). 17 programs
  became definitions: 8,984 functions, 8,798 definitions, 186 programs — 151 for a function
  they call, the elaborator's 34, `run_loop` —, 1,697 obligations of 668 functions. The
  machine's 23 obligations and the pass's 19 were accepted as first typed; the fact about
  `pick_arm` at the second try (a definition over a constructor is cited by an equation of
  its own, `arm_room_at`: `reduce` does not open it). The pass before and after compiles
  the loader to one C text, 35 files, 25,084,934 bytes. Where a checked load's time goes
  was profiled on `erasure.shard`'s closure, its 39 functions as programs (37 s) and as
  definitions (54 s): the calls double, 9.1 to 18.7 thousand million, down one chain —
  `mem_name`, `name_eq`, `sym_eq`, `int_list_eq` — under `discharge_axs` (9.7% of the load
  as programs, 24.9% as definitions) and `params_of` (1.0%, 6.3%); K's checking is 22% and
  16.5%, 0.6 s more. With the discharged obligations and the parameters found by name,
  side by side on one tree: the loader's closure loads checked in 122 s for 256 s and
  `erasure.shard`'s in 37 s for 51 s, the records of the two loads the same bytes (47,232
  lines); `loader.shard`'s in 92 s for 241 s. The index was built unasked, on the profile,
  and reported. Checked on the dev box before the push, by ruling 17: the 29 binaries
  built in 281 s, the Init index the one before; the loader's closure loaded checked, 58
  modules with none pending; the suite on the binaries, 268 s, 52 entrypoints —
  `parity_test.sh` had failed on the build before, K's table of Init's facts 45 lines for
  the file's 42: a proof of the machine's names `band`, and the scan for the base's
  operators read the proofs a build passes over; the scan reads what the load reads, and
  the table is the 42 —; the state's check, 36 checks, one commit before the last. The
  checked load of all 29 roots was not run on the dev box and is CI's. The Init replay was
  not run: nothing of K's directory changed.
  On CI: #780 `native` 66.7 minutes for #778's 81.8, the checked load of all 29 roots in
  it; `v3` 41.8, `replay` 32.0 (#778's `replay` 29.0).
- Evidence among a measured function's parameters (2026-11-20). Probed before and after
  with one form each: a measure and `(hk (<= k n))` beside `k` and `n` was
  `definition_refused` (`fvar_in_type`), the same with the evidence between the data, and
  a proposition that names no parameter `definition_refused` (`app_type_mismatch`); each
  is a definition now, and so is a function of two parts. The loader's closure loaded
  checked before and after: of 47,301 records, the 45,660 outside `define.shard`'s module
  are the same with the requirement key left out — every hash the one it was —, and the
  key differs in 1,663, where `define.shard` is seen. `define.shard` is 2,977 lines for
  2,929. Checked on the dev box before the push, by ruling 17: the 29 binaries built in
  416 s, the Init index the one before; the loader's closure loaded checked, 58 modules
  with none pending; the suite on the binaries, 317 s, 52 entrypoints, the loader's pins
  353 directories. The checked load of all 29 roots was not run on the dev box and is CI's.
  The state's check and the Init replay were not run: nothing K runs changed. On CI: #782
  `native` 71.6 minutes, `v3` 45.8, `replay` 28.0, the checked load of all 29 roots in it.
- The elaborator (2026-11-21). 87 programs became definitions: 8,990 functions, 8,891
  definitions, 99 programs — 90 for a function they call, 8 for the integer they state as
  a measure, `run_loop` —, 1,797 obligations of 703 functions. The group's 100: 14 a step
  of the depth, 8 a shorter list, 78 a lower rank at the same depth, each accepted as first
  typed. What the depth counts was measured with scratch loaders whose test was lowered,
  the loader's closure loaded checked: at 128 levels one function is refused
  (`k/accel_pins.shard` `accel_ref_closure`, the one the erasure's fuel met), at 256 and at
  512 none, of 8,192. A list literal, by the loader before the change and by the one after:
  each reads 8,190 elements and refuses 8,191 — K before (`exhausted_rec_depth_at_infer`),
  the elaborator now (`term_depth`). The closure's program text differs in 79 functions: 77
  changed (the group's, the loader's six, their callers), `elab_op_go` and `derive_depth`
  new. `elab.shard` is 2,596 lines for 2,188. Checked on the dev box before the push, by
  ruling 17: the 29 binaries built in 278 s, the Init index the one before; the loader's
  closure loaded checked, 58 modules with none pending; the suite on the binaries, 268 s,
  52 entrypoints, of which one failed — the formatter's gate on `elab.shard`, which was not
  formatted after its proofs were placed; formatted, and that entrypoint run again, 69
  checks, 0 failed; the loader's pins 354 directories. The checked load of all 29 roots
  was not run on the dev box and is CI's. The state's check and the Init replay were not
  run: nothing of K's directory changed.
- The driver's lower units (2026-11-21). 54 programs became definitions: 8,990 functions,
  8,945 definitions, 45 programs — 43 for a function they call, `probe_reach` for its
  integer, `run_loop` —, 1,826 obligations of 722 functions. The 29 proofs (the proof
  steps' 10, the producer's 9, the loader's 10) were each accepted as first typed. The
  closure's program text differs in 5 functions. The cost of a closed fuel under a
  constructor match (`OPEN.md` §1), on a file of 24 lines, the load's time less the 2.5 s
  it takes at a fuel of 1 to 16: 0.1 s at 32, 0.6 at 64, 2.9 at 128, 13.5 at 256; with a
  result bound by a row that names no constructor, with the call handed to a function,
  and from a caller that recurses structurally or not at all, 256 costs nothing. The
  loader's own case was found by a load that ran ten minutes to 45 GB, then by a stack,
  then by a loader whose K gives up at 4 million heartbeats, which names the declaration:
  `probe_reach.eq_1`. `verify.sh`'s readings of the loader's closure take 370 s for 309.
  Checked on the dev box before the push, by ruling 17: the 29 binaries built in 292 s,
  the Init index the one before; the loader's closure loaded checked, 58 modules with none
  pending; the suite on the binaries, 270 s, 52 entrypoints, none failed. The checked load
  of all 29 roots was not run on the dev box and is CI's. The state's check and the Init
  replay were not run: nothing of K's directory changed.
- Where the cost of a closed fuel comes from (2026-11-21, `OPEN.md` §1; nothing in the tree
  changed). The file of 24 lines at a fuel of 256, a load's seconds, 2.2 of them Init: 15.4
  as it stands; 2.3 with the fuel a variable; 2.2 with the callee and the caller returning
  the three-constructor type and no pair; 14.1 with the pair matched by one row and its
  first part matched inside; 2.2 with the call naming only variables the match bound; 14.1
  with it naming another parameter; 15.1 with the callee's fuel a `Nat`; 2.3 with the
  caller one of a group of two; 14.9 with a callee that does not stop on a variable, which
  K runs to its end. The stack nine seconds in: K's comparison 195 deep — 91 rounds of an
  application's arguments and a binder's body under the comparison of two projections —
  over 54 recursors, each waiting on its major premise. A loader built from the tree's
  sources with one change to K, three lines — the pair is taken apart as the projections of
  the call as it stood, not of its unfolding — loads the file in 2.3 s at 256 and at 1,024,
  and the loader's own source with `probe_reach` measured by `Int.natAbs` in 130 s at
  7.3 GB with the equation accepted; the callee that does not stop still costs 14.1.
  Of the measured functions outside a group, 174 take two parameters or more, with 278
  obligations, read off the call graph; 279 descent proofs open by naming the tuple `p`.
- Pipeline #785 (the elaborator, `bd2f2d88`): `native` 4,451 s, `v3` 2,527, `replay` 1,823,
  the pipeline 6,432 — `native` was 4,293 on #782. Pipeline #787 (the driver's lower units,
  `748ccaa0`): `native` 4,440, `v3` 2,438, `replay` 1,836, the pipeline 6,949. Its `native`
  job, 74 minutes, from the job's log: the build of the 29 binaries 514 s, the emit tie 53,
  all 29 roots loaded checked 641, the byte-tie 42 minutes, the suite on the binaries 9.
- K's structure eta on the major as written, and the loader's driver (2026-11-21). The
  change to K is three lines; `to_cnstr_when_structure`'s three descents name one more
  local. `tc_test` has 105 cases for 101: the four on the test structure's recursor, of
  which two fail on K as it was. At a fuel of 1,024 the 24-line file was stopped by a guard
  at 24.4 GB after 155 s on K as it was, and loads in 2.3 s. Checked on the dev box before
  the push, by ruling 17: the 29 binaries built in 269 s; the state's check, 36 checks;
  the suite on the binaries, 286 s, 52 entrypoints, none failed; the Init replay on
  compiled K — 57,977 accepted, none rejected or exhausted, the axiom closures the
  oracle's, the verdict line the pinned one, all 20 accelerators pinned —, 551 s and
  29 GiB beside two other loads (420 s is the box's time alone). Then the driver: 37
  programs became definitions — 8,990 functions, 8,982 definitions, 8 programs, `run_loop`
  and the seven above it —, 1,866 obligations of 747 functions. The 40 proofs (2 for
  `probe_reach`, 38 for the 24 functions above it) were each accepted as first typed.
  `loader.shard` alone loads checked in 190 s at 8.2 GB, for 133 s with `probe_reach` only
  and 151 s before either; it is 5,647 lines for 5,507. The closure's program text differs
  in 7 functions: `to_cnstr_when_structure` and `inductive_reduce_rec`, and the five whose
  import depth moved (`base_loaded`, `load_file_module`, `load_forms`, `impl_replay`,
  `impl_form`). After the driver: the 29 binaries built in 263 s, the suite 248 s, 52
  entrypoints, none failed; the loader's closure loaded checked, 58 modules with none
  pending. The checked load of all 29 roots was not run on the dev box and is CI's. On CI,
  #792 (`5f9375ce`): `native` 4,245 s — the build 488, all 29 roots loaded checked in 885 for
  641 on #787, 148,624 declarations and none failed, the byte-tie 36 minutes —, `v3` 2,521,
  `replay` 1,805 with the replay itself 1,412 s and 57,977 accepted; the pipeline 6,215.
- The order of an application's arguments (2026-11-21). Three functions more in `elab.shard`
  (2,636 lines for 2,596), each a definition: 8,993 functions, 8,985 definitions, 8
  programs. The three descents of `elab_slots` under its explicit row name one more local.
  The pin's file is refused by the loader before (`type_mismatch`, at the hypothesis after
  the one that settled the parameter) and loads on the one after; a numeral for `j` and a
  hypothesis about `(+ j 1)` likewise. The proofs the suite and the loader's closure hold
  load under the new order. Checked on
  the dev box before the push, by ruling 17 — the 29 binaries built in 260 s; the suite on
  the binaries, 245 s, 52 entrypoints, none failed; the loader's closure loaded checked, 58
  modules with none pending; the loader's pins 355 directories. The checked load of all 29
  roots was not run on the dev box and is CI's. On CI, #795 (`5af3295b`): `native` 4,348 s —
  the build 594, all 29 roots loaded checked in 849, 148,660 declarations and none failed,
  the byte-tie 37 minutes, of which the loader pins' harness under the bootstrap is 34 —,
  `v3` 2,496, `replay` 1,931 with the replay itself 1,473 s and 57,977 accepted; the
  pipeline 4,394.
- The expected type and a written parameter (2026-11-21). Three functions more in
  `elab.shard` (2,681 lines for 2,636), each a definition: 8,996 functions, 8,988
  definitions, 8 programs. Six descents of `elab_args`, `elab_slots` and `elab_slot` name
  more locals. Of the pin `arg_written_kept`, the loader before refuses the proof with the
  bare-name hypothesis (`argument_mismatch`) and the loader before the order above the one
  with the compound hypothesis; the rule without the argument's unification refuses its
  third (`unify_stuck`). Sixty-one files with proofs outside `v3/kernel` — the library,
  the IMP model, the examples, the formatter —, each loaded as a root, end as under the
  loader before: 59 load, 16,518 accepted, and two are sidecars, no roots under either.
  Checked on the dev box before the push, by ruling 17 — the 29 binaries built in 304 s;
  the suite on the binaries, 299 s, 52 entrypoints, none failed; the loader's closure
  loaded checked, 58 modules with none pending; the loader's pins 357 directories. The
  checked load of all 29 roots was not run on the dev box and is CI's. On CI, #798
  (`6966cddc`): `native` 4,331 s — the build 584, all 29 roots loaded checked in 845,
  148,696 declarations and none failed, the byte-tie 37 minutes —, `v3` 2,456, `replay`
  1,926 with the replay itself 1,478 s and 57,977 accepted; the pipeline 4,379.
- A pipeline's 88 minutes before the gate's work ran side by side (#725, read from the jobs'
  logs, whose lines carry their time): the `native` job 87 — the build of the 29 binaries 18
  (the C text of each produced under the bootstrap: 10,083 s summed, the compiler 2,711 s), the
  byte-tie 59, its workloads one after another, the suite on the binaries 7; the `v3` job 70 —
  the suite on the bootstrap 43 at 8 entrypoints at a time (18,816 s summed; the longest, one
  load of the imp model, 31), the Init replay 21. The runner takes 2 to 3 times the dev box's
  time for each step. One start of the loader on a file of 14 lines is 30 s on the bootstrap
  (64 s on the runner) and 2 to 4 s native, all of it Init's part: the declarations the file
  needs fetched from the export's text and checked. On the dev box the byte-tie takes 200 s
  with 8 workloads at a time, where it took 1,350 s. With the work side by side and
  resolution's change (#728): `v3` 31 minutes — the suite 27.5, which is its longest
  entrypoint's time —, `replay` 29, `native` 27 (the build 10 with 6,399 s of C text summed,
  the byte-tie 8, the suite on the binaries 7). The three start together; in #728 itself
  `native` waited 29 minutes for a place behind an older pipeline, which made it 57. The next
  pipeline, #729, on an idle runner: 31 minutes, its three gate jobs 30, 29 and 30.
- The trial of `COMPILE.md` §5's form: scratch files outside the repository, each loaded with the
  tree's loader, no `sorry`; single measurements. *Front step*, three loops (a sum of products
  over two buffers, a sum into the first of two, a third chosen to differ): the proof that a
  loop's intermediate code computes its low form is 64 to 87 lines by hand, its statement among
  them, and holds no arithmetic fact; one tactic library of 530 lines wrote all three, each
  accepted on `prove`'s first run; the three replayed from their sidecars add 0.4 s to a load of
  7.4 s, and made again add 2.0 s and give the same bytes. The two case lemmas of a loop — its
  equation at each side of its test — were stated by hand, some 30 lines a loop: a tactic library
  states no lemma. Meaning to low form by hand: 59 lines for the sum of products, 145 for the sum
  into a buffer (its invariant, and that the buffers lie apart). The intermediate code itself was
  written by hand from each low form: no tool is handed a definition. *The pass*: locals in the
  six registers a caller keeps, add, subtract and the three bit operations, `if` on an unsigned
  comparison, calls of functions outside the module and of lower functions of it, tail calls;
  2,060 lines of statements and 2,940 of proof — a call 890 and 370 of frame law, a branch 570, a
  local 270, 700 of them lemmas that read the pass's output back —, 14 CPU seconds in K. Not in
  it: loads and stores, multiply, a seventh local, a call of itself that is not a tail call. *One
  file*: the hand-written sum of products and a compiled module whose `main` calls it, proven to
  exit with 175 for the arguments the file passes, and exiting with 175 on the processor; the
  hand-written function's statement at the seam from its existing contract in 177 lines and 149 of
  lemmas; thirteen facts of the file, each a closed computation; a changed instruction in the file
  refused 2 s after the imports, a program changed after it was compiled in 0.2 s. `main`'s answer
  was proven for those arguments and not for all. *Pointers*: a linked list summed and reversed in
  place, 2,040 lines; what made it statable is the ranges an object stands in as a value;
  apartness stated pair by pair takes w(n−w) + w(w−1)/2 hypotheses for n objects of which w are
  written.
- `v3/compile` as it first stood in the tree (natively, CPU seconds, single measurements): 10,300
  lines. The pass and its proof are 8,050 of them, about 1,100 more than the fragment tried
  outside the tree had: nested expressions on the temporaries, multiply, loads and stores; K
  checks the proof in 20 s. The link theorem is 920 lines, against 2,020 in the three files it was
  first proven in, and loads in 11 s. `dot`'s front — its low form, its intermediate code and the
  two proofs above the pass — is 500 lines by hand, the tie 71 of them with no arithmetic fact,
  and loads in 12 s; the file's twelve facts and its two theorems are 190 lines, and the whole
  chain loads in 30 s. Faults planted by hand in copies, one at a time, each loaded once: five in
  the pass (a jump that drops a branch, the wrong condition, a local set from the wrong register,
  two pops exchanged, a stack need one word short) and two in its new parts (a load at a
  displacement of 8, a multiply emitted as an add) are refused by the pass's proof in 21 to 32 s;
  a wrong start in `dot`'s low form, a wrong step in its code, an instruction dropped from the
  file, a call one byte off and a wrong exit status claimed are refused at their own facts in 22
  to 40 s. Not every wrong low form is refused quickly: with the two reads of the product
  exchanged, K takes 231 s and 12 GB to refuse the tie (`OPEN.md` §1, a comparison between two
  calls of one function defined by a measure).
- The first program closed (`v3/compile`, 11,000 lines; natively, CPU seconds, single
  measurements). The rule of a call that returns is 290 new lines in `ir_laws.shard`: a
  statement's run from its parts, 110; more fuel changes no answer, 130; the rule, 50; K checks
  the file in 5 s. The six functions are 50 lines, their intermediate code and the six ties 190
  — the tie of the function with a test and two calls 26 lines, of the one with two calls and
  a tail call 20 —, and load in 5 s; no tie needed an arithmetic fact beyond the loop's
  descent. The file's twelve facts and its theorems are 185 lines, a copy of `dot`'s with the
  names changed; the whole chain loads in 37 s, against 30 s for `dot`'s, the difference being
  the facts of a listing of six functions. Ten faults planted by hand in copies, each loaded
  once, all refused: in a function (a term dropped, a test turned) at the function's closed
  sample and at its tie; in the code (the wrong callee, a call's arguments exchanged, a call's
  result in the wrong local, the loop's two statements exchanged) at the tie, in 5 s; the rule
  stated with the rest run on the memory before the call, at the rule's own proof; in the pass
  (a call's result taken from another register) at the pass's proof, in 13 s; the file
  entering another function and a wrong exit status claimed, at the file's facts, in 23 to
  40 s. With a file's start-up apart from the link theorem, the load of `dot`'s writer fell
  from 17 s to 15 s.
- Hand-written code joined through the seam (`v3/compile`, 12,100 lines; natively, CPU seconds,
  single measurements). The hand-written `dot` against the seam's statement is 230 lines
  (`examples/dot/dot_hand.shard`), 50 of them that the low form's value is the same on memories that
  agree on the ranges; stating its contract over its own rows changed seven names in its proof
  and added three lines at its caller, and that a part of a table is in place where the whole
  is, is 75 lines once. An answer where evidence exists is 30 lines; `dot`'s answer with its two
  facts 65; the rule for a call of an outside function 35; the statement's two laws 40. The
  caller's meaning, low form and first fact are 65 lines, its code and tie 120, the tie's proof
  10. A file's facts and theorems are 215 lines with the hand-written `dot` and 245 with the
  compiled one, `dot`'s file's with the names changed and one fact more. The chain with the
  hand-written `dot` loads in 34 s, with the compiled one in 40 s. The file with the
  hand-written `dot` is 313 bytes, the other 531. Ten faults planted by hand in copies, each
  loaded once, all refused in 7 to 55 s: a hand-written line changed in the file, at the file's
  layout fact; the line changed together with its row, at its author's proof, the tactic
  deriving no block for it; the caller's code with a wrong argument, or its operands exchanged,
  at the tie, in 15 s; the caller's meaning changed, at the first fact; the compiled `dot` given
  no stack, and the hand-written one entered past its first instruction, at the file's fact
  about its outside function; a wrong exit status, at the file's theorem; the law of a smaller
  answer turned round, and the outside call's rule with the rest run on the memory before the
  call, at their own proofs.
- Views that carry evidence, and the link (2026-11-23; natively, CPU seconds, single
  measurements). The loader is 6,049 lines for 5,647: the K-checked type of a discharge 30
  lines, the link 325 — its walk one function on a fuel, four descents, each closed by the
  counter's lemma. Its own sources load checked with K's directory as a root in 261 s and 10 GB,
  none pending, the same eight programs. The three modules: `dot`'s view 142 lines and 300
  behind it; each caller's view 160 and 57 behind it; the answer of a reading function of two
  buffers, stated once, 121 (`two.shard`). The hand-written `dot`'s proof is 190 lines for 230:
  from the view's first fact on the answer's memory, without the 50 that the low form reads the
  ranges alone. The three-deep file's facts are 129 lines and its theorems 163. One load of the
  four files' theorems and the three directories is 43 s, and 57 s with the link, which
  enters 35 declarations; the three-deep file alone 30 s, and 38 s with it. The pinned cases
  are 363, each loaded twice, in 53 s. On CI (pipeline 807) that one load with the link is the
  suite's longest entrypoint on the bootstrap, 3,183 s, and 305 s natively: the bootstrap
  suite's wall is 3,184 s for 2,584 and its entrypoint time 41,088 s for 42,680, `v3` 3,336 s
  for 2,736; `native` is 4,442 s for 4,426, so a pipeline is 75 minutes, as it was.
  Ten faults planted by hand in copies, each loaded once with the link: a caller's proof
  that rewrites by the callee's equation, and a consumer's `rfl` through a signature, refused
  where written; the callee's loop changed with its lemmas, a caller passing the wrong buffer,
  the top's code with its operands exchanged — a law of the view is not discharged, and the
  file's theorem rests on it in the linked environment; an implementation asking for other
  evidence than its signature, `impl_signature`; a wrong exit status and a wrong entry for the
  bottom function, at the file's theorems; no directory given — nothing refused and no record
  of the link; the bottom directory left out — the theorem linked on `dot`'s two parameters. In
  none is there a record of the file's theorem with no parameter.
- A function that writes, behind a view (2026-11-23; natively, CPU seconds, single
  measurements). No change to the loader or to K. `addto`'s view is 119 lines and 408 behind it,
  for `dot`'s 142 and 299: the loop against the meaning and what it leaves alone are 172 for 57.
  The answer of a writing function of two buffers, stated once, with the two laws a caller uses
  across the call, 201 (`upd.shard`). The two callers' views are 157 and 223 lines and 84 and
  104 behind them, for a reader's callers' 160 and 57; of `total`'s 104, 20 are the second
  buffer's value known again after the call — one fact stated and two cited —, for 40 as first
  built, before the theorem of what a reader reads, which is 60 lines once (`two.shard`
  `reads_on`). The file's facts are 149 lines and its theorems 220. One load of the file's
  theorem and the four directories is 39 s, and 52 s with the link, which enters 23
  declarations; the readers' three-deep file, measured beside it, 33 s and 41 s. The file is 666
  bytes. On CI (pipeline 809) that load with the link is 2,754 s on the bootstrap and 273 s
  natively, and the test of the file's run 1,528 s and 166 s; the readers' load is still the
  suite's longest entrypoint on the bootstrap, 3,221 s, so the bootstrap suite's wall is 3,221 s
  for 3,184 and its entrypoint time 45,846 s for 41,088, `v3` 3,371 s for 3,335; `native` is
  4,468 s for 4,441, and a pipeline is 75 minutes, as it was.
  Twelve faults planted by hand in copies, each loaded once with the link: a low form
  that writes the second buffer, a caller that reads after the call on what held before it, and
  a caller that passes one buffer twice, refused where written; `addto`'s view claiming one word
  written and not the count — its law of what it leaves alone is not proven, nor is `both`'s
  above it —, the same claimed by `both`'s view — not proven by `both`, and `total`'s two proofs
  that use it refused —, `addto`'s body and code storing the second buffer's word in place of
  the sum, its code storing into the second buffer, `both` leaving the call out, `total`'s code
  with the buffers exchanged — in each a law of a view is not discharged, and the file's theorem
  rests on one in the linked environment; a wrong exit status, at the file's theorem; no
  directory given — nothing refused and no record of the link; `addto`'s directory left out —
  the theorem linked on `addto`'s four parameters. In none is there a record of the file's
  theorem with no parameter.
- The start-up as data (2026-11-25; natively, CPU seconds, single measurements). `x86/link.shard`
  is 1,629 lines for 746, of which the two inductions and the one argument's three
  instructions are 600, and `startup.shard` 165 for 85; the link file's load is 15 s for 12.
  The sample's start-up is 123 bytes for 65 — a word pushed is 11 bytes for 6, an address 16
  for 3 —, so `dot`'s file is 498 bytes for 440 and the writer's 724 for 666. One load with the
  link of the five files' theorems, the first program's and the six directories is 110 s. The
  fourteen x86 and compile entrypoints pass natively, the processor's runs among them.
- The stack's place not promised (2026-11-25; natively, CPU seconds, single measurements).
  `x86/link.shard` is 1,773 lines for 1,629 and loads in 17 s for 15: every lemma of the
  start-up's run takes the stack's range as two unknowns. `stretch.shard`, the evidence about
  a stretch of a range from any address, is 105 lines; `sample.shard` 93 for 48. Each file
  module has two computed facts fewer. No byte of a file changed. One load with the link of
  the five files' theorems, the first program's and the six directories is 116 s for 110. The
  fifteen x86 and compile entrypoints pass natively, 846 checks, the processor's runs among
  them.
- A function's locals past the sixth in its frame (2026-11-25; natively, CPU seconds, single
  measurements). The pass, its proof and the laws under it — eighteen files of `x86/` and
  `models/x86/` — are 11,469 lines for 9,979: the frame's laws 1,044 for 784, the entry and
  the way out 777 for 487, lists 362 for 122, a local set and a return 577 for 355; the call
  as a statement is 493 for 547, the copy of a local's set gone from it. `module.shard` did
  not change, nor one line of a file's proof or of a view: the six run modules loaded with no
  refusal as they stood, and no byte of the tree's files changed. A load of the module
  theorem is 26.5 s for 24.5. `compile_calls_cases_test.sh`: nine calls of five functions of
  7 to 26 locals, where the intermediate machine's word, the model's run of the compiled file
  and the processor's run of it agree; with the place of a frame's local wrong by a word in a
  copy of the pass, 18 of its 53 checks fail. The fifteen x86 and compile entrypoints pass
  natively, 874 checks, the processor's runs among them.
- Output at the machine's boundary (2026-11-26; natively, single measurements). The model's
  boundary is 308 lines for 184; the rules of `write`, the loop and its contract 1,299
  (`models/x86/write.shard`, most of it the states of a turn written out); the file that
  writes 60, its theorem 822. The loop is 14 instructions, 54 bytes; the file 236 bytes.
  `write.shard` loads in 12 s, `hello_run.shard` with what it rests on in 26 s. What changed
  under the files proven before: three run lemmas' statements (`run_of_steps`, `run_exit`,
  `run_file_exec`), and the proofs of five theorems that end in an exit (the first program,
  the trial's and the demonstration's three, the link theorem's one); no statement of a
  file's theorem, and nothing in the pass. Every proof of the stage loaded as first written
  but for parentheses and three single steps. Twelve lists of answers: the theorem's right
  side, evaluated, and the model's run are one line each. The processor: the text and status
  0; 74 with the output closed, to `/dev/full`, and at a pipe nobody reads with the signal
  ignored; ended by the kernel at such a pipe otherwise (the shell's 141). Not made to happen
  on the processor: a kernel that takes fewer bytes than it was offered. Planted faults, each
  refused by K: the loop moving its address back by the count (code, statement and stage
  lemma changed alike), at the turn's statement; the file asking for five bytes of its second
  piece, at the file's table. The boundary's change made the trial's nine stored proofs out
  of date, and `prove` wrote them again. The eighteen x86 and compile entrypoints pass
  natively, 1,198 checks, the processor's runs among them.
- A compiled function that writes (2026-11-26; natively, single measurements). The pass, the
  seam and the link changed by 1,461 lines added and 754 removed, in eleven files, and no
  statement above the pass changed: the seven files' proofs loaded as they were. New beside
  them, 2,794 lines: the laws of the run with the outside 775, the platform's function as an
  outside function with its tie rule 358, its code at the seam 433, the World and its bridge
  to the model 78 and 115, the bytes of a held word 396, and the program — meaning 16, code
  and tie 208, file 116, theorem 255, writer 44. The file is 357 bytes: the start-up, the
  sixteen instructions of `write_all`, and `greet`'s module. Its theorem with all it rests on
  loads in 142 s; `compile_greet_test.sh` takes about five minutes. The 19 x86 and compile
  entrypoints: 1,373 checks, 0 failed. Twelve lists of answers: the theorem's right side,
  evaluated, and the model's run of the compiled file are one line each. The processor: the
  text and status 0; 74 with the output closed, to `/dev/full`, and at a pipe nobody reads
  with the signal ignored; ended by the kernel at such a pipe otherwise. Not made to happen on
  the processor: a kernel that takes fewer bytes than it was offered. Planted faults, each
  refused by K: `write_all`'s two moves in the other order (code, statements and states
  changed alike), where the count register is to hold the count; `greet`'s code asking six
  bytes of the second piece (code and tie changed alike), at the evidence that five are
  mapped; the meaning's text ending in another byte than the file's data, where the held
  word's bytes are to be the text. Proofs that needed more than parentheses on first load:
  the bridge lemma (`send_put`: the platform's function has an equation for each answer,
  the model's loop one), and three names not in scope. Outside the tree, the generators'
  output is as it was, text for text: the 51 generated modules load, the nine generated files
  have their sizes and statuses on the evaluator, the model and the processor, and their nine
  theorems link closed again, on Lean's three axioms and no parameter.
- A loop that writes (2026-11-26; natively, single measurements). New: the program — meaning
  54 lines, code and ties 523, file 116, theorem 218, writer 48 — and the rules of a tie, 363
  lines; the rules of the run with the outside grew by 160. `greet`'s code and tie went from
  208 lines to 98 by the rules, `put.shard` from 358 to 281. No statement of the pass, the
  seam or the link changed: `x86/module.shard` and `x86/put.shard` gained a lemma each. The
  file is 819 bytes. Its theorem with all it rests on loads in 80 s; `compile_say_test.sh`
  takes 220 s and `compile_greet_test.sh` 162 s, the two side by side. The 20 x86 and compile
  entrypoints: 1,567 checks, 0 failed. Seventeen cases of answers and arguments: the
  theorem's right side, evaluated, and the model's run of the compiled file are one line
  each. The processor: four arguments' lines and status 0, the same line as the model's run;
  two hundred arguments; nothing and status 0 with no argument, the output closed too; 74
  with the output closed, to `/dev/full`, and at a pipe nobody reads with the signal ignored;
  ended by the kernel at such a pipe otherwise. A short write was made to happen: of an
  argument of 100,000 bytes a pipe that does not block took 65,536, the next call failed, the
  status was 74 and the pipe held exactly those bytes. Planted faults, each refused by K: the
  loop stepping two addresses a turn (code, statements and proof changed alike), where the
  rest of the arguments is needed at the next address; the line's end written before the
  argument (code and proof alike), at the World the two writes come to against `say_line`'s;
  the file's data byte 13 for the meaning's 10, where the held word is to be the line's end.
  On first load the four ties needed parentheses only; one name clashed — the meaning's
  function and the file's lines —, and the sample's proof is `rfl`, a list of numbers having
  no decision. Outside the tree, as before: the 51 generated modules load and the nine
  generated files' theorems link closed.
- One run, one rule set (2026-11-26; natively, single measurements). The machine's laws are
  one file of 1,135 lines where two of 873 and 936 stood; `v3/compile` is 21,900 lines, down
  from 22,700. No statement above the machine changed its text, and no proof outside the
  machine's own files but four: the bridge from the module's theorem to its form for code
  that names nothing outside (now two lines), the test program that runs the machine, and
  `say`'s first two ties, restated in the one form. The 20 x86 and compile entrypoints: 1,567
  checks, 0 failed, the count as before. Outside the tree, with nothing generated again: the
  51 generated modules load and the nine generated files' theorems link closed.
  Measured for the step after it, on the run's rules as they are: a proof with one rule a
  statement costs K about the square of a function's length — 40 statements 1 s, 80
  statements 3 s, 120 statements 7 s and 1.7 GB over a load with no such proof — and nearly
  the cube where each value is built on the one before (160 statements: 346 s, 34 GB). By
  call counts the work is building and interning terms: names hashed and compared as lists, a
  functional map for the table. `say`'s functions have at most six statements.
- A condition on the memory left, and a program that stores (2026-11-27; natively, single
  measurements, the suite's gate running on the same machine). `tie.shard` is 415 lines for
  365, with a store's rule and the weakening; `rep.shard` is new, 638 lines. `greet`'s and
  `say`'s ties changed where they state the memory (six statements), at each return (the
  condition, by `rfl`) and after a call of a function (two lines: the memory the callee left
  is the one given). The program: a meaning of 68 lines, code and four ties 525, the file's
  facts 112, its theorem 316; the file is 856 bytes; its theorem with all it rests on loads
  in 96 s. The rules, the representations, the four ties and the file's theorem each loaded
  as first written, parentheses apart. Its test: 239 checks; the 21 x86 and compile
  entrypoints together 1,806 checks, 0 failed. Refused when planted: the store aimed at
  the string's address (at the store's address); a string's fact from before the store used
  after it; the scratch word handed over being the line's end's word (at the file's theorem).
  The processor: `up HAL` writes IBM; the character 255 gives 0; with the output closed, to a
  full device and at a pipe nobody reads as `say`; a pipe that does not block takes 65,536
  one-character writes of 100,000 and the file exits with a failed write's status. Outside
  the tree, with nothing generated again: the 51 generated modules load and the nine
  generated files' theorems link closed.
  Measured for a tool's proofs, outside the tree, in instructions of one load (a load of the
  rules alone is 62.6 G; about 11 G a second on this machine): a proof cut into lemmas of
  eight statements over the locals as variables costs K linear work — 40 statements 2.3 G,
  160 statements 6.8 G, 640 statements 29 G, each value built on the one before; with each
  value used by the two after it, 160 statements 13 G and 640 statements 39 G in lemmas of
  four —, if the code keeps few locals (a local a statement: 24 s at 160, measured before the
  two changes below). One nested proof with its values by name is 29 G at 120 statements
  whose values are of constant size, and 1,353 G at 160 where each is built on the one
  before: the cut is what makes a long function affordable, not a faster checker.
  Two costs of the toolchain were met on the way and are gone, changed on `main` by its
  session at the owner's word ("2: a"): the elaborator took two applications apart by their
  heads before asking K about the pair, so where the heads were two functions K was asked to
  refute that they are one and unfolded all that lies under both (a proof step whose sides
  differ by one unfolding: 62 G over the load, now 0.2 G; a closed pair goes to K whole,
  `unify.shard`); and K compared two equal terms as trees, so a function that is N nested
  lets, each value used twice, cost about fib(N) to define (36 lets 16 s, 40 lets 110 s; now
  40 lets 0.1 G, 640 lets 6.6 G; `expr.shard` `expr_eq` keeps the pairs found equal once a
  walk runs long).
- A process's arguments (2026-11-25; natively, CPU seconds, single measurements). The stage
  without the trial and the demonstration: 38 files, 1,769 lines added and 314 removed. The
  link theorem's file is 1,898 lines for 1,756 — the theorem for a range that reaches above
  the data, and the old statement its corollary of forty lines —; the pass's proof of an
  expression 1,043 for 922, the two loads one proof and two instances; the model's file 550
  for 529 and its boundary 184 for 157. The program: a meaning of 31 lines, intermediate code
  and three ties of 344, a file's facts 106, its theorem 137. A load of its whole chain is
  53 to 70 s; its file is 656 bytes. Each proof of the stage but one loaded as first written,
  the closing parentheses of a form counted by a script; the one refusal was a fact of the
  file — the compiled code placed five bytes low, refused by the layout's computation. Seven
  lists of arguments — none but the name, numbers, a sum past a byte, a number past a word, a
  byte that is no digit, an argument of no bytes —: the evaluator's status, the model's run
  and the processor's agree. Planted faults, each in a copy: the code multiplying by 9 where
  the meaning multiplies by 10, refused at the tie; the pass emitting a word's load for a
  byte's, refused at the pass's proof; the runner laying each address one byte late, 5 of 22
  checks of the file's test failed. The model's instruction type gaining a constructor made
  the trial's nine stored proofs out of date — their key is the statement's dependencies —
  and `prove` wrote them again. The seventeen x86 and compile entrypoints pass natively,
  1,006 checks, the processor's runs among them.
- Where a checked load's time goes, and the loader's account asked once a name (2026-12-05;
  natively, single measurements). The load: a client's root with K's directory and the
  facilities' as further roots (`v3/compile/examples/greet/greet_build.shard v3/kernel/k v3/meta`) — 78
  modules, 42,853 declarations accepted, 2,137 obligations discharged; 315 s, 12.5 GB
  resident. By `perf`'s samples (49 a second, 14,866): 42% under `discharge_axs`, which
  asked the account about every name of a closure at every round — 247 million lookups,
  each a hash of the name's bytes —; 7% K's joining of closures (`k/axioms.shard`
  `closures_of`, every name of one list compared with every name of the other); K's
  inference 12% and conversion 11%, overlapping; allocation and collection 20%; the reader
  2%; the elaborator, the unifier, the proof steps, the definer and the erasure under 5%
  together. Two samples in three stood in the hashing and comparing of names
  (`name.shard` `mix`, `name_eq`; `sym_eq`; `int_list_eq`; `im_find`), whoever asked. The
  unifier's fallback to K's head-normal forms (`unify.shard` `unify_fallback`): no sample.
  With the account asked once a name: 194 s, and 46.3 thousand million calls for 71.9. The loader before and after, on one tree,
  print the same bytes for that load (55,323 lines, 40,674 `ACCEPT` records) and for the
  linked load of the loader's driver (55,110 lines, 31 `LINK` records). The checks before
  the push: 32 binaries built, the toolchain's check (32 roots, 184,637 declarations, none
  failed), the suite on the binaries with the tie and the build programs (81 entrypoints;
  626 and 40 checks of the two build tests, the pipeline's counts), `stop_facts`' build 167
  s. Live data peaks at 0.9 GB of the 12 GB resident (`SHARD_STATS`).
- The runtime's collector before and after it kept its marks (2026-12-06; natively; one
  loader's C over each runtime, the outputs the same bytes). The checked load of the
  toolchain, alone: 161 s at 11.4 GB before, 154 s at 3.1 GB after; four such loads at once:
  179–181 s each before, 183–188 s after. After: 157 collections for 46, ten of them full;
  marking 3 s and sweeping 18 s of the 154. The Init replay: 540 s at 27.6 GB after, 504–539
  s at 42 GB before; 179 collections, 25 full, marking 17 s and sweeping 83 s of 604 where
  two replays ran side by side. The trigger alone changed on the collector before — a
  collection by the bytes allocated since the last, at one, two or four times the live
  bytes; five loads at once, the unchanged one 294 s —: the load at 2.1, 3.0 or 4.8 GB for
  64%, 35% or 15% more time. The checks before the push: 32 binaries built and their C text
  the same from both engines; the toolchain's check (32 roots, 184,653 declarations, none
  failed); the suite on the binaries (81 entrypoints; the native tie 86 checks, one more for
  `v3/pins/emit/big_field`; 626 and 40 of the two build tests); the replay gate. The seven
  build programs of the compile step (the largest resident set of a process; `say` alone,
  the six others side by side): a checked build 3.8 to 4.3 GB, 161 s alone; the built
  program's run after it `greet` 1.4 GB, `twice` 4.7, `shout` 5.0, `up` 5.2, `say` 5.4,
  `wrap` 5.7, `echo` 9.3, in 40 s alone and 50 to 80 s side by side. Of those runs the most a
  full collection found live was 0.2 GB (`greet`) and 1.3 to 2.0 GB (the others), and the
  heap's extent three to six times that (`echo`: 1.6 GB live, 4.3 GB marked at the last
  collection, 9.8 GB of heap). The census
  of the loader's closure by its checked load (`v3/tools/load.shard` with K's directory and
  the facilities'), as that load's records count it — `DEFINE` and `INSTANCE`, `RUNNABLE fn`,
  `DISCHARGE … proved` —: 9,873 functions, 9,782 definitions, 91 programs; 1,991 obligations
  proved, of 798 functions; 188 s at 3 GB (2026-12-06). Counted again 2026-12-14, with the
  back end's constants, the library's list file under K, the instances read from source and
  `arith`'s rows for a `Nat` difference in the tree, and the fuel of a block's walk: 10,109
  functions, 10,018 definitions —
  two of them instances —, 91 programs; 2,056 obligations proved, of 814 functions. And with
  the search's told functions and its calls in the view, and a walk's move onto a later
  environment, the signatures read ahead and a list's length the library's: 10,158
  functions, 10,043
  definitions, 115 programs — 24 more, the walk's loop made of functions that hand a call
  out, the values of a call compared and read, the functions a goal reaches, and three of
  the view's calls —; the obligations as they were. And with the indices and counts of
  K's data on `Nat`, one more, the import's reader of a natural number: 10,159 functions,
  10,044 definitions. And with the helper file's `nth`, `take` and `drop` gone and two
  helpers of naturals in: 10,158 functions, 10,043 definitions.
- Names made cheap, tried two ways and not built (2026-12-06; the bar is in Build and gates).
  On the checked load of the toolchain, four loaders side by side, run twice, every output
  the same bytes: a hash kept in each name — emulated in the emitted C: a third field in a
  name's cell, filled where the cell is made from the parent's hash and the component;
  `hash_name` reads it and `name_eq` compares the two hashes first — 15% and 18% less time;
  K's join of closures through an index of the names gathered so far (`k/axioms.shard`
  `closures_of`, the lists the same, in the same order) 9% and 5% less; both 19% and 17%
  less. Calls: 46.3 thousand million; 30.8 with the hash, 37.1 with the index, 29.1 with
  both. A hash does not spare the comparison of two equal names, which a table's hit is;
  and in a profile of the loader with both changes what is left of comparing and hashing
  names is 19% of its time, so names at no cost at all are 1.5 times the throughput at the
  most. On the Init replay the two change nothing: 604 s without, 607 s with both, side by
  side. After them the load's time is allocation and collection (over a third of the
  samples), the maps keyed by integers (12%), and K's inference and conversion.
- A pipeline with the `native` job's steps one after the other (#898, 2026-12-07; the runner,
  seconds from the job logs): `native` 14,201 s and with it the pipeline — the build 861
  (the twelve roots over the whole toolchain 500 to 716 s of emit each, the loader's 603 and
  its compile 52), the emit tie 100, the toolchain check 1,896, the native tie 3,457 (3,221
  of it the loader pins' harness under the bootstrap, one process), the suite on the binaries
  703, `claim_build.sh` 5,574 (`thrice`: its build 860, its run 1,542, then the model's run
  of its cases, one process the log does not time), `stop_facts.sh` 779 (one build, 764),
  `tie_shapes.sh` 677 (one build, 632). `v3` 4,688 s: 78,475 seconds of entrypoints at 24 at
  a time, 40,858 of them the compile step's tests, the longest entrypoint 4,142. `replay`
  2,740 s, the replay itself 2,325 at 26 GB. Of the 53 code pushes behind the last 60
  pipelines, 25 changed only `v3/compile/` and documents.
- The Rust evaluator built with `panic = "abort"` (2026-12-09; the old build and the new
  side by side, the output the same bytes): a loader's start on the smallest pin 32 s to
  25, five pairs; `rows_test.shard` 93 s to 79; `matcher_test.shard` 97 s to 80; the
  loader's own emit 177 s to 151, the C text the same 39 files. `lto = "fat"`, `lto =
  "thin"` and `codegen-units = 1` alone: 32 s each, as without; all three with the abort
  24.6 s; a build guided by a profile of that start 24.0 s. In a profile of the start the
  evaluator's own loop is 71 % of the samples (`push_args`, `eval_ir`).
- The kept checks of the toolchain's two views made by a load of the two directories alone
  (`v3/build.sh --keep`, 2026-12-09): 217 s, and each record the same bytes as the one a
  client's load writes (3.4 MB and 10.1 MB).
- A pipeline with the `native` job's steps at the same time, 24 to each (#903, 2026-12-09,
  `dd8cf00a`; the pipeline before it still on the runner, its `native` job beside this one
  from start to end): 2 h 13 for 898's 3 h 58. `native` 7,937 s — the build 805 (the
  loader's binary standing at 716), the kept checks 1,200 from there; from the build's end
  the emit tie 287, the native tie 2,298, the suite on the binaries 3,452 (its entrypoints
  52,976 seconds together where the same 48 took 9,091 on 898), the toolchain check 4,657;
  from the kept checks' end `stop_facts.sh` 343, `tie_shapes.sh` 432 and `claim_build.sh`
  5,847 (its builds 307 to 575 s each on the kept checks; `thrice`: its build 575, its run
  2,280, the model's run of its cases the rest). The gates had all ended 5,462 s into the
  script, and the last 2,300 were that one process. `v3` 5,672 s, 98,582 seconds of
  entrypoints over the 57 that 902 has too, on the evaluator's faster build; `replay`
  3,607 s.
  The pipeline before (#902, `90d00fd7`, the steps one after the other; alone on the runner
  for its first 1 h 31): `v3` 4,049 s, 63,765 seconds over those 57 entrypoints; `replay`
  2,477 s; `native` 13,791 s — the build 640, the emit tie 74, the toolchain check 1,654, the
  native tie 3,302, the suite 932, `claim_build.sh` 6,773 (its twenty-one builds started
  together, each made the kept checks itself, 1,227 to 1,909 s a build), then on those
  records `stop_facts.sh` 117 and `tie_shapes.sh` 148, a build 102 s where 898's took 764.
  A process at the ordinary priority beside niced ones in a group held to a count of
  processors (the dev box, a group of 4, 2026-12-09): a fixed piece of work 4.1 s alone,
  4.3 s beside 3 niced loops, 16.5 s beside 12; with no limit and 12 beside it, 4.4 s.
- The same with the four steps that start together at 32 between them (#905, 2026-12-09,
  `0b6f41f2`; the `compiler` branch's pipeline 904 on the runner, its `native` job beside
  this one from start to end): `native` 6,952 s — the build 538 (the loader's emit 426), the
  kept checks 956; from the build's end the emit tie 320, the native tie 1,049, the suite on
  the binaries 1,246, the toolchain check 3,155, so every gate ended 3,693 s into the script
  where 903's ended at 5,462; from the kept checks' end `stop_facts.sh` 218, `tie_shapes.sh`
  283 and `claim_build.sh` 5,353 (its builds 365 to 451 s each, the twenty-three of the
  three scripts compiling their C text at the same time; `thrice`: its run 2,076, the model's
  run of its cases 2,826, the script's last 47 min). `v3` 4,411 s, 73,614 seconds of
  entrypoints over the 58 that took 65,378 on 902, with 904's three jobs beside it;
  `replay` 2,270 s. The runner takes four jobs at a time and 904 held three: this pipeline's
  `replay` waited 39 min for a place and its `native` 1 h 14, and the pipeline was 3 h 11
  for jobs of 1 h 14, 38 min and 1 h 56.
- The same after the merge of `compiler`, the model's run of a build program's cases on a
  built runner (#907, 2026-12-09, `e6b113a6`; no other pipeline on the runner): the pipeline
  1 h 20. `native` 4,150 s — the build 659, the kept checks 1,050 from the moment the
  loader's binary stood, the emit tie 446, the native tie 1,745, the suite on the binaries
  1,870, the toolchain check 2,970, so every gate ended 3,629 s into the script;
  `stop_facts.sh` 309, `tie_shapes.sh` 1,163 (its program's run 893 s, 90 on the dev box),
  `claim_build.sh` 2,396 (twenty-three builds of 394 s on average, the longest run 1,543),
  the script 4,001. `v3` 4,728 s: the suite 4,578, 70,422 seconds of entrypoints 24 at a
  time, the longest 3,678 (the loader pins' harness), the last to end
  `compile_modules_test.sh`, 3,420 s from a start 1,157 s in — the kept seconds scheduled
  24 at a time in the list's order end at 4,577, and longest first at 3,678 (computed, not
  run). `replay` 2,985 s, the replay itself 2,614.
- The same with the suite's ten longest entrypoints started first (#911, 2026-12-09,
  `f2bbab27`; no other pipeline on the runner): the pipeline 1 h 10. `v3` 3,843 s: the suite
  3,690 (3,678 computed), as long as its two longest entrypoints, the loader pins' harness
  and `compile_modules_test.sh`, 3,689 s each; 71,263 seconds of entrypoints, 2,969 at 24 at
  a time. Three of the ten took longer than on #907 — `compile_modules_test.sh` 3,689 for
  3,420, `compile_writer_test.sh` 3,199 for 2,665, `compile_up_test.sh` 2,709 for 2,299 —,
  the other seven within 111 s of it. `native` 4,170 s — the build 620, the kept checks
  1,071, the emit tie 395, the native tie 1,315, the suite on the binaries 1,475, the
  toolchain check 2,882 and ended 3,502 s into the script; `stop_facts.sh` 195,
  `tie_shapes.sh` 1,063 (its program's run 903), `claim_build.sh` 2,387 (twenty-three builds
  of 358 s on average, the longest run 1,550), the script 4,018. `replay` 3,049 s, the
  replay itself 2,611. The checks counted as on #907.
- What the replay job reads (2026-12-09, the dev box, `strace -f` of `v3/build.sh` for K's
  binary and of `v3/t0_full.sh` through its tie): 81 tracked files outside one program — the
  loader's and K's sources under `v3/ast`, `v3/kernel`, `v3/kernel/k`, `v3/meta`,
  `v3/meta/prog` and `v3/tools/load.shard`, `init.facts`, `rt.h` and four scripts —, none of
  them a document or under `v3/compile/`. The one program is the build's `sha256sum` over
  every `.shard` under `v3`, 1,003 files, 207 of them under `v3/compile/`: the build hashes
  its tree before the emit and compares, after the compile, only the files of the binary's
  stamp. Not traced: `cargo build` (`rust_bootstrap/`), `v3/export.sh` (`v3/axioms.lean`),
  the replay past its first 100,000 lines (the binary over the export alone).
- The replay's record on the runner (2026-12-09 and 10). Pipeline #913, the push that
  brought the record: no record was there, the replay ran (2,626 s, the job 3,011) and wrote
  its stamp. That job started again by hand: the stamp found, the job over in 44 seconds.
  Pipeline #914, the first push after it that changed only `v3/compile/`: the job over in
  17 seconds, naming #913's job; the pipeline 1 h 10 as before, its length the `native`
  job's (4,147 s).
- Where evaluation time goes, and constants computed once (2026-12-12, `main` at `1c8510d9`
  and the change after it; single runs, alone on the machine unless said). The same job, the
  loader's emit of itself: bootstrap 141–144 s, binary 15.5 s. The bootstrap's time is its
  interpreter's own work — three quarters in dispatch, a fifth in memory. A binary's is
  allocation: `rt_alloc` with the collector in it is 61% of the emit's samples and 56% of the
  run of the compile step's build program `show`; cells that hold one byte of a list are 61%
  of all cells in the emit, 34% in a checked load of the toolchain and 39% in `show`'s run,
  in the last two nearly all of them literals built again at each use. With constants
  computed once, before → after, the outputs the same: the loader's emit 15.5 → 10.5 s and
  658 → 380 million cells; the checked load of K's directory 27.5 → 22.5 s and 935 → 540
  million cells; the checked load of the whole toolchain (the loader's root, K's directory
  and the facilities') 171 → 153 s, 4.52 → 2.85 thousand million cells, and half of its 47
  thousand million calls are the comparison of names either way; `show`'s run, the two side
  by side, 143 → 114 s, 4.38 → 2.54 thousand million cells, 16.3 → 13.1 GB at the most;
  `v3/build.sh --keep` 205 → 179 s. Tried on the
  same runs and not built: the next free cell prefetched in `rt_alloc` (5–7%); `-O3` and
  link-time optimisation (nothing); the call counters left out (2%, within the noise). The
  collector switched off — a bound and no option, 19 to 28 GB held —, side by side with other
  runs: the emit 17.0 → 10.5 s, K's directory 31.5 → 25.0 s.
- K on the library's list file, and a build's load that passes proofs over (2026-12-13, the
  development machine, single runs). The checked load of K's directory is 22.5 s before and
  after, 99 declarations more for the file's realizations and lemmas; the loader's emit of
  itself 10.0 s; `v3/build.sh --all` 330 s and `--keep` 165 s, the kept record of K's
  directory written with the library's file in its closure. The table of Init's facts the
  bootstrap reads K by went from 42 to 72 lines.
- An instance read from its template's source against the erasure of the template's
  elaborated body (2026-12-13, the development machine). Under `--both` over every file of
  the tree that passes a function — `v3/examples/template`, the loader's pins `template_*`,
  `v3/pins/readings`, and K's directory with its two calls of `List.map` —, 104 instances
  read both ways, each one text; not compared, six instances of templates that take a
  package. The three dumps — the checked load's, the build's read, the Rust reader's — are
  the same bytes on each of those roots that passes no package. Over K's directory under
  `--both`: 5,580 programs read both ways, none differing. A wrong rule is seen: with the
  captured values put after a static parameter's arguments, in the classifier `--both`
  reports the three instances of the fixture that capture as `differs` and the build's dump
  differs from the checked one in those three lines; the same change in the Rust reader
  alone makes its dump differ from the loader's in the same three. The Rust reader grew
  from 3,600 to 4,530 lines for it, the classifier by 330 and the loader by 220. The
  loader's emit of itself on the bootstrap is 150 s (147 before), `v3/build.sh --all` 355 s,
  the replay of Lean's library by the binaries 564 s with the tie on its first 100,000
  lines, `parity_test.sh` 32 closures and 187,454 declarations with none differing,
  `toolchain_check.sh` 32 roots in 751 s, the native tie 86 checks in 188 s, the emit tie 32
  roots in 421 s.
- A call typed by what its arguments state, and a lambda with its result written
  (2026-12-13, the development machine, two pipelines running beside it). Under `--both`
  over the same files and `v3/pins/readings/stated.shard`, 107 instances read both ways,
  each one text, and the three dumps the same bytes on each root that passes no package;
  K's directory, 5,580 programs read both ways, none differing. A wrong rule is seen: with
  the function arguments left out of what fixes a call's type arguments, the classifier's
  dump of `stated.shard` under `--unchecked` differs from the checked one in four lines —
  the two instances at `Nat` —, and the same change in the Rust reader fails its unit test
  on the instance's name. About 100 lambdas of the examples and the pins took a result
  type; no toolchain source passes one. The classifier grew by 180 lines, the elaborator by
  65, the Rust reader by 100. `parity_test.sh` 32 closures and 187,620 declarations with
  none differing, `toolchain_check.sh` 32 roots with nothing refused in 854 s, the native
  tie 86 checks in 187 s, the emit tie 32 roots in 449 s, `v3/build.sh --all` 335 s.
- A binding read at the type it states, and a call held at the type expected of it
  (2026-12-13, the development machine with other sessions' builds beside it: the times are
  not to be compared with the entries above). Under `--both` over the same files, 110
  instances read both ways, none differing — the fixture's six, three of them new —, and the
  comparison's table is otherwise the one before, line for line; the three dumps the same
  bytes on each root that passes no package. With the holding switched off in the Rust
  reader its unit test fails, the binding subtracting as `Nat` does and the instance named
  at `Nat`; in the loader before the change the two loads' dumps of the reproductions
  differed in the lines of each function concerned. The toolchain's own typed bindings — 62
  in `v3/kernel`, `v3/meta` and `v3/tools`, 17 in `v3/compile` — read as they did:
  `parity_test.sh` byte-identical on 32 closures, `toolchain_check.sh` nothing refused, one
  build program of the compile step built and run (112 checks). The classifier grew by 100
  lines, the elaborator by 30, the Rust reader by 90. The loader's pins on the binaries
  153 s; the suite on the binaries, 81 entrypoints, 8 at a time, under ten minutes.
- One module of K on `Nat` sizes (`kernel/level.shard`, 2026-12-13; `v3/bin/t0` and
  `v3/bin/load` built from the commit before and from the change, the same workload under
  each, the outputs the same bytes). The source: 23 lines in, 25 out; thirteen
  `Int.natAbs` and six citations of `natAbs_pred` gone, six descents rewritten (one
  `(exact (Nat.sub_one_lt h))`; five a `have` of it and `(arith)`, as before with the
  integer's fact), no row more in the table of Init's facts. `arith` does not prove
  `(- k 1) < k` from `¬ k = 0` by itself — a `≠` is no row to it —, which is why the
  `have` stays. The binaries are the size they were to 200 bytes. By
  instructions counted in user space, which the machine's other work does not move as it
  moves seconds: the checked load of the loader's closure 1,668.4 → 1,668.8 · 10⁹ (+0.02%);
  the replay of the export's first 800,000 lines, 7,053 declarations, 208.1 → 211.5 · 10⁹
  (+1.6%; 29.6 s and 30.1 s). The module's own functions are under 1% of the replay in
  both. The 1.6% is the C compiler's: the level functions share a file of the emitted C
  with the term functions, and after the edit it calls `bool_and`, `rt_int_eq` and
  `rt_truthy` where it had inlined them — in `expr_eq_tree`, the comparison of two terms,
  among others (the profiles by symbol, and the call sites in the two binaries). A build
  of the old module with only the new helper `max_nat` beside it counts 208.1: the edit
  moved the compiler's choices, the added function did not. So an edit of K's source can
  move the replay by a per cent or two either way with nothing in it slower; the
  runtime's small operations are `static inline` at `-O2`, a request the compiler may
  turn down. Seen in the emitted C then, and not on a hot path in this module: `Nat.sub`
  was a function of its own at each place it stood as an argument, where `-` on `Int` is
  one inlined operation (since a runtime operation: Programs and the back end).
- `Nat.sub` as an operation of the runtime (2026-12-13; `v3/bin/t0` built from the commit
  before the first module's conversion, from that conversion, and from this change, the
  replay of the export's first 800,000 lines under each, the outputs the same bytes):
  208.1, 211.5 and 208.4 · 10⁹ instructions. The binary is 400 bytes smaller than the
  conversion's. What part of the 3.1 · 10⁹ is the operation's own and what part the C
  compiler's choices moving again was not taken apart.
- K's own counters on `Nat` (2026-12-14; `v3/bin/t0` and `v3/bin/load` built from the commit
  before and from the change, the same workload under each, the outputs the same bytes).
  The source: 208 lines in, 225 out, over seven files; 75 of the 94 measures through
  `Int.natAbs` in K's directory gone; no row more in the table of Init's facts. By
  instructions in user space: the replay of the export's first 800,000 lines 208,443.40 →
  208,443.42 · 10⁶; the checked load of the loader's closure 1,667.300 → 1,667.296 · 10⁹.
  Nothing moved: the step of the depth is the same few instructions on either type.
- A walk's solver without the two kinds of work it leaves out (2026-12-14; Proofs and
  automation. The lexer's build program built from the tree before and from the change, on
  its claim, the machine shared with other work). The build alone 16 min 50 s → 8 min 14 s;
  the two side by side 21 min 48 s → 13 min 38 s; what each prints the same bytes: 43
  questions filled, K accepts 47. By a probe outside the tree on every application, the
  search on: 1,171 s → 483 s; a meaning's tests settled 527 → 149, the searches'
  applications 375 → 186 — more than the applications thrown away had cost (50 s of the
  first tie's 195): a lemma left out where no level is left is also not REFUSED there, and
  the lemma that concludes a comparison with a numeral fell from 365 refusals to 151, 140 s
  to 44. In that build 4,838 of the solver's 29,648 goals had no unknown, and 1,225 times
  one was met that had failed. A claim with a wrong statement planted — a tie that claims
  16 bytes of room where its code takes 24, the lexer's claim cut after its first tie over
  a character —, side by side: 7 min 56 s → 3 min 12 s, the same two questions left open
  and the same bytes printed. What is left of the lexer's 483 s: hypotheses refused, 96 s
  in the searches and 56 s in the settlings, and that one lemma.
- A walk's solver without the two further kinds of work it leaves out, and every goal through
  one door (2026-12-20; Proofs and automation. The lexer's build program built from the tree
  before and from the change, run on the lexer's claim and on a claim of its loop's tie alone
  with the two ties it cites, the program's kit of 108 lemmas; function entries as the runtime
  counts them, `SHARD_STATS=1`, since the machine's other work doubled the seconds of some runs
  and not of others). The loop's tie alone: 232.2 thousand million entries → 149.9, the two side
  by side 21 min 25 s → 13 min 58 s, the 593 lines printed the same bytes, twelve questions
  filled; with no fact tried on an equation of two different numerals and every lemma's premises
  left as they were, 174.5 — so that one is a quarter of the tie's work and the premise only a
  fact closes a tenth more; memory at its most 7.6 GB → 5.4. The whole build: 255.7 → 169.2, the
  711 lines the same bytes, 22 questions filled, K accepts 26; 16.2 GB → 15.7. The whole build
  with `--search`, every goal the search's: 198.7 — a sixth more entries than the solver's,
  1,170 s of processor time where the solver's run before it took 1,145 —, the same lines but
  the counts' and each question's "by the search"; 16.9 GB. `up` beside itself, before and
  after: 106.4 s and 106.8 s of processor time, the same bytes. The search's sixteen theorems:
  the same steps by the search and by the solver as before, line for line. Five more builds by
  the change (`thrice`, `scratch`, `rev`, `tell`, `own`): 521 checks, none failed. Two programs
  whose kits hand over a library's pieces, run with `--search`: `own` one question filled and
  six left open, `thrice` seven filled and ten left open, the same lines before the change and
  after — the search's judge reads no fact.
- A fact said as pieces as ways a search takes (2026-12-20; Proofs and automation. Build
  programs built from the tree with `main` a07d37fb merged in — a symbol a `String` —, each
  run on its claim with the solver and with `--search`; function entries, thousand
  millions). `own`: 3.12 and 3.23, seven questions filled either way where the search left
  six open; `ownf`: 3.60 and 3.71, five; `thrice`: 19.2 and 20.0, nineteen where the search
  left ten open; `up`: 10.7 and 10.8. What each prints is the same lines either way, but for
  the outline's module in the counts and whose a question's side goals were, and the
  solver's runs print the bytes they printed before. The lexer, the two side by side:
  170.0 and 199.6 — 17 min 34 s and 22 min 33 s, 13.0 and 13.5 GB —, each the 711 lines it
  printed before. So the search's sixth more entries there is a quarter more time: the
  entry above set 1,170 s of processor time against 1,145 from two runs that were not side
  by side, and understated it. It is the work of the one control the search lacks, a goal
  that stands alone. Two wrong claims of `own` (a word made two more where the code makes
  it one more; a pool's count left as it was): each leaves its one question open either
  way, the same lines, 2.89 and 3.00, 3.85 and 3.92. The search's sixteen theorems: the
  same steps as before, line for line. Gates on that tree: stop facts 40, tie shapes 97,
  the file test 172, the claim builds of `up`, `thrice`, `own`, `ownf` and `rev` 472
  checks, none failed.
- A goal that stands alone as one way of a state under the search (2026-12-21; Proofs and
  automation. Build programs built from the tree with `main` 24b8acc7 merged in, each run on
  its claim with the solver and with `--search`; function entries, thousand millions).
  `own`: 3.117 and 3.147; `ownf`: 3.597 and 3.627; `thrice`: 19.15 and 19.22; `up`: 10.65
  and 10.70 — the search's more work 0.9 %, 0.8 %, 0.3 % and 0.5 %, where it was 3.5 %,
  3.1 %, 4.5 % and 1.0 %. The lexer, the two side by side: 169.96 and 169.33 — the search
  0.4 % under the solver, where it was 17.5 % over —, 24 min 46 s and 23 min 49 s, 11.9 and
  13.0 GB. Each run prints the lines it printed before the change, the solver's and the
  search's (711 for the lexer), and the solver's counts are the numbers they were to the
  digit. Why the search's count is under the solver's on the lexer was not looked into. Two
  wrong claims of `own` (the entry above): each leaves its one question open either way,
  the same lines, 2.893 and 2.922, 3.854 and 3.884. The search's sixteen theorems: by the
  solver the same lines; by the search the same ways applied and the same that went
  through, theorem for theorem, and 3 to 37 more calls answered each, a search for each
  goal that stands alone; asked for the smallest path first, the chains of 2, 4 and 6 take
  15, 56 and 335 ways where they took 17, 219 and 734. Gates on that tree: stop facts 40,
  tie shapes 97, the file test 172, the claim builds of `up`, `thrice`, `own`, `ownf` and
  `rev` 472 checks, none failed. On the compile session's `show`, whose link checks the
  reader's loop, the solver of the two kinds of work before this one moved nothing: 44.62
  and 44.61, the same 599 lines (that session's pair).
- The search a build's default (2026-12-21; Proofs and automation. Build programs built
  from the tree with `main` e27a0e9b merged in, each run on its claim with no switch and
  with `--solver`; function entries, thousand millions). `own`: 3.284 and 3.254; `ownf`:
  3.786 and 3.756; `thrice`: 19.92 and 19.86; `up`: 10.94 and 10.89 — the search's more
  work 0.9 %, 0.8 %, 0.3 % and 0.5 %, as it was; each count a twenty-fifth over the entry
  above, the solver's too, which is that `main`'s text as `String` and not this change.
  Each run with no switch prints the lines the solver's run printed before, but for the
  session's counts, which have the outline's module (`own`: 28 modules, 2,118 accepted and
  366 defined; 29, 2,144 and 369, with 3 runnable); each with `--solver` those lines, a
  filled question's saying the solver. The lexer with no switch: 22 questions filled, K
  accepts 26, its 711 lines the solver's but that one, 172.41, 12.7 GB. Gates on that
  tree, every build on the search: stop facts 40, tie shapes 97, the file test 172, the
  claim builds of `up`, `thrice`, `own`, `ownf`, `rev`, `tell` with its library, `scratch`,
  `show`, `nest`, `greet` and `fills` 971 checks, none failed.
- A refusal its symbol behind the walk's door (2026-12-21; the toolchain as a library,
  `proof_quiet`. Build programs built from the tree with `main` 87a3a0f2 merged in, with
  the mark set in `v3/compile/walk.shard` `tw_solve_on` and `tw_settle` and without, each
  run on its claim; function entries, thousand millions). The lexer, the two side by side:
  172.41 without the mark, 113.73 with it — a third less —, 1,387 s and 940 s, 14.3 and
  11.8 GB, the same 711 lines. `own`: 3.284 and 3.247; `thrice`: 19.92 and 19.72; `up`:
  10.94 and 10.86 — a hundredth less, a small program's work being its load and K's
  checks —; with `--solver` the same fall, the same lines. A wrong claim of `own` (the
  first tie's word 1 made 2): its question left open either way, the 46 lines the same —
  what is shown of an open goal is written from a state with the mark off —, 3.055 and
  3.018. The search's sixteen theorems by the search and by the solver: the same lines.
  Gates with the mark: stop facts 40, tie shapes 97, the file test 172, the claim builds of
  `up`, `thrice`, `own`, `tell` with its library, `scratch` and `rev` 633 checks, none
  failed, each at the count it had.
- The walk's prover in three files of its own (2026-12-21; Proofs and automation. Build
  programs built from the tree with `main` 4824d0e7 merged in, before the split and after,
  each run on its claim; function entries). The same to the digit: `own` 3,138,306,507 with
  no switch and 3,108,464,726 with `--solver`; `thrice` 19,147,909,179 and 19,083,868,891;
  `up` 10,670,623,954 and 10,619,074,692; a wrong claim of `own`, its question left open,
  2,911,467,368; the lexer, 22 questions filled and K accepting 26, 111,847,391,775 — 17
  min 2 s beside other work and 10 min 57 s with less of it, 15.6 and 15.2 GB. Every line
  of every run the same, the lexer's 711 and the search's sixteen theorems by the search
  and by the solver among them. Gates on the split tree: stop facts 40, tie shapes 97, the
  claim builds of `up`, `thrice`, `own`, `tell` with its library, `scratch` and `rev` 633
  checks, each at the count it had; the file test 178, six more than it made, the three
  files in its two lists.
- The walk without a solver of its own (2026-12-21; Proofs and automation. Build programs
  built from the tree with `main` 4824d0e7 merged in, before the loop was deleted and
  after, each run on its claim; function entries). Every line of every run the same: `own`
  3,138,306,507 before and 3,138,085,558 after; `thrice` 19,147,909,179 and
  19,147,094,943; `up` 10,670,623,954 and 10,670,170,086; a wrong claim of `own`, its
  question left open, 2,911,467,368 and 2,911,277,983; the lexer, 22 questions filled and
  K accepting 26, its 711 lines, 111,847,391,775 and 111,846,364,697, 10 min 20 s, 14.7
  GB; the search's sixteen theorems. The few entries less are a question's search made
  once where it was made again to word a filled question's line. A build given `--solver`
  is refused with the usage; one whose root has no `compile/outline.shard` leaves each
  question with `— no search: the session does not hold the outline's program`, and fails.
  Gates on that tree: stop facts 40, tie shapes 97, the file test 178, the claim builds of
  `up`, `thrice`, `own`, `tell` with its library, `scratch` and `rev` 633 checks, none
  failed, each at the count it had.
- A list's length the library's, and the signatures a file's bodies are read by (2026-12-15;
  user-space instructions, binaries built from `9e80c9c1`, from the commit of the signatures
  and from the one after it; outputs identical). The checked load of the loader's closure:
  1,678,078,797,441 with neither, 1,683,273,475,046 with the signatures read ahead (0.3 %
  more: every signature of a file read once before its bodies), 1,683,424,492,828 with the
  length the library's too. The replay of the first 800,000 lines of Lean's library, which
  the signatures do not touch: 208,443,427,179 → 210,872,059,442, 1.2 % more — and not for
  the length: by symbol, `len` took 0.46 ×10⁹ instructions and `List.length` takes 0.44.
  What moved is what the C compiler inlines in the emitted file: `bool_and` 0.02 → 1.24
  ×10⁹, the runtime's integer equality 0.10 → 0.76, `eq_left` 0 → 0.27, each out of line
  where it had stood inside `expr_eq_tree` (17.47 → 16.24), `im_find` (15.72 → 14.80) and
  `expr_d` — the same swing, the other way, as the level module's change and the one after
  it. Nothing in the tree fixes what the C compiler inlines.
- The indices and counts of K's data on `Nat` (2026-12-15; user-space instructions,
  `v3/bin/t0` and `v3/bin/load` built from the commit before and from the change, outputs
  identical). The source: 198 lines in, 185 out over nineteen files, and a pin; twelve of
  the nineteen measures through `Int.natAbs` in K's directory gone; the table of Init's
  facts as it was, 72 lines. The replay of the first 800,000 lines of Lean's library:
  210,872,057,514 → 209,563,208,717, 0.6 % fewer — and by symbol it is the C compiler's
  inlining again, back the way it went with the length: `bool_and` 1.29 → 0.02 ×10⁹ and
  the runtime's integer equality 0.70 → 0.29, inside `expr_eq_tree` once more (16.24 →
  17.88); of the change's own, `max_nat` stands out of line where `max_int` was inlined
  (0.40), and the instantiation's step is `Nat.sub` (4.43 → 4.69). The checked load of the
  loader's closure, the same sources under each loader: 1,684,915,566,081 →
  1,685,397,742,153 (0.03 % more). The census: 10,159 functions, 10,044 definitions, 115
  programs; 2,056 obligations of 814 functions, as before — a measure changed its form,
  not its count.
- K's own files on the library's `List.get?Internal`, `List.take` and `List.drop`
  (2026-12-15; user-space instructions, `v3/bin/t0` and `v3/bin/load` built from the commit
  before and from the change, outputs identical). The source: 47 calls in 29 functions
  renamed, two of them under a test written out; 68 lines in, 51 out over six files, the
  test's two cases among them; the table of Init's facts as it was, 72 lines. The replay
  of the first 800,000 lines of Lean's library: 209,563,221,538 → 209,635,779,558, 0.03 %
  more. The checked load of the loader's closure, the same sources under each loader:
  1,686,046,777,409 → 1,687,883,805,262 (0.11 % more). The census as it was: no function
  added or removed, and no obligation.
- The facilities' list indices on `Nat` and the helper file's `nth`, `take` and `drop` gone
  (2026-12-15; user-space instructions, `v3/bin/t0` and `v3/bin/load` built from the commit
  before and from the change, outputs identical). The source: 348 lines in, 331 out over 39
  files; 151 calls renamed; an integer kept and read past a test of its sign in thirteen
  places; five measures through `Int.natAbs` gone. The replay of the first 800,000 lines of
  Lean's library: 209,635,785,282 → 209,519,881,753 (0.06 % fewer; K's source is as it
  was, the helper file three functions shorter). The checked load of the loader's closure,
  the same sources under each loader: 1,683,788,137,284 → 1,688,081,891,612 (0.25 % more).
  The census: 10,158 functions, 10,043 definitions, 115 programs; 2,056 obligations of 814
  functions, as before.
- What a load that checks pays to cite one of Init's text functions (2026-12-18; one file of
  one theorem each, the loader's binary of 2026-12-15; a file that cites none: 1.99 s, 0.62
  GB, 0.41 thousand million calls). The side that builds — a literal, `String.append`,
  `String.push`, `String.ofList`, `String.decEq`, `String.utf8ByteSize`, `Nat.repr`,
  `Int.repr`, `Char.ofNat`, and the lemmas `List.utf8Encode_cons`, `_singleton`, `_nil`,
  `ByteArray.toList_data_append`, `ByteArray.IsValidUTF8.append`, `String.toByteArray_inj` —:
  1.7 to 2.2 s, 0.6 to 0.7 GB each. The side that decodes: `String.length` 15.2 s;
  `String.toList` 15.4 s, 2.9 GB, 2.7 thousand million calls; `String.fromUTF8?` 16.6 s, 3.0
  GB; `String.toList_ofList` 24.9 s, 5.0 GB, 4.3 thousand million. On the bootstrap the file
  that cites none loads in 26 s and the one that cites `String.toList` in 202 s. The
  library's text file, twenty-one realizations with their equations, loads checked in 3 s;
  `v3/examples/string` builds to a binary of 66 declarations whose output is the evaluator's.
- The side that decodes, built (2026-12-19; the loader's binary of that day, the dev box with
  other loads beside it). `v3/std/utf8.shard`, twenty-two realizations and the theorems that
  tie them, loads checked in 25 to 34 s and 2.9 GB — 268 declarations accepted with what it
  imports —, and on the bootstrap in 362 s and 1.8 GB; `string.shard`, now twenty-nine
  realizations, in 5 s and 1.0 GB. While the file grew: with the single-character decoder and
  the validator at an index it still loaded in 8 s; the first proof that names a lemma of
  Init's theory (`ByteArray.isUTF8FirstByte_of_validateUTF8At`) took it to 32 s. THE READING
  OF PROGRAMS ALONE PAYS THE SAME: a file of one function that names `String.toList`,
  `--unchecked`, 18.0 s and 2.88 GB; without the flag 17.0 s and 2.88 GB; a function over
  numbers, `--unchecked`, 2.6 s and 0.60 GB; `utf8.shard` `--unchecked` 32 s and 3.0 GB. What
  a load names of Init is fetched through K, each declaration checked with all its value and
  proof rest on, whatever the flag (`OPEN.md` §3). `v3/examples/text/utf8_main.shard`, 100
  declarations in the text the readers are compared by, writes the same thirteen lines under
  the evaluator and on the Rust engine.
- A build's read with Init's theorems by statement (2026-12-19, the dev box; the figures
  "where it was" are the entry above's, taken the day before on the same probes). A file of
  one function over numbers, `--unchecked`: 0.9 s and 0.23 GB on the loader's binary where
  it was 2.6 s and 0.60 GB, and 12 s on the bootstrap, where the load that checks takes 26.
  The same naming `String.toList`: 1.0 s and 0.24 GB where it was 18.0 s and 2.88 GB, 14 s
  on the bootstrap where it was 202. `v3/std/utf8.shard`: 1.3 s and 0.25 GB where it was
  32 s and 3.0 GB. The loader's own root: 3.1 s and 0.29 GB. The load that checks is as it
  was (the function that names `String.toList`: 12.8 s, 2.75 GB). Counted from the export:
  the toolchain's kit rests on 1,083 declarations whole, and on 775 with the pinned
  constants' closure whole (539) and every other theorem by its statement; with
  `String.toList` named, 3,556 and 912. The build of the 32 roots: the loader's emit on the
  bootstrap 144 s where it was 164, the 32 emits together 506 s where they were 599. The
  comparison of the two readings over the 32 closures (`parity_test.sh`, each closure read
  once with the flag): 369 s where it took 463.
- The share of proofs in a checked load, and Init's theorems by statement in a load that
  checks (2026-12-19, the loader's binary, CPU seconds, the dev box with another session's
  runs beside it). The share, with a loader made for the measurement that took theorems by
  statement — Init's, then a file's own as well — and nothing kept: a file of one function
  2.0 / 0.8; `v3/std/utf8.shard` 16.9 / 1.7 / 1.5; the x86 model's laws 5.3 / 3.0 / 1.7;
  the compile pass's theorem 17.9 / 14.5 / 4.1; a program's claim (`up_claim`, 67 modules,
  64 of them libraries every program shares) 27.6 / 23.8 / 5.3 — proofs are four fifths of
  a library's load, and what is left is definitions and statements entering K's
  environment. As landed, by statement on the replay's record against `--init-whole`: a file
  of one definition and one function 1.0 s and 0.22 GB for 2.0 s and 0.58 GB (on the
  bootstrap 13.9 s for 27.6); a definition that names `String.toList` 1.2 s and 0.25 GB for
  15.2 s and 2.91 GB (on the bootstrap 16.8 s, where the load that checks it took 202);
  `v3/std/utf8.shard` 2.0 for 19.0; the x86 model's laws 3.9 for 6.1; the compile pass's
  theorem 15.2 for 19.9; `up_claim` 28.1 for 31.9; `compile/test/calls/calls_run.shard`
  34.5 s and 3.86 GB for 44.4 s and 4.31 GB; the toolchain's own root, 57,369 lines printed,
  204 for 209, where the loader before the change took 207. A load takes 75 to 161 theorems
  so, 126 at the mean. THE SAME RECORDS: 108 roots — every file of `v3/std`, `os`, `models`,
  `examples` and `compile` that no other imports — loaded both ways print the same bytes,
  the `INIT:` line apart, and so does the toolchain's root; 2,491 CPU seconds by statement
  for 2,822, eight at a time. In that run eight roots took longer by statement, 4 to 20 %,
  the long hand-written chains over the x86 model; alone, the one that stood out is the
  faster so (the figures of `calls_run.shard` above): the difference was the runs beside
  it. A closure K lists there holds up to some 150 statements' names where it held three
  axioms', and K joins such lists by comparing names; it has not shown as a cost. The
  replay that writes the record: 14 minutes beside two builds. The index: ten minutes on
  the bootstrap with the oracle read, 36 s by its binary. THE SUITE BOTH WAYS (2026-12-20,
  the binaries, twelve entrypoints at a time): with the record 75 entrypoints, none failed,
  in 230 s — 2,391 s of entrypoint time; with none, from a second export directory of hard
  links, 75, none failed, in 318 s — 3,238 s. The two runs' kept outputs are the same on
  every entrypoint under `suite_tie.sh` as it stands, and none holds an `INIT:` line: the
  suite's scripts print their own lines, not a load's. ON THE RUNNER (2026-12-20): the
  record the `replay` job of pipeline 965 kept names the bytes the dev box's record names —
  the export's 347,714,179 and the oracle's 3,699,114, each with the dev box's sha256 —, so
  the export is one file on the two machines. The first suites by statement were the next
  pipelines': on the bootstrap (967, three `native` jobs beside it) 75 entrypoints, none
  failed, 48,391 s of entrypoint time, where the run before it had 94,539 with no record
  (966, two beside it) and an earlier one 56,962 (963, one beside it) — `std_test.sh` 425 s
  for 963's 1,957, `plain_test.sh` 1,374 for 2,512, `kept_test.sh` 976 for 1,597 —; the
  suite is as long as it was, the loader pins' harness, 3,495 s for 3,580. The two sides
  tie on the runner as on the dev box: a bootstrap suite with no record against a suite on
  the binaries by statement, 75 entrypoints, none differing (966's `suite_tie`).
- A pipeline's minutes by pass, and what its pushes change (2026-12-19; the first two read
  by the compile session from pipeline 958's job logs, `main` `b7a888d1`, alone on the
  runner, and from the last 100 pipelines). The pipeline 80 min. `native` 78: the build
  634 s, the kept checks ended at 1,461 s, the compile sweep 3,077 s (ended at 4,541 s),
  the check of the toolchain's sources 2,770 s, the suite on the binaries 1,787 s, the
  byte-tie gate 1,821 s, the emit tie 266 s. `v3` 4,163 s (the loader pins 3,787 s,
  `compile_modules_test` 3,774 s, `compile_writer_test` 3,290 s, `plain_test` 2,877 s);
  `replay` 2,733 s. `compiler`'s 37 code pushes: 28 with a merge of `main`, 7 to the compile
  step alone, 2 other; `main`'s 37: 23 with no file of the compile step, 11 merges of
  `compiler`, 3 to the compile step alone. A build program of the sweep is built in 341 to
  471 s on the runner beside the four other steps, 32 to 55 s on the dev box. The toolchain
  kept (`bin/ci_record.sh --toolchain`), on the dev box in a fresh clone: an archive of
  179 MB, 200 entries; restored, `v3/build.sh --all --bootstrap` finds 32 of 32 binaries at
  their stamps in under a second and `--keep` both kept checks standing in 18 s.
- A pipeline's minutes after the lexer's code was rewritten dense (2026-12-20, pipeline 963,
  `compiler` `9771cb30`; no other pipeline on the runner after the `native` job's first
  eight minutes; every load whole): `native` 6,899 s — the build 616 s, the kept checks ended
  at 1,386 s, the compile sweep 5,311 s (ended at 6,698 s), of it the run of the lexer's
  build program 4,016 s, where it was 2,149 s on pipeline 962; the check of the toolchain's
  sources 2,483 s, the suite on the binaries 1,051 s, the byte-tie gate 1,397 s, the emit tie
  219 s. `v3` 5,653 s: the Init index built again on the bootstrap after a change of its
  source, 1,846 s, and the suite 3,580 s, the loader pins' harness; `replay` 2,363 s. With
  another pipeline's `native` job beside it from its start to its end (965, `main`
  `a8040acc`, and 966): `native` 10,141 s, the sweep 8,489 s, the lexer's run 6,291 s; `v3`
  5,286 s, the harness 5,127 s; `replay` 2,322 s, the replay itself 1,940 s.
- Symbols made of symbols' texts (2026-12-20, the dev box; the binaries of the landing
  against those before it). The suite on the binaries: 75 entrypoints, none failed, and its
  kept outputs are those of the run before on 69 of them; the six that differ are the cases
  added to `sexpr_test` and `hostile_test` and four counts the new functions move — parity's
  declarations 189,306 for 189,116, the formatter's 184 for 180 and `fmt.shard`'s 163 for
  159, 28,882 forms written back for 28,873. A build's read of the loader's root: 9.8 to
  10.2 s by the binary before and by the one after, the same bytes dumped — the reader's
  check of every symbol's bytes does not show. The check of the toolchain's sources: 32
  roots, 189,306 declarations, none failed, in 1,136 s at six roots at a time beside
  another session's runs. On the bootstrap the reader's test, the hostile battery and the
  loader's test print what the binaries print, and the three readings agree on 145 checks.
- A symbol as a `String` (2026-12-20, the dev box, beside other sessions' runs at a load of
  30 to 40: instructions counted, `perf stat -e instructions:u`, and no time taken as a
  measure; the binaries of the landing against those of the one before, each on its own
  sources). A build's read of the loader's root, on the binary: 85.09 → 109.95 ×10⁹
  (29 % more; the new binary against the old on the SAME sources, 89.63 → 109.95, 23 %:
  the rest is the library's text files, now in every toolchain program's closure). The
  loader's emit on the bootstrap, a bootstrap build of the loader: 1,862 → 2,232 ×10⁹
  (20 % more). A checked load of a user's file (`examples/calc/calc_main.shard`): 14.32 →
  14.85 ×10⁹ (4 % more). The checked load of the loader's root with K's directory and the
  facilities', Init's theorems by statement: 1,699 → 1,966 ×10⁹ (16 % more; 44,653 → 44,863
  declarations accepted). The checked load of `kernel/name.shard`: by statement 18.95 →
  28.60 ×10⁹, with every proof of Init checked 29.79 → 173.03 ×10⁹ — the validator's
  theory, which a load with no record of the replay pays in every closure that holds a
  symbol, and CI's check of the toolchain's sources in every root. The loader's test on the
  bootstrap: 3,256 → 3,237 ×10⁹, no change. A build program of the compile step, its
  checked build and its run, the two views' kept checks standing (`claim_build.sh`): `up`
  2,049 → 2,200 ×10⁹, `scratch` 1,870 → 2,009 ×10⁹, 7 % more each; at a load near ten `up`
  was built in 34 s and run in 54 s before, 38 s and 59 s after. Where the 20 ×10⁹ of a build's read go, by
  samples of the two binaries on one input (4,470 → 5,486): a third to allocation — the
  copies `chars_of_sym` makes, the bytes handed to the validator, a reversal —; a sixth to
  the validator's walk of a byte array by index, on a list (`List.length`,
  `List.get?Internal`, `ByteArray.get`); a fifth to the runtime's small operations no
  longer inlined by the C compiler in a unit that grew (`rt_add`, `rt_mod`, `rt_int_eq`,
  `rt_truthy`: out-of-line copies in more units than before); the comparison of two
  symbols itself is the same loop as before. The suite on the binaries: 75 entrypoints,
  none failed once the one stored proof whose key the change moved was found again by its
  tool (`examples/tactic/use_split.auto.shard`); against the landing before, the kept
  outputs differ in counts alone — parity's declarations 191,771 for 189,306 and the table
  of facts 178 lines for 72, the formatter's modules 15 for 13 and declarations 252 for
  184, `fmt.shard`'s 231 for 163, the goals the loader pins' proofs meet 6,007 for 5,044, 28,902
  forms written back for 28,882 — and in the cases added to `sexpr_test`. The check of the toolchain's sources: 32 roots,
  191,771 declarations, none failed, nothing refused. The reference rows of K's pins made
  again on the bootstrap (`gen_pins.sh`: 206 rows, 988 names): the file differs from the
  one before in its date and in the eight names that are not ASCII, now literals. The
  census: 10,246 functions, 10,131 definitions, 115 programs; 2,059 obligations of 817
  functions — 10,222, 10,107 and 2,056 of 814 at the landing before. On the runner
  (pipeline 972 before; 973 and 976 after; each beside another pipeline for part of its
  time): the replay of Init 1,813 s → 2,210 s and 2,224 s, its peak memory 26.3 → 24.6 GB;
  the check of the toolchain's sources, where every load checks every proof of Init itself,
  2,493 s → 3,687 s and 3,525 s — a root that holds a symbol checks Init's UTF-8 theory
  there, as it does not where the replay's record stands. The `native` job is no longer
  for it: the compile step's build programs, which run beside that check, are the longer
  (6,737 s; 7,154 s and 6,142 s).
- A printer on `String` (2026-12-21, the dev box; `perf stat -e instructions:u`, a load of
  the loader's root with K's directory and the facilities', read as programs alone, with
  `--dump` and without, the difference being the printing of the program's text: 10,740
  lines, 3.8 MB — 10,735 before, the change's own five functions). On the binary: the
  printing 10.38 → 10.64 ×10⁹, a fortieth more, in a run of 110 ×10⁹. On the bootstrap:
  92.99 → 97.50 ×10⁹, a twentieth more, in a run of 2,121 ×10⁹; the printing of a test's
  root whose lines are mostly the bytes of string literals, a number each (`sexpr_test`,
  193 lines), 3.68 → 3.82 ×10⁹. What it changed, beside the type: a name's text is taken
  as it stands where its bytes were copied, the lines are sorted by their bytes where they
  stand, a number's digits go through Init's characters and their encoding, and each line
  is copied once to bytes where the view hands it on. The text is byte for byte the Rust
  reader's on all 32 closures (191,837 declarations) on the bootstrap, and the checked load
  of the loader's root gives it too. The census: 10,251 functions, 10,136 definitions, 115
  programs; 2,063 obligations of 819 functions — the five new functions all definitions.
- The view's call for a function's value (2026-12-21; `program_value`): the census 10,253
  functions, 10,137 definitions, 116 programs — the call itself a program, its worker a
  definition; parity's declarations 191,854 for 191,837. Its cost on a function the size a
  build asks of it was not measured here.
- The facilities' text as `String` (2026-12-21, the dev box; `perf stat -e instructions:u`,
  the loader's root with K's directory and the facilities', read as programs alone): the
  read 100.15 → 100.20 ×10⁹ on the binary and 2,029.4 → 2,030.8 ×10⁹ on the bootstrap; with
  `--dump` 110.36 → 110.36 ×10⁹; with `--emit` 113.77 → 114.67 ×10⁹, a hundred-and-
  twentieth more. A first conversion, which made `String` of every parameter that only
  text reaches, cost 147.45, 156.49 and 158.97 ×10⁹ for the three — half as much again:
  more than half the samples in the allocator, half of those under the copy of a text to
  bytes, at every probe of the searches of the Init index, whose rows are bytes. Converted:
  296 parameters, results and fields, 1,635 literals, 954 joins, 634 printed numbers and
  names, 127 texts of a symbol, 144 equalities and 2 orders, in 47 files; copies where
  text goes to bytes, 412 and 72 of a list of lines. Outside the tests 1,624 literals are
  still converted where used (2,770), 1,157 of them the facilities'. Held by: the checked
  load of the 19 roots that hold an edited file; the program of every one of the 32
  closures the Rust reader's, byte for byte, on the bootstrap (191,846 declarations — 8
  fewer, the facts table's own sort gone from four closures); the 75 entrypoints of the
  native suite, their outputs those of the landing before but for times and those two
  counts; the Init index built from the edited sources on the bootstrap, byte for byte the
  one built from the sources before. The census: 10,251 functions, 10,135 definitions, 116
  programs; 2,059 obligations of 817 functions.
  Text built by a known character in front, as a join of a literal (2026-12-21, measured
  the same way): the read 100.20 → 100.25 ×10⁹, with `--dump` 110.36 → 110.38, with
  `--emit` 114.67 → 114.67; the Init index's own build 385.92 → 385.92 ×10⁹, its index
  the same bytes. Converted: 26 parameters, results and fields, 92 literals, 24 such
  joins and 72 others, in 19 files — the lines of a load's records among them —; 37
  copies where the text goes to bytes. With the file of the Init index converted too the
  read was 101.20 ×10⁹, a hundredth more, and the index's build 400.19, a twenty-seventh
  more: a quoted key and a padding, built as text and copied to bytes at each line read
  and each lookup. Held as the landing before it was: the 19 roots' checked load, the 32
  closures' programs on the bootstrap, the native suite's outputs. The same root loaded
  checked, Init's theorems taken by statement: 1,970.50 → 1,972.25 ×10⁹, a thousandth
  more — and 1,970.50 again one landing later, with a field more in the elaborator's
  state (the mark of a quiet refusal): two runs of one binary agree to a millionth, and a
  thousandth between two binaries is within what the timing of collections moves. A
  build program of the compile step, which had not been measured (`own`'s, its run:
  function entries by the runtime's count, `SHARD_STATS=1`): 3,117.2 million before the
  facilities' text, 3,253.7 after it — 4.4 % more, the search's session's finding —, and
  3,145.2 with the test of two texts calling nothing for a byte; 140.37 → 140.27 ×10⁹
  instructions for that last step, the printed lines the same. By samples of that run's
  call stacks, what is left of text: Init's validator where a symbol is made of input
  bytes, a hundredth of the instructions; the test of two texts, under a hundredth;
  copies of a text to bytes, a third of a hundredth, most at a dotted name split. The
  runner's seconds do not measure the landing: on pipelines 982 and 983 the 32
  roots' checked load took 3,396 and 4,024 s and the claim builds 4,439 and 5,350 s, and
  the second pipeline's job had two or three other jobs beside it for its whole length,
  the first's none for its last fifty minutes.
- What a load pays for Init, and what the tree takes of it (2026-12-21, the loader's binary,
  one run each; instructions by `perf stat`). THE FLOOR: a file that declares one type of
  two constructors and nothing else loads checked in 0.9 s, 9.26 ×10⁹ instructions, 229
  MB; as a build reads it, 8.37; with every proof of Init it names checked (`--init-whole`),
  18.45 and 587 MB. `v3/examples/calc/calc.shard`, 67 declarations: 10.32 — nine tenths of
  it the floor. Of the floor's 225 million function entries most are the loader's own search
  of the index of all 57,977 records (`meta.ix_starts` 33 million, `meta.ix_find_key` 14
  million three times, and `bool_and` and `List.length` under them), not K and not what is
  fetched. THE EXPORT, by the index's rows: 347.7 MB — 41,896 theorems 304.9 MB (87.7 %),
  15,189 definitions 39.4, 615 inductive blocks 3.2. WHAT IS TAKEN, by a loader that
  printed each record it fetched (a copy of the sources outside the tree): the kit every
  load fetches, 831 records, 1.77 MB; a build's read of the loader's closure 1,026
  records; its checked load, Init's theorems by statement, 1,100; the library's twelve
  files 1,145; the x86 model's trial and one program's claim 950 each; the compile pass's
  theorem 958; `calc` 837 and the formatter's contract 856. Their union: 1,193 records,
  1,402 constants — 699 definitions (1.29 MB), 90 inductive blocks, 140 theorems taken
  whole (the definer's kit and what K's pinned constants cite), the axioms and the
  quotient's four, and 253 theorems by statement —, 1.92 MB taken whole, two hundredths of
  the export's records and half a hundredth of its bytes. By the first component of a name:
  `Nat` 247 constants, `List` 142, `Lean` 126, `Int` 105, `ByteArray` 78, private names of
  Init's 61, `BitVec` 33, `String` 33. A LIBRARY IN SOURCE costs more to load than that
  kit: `v3/std/string.shard` 14.55 ×10⁹ instructions checked, `v3/std/utf8.shard` 20.00,
  and `v3/std/text.shard` over the first 16.60 (11.11 as a build reads it; 225.7 and 4.4
  GB with every proof of Init checked, the UTF-8 theory its two theorems rest on). The
  figures are what `LAW.md` §6, 58 was ruled on and what `OPEN.md` §3 asks a design for.
- What a kit costs a small statement, and where a build's seconds go (2026-12-21, the dev
  box, `main` `5d337a4d`; `v3/search/test/findproof.sh`, `cost.sh`). `findproof` on its 21
  test theorems, one run: built in 40 s on the kept checks, run in 25 s and 640 MB, of
  which the searches are about a second — the file of five self-contained theorems, 3,158
  ways applied among them, is about 2 s with its load, as the file of 398 ways is. THE
  KIT'S SIZE ON THEM: three
  of the compile system's lemmas stated again (`re_put_skip`, `re_test_ltu_false_le`,
  `re_pred_falls`) with the 63 library lemmas of the lexer's kit added to their hints —
  after the lemmas the proofs need, the judge's counts are the same line for line (24, 15
  and 11 ways applied); BEFORE them, 26, 16 and 13, and 0.2 million function entries
  more: a lemma whose conclusion's key does not fit a goal is not tried on it. So the
  nine and a half minutes that sixty-nine unused lemmas cost the lexer's loop (above) are
  of the lemmas whose key DOES fit that loop's goals, and no theorem of this size shows
  them. A BUILD'S SECONDS BY ITS PARTS (`cost.sh`, one run each; function entries as the
  runtime counts them, the same as on `search` `bc78032d`): `own` 15.1 s, 3,138,085,558
  — loads 8.1, seven questions 5.6 (one 4.2), checks 1.4; `up` 76.5 s, 10,670,170,086 —
  loads 32.7, nine questions 11.7 (one 10.2), the file's theorem 7.5, the views' checks
  21.4 and the platform module's two questions 3.2; `thrice` 104.2 s, 19,147,094,943 —
  loads 41.9, seventeen questions 34.1 (12.8, 7.6, 5.1, 4.7), the file's theorem 6.0, the
  checks 19.4, the module's questions 2.8; `lex` 904 s with other runs on the machine
  (620 s alone), 111,846,364,697, 14.3 GB — loads 42.5, twenty questions 790.7 of which
  the loop's tie 681.5 and three others 42.2, 49.6 and 8.0, the file's theorem 27.5, the
  checks 41.2. The planted fault of a count in the expected file fails the gate with the
  line shown.
- The lexer's loop under parts of its kit (2026-12-21, the dev box, `search` `8725130f`;
  `cost.sh` on a claim of the lexer cut after `lx_loop_tie` — the facts, two small ties, the
  loop's — under build programs that differ in the kit's lemma list alone; two runs side by
  side each time, function entries of the whole run and the loop's question in seconds).
  The kit as it stands, 108 lemmas: 93,826,280,287, the loop 499 s. Without the 26 of the
  entry (`lex_kit`'s count, path, read and room lemmas, `path.*`, `heap_made`,
  `span_made*`, the three `*_dead`, `rep`'s `str_*`, `argv_*`, `args_*`): 84.08 thousand
  million (−10.4 %). Without 13 of the code that writes the tokens out and of the read
  (`ln_rec_fits`, `ln_next`, `ln_use`, `cp_of`, `cp_push_fits`, `cp_push1_fits`, `cp_next`,
  `cp_use`, `done_room_some`, `reads_use`, `fd_not_err`, `err_is_err`, `left_any_ok`):
  71,703,497,543 (−23.6 %). Without both, 69 lemmas left: 65,330,560,762 (−30.4 %), the
  loop 339 s beside the 499. The loop's tie is filled under each; without the three
  `*_dead` six facts of the meaning are not made, which the cut claim's ties do not use.
  A CONJECTURE THAT FAILED: that the thirteen cost because a lemma's premises are solved
  the last first, so that a room fact with unknowns is searched before the guard on a
  number's shape that would refuse the lemma at once. Three of them stated again with the
  guard last (`ln_rec_fits`, `cp_push_fits`, `cp_push1_fits`), the kit otherwise whole:
  93,857,990,849 — nothing. Read from the statements and not measured: a rule that asks
  whether a lemma which concludes a needed fact could itself apply (`keys.shard`, "a
  premise no fact closes", asks only whether one concludes it) would leave out the
  lemmas whose fact only a hypothesis starts — `ln_room` from `done_room`, the entry's
  `str_rep`, `argv_rep` —, and not those of `cp_room`, which `cp_of` concludes from a
  comparison.
- A file's proofs taken as checked (2026-12-21, the dev box under other sessions' load; the
  loader's binary, `perf stat -e instructions:u`, one run each, ×10⁹; a load without the
  flag, the load that writes the records, and the load by them). THE LIBRARY, its thirteen
  files as roots: 34.66, 35.68 and 20.23 — 222 theorems of 10 files by statement, the 770
  lines of records the same but the `INIT:` count (228 theorems of Init where 129 are
  left: a proof passed over asks for none); the ten records 28 KB. Small programs over it:
  `v3/examples/text/cut_main.shard` 16.77 and 14.78 (62 theorems of 4 files),
  `utf8_main.shard` 20.28 and 17.16 (93 of 4), `calc`'s proofs 11.38 and 10.28, the
  formatter's contract 11.92 and 11.80 — the floor of every load (above) is what is left.
  WITH EVERY PLAIN LIBRARY OF THE TREE RECORDED (44 records, 544 KB): the x86 trial's
  proofs (`v3/models/x86/buffers_run.shard`) 164.62, 169.00 and 51.37 — 362 theorems of 15
  files; 638 MB resident, and 447 by records —; the compile pass's theorem
  (`v3/compile/x86/module.shard`) 175.37 and 50.77 — 606 of 30; 799 MB, and 312 —; one
  program's claim with the kernel's view (`up_claim.shard`, `v3/os/world`) 299.62 and 98.85
  — 788 of 41; 874 MB, and 693 —, where the claim's own files see views and are read whole. The
  records of each were the same lines: 2,666, 3,354 and 4,529. Writing the records costs a
  load three hundredths. WITHOUT THE FLAG a loader built from the sources before the change
  and this one: 34.92 and 34.61 on the library, 168.49 and 165.00 on the trial's proofs,
  178.41 and 175.97 on the pass — within what two builds of one source differ by; and a
  build program of the compile step on its claim (`own`'s, as the landing stands) makes
  3,138,225,376 function entries where it made 3,138,085,558, its 293 lines the same. WHAT
  STALES A RECORD, on a scratch copy: a comment added to `std/string.shard` has that file
  and `std/text.shard`, which imports it, read whole and recorded again, the two files
  under them by their records; a proof broken in `std/text.shard` fails the load in that
  file with the other three by record; and a record whose digest was rewritten by hand to
  the broken file's is believed, the broken proof passing: what `LAW.md` §4 says is
  believed. TWO THINGS FOUND IN BUILDING: with theorems by statement and nothing more, 32
  of the library's 770 lines differed in `req=` — the key of a statement walks through the
  proofs of what it reaches (`reader.shard` `req_walk`), and a definition whose value
  cites a theorem carried the walk into a proof that was no longer there —, mended by the
  `uses` line of a record and `req_seed`; and no file that uses a base operator got a
  record, the base being read from the loader's own text and by no read of the tree, mended
  by naming it at the start of the load's log (`loader.shard` `pv_seen0`).
- Lemmas of some ties alone, on the lexer (2026-12-21, the dev box, `main` `86d57897` with
  `kit_serves`; `v3/search/test/cost.sh`, each program's build before and after side by
  side, function entries of the run). The lexer's build program with the thirteen lemmas
  of the tokens written out and of the read and the entry's twenty-three in rows that serve
  every theorem but `lx_loop_tie` (the three `*_dead` in the kit's own list, for the
  facts): 111,846,679,142 → 84,093,239,662 (−24.8 %), 616 s → 446 s, 16.0 → 13.7 GB, 22
  questions filled each time and THE SAME 711 LINES; the loop's question 302 s of the 446.
  The change of the library alone, on programs with no row: `own` 3,138,225,376 →
  3,138,322,717, `up` 10,670,423,343 → 10,670,538,416, `thrice` 19,147,397,447 →
  19,147,738,294 — two to three parts in a hundred thousand more, the questions' names
  read —, each the same lines. A tie's name misspelt in a row: the build ends in 36 s, the
  claim's load, with the name and exit 1, no question asked.
- Lemmas of some ties alone, on the lexer that reads a file of any size (2026-12-21, the
  dev box; `compiler` `c07d4df6` merged into `search`, `cost.sh` against that branch's own
  runs). That lexer's kit is another list — its entry rests on the reader and the memory
  module —, so the rows were cut again: the 27 lemmas that stand in both kits (eleven of
  the tokens written out, sixteen of the entry's path and arguments) serve every theorem
  but `lx_loop_tie`. Its build, four views linked: 152,138,120,044 → 121,276,217,685
  (−20.3 %), the loop's question 533 → 389 s, 27 questions filled and THE SAME 889 LINES.
  With no row: the parser's build 61,990,533,629 → 61,990,887,783, `own` 3,136,210,551 →
  3,136,307,892, `up` 8,839,941,965 → 8,840,057,038, `thrice` 16,234,997,840 →
  16,235,338,687, each the same lines. In that build the reader's own check is 239 s of
  755, its loop 181: the second search of the lexer's build, under the libraries' joined
  kit, and made again in every program linked with that view.
- A meaning's test given to the search, and arithmetic without its gate (2026-12-22, the
  dev box, other builds beside each run; `v3/search/test/cost.sh`, a build asked to find,
  function entries in thousand millions). THE TEST AS A GOAL OF THE SEARCH, tried on
  scratch copies of `main` `2e39077a`, where the lexer's build was 121.28: `tw_settle` one
  call of the door, the lemmas of `tie_tests` set before the kit's, arithmetic a way of
  the goal. Thirteen programs whose meanings test — `under`, `nums`, `digits`, `tally`,
  `skip`, `sift`, `flags`, `bars`, `hop`, `fills`, the parser, `tree`, `mend` — all filled,
  the same lines, between +0.00 and +1.44 % (`mend`); the lexer's loop LEFT OPEN after
  2,107 s where it is filled in 389, the meaning's tests of the byte standing in its open
  goals, and the four theorems that rest on it with it. With the gated arithmetic kept outside
  the search as it stood: the lexer's 27 filled, the same 889 lines, 250.94 (+107 %), the
  loop 1,707 s. THE GATE LIFTED, the walk's own choice kept, on `main` `17d8b49e` (the
  elaborator's two passes mended; the lexer's build 107.56 there): the lexer 27 filled,
  the same 889 lines, 107.82 (+0.24 %); the thirteen the same lines, eight of them within
  fifty entries, `nums` and `digits` +0.004 %, `fills` +0.02 %, `tree` +0.03 %, `mend`
  +0.04 %. Three ties of
  `v3/compile/test/shapes_claim.shard` whose meaning tests what no instruction compares —
  `(< c 1000)` and `(< 999 c)` under `(< c 256)`, `(= c 0)` under `(< 0 c)` — are left
  open by the walk as it stood (`tie_shapes.sh` against it: 9 of 118 checks failed) and
  filled, K accepting each. `own`, `up` and `thrice` have no test in their meanings:
  their counts say nothing of a change there, and they were the first three run.
- Written proofs found again by the search (2026-12-22, the dev box, `main` `17d8b49e` with
  the measure; `v3/search/test/refound.sh`, a process a file, four at a time). The compile
  system's libraries and its own files of lemmas, 39 files, 732 written theorems: 46 found
  again, each file in 2 to 51 s — `lib/own.shard` 18 of 47, `num.shard` 8 of 48,
  `lib/tree.shard` 5 of 20, `sys.shard` 3 of 30, `lib/blocks.shard` and `start_rep.shard` 2
  each, eight files 1, twenty-three of the thirty-seven that state a theorem none. `prove`'s
  engine, unaided, on the closure of the search's test files (`prove --measure`, 873 written
  theorems, `main` `2e39077a`): 81 — `std.list` 24 of 39, `models.x86.laws` 13 of 136, the
  compile system's files about one in twenty. On the 506 theorems both were asked: the
  engine 22, the search 40, both 8. The engine on the search's 21 test theorems, their
  `(lemmas …)` its hints (`v3/bin/prove`): none proved, where the search proves 17 and
  leaves the four it is to leave. By the heads of the steps in the written proofs of those
  506 (counted by a script outside the tree; a proxy, a proof written with a rewrite may
  have one without): the 32 the search alone finds are a lemma applied, one step at the
  median, the 14 the engine alone finds five; the 452 neither finds, seven — 253 of them
  apply a lemma and also rewrite, unfold or split a case, 184 use only a lemma applied,
  arithmetic and computation, 12 only what the engine's ladder has. Of the 184, 86 cite a
  theorem of another file and 138 a name of Init's (`And.left` 74, `And.right` 67,
  `And.intro` 30), neither in the list the measure hands the search; 24 cite nothing
  outside it.
- A proof looked for by a checker the search runs, beside the judge (2026-12-22, the dev
  box, `search` on `main` `4b3b7479`; `findproof --both`, `v3/search/test/findproof.sh`,
  `refound.sh --both`; the checker's work in function entries of the search's machine). The
  search's 21 test theorems: the judge proves 17, the checker 16, each THE JUDGE'S PROOF
  TERM (`SAME yes`) and none refused by the toolchain's steps when it is run again; the
  seventeenth (`re_pred_falls_lt`) closes a premise by arithmetic, which the checker has
  not; the four the judge leaves, the checker leaves. Work: a chain of two links 399
  entries, of four 1,473, of six 7,846; the longest three levels reach (`wide.rel8`)
  27,425, where the judge applies 1,097 ways; one fact past it, no proof, 31,643 against
  1,342 ways; the ten lemmas of the compile system 521 to 1,954. The 732 written theorems
  of the compile system's libraries, each asked with its file's earlier theorems: the judge
  46 again, the checker 13, all among the 46 — 3,412,874 entries for the 732, the costliest
  question 314,650, every search that found none ended and none met its budget of two
  million; the run 2 min, as the judge's, nearly all of it the files' loads. The 33 the
  judge finds and the checker does not, by what the judge's proof term holds and by what
  the checker's problem lacks: 18 with a lemma of the list that is not plain — a quantified
  premise over the lemma's own variables, `lib/own.shard`'s —; 7 an equation `rfl` closes
  by running a function; 6 arithmetic's certificate; 2 one application that fits only
  after a function of the goal is unfolded (`lib/sx.shard` `ht_sub_tail`,
  `lib/recs.shard` `rbtop_any`). The judge's own lines are what they were
  (`expected_proofs.txt`, `expected_measured.txt`), and `find`'s records gain the six
  problems of the checker stated by hand and move in nothing else. INSIDE A BUILD, by a
  probe outside the tree (the judge's file patched for one build and restored: at every
  search a build asks the judge for, the first goal translated and searched by the checker
  under 200,000 entries, the moments written by a hook; the checker's proofs not run
  again there): `up`, 11 questions, 412 searches — the judge closes 294 and applies 3,277
  ways in 2.9 s; the checker closes 60 of the 294, 490,920 entries. The lexer asked to
  find, 27 questions filled, 5,648 searches, a list of 110 lemmas at the median — the judge
  closes 3,140, 242,568 ways applied in 516 s, 1.1 ms a way by a line through the
  searches, two searches of 50 s apart; the checker closes 650 of the 3,140 and none
  besides, 20,245,931 entries over all 5,648, 75,606 branches that answered no, some 270
  entries each; a search that found nothing is 11.3 ms and 0.41 µs a function entry (`up`:
  4.5 ms and 0.76 µs), one that found a proof some 230 ms whatever its work — the search
  library's replay under `ev`, which links the program again, and the records rendered —;
  the translation of the goal and its list, made again at every search, 11.8 ms at the
  median and 87 s in all.
- The checker with quantified premises (2026-12-22, the dev box, `search` on `main`
  `61318c54`; `findproof.sh`, `refound.sh --both`, whose line now says `same=`). The 24 test
  theorems, three with a quantified premise among them: the judge proves 19, the checker
  18, each the judge's proof term for term, none refused; the one it leaves is the one
  that wants arithmetic. The cells settled and the branches that answered no are, theorem
  for theorem, what they were before a term had binders; the function entries are a fifth
  to a half more on the chains (a chain of two links 399 → 545, the longest three levels
  reach 27,425 → 28,885) and up to twice on the lemmas of the compile system (a function
  applied to one argument, a statement opened where it is applied, the facts made by
  subject code before the proof is read). The 732 written theorems: the checker 32 again —
  30 of the judge's 46, each `same=yes`, and two the judge ends its count of 400 steps on
  (`lib/own.shard` `own_pick6`, `own_pick7`: 356,687 and 608,269 entries), which the
  toolchain's steps take —, none refused; 17,302,867 entries for the 732, of which six
  questions of `lib/own.shard` end at the budget of two million each, where the judge ends
  at its count; the run 3 min. The 16 the judge finds and the checker does not: 7 an
  equation `rfl` closes by the kernel's evaluation, 6 arithmetic, 3 a fact that fits only
  after a function is unfolded — a lemma (`lib/sx.shard` `ht_sub_tail`) and two hypotheses
  (`lib/recs.shard` `rbtop_any`, `lib/blocks.shard` `schain_nil_test`; the last was
  counted with the quantified premises in the entry above, by a lemma its list lacked).
- The checker with functions run by their equations (2026-12-22, the same tree). The 29
  test theorems, five that want a function unfolded among them: the judge proves 23, the
  checker 20, each the judge's term, none refused; the three it leaves are the one that
  wants arithmetic and the two that unfold a `def`. The 732 written theorems: the checker
  34 again — 32 of the judge's 46, each `same=yes` (two more: `lib/sx.shard`
  `ht_sub_tail`, a lemma that fits once `ht` is run on a constructor, and
  `lib/blocks.shard` `schain_nil_test`, a hypothesis about a description not yet applied,
  which is the lemma's premise once both are given their arguments and run), and the two
  the judge does not find —, none refused; 23,308,420 entries for the 732 where it was
  17,302,867, the six questions that end at their budget among them; the run 2 min 35 s.
  Work on the test theorems: a tenth more where no function has an equation (a chain of
  two links 545 → 585, the longest three levels reach 28,885 → 32,162), and up to three
  and a half times on the lemmas of the compile system, where a fact that does not fit
  is now run before it is refused (`re_put_skip` 1,869 → 6,473). The 14 the judge finds
  and the checker does not: 6 arithmetic; 2 a `def` unfolded (`lib/recs.shard`
  `rbtop_any`, `lnk.shard` `lk_wx_here`); 6 K's own evaluation of the base library —
  `lib/heap.shard` `len_step` (a product over a list's length), `tie_at.shard`
  `pair_world` and `sys_f.shard` `opened_pair` (a pair taken apart, and put together from
  its parts), `sys.shard` `sys_ext_exit`, `sys_ext0_exit`, `sys_ext1_exit` (a machine
  word's number, under a test of a list's length).
- The checker with arithmetic (2026-12-22, the same tree). The 34 test theorems, five that
  want arithmetic among them: the judge proves 27, the checker 25, each the judge's term —
  a comparison over a difference truncated at 0 and a lemma whose premise arithmetic
  closes among them —, none refused; the two it leaves unfold a `def`. The 732 written
  theorems: the checker 40 again — 38 of the judge's 46, each `same=yes`, the six that
  want arithmetic now among them, and the two the judge does not find —, none refused, and
  OF THE 684 NEITHER FOUND BEFORE, NONE IS FOUND NOW: the checker's arithmetic closes
  nothing the step does not. 23,515,442 entries for the 732 (23,308,420 before); the run
  2 min 36 s. In the machine alone, a problem stated by hand: a comparison from a
  stricter one 1,050 entries, one that does not follow 917, one over a truncated
  difference 2,346. The 8 the judge finds and the checker does not are the 2 that unfold a
  `def` and the 6 of K's own evaluation, as above.
- The elaborator's two passes over the open metavariables (2026-12-22, the dev box; function
  entries by `SHARD_STATS=1`, instructions by `perf stat -e instructions:u`, the loader's
  binary before and after, one run each). The case is the compile session's: the parser's
  claim (since made its module's implementation, `v3/compile/examples/flat/parser/parser.shard`)
  with its first eight proofs written
  out as `(by (exact TEXT))`, TEXT what `term_source` gave for the term a walk had filled,
  1.42 MB of proof text, one proof 701,621 bytes of it; loaded by the stock command under
  the file's own name. With the text: 7,602,163,816 function entries → 4,851,388,997,
  390.3 thousand million instructions → 202.0, the same 3,690 lines. The same file with no
  proof written: 3,645,703,106 → 3,593,469,798, 160.0 → 156.3, the same lines. So the
  text's own reading is 230 thousand million instructions → 46, a fifth, and about 32 a
  megabyte where it went with the square of a proof's size; K accepts the largest of the
  eight terms in 0.2 s. By the compile session's profile before (15 s of that replay):
  `im_find` 64 %, `el_solve_ids` and `el_solve_one` 11, `drop_fvars_go` 6. `own`'s build
  program: 3,136,307,892 → 3,103,772,601 function entries, the same 293 lines. Not
  measured: a long script of steps, where a state holds few unknowns at once; the writing
  of a proof's text (`term_source` reads its text back, and pays the same passes).
