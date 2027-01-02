# The language

What a shard source file may say, and what the system does with it. This is reference: look a form
up here. To learn how to write a program and prove something about it, start with `AUTHORING.md`.

The text was written from the code, the tests and the pins (small pinned examples under
`v3/pins/`).

The order follows a file through the system: the source text and how files become modules;
declarations, terms, and how a function becomes a definition and a program; running a program;
proofs; what makes a result accepted; and, last, every record the loader prints.

Refusal texts are quoted as the system prints them.

## Source text

A source file is a sequence of s-expressions in a file named `*.shard`. One reader serves every
file (`v3/ast/sexpr.shard`). It works on bytes, knows no keyword and gives no name a meaning.

### Tokens

| Token | Example | Rule |
|---|---|---|
| whitespace | | space, tab, carriage return, line feed; separates tokens |
| comment | `; text` | from `;` to the end of the line |
| list | `(f x)` | `(` … `)`; the only brackets — `[` and `]` are symbol characters |
| numeral | `42`, `-7` | decimal digits, with an optional leading `-` |
| string | `"hi\n"` | the bytes between double quotes, escapes decoded |
| symbol | `List.length`, `f'`, `<=`, `α` | any other run of bytes up to a delimiter |
| universe list | `Prod.{u v}` | a symbol ending in `.`, followed at once by `{` … `}` |

A delimiter ends a numeral or a symbol: whitespace, `(`, `)`, `"`, `;`, `{`, `}`. A `'` inside a
symbol is an ordinary character (`f'`); at the start of a token it is refused (`no_quote`).

**Numerals.** A token that starts with a digit, or with `-` and a digit, is a numeral and must be
digits throughout (`7x` is refused). `-` alone and `-x` are symbols. There is no fraction, exponent
or radix prefix. The reader keeps the sign; a term then gives the numeral the type its position
expects, `Nat` or `Int`, and a negative numeral where a `Nat` is expected is refused
`negative_numeral`. Examples: `(def five () Nat 5)` (`v3/pins/reader/world.shard`),
`(def minus_three () Int -3)` (`v3/pins/loader/elab_numeral/main.shard`).

**Strings.** The escapes are `\n`, `\t`, `\r`, `\\`, `\"`, `\xHH` (one byte, two hex digits) and
`\u{H…}` (a code point of one to six hex digits, stored as UTF-8). Every other byte is taken as
written, a line break included. The reader yields the byte sequence; what it means depends on
where the literal stands:

| Where | What the literal is | Refused when |
|---|---|---|
| a term or a function body: `(fn g () std.string.String "abc")` (`v3/pins/loader/ev_string/main.shard`) | a value of the library's text, `std.string.String` ("A string literal is the library's text") | the bytes are not valid UTF-8 (`bad_string`) |
| `(import "…")` | a path (see "Files, modules and names") | |

**Characters.** A character is written `(char "x")`: the form headed `char` with one string
literal that holds one character, `(char "é")`, `(char "\n")`, `(char "\u{20AC}")`. It is a
form of terms, not a token: the reader yields a list, and the term is the library's `Char`
of that character ("A character literal is the library's character"). A BYTE is written as
its number — the reader's own source tests `(= c 40)` for `(`.

**Symbols.** There is no quote form and no built-in type of symbols. The toolchain's `Symbol` is
an ordinary type, a text (`v3/kernel/sym.shard`): `(sym "x")` is the symbol of a
literal, `sym_str` a symbol's text, `sym_eq` compares two, `sym_append` is two
joined and `sym_nat` a number's digits — ordinary functions over
`(type Symbol (MkSym String))`, the text the library's (`v3/std/string`). A symbol of bytes that
come from outside is made only through the text module's decision of well-formed UTF-8
(`String.fromUTF8?`), which answers none where they are none — a source file's by
`sym_of_bytes?`, where the reader refuses such a symbol (`bad_symbol`); a name of Lean's export
by the JSON reader, to which a line whose string is no UTF-8 is no JSON. Nothing else makes a symbol of bytes: the toolchain's own printers give
texts, and a symbol of one is `(sym t)`. `(quote x)` is refused `no_quote`
with the spelling to write (pin `quote_refused`), and so is the mark `'x` by the reader
(`sexpr_test.shard`).

### Names

A symbol is read as a name by splitting it at each `.`: `List.length` has two components. Every
component is non-empty; a component of digits only is a number.

- `@NAME` in a term cites NAME with every argument written, the implicit ones included:
  `(@Decidable.decide p d)` (`v3/pins/loader/instance_table/main.shard`).
- A universe list after a *declared* name names its universe parameters:
  `(inductive Eq.{u} …)` (`v3/pins/reader/world.shard`). After a *cited* name it gives the universe
  arguments as level terms: `(PProd.{1 1} Nat Nat)` (`v3/pins/loader/discharge_measure/main.shard`).
  A wrong count is `universe_arity`; a bound variable or a program term takes none
  (`bad_universe_suffix`). Where no list is written the levels are inferred.

### What the reader refuses

A file that does not read produces one record, `READ-ERROR FILE REASON: at byte N` — N is the
offset where reading stopped — and none of its forms is loaded.

| Reason | Cause |
|---|---|
| `unterminated_list` | the file ends inside `( …` |
| `unexpected_close` | a `)` with no list open |
| `unterminated_string` | the file ends inside `"…` |
| `bad_escape` | an escape not listed above, or a malformed `\x` or `\u{…}` |
| `bad_numeral` | a token that starts as a numeral and is not digits throughout |
| `bad_symbol` | a symbol whose bytes are not UTF-8 |
| `stray_brace` | `{` or `}` at the start of a token |
| `bad_universe_suffix` | a symbol ending in `.` with no `{` after it, or `{` after a symbol not ending in `.` |
| `unterminated_universe_list` | the file ends inside `.{ …` |
| `no_quote` | `'` at the start of a token: there is no quote form |
| `reader_fuel` | more than 100,000,000 reading steps |

### Top-level forms

Every top-level s-expression is a list headed by a keyword ("Declarations" lists them); anything
else is
`unknown_form`: `(frob two)` (`v3/pins/reader/refuse_unknown_form.shard`). Two families are refused
with a pointer: `instance class requires app namespace section variable` are `reserved_form`, and
a Lean keyword with no form here (`partial`, `notation`, `open`, `lemma`, `mutual`, …) is
`lean_form`, its message naming what to write (`v3/pins/loader/lean_form/main.shard`). The layout
of a file — line width, indentation, where a form breaks — is the layout law, `docs/CANON.md`.

## Files, modules and names

### A file is a module

The loader is given a package root — a directory — and files under it. A file's **module path** is
its path from the root with `/` read as `.` and `.shard` dropped: under the root `v3`,
`v3/std/init_list.shard` is the module `std.init_list`. A module is loaded once per load.

- A file stem holds no dot (`bad_module_name`); so `FILE.auto.shard`, the proof sidecar beside
  `FILE.shard`, is not a module. No module at the root is named `Init`. A path that does not end
  in `.shard` names a directory module ("Views").
- Two files that yield one module path — `lib.shard` and the directory `lib/` — collide: the second
  is `module_collision` (`v3/pins/loader/collision`).

### Identity

A declaration's **identity** is its file's module path followed by the name it declares. The
declared name may itself be dotted: `(fn Nat.renderOnto …)` in `v3/std/derive.shard` is
`std.derive.Nat.renderOnto`. Declarations imported from Lean's `Init` keep Lean's names with no prefix:
`List.length`. The checker's environment holds one declaration per identity.

### `import`

| Form | Loads | Example |
|---|---|---|
| `(import "FILE.shard")` | a file; the path is relative to the importing file's directory | `(import "a.shard")` (`v3/pins/loader/basic/main.shard`) |
| `(import "DIR")` | a directory module: its view and nothing else | `(import "lib")` (`v3/pins/loader/directory/main.shard`) |

An import makes identities **visible**; it opens no name — after `(import "a.shard")` a bare `Nat`
is still `unknown_constant` (`v3/pins/loader/no_open`). A file sees its own module, every module it
imports, and everything those see (`v3/pins/loader/visible`). A declaration that is in the
environment but outside this closure cannot be cited.

Each of these ends the importing file with a `LOAD-ERROR`: an absolute path (`absolute_import`), a
path climbing above the root (`import_outside_root`), no such file (`missing_file`), a cycle
(`import_cycle`), nesting deeper than 1,000 (`import_depth`), an imported file whose own loading
failed (`import_failed`; it is not read a second time), an import that names no file
(`bad_import`) — a form of another shape, or a path whose bytes are no UTF-8 (`"\xff.shard"`:
a path is a text, and the string's bytes are made one where the form is read).

**The library's root.** The library is the directory `std` under a root, and a file imports
it by a path from its own directory (`(import "../std/init_list.shard")`). A load whose root
holds no `std` — a small program's, a test's — is given the library's root (`--std-root
DIR2`; the view's `session_std_root`; the Rust reader has the same option): every path of the
load that begins `std/` is then read under DIR2 and not under the root, the library's own
imports among them. Nothing else changes: a file writes the path from its own root
(`(import "std/host.shard")` in a file at the root), the modules are `std.host` and
`std.string` as in every load, and a record names a file by that path. On a command line a file
of the library may be named by the path it has on the host (`v3/std/string`) as well as from
the root, the root tried first. DIR2 is a directory under the working directory, spelled
from it as the root is, and each reader compares a path by its parts from there — a leading
`./` and a `..` that leads back are no difference —: an empty DIR2, an absolute one, or one
that climbs above the working directory is refused before a file is read (`bad_std_root`,
exit 2; the Rust reader refuses the same three). With the option, `std/` under the load's own
root is not read; without it, the
library is read under the root, and a root that holds none ends at its first import of the
library — `missing_file`, which names where the file was looked for, or `missing_interface`
for the text module a literal brings (`v3/pins/readings/far_text`; `std_test.sh`,
`plain_test.sh`).

**`Init`.** Lean's library `Init` is a reference: the standard library (`v3/std`) owns the
definitions the toolchain and a program run, proven equal to Lean's in files no program loads
(`v3/std/tie/`), and is to own all of them in time — text and bytes are the library's today,
its list is built and the text's and the byte array's views are stated over it
(`v3/std/list`), the rest is
still Init's (`LAW.md` §1 and §6, 58). TODAY every load still
reads `Init`: the loader is given one pinned export of it and an index of that export
(`--init`, `--init-index`), every file sees it, and it is no file: it needs no import,
and `(import Init)` is refused. WHAT A FILE'S LINES DECIDE IS WHICH OF ITS NAMES ARE OPEN
(`LAW.md` §6, 66). A name of Lean's library is cited IN FULL, `Init.Nat.add_comm`, from any
file; or BARE under a `use` of `Init` — `(use Init Nat List)` for the names whose first
component is `Nat` or `List`, `(use Init)` for all of them. A bare name no line opens is
`unknown_constant: Nat: a name of Lean's library, which no line of this file opens — write
Init.Nat, or open it: (use Init Nat)` (`unknown_type`, `unknown_head` for a program). The
language's own forms turn on no line: a numeral, `(= a b)`, `(+ a b)`, `(if …)`,
`(match …)`, `(list …)` name Lean's constants by their identity, and so does every name a
tool writes into source — a derived function, a measure's pair —, which is cited in full.
That is the dependence on `Init` that remains beside the areas not yet ported, and why every
load reads the export: this core is the last to move, and how is not designed. A string
literal turns on no line either, and is the library's text, its bytes written out as the
library's list ("A string literal is the library's text").
A line is EXACT: it names the first components the file cites bare and no others, and the
names of the blocks the file's sidecar holds count as the file's own, as for any `use`. An
implementation is read after its view's leading directives, so what those open is open in
it; its own line names what its own text cites all the same.
A file with NO `use` of `Init` has no name of Lean's library open: it cites each in full or
cites none. An item of a line that nothing needs is reported, `UNUSED M use=Init(ITEM)`
(below, `use`). The same holds of a state a program starts over a session with no file
(`proof_start`, `META.md` §4): it opens of Lean's library what its caller names, and what
is written from one that opens none reads in any file. Nothing is loaded
wholesale: before a file's
first declaration the loader collects the names its forms and its stored proofs mention, takes
each as the names of Lean's library it can be there — under a prefix the file opens, an open
of `Init` among them, or written in full under `Init.` —, adds a fixed set of names the
toolchain itself builds on (the elaborator's, the proof steps', the arithmetic's, the
definer's), and has the checker admit those the export declares and what they depend on. A
name that only SPELLS a declaration of Lean's library, in a file no line of which opens it,
fetches nothing: the library's `String.append`, cited under `(use std.string)`, brings no
`String.append` of Lean's into the load. The loader notes the spelling all the same, so
that such a name cited bare is refused as Lean's with what to write, whatever else the load
holds (`parity_test.sh` holds the toolchain's sources to it: the table of what they cite of
Lean's library names nothing of Lean's text).

*Init's proofs.* Where the replay's record stands beside the export — `init.ndjson.replayed`,
written by `v3/t0_full.sh` when K had accepted every declaration of that export — a load does
not check the proof of a theorem of Init again: the checker is handed the theorem's statement,
and a record states the theorem's own axioms in its place. What the load prints is what the
load that checks every proof prints, record for record, and one line before the counts says
what was taken so: `INIT: N theorems by statement, their proofs checked by the replay
(RECORD)`. With no record, or under `--init-whole`, every proof a file names is checked in
the load, and no such line is printed. A file's own theorems are checked either way, but for
a load given `--proved` ("A file's proofs taken as checked"). On a
machine that has run the replay once a small file loads in 1 s where it took 2, and a file
that names one of Init's functions over text in 1 s where it took 13 (`KERNEL.md`, "How Init
gets in"; what is believed for it: `LAW.md` §4).

- What a file is given does not depend on what else the load fetched. A name the toolchain builds
  from a type it meets, which is neither in the file's text nor in the fixed set, is fetched when
  a reading of a declaration is refused for lack of it, and the declaration is read again
  (`init_fetch_second`).
- `(import Init)` is no form today: `LOAD-ERROR FILE bad_import: (import Init): Lean's library
  is no file and needs no import — cite a name of it in full, Init.NAME, or open the names the
  file cites: (use Init NAME…)` (`init_import_line`).
- Where a name of Lean's library is open, a name of the file can meet it, and the two are
  refused, never chosen between (`LAW.md` §6, 11). A type `Bool` the file declares beside an
  open `Bool` of Init's is `ambiguous_type` where it is cited bare (`same_spelled`), and a
  function `lex` beside `(use Init.List)` is `ambiguous_name: lex: M.lex and List.lex`.
  Rename the declaration, cite one of the two in full, or open only the names needed
  (`(use Init Nat List)`, `(use Init.List length)`).
- No export given is `init_unavailable`, and no file loads; an export whose first line is not the pinned Lean version
  and exporter is `export_pin_mismatch`; a missing index, or one built over another export, is
  `init_index_stale`.

### A file's proofs taken as checked

A library that is plain files is read by every load that imports it, and four fifths of such a
load is the checking of proofs it has checked before. A load given `--proved DIR` (the view's
`session_proved`) keeps, of each plain file it checks, a record of that check under DIR, and a
later load that finds the same bytes takes the file's theorems by their statements. It serves
plain files alone: no record is written of a view, of an implementation, nor of a file that
sees a view ("Limits", below). The source file
is the one artifact: a record holds no copy of it and no term, and a load without the flag
checks every proof, as it always did.

**What is recorded.** At the end of a file's module, where the load read it whole and K
accepted a theorem of it, the load writes `DIR/MODULE.checked` (`std.tie.init_string.checked`). It is
lines:

```
shard-proved 1
module std.tie.init_string
export 57977 347714179
budget 1024
file 17337 794f1008…eb40a100 std/tie/init_string.shard
absent std/tie/init_string.auto.shard
file 15860 f7db8036…fb3a251f std/init_list.shard
absent std/init_list.auto.shard
…
thm 1325087316164336863 3 1325087316164336863.1424402665265387736.2003175403636282166.58324888111 std.tie.init_string.toDigitsCore_all
uses std.tie.init_string.Tie.digitsCore std.tie.init_string.Tie.digitsCore.eq_1
…
end 36
```

- `file SIZE DIGEST PATH`, `absent PATH`: every file the reading read — the module's own, its
  sidecar, and the file and the sidecar of every module the file sees —, each by its path from
  the root, its count of bytes and the SHA-256 of them (sixty-four digits, cut short above),
  or as absent where the load looked for it and found none. The base (`shard.int`) is the loader's own text and no file of the
  tree: it is named by its path and the digest of that text.
- `export`, `budget`: the export's record count and size, and the instance budget.
- `thm HASH MASK KEY NAME`: a `theorem` form of the file whose reading gave one theorem, which K
  accepted on Lean's three axioms alone and on no parameter — K's hash of it, which of the
  three it rests on (1 `propext`, 2 `Quot.sound`, 4 `Classical.choice`, added), and the key of
  its statement as its `ACCEPT` record shows it (`req=`).
- `uses NAME…`, after a `thm`: the load's own declarations that theorem's statement and proof
  cite. The key of a statement walks through every declaration the statement reaches, proofs
  among them, so a load that passes this proof over needs what it cited to give every later
  statement the key the checking load gave it.
- `end LINES`: the count of the lines above. A record cut short does not read.

A theorem that rests on an axiom the file trusts or on a view's parameter, one left pending,
and a theorem form whose reading declared more than the theorem are not named: every load
checks them. Everything of a file that is not a `theorem` form — types, definitions and their
equations, a `fulfills`, a `realize` — is read as ever by every load.

**When it is used.** Before a file's first declaration, when its imports and its sidecar have
been read, the load reads the file's record. The record stands where it reads, names this
module, this export and this budget, names the file itself, and every file it names is, at that
path, what this load read: the same count of bytes and the same digest, an absent one absent.
A digest stands for the bytes here (what is believed for that: `LAW.md` §4). Then each
`theorem` form the record names is read as the axiom of its name and statement; where the key
of that statement is the record's, K is handed the axiom — a declaration K admits by its own
rule; nothing of K is asked to believe a proof —, the `ACCEPT` record is made with the record's
hash, and the theorem gives its place in every closure that rests on it to the axioms the
record states. A theorem whose statement this load keys otherwise is read whole. So the
records of such a load are those of the load that checks every proof, line for line, and one
line before the counts says what was taken so:

```
FILES: 62 theorems of 4 files by statement, their proofs checked when the files' records were written
```

A proof that is passed over asks for nothing of Init, so the `INIT:` line of such a load
counts fewer theorems than the checking load's.

**When it is not.** A file whose record does not stand is read whole, and its record is
written again at its end. That follows a change of one byte in the file, in its sidecar, or
in any file it sees; a sidecar created or removed; another export or budget; a record cut
short or altered so that it does not read. A file in which the load failed leaves no record,
and the record that stood there names other bytes: the next load reads the file whole again.

| the load | what it reads by records |
|---|---|
| the first, DIR empty | nothing; it writes a record for each file with a theorem to name |
| the next, nothing changed | every recorded file |
| after a byte added to a file | the files that do not see it; the file and every file that sees it are read whole and recorded again |
| after a proof is broken in a recorded file | as above; the broken theorem is refused, the load fails, and no record of that file is written |

**Limits.** No record is written of a view, of an implementation, of a file inside a sealed
directory (a kept check holds those: "A kept check"), nor of a file that sees a view — a
program's claim over the platform's views is such a file. A record is written inside whatever
load read the file whole, with the files before it as that load held them, and not from a
fresh start as a kept check is. DIR must exist; a record that cannot be written is not
reported. Records are a plain checking load's: the command refuses `--proved` beside `--kept`,
`--state`, `--both`, `--unchecked` and `--facts`, and a session that keeps checks, reads
programs alone or both ways, checks the state, or is a prover's takes none and writes none.
The link of a load that took a theorem so is `LOAD-ERROR DIR link_proved`, and no `LINK` record
is made: a `LINK` record is K's check, in that load, of everything under a view's parameter
("The link"). A record names no loader: it is to be read by the loader that wrote it, and the
caller sees to that. The count at a record's end is against accident, not against whoever can
write DIR: a record written by hand makes a load pass over every proof it names.

What it saves (`DECISIONS.md`, Measured): the library loads in three fifths of
the work, the x86 trial's proofs and the compile pass's theorem in three tenths.

### `use`

`(use PREFIX)` opens a prefix for the forms after it: an identity `PREFIX.X` may be cited as `X`.
`(use PREFIX A B)` opens it only for citations whose first component is `A` or `B`
(`v3/pins/loader/selective`). Modules and namespaces are both prefixes, so one form serves both:
`(use a)` opens the module `a`; `(use Init.Nat)` opens Lean's namespace `Nat` — the leading `Init`
is dropped, Init's names having no prefix (`v3/pins/loader/init/main.shard`). LEAN'S LIBRARY
ITSELF IS OPENED BY THE SAME FORM: `(use Init Nat List)` opens the names of it whose first
component is `Nat` or `List` — `Nat`, `Nat.succ`, `Nat.add_comm`, `List.length` —, and
`(use Init)` every name ("`Init`", below). A constructor is a
name under its type, so opening a module does not open the constructors of its types: after
`(use a)` the constructor `a.Tok.TPlus` is written `Tok.TPlus`, or bare after `(use a.Tok)`; a
bare `TPlus` is `unbound_name` in a `fn` and `unknown_constant` in a `def`. In the same way
`(use Init.Bool)` opens `true` and `false`, which are otherwise `Bool.true` and `Bool.false`; a
bare `true` without it is `unknown_constant: true: Init's constructor is Bool.true — write
Init.Bool.true, or open the namespace with (use Init.Bool)` (pin `bool_bare`).
Besides, every `type` a file declares opens its constructors for that whole file. A `(use PREFIX)`
that no name in the file could need is reported as `UNUSED MODULE use=PREFIX,…` (an Init namespace
is listed without `Init.`); it is not an error. So is an ITEM of a `use` of `Init` under which
no token of the file is a declaration of Lean's library, as `use=Init(ITEM)`: a line is to be
exact, and an item that names nothing at all is reported so and not refused. A load that
reads programs alone, or that took a proof by a record (`--proved`), judges no item: it
fetches nothing that only a proof it passed over cites. The names of the blocks the file's sidecar holds
count as the file's own (pins `use_unused`, `use_sidecar`). The names of a proof a build gives to
one of the file's `auto`s do not: a claim's report can name a line that only the proofs kept
beside it need (`LAW.md` §6, 62; `OPEN.md` §1), so no line of a claim is deleted on the report
alone. A kept proof is written in its claim's scope as that stood when the module was
filled: it cites bare what the claim's lines open, and a name of Lean's library in full
where they open none. A line that loses a name a kept proof cites fails that proof's replay
(`kept_refused`), and the module is filled again.

`import`, `use` and `trusts` are the **directives**; `(trusts NAME…)` widens its own file's
assumption policy ("Acceptance: axioms and policy"). By convention the directives lead the file;
nothing checks their place or their order. A directive that stands
after a declaration is accepted and acts on the forms after it; the names those forms cite of
Init were fetched with the rest, before the first declaration (`v3/pins/loader/init_use_late`,
`init_late_file_import`). The names an implementation cites of Init are fetched for it
(`impl_init_demand`).

### How a name resolves

A name bound in the term — a binder, a pattern variable — wins. Otherwise a cited name N is tried
as each of these candidates:

1. `MODULE.N`, for the file's own module;
2. `P.N`, for each opened prefix P — a `use` of `Init` among them, under which a name of
   Lean's library is N itself;
3. N without its leading `Init.`, when it has one: a name of Lean's library cited in full;
4. N itself where it is a full identity of the load's own. A name of Lean's library is
   reached by 2 or 3 and not by 4: nothing of it is open that no line opens ("`Init`").

A candidate is a hit when the environment holds it and the file sees it. One hit is the answer; none
is `unknown_constant`; two different hits are `ambiguous_name`, naming both
(`v3/pins/loader/ambiguous`) — never a silent choice. Two positions decide between two hits,
and each only where the two are a type and a thing of its own: a type and its own
constructor of the same name (`(type World (World Nat))`) are the type where a type is
expected and the constructor anywhere else; and in a function's signature and a `type`'s
fields, the hit that is an inductive — two inductives there are `ambiguous_type`, and so are an
inductive and a view's `sig type` (a type that is no inductive): the library's `String` beside
Lean's, in a file that opens both, is refused so and cited in full
(`v3/pins/loader/string_both`). NO EXPECTED TYPE PICKS ONE OF TWO NAMES: `(succ n)` at a
`Nat`, under an open of Lean's `Nat.succ` and beside a function `succ` of the file's own, is
`ambiguous_name` (`v3/pins/loader/two_names_expected`), and a constructor two types in
scope share is written with its type in a term, `(CbRead.CbNone)`. A full identity always
resolves: `a.Nat`, `main.Bool`, and `Init.Bool` for Init's `Bool` beside a native one
(`v3/pins/loader/same_spelled`). Citing a theorem whose proof is `sorry` is `pending_obligation`.
Programs resolve function and constructor names by the same candidates; their refusals are
`unknown_head` and `ambiguous_head`.

WHAT A VISIBLE FILE DECLARED IS IN SCOPE WHETHER OR NOT THE CHECKER HOLDS IT. A file's heads
— its fns, externs and types with their constructors, a view's sig fns and sig types, and
the type an `inductive`, a `structure` or a `record` declares — are known before any of its
bodies is read, and a function that is a program alone has no constant at all. A candidate
that is such a head, declared by a file the citing file sees, counts BESIDE a hit: two
names answer the citation wherever in the file it stands, above the declaration as below
it — `(add n 1)` under an open of Lean's `Nat.add`, above a function `add` of the file's
own, is `ambiguous_name` (`v3/pins/loader/ahead_ambiguous`), and `ambiguous_type` in a
signature. `(succ n)` at a `Nat`, under an open of Lean's `Nat.succ` and above a function
`succ` of the file's own, is refused the same (`v3/pins/loader/ahead_pick`). In a
signature and a `type`'s fields only a head that is itself a type counts, so a type
is cited there beside its own constructor of the same name while its form is still read.
Alone such a head answers nothing: the citation is `unknown_constant`, and the form waits
for the declaration, takes the callee as a local, or is read as a program ("When a
function is only a program, or refused").

A PATTERN'S CONSTRUCTOR IS THE SCOPE'S: the constructor of the matched type that the
citation's candidates name — two types of a file that each have a `None` are told apart by
the value matched, which a term's head is not by the type expected —; where the scope names
constructors of that name and none is the
matched type's, the pattern is `pattern_type`; and where the scope names none, it is the
matched type's own constructor of that name, which no line need open (`Add` at an `Exp` is
`Exp.Add`). So in a file that opens `nil` and `cons` of Lean's list, a match on a list of
the library's writes `std.list.List.nil` and `std.list.List.cons`, or the file opens those
in Lean's place (`v3/pins/loader/pattern_scope`).

### The naming law

No declaration takes the identity of a declaration of Lean's `Init`. The library's own
function carries Lean's word for the same idea under the library's module
(`std.string.String.append`), and a file opens the one or the other: a name two visible things
answer is refused. A `realize` that attaches a program to one of Init's functions is the older
route: the files beside the ties use it (`v3/std/tie/`), and the list file
(`v3/std/init_list.shard`), by whose programs Init's lists run — those of the tree's
programs that are on them. The library's own list is a module
behind a view (`v3/std/list`): its functions are declarations of that module under Lean's
words (`std.list.List.append`), the text's and the byte array's views are stated over
it, and the toolchain's own lists are it. A file opens the library's `List` or Lean's, and
not both; one on Lean's that calls a
function of those two views that takes or answers a list writes the crossing at the call,
`(List.toInit (ByteArray.toList b))`, `(ByteArray.ofList (List.ofInit l))`, and opens
`std.list_init` for the two names (`v3/std/list_init.shard`); one on the library's writes
it where it meets a list of the host's, and names Lean's list there in full (`Init.List`).

| Rule | What is refused |
|---|---|
| A file's declarations live under its module path; no form declares a bare name | — |
| A declaration may not take a name Init declares | the module `Classical` declaring `choice`: `REFUSE Classical.choice name_taken` (`v3/pins/loader/init_name_taken_l`) |
| A `fn` or `extern` may not take the name of a declared constant, nor a declaration the name of a function that has no definition — the declarations a form generates among them: a structure's projections and its constructor, a type's constructors | `name_taken` (`v3/pins/loader/def_takes_fn`, `projection_name_taken`); a constructor over a function of its name, `duplicate_name` where the file's heads are registered (`ctor_name_taken`) |
| Two files may not construct one identity (`a.shard` declaring `b.c`, `a/b.shard` declaring `c`) | the second: `duplicate_name` for a program, `already_declared` for the checker (`v3/pins/loader/qualified_collision`, `qualified_collision_l`). Where one of the two is read by a file and the other only by the check of an implementation, no line of the load reads both: the load is refused where their programs would be joined, `LOAD-ERROR FILE duplicate_name: …` (`v3/pins/reach/ident`; "A file the implementation imports", below) |
| Lean's keywords and operator spellings that have no form here | `lean_form`, `lean_symbol`, each with the spelling to write |

### Toolchain files and ordinary files

The system's own sources (`v3/kernel/`, `v3/ast/` and `v3/meta/`; module paths beginning `kernel`,
`ast` and `meta`) are ordinary files: they
work on Init's `List`, `Option`, `Bool` and `Prod`, with Lean's constructor
names opened by name (`(use Init.List cons nil)`). No rule reads them differently from any other
file; two things about how they are written set them apart.

- **All but 118 of their functions are definitions.** The checker reads every one: of the
  loader's closure — its command, K, the directory behind the view and the library's text
  module —, 10,717
  functions — 4,792 of them the rows of a generated table —, it holds 10,599 as definitions. The
  other 118, the search's library and five calls of the view over it, are programs with the
  reason: a function that calls
  itself with no measure (`realize_recursion`: six), a member of a group whose functions call
  each other with none (`group_measure`: 32), and the 80
  above them, each for a callee that is a program (`callee_runnable`). A type error in any of them is refused. None matches a numeral
  under a constructor (below, "Terms"): such a row has no form in the logic, so the sources
  bind the field and compare it.
- **A function that recurses on an integer states a `Nat` measure and proves its descent
  beside it.** `(measure (Int.natAbs k))`, then a `(fulfills F.dec_N …)` for each obligation
  (below, "By measure"), which introduces what stands before the comparison — one name for
  each `forall` and each `->` of the statement, none for a `let` — and cites a fact of
  `kernel/descent.shard`. The forms the sources use, 189 functions in 35 files:

  | the recursion | the measure | the proof after the introductions |
  |---|---|---|
  | a `Nat` counter stepping down past a test that it is at least 1 (`(<= k 0)`, `(< k 1)`); one going up to a bound, `(< i n)` | `k`; `(- n i)` | `(arith)`: it knows what a `Nat` difference brings where the rows settle its order |
  | a `Nat` counter stepping down past `(= k 0)` (`kernel/level.shard` `mk_succ_n`): the test's hypothesis is a `≠`, no row of `arith`'s | `k` | `(exact (Nat.sub_one_lt h))`, Init's lemma at the test's hypothesis |
  | an `Int` counter stepping down past a test that it is at least 1 (`(< k 1)`, `(<= k 0)`) | `(Int.natAbs k)` | `(apply natAbs_pred (arith))` |
  | the same past `(< k 0)`, which lets the counter reach 0 | `(Int.natAbs (+ k 1))` | `(apply natAbs_lt (arith) (arith))` |
  | a counter going up to a bound, `(< i n)`; a halving, `(/ e 2)` | `(Int.natAbs (- n i))`; `(Int.natAbs e)` | `(apply natAbs_lt (arith) (arith))` |
  | a remainder, `(mod a b)` past `(<= b 0)` | `(Int.natAbs b)` | `natAbs_lt` over Init's `Int.emod_nonneg` and `Int.emod_lt_of_pos` |
  | a walk down one or two lists by their rows | `(+ (List.length a) (List.length b))` — Init's length, a `Nat` | `(rw hA) (rw List.length_cons) (arith)`, `hA` the row's equation; each list a row names is rewritten |
  | two functions that call each other, one passing the counter on unchanged (`kernel/level.shard` `is_geq_core`, `is_geq_offsets`, on a `Nat` fuel) | `(* 2 k)` and `(+ (* 2 k) 1)`; over an `Int` counter, `(Int.natAbs k)` for `k` | a `have` of the counter's fact — `(have e (< (- k 1) k) (exact (Nat.sub_one_lt h)))` —, then `(arith)` |
  | a merge sort, on the two piles `halves` deals (`kernel/util.shard`); its last row is written out, `(cons _ (cons _ _))`, not `_`, so that the obligation holds the list's two elements | `(List.length xs)` | `(apply halves_fst_lt (exact hx) (exact h))` and `halves_snd_lt`: `hx` the row's equation, `h` the equation of the piles |
  | a group that goes on from the rest a call of its own returned (`json.shard`, a value, an array, an object): nothing it is given grows smaller at such a call, so the entry hands the input down a second time as a fuel — each member opens `(match fuel (nil …) ((cons _ fl) …))`, a call made after a byte was read passes `fl`, the others `fuel`. The input left is never longer than the fuel, so the `nil` row answers what the empty input does | `(* 2 (List.length fuel))`, and `(+ (* 2 (List.length fuel)) 1)` on a member that calls another at the fuel it has | `(rw hf) (rw List.length_cons) (arith)`, `hf` the equation of the fuel's row; `(arith)` where the fuel is passed as it is |
  | a reader that goes on from what a helper left of its input (`take_line`, `take_hex`, `parse_hex4`; `json_parse`, in K's reader of an export's lines) | `(List.length cs)` | the helper's fact, that it leaves no more than it was given (`json.shard` `take_line_lt`, `parse_hex4_le`, `json_parse_lt`; `sexpr.shard` `take_hex_le`), as a `have` or as a fact of `arith`; then the rows' equations rewritten, `(simp_only List.length_cons) (arith)` |
  | a walk that nothing it is given bounds — K's down a telescope, whose next term is a body it substituted into: a heartbeat of the checker at each step (`a_step`), and the call of itself under a test that the count advanced below the limit (`a_advanced`) | `(Int.natAbs (- (budget_ticks) (st_ticks (a_st a0))))`, the heartbeats left | `(apply a_advanced_lt (exact h))`, `h` the test's hypothesis |
  | a reading of a type into the types it names — a type's arguments, an inductive's fields, a package's —, whose next term K computed or the environment holds: a depth the caller hands down, `(budget_depth)`, less one past a test at each reading (`erase.shard` `l_to_etype`, `package_type`; `ev.shard` `head_checked`, where the depth is the count of the program's declarations). A type read deeper is answered as one that is none | `(Int.natAbs depth)`, then a rank and a list (the next item) | `(apply Prod.Lex.left (apply natAbs_pred (arith)))` at the step |
  | the elaboration of a term, which at three places goes on with a form it built from the source — a list literal's constructor chain, a literal match's `if`s, a type's head read as a type —, larger than what it came from: a depth the caller hands down, `(budget_depth)`, which `elab` alone tests and hands on less one (`elab.shard`). A term nested deeper is refused `term_depth`; a list literal costs a level for each element. The loader's reading of the forms a derivation generated likewise, at a depth of 1 (`loader.shard` `load_derive`, `derive_depth`) | `(Int.natAbs depth)`, then a rank and a list | the same at `elab`'s 14 dispatches; a lower rank or a shorter list at every other call |

  A test that is a `Bool` expression (`(bool_or (< k 1) …)`) gives its hypothesis as an
  equation with `true`, and the proof turns it into the comparison first (`decide_eq_true`).
  A `fulfills` follows a function that is defined by then: what the function calls stands
  above it, or the `fulfills` stands below the last of them. A build passes these proofs
  over (`--unchecked`); `toolchain_check.sh` checks them. No function of the loader's closure
  states an integer for its measure.
- **A group that descends by a fuel and then by a list states both parts.** The member
  that steps the fuel states `(measure (Int.natAbs fuel) 0)`, the one that walks a list at
  that fuel `(measure (Int.natAbs fuel) (+ (List.length ts) 1))` (`kw.shard` `w_norm_ty` and
  `w_norm_tys`); the first's proof ends in `(apply Prod.Lex.left (apply natAbs_pred
  (arith)))`, the second's two in `(apply Prod.Lex.right (arith))` (below, "In several
  parts"). Twenty-four groups are written so, 228 functions, and the loader's `build_demands`
  alone, in two: that one, `matcher.shard`'s
  `mt_compile` and `mt_pat_of` with their walks, `inhabit.shard`'s four, `classify.shard`
  `matrix_exh`, the elaborator's patterns (`elab.shard` `el_pat` and `el_pat_fields`), K's
  axiom closure in three parts — a depth, a rank, a list (`k/axioms.shard`
  `closure_of`) —, the unifier's twelve in the same three (`unify.shard`, `unify_go` to
  `unify_after_whnf`), in those three too the eraser's readings of a type (`erase.shard`,
  `ind_eligible` to `etype_args` and `binder_role` to `package_fields`), the evaluator's of
  the types an entry states (`ev.shard` `ty_checked`), the definer's projection of a body
  (`define.shard` `pj_term`, twelve functions) and the split of its equations
  (`realize.shard` `pj_leaves`), the erasure's patterns in two (`erasure.shard` `mt_epat`),
  the erasure itself in three, 39 functions (`erase` to `lift_lambda`), the elaborator in
  three, 35 functions (`elab.shard`, `elab` to `elab_exists`), the proof steps'
  normalization in two and their run of a block in three (`tactic.shard` `reduce_loop`,
  `tac_block`), the producer's ladder in three — its depth, a rank, and its budget or a
  list (`engine.shard` `eng_solve`) —, the loader's reading of a `fn` in three — two fuels
  and a rank (`loader.shard` `load_fn_with`) —, its re-entry on the forms a derivation
  generated in three — a depth, a rank, a list (`load_derive`) — and its reading of a module
  with its imports in three, the import depth, a rank and the steps left (`mod_follow`), the evaluator's
  machine in two, its fuel and what is left to run at that fuel (`ev.shard` `ev_term`),
  and K's checker, 60 functions in three parts (`k/tc.shard`, "the
  checker's descent"): the depth; a rank, the longest chain of calls below the function that
  stay at its depth; and what a walk or a loop of its own descends by. There a call at the
  caller's depth to a function of lower rank owes `(apply Prod.Lex.right (apply
  Prod.Lex.left (arith)))` whatever stands before it, 169 of the 189. A member that steps
  the fuel without testing it states the stepped fuel as its part, `(Int.natAbs (+ (- d 1)
  1))`, so that the first parts are one term — the unifier's nine that only pass the
  depth on to one that steps it state `(Int.natAbs (- d 1))` likewise, and the two that
  test it and the walk of an argument list state `(Int.natAbs d)`; so the projection's ten
  that hand their fuel to `pj_term` less one, which tests it —; a step past a test made by another function
  cites a fact about that function (`k/tc.shard` `rec_guard_ok`: a guard that passed was
  given a depth the depth less one is less than — the depth a `Nat` —; `loader.shard` `settle_missed_ok`: a reading that is to be
  made again was given a fuel of at least 1). No such statement serves a member that both hands its fuel
  to the one that tests it and hands on one less elsewhere: it knows nothing of its fuel,
  and one less is no nearer a bound. There the functions that test the fuel are the ones
  that step it — the erasure's `erase` and `static_shape`, the two its walk comes back to,
  hand on one less where they go round, and the other 37 hand on the fuel they were given;
  the elaborator's `elab` alone, which every cycle of its group passes through but a walk of
  a list, hands on one less at its 14 dispatches, and the other 34 the depth they were
  given; the normalization's `reduce_loop` and the producer's `eng_solve` hand on one less
  where a function they call did it untested —, every member states the one term (`(Int.natAbs (+ fuel 1))` past a test
  `(< fuel 0)`, `(Int.natAbs depth)` past `(< depth 1)`), the tester's step is
  `(apply Prod.Lex.left (apply natAbs_lt (arith) (arith)))` or `… (apply natAbs_pred
  (arith))` and every other call a lower rank or a shorter list. A member of a group may call any number of the others (pin
  `mutual_wide`). A machine that runs a term under a continuation states, after its fuel,
  twice the term's size and a weight of the continuation's frames — the terms each holds,
  and one or two for the frame (`ev.shard` `kont_weight`, a definition with no program) —:
  a term opened into a frame and its first part costs the term's own node, a frame closed
  its one or two, and the arm a match picked is no larger than its arms by a fact proven of
  the function that picks it (`pick_arm_le`). Where functions hand one term round — an
  operand's position to a lifted one to a tail position and, on a row that matches no
  shape, back —, no rank orders them: an obligation knows of its term what its row matched.
  The row the functions share is a function of its own, ranked below them
  (`lower.shard` `lw_jp_app`).
- **Functions that call each other over a term are measured by the term's derived size.**
  `(derive Expr size)` after the type gives `Expr.size`, a `Nat` (below, `derive`). The member
  that hands its term on whole states `(measure (+ (* 2 (Expr.size a)) 1))`, the one that takes
  it apart `(measure (* 2 (Expr.size a)))`; the first's obligations close by `(arith)`, and
  each call back, on a term under a row's constructor, by `(rw hA) (rw Expr.size.eq_K) (arith)`
  — `hA` the row's equation, `K` the constructor's number in the type. A test that is itself a
  call of a member gives no hypothesis, so it takes no name. The sources' walkers are written
  so, 275 functions in 28 files over fourteen sizes (`Expr`, `Level`, `Name`, `SExpr`, `ETerm`
  with its arms, `EType`, `EPat`, `Val`, `IVal`, `LPat`, `LwE` with its arms, `LwP`, `MtPat`,
  `Node`): the typing of a term (`classify.shard` `c_type`), the threading pass, the lowering,
  the C generator's walk, the dump — each member measured by the size of what it walks
  (`ETerm.size`, `List_ETerm.size`, `List_EArm.size`: `ETerm` and `EArm` name each other, and
  `(derive ETerm size)` gives every one), a `let`'s member by the sum of its bindings' and its
  body's. A rank is a scaled size, `(+ (* 4 (ETerm.size t)) 1)`: the classifier's reader of
  a body, 37 functions that hand a head's written arguments from one to the next, states
  eight times the size of what a member holds and its rank, the longest chain below it that
  takes nothing off (`classify.shard`, `read_et` to `read_elist`), and every obligation of a
  call that hands the arguments on whole closes by `(arith)`. A descent through a helper
  that returns a part of its argument is proven by cases on the argument (`lower.shard`
  `lw_fv`), or from a fact proven beside the function by induction (`classify.shard`
  `live_arm_lt`; `level.shard` `to_offset_le`, the base under a level's successors;
  `classify.shard` `last_of_lt`, and `written_data_le`: the arguments a call's reader keeps
  of those written are no larger than those written). A list the function walks that has no derived size is weighed
  by a `def` of the file, which has no program (`level.shard` `levels_weight` and its fact
  `push_max_args_weight`). A walk of a term by its spine — the head `get_app_fn` returns, then
  the arguments `get_app_args` returns — is measured so: the term by `(Expr.size t)`, the list
  of arguments by `(exprs_weight ts)`, each term's size and one (`expr.shard`). The head and
  the arguments together weigh what the term does, and the facts beside the two helpers are
  what a descent cites: under the row `(App _ _ _)`, `(rw h) (exact (get_app_fn_lt w1 w2 w3))`
  for the head and `(exact (get_app_args_lt t))` for the list; `(apply app_arg_lt (exact h))`
  where a row of the argument list names the argument (`app_arg2_lt` the second); down the list
  `(rw h) (rw exprs_weight.eq_2) (arith)`. Ten units are written so (`spelling.shard`
  `sp_canon`, the type printers of `derive.shard`, `tactic.shard`'s printer, rewriter and
  subterm walk, `arith.shard` `ar_num` and `ar_rel`, `tactic.shard` `stuck_head`). A function
  handed a head and its arguments apart has no such measure — the list may be empty — and
  matches on the term instead. In such a proof a hypothesis whose left side must compute first
  is restated by a `have`, and so is an equation of pairs before `(congrArg Prod.fst …)` is
  taken of it (`OPEN.md` §1). A `fulfills` of a group stands below the last function its
  members reach, which may be far below the group. 43 functions in 3 groups still state a
  structural clause or none and are programs (`group_measure`). A size is the one derivation a
  build reads: its functions are definitions with no program, the loader makes them under
  `--unchecked` too, and the Rust reader passes the form over.
- **Bytes there are the library's, and a literal is the library's `String`.** A file's bytes
  are a `ByteArray` (`v3/std/bytearray`) from the host function that reads the file to the
  reader that scans them — the source reader, the JSON reader, the Init index, the records
  of kept and proved checks —, a `UInt8` a step, a byte tested by its number
  (`kernel/util.shard` `byte_is`); what a reader cuts out is a `ByteArray` or, by the text
  module's decision (`String.fromUTF8?`), a `String`. The files' lists are the library's,
  as a run's list is, so a reader asks for the list once, `(ByteArray.toList b)`, and what
  it cut out goes back by `(ByteArray.ofList l)`. A literal used as bytes is
  `(String.toUTF8 "…")`, its run, with no copy. A symbol is `(sym "…")` (`kernel/sym.shard`),
  which holds its text as a `String`, and the printers that build a text join `String`s
  (`String.append`, `String.ofNat`, `String.ofInt`). A proof that needs a literal's bytes
  cites `kernel.util.run_lit`, which is the views' requirements under `ByteArray.toList`:
  no step computes through a module (`kernel/json.shard`). The host's calls themselves take and
  hand a list of naturals, and only the host file's functions and the evaluator's driver,
  which performs a subject program's calls, meet that list (`std/host.shard`,
  `meta/ev.shard`).
- **A value the position gives no type to states it.** A `match`, a list literal, a
  comparison meant as a `Bool` or a negative numeral bound by a `let` takes its type from the
  binding: `(let ((x TYPE e)) …)`. A constructor that has its type's name is written
  qualified there (`(IxRow.IxRow …)`).

An ordinary file may import a toolchain file and call it (`v3/tools/shardfmt/reads/reads.shard`
imports `ast/sexpr.shard`); the toolchain's lists are the library's (`v3/std/list`), which
such a file opens where it names one, and what it calls stays a program
without a definition where the callee is one.

## Views

A **directory module** is a directory DIR that has a **view**, the file `DIR/mod.req.shard` (or
`DIR/mod.req/mod.req.shard`). `(import "DIR")` loads the view and nothing else; the module's path is
DIR's. The **implementation** is `DIR/BASE.shard`, BASE being DIR's last component
(`lib/lib.shard`). A directory without a view cannot be imported (`missing_interface`).

### What a view holds

| Form | Declares | In a consumer |
|---|---|---|
| `(sig type NAME)`, `(sig type (NAME T…))` | an opaque type and its number of type parameters | `PARAM DIR.NAME type arity=N`; no constructor exists |
| `(sig fn NAME BINDERS RET)` | a function's signature, without a body. Its binders are read as a `fn`'s are: one at a sort — `(a Type)` — is one no call writes (`(sig fn len ((a Type) (xs (List a))) Nat)` is called `(len xs)`, in the view's requirements, by a consumer and in the implementation's check alike: `v3/pins/loader/view_sig_param`), and one whose type is a proposition is evidence — `(sig fn before ((n Nat) (h (< 0 n))) Nat)`: written at a call, part of the parameter's type, no parameter of the program (`v3/pins/loader/view_evidence`) | `PARAM DIR.NAME fn`; the checker cannot unfold it |
| `(requirement NAME BINDERS PROP)` | a law the implementation must prove | `PARAM DIR.NAME requirement`; cited like a theorem |
| `(theorem NAME BINDERS PROP PROOF)` | a public lemma, proved from what the view declares | an accepted theorem |
| `type`, `def`, `abbrev`, `opaque`, `structure`, `inductive`, a trusted `axiom` | themselves, in full | as declared: a consumer's function matches on the `type`'s constructors, and its definitions and theorems over the others are accepted |
| `(fn NAME BINDERS RET BODY)` | a function stated in full: its definition and its program | as declared: the checker computes with it, and a consumer's program takes it as written — for a function that takes a function, the consumer's own instance of the view's text (`v3/pins/loader/view_fn`) |
| `(derive TYPE (CAPABILITY by NAME)…)` | a registration: at a type the view declares, the capability is the procedure the view names — `(derive Handle (eq by Handle.same))` under `(sig fn Handle.same ((a Handle) (b Handle)) (Decidable (= a b)))` | the entry, with the view: `(if (= a b) …)` at the type calls the procedure, and a type of the consumer's over it derives through it (`v3/pins/loader/view_derive`) |

A view is its module's spec: what it declares, and what it states in full. What a consumer is
held to is what the view states, so a function is stated in full where its text is the
promise — a function that takes a function has to be, since each consumer makes its own
instance from the text (*Templates*) — and is a signature with requirements where the module
is to stay free to change it. A function the view states in full is the module's as stated:
the implementation that declares it again is `IMPL LOAD-ERROR … duplicate_name`
(`v3/pins/loader/view_fn_twice`). A `realize` of it in the implementation turns on what the
function takes. Of a FIRST-ORDER function it is refused where the load joins the two
readings (`LOAD-ERROR … duplicate_name: … not one program`: "One identity, one program";
`v3/pins/loader/view_fn_realize`) — a definition stated in the view with a program hidden
behind it is not built for such a function. Of a function THAT TAKES A FUNCTION it is
accepted, as a `realize` of any template is: the implementation's own instances run the
supplied body, which K holds equal to the view's text, and a consumer's instances are of the
view's text (no pin holds this). A function stated there by a measure that owes a proof has its
obligation `F.dec_N` as a PARAMETER of the view (`PARAM … obligation`): a consumer's
declarations over F rest on it, the implementation discharges it with `(fulfills F.dec_N
…)`, and linked the consumer rests on no parameter; without that `fulfills` the function is
`PENDING … measure` (`v3/pins/loader/view_fn_measured`). A `(hole NAME)` in a view's function
is filled from the view's own sidecar (`DIR/mod.req.auto.shard`), in a consumer's reading and
in the check alike.

Where a function stands in the view matters, since the check of an implementation reads the
view's forms in order and, at each signature, the implementation's forms up to the one that
implements it ("Checking an implementation"). A function the view states in full that an
implementation's function calls stands ABOVE the signature that function implements: below
it the check says `IMPL-ERROR NAME impl_signature: the implementation declares no fn of that
name`, which names the wrong thing (`OPEN.md` §1). And a function the view states stands
BELOW the signatures it calls: above one it is a program without a definition for a consumer
(`RUNNABLE … why=no_l_meaning`) and `callee_undeclared` in the check.

What a view states in full is ONE DECLARATION to both sides: the check reads the view's text
a second time, beside the implementation's names, and where a constant so read is another
declaration than the one the consumers were given the check fails, `IMPL-ERROR NAME
impl_view_reading` ("Checking an implementation").

A load that reads programs alone (`--unchecked`) passes over a `requirement` that does not
read there, as it passes a theorem: a law of a function the view states in full states
something of a `fn`, of which that reading holds no constant of K, and no program cites it — a
view that states a function and a law about it is built so (`v3/pins/loader/view_fn`, read
that way by `plain_test.sh`). Not read there: a view's `def` over a view's `fn`, as any `def`
over a `fn` (`unknown_constant`), and a `sig fn` whose evidence cites a view's `fn`
(`OPEN.md` §1).

What belongs to the implementation is refused in a view,
`LOAD-ERROR … view_form`: an `extern`, a `realize`, a `fulfills`, a `bin`, a `derive` that
generates functions, and a `record` — its `make` and `with` are forms of the file that states
it, and a view's implementation is another file (`v3/pins/loader/view_form`, `view_record`).
A registration for a type the view does not
declare is `REFUSE DIR.derive view_derive` (`v3/pins/loader/view_derive_foreign`): an entry is
visible wherever its module is, and a consumer registers for any other type itself. `sig` and
`requirement` stand nowhere but in a view
(`sig_outside_view`). A view may import
directory modules and files outside its own directory; importing a file of its own directory
is `req_scope`. Example (`v3/pins/loader/view_basic/lib/mod.req.shard`):

```
(sig type Stack)
(sig fn push ((n Nat) (s Stack)) Stack)
(requirement stack_refl ((s Stack)) (Eq s s))
(theorem push_refl ((n Nat) (s Stack)) (Eq (push n s) (push n s)) (exact (stack_refl (push n s))))
```

To the checker a parameter is a constant with a type and no value. A declaration that rests on
parameters is accepted, and its record lists them (`params=lib.stack_refl,lib.push,lib.Stack`).
The view is therefore all a consumer knows: citing an implementation's equation (`lib.step.eq_1`)
is `unknown_constant` (`v3/pins/loader/view_eq_hidden`), a proof by computation through a `sig fn`
is `type_mismatch` (`view_rfl`), applying a `sig type`'s constructor is refused (`k_client_reach`).
A module that wants a fact public states it as a `requirement` or a `theorem`. A `sig fn` whose
signature names a type the checker does not hold is a parameter for programs only, recorded alike.

### The sealed directory

The files inside a directory that has a view are private to it. A file under DIR may import them; a
file import from anywhere else is `LOAD-ERROR … private_module` (`v3/pins/loader/private_module`).
A directory module nested inside DIR, with a view of its own, is private to DIR in the same way:
DIR's files import it, and `(import "DIR/INNER")` from anywhere else — or an import of INNER's
view file by its path — is `private_module` (`v3/pins/loader/private_dir`).
A file directly inside DIR declares under DIR's module path — `lib/types.shard` declares `lib.T`
(`v3/pins/loader/sealed_module`) — so the directory is one module, and its implementation file may
hold nothing but imports of its private files.

### Checking an implementation

An implementation is checked in two cases, and never because a consumer imports its view.
Where a program that is about to leave the load reaches the view, the directory is checked on
its own and its programs linked, and nobody names it ("Linked by reach", below). And where the
loader is given the directory itself, as a root beside the consumer — `load.shard --root R
R/main.shard R/lib` —, which is what a load asks that is to print the check's records or to
link a consumer's theorems ("The link"). That check runs in a **fork**
of the load taken after the view's directives: the fork replays the view's forms in order and, at
each parameter, consumes the implementation's forms in file order up to the one that implements it;
the rest follow.

| View form | Implemented by | Compared | Record |
|---|---|---|---|
| `sig type` | `(type NAME …)` or `(structure NAME …)` | the number of type parameters; by K, the type's kind | `DISCHARGE NAME type` |
| `sig fn` | `(fn NAME …)` | the program signatures: type parameters, parameter types, result type; by K, the definition's type | `DISCHARGE NAME defined` when the fn has a definition, which takes the parameter's place in the fork; `DISCHARGE NAME fn` when it is a program only — linked, nothing proved through it |
| `requirement` | `(fulfills NAME PROOF)` | PROOF against the statement, re-read in the fork where the sig types are the implementation's; by K, the statement proved | `DISCHARGE NAME proved`; or `IMPL PENDING NAME …` and `DISCHARGE NAME pending` |
| `theorem` | — | not checked again | — |
| what the view states in full: a `type`, a `def`, a `fn` and the like | — | read again in the fork; when the check ends, each constant the main line accepted of the view's module is held to be the same declaration there, by structure (below, "What a view states in full is one declaration") | none; `IMPL-ERROR NAME impl_view_reading` where it is not |
| an obligation `F.dec_N` of a function the view states in full | `(fulfills F.dec_N PROOF)` | PROOF against the obligation, which is a parameter of the view until then | as the discharge of an obligation is recorded ("By measure"); without it `PENDING F measure` |
| a registration | — | read in the fork where the view states it, the procedure it names by then the implementation's; passed over where the implementation made an entry of its own for that type and capability (`(derive T eq)` above the function the view names), which stands inside the implementation as the view's does for its consumers | `IMPL DERIVE PROC …`, or none |

**A type a view keeps opaque may hold an invariant.** A `type`'s fields are data alone; a
`structure` holds a proof beside its data, and as the implementation of a `sig type` it gives the
view a type no consumer can make but through the view's functions, each value of it carrying the
proof (`v3/pins/loader/view_invariant`: the view states the invariant as a definition, a `sig fn`
takes the evidence, which a consumer has by K's evaluation of that definition, and a
`requirement` gives the invariant back of any value). In programs the structure's proof field is
erased, as anywhere. The structure stands under the parameter by its form, as a `type` does,
whether or not a later form cites it; and one that is no type a program holds — a field of it a
function, or at a type that is none — is `impl_type` (`v3/pins/loader/view_type_no_program`).

**A load that reads programs alone** (`--unchecked`) passes over the proof of a requirement, as
it passes a theorem's: the record is `DISCHARGE NAME unchecked`, and the load of the same source
without the flag checks it. It passes over, with no record, the `fulfills` of an obligation of
one of the implementation's own functions, as in a plain file: a function by a measure is a
program there and states none (`v3/pins/loader/view_fulfills_obligation`). And it passes
over, with no record, a `requirement` that does not read there — a law of a function the
view states in full, of which that reading holds no constant of K ("What a view holds") —;
the load without the flag reads it.

**A discharge is of the view's own type.** What stands under a parameter's name in the fork — the
implementation's definition, its theorem, its type — must have there the type the consumers were
given: K is handed a constant of the parameter's type, as the main line holds it, whose value is
the implementation's constant, and accepts it exactly where the two types are one. The loader
compares no term itself. So an implementation that asks for other evidence than its signature
(one program signature, two types) is `impl_signature` (`v3/pins/loader/view_evidence_differs`),
and a requirement whose text reads differently under the names the implementation opens — the
fork reads it again, in the implementation's scope — is `impl_statement`; no `DISCHARGE` is
recorded for either. (A bare name of the requirement that a name the implementation opens
also answers is two names there, and the `fulfills` does not read:
`v3/pins/loader/view_statement`.)

**What a view states in full is one declaration.** The fork reads the view's text a second
time, where a parameter is its implementation and the names the implementation opens stand
beside the view's, and a bare name of that text can be another thing there: a constructor of
the type behind a `sig type`, or a name one of the implementation's `use` lines opens, each
of which makes the name TWO names in the fork — `ambiguous_name` there, the check's reading
of the view's text ended, since no expected type picks one ("How a name resolves") —, or
the decision `=` calls at a `sig type`. A consumer's proofs are of the main line's reading; the implementation's proofs
and the programs it hands over are of the fork's; and K joins the two by their names. So
when a check ends, every constant the main line accepted of the view's module must be, in
the fork's environment, the same declaration BY STRUCTURE: its level parameters, its type,
and a definition's value; a theorem by its statement — a theorem the fork does not hold is
the view's own, which the fork passes over, and so is a definition its proof made (a
matcher, named under the theorem: `v3/pins/loader/view_theorem_match`) —; an axiom the view
trusts and the obligation of a function it states by a measure, parameters no implementation
stands under, the same; and for a type, which leaves no record of its
constructors, the same counts of parameters and indices, the same constructors by name, and
each constructor the same declaration (an index that is
a term). The two terms are walked node for node, no
node's id or hash read — each is minted by one line of K and is no authority across two —,
within a bound; where it runs out the two are not shown the same. Where one is not, the
check fails:

```
IMPL-ERROR lib.start impl_view_reading: the view states it in full, and the implementation's check does not hold it as the same declaration. Its text reads otherwise beside the implementation where a bare name in it is a constructor of the type behind a sig type, or a name the implementation opens: cite the name in full in the view, or rename the implementation's. Or the check did not read it as the view's reading did, or the two are too large to compare
```

The link is given nothing of that check — no `LINK` record, and a consumer stays on the
view's parameters — and `--run` does not run. The comparison stands behind the refusal of
two names: with a view `(def start () T (leaf))` over `(sig type T)` and `(sig fn leaf () T)`,
and an implementation `(type T (leaf) (other))`, `(fn leaf () T T.other)`,
`(realize start () T T.leaf)`, the fork's reading of the view's `(leaf)` is answered by the
function and by the constructor and ends there, `ambiguous_name: leaf: lib.leaf and
lib.T.leaf` (`v3/pins/loader/view_def_reading`; the same through a function the view states
in full, a constructor's index and an axiom: `view_fn_reading`, `view_type_reading`,
`view_axiom_reading`) — where the expected type once took the constructor, the
implementation proved the view's law of that reading, and the comparison was what refused
it. An honest module is refused the same way where a constructor of the type behind a
`sig type`, or a name the implementation opens, answers a bare name of the view's text —
`(type Stack (empty) (push Nat Stack))` implementing `(sig fn empty …)` and
`(sig fn push …)` under a view's function `(push n (empty))` (`OPEN.md` §1): the name is
cited in full in the view, or the implementation's is renamed.

A failure is `IMPL-ERROR NAME REASON: …`, an error of the load: `impl_missing_type`,
`impl_missing_fn`, `impl_missing_fulfills`, `impl_type_arity`, `impl_type`, `impl_signature`,
`impl_statement`, `impl_view_reading`, and `fulfills_unknown` for a `fulfills` that names neither a requirement nor an
obligation of one of the implementation's own functions. The implementation's own declarations print as their usual records
behind `IMPL `: `IMPL DEFINE lib.push equations=lib.push.eq_1`. A record of a form of the
implementation names the implementation's file — `IMPL READ-ERROR lib/lib.shard …`, `IMPL
LOAD-ERROR lib/lib.shard …` (`v3/pins/loader/impl_read_error`, `impl_load_error`) — and an import
written there resolves from the implementation's directory, also where the view is in the
directory form (`view_dir_form_private`).

### A kept check

The check of a large implementation is most of a load that links it. A load given `--kept DIR`
(the view's `session_kept`) keeps each such check under DIR and uses it again while nothing the
check read has changed. It is asked for: a load without the flag checks every implementation
itself, as above.

**What is kept.** With `--kept`, a directory given as a root is not checked in a fork of the load,
and one linked by reach ("Linked by reach") is checked the same way.
It is checked **on its own**: by a load from a fresh start — the same root, export and instance
budget, the constants the toolchain builds by name fetched, and nothing the consumer's load read —
given the directory as its one root. That check depends on the files it reads and on nothing
else. Its record is `DIR/MODULE.kept` (`lib.kept`, `kernel.k.kept`), and holds:

- every file the check read, with its bytes: the view, the implementation, its private files and
  sidecars, files outside the directory that it imports;
- every path it looked for and did not find: a sidecar that does not exist, the other place a
  view may stand;
- the export's record count and size, and the instance budget;
- each module it read, with its hash;
- the order in which the check declared its programs;
- every record the check printed.

**When it is used.** A later load given the same DIR reads the record and compares each file it
names with the tree's, byte for byte; a path that was absent must be absent still. No hash stands
in for a comparison. Where every file is the same and the export and the budget are the record's,
the check is not run. Otherwise the directory is checked on its own again and the record replaced.

**The programs.** A build links the implementation's programs, so a kept check must give those
too. They are read from the record's own copy of the files, by the reading of programs alone
(`--unchecked`'s): no file of the tree is read between the comparison and that reading. A record
is therefore written only where that reading, tried when the record is made, gives the program
the check gave: every declaration of the one is a declaration of the other, by its identity, its
module and the text `--dump` prints for it. The two readings declare in different orders where a
function calls one written below it — the check declares the callee first — so the record keeps
the check's order, and a load that uses it takes the programs in that order: the C text of a
build is then the same bytes with a record as without. Where the reading of programs alone does
not give the check's program, the check stands for the load that made it and nothing is written;
the next load checks again. A function that passes a package to a template is such a case: that
reading reads a function passed by its name or as a lambda, and not a package.

**What ties a consumer to a kept check.** Without `--kept`, K compares each implementation with
the view's parameter as the consumer's own load holds it. With it, that comparison was made in
the kept check, against the view as that check read it. The tie is the view: its file is among
the record's files, so its bytes are the same, and every module that both the consumer's load and
the kept check read — the view's among them — is compared by its hash, `LOAD-ERROR FILE
module_differs` where the two are not one, as for a file a fork and the main line both read.

**What the load prints.** One `KEPT` record, then the check's records as the lines the check
printed — the lines a load of the directory alone prints after its view:

```
KEPT lib used
IMPL MODULE outside file=outside.shard hash=… sees=outside
IMPL DEFINE lib.push equations=lib.push.eq_1
DISCHARGE lib.push defined
```

| record | meaning |
|---|---|
| `KEPT D used` | the record stood for the check |
| `KEPT D checked: WHY` | the directory was checked on its own and the record written; WHY is why none stood for it: `no record`, `the record does not read`, `the record is of another directory, export or budget`, `FILE is not what the record holds` (the first such file); or, of a record that read and whose files were the same, that they did not read as programs or its order was not theirs |
| `KEPT D unkept: WHY` | checked on its own, and no record could be written: the files do not read as programs without the check, or give another program; a file changed while it was checked; the record's file cannot be written |
| `KEPT D failed` | checked on its own, and it did not pass: its records are errors of the load, nothing is written, and a record that stood there stays. A check that could not begin and recorded no error of its own is `LOAD-ERROR D kept_unchecked`: no implementation was checked |

The counts line counts the check's records as it counts a fork's. Where the consumer read, before
the view, a file the implementation reads as well, the lines of that file are among the check's;
a fork does not read such a file again, so a load without `--kept` prints none for it.

**Limits.** The command refuses `--kept` beside `--link`, `--state`, `--both`, `--unchecked` and
`--facts`, which ask for what a kept check does not hold; a session that sets one of those, or cites names
or states proofs as a prover's does, checks in its fork and keeps nothing. The link of a session
that rests on a kept check is `LOAD-ERROR D link_kept`. A record names no loader: it is to be read
by the loader that wrote it, and the caller sees to that — `v3/build.sh` names DIR by the loader
binary's stamp. The record ends in a count and a sum of its lines, so one that was cut short or
damaged does not read; that is against accident, not against whoever can write DIR, who can as
well write the binary beside it.

The fork's environment never becomes the main line's: in the main load the parameters stay
parameters (`PARAM lib.stack_refl requirement` is still there after `DISCHARGE … proved`), and its
constants are read again by the link alone (below). Nor do the fork's programs enter the table
the load reads its files against. **A consumer is read against the view whatever the order of
the roots**: given after the directory as before it, a function over a `sig type` has its
definition, and a function of the implementation that the view does not show, or the opaque
type's constructor, is refused (`v3/pins/loader/view_order_type` and the five pins on its
files).

The implementation's programs are held beside that table and **linked where a program leaves
the load**: `--run`, `--dump` and `--emit`, a value or a search asked of a session, a tactic
library's function called. There each implementing `fn` stands in the place of its `sig fn`
and the type in the place of its `sig type`, with whatever else the check declared that the
load's own line did not. A view no check of the load implemented is linked by reach before
the program leaves ("Linked by reach"); where nothing asked for that — a program over the
toolchain's view that does not —, the consumer's program is stuck at the `sig fn`
(`unlinked`).

**A file the implementation imports may also be loaded outside it, before or after the
directory.** The fork reads every file its implementation imports that the load had not read
when the view was first met, and the fork's modules end with it; so such a file can be read
twice in one load, once by the fork and once by the main line, in either order
(`v3/pins/loader/view_read_twice`; with the import written after a declaration,
`view_read_twice_late`; the main line first, `view_read_twice_main_first`). The main line
declares the file's functions itself, and the linked program takes of a check only what the
main line lacks, so the programs under the file's names are the main line's reading in both
orders. The
implementation's programs were made against one reading and run against the other, so after each
root the two are compared by the modules' hashes — what K accepted of each — and a load in which
they differ is `LOAD-ERROR FILE module_differs: …`. What is proved does not rest on that
comparison: a linked declaration is K's check in one environment (below).

**One identity, one program.** The hashes compare a file both lines read. Two FILES can bring
one identity — `a.shard` declaring `b.f` and `a/b.shard` declaring `f`; a consumer's
`std.shard` declaring a name inside a library module — and a line that reads both refuses the
second ("The naming law"). Where a file reads one and only the check of an implementation
reads the other, no line reads both, and the program linked of the two would run the
implementation's functions on a declaration they were not read against, and where the load
checks not proven of. So after each root, and before a program leaves, the PROGRAMS are held to
each other as the linked program joins them — the main line's, then each check's, oldest
first —: an identity that two of them hold must be one program in both, term for term and
every name in full (the measure clause and a numeral's kind aside, which nothing runs by).
That is so of everything a file both read brings: its declarations, the lambdas it lifts,
the instances it takes of a template. AND WITHIN ONE LINE, where a program enters the table:
a second declaration under a name the table holds is the first again, or a function over
the `sig fn` it implements and a type over its `sig type`, or it is not entered and the
name is refused, `REFUSE NAME name_taken: two programs stand under this name …` — an
author's function named as the instance a function takes of a template
(`M_tw.of.M_inc_0`), in either order of the source, where no constant of K stood for one of
the two to refuse the other (`v3/pins/loader/instance_name_taken`, `instance_name_below`);
a function a view states in full and a program its implementation supplies for it by
`realize` (`view_fn_realize`). AND NO CONSTANT IS ADMITTED UNDER THE NAME OF A PROGRAM THAT
HAS NONE: a function that is a program alone keeps its name against every declaration, the
ones a form generates among them — a structure's projections and constructor, a type's
constructors (`projection_name_taken`, `ctor_name_taken`; "The naming law") —, and a
function that waited for one below it and settles as a program alone after a declaration
took its name is refused as it is where the declaration stands above it
(`parked_name_taken`). A function under the `sig fn` it implements, and a type
under its `sig type`, are the link itself, and only the CHECK OF THAT VIEW makes it: a
function another line brings under a view's identity — from a file whose path spells the
view's module, as `w.shard` beside the directory `w`, or from a file of the view's directory
read as a root or by another directory's check — gives the view nothing and is refused like
any other. Every identity a declaration registers is held so, a type's constructors with its
name: a function named as another line's constructor is a clash. And a sig is its VIEW's:
two views that state one identity — `w` stating `inner.g`, the nested view `w/inner` stating
`g` — state two sigs, however alike they read, and a line that consumed one is not served by
the implementation of the other.
A function a view states in full that takes a function has no program of its own to hold so:
its two readings, the consumer's and the check's, are held to each other as declarations when
the check ends (`impl_view_reading`: "Checking an implementation").
Anything else is an error of the load, said once an identity, and nothing is linked of it:

```
LOAD-ERROR pins/reach/ident/a.shard duplicate_name: pins.reach.ident.a.b.f: pins/reach/ident/a/b.shard and pins/reach/ident/a.shard each bring a declaration under this identity, …
```

One case is no error: a constant of Lean's library that two files each gave a program
(`realize`). No declaration takes such a name, so the two are realizations, each held to the
constant by K where the load checks; the linked program keeps the first, and a consumer's
realization is not broken by one inside an implementation it cannot see
(`v3/pins/reach/ident/real.shard`). A load that only proves reads no implementation, joins
nothing, and is not refused. The pins are `v3/pins/reach/ident`: the two files of one
identity (`main.shard`), a file and a directory of one module path (`fd`), a file of a
view's directory read as a root (`in`) and by another check (`nest`), a constructor against
a function (`ct`), two views of one sig identity (`two`). The Rust reader compares nothing: it takes the last declaration
it reads under a name (`OPEN.md` §1).

### Linked by reach

Nobody names a directory to run a program. Where a program is about to leave a load — `--run`,
`--dump`, `--emit`, `prove` running a tactic library's function — the loader links
what the program **reaches**: for each view that a function within reach still stands at, a
`sig fn` with no implementation under it, the implementation in the view's own directory is
checked **on its own** and its programs taken; then again over what those reach — an
implementation that consumes a view itself —, until none is left.

- *Within reach.* Of a run: what the entry calls, and what those call. Of `prove`: what the
  tactic function a question names calls. Of a dump and an emit: every program of the
  load — and of a lowered run (`--run … --lowered`), which lowers the whole program as an
  emit does and is linked as one. A view no function within reach calls is not checked: a run
  goes through where the
  file imports a view whose implementation does not check and the entry reaches nothing of
  it. And a load that leaves no program reads no implementation at all: its theorems rest on
  the views' parameters (`v3/pins/reach`; `v3/kernel/test/reach_test.sh`).
- *Checked.* The check is the one a named directory gets: every `fulfills` against the
  view's requirement, by K. A load that reads programs alone (`--unchecked`) passes the
  proofs over there as everywhere.
- *On its own.* As a kept check is made ("A kept check"): by a load from a fresh start — the
  same root, export, instance budget and library's root, reading programs alone where the
  load does — given the directory as its one root. It depends on the files it reads and on
  nothing else: not on what the consumer read before it, and not on the order of anything.
  In a load given `--kept` it is the kept check, read from its record or made and written.
- *The records.* `REACH DIR`, then the check's: under `--kept` the `KEPT` record and its
  lines, else the lines the check printed, counted as a fork's. A check that does not pass is
  the load's failure: nothing runs, and the load exits 2 with its records.
- *What is joined.* Programs. The modules such a check and the load both read are compared by
  their hashes, as a fork's are (`module_differs`), and an identity the check and the load
  both hold must be one program in both (`duplicate_name`; "One identity, one program",
  above). K's join of a consumer's THEOREMS to an
  implementation is "The link", which names its directories as roots, and a load that rests
  on a check made on its own is refused there (`link_kept`).
- *A program over the toolchain's view* asks once, before it runs something
  (`program_linked`, `META.md` §4). `v3/build.sh` names no directory for a build either; the
  `REACH` lines of its emit are the directories whose files enter the binary's stamp.

A directory may be named all the same: it is then checked in a fork of the load, as above, and
its records are among the load's. `find` links nothing by reach: a view's function with no
implementation among the roots is an unknown it may be asked for (`--hole`), so the
directories its subject is to run on are named to it as before.

### The link

A consumer's theorem rests on the parameters it names (`params=`), and a `DISCHARGE` says that an
implementation met a parameter in its own fork. Under `--link` the loader puts the two together
by K's check, after the roots: it builds one environment in which each parameter that an
implementation of this load proved, defined or declared is that implementation's constant, and
has K check there every declaration of the main line that rests on such a parameter.

```
LINK main.two_next axioms=propext params=
```

is K's acceptance of `main.two_next` in that environment, with its closure there: the axioms the
implementation's proofs rest on in place of the parameters, and the parameters that are
parameters still. The linked environment starts from the main line's as it stood before its first
view parameter. A constant enters on demand, after every constant its type and value cite, read
from the fork that discharged it where it is such a parameter, else from the main line's
environment, else from a fork's. Nothing is read from a source again and no proof step runs: the
terms are those elaborated against the views, so what a consumer could not see it still has not
used.

| | |
|---|---|
| a parameter whose directory was not a root, or whose discharge is `pending`, `fn` or refused | enters as the parameter it is; what rests on it lists it in the record's `params=` (`v3/pins/loader/view_link_partial`) |
| K refuses a declaration in the linked environment | `LINK-ERROR NAME REASON: at CONSTANT`, an error of the load |
| a consumer's function defined by a measure, its obligation proved in the consumer's file | the proof is linked as any theorem is, and the function rests on what the proof rests on there: no parameter the implementation discharged (`v3/pins/loader/view_link_measured`) |
| an IMPLEMENTATION's function defined by a measure, its obligation proved from the laws of another view the implementation consumes — the text module's `String.splitOn`, whose descent is the byte array's | the same: where that other view's directory is a root too, the proof is linked, K checking it where the other view's calls are their implementations, and a consumer of the first view rests on no parameter of either. The proof's account in the implementation's own check, which names the other view's parameters, is not what the link reports (`v3/pins/loader/view_link_measured_impl`) |
| an implementation whose check read what its view states in full as another declaration (`IMPL-ERROR … impl_view_reading`) | the link is given nothing of that check: no `LINK` record, and what rests on the view's parameters stays on them (`v3/pins/loader/view_def_reading`, `view_fn_reading`) |
| two implementations each proved from the other's parameters | every discharge is recorded — each check passes in its own fork — and no environment holds both: `LINK-ERROR NAME link_cycle` (`v3/pins/loader/view_link_cycle`) |
| a load without `--link`, or one where no implementation was checked | no `LINK` record, and nothing is checked twice: a theorem stays conditional on its parameters |

A `LINK` record with `params=` empty is the closed fact: the declaration is a theorem of K in an
environment that holds no parameter under it. A test that needs it asks for that line — a load
that leaves a directory out prints none. The cost is K's check, a second time, of what rests on
a parameter, of the implementations behind those parameters, and of whatever else in their
closures the main line loaded after its first view; a file that imports its views last pays for
the first two alone.

## Declarations

A source file is a sequence of s-expression forms: directives (`import`, `use`, `trusts`), which
by convention lead the file, and declarations `(KEYWORD NAME …)`. The loader reads the
declarations in order and prints one or more *records* for each: a line whose first word is the
record's kind (`ACCEPT`, `DEFINE`, `RUNNABLE`, `REFUSE`, …). A directive may stand after a
declaration: it is accepted there and acts on the forms after it.

| form | syntax | introduces | example (file) |
|---|---|---|---|
| `import` | `(import "FILE")` | a module made visible | `(import "calc.shard")` (`v3/examples/calc/calc_spec.shard`) |
| `use` | `(use PREFIX NAME…)` | a prefix opened for the rest of the file | `(use Init.List)` (`v3/examples/calc/calc.shard`) |
| `trusts` | `(trusts AXIOM…)` | axioms the file's policy admits | `(trusts write_line_output)` (`v3/pins/loader/bin_ok/main.shard`) |
| `type` | `(type NAME (CTOR FIELD-TYPE…)…)`, `(type (NAME T…) …)` | a data type in the logic and in programs | `(type Exp (Num Int) (Add Exp Exp) (Sub Exp Exp))` (`calc.shard`) |
| `record` | `(record NAME (ctor CTOR)? (FIELD TYPE)…)` | a one-constructor `type`, an accessor and an updater per field | `(record Point (x Int) (y Int))` (`v3/pins/loader/record_basic/main.shard`) |
| `inductive` | `(inductive NAME.{u…} BINDERS TYPE (CTOR TYPE)…)` | an inductive type, each constructor with its full type | `(inductive Id.{u} ((α (Type u))) (Type u) (mk (-> α (Id α))))` (`v3/pins/reader/world.shard`) |
| `structure` | `(structure NAME.{u…} BINDERS (FIELD TYPE)…)` | one constructor `NAME.mk` and a projection `NAME.FIELD` per field | `(structure Span () (lo Nat) (hi Nat) (ok (Nat.le lo hi)))` (`v3/pins/loader/struct_proj/main.shard`) |
| `def` | `(def NAME.{u…} BINDERS TYPE (measure …)? VALUE)` | a definition of the logic; no program | `(def as_bool ((a Tok) (b Tok)) Bool (= a b))` (`v3/pins/loader/derive_eq/main.shard`) |
| `abbrev` | as `def` | a definition unfolded first | `(abbrev two2 () Nat two)` (`v3/pins/reader/world.shard`) |
| `opaque` | `(opaque NAME.{u…} BINDERS TYPE VALUE)` | a constant K checks and never unfolds | `(opaque w_output ((w World)) (List (List Nat)) List.nil)` (`bin_ok`) |
| `theorem` | `(theorem NAME.{u…} BINDERS PROP PROOF)` | a proven statement | `(theorem twice_eq ((n Nat)) (Eq (twice n) (Nat.add n n)) (exact (twice.eq_1 n)))` (`v3/pins/loader/define_basic/main.shard`) |
| `axiom` | `(axiom NAME.{u…} BINDERS TYPE)` | an assumption, only under `(trusts NAME)` | `(axiom exit_output ((code Int) (w World)) (= (w_output (exit code w)) (w_output w)))` (`v3/examples/calc/calc_bin.shard`) |
| `fn` | `(fn NAME BINDERS RET (measure …)? BODY)` | a definition, its equations and a program | `(fn twice ((n Nat)) Nat (+ n n))` (`define_basic`) |
| `extern` | `(extern NAME BINDERS RET)` | a host operation: an opaque constant and a program head | `(extern exit ((code Int) (w World)) World)` (`v3/std/host.shard`) |
| `realize` | `(realize NAME BINDERS RET (measure …)? BODY (equations THM…)?)`, `(realize NAME (view))` | a program for a definition that exists | `(realize Array.toList (view))` (`v3/pins/loader/realize_view`) |
| `derive` | `(derive TYPE CAPABILITY…)` | generated functions for a type | `(derive CNode size)` (`v3/tools/shardfmt/print/cst.shard`) |
| `fulfills` | `(fulfills NAME PROOF)` | the proof of an obligation | `(fulfills skip.dec_1 (by (intro xs acc) (arith)))` (`v3/pins/loader/mutual_three/main.shard`) |
| `bin` | `(bin NAME (entry F) (externs E…) (trusts A…) (requires R…))` | an executable's declaration | `(bin hello (entry main) (externs write_line) (trusts write_line_output) (requires main_output))` (`bin_ok`) |
| `sig`, `requirement` | `(sig type NAME)`, `(sig fn NAME BINDERS RET)`, `(requirement NAME BINDERS PROP)` | the parameters of a view (an interface file `mod.req.shard`) | `(sig fn push ((n Nat) (s Stack)) Stack)` (`v3/pins/loader/view_basic/lib/mod.req.shard`) |

**Binders** are `((x TYPE) …)`. In `def`, `theorem`, `axiom`, `opaque`, `inductive`, `structure`
and inside terms a binder may carry a marker: `(x TYPE implicit)`, `(x TYPE strict)`,
`(x TYPE inst)`. A `fn` binder is `(x TYPE)` only; one whose type is a sort, such as `(a Type)`,
is a type parameter and is implicit at every call: `(fn len ((a Type) (xs (List a))) Nat …)` is
called `(len xs)`. A `type`'s parameters are likewise implicit in its constructors. A function of
no parameters, `(fn sorted_nil () Sorted …)` (`v3/std/init_list.shard`), is cited by its bare name;
`(sorted_nil)` is read the same.
**Universe parameters** are declared on the name, `NAME.{u v}`, and cited the same way. `fn`,
`extern`, `type` and `realize` take none: in their signatures every type constructor is at level 0.

**`type` and `inductive`.** `type` is the data form: its parameters are types and its fields do
not depend on each other. The loader opens a `type`'s constructors for the whole file, so `(Num
3)` is written bare. The type itself is declared where its form stands: a `fn` above it that names
it is a program without a definition (`RUNNABLE fn F why=e_only_type route=e_first`), and a `def`
there is `unknown_constant`. A `type` may name types declared below it: it is declared with
them, where it stands — a type named above its form (pin `type_forward`), and types that name
each other, which are one declaration in K, a block (`type_group`; records among them,
`type_group_records`; a type naming such a pair, `type_chain`). The types of a block take the
same number of parameters (`type_group_params`). `inductive` is the general form (indices,
dependent constructor types, universe parameters) and declares one type. For either, beside the
type and its recursor, the loader generates and has K check `T.casesOn`; for a type without
indices, none of whose constructors has a field whose type names a field before it, `T.C.inj` per constructor with fields — Lean's statement, `∀ {params} {x…} {y…}, C x… =
C y… → x = y ∧ …`, of a type with parameters as of one without (`v3/pins/loader/derive_params`)
—; for a type without parameters or indices also `T.noConfusionType` and `T.noConfusion`; and,
the first time a function recurses structurally over it, `T.below` and `T.brecOn`. Each is an `ACCEPT` record, and each type of a block has its own. A type that names
itself under `List` or another type, or is one of a block, has a recursor with a motive for each
type: a function recursing over it states a `Nat` measure (below, "By measure"), and no
derivation reads a block (`derive_shape`). A `type` exists in programs only — `RUNNABLE type NAME
why=REASON`, and a `def` or `theorem` naming it is `READ-ERROR … unknown_constant` — when a
field names a type that is one, or one that stands below a `use`, a `trusts` or an import, where
what is declared with a type ends (`e_only_type`; pin `type_e_only`); and when the types that
name each other take different numbers of parameters (`block_parameters`; pin
`type_group_arity`).

**`record`** is rewritten, before anything is read, into `(type NAME (CTOR TYPE…))` (CTOR defaults
to `MkNAME`), `(fn NAME.FIELD …)` and `(fn NAME.with_FIELD …)` (the new value first). Two term
forms come with it, for the records of the same file: `(make NAME (FIELD V)…)` — every field once,
any order — and `(with NAME E (FIELD V)…)`. Both also reach a `structure` without parameters.
Refusals are `READ-ERROR`s: `record_form`, `record_make`, `record_with`, and `dependent_update`
when `with` keeps a field whose type mentions an updated one.

**`def`, `theorem`, `axiom`.** A `def` is logical: it never runs. With `(measure (struct x))` or
`(measure M)` it may call itself and is then defined as a `fn` is (below), with its equations,
still without a program (`v3/pins/loader/def_struct/main.shard`); it gets a program from
`realize`. A theorem's PROOF is `(exact TERM)`, `(by STEP…)`, `auto` / `(auto HINT…)` or `sorry`.
`sorry` admits nothing: the record is `PENDING NAME sorry` and a citation of the name is refused
`pending_obligation`. An axiom the file lists under `trusts` is recorded `PARAM NAME axiom`; one
it does not list is refused, `POLICY NAME outside the policy: NAME`.

**`realize`** attaches a program to a definition K already holds. For one of Init's functions
that is the older route ("The naming law"): the list file (`v3/std/init_list.shard`) and the files
beside the ties use it; the library's own list is a module (`v3/std/list`). The
supplied form states the signature (checked against the erasure of the definition's type) and a
body; one theorem per leaf of the body's leading matches, `NAME.realize_N`, states that the
definition equals the body there, proven by `Eq.refl` or by the theorems an `(equations THM…)`
clause names. `(realize NAME (view))` erases the definition's own value. The record is `REALIZE
NAME supplied|view equations=… pending=…`. Refusals (`REFUSE NAME REASON: …`) include
`realize_kind` (not a definition), `realize_signature`, `realize_recursion`, `realize_descent`,
`recursion_structure` (a recursive value has no readable program: supply the body) and
`no_l_meaning` (the body calls a function that has no definition). The program is found by
what stands below the `realize` — a caller above it is `no_realization` —, in every reading
alike, whether the definition is Init's, an imported file's, the file's own
(`v3/pins/readings/realize_own.shard`; the two conversions of `v3/std/list_init.shard`, each
a `def` with its loop attached below it, the equation proven there) or, in a view's
implementation, the view's.

**`fulfills`** has two uses: after a measured function it proves one of its obligations
(`F.dec_N`, below); in the implementation of a view it proves one of the view's `requirement`s.
Naming anything else is a load error that says which: `fulfills_not_obligation`, `fulfills_refused`
(the function was refused above and stated no obligation), `fulfills_outside_impl` (also the
answer when the function stayed a program and stated no obligation, as under `why=measure_type`).

**Names and refused forms.** A declaration may not take a name K already holds, nor a name of Init
under the file's module path, and a `def` and a program-only `fn` may not share a name: `REFUSE
NAME name_taken`. A Lean keyword with no form here (`partial`, `mutual`, `termination_by`,
`noncomputable`, `universe`, `deriving`, `open`, `lemma`, `notation`, …) is `READ-ERROR FILE
lean_form` with the spelling to use; `instance`, `class`, `namespace`, `section`, `variable` are
`reserved_form`; anything else is `unknown_form`. In a view, `extern`, `realize`,
`fulfills`, `bin`, `record` and a `derive` that generates functions are `LOAD-ERROR …
view_form` ("What a view holds"); outside one, `sig` and `requirement` are refused.

## Terms

One term language serves statements, definitions and function bodies. A function body has the
further limits of *Programs* below: a `fun` only as the argument for a function-typed parameter,
no function used as a value.

```
TERM ::= NAME | NAME.{LEVEL…} | @NAME            a variable, else a constant; @ = no binder implicit
       | (TERM TERM…)                            application
       | (fun (BINDER…) TERM) | (forall (BINDER…) TERM) | (exists (BINDER…) TERM) | (-> TERM… TERM)
       | (fun (BINDER…) TYPE TERM)               a lambda that states its result, as a fn does
       | (let ((x TYPE TERM)…) TERM)             sequential; (x TERM) takes the term's type
       | (match TERM (PAT TERM)…)
       | (if TERM TERM TERM) | (dif h TERM TERM TERM)
       | (OP TERM TERM) | (not TERM)
       | (list TERM…) | NUMERAL | "…" | (proj STRUCT i TERM)
       | (hole) | (hole NAME)                    in a fn's body: a value still to be found
       | Prop | Type | (Type LEVEL) | (Sort LEVEL)
PAT   ::= _ | NAME | (CTOR PAT…) | NUMERAL       a NUMERAL only as a whole row
LEVEL ::= NUMERAL | NAME | (succ LEVEL) | (max LEVEL LEVEL) | (imax LEVEL LEVEL)
```

**Names.** A bound name shadows a constant. An unbound name resolves through the file's scope. Two
candidates are `ambiguous_name`, whatever type is expected, unless they are a type and its
own constructor of the same name: the type where a type is expected, the constructor
elsewhere ("How a name resolves"). No candidate is `unknown_constant`. Three places where a name that reaches nothing was
passed over are refusals, so that a name of Lean's library no line opens ("`Init`") cannot
silently change what a file means: a PATTERN's `NAME` that is no constructor without fields is
the pattern's variable only where it is one word — a dotted name there is `pattern_name: X is
no constructor in scope, and a pattern's variable is one word` (`init_pattern_dotted`); a
`let`'s stated type that names nothing is `unknown_type` in the reading of programs, where a
stated type that is merely no program type — a proposition, a type only the checker holds —
states nothing to it (`init_let_type`); and a function of Lean's library that a library gives
a program to (`realize`) is Lean's all the same, cited in full or under an open of `Init`.

**Application, implicit arguments, levels.** A constant's binders marked `implicit` or `inst` are
filled by the elaborator; written arguments go to the explicit binders, left to right. The
unknowns — and the universe levels of a constant cited without `.{…}` — are solved by first-order
unification: the arguments that are a local's bare name first, and with them a lambda that states
its result — its type is written —, then the result type against the
expected type, then the other arguments, numerals last,
so `(List.cons 0 nil)` at `(List Int)` reads `0` as an `Int`. An argument whose parameter's type is
stated over a parameter that was written out is read after that one: in `(lemma (f c) h)`, where
the lemma states `h` about its first parameter, `(f c)` is read before `h`, so `h` may be a
hypothesis about any term that agrees with `(f c)` by computation, and a numeral written for `j` is
read before a hypothesis about `(+ j 1)` (pin `arg_written_first`). The expected type settles the
binders the elaborator fills and never a parameter that was written out: `(keep (bump p) q h)`,
where `keep` concludes `(= (Prod.fst q) (Prod.fst p))`, is about `(bump p)` at a goal about
`(Prod.fst p)` too, and its result meets the goal by computation (pin `arg_written_kept`). A written
argument that the application's other arguments fix to another term is `argument_mismatch`, which
names both (pin `elab_argument`). `@NAME` makes every binder explicit:
`(@List.nil a)`. What the inputs do not determine is refused, never defaulted: `unsolved_implicit`
(write the application with `@`), `unsolved_universe` (write `NAME.{…}`). Too many arguments is
`function_expected`, which names the head as it was resolved — `the head resolved to Add — Init's
declaration; …` where a bare name is Init's and a constructor of the load was meant (pin
`shadowed_head`); infix text such as `(n + 1)` is `infix_form` (write `(+ n 1)`). `Prop` is
`(Sort 0)`, `Type` is `(Sort 1)`, `(Type u)` is `(Sort (succ u))`.

**Instances.** There is no instance search and no `class` or `instance` declaration. An `inst`
binder is filled from a fixed table of Init's instances at `Nat`, `Int`, `Bool` and `List` (the
arithmetic, order, bitwise, `DecidableEq`, `BEq`, `Zero`, `OfNat` and `Append` classes). Anything
else is `instance_needed`: write the application with `@` and the instance (pin `elab_instance`).
The table names Lean's constants by their identity, as the language's own forms do: part of
the dependence on `Init` that remains ("`Init`").

**Literals.** A numeral is a `Nat`. Where an `Int` is expected it is `Int.ofNat n`, a negative one
`Int.negSucc`; a negative numeral anywhere else is `negative_numeral`. `"…"` is the library's
text, `std.string.String` (`LAW.md` §6, 61; "A string literal is the library's text", below); bytes
that are not UTF-8 are `bad_string`. `(list a b …)` is the language's own form, and its cells
are those of the `List` of the file's scope: the library's in a file that opens the list
module — `(use std.list)`, and `(use std.list.List cons nil)` for the bare constructors
(`v3/examples/list/list_main.shard`) —, and Lean's `List`, named by identity with no line to
open it, wherever the scope has no `List` of its own (`init_list_form`). It takes its element
type from its position and needs one (`unsolved_implicit` otherwise), and the position must
expect THAT list: where it expects another — the library's list in a file that does not open
it, a two-constructor type of the file's own — the form is refused, `type_mismatch: a list
literal is the List of the file's scope, …, where … is expected` (`list_form_scope`,
`list_form_own`), and `no_list` where two types answer the name. A type `List` the file
declares itself is in its scope from the file's first form, above its declaration too, as
every head of a file is ("How a name resolves"; `list_form_below`), a type under a dotted
name that the file reaches by an opened prefix of its own among them (`list_form_dotted`).
The cells are so fixed by
the source and its scope, and the three readings build the same ones (`LAW.md` rule 24). A
string literal's bytes do not follow the scope: they are the library's list in every file
(below).
**A string literal is the library's text.** A text is a type of the library's own
(`v3/std/string`, a module behind a view), and `"…"` is that type in every file, in the three
readings of programs and in the Rust reader. A file whose declarations hold a string
literal — a theorem's among them — is read as if it began with an import of `std/string` under
the load's root (or the library's: `import`, "The library's root"), in an implementation
behind a view as in a plain file; a path in an `import` is no literal, and the text module's
own files are never asked. Lean's `String` is no type of a literal: a file that wants one
builds it of Lean's own functions, as the files that tie the library to Lean do
(`v3/std/tie/`). `"abc"` is
`(std.string.String.fromUTF8Nats BYTES EVIDENCE)`: the bytes written, as numbers, a `(List Nat)`, and the evidence
that they are well-formed UTF-8. The list is the LIBRARY's — `std.list.List`, its `nil` and
`cons` — BY IDENTITY, whatever the file's scope makes of `List`, `cons` and `nil`: a type
`List` of the file's own, Lean's `List` opened, or the library's opened
(`v3/pins/readings/own_list_text.shard`, `v3/pins/readings/lean_list_text.shard`, each read
checked and unchecked, the loader's dump the Rust reader's byte for byte: `plain_test.sh`).
The text module's view imports the list's, so the list's type is in every reading that was
given the text module for a literal; where it is not in sight the literal is refused,
`no_list: a string literal's bytes are the library's list, and std.list.List is not in
sight`. A literal registers nothing of Lean's `List` in a reading of programs: a file whose
only list is its literals' cites nothing of it. The evidence K has by evaluating a decision
the view states on the bytes
— `utf8_ascii` where every byte is below 128, `utf8_ok` otherwise —, so a record of what
holds a literal names `std.string.String`, `std.string.String.fromUTF8Nats` and `std.string.utf8_ascii_sound`
(or `utf8_ok_sound`) under `params=` until the load links the module's directory. The text's
bytes are then a run of the library's bytes, the run of those numbers
(`(ByteArray.toNats (String.toUTF8 "abc"))` is the numbers written: the view's
`String.toUTF8_fromUTF8Nats`). Its program
is that function's call at the bytes, the same in the three readings; a binary computes it
once in a run, the evaluators at each evaluation. THE PROGRAM RUNS AS ANY VIEW'S DOES: the
view is given, and the module's implementation is linked by reach where a program that makes
a text leaves the load ("Linked by reach") — `load --run M.main FILE`, with `--std-root v3`
for a root that holds no library; a build; `prove`, where a tactic library holds a literal.
No command names `v3/std/string`.
A literal of 8,188 bytes or more has no checked reading (K's depth; `OPEN.md` §1). `(if (= s "abc") …)` at two texts is the
decision the view registers ("What a view holds"), and a proof about a literal cites the
view's requirements, `(rw String.toUTF8_fromUTF8Nats)`; `reduce` and `rfl` do not compute a
literal's bytes, which stand behind the view (`LAW.md` §6, 64). A file that NAMES the type
writes `(use std.string)` or the full name: the import is given, no name is opened. Example
and what holds it: `v3/examples/string/literal_main.shard` with `v3/examples/string/banner`, `std_test.sh`
and `plain_test.sh`. A module a program makes in memory is given the view the same way,
with the first forms added that hold a literal; and a program that holds a reading — a
module it makes, a file it opens, the check of a directory — is not asked for the text
module, as it is not asked for the base: the session loads it as a build does and reads on
(`v3/examples/prover/module_test.shard`). A file's check under `--proved` writes no record
where the file holds a literal: such a file sees a view (`OPEN.md` §3).

**A character literal is the library's character.** `Char` is a type the string module's
view states in full — `(structure Char () (val Nat) (valid (Char.isScalar val)))`, a Unicode
scalar value with the evidence that it is one (`v3/std/string`; `LAW.md` §6, 66) —, and
`(char "x")` is `(std.string.Char.mk N (std.string.Char.ok_sound N (Eq.refl Bool.true)))`,
N the scalar value of the one character written: K has the evidence by evaluating the
view's decision `Char.ok` on the numeral, so a record of what holds one names
`std.string.Char.ok_sound` under `params=` until the load links the module. Its program is
the constructor at N, the proof field erased, the same in the three readings and to the
Rust reader. A file that holds one holds a string literal token, and is given the module's
view as for any literal; `(use std.string)` opens the names (`Char`, `Char.val`,
`Char.isDigit`). `char` heads this form and nothing else: its one argument is a string
literal of exactly one character, and none, two, bytes that are no UTF-8, a name or two
arguments are `bad_char` (pins `char_literal`, `char_two`, `char_shape`;
`v3/pins/readings/char_lit.shard`). `(Char.val (char "x"))` is 120 by `rfl`; `(if (= c (char
"x")) …)` is the decision the view registers. A character of a number decided where the
program runs is `Char.ofNat?`.

**Coercions.** Three, each inserted where the expected type calls for it: a `Nat` where an `Int`
is expected becomes `(Int.ofNat t)`; a proposition where a `Bool` is expected becomes
`Decidable.decide` with the decision `if` would find; a `Bool` given as an argument where a
proposition is expected (to `Not`, `And`, `iff`, as the condition of `if`) becomes `b = true`. As
a theorem's statement, a binder's type, a side of `->` or the body of a `forall`, a `Bool` is
refused `not_a_type: ?f0 : Bool`: write `(= b true)`. Every other mismatch is `type_mismatch:
expected X, found Y` — an `Int` where a `Nat` is expected included: write a named conversion such
as `(Int.natAbs i)`.

**Operators** are prefix and take their meaning from an operand's type:

| spelling | at `Nat` | at `Int` | at a proposition | at `Bool` |
|---|---|---|---|---|
| `+` `*` | `Nat.add` `Nat.mul` | `Int.add` `Int.mul` | | |
| `-` | `Nat.sub` (stops at 0) | `Int.sub` | | |
| `/` | `Nat.div` | `Int.ediv` | | |
| `mod`, `%` | `Nat.mod` | `Int.emod` | | |
| `band` `bor` `bxor` | `Nat.land` `Nat.lor` `Nat.xor` | the base's `shard.int.land` `lor` `xor` | | |
| `bshl` `bshr` | `Nat.shiftLeft` `Nat.shiftRight` | `Int.shiftLeft` `Int.shiftRight` | | |
| `<` `<=` | `Nat.lt` `Nat.le` | `Int.lt` `Int.le` | | |
| `>` `>=` | `<`, `<=` with the operands swapped | same | | |
| `min` `max` | `Min.min` `Max.max` | same | | |
| `and` `or` | | | `And` `Or` | `Bool.and` `Bool.or` |
| `not`, `iff` | | | `Not`, `Iff` | `Bool.not` |
| `=` `!=` | `Eq`, `Ne` at any type | | | |

The type that decides: for `+ - * / mod %` and the bit-level five, an expected type of `Nat` or
`Int` decides and both operands are read at it, so `(- 1 2)` where an `Int` is expected is
`Int.sub 1 2`, that is −1. Otherwise the first operand's type decides — or the second's when the
first is built from numerals alone, so `(<= 48 c)` is read at `c`'s type. A type with no row is
`no_operator_identity`.

**The bit-level five.** An integer is its two's complement at any size, so `(band -4 -6)` is −8
and `(bxor -1 5)` is −6; at `Nat` the three are Init's. A shift's count is a `Nat` at either
type, and any natural number: `(bshl 1 64)` is 2^64, `(bshr -5 64)` is −1, the right shift
rounding down. An `Int` as the count is `type_mismatch: expected Nat, found Int` — write the
conversion, `(bshr a (Int.natAbs k))`. Init has no `and`, `or`, `xor` on `Int`: those three are
defined by the system itself, in a base every file sees with no import (`shard.int.land`, `lor`,
`xor`: by cases on the integer's two constructors over Init's `Nat.land`, `Nat.lor`, `Nat.xor`;
`v3/ast/base.shard`). A theorem states them through the operators, and K computes them from
the definitions (`(theorem t () (= (band 12 10) 8) (by (decide)))`); like Init's `Nat.land`,
what cites one lists `propext`. No file's module may be named `shard` (`reserved_module`).

No operator is refused at `Nat`: `(- a b)` there is `Nat.sub`, which stops at zero, in the
definition and in its program alike (pin `define_nat_operator`); to go below zero, work at `Int`.
A function that is only a program (`route=e_first`) takes the same entries, from the types its
binders state — and a call's arguments from the callee's binders, wherever in the file the
callee is declared (the signatures of a file's functions are read before its bodies): its operators, `Int.natAbs`, `Int.ofNat`, `Nat.succ`, `Nat.zero`, Init's `Int`
and `Nat` operations written by name, and `and`, `or`, `not` at `Bool`. It reads `=` at `Bool`,
and at a type with one visible derived equality as the call of that decision — the library's text among them, whose view registers its own —; a decision written
by name (`(Nat.decEq a b)`) as its test where an `if` reads it and as `Decidable`'s cell
elsewhere (`v3/pins/readings`).
`/` and `mod` are Init's and total: `7 / 0` is 0 at `Nat` and at `Int`, `7 % 0` is 7 at `Nat`,
`-7 mod 0` is −7 at `Int`, under `--run` and in a binary alike. `min` and `max` are `Min.min` and
`Max.max` at `Nat` and at `Int` (pin `instance_table`).
The spellings `lt`, `le`, `int_eq` are `renamed_primitive` (write `<`, `<=`, `=`), and so are
`ediv` and `tmod` (write `/`, which is `Int.ediv` at `Int`, and `Int.tmod`). Lean's `==`,
`&&`, `||`, `!x`, `∀`, `→`, `≤` and the like are `lean_symbol`, each with its spelling here; a
name ending in `!` (`List.get!`) is `inhabited_default`.

**`if`.** `(if C T F)` takes three kinds of condition: a `Bool`, read as `C = true`; a proposition
whose decision the elaborator knows — `<` and `<=` at `Nat` and `Int`, `=` at `Nat`, `Int`, `Bool`,
and `=` at a type with exactly one visible derived equality (`(derive T eq)`) — at two texts the decision the text module's view registers (`String.decEq`; pin `if_string_eq`), with no row for it by name; a value of an
inductive type with exactly two constructors, the second taking the then-branch (`Yes` of
`(type Dec (No) (Yes))`, `some`, `cons`), under the evaluator and in a native binary alike.
Otherwise: `no_decision` (write `(@ite C DEC T F)`, or derive equality), `ambiguous_decision`,
`if_type` (not two constructors), `private_if` (a view's `sig type`). `(dif h C T F)` takes a
`Bool` or a proposition and binds `h` to the condition's proof in T and to its negation's in F.

**`match`.** The scrutinee's type must be an inductive type without indices. The match takes its
type from its position; where the position gives none it is `match_motive` — bind it: `(let ((r
TYPE (match …))) r)`. Rows are tried in order. A row that matches every value — `_`, or a NAME
that is no field-less constructor of the scrutinee's type — is the last row: with rows after it
the match is `unreachable_arm`, which names the row and, for a name, says that no constructor of
that name is in scope. A misspelt constructor is such a name, and its row would take every value
(pins `match_dead_row`, `match_dead_row_def`, `ev_dead_row`). Patterns:

| pattern | meaning |
|---|---|
| `_` | anything |
| NAME | the scrutinee type's field-less constructor that the scope names — where the scope names constructors of that name and none is the scrutinee type's, the row is `pattern_type` —, and where the scope names none the scrutinee type's own field-less constructor of that name; else a variable. A constructor WITH fields that the scope names, written so, is `pattern_arity` |
| `(CTOR PAT…)` | a constructor on patterns for all its fields, nested to any depth |
| NUMERAL | at `Nat` or `Int`, as a whole row: the rows are read as a chain of `(if (= x K) …)` and must end in a `_` or NAME row |

Not allowed in a `def` or a statement: a numeral under a constructor, a string —
`literal_pattern` (bind the field and compare with `if`). In a `fn` a numeral under a constructor
is not refused: the function is a program without a definition (`RUNNABLE fn F why=no_l_identity
route=e_first`); a string row there is `pattern_literal`. Numeral rows with no closing row —
`match_not_exhaustive: numeral rows cover no type: close the match with a `_` row or a name`;
numeral rows beside constructor rows, or a row after the catch-all — `literal_rows`; a numeral row
at another type — `pattern_type`. A constructor left uncovered — `match_not_exhaustive: a
constructor no row covers: add the case or a `_` row`; a wrong head — `pattern_constructor`; a
wrong field count — `pattern_arity`. In a `fn`, a `Nat` is not matched by its constructors:
`(match n (Nat.zero A) ((Nat.succ k) B))` is `REFUSE F unknown_head: Nat.succ is not a
constructor — …`, though a `def` accepts it; a program takes a `Nat` apart by numeral rows or by
`if`. When the scrutinee is a variable
that the expected type or other variables' types mention, each row is read with its pattern in
the variable's place, so a row can be typed or refuted by its constructor (pin `dependent_match`).

**`hole`.** `(hole)` or `(hole NAME)`, in the body of a `fn`, stands where a value is still to be
found. Nothing is declared for it: the elaborator knows the type the position wants and the names
in scope there, and makes of them a constant under the function's name — `F.NAME`, or `F.hole_K`
for the K-th unnamed hole of `F` — whose parameters are those names in the order they were bound.
The hole reads as that constant applied to the names. The record is `HOLE F.NAME [(x : T)… ⊢
TYPE]`, the names the hole is handed with their types and then its own, as a goal is shown:

```
(fn rev_onto ((xs (List Nat)) (acc (List Nat))) (List Nat)
  (match xs
    (nil (hole at_nil))
    ((cons x r) (hole at_cons))))
;; HOLE main.rev_onto.at_nil [(xs : (List Nat)) (acc : (List Nat)) ⊢ (List Nat)]
;; HOLE main.rev_onto.at_cons [(xs : (List Nat)) (acc : (List Nat)) (x : Nat) (r : (List Nat)) ⊢ (List Nat)]
;; DEFINE main.rev_onto equations=…                          v3/pins/loader/hole/main.shard
```

The constant is what an `extern` is — opaque in the logic, an extern call in the program (see
"`extern` and `opaque`") — so the function loads as it would with the hole filled: it is defined
with its equations, which name the constant, a theorem may speak of `F.NAME`, and nothing can be
proven of the constant's value. A run that reaches a hole stops there. A hole counts as pending on
the `LOAD:` line; a load that reads programs alone (`--unchecked`: a build) refuses the function,
so nothing with a hole in it is built.

**A hole's code.** `find` (see "`find`") searches for the holes a goal reaches and, with
`--write`, stores what it found in the file's sidecar (see "A function's code in the sidecar"). A
load that finds code there for a function's named holes reads the function with the code where
each hole stands, exactly as source written there is read: no constant is made for those holes,
the function is the ordinary one its author would have written — defined, runnable, built —, and
a theorem about it is checked against the body with the code in it. A hole without a name
(`(hole)`) has no entry to stand under: `find` prints its code and writes nothing for it.

What a hole is handed: every name visible where it stands — parameters, a row's pattern
variables, `let`-bound names (the value is what is handed), hypotheses. Not handed: a name that a
later binding of the same name hides; the function's own name and the functions it calls; a
function-typed parameter; a name whose type mentions one of these (pin `hole_names`).

| refusal | cause | what to do |
|---|---|---|
| `hole_type` | the position gives the hole no type: a `match`'s scrutinee, an operator's first operand, an argument that decides an implicit one | bind it with its type: `(let ((x TYPE (hole))) …)` |
| `hole_outside` | a hole in a `def`, a statement, a proof, a signature or a measure | a hole stands in a `fn`'s body; a proof still to be written is `sorry` |
| `hole_proposition` | the hole's type is a proposition | `sorry` is the proof-side form |
| `hole_name` | the name is taken under the function — a second hole of that name, a declared constant — or is one the toolchain makes (`eq_N`, `dec_N`, `match_N`, `lam_N`, `hole_N`) | another name |
| `hole_uninhabited` | no value of the hole's type can be built to stand for it: a type parameter with no name of that type in scope, a type with no closing constructor | hand it a value of the type, or state the function at a plain type |
| `hole_scope` | the hole's type mentions a name the hole is not handed | — |
| `hole_signature` | a name the hole is handed has a type no program holds (see "Erasure, and what has no program") | — |
| `hole_untyped` | the function is read as a program alone (`route=e_first`, `--unchecked`): that reading has no types to give a hole | give the function a signature and body the logic reads |

## From a function to a definition

`(fn NAME BINDERS RET (measure …)? BODY)` is elaborated once, as a term of the logic over its
binders and over a variable standing for its own name. Two things are made from that one term: a
**definition** K checks, with **equations** `NAME.eq_N` as theorems; and a **program**, the term's
erasure (see *Programs*). The record is `DEFINE NAME equations=NAME.eq_1,…`. When only the program
can be made the record is `RUNNABLE fn NAME why=REASON route=ROUTE`; when the function is wrong it
is `REFUSE NAME REASON: MESSAGE` (both are tabled at the end of this section). A function may call
one declared later in the file: it waits, and is defined as soon as its callee is (pin
`define_forward`).

### Recursion

A function that calls itself says why it terminates, by one of two clauses.
**Structural: `(measure (struct x))`**, `x` a binder. Each self-call must pass, in `x`'s position,
a proper part of `x`: a variable bound under a constructor by a `match` on `x`, at any depth. The
other arguments are free (an accumulator may change). The definition is built on `T.brecOn`.

```
(fn sum_acc ((xs (List Nat)) (acc Nat)) Nat
  (measure (struct xs))
  (match xs (List.nil acc) ((List.cons x t) (sum_acc t (+ acc x)))))     ; …/define_basic/main.shard
```

It works on an inductive type whose recursor has one motive and eliminates into `Type`: Init's
`List`, `Option` and the like, and a `type` of the program. It does not work on a *nested* type —
one with a field that applies another type to it, `(type Tree (Leaf Nat) (Node (List Tree)))` —
which gets no definition (`equation_form`, below): use a measure and `(derive Tree size)`.

**By measure: `(measure M)`**, `M` a `Nat` over the binders — for an `Int` argument write
`(Int.natAbs n)` (pin `measure_natabs`); `M` may cite a function that has no program, such as a
derived size. The definition is built on `WellFounded.fix`. Every self-call states an
**obligation** `NAME.dec_N`: the measure at the call's arguments is less than at the parameters.

**In several parts: `(measure A B …)`**, each a `Nat`, at most eight. The parts are compared in
order and the first that differs decides: a call may raise a later part when an earlier one
falls. It is the pair `(Prod.mk A (Prod.mk B …))`, which may be written out, ordered by Init's
`Prod.Lex` over `Nat.lt`; an obligation is then a `Prod.Lex` statement and its proof ends in one
of three steps (pins `measure_parts`, `measure_parts_group`):

```
(fn drain ((k Nat) (xs (List Nat))) Nat
  (measure k (List.length xs))
  (match xs
    (nil (if (< 0 k) (drain (Nat.sub k 1) (cons 1 (cons 2 nil))) 0))   ; k falls, the list grows
    ((cons x r) (+ x (drain k r)))))                                   ; k stays, the list falls
;; drain.dec_2: … (Prod.Lex Nat Nat Nat.lt Nat.lt (Prod.mk Nat Nat k (List.length r))
;;                                                 (Prod.mk Nat Nat k (List.length xs)))
(fulfills drain.dec_1
  (by (intro p hx hk) (apply Prod.Lex.left (exact (Nat.sub_lt hk (Nat.lt_succ_self 0))))))
(fulfills drain.dec_2
  (by (intro p x r h) (rw h) (rw List.length_cons) (apply Prod.Lex.right' (arith) (arith))))
```

| the call | the step | what is left to prove |
|---|---|---|
| the first part falls | `(apply Prod.Lex.left P)` | P: the first parts compared, `a' < a` |
| the first part is the same term on both sides | `(apply Prod.Lex.right P)` | P: the rest compared |
| the first part is equal, or no greater, by arithmetic | `(apply Prod.Lex.right' (arith) P)` | `a' ≤ a` by `arith`; P: the rest compared |

With three parts the rest is such a statement again and the steps nest. K does not evaluate
through a recursive call of a function measured in several parts — `(by rfl)` on a closed call
that recurses fails —: a proof about one cites its equations (`(rw drain.eq_2)`).

```
(fn count ((n Nat) (acc Nat)) Nat (measure n) (if (= n 0) acc (count (Nat.sub n 1) (+ acc 1))))
;; count.dec_1, writing p0 for (proj PProd 0 p): for all p and h : (Not (= p0 0)), (< (- p0 1) p0)
(fulfills count.dec_1
  (exact
    (fun ((p (PProd.{1 1} Nat Nat)) (h (Not (= (proj PProd 0 p) 0))))
      (@Nat.sub_lt (proj PProd 0 p) 1 (Nat.pos_of_ne_zero h) (Nat.zero_lt_succ 0)))))
                                                   ; v3/pins/loader/discharge_measure/main.shard
```

- *Statement.* A `<` at `Nat`, under every variable in scope at the call, outermost first: the
  function's type parameters, each under its own name (pin `measure_type_param`), then the data
  parameters — one stands under its own name, several stand as a single tuple `p :
  PProd …` with components `(proj PProd 0 p)`, `(proj PProd 1 p)`, …; where a later parameter's
  type names an earlier one — evidence about it, `(hk (<= k n))` beside `k` and `n` — the pair
  is `PSigma` over the earlier, `p : (PSigma Nat (fun ((n Nat)) …))`, with components `(proj
  PSigma 0 p)`, `(proj PSigma 1 p)`, so the body uses the evidence and a call hands on evidence
  about its own arguments (pin `measure_evidence`; a group of functions that call each other
  takes no evidence, `OPEN.md` §1) —, then pattern variables and
  `let`s, and the facts the enclosing branches give: under an `if`, `h : C` in the then-branch and
  `h : ¬C` in the else-branch; under a `match` row, `h : scrutinee = pattern`. Left out is what
  states the function's own values: a `let` bound to a recursive call, a `let` computed from one,
  and a fact about either — so a call in the scope of such a `let` has its obligation without it
  (pins `define_let_call`, `mutual_let_call`). A call whose *argument* cites such a `let`, or
  holds a recursive call, is nested recursion and gets no definition: `why=nested_recursion`
  (pin `define_nested`).
- *Numbering.* From 1, in the order the body is walked: arguments left to right, the rows of a
  `match` in order, and for an `if` the condition, the else-branch, then the then-branch. Two calls
  that state the same fact share one obligation. The records: `PARAM NAME.dec_N obligation` for
  each, then `DEFINE NAME equations=… pending=NAME` and `PENDING NAME measure`.
- *What pending means.* The function is defined and can be cited, run and reasoned about. K has
  checked it with each obligation standing as an unproven assumption, and the account is open:
  every `ACCEPT` record of a theorem that rests on the function lists the obligation under
  `axioms=` and `params=`, and every `DEFINE` or `REALIZE` of a caller lists the function under
  `pending=`. A pending obligation does not fail the load.
- *Discharge.* `(fulfills NAME.dec_N PROOF)`, after the function, PROOF as in a `theorem`. K
  checks it as the theorem `NAME.dec_N.proof`; the record is `DISCHARGE NAME.dec_N proved`. Every
  record that named the obligation is rewritten to name what the proof rests on, and once the
  function has no open obligation its `PENDING` line and every `pending=NAME` are removed. A
  proof that rests on the obligation it proves is `REFUSE NAME.dec_N fulfills_cycle`; a second
  discharge is `fulfills_twice`. To read an obligation's statement, give it `(by sorry)`: the
  record `PENDING NAME.dec_N.proof sorry goals=1 […]` shows the goal, and the load goes on. The
  word `sorry` alone prints `PENDING NAME.dec_N.proof sorry`, with no goal.

### A group of functions that call each other

Functions of one file that call each other in a cycle form a *group*. There is no keyword: the
loader finds a group. A function whose callee is not yet declared waits; after each function is
read the loader looks whether a waiting function's wait leads back to itself, reads every waiting
function it reaches with the others standing as variables, and settles the smallest cycle among
them. So a group is defined when its last member has been read, and later forms can cite it.
It is found whatever stands between its members and after them — other functions, one a member
names among them, a type, a `use` (pins `mutual_forward_after`, `mutual_callee_settles`,
`mutual_type_between`, `mutual_use_between`).

A group is compiled into **one** definition by well-founded recursion, on three conditions: every
member has `(measure M)` with `M` a `Nat` over its own binders, or `(measure A B …)` with as many
parts as every other member (pin `measure_parts_group`; a different number is `measure_type`, pin
`measure_parts_uneven`) — `(measure (struct x))` does not count —; no member has a type
parameter; no member's result type mentions its parameters.

```
(fn ping ((n Nat)) Nat (measure n) (if (= n 0) 0 (pong (Nat.sub n 1))))
(fn pong ((n Nat)) Nat (measure n) (if (= n 0) 7 (ping (Nat.sub n 1))))
(fulfills ping.dec_1 (by (intro n h) …))             ; v3/pins/loader/mutual_measure/main.shard
```

For members `f_1 … f_n` in file order the loader generates, all under the *first* member's name:

| name | what it is | record |
|---|---|---|
| `f_1.args` | an inductive type with one constructor per member, `f_1.args.of_K`, whose fields are member K's data binders | `ACCEPT` |
| `f_1.mutual` | the one recursive function, from `f_1.args` to the member's result type | `ACCEPT` |
| `f_1.mutual.eq` | the theorem that unfolds `f_1.mutual` once | `ACCEPT` |
| `f_i` | each member: `f_1.mutual` at its constructor | `DEFINE f_i equations=… pending=…`, `PENDING f_i measure` |
| `f_i.dec_N` | one obligation per call from member `i` to a member, itself included | `PARAM f_i.dec_N obligation` |
| `f_i.eq_N` | the member's equations, calls to members left as calls | `ACCEPT` |

An obligation here compares the *callee's* measure at the arguments with the *caller's* at its
parameters, is numbered in the caller's own count, and is stated over the caller's binders by name
(no tuple). A call that hands its argument on unchanged is paid for by a rank in the measures:
`(measure (+ (+ (len xs) (len xs)) 2))` for the caller against `(+ (+ (len xs) (len xs)) 1)` for
the callee (pin `mutual_three`). Each member lists under `pending=` every member that still has an
open obligation. The members' programs are their own bodies, calling each other directly.

A group that does not meet the conditions is not an error: every member is `RUNNABLE fn … why=…
route=typed` with the reason, and so is everything that calls them.

### `derive`

`(derive TYPE CAPABILITY…)` generates functions for a closed inductive type — no variables in it,
applied to types only, such as `Tok` or `(List Tok)`. The generated functions are source forms the
loader reads at that point as if the file held them, each with its own `DEFINE` record (`size`,
whose functions are `def`s, prints `ACCEPT` records only: one per function and one per equation);
then the procedure is registered: `DERIVE PROC type=T cap=C policy=P fields=…`. `eq` on a type of
two or more constructors registers two, `cap=idx` for `NS.ctorIdx` and then `cap=eq`. NS below is
the type's name with its arguments joined by `_`: `Tok`, `List_Tok`, `Prod_Nat_Tok`.

| capability | generates | used for |
|---|---|---|
| `eq` | `NS.decEq : (a b : T) → Decidable (a = b)` and, for two or more constructors, `NS.ctorIdx` | `(if (= a b) …)` and `=` as a `Bool` at T |
| `(ord structural)` | `NS.compare : T → T → Ordering`: constructors in declaration order, fields left to right; `NS.ctorIdx` | fields of later derivations |
| `render` | `NS.renderOnto : T → List Nat → List Nat` and `NS.render : T → ByteArray`, the value as canonical source text — a run of the library's bytes, `std.bytearray.ByteArray`, made by `std.bytearray.ByteArray.ofNats`. The codes are gathered on Init's list, as the renderers of `Nat`, `Int`, `Bool` and a text are written, and `NS.render` makes the library's list once at the end: `(ByteArray.ofNats (std.list_init.List.ofInit (NS.renderOnto a Init.List.nil)))` | printing; import `v3/std/derive.shard`, which imports the crossing (`v3/std/list_init.shard`) |
| `(eq by F)`, `(ord by F)`, `(render by F)` | nothing: registers the file's own `F` after checking that its type is the capability's | as the generated one |
| `size` | `NS.size : T → Nat`, 1 plus the sizes of the recursive fields, with `NS.size.eq_K` per constructor; for a nested type also one per auxiliary type (`List_T.size`); for types that name each other one per type and per auxiliary type, whichever the form names | measures |

`size` is written alone, `(derive T size)`, and is the only capability that takes a nested type
or one of several types that name each other. For those it is written once: a second form, on
another type of the group, generates names the first declared (`name_taken`).
Its functions are `def`s: they have no program. For the others, a field's procedure is the
built-in one at `Nat` and `Int` (and `Bool` for `eq`), the function itself at a recursive field,
else the one derivation visible at the field's type — so derive the field types first. A
derivation is visible wherever its module is. A view's `sig type` has no constructor to
generate from: its module states the procedure as a `sig fn` and registers it in the view,
`(derive T (eq by F))`, so that every consumer has the entry ("What a view holds"). At a
type a view states in full a consumer derives itself, at an instance where the type takes
parameters — `(derive (Seq Nat) eq)`, by the load's `Seq.cons.inj`
(`v3/pins/loader/view_derive_params`). Refusals
are `REFUSE MODULE.derive REASON: …`:

| reason | cause |
|---|---|
| `derive_type` | not a type here; `Nat` or `Int` (register a procedure with `by`); a proposition; not an inductive type; not closed; an argument that is a value, as in `(Fin 3)` |
| `derive_shape` | an indexed family; a nested type or one of types that name each other (for `eq`, `ord`, `render`); no constructors; a field that is a proof or a type, or whose type depends on an earlier field (supply the procedure with `by`) |
| `derive_field` | a function-valued field; no derivation at a field's type (`derive it first — (derive T CAP)`); two visible |
| `derive_needs` | the generated source cites a constant the file cannot see: import the library file that declares it; for `eq`, a constructor's `C.inj`, which the load generates for its own types where no field's type names a field before it |
| `derive_policy` | bare `ord`, or a policy other than `structural` |
| `derive_duplicate`, `derive_by`, `bad_shape` | derived already; `F` has another type or universe parameters; an unknown capability, or `size` beside others |
| `view_derive` | in a view, a registration for a type the view does not declare |

A generated name that is already declared is `REFUSE NAME name_taken`; a generated function that
was not defined ends the form with `derive_failed`.

### Equations

`NAME.eq_N` are the facts a proof uses to unfold a function: `(rw len.eq_2)`, `(exact (twice.eq_1
n))`. A body with no leading `match` has one, `NAME.eq_1`, stating `NAME binders = BODY`. A body
that begins with a `match` on a parameter (and matches directly inside its rows) has one per leaf
of the case tree, numbered from 1 in constructor order; a catch-all row gives one equation per
constructor it covers. An `if` is not split. Each states `NAME lhs = rhs` with the constructor in
the split parameter's place; its binders are the parameters not split, then the constructor's
fields: `len.eq_2` states `len (List.cons x t) = 1 + len t` and is cited `(len.eq_2 x t)`.

- A structurally recursive function's equation is stated only where K decides it by computation. A
  leaf in which the structural argument is still a variable has no equation and its number is
  skipped; prove that case by `cases`.
- A measured function's and a group member's equations are all stated, proven through
  `WellFounded.fix_eq`; a `match` in them carries its equation, as in the obligations.
- No equations are generated where Init's `Eq` is not visible, nor for a measured function where
  `WellFounded.fix_eq` is not; the `DEFINE` record then shows `equations=` empty.

### When a function is only a program, or refused

`RUNNABLE fn NAME why=REASON route=ROUTE` — the function runs, has no definition, and no theorem
can name it. `route=typed`: the body was elaborated, so its types are checked, and the program is
its erasure; the sentence the definer gave for the reason follows the record, `…route=typed:
SENTENCE`. `route=e_first`: the body could not be read as a term of the logic and was read as a
program.

A `fn` that reads and whose types check always has a program (`LAW.md` rule 25): whatever keeps
it from a definition is a reason on that program, not a refusal. A `fn` that does not read, or
whose types do not check, is refused, and so is one that calls a refused function
(`callee_undeclared`). A `def` that recurses, a template and a supplied `realize` have no program
to be left with: for them the reasons of the definer are refusals.

| `why=` | route | cause | what to do |
|---|---|---|---|
| `callee_runnable` | typed | the body calls a function that is itself only a program | give the callee a definition; this one follows |
| `measure_type` | typed | `(measure M)` and `M` is not a `Nat`, nor a part of `(measure A B …)`; or the members of a group state different numbers of parts | write a `Nat` measure, e.g. `(Int.natAbs n)`; give every member as many parts |
| `group_measure` | typed | a member of a group has no measure, or `(measure (struct x))` | `(measure M)` on every member |
| `group_shape` | typed | a member of a group has a type parameter, or a result type over its parameters | make the members monomorphic and non-dependent |
| `realize_recursion` | typed | the function calls itself and states no measure | add `(measure (struct x))` or `(measure M)` |
| `realize_descent` | typed | a recursive call does not pass a part of the structural parameter, or passes the parameters themselves, or is at other type arguments | pass a pattern variable of a match on the parameter, or use `(measure M)` |
| `equation_form`, `untyped_subterm` | typed | `(measure (struct x))` over a type structural recursion does not work on: a nested type, one that is no inductive type | `(measure (T.size x))` after `(derive T size)` |
| `nested_recursion` | typed | the argument of a recursive call is computed by the recursion itself | pass an argument computed without a recursive call |
| `function_value` | typed | the function's own name is not applied to all its arguments | apply the function fully |
| `definition_refused`, `define_matrix`, `define_depth` | typed | the definer built something K refused, or met a shape it does not handle | a defect of the definer: report it; split a body too deep |
| `no_l_meaning` | e_first | the body calls something whose signature the logic cannot read: an `e_only_type` function, an extern without a constant, such a `sig fn` | give the callee a signature the logic reads |
| `no_l_identity` | e_first | the body uses something with no form in the logic: a numeral under a constructor pattern; a template's instance taken at a view's `sig fn` (`OPEN.md` §1) | bind the field and compare with `if`; pass a function of the file that calls the signature |
| `e_only_type` | e_first | the signature cannot be read: a binder is a program-only `type`, or a `type` declared later in the file | declare the type first |
| `unchecked` | e_first | the load ran under `--unchecked`: no `fn` is checked or defined, and a type error is not refused | load without the flag; a build of the toolchain reads its sources so |

**What is written and erased.** A call writes more than it passes: a proof, a type under `@`,
a value a type is indexed by. Read as a program alone, a call's arguments are sorted by the
head's declared signature — its binders in order, each explicit or implicit, each runtime data
or not — and what is not data is passed over unread. A row of the registry reads as on the
typed route: a constructor is its one runtime argument, a projection its subject, a constructor
pattern its field's pattern. A binder whose type is a proposition is a proof and no parameter
of the program; a type's arguments that are values or propositions (`(Fin n)`) are dropped; a
name a `def` gives a type stands for that type. Two refusals keep this honest:

| reason | when | what to do |
|---|---|---|
| `unwritten_argument` | a binder is implicit *and* runtime data (`BitVec.toNat`'s width): the argument runs and is not written. The elaborator fills it in, so the typed route accepts the call and `--both` reports the function `unread` | write the call with `@` and every argument: `(@BitVec.toNat 8 x)` |
| `unchecked_proof` | in a load that checks, a function that is only a program writes a proof — an argument at a proposition binder, a `let` that binds one. The typed route did not read the body, and this reading passes a proof over: nothing would check it. `absurd` there is `absurd_e_first` for the same reason. (Under `--unchecked` the proof is passed over: the load without the flag checks it) | give the function a reading in the logic; a `dif` reads there as the `if` it is, and its hypothesis can be passed to nothing |

**A function as an argument, read as a program alone.** Nothing of a template's call is found
from the order its arguments are read in. An argument *states* its type when the types its
parts state fix it: a variable its binder's; a call or a constructor its declared result, at
the type arguments its own arguments state; a written operator its first operand's that states
one; an operation written by name (`Int.add`) its own; an `if` or a `match` its first
branch's; a `let` its body's, each variable it binds at the type its binding states, else at
what its value states. A function argument always states one: a named function its
declared signature, a lambda the binders and the result it writes — `(fun ((x Int)) Int (+ x
n))`, as a `fn` states them. A numeral states none (it is a `Nat` or an `Int` by where it
stands), nor does a comparison (a `Bool` where one is expected), nor an expression of those
alone. What states its type fixes the template's type arguments, with the type expected of the
call; every other argument is read at its binder's type so fixed, and where a type argument is
still open it is the type the first such argument, left to right, reads at with nothing
expected (a numeral is a `Nat`). So `(pick (- 1 2) (fun ((y Int)) Int (+ y 1)) x)`, where
`pick` takes `(d a)` and `(f (-> Int a))`, is at `Int` and subtracts as `Int` does, though the
subtraction is written first (`v3/pins/readings/stated.shard`). The call takes the instance
the typed route names. A lambda is lifted
to `CALLER.lam_N`, numbered as the lambdas are met: its leading parameters are the locals its
body names, in order of first occurrence, and its result is the type it states. The name is
the lambda's: a declaration an author gives it — a definition, or a function that is a
program alone — is refused whichever of the two stands first (`name_taken`;
`lambda_name_taken`); a body read a second time finds its own lambda under the name, held to
be that lambda term for term, and nothing else. A constant of
the registry (`Int.add`, bare or applied to its first operand)
and a package constant are shapes by their names. Numeral rows are the tests they are in row
order, and a `let` of several bindings is a `let` in a `let`. A binding that states its type,
`(x TYPE e)`, has its value read at the type and its variable at it, as the elaborator reads
it: `(d Int (- 1 2))` subtracts as `Int` does and `(b Bool (< x y))` is the decision's value;
a type parameter of the function stands for itself there, and in an instance for the
instance's type argument. The type expected of a template's call is kept with the call until
its instance is taken, so a type argument that nothing but that type fixes — `(mk f x)` where
a `(List Int)` is expected and no argument is at the type parameter — names the instance the
typed route names. So a function that is only a
program passes a function too: its lambdas are `RUNNABLE fn CALLER.lam_N`, and its instance has
no equations.

**A lambda's result.** In the body of a `fn` or a `realize`, a lambda that is a function at run
time — a binder of it is data, and so is its body — states its result: without it the function
is refused, `lambda_result: a lambda passed as a function states its result type, as a fn
does: (fun ((x TYPE)…) RESULT E)`, by the load that checks and by the reading of programs
alone (`v3/pins/readings/stated_short.shard`). The elaborator checks the body at the result
written. Elsewhere the result may be left out, and what is written is checked the same: in a
statement, a proof, a `def` — a recursive one too: it is no program —; and a lambda that binds
a proof — a `dite`'s branch — or whose body is a proposition or a type states none anywhere.
A proof or a type that a function's body writes is no program either: a lambda inside an
argument at a proposition or at a sort — `(Decidable.isTrue (congrArg (fun ((t Nat)) (+ t 1))
h))` —, or inside a `let`'s binding at one, states none, and the reading of programs alone
passes such an argument over unread. A `derive`'s functions write such proofs.

**An instance read from its template's source.** Where the typed route reads the template —
every load that checks — an instance's program is the erasure of the template's elaborated
body. Where nothing elaborates — `--unchecked`, and the Rust bootstrap's reader always — the
instance is read from the template's form: its binders, result, measure and body as the `fn`
they are, each `(T Type)` binder at the instance's type argument and each function-typed binder
standing for its shape. A call `(f a…)` of such a binder reads as the call `(G c… a…)` of the
shape's function G at the instance's captured parameters and then the arguments; `f` passed on
to a template reads as G applied to those parameters, a shape of the inner call. The captured
values are the instance's leading parameters, shape by shape, and the template's data binders
follow; the body's names are read in the scope the template was declared in, and the instances
it takes in turn are named in the taker's module. The two programs are one text, or the
instance is refused and its taker with it ("One function, one program"); `--both` prints the
comparison (`BOTH INSTANCE-NAME same`).

| not read from source | what to do |
|---|---|
| a package — a structure of functions passed to a template (`fold_m IntAdd xs`): its fields are read off the constant's value by K's reduction, which the source does not write. Under `--unchecked` the template's body is refused at the field (`no_realization: … Monoid.mk`) and its callers after it | load without the flag; a toolchain source passes functions |

| not read | the typed route | what to do |
|---|---|---|
| a package's field applied at its constant outside a template, `(Monoid.op IntAdd x y)`: `function_value` | unfolds the constant and calls the field | call the function the field holds by its name, or pass the package to a template |
| a lambda of fewer binders than its parameter's arity, `(fun ((a Int)) (-> Int Int) (Int.add a))` for a function of two: `function_value` — a function is no result | supplies the missing binders | write every binder |

The load that checks reads a call's arguments in an order of its own ("Application, implicit
arguments, levels") and can refuse a call this reading gives a program: an argument that states
no type, standing before the *data* argument that fixes its type — `(both (- 1 2) (g x) f)` is
`type_mismatch: expected Nat, found Int` there (`OPEN.md` §1). Write the argument so that it
states its type — the operation by its name, `(Int.sub 1 2)`, or a `let` that binds it at its
type first, `(let ((d Int (- 1 2))) (both d (g x) f))`. Before a lambda that states its
result, or a named function, the load that checks reads it too.

A lambda whose proof or type argument names a local that its program does not is read by both
and differently: the typed route captures the local, this reading does not see it (`OPEN.md`
§1).

`RUNNABLE extern NAME` is the ordinary record of an extern; `RUNNABLE extern NAME why=REASON` is
an extern that got no constant, and `RUNNABLE type NAME why=REASON` a program-only type
(`e_only_type`, `block_parameters`: above, "`type` and `inductive`").

`REFUSE NAME REASON: MESSAGE` — nothing is declared. The definer's reasons, with the sentence each
carries. On a `fn` they are the reason of a program (`RUNNABLE fn NAME why=REASON route=typed:
MESSAGE`, above), all but `bad_measure`, `name_taken`, `define_loop` and `callee_undeclared`,
which refuse it; on a `def` that recurses, a template and a supplied `realize` each is a refusal:

| reason | message | what to do |
|---|---|---|
| `realize_recursion` | `NAME calls itself without a measure` | add `(measure (struct x))` or `(measure M)` |
| `realize_descent` | `NAME: a recursive call does not pass a proper subterm of the structural parameter — ARG` | pass a pattern variable of a match on the parameter, or use `(measure M)` |
| `realize_descent` | `NAME calls itself on its own parameters — no measure decreases` | change an argument |
| `realize_descent` | `NAME: a recursive call at other type arguments (polymorphic recursion)` | keep the type arguments |
| `bad_measure` | `X is not a parameter` | `(struct x)` names a binder |
| `untyped_subterm` | `the structural parameter's type is not an inductive type` | use `(measure M)` |
| `equation_form` | `T: a nested inductive's recursor has a motive per auxiliary type, and structural recursion takes one — write a Nat measure: (derive TYPE size) gives a size to measure by`; `T eliminates into Prop only`; `T has no recursor` | `(measure (T.size x))` after `(derive T size)` |
| `function_value` | `NAME: its own name is not applied to its structural argument (no function values)`; `… not applied to all its arguments …`; `the function's own name in a type` | apply the function fully |
| `nested_recursion` | `NAME: the argument of a recursive call is computed by the recursion itself — it cites X, a let bound to the result of a recursive call`; `… — a recursive call stands inside it` | pass an argument computed without a recursive call; nested recursion gets no definition |
| `definition_refused` | `NAME: K refused the definition (WHY)`; for a group also `… the group's argument type`, `… the group's fixpoint`, `… the fixpoint's unfolding` | a defect of the definer: report it |
| `define_matrix`, `define_depth`, `define_loop` | internal shapes; `a body too deep`; `the auxiliaries did not settle` | split the function; report |
| `name_taken` | `NAME is an admitted constant: realize it, or declare another name` | rename, or `realize` |
| `callee_undeclared` | `G: a function of this file that has no declaration — it was refused, so this one does not read` | mend the refusal of `G` above; every function that calls this one is refused the same way |

Two more families refuse a `fn`: any refusal of the elaborator on the signature, the measure or
the body (*Terms*) — `type_mismatch`, `match_not_exhaustive`, `unsolved_implicit`, … — and any
refusal of the erasure (*Programs*) — `function_value`, `erased_in_runtime`,
`recursion_structure`, `noncomputable`. When a body falls to `route=e_first` and is refused there
too, the record carries both: `REFUSE NAME REASON: MESSAGE — read E-first after the typed route's
REASON2: MESSAGE2`. A group without a definition gives every member the same reason.

## Programs

### What a program is

The program of a load is a list of declarations under their full names: an *inductive* (from a
`type`, or an Init type on first use) with its constructors' runtime field types; a *function*
(from a `fn`, a `realize`, an instance of a template, a lifted `fun`) with parameter types, result
type, recursion clause and body; an *extern*, a signature the host performs; and a view's `sig fn`
or `sig type`, linked to the implementation's function or type. A body is built from ten term
forms: a variable, a literal, a constructor applied to its fields, a call of a function, a
primitive operation, an extern call, `match`, sequential `let`, `if`, and *absurd* (a row proven
unreachable). Every call is saturated and its head is known at load time. Values are constructor
cells, unbounded integers and symbols: `Nat` and `Int` are both the unbounded integer. `if` takes
the then-branch when the condition's value is the *second* constructor of its type (`Bool.true`,
`Decidable.isTrue`).

A program is run from an entry with `load.shard … --run MODULE.FN FILE -- ARG…`; the
implementation behind each view the entry reaches is linked by the loader itself ("Linked by
reach"). A run ends with
the program's own exit, or `RUN: out of fuel in F` (exit 3), `RUN: stuck REASON in F` (4), `RUN:
link …` (5), `RUN: argument N …` (6); a failed load exits 2 and nothing runs.

### Erasure, and what has no program

The program of a `fn` is the erasure of its elaborated body. Erased, leaving nothing at run time:
types and type arguments; proofs — any term whose type is a proposition, a binder that is one, a
`let` that binds one; universe levels. Kept: constructors and calls at their runtime arguments.
Rewritten: a generated matcher becomes a `match` on its rows; `ite` and `dite` become `if` on the
decision; a case analysis of a two-constructor type that ignores the fields becomes `if`; an
operator becomes its primitive; a string literal is the call of the text module's function at its bytes (`String.fromUTF8Nats`), cells of the library's list; Init's `absurd` becomes
*absurd*. Some Init structures are represented by their one runtime field and have no cell of
their own: `Fin`, `Subtype`, `BitVec`, `UInt8`, `UInt32`, `Char`, `Array`, `ByteArray`, `String`
— Lean's, each of them: the library's own types of those names (`v3/std/string`, `v3/std/uint`,
`v3/std/bytearray`) are structures of its files, and a value of one is a cell.

A type can appear in a program when it is `Nat`, `Int`, one of those structures, a view's `sig
type`, a type parameter, or an inductive type with no indices, not a proposition, whose parameters
are types or propositions and whose fields are such types or propositions. A `structure` of a
file is such a type where its fields are: its constructor `NAME.mk` holds the fields that are
data, a projection `NAME.FIELD` is the field's variable under a match, and a field that is a
proof — `(ok (Nat.le lo hi))`, or a predicate the file declares by `inductive` — is erased
(`v3/pins/readings/structure.shard`, in the load that checks, the reading of programs alone
and the Rust bootstrap's reader, which reads a structure off its form: `KERNEL.md`, "The two
engines").

**What has no program:** a `def`, a `theorem`, an `axiom`, an `opaque` constant, a derived `size`,
and every function of Init that is neither a primitive nor given a body by a `realize`. A measure
may cite one freely:
a measure is never run. A function body that calls one in a runtime position cannot be erased:
`no_realization: NAME: no realization attached — realize it first, or import the file that does`. The body is then read
as a program, where the constant has no program either, and the record states the one refusal.
`v3/std/init_list.shard` realizes Init's list functions: import it. That is the older route ("The naming law"), on which every list of Init's runs; the functions of the library's own list (`v3/std/list`) are that module's, and need no `realize`. Lean's text functions are realized by the two files beside the tie of the library's text to Lean's (`v3/std/tie/init_string.shard`, those that build a text; `v3/std/tie/init_utf8.shard`, those that decode one), which no program of the tree imports: a program's text is the library's (`v3/std/string`), and Init's functions that cut a text (`Init.String.startsWith`, `drop`, `split`) are realized nowhere — the module has its own (`String.startsWith`, `String.drop?`, `String.splitOn`). `Classical.choice`, `Acc.rec` and the `Quot` primitives in a runtime
position are `noncomputable`; a recursor, `T.brecOn` or `T.below` of an inductive type, or
`WellFounded.fix`, written in a body is `recursion_structure` — the generated constants, never a
function that only bears such a name (pin `fn_named_below`); a type or a proof in a runtime
position is `erased_in_runtime`.

### One function, one program

A program is read twice (`LAW.md` rule 24): by the load that checks, as the erasure of the
elaborated body, and with no elaborator — by a build's load (`--unchecked`) and by the Rust
bootstrap's reader —, from the source and the types its binders state. The second reading
finds a value's type "as far as the declarations determine it", which is less than the
checker finds: a type parameter is fixed by the first argument that reaches it, a
constructor's parameter that nothing fixes stays open, an `if` is typed by its first branch.
Where the two then decide otherwise — which constructor a pattern's name is, where the
scope names none; which type an operator is at; which registered decision `=` calls; whether
a word is an operator or a function of the file — one accepted file would be two programs,
and a theorem of the one would say nothing of what a build runs.

EVERY LOAD THAT CHECKS MAKES BOTH READINGS AND REFUSES A FUNCTION THEY DIFFER ON. Before a
root is checked it is read as a build reads it: the whole root, from a fresh start, every
function a program alone, by the code a load under `--unchecked` runs. Then the root is
checked, and each function the typed route is about to admit — a `fn`, an instance of a
template, a supplied `realize`, each member of a group of functions that call each other,
and each lambda lifted out of one of them — is compared, as the text `--dump` prints, with
the function of its name in that first reading. Two texts are

```
REFUSE F readings_differ: typed: fn F … | plain: fn F … — …
```

and the function has no definition and no program; what calls it waits on it as on any
refused function. The record shows both programs. What to write is what decides, in full: a
constructor with its type (`Opt.Yes`, `Tok.TPlus`), an operation by its name (`Nat.sub`), a
comparison that is a value as `(if TEST true false)`, a `let` that states its type, the
operand that states its type first (pins `v3/pins/loader/readings_pattern`,
`readings_operator`, `readings_decision`, `readings_word`, `readings_lambda`,
`readings_group`).

The program compared with is the one a build READS, where the function stands, and not the
form read again wherever the checker comes to it. The checker reads a function that calls
one below it after that one, with everything the file declared in between; a build reads
it in place, with the signatures of the functions below read ahead — before the file's
first declaration, and again after each form that declares a type. So a function above the
helper it calls is one program where the helper's signature is over types declared above
the function (`readings_below`), and is refused where a type of that signature, or a `use`
line its patterns turn on, stands BETWEEN the two (`readings_between`,
`readings_use_between`): move the declaration or the line above the function. So too
where the `use` line that opens a type of the helper's signature stands below the file's
first declaration, even above both functions: the signatures are not read again after a
`use` line, and the lines a file's signatures turn on stand at its head. A function
the load that checks itself reads as a program alone is held to the build's reading the
same way. A directory checked on its own — an implementation linked by reach, a kept check
— is read so first too; only what a load reads outside any root — a module a program makes
in memory, a file a program opens through the toolchain's view — is compared where it
stands.

The comparison is of texts: two programs that compute the same are refused too — a
comparison handed to `Bool.not` is the decision's value to the one reading and the test
itself to the other (`readings_not`; `OPEN.md` §1). It holds the loader's two readings to
each other and not the Rust reader's to either: that reader is held to the loader on the
toolchain's own sources and on the fixtures (`KERNEL.md`, "The two engines"; what it still
reads otherwise, `OPEN.md` §1). And a function the build's reading does not hold at all — a
call that hands evidence to a function of the load, a runtime argument the elaborator fills
in, a pattern's head that two visible constructors answer — is no difference: it is a
program of the load that checks alone, and a build refuses it where it meets it. Nor is a
function compared whose name the load already holds another declaration under: that is
`name_taken` ("The naming law"), which names the cause. `--both`
prints the comparison of every function admitted (`BOTH` records, "The records"). The cost
is one reading of programs of each root beside its check.

### Functions as arguments: templates

A program has no function values. A `fn` (or a supplied `realize`) with a function-typed binder is
a **template**: it is defined in the logic like any function — `TEMPLATE NAME static=f
equations=…` — and has no program of its own. Each call of it takes an **instance**, a separate
function specialised to the *shape* of each function argument:

| argument written | shape | example |
|---|---|---|
| a function's name | that function | `main.inc/0` |
| a named function applied to some of its arguments | that function and the count of arguments given | `main.addk/1` |
| `(fun (…) RESULT …)` | the lambda, lifted to a function `CALLER.lam_N` whose leading parameters are the variables it uses and whose result is the type it states | `main.add_off.lam_1/1` |
| a parameter of the enclosing template, passed on | the shape the enclosing instance was given | |

```
(fn twice ((f (-> Int Int)) (x Int)) Int (f (f x)))
(fn add_off ((off Int) (x Int)) Int (twice (fun ((y Int)) Int (+ y off)) x))
;; TEMPLATE main.twice static=f …    DEFINE main.add_off.lam_1 equations=
;; INSTANCE main.main_twice.of.main_add_off_lam_1_1 of=main.twice shapes=main.add_off.lam_1/1 …
                                                    ; v3/pins/loader/template_lift/main.shard
```

The values a shape captures are passed at run time and are not part of the instance's name, so
`(addk 3)` and `(addk k)` share one instance. In the logic an instance is the template applied: a
theorem about the template applies to it, and it carries the template's equations. A `structure`
with a function-typed field is a *package*: a constant of it (a `def`) is passed like a function's
name and its fields are resolved in the instance (pin `template_package`).

A template may stand in a view, stated in full: a consumer's call takes its instance from
the view's text, in the consumer's own module ("What a view holds"; the library's `List.map`,
`v3/std/list`). An instance taken directly at a view's SIGNATURE — `(List.map String.ofNat
ns)` — is a program without a definition (`RUNNABLE … why=no_l_identity`): name the signature
in a function of the file, `(fn digits ((n Nat)) String (String.ofNat n))`, and pass that
(`OPEN.md` §1; `v3/examples/list/list_main.shard`).

A lambda passed so states its result after its binders, as a `fn` does (`lambda_result` without
it: "A lambda's result", above).

Refused, each `function_value` unless noted: a `fun` anywhere but as such an argument (a `let`, a
field, a result); a function-typed parameter used other than by calling it at its full arity or
passing it on; a template called with fewer arguments; a template calling itself at other shapes
or type arguments (`realize_descent`); more than 1,024 instances of one template in a load, or
`--instance-budget N` (`specialization_budget`).

### `World` and the use check

This section, "`extern` and `opaque`", "`bin`", "Effect traces" and "Host calls" describe THE
OLDER PATH for effects: the seven host calls (`extern`s of `v3/std/host.shard`), the axioms
about them and the `bin` form. The toolchain's own programs, `calc` and `shardfmt` still stand
on it; it is frozen — no host function is added, no contract is added on axioms — and it goes
in an arc of its own (`LAW.md` rule 10 and §6, 70). A program is to reach the outside through
the kernel's view at the level of system calls (`v3/os/world`), with the platform's functions
ordinary libraries over it (`v3/os/write.shard`, `read.shard`, `whole.shard`): what a call
does there is a law proven of the machine's model, with no axiom, and the compiled programs
(`v3/compile/examples`) stand on it today (`v3/os/README.md`, `COMPILE.md`). An engine does
not yet run a program on the kernel's view: that the host becomes a second implementation of
the view is the direction, and is not designed. What becomes of the `extern` form, of `bin`
and of the check below is decided in that arc.

Effects go through a token. A **World type** is the type of the last parameter of an `extern`,
when that type is declared by a module (`std.host.World`, or a program's own `(type World (World
Nat))`). A value of a World type is a *token*; a value whose type contains a World type — a pair
with one, a `type` with such a field — is a *box*, and so is one whose type has a field that
is a box's: the types that box are the least such set over all the program's types, however
long the chain from a type down to the World (`v3/pins/loader/thread_carrier_chain`).

The rule: **along every path through a function's program, each token and each box is used at most
once.** It is checked on the erased program, for every function that has a World type in its
signature or calls an extern, and recorded `THREAD NAME ok` or `THREAD NAME REASON: DETAIL`.

- An `extern` uses its World argument and yields a fresh token (its result, or the one inside the
  pair it returns). A call uses a token passed where the callee's parameter is a World type, and
  a box passed where the parameter's type contains one; its result is fresh. An extern whose
  last parameter is no World type is an effect this check does not see — the host performs an
  extern by its name, whatever its type says —, and a `bin` refuses one in its roster
  (`extern_no_world`, below).
- Building a constructor around tokens uses them and yields a box. Matching a box uses the box and
  yields its fields fresh — so unwrapping one pair twice is a second use.
- The arms of a `match` and the branches of an `if` are separate paths. `let` is sequential; a
  `let` of a variable is another name for the same token.
- Returning a token is a use. Leaving one unused is allowed. A reference inside a proof does not
  count: proofs are erased before the check.

| verdict | cause |
|---|---|
| `world_twice` | a second use: `parameter 2 used twice: std.host.write_line, std.host.write_line` |
| `world_forged` | a World built by its constructor: `the token comes from the entry` |
| `world_unsupported` | ownership the check cannot follow: a token at a parameter that is not a World type (a type parameter included), at a primitive, as an `if` condition, `the World itself matched`, passed to a function the program lacks |

A verdict other than `ok` is a report on its own; it fails the load when the function is in the
closure of a `bin`.

### `extern` and `opaque`

The host's externs are the older path ("`World` and the use check"); a program is to reach
the outside through the kernel's view (`v3/os/world`). The `extern` form has other users — a
hole's constant, a function `find` is to find, the search's tasks —, and what becomes of it is
decided with that path.

`(extern NAME BINDERS RET)` declares an operation the host performs. In a program it is an extern
call. In the logic it is an *opaque* constant of the declared type: K never unfolds it and it has
no equations, so a function that calls it is defined as usual and theorems can speak about the
call. Records: `ACCEPT NAME …` then `RUNNABLE extern NAME`. The constant needs a value to exist;
the loader builds one from the result type (for an inductive type, the first constructor whose
fields can all be built). A type with none — a proposition, a sort — is `extern_uninhabited`; that
extern, and one whose signature the logic cannot read, get no
constant, and their callers are programs only (`no_l_meaning`). The host's operations are declared
in `v3/std/host.shard`: `get_args`, `read_file`, `read_range`, `write`, `write_line`,
`write_file`, `exit` ("Host calls").

`(opaque NAME BINDERS TYPE VALUE)` is the logic's own form of the same idea: VALUE shows the type
is inhabited and is never looked at again; there is no program. Its use on the older path is to
name what can be observed of a World — `(opaque w_output ((w World)) (List (List Nat))
List.nil)` — with axioms stating what each extern does to it.

### `bin`

The form of the older path ("`World` and the use check"), which `calc`, `shardfmt` and the
pins hold: no contract is added on axioms about host calls. A proven executable is made by a
project's own build program over the compile system's libraries, from a claim over the
kernel's view (`v3/os/world`; `COMPILE.md`), and no build reads a `bin` form.

`(bin NAME (entry F) (externs E…) (trusts A…) (requires R…))` declares an executable; `entry` is
required and appears once. The form is checked at the end of its file:

| check | failure line |
|---|---|
| F is one `fn` in scope, its last parameter a World type, every other parameter `Int`, `Nat`, `(List Nat)` or `(List Int)` | `BAD-BIN NAME bad_entry: F does not take a World last`; `BAD-BIN NAME bad_entry: parameter N has the type T, which no command-line argument supplies (one supplies Int, Nat, (List Nat) or (List Int))` |
| every name under `externs` is an extern in scope | `BAD-BIN NAME extern_undeclared: …` |
| the walk of what F reaches comes to its end | `BAD-BIN NAME closure_unwalked: the walk of the entry's closure gave out before it was whole: nothing of the bin is checked` |
| every extern under `externs` takes a World type as its last parameter | `BAD-BIN NAME extern_no_world: X takes no World as its last parameter: the host performs it, and an effect is threaded` |
| every extern called by a function reachable from F is listed | `BAD-BIN NAME extern_outside: X is called in G and is not in the roster` |
| every name under `requires` is an accepted theorem | pending (`sorry`): `UNMET R`; unknown: `BAD-BIN NAME unknown_requirement: …` |
| every name under `trusts` is an axiom in scope | `BAD-BIN NAME unknown_trust: …` |
| the requirements and the reachable functions' definitions rest only on Init's three standard axioms, the load's parameters (a view's; a pending obligation) and the listed axioms | `BAD-BIN NAME untrusted: D rests on A, which the bin does not trust` |
| every reachable function is `THREAD … ok` | `UNTHREADED G REASON: DETAIL` |

"Reachable" is through the functions of the table the file is read against, where a function
of a directory module is its view's `sig fn` and has no body: the check stops there. An extern
that only a view's implementation calls is outside the roster's check, and that
implementation's use of the World and the axioms its definitions rest on are outside the last
two (`OPEN.md` §1). The walk takes each function once, so the count of the table's
declarations bounds it, and a program of any size is walked whole. Where it gives out all the
same the bin is refused `closure_unwalked` and that line stands alone, with no `BIN` record:
a closure not walked whole is checked in no part.

An extern of the roster takes the World last. The host performs an extern by its name,
whatever its type says, so the call of one is an effect; declared with no World it is a pure
function to the logic and to the use check, which a program may call twice while its
requirement is proven of one call (`v3/pins/loader/bin_extern_no_world`).

The record is `BIN NAME entry F externs N trusts N requires MET/TOTAL`, for example `BIN main.hello
entry main.main externs 1 trusts 1 requires 1/1`. Every failure line is an error: the load fails.
A requirement is a theorem about the entry, usually about an opaque observable of the World the
entry returns. By practice the `bin` and its requirements stand in a file of their own beside the
program (`v3/examples/calc/calc_bin.shard`), so importing the program does not run these checks.
`v3/build.sh` never reads a `bin` form: it compiles the `main` of the file it is given, so a
binary is the program a contract speaks of only when it is built from the file that declares the
contract's entry. An entry with parameters before the World passes the first check and is refused
by the build of a native binary ("As a native binary").

### Effect traces

`--run … --trace FILE` writes one line per host call, in order: the extern's short name, its
arguments as the host saw them, and the answer where it carries data — `get_args "a" "b"`,
`read_file "p" -> none` or `-> (some "…")`, `read_range "p" 0 12 -> (some "…")`, `write "…"`,
`write_line "…"`, `write_file "p" "…" -> true`, `exit 3`. Bytes are quoted with `\"`, `\\`,
`\n`, `\t`, `\r`, and `\xHH` for any other byte outside 32–126. A model of the program can
produce the same lines; `v3/kernel/test/bin_test.sh` compares the two files byte for byte.

## Running a program

A *program* is what a clean load yields: the `fn`, `type` and `extern` declarations of the loaded
files, every name resolved. An *entry* is a `fn` whose last parameter is the World (the token
that orders effects) and whose result is the World. The evaluator `ev` (`v3/meta/ev.shard`) is
the definition of "run". A program runs under it from the command line, or as a native binary,
which is held to `ev` by tests.

In both, a program's effects are the host calls, the older path ("`World` and the use
check"): an engine does not yet run a program on the kernel's view (`v3/os/world`). And the
native binary of this section is made by `v3/build.sh`, the unproven interim chain through C:
a proven executable is made by a project's own build program over the compile system's
libraries (`COMPILE.md`).

### Under the evaluator: the loader's `--run`

```sh
read EXPORT INDEX < <(v3/kernel/test/init_index.sh)      # the Init export and its index
rust_bootstrap/target/release/eval direct v3/tools/load.shard --root v3 \
  --init $EXPORT --init-index $INDEX \
  --run examples.path.path_main.main v3/examples/path/path_main.shard -- 2
```

This loads the file, then runs `(fn main ((i Nat) (w World)) World …)` and prints `4`
(`v3/kernel/test/path_test.sh`). `v3/bin/load ARGS…` is the same command on the compiled loader.
The two differ at one edge: an integer past 2^3840 — in a run, or in a theorem K evaluates that
far — ends the compiled loader with `rt trap: bignum too large (exceeds 2^3840)`, exit 3, where
the loader on the bootstrap goes on. Nothing is printed but the program's own output.

| option | meaning |
|---|---|
| `--run MODULE.FN` | the entry, by its full name |
| `-- ARG…` | the entry's arguments; the whole list is also what `get_args` answers |
| `--fuel N` | one unit is spent each time a function is entered; default 1,000,000,000,000 |
| `--trace FILE` | one line per host call is written to FILE: `write_line "3"`, `read_file "p" -> none` |
| `--lowered` | run the back end's restricted form of the program in its place (a test of the lowering). The whole program is lowered, as an emit lowers it, and linked as an emit is: every view a function of the program calls, where a run links what its entry reaches |

The parameters before the World are read from the arguments in order and validated before the
program starts: `Int` (`-7`), `Nat` (`7`), and the byte-list types — `(List Nat)`,
`(List Int)` — which take the argument's bytes.
An entry with the World alone takes any arguments and reads them through `get_args`.

| exit | line printed | meaning |
|---|---|---|
| 0 | — | the entry returned |
| CODE | — | the program called `exit CODE` |
| 2 | the load's records, then `LOAD: …` | the load failed; nothing ran |
| 3 | `RUN: out of fuel in F`, `RUN: exhausted nat_size in F` | fuel, or a `Nat` result or a left shift's past 2^27 bytes (`nat_count`: a shift or power count past 32 bits; `host_calls`: the 10^18 host calls one run may make are spent, and the next is not made) |
| 4 | `RUN: stuck REASON in F` | `no_arm` (no match arm), `guard` (a primitive outside its domain: `bshl` or `bshr` by a negative count, which a function nothing type-checks can pass; `/` and `mod` are Init's and total, and a shift is computed at a count of 64 and more), `if_tag`, `extern` (an extern the host cannot perform at its declared types), `unlinked` (a `sig fn` whose implementation was not loaded), `unreachable` |
| 5 | `RUN: link REASON: TEXT` | the entry cannot be prepared: `unknown_head`, `unlinked`, `bad_entry` (no World last; a parameter type no argument supplies), `preconditioned`, `lowering` |
| 6 | `RUN: argument N REASON: TEXT` | `argument_count`, `not_an_int`, `not_a_nat`; e.g. `RUN: argument 1 not_a_nat: x` |

`preconditioned` refuses an entry whose arguments cannot be validated in full: a parameter that is
evidence (`(h (Nat.lt n 10))` in `guarded`, `v3/pins/loader/handle_door/main.shard`), a
constructor with a proposition field, a type parameter, `Fin`, `BitVec` or `Subtype`.

### As a native binary

`v3/build.sh` is the unproven interim chain through C: a proven executable is made by a
project's own build program over the compile system's libraries (`COMPILE.md`).

```sh
v3/build.sh v3/examples/calc/calc_main.shard /tmp/calc --root v3     # needs a current Init index
/tmp/calc "1+2" "10 - 3"
```

The binary starts at `main` of the root file's module, called on the World alone; its command-line
arguments arrive through `get_args`. A `main` with parameters before the World is a `--run` entry
only: the emit refuses it (`EMIT: MODULE.main takes N parameters: a binary's main takes the World
alone (a main with parameters before the World runs under the loader's --run only)`), and
`v3/build.sh` prints `FAIL: NAME: the emit (exit 2)` with that line. The other refusals of the emit
are listed under "The back end" in KERNEL.md: among them a constructor of more than 125 fields, and
a constructor named `True`, `False`, `Nil`, `Cons`, `None`, `Some`, `Pair` or `World` at another
place in its type than the runtime's cell of that name (`True`, `Cons`, `Some` second; the others
not second). There is no fuel. Exit status: 0 when `main` returns, the program's `exit` code, 3 on a
runtime trap (`rt trap: MESSAGE` on standard error; the traps are listed under "The back end" in
KERNEL.md). With `SHARD_STATS=1` the binary prints call, allocation and collection counts to
standard error.

Wherever the output path is, the build also writes its log to `v3/bin/NAME.build.log` and the
generated C to `v3/bin/emit/NAME/`, NAME being the output path's last component. On a C compiler
failure the console shows `FAIL: NAME: cc:` with the compiler's first error line, and the path of
the log. A source edited while its build runs fails the build (`FAIL: NAME: changed during the
build: FILE…`) and no stamp is written (KERNEL.md, "Build and gates").

A binary is held to the evaluator by tests, not by proof, and differs from it at known edges
(`OPEN.md` §1). An integer of 2^3840 or more traps, so a `Nat.shiftLeft` to such a result does. A
program stuck under the evaluator (exit 4) traps (exit 3).

### Prepared handles

Every run under the evaluator goes through a *handle* (`ev.shard`): a program linked once with one
entry bound under a policy, invoked on arguments built as data. `ev` itself — which also runs a
tactic library for `prove` — is one preparation at the `Assumed` door and one invocation; `--run`
is one preparation at the `Checked` door with effects and one invocation.

| operation | answer |
|---|---|
| `(policy_of DOOR EFFECTS TRACE FUEL)` | a policy: `Checked` validates every argument against its parameter's type and refuses a `preconditioned` entry; `Assumed` takes the caller's word |
| `(prepare PROG ENTRY POLICY)`, `(invoke H ARGS)`, `(invoke_run H ARGS ARGV W)` | a handle on a program alone; a run without effects (`InvRan`, `InvArg`, `InvNo`); a run with effects |

A handle prepared for one kind of run refuses the other (`policy`). On a program alone the
`Checked` door cannot see an evidence binder or a constructor's proposition field: the erasure
dropped them. `--run` holds the load's environment as well and refuses such an entry
(`v3/meta/run.shard`).

### Host calls

The host calls are the older path ("`World` and the use check"): frozen, and to go, the
kernel's view at the level of system calls (`v3/os/world`) and the platform's libraries over
it in their place. What an engine runs still stands on them.

A program reaches the host through `extern` declarations; the runner finds the host's operation
by the extern's short name and builds and reads each value by the declared type. The seven of
`v3/std/host.shard`, over `(type World (World Nat))`, each on plain data — a run of bytes is a
list of naturals, each below 256:

| extern | signature | effect |
|---|---|---|
| `get_args` | `((w World)) (Prod (List (List Nat)) World)` | the command-line arguments |
| `read_file` | `((path (List Nat)) (w World)) (Prod (Option (List Nat)) World)` | a file's bytes; `none` when it cannot be read |
| `read_range` | `((path (List Nat)) (off Int) (n Int) (w World)) (Prod (Option (List Nat)) World)` | at most `n` bytes of a file from offset `off` — fewer at the file's end, none past it —; `none` when it cannot be read or `off` or `n` is negative |
| `write` | `((bytes (List Nat)) (w World)) World` | the bytes to standard output |
| `write_line` | `((bytes (List Nat)) (w World)) World` | the bytes and a newline |
| `write_file` | `((path (List Nat)) (bytes (List Nat)) (w World)) (Prod Bool World)` | a file written whole; whether it succeeded |
| `exit` | `((code Int) (w World)) World` | the process ends with the code |

Below them the file holds the same calls over the library's types, which are what a program
on this path writes — a text a `String`, a run of bytes a `ByteArray`: `print`, `print_line`,
`write_bytes`, `write_bytes_line`, `args_text`, `args_bytes`, `read_file_at`, `read_file_at_bytes`,
`read_range_at`, `write_file_at` (`AUTHORING.md` §14). A text goes to an extern as
`(List.toInit (ByteArray.toNats (String.toUTF8 s)))`, a run as
`(List.toInit (ByteArray.toNats b))`, and what the host
hands becomes a run by `(ByteArray.ofNats (List.ofInit ns))`: the externs' lists are Init's
and the byte array's two functions are stated over the library's list, so each call crosses
(`v3/std/list_init.shard`). These are ordinary functions of the library, so no
engine knows a type of the library's. The lists the file's own functions hand and take —
a command line's arguments, by `args_bytes` and `args_text` — are Init's too. The toolchain's own sources import this file as any
program does.

Under `--run` the evaluator's driver performs a subject program's externs by the types the
subject declares: a run of bytes at an extern is `(List Nat)` or `(List Int)`, beside Init's
`List`, `Option`, `Prod` and `Bool`. An extern outside the seven, or one declared at types the
host's values do not fit, is `RUN: stuck extern in F` before the host is asked
(`v3/kernel/test/wire_test.sh`). A native binary performs the same seven by the extern's
name, whatever type it is declared at (`OPEN.md` §1); an extern its runtime lacks refuses
the build.

## Proofs

A proof is the last argument of a `theorem` and of a `fulfills`. It has one of four forms; anything
else is refused `bad_proof: a proof is (exact TERM), (by STEP…), auto or sorry`.

| Proof | Meaning |
|---|---|
| `(exact TERM)` | TERM is elaborated at the statement, over the binders, and is the proof. |
| `(by STEP…)` | A proof script, called a *block*: its steps are elaborated in order into one term. |
| `sorry` | No proof; the theorem is pending (see "Pending proofs"). |
| `auto`, `(auto HINT…)` | The block comes from the file's sidecar (see "`auto`, the engine and sidecars"). |

```
(theorem t4 ((a Nat) (b Nat) (h (= a b))) (= b a)
  (by (have h2 (= b a) (exact (Eq.symm h))) (exact h2)))
```
(v3/pins/loader/by_core/main.shard)

A bare term is not a proof: write `(exact TERM)`. `by` is not a term: `(Fin.mk 3 (by (decide)))`
is refused `lean_symbol`; state a named theorem and cite it. Whatever the form, the outcome is one
closed term of L that K checks as the theorem's value. The step elaborator is not trusted: a step
that builds a wrong term is K's refusal of the theorem.

### Goals and blocks

A *goal* is a proposition to prove, the *target*, under a *context*: an ordered list of named
locals, each a variable with its type or a hypothesis with its statement. A theorem's binders are
the first goal's context and its PROP the target. A `fulfills` of a view's requirement starts the
same way, under the requirement's binders. A `fulfills` of a descent obligation `f.dec_N` starts
with an empty context and the whole obligation as the target, so its block opens with `intro`.
A goal is printed as `(n : Nat) (h : (= n 1)) ⊢ (= n 1)`. The printed terms are close to source
syntax and are not source: every implicit argument is written and a projection prints as
`(proj i t)`, as in `(< (List.length Nat t) (List.length Nat (proj 0 p)))`. Pasted back, such a
term is refused (`function_expected`, `bad_shape`); to reuse one, put `@` before each constant
that shows a type argument and write `(proj STRUCT i t)`.

A step is a function of its own text, the goal and the environment: nothing is searched, and no
table that changes between loads is consulted. A step *continues* (the goal becomes one new goal
for the next step), *closes* the goal (it is then the last step of its block), or *branches* (it
opens child goals and carries one block for each, written inside the step).

The steps of a `have`, of a `wf` and of an arm are written inline after the fixed arguments. Each
child block of `apply` and `rw` is one list, `(STEP…)`. A list headed by a step's name is read as
a one-step block, so `(apply Eq.symm (exact h))` needs no second parenthesis. A block of several
steps is wrapped, and a first step that is a bare word takes its list form: `((reduce) rfl)`.

A refused step is the file's read error, and the file's reading ends there:
`READ-ERROR FILE REASON: step N: MESSAGE — the goal: (x : T) … ⊢ TARGET`. N counts from 1 within
the innermost block the step stands in; the record does not say which block. Steps build their
terms from constants of Lean's `Init` (`Eq.mpr`, `congrArg`, `WellFounded.fix`, `Lean.Omega`'s
lemmas). The loader fetches them for every file, whether or not the source spells
them (pin `init_step_lemma`). They are named by their identity, as the language's own forms
are: part of the dependence on `Init` that remains ("`Init`").

### The steps

These sixteen forms are the whole language; `rfl`, `decide`, `reduce`, `arith` and `sorry` may be
written bare or in parentheses. Examples: v3/pins/loader/by_core unless a pin or file is named.

| Step | What it does | Example |
|---|---|---|
| `(intro NAME…)` | The target, reduced to weak head normal form, is a `forall` or an implication; each NAME becomes a local for the next binder. Continues. | `(by (intro h) rfl)` |
| `(exact TERM)` | TERM, elaborated at the target, closes the goal. An argument left undetermined is refused. | `(by (exact h))` |
| `rfl` | The target is an equation whose sides K finds convertible. Closes by `Eq.refl`. | `(by rfl)` |
| `(have NAME PROP STEP…)` | The inner steps prove PROP in the current context; the block continues with `NAME : PROP` added. | `(have h2 (= b a) (exact (Eq.symm h)))` |
| `(show PROP)` | Replaces the target by PROP when K finds the two convertible. Continues. | `(by (show (= (+ n 0) n)) rfl)` |
| `(apply TERM BLOCK…)` | Opens as many leading binders of TERM as its type has more than the target, and unifies its conclusion with the target; where TERM's conclusion has no fixed head (a variable it binds, an unknown: `False.elim`) and that count does not unify, the counts after it are tried in order up to all its binders. Each premise left open is a child goal, in binder order, one BLOCK each. A data argument the target does not fix is assigned by the first block that determines it. | `(by (apply (Eq.trans h1) (exact h2)))` |
| `(cases X (ARM…))`, `(cases X H (ARM…))` | Case analysis on X, a local or any term whose type is an inductive type without indices. One ARM `(CTOR (NAME…) STEP…)` per constructor, named in full or by its last component; the NAMEs are its fields. With H, each arm has `H : X = CTOR fields`. | `(cases t ((TNum (n) decide) (TPlus () decide) (TMinus () decide)))` |
| `(induction X (ARM…))` | As `cases`, by the type's recursor: an arm names the fields, then one induction hypothesis per recursive field. | `(induction xs ((nil () rfl) (cons (x r ih) (reduce lhs) (rw ih) rfl)))` |
| `(wf X MEASURE NAME STEP…)` | Well-founded induction on the local X under MEASURE, a term of type `Nat`. The inner steps prove the target with `NAME : ∀ y, MEASURE[y] < MEASURE[X] → target[y]`. | `(wf n (Int.natAbs n) ih (intro h) …)` (v3/examples/calc/calc_show.shard) |
| `decide` | Closes a target whose decision K evaluates to `true`: `<`, `<=` at `Nat` and `Int`; `=` at `Nat`, `Int`, `Bool` and a type with a derived equality whose decision K can evaluate (not one a view registers for an opaque type: two texts are compared in a proof by the view's requirements). No conjunction, disjunction or negation. | `(by decide)` at `(< 1 2)` |
| `(unfold NAME…)` | Rewrites each occurrence of the named constants present when the step starts, once: by the first of the function's equations that matches, else by its definition. Continues. | `(by (unfold tok_size) rfl)` |
| `reduce`, `(reduce SIDE)`, `(reduce SIDE? (keep NAME…)? (using RULE…)?)` | Normalizes the target by computation; with SIDE (`lhs`, `rhs`), one side of an equation. With `keep`, leaves the calls of the named functions as written. With `using`, also rewrites by the given facts. Continues; succeeds unchanged when nothing reduces. | `(by (reduce) rfl)`; `(reduce lhs (using (if_pos h)))` (reduce_using); `(reduce (keep step))` (reduce_keep) |
| `(rw LEMMA BLOCK…)`, `(rw (<- LEMMA) …)`, `(rw LEMMA (occ K EXPECT?) BLOCK…)` | Rewrites the target by an equation, left to right, or right to left under `<-`. Each premise of LEMMA left open is a child goal with its BLOCK. Continues. | `(rw h (occ 2))`; `(rw (<- h))`; `(rw if_pos (exact h))` |
| `(simp_only RULE…)` | Rewrites by the listed equations, each RULE a lemma or `(<- LEMMA)`, until none applies. Continues. | `(simp_only (if_neg h2) (if_pos h3))` (simp_core) |
| `arith`, `(arith FACT…)`, `(arith only FACT…)`, `(arith … (farkas K…))` | Closes a target that follows by linear arithmetic over `Int` and `Nat` from the context and the FACTs. | `(by arith)`; `(arith only h (farkas 1 1))` (arith_only) |
| `sorry` | Closes its goal without a proof; the theorem is pending. | `(cases b ((false () sorry) …))` (by_sorry) |

### Case analysis and induction

- X may be a term; its occurrences in the target are replaced by the constructor form in each arm.
  A proof of a disjunction is split this way, `(cases (Nat.mod_two_eq_zero_or_one a) ((inl (ha) …)
  (inr (ha) …)))` (v3/std/facts.shard), and so is a decision: `(cases (Nat.decEq n 0) ((isFalse (h)
  …) (isTrue (h) …)))` gives one arm the proposition and the other its negation. This is how a
  proof splits on a condition.
- When X is a local, every hypothesis whose type mentions it is restated in each arm at the
  constructor form, and an induction hypothesis quantifies over those dependents. X itself leaves
  the context unless H names the equation.
- There is no `generalizing` clause. A variable that must vary in the induction hypothesis stays
  quantified in the statement and is introduced inside each arm:
  `(cons (x r ih) (intro acc) (reduce) (rw (ih (+ (* 10 acc) x))) rfl)` (calc_show.shard).
- `wf` restates no hypothesis. A hypothesis about X that the induction needs is written as an
  implication in the statement and introduced inside the `wf`. The measure is a `Nat`; an `Int` is
  measured through `Int.natAbs`; `wf` takes no measure of several parts (a function's may have
  them: "In several parts").

### A fact about what a function returns

No step works on a hypothesis, so a fact of the shape "where `(f x)` is this, that holds" is
proven with the call standing in the target: stated over a number its result gives, or as an
equation between two calls. `v3/kernel/json.shard` does both for its parser — a result's
`jres_room` is the length of what it left and one more, 0 for an error, so that "the rest is
shorter" reads `(<= (jres_room (parse_value bs fuel)) (List.length bs))` — and the block follows
the function's body:

- `(rw f.eq_N)` puts the body in the target. Then, branch by branch, a `cases` on the scrutinee
  — `(cases X H (…))` where the row's equation is wanted, `(cases (Int.decEq c 34) (…))` for an
  `if`, the `Bool` expression itself for an `if` on one — and `(reduce)`, which takes the row. A
  `match` that carries its equation (a measured function's) steps as any other.
- At a call of the function itself the induction hypothesis is a fact of `arith` or the term of
  an `exact`; at a call of a helper, the helper's fact.
- `reduce` unfolds every call that has a constructor where one of its equations has one. A call
  that is to stay as written — the one the induction hypothesis or a helper's fact speaks of —
  is kept: `(reduce (keep parse_value))`, at each `reduce` from the row that frees the call's
  arguments to the `cases` on the call. Before that row the call mentions a variable the row
  binds, and `reduce` looks at no such term; a keep there, or in a branch the call is not in,
  is refused (`reduce_keep_unused`), which is how the first place is found.
- A `def` by `match` has no equations: the one wanted is a theorem by `rfl`, and `rw` cites it
  (`jres_room_res`).
- A function whose row opens with another `match` has an equation for each innermost row:
  `written_data.eq_1` and `eq_2` are its first row at an empty list and at a longer one
  (`classify.shard`), and the target is split by `cases` until one of them matches.
- `reduce` computes a closed term — `(sym "keep")`, a literal's bytes, a size at a
  constructor —, and a `cases` names its condition as the body writes it. So every condition
  of a branch is split before that branch's first `reduce` (`written_data_room`: three
  `cases` on the body's tests, one on the list, then one `reduce` and `arith` at each leaf).
- Functions that call each other are proven together: a conjunction by `induction` on what
  bounds them, the step of each a theorem of its own that takes the others' statements as
  hypotheses (`parse_value_step`, `parse_room`).

### Rewriting: `rw`, `simp_only`, `unfold`, `reduce`

All four change the target only, never a hypothesis, and none closes a goal: an equation that has
become `a = a` still needs `rfl`. A LEMMA or RULE is a term whose type, under its binders, is an
equation: a hypothesis, a theorem's name, or a theorem applied to arguments, `(if_pos h)`. The
side to replace is matched against the target's subterms *syntactically*, in pre-order, the
function before its arguments. A match never unfolds a definition: `(+ a b)` does not match
`(+ b a)`, and a lemma about `(f x)` does not match a term that only computes to it. Lean's
class-method spellings and this language's function spellings are read as one (`HAdd.hAdd` at
`Nat` is `Nat.add`), so Init's lemmas match source terms. A subterm that mentions a variable bound
inside the target is never rewritten.

- `rw` takes the first match and rewrites every occurrence of that instance. `(occ K)` rewrites the
  K-th occurrence alone, counting whole applications from 1. `(occ K EXPECT)` also states the
  instance expected there, and is refused when another is found.
- `simp_only` repeats, at most 256 times: the first rule in list order that has a match, and whose
  premises are literally hypotheses of the context, is applied as `rw` applies it.
- `unfold` uses the equations `f.eq_1`, `f.eq_2`, … that a `fn` receives when it is defined. A
  function defined by cases has no equation that matches at a variable: do `cases` on it first.
- `reduce` rewrites the first reducible subterm, to a fixpoint, within 2,000 rewrites. An equation
  with a constructor or a literal in its left side applies anywhere. An equation `f n = …` (a
  measured function's) applies only at closed arguments, at most 64 times; at a variable use
  `unfold`. An `if` or a `match` steps once its condition or scrutinee is decided or headed by a
  constructor. Other definitions unfold only inside closed subterms. A `let` is opened, its
  body at its value, where the case analysis under it would wait on its variable (pin
  `reduce_let`). A comparison such as `(< a b)` is left as written. A term that mentions a
  variable bound above it — a call on a row's fields, until the row is taken — is not looked at.
- `(reduce (using RULE…))` also rewrites by each RULE where its left side stands, a rule before a
  computation step. A function that a rule's left side applies is not unfolded while anything else
  can step. A rule is given its premises, `(if_pos h)`; every rule must rewrite at least once; a
  function's name is not a rule, since equations apply unnamed.
- `(reduce (keep NAME…))` leaves every call of a named function as written, as if the call were
  a variable: none of the function's equations is applied to it, a closed term it stands in is
  not computed, and an `if` or a `match` whose condition or scrutinee it stands in waits. Its
  arguments are reduced, and a rule of `using` rewrites it where the rule's left side stands.
  `keep` is written before `using`. Every name must hold a call the run met (pins `reduce_keep`,
  `reduce_keep_unused`).

### `arith`

`arith` refutes the negated target together with a set of *rows*, each a linear comparison: the
context's hypotheses that are comparisons (the others are passed over), then each FACT (a term, for
example a quantified hypothesis at an instance, `(arith (mono a))`), then what the atoms bring.
Under `only` the context gives no row.

| Part | What is read |
|---|---|
| Relations | `<=`, `<`, `=` at `Int` or `Nat`, the negation of one, and `False` as a target. Init's `≥` and `>` are read reversed. |
| Linear terms | `+`, `-`, unary `-`, `*` with a numeral on one side, numerals. At `Int`, `x / k` and `x % k` for a positive numeral k. |
| `Nat` | A `Nat` comparison is cast into `Int`; every `Nat` atom brings `0 ≤ a`. Sums, successors and products with a numeral are opened under the cast. |
| `Int.natAbs` | `(Int.natAbs X)` brings `X ≤ |X|` and `−X ≤ |X|`; and where the other rows settle the sign of X, the equation: `|X| = X` where they refute `X < 0`, `|X| = −X` where they refute `0 < X`. So a measure through an absolute value, alone or under a sum or a product, is one `arith`: `(< (* 2 (Int.natAbs (+ (- fuel 1) 1))) (* 2 (Int.natAbs (+ fuel 1))))` from `(not (< fuel 0))` (pin `arith_abs`). A sign the rows do not settle brings no equation: `arith` splits no case (pin `arith_abs_sign`). |
| `Nat` subtraction | `(- a b)` at `Nat`, which stops at zero, brings `a − b ≤ ↑(a − b)` and `↑(a − b) ≤ a`; and where the other rows settle which side is the greater, the equation: `↑(a − b) = a − b` where they refute `a < b`, `↑(a − b) = 0` where they refute `b < a`. So a `Nat` counter's step past a test that is a row — `(<= k 0)`, `(< k 1)`, a bound `(< i n)` — is one `arith`: `(< (- k 1) k)` from `(not (<= k 0))`, `(< (- n (+ i 1)) (- n i))` from `(< i n)` (pin `arith_sub`). An order the rows do not settle brings no equation (pin `arith_sub_order`), and a test `(= k 0)` settles none: its hypothesis is a `≠`, which is no row. These rows come after the absolute values'. |
| Atoms | Every other term is opaque: a product of two variables, a function call, `Nat` division and remainder. |

The search is Fourier–Motzkin elimination over the rationals, with `a < b` read as `a + 1 ≤ b`;
it neither splits cases nor cuts. So `arith` does not use a hypothesis `a ≠ b`, does not prove
what holds over the integers only by divisibility, and proves nothing nonlinear: `(<= x (* x x))`
is out of reach (v3/examples/auto/auto.shard). It does not split a conjunction or instantiate a
quantified hypothesis; give the instance as a FACT. `(farkas K…)` supplies the certificate in
place of the search: one integer per row, in the order negated target, context rows, FACTs, atoms'
rows, then the two bounds of each absolute value, then the equations of those whose sign is
settled. It is checked, never repaired: the weighted rows must cancel every atom and leave a false
constant, and an inequality takes no negative weight. An equation that needs both directions takes
two `(farkas …)` forms.

What an absolute value brings comes in stages, each only where the rows before it are not
refuted, or the certificate weights more rows than there are: the rows without it, then with the
bounds, then with the equations. A goal that needs nothing of an absolute value is refuted from
the rows it always had, and a certificate written for those rows weights them still. The sign
behind an equation is a refutation of its own, by the elimination, made again at every replay:
a certificate does not hold it.

### Refusals

| Reason | Step | Message |
|---|---|---|
| `unknown_step` | block | `NAME: not a form of I (intro exact rfl have show apply cases induction wf decide unfold reduce rw simp_only arith sorry); a new tactic is an E library producing these forms, named by (auto (tactic M.FN))` |
| `bad_step` | block | the form's shape: `(exact TERM)`; `(have NAME PROP STEP…): the block that proves PROP is empty`; `an arm is (CTOR (NAME…) STEP…), with the names in a list`; … |
| `goal_open` | block | `the block ends with the goal open: GOAL`; `a child goal has no block: GOAL` |
| `goal_closed` | block | `step N closed the goal and steps follow it` |
| `intro_no_pi` | intro | `the target is not a forall or an implication after whnf` |
| `rfl_not_eq` | rfl | `rfl closes an equation; the target is T` |
| `rfl_failed` | rfl | `the sides are not convertible: A and B`; after `convertible` there may stand ` — a case analysis waits at C` |
| `unify_stuck` | rfl, apply | `blocked on NAME: an argument the elaborator cannot solve first-order — write the application with @` |
| `show_mismatch` | show | `not convertible to the target: PROP` |
| `apply_mismatch` | apply | `the conclusion C does not unify with the target T` |
| `apply_goals`, `rw_goals` | apply, rw | `apply opens N goal(s) and the step gives M block(s): [GOAL] …` |
| `witness_open` | apply, rw | `the argument NAME is not determined by the goal and no block assigned it: give it through a premise's exact` |
| `instance_needed` | apply, rw | `the instance argument NAME is not filled by the instance table (there is no instance search): write the application with @ and the instance` |
| `cases_type` | cases, induction | `NAME is not an inductive type`; `not an inductive type: T`; `K could not type NAME.casesOn at this motive` |
| `cases_indexed` | cases, induction | `NAME is an indexed family: cases and induction take a type without indices (there is no injection or subst step) — use Init's lemmas (T.CTOR.inj, Eq.subst) in a term` |
| `cases_rows`, `induction_rows` | | `no arm for the constructor C`; `C is not a constructor of the type, or is named twice` |
| `cases_fields`, `induction_fields` | | `C's arm names N binder(s) and its case has M: name the constructor's K field(s) — (x : T) …`; under `induction`, `…, then J induction hypothesis name(s), one for each recursive field — (x : T) … (_ : P)`. The binders listed are the case's, each under the arm's name for it, `_` where the arm gave none |
| `induction_eq` | induction | `induction takes no equation name: the hypotheses would be guarded by it (Lean has none either); name the equation under cases, or state the equation and induct on the local` |
| `wf_local` | wf | `wf takes a local of the context (a variable, not a term)`; `the local's type is not a type` |
| `no_decision` | decide | `decide: the target has no decision`; at an equation it adds `, or its derived equality — a (derive TYPE eq) before this form` |
| `decide_failed` | decide | `the decision does not evaluate to true: T` |
| `unfold_stuck` | unfold | `no occurrence of the named constant unfolds — no equation of it matches (cases on its argument first), or its one delta step is a stuck recursor: T` |
| `reduce_budget` | reduce | `the normalization ran out of budget (2000 rewrites)`; `64 unfoldings of a function at closed arguments did not end the computation: T` |
| `reduce_rule_open` | reduce | `rule N has an argument its left side does not fix, of type T: a rule is given its premises, as (if_pos h) — reduce looks for none` |
| `reduce_rule_unused` | reduce | `rule N rewrote nothing: no subterm of the run matched its left side, L, in K rewrites` |
| `reduce_keep_unused` | reduce | `NAME is kept and no call of it stood in the run, in K rewrites: (keep NAME…) names the functions whose calls the run met and left as written` |
| `rw_not_eq` | rw, simp_only, reduce | `the lemma is not an equation: T`; for a function's name it ends in a pointer (`leave it out`, or `its equations are reduce's`) |
| `rw_no_match` | rw | `no subterm of the target matches L in T`; `the target has N occurrence(s) of L` |
| `rw_occ_changed` | rw | `(occ K EXPECT): the occurrence found is A, not the expected B — the source moved under the guard, or the expectation is wrong` |
| `rw_motive` | rw, reduce | `the motive is not type correct (the occurrence is under a dependency): T` |
| `simp_no_progress` | simp_only | `no rule rewrites the target (a rule with a premise applies where a hypothesis states it): T` |
| `simp_budget` | simp_only | `256 rewrites did not reach a fixpoint (a rule rewrites its own result): T` |
| `simp_self` | simp_only | `rule N rewrites A to a term that holds it, B: no fixpoint — give the rule its arguments, or use rw for one step` |
| `arith_goal` | arith | `the target is not a linear comparison over Int or Nat (≤, <, =, a negation of one, or False)` |
| `arith_fact` | arith | `a fact's statement is not a linear comparison over Int or Nat (≤, <, = and the negations of ≤ and <; a ≠ is no row)` |
| `arith_failed` | arith | `no weighting of the rows refutes them (linear arithmetic over the rationals with integer-tight strictness: no cut, no case split, a ≠ hypothesis is no row) — a fact is missing, or the goal is not linear in these atoms — rows: [0 <= -1 + -1*x + 1*y] …` |
| `arith_budget` | arith | `the elimination passed 512 derived rows: give the certificate — (arith … (farkas K…)), a weight per row in the order shown` |
| `arith_certificate` | arith | `the weights do not refute the rows: the coefficients must cancel and the constant be negative, no inequality's weight negative (a zero leaves its row out)`; `the certificate has N weights and the goal has M rows` |

`exact`, and every TERM, LEMMA and FACT inside a step, can also meet the term elaborator's own
refusals (`type_mismatch`, `unknown_constant`, `unsolved_implicit`, …). In `simp_only` and
`reduce` these are prefixed `rule N: `.

### What a Lean user will not find

| Lean (each is `unknown_step` here) | Instead |
|---|---|
| `simp` with a default lemma set | `(simp_only RULE…)`, every rule written; `reduce` for computation. |
| `omega`, `linarith`, `norm_num` | `arith`, within the fragment above. |
| `rw … at h`, `simp at h`, any step on a hypothesis | None. State the new fact with `have`, or build it as a term. |
| `injection`, `subst`, `cases` on an indexed family or an equation | None; such a `cases` is refused `cases_indexed`. Use Init's lemmas (`T.CTOR.inj`, `Eq.subst`) in a term. |
| `constructor`, `exists`, `left`, `right`, `exfalso`, `contradiction`, `assumption` | `(exact TERM)` or `(apply TERM …)` with `And.intro`, `Exists.intro`, `Or.inl`, `absurd`, the hypothesis's name. |
| `by_cases`, `split`; `induction … generalizing`, `revert`, `generalize` | `(cases (Nat.decEq n 0) (…))` on the decision; dependents are restated automatically, otherwise quantify in the statement. |
| `change`; `calc`, `refine`, `congr`, `funext` | `(show PROP)`; a term under `exact`. |
| `<;>`, `first`, `try`, `repeat`, `all_goals` | None. A block is linear and each branch has its own block. |
| A user-defined tactic or macro | A library function that produces a block, run by `prove` (below). |

## Pending proofs

A proof that is absent is *pending*. A pending theorem declares nothing: K holds no constant under
its name. The load records it and goes on with the file (v3/pins/loader/by_sorry/main.shard):

```
PENDING main.t sorry goals=2 [(n : Nat) ⊢ (= n n)] [(n : Nat) ⊢ (= 1 1)]
```

| Record | Cause |
|---|---|
| `PENDING NAME sorry` | The proof is the word `sorry`. |
| `PENDING NAME sorry goals=K [GOAL]…` | A block holds K `sorry` steps. The whole block is still elaborated, so every other step must be right. The goals are cut at 2,000 characters. |
| `PENDING NAME auto_missing fp=S` | The proof is `auto` and the sidecar has no entry for NAME. |
| `PENDING NAME auto_stale CAUSE,… fp=S` | The sidecar's entry was made for another requirement. |
| `PENDING NAME auto_unsolved fp=S REASON` | Under `prove` only: no producer found a block. |
| `PENDING NAME fill_stale fp=FP` | The sidecar's code for the function NAME was made for another text of it (see "A function's code in the sidecar"). |
| `PENDING NAME measure` | A function defined under a measure, with a descent obligation `NAME.dec_N` not yet proven. |

Pending is not failure. The `LOAD:` line counts it (`pending N`); the load's exit code, the number
of refusals and errors and 255 for any number past it, does not. What rests on a pending proof is reported, never assumed:

| Dependent | What happens |
|---|---|
| A term that cites a pending theorem | `READ-ERROR FILE pending_obligation: NAME is pending: it admits nothing, and citing it is the obligation`, and the file's reading ends (v3/pins/loader/sorry). The text is the same whatever the cause, which the name's `PENDING` record states. In a `fn` the same citation is `REFUSE F pending_obligation: …`, and the file goes on. |
| A view's requirement whose `fulfills` is pending | `PENDING NAME sorry`, then `DISCHARGE NAME pending`. The requirement stays a parameter; every theorem that rests on it lists it in `params=` (v3/pins/loader/view_pending). |
| A measured function | Each descent is a parameter, `PARAM f.dec_N obligation`. The function is defined, with its equations; its record and those of its callers carry `pending=f`; a theorem that cites it is accepted with `params=f.dec_N`. `(fulfills f.dec_N PROOF)` proves the descent as the theorem `f.dec_N.proof`: `DISCHARGE f.dec_N proved`, and the load's records are rewritten so that `PENDING f measure`, `pending=f` and the `params=` entry are gone (v3/pins/loader/discharge_measure). |
| A `bin` that `requires` a pending theorem | `UNMET NAME`, an error: the load fails (v3/pins/loader/bin_unmet). This is the one place where pending fails a load. |

A discharge that rests on the obligation it discharges, directly or through another, is refused
`fulfills_cycle` and closes nothing (v3/pins/loader/discharge_two_cycle).

## `auto`, the engine and sidecars

A source file leaves two kinds of blank for a tool: a proof (`auto`) and a value in a function's
body (`(hole NAME)`, see "Terms"). What a tool finds for a blank lives beside the source in a
*sidecar* file, `FILE.auto.shard`, that tools write and people do not edit. No tool writes into a
source file. A file is its source and its sidecar: delete the sidecar and every blank is a blank
again — pending, never anything else.

`auto` delegates a proof. The source says only `auto` or `(auto HINT…)`; the block is in the
sidecar.

```
(theorem le_chain ((x Int) (y Int) (z Int) (h1 (<= x y)) (h2 (<= y z))) (<= x z) auto)
```
(v3/examples/auto/auto.shard)
```
(sidecar 3 2)
(proof-for le_chain (req 1140731689746303130 0 0 1510067385901704) (by (arith only h1 h2 (farkas 1 1 1))))
```
(v3/examples/auto/auto.auto.shard)

### At load time

A load never searches. The loader reads `FILE.auto.shard` beside `FILE.shard`; no such file means
no entries. For each `auto` proof — a `theorem`'s or a `fulfills`'s — it computes the key of the statement and looks up the entry under the name the source
writes: a theorem's own, and for `(fulfills dn.dec_1 auto)` the obligation's, `dn.dec_1`. Where
the key agrees in every part, the entry's block is elaborated exactly as a block written in the
source would be: the theorem is accepted, or the step's refusal is the file's read error. Where
there is no entry, the record is `PENDING NAME auto_missing fp=S`. Where a part of the key
differs, it is `PENDING NAME auto_stale CAUSE,… fp=S`, and the entry is not tried, even if its
block would still succeed.

The hints are not read at load time: changing them, or renaming a binder, changes nothing
(v3/pins/loader/auto_strategy_free).

An obligation delegated this way is discharged as a hand-written `fulfills` is: `prove` prints
`PROVED F.dec_N.proof …` and writes `(proof-for F.dec_N …)`; a load replays the block and prints
`DISCHARGE F.dec_N proved`; without an entry the record is `PENDING F.dec_N.proof auto_missing`
(`v3/pins/loader/auto_fulfills`; `engine_test.sh`). Inside the implementation of a view `auto` is
read the same way, in a `theorem`, in a requirement's `fulfills` and in an obligation's: the
sidecar stands beside the implementation file, `DIR/DIR.auto.shard`, and `prove` writes it when it
is given the directory, alone or after a consumer (`v3/pins/loader/auto_impl`).

All of this is a file's `auto`. A module a program makes in memory has no sidecar, and its
`auto` is not looked for anywhere: the reading stops at the statement and asks the program,
which answers with a proof it built or leaves the theorem pending (`META.md` §4.3;
`v3/examples/prover/module_test.shard`). The hints are then the program's to read.

An entry is keyed by the *resolved requirement*: four numbers, `(req S D P E)`, each a 61-bit
fingerprint. They detect a changed task and prove nothing: the block is always replayed, and K
checks the result.

| Part | Cause printed | What it covers | Pin |
|---|---|---|---|
| S | `statement` | The elaborated statement closed over its binders. Binder names are outside it. | auto_stale |
| D | `deps` | Every declaration of the load that the statement cites, directly or through other declarations, each by its content fingerprint. Init's declarations are not walked. 0 when there is none. | auto_stale_deps |
| P | `policy` | The axioms the file `trusts`; 0 where it trusts none. No parameter of the load is part of it — a view's function or requirement, a descent obligation —: one the statement cites is in S and D, and one that only the proof cites is met where the block is replayed. So a view that gains a `sig`, and a measured function written above a theorem, stale nothing. | auto_stale_policy, auto_param_seen, auto_other_root |
| E | `env` | The identity of the Init export (its record count and byte length). | auto_stale_env |

### A function's code in the sidecar

```
(fn app ((xs (List Nat)) (ys (List Nat))) (List Nat)
  (match xs
    (nil ys)
    ((cons x r) (hole at_cons))))
(theorem app_nil ((xs (List Nat))) (= (app xs nil) xs) auto)
```
(v3/pins/loader/fill_auto/main.shard)
```
(sidecar 3 2)
(fill-for app (fn 64006459242075293) ((at_cons (List.cons x (main.app r ys)))) (measure (struct xs)))
(proof-for app_nil (req 1640791131180708631 845013073372488084 0 58324888111) (by (induction xs …)))
```
(v3/pins/loader/fill_auto/main.auto.shard: the code as `find --write` stores it, the proof as
`prove` found it for the function with that code)

An entry `(fill-for FN (fn FP) ((HOLE CODE)…))` holds the code for the named holes of the `fn` the
file writes as FN, with `(measure M…)` after it where the code makes FN call itself. FP is the
fingerprint of FN's whole form as the source has it — its tree, so layout and comments are outside
it. The loader puts an entry in where three things hold: the file has a `(fn FN …)` whose form has
that fingerprint; each hole the entry names stands in the body exactly once; and the source states
no measure of its own where the entry brings one. The record is
`FILLED M.FN holes=A,B (measure …)`, and from there on the function is read by both readings of a
file — the one that elaborates and the one that reads programs alone — as the same source text
with CODE in each hole's place and the entry's measure before the body.

| Condition | What the load does |
|---|---|
| The fingerprint differs (the function was edited since), a named hole is missing or stands twice, or both state a measure | `PENDING M.FN fill_stale fp=FP` with the form's present fingerprint; nothing is put in, the function's holes are holes (pin `fill_stale`). Run `find` again. |
| The function has none of the entry's holes any more, or the file no `fn` of that name | The entry is passed over without a record, as a proof no `auto` asks for is (pin `fill_gone`). |
| The code does not elaborate where its hole stands | The function's refusal, as for source written there (pin `fill_refused`: `type_mismatch`). |
| The entry names a list `(hole X)` that is no hole — a binder, a pattern | The function is refused: code goes where a hole may stand and nowhere else, and nothing outside a hole is read differently for a sidecar (pin `fill_binder`). |

What the fingerprint does and does not say: it ties the code to the text of the one function. It
does not see a change in a function the code calls, or in the goal the code was found for. A
theorem about the function does — its proof is checked against the body with the code in it, and
a stored proof's key takes in the function's content, so a changed code makes the proofs about it
`auto_stale`. Code that passed a search's tests and has no theorem is tested code, as it would be
had its author typed it.

The code names functions and constructors in full (`main.app`, `List.cons`), so it reads the same
whatever the file opens; a function's own full name inside its body is the function being defined
(pin `self_full_name`). Internally the loader hands the function on with each hole written
`(hole NAME is CODE)`; that form reads as CODE and an author has no use for it.

### The sidecar file

The first form is `(sidecar SCHEMA RECON)`. SCHEMA is the version of the entry syntax (3). RECON
is the *reconstruction version*, the version of the elaboration from a block to a term (2), under
which the proofs were last replayed. Every other form is a proof,
`(proof-for NAME (req S D P E) (by STEP…))`, NAME as the source writes it, or a function's code,
`(fill-for FN (fn FP) ((HOLE CODE)…))` with an optional `(measure M…)` last. `prove` writes the
proofs and `find` the code; each keeps the other's entries.

| Condition | Report |
|---|---|
| An older schema (no first form is schema 1; schemas 1 and 2 key an entry by S alone) | `SIDECAR FILE schema=N current=3`; the entries are replayed. |
| A newer schema | `LOAD-ERROR FILE sidecar_schema: PATH: schema 4 is past this loader's 3 — regenerate the sidecar with prove.shard` |
| Another reconstruction version | `RECON FILE version=N current=2`; the entries are replayed. |
| A form of another shape | `LOAD-ERROR FILE sidecar_malformed: PATH: an entry is (proof-for NAME (req S D P E) (by STEP…))`, or for a `fill-for`, its own shape |

The schema and reconstruction reports are made only where the file holds a proof.

### `prove`

`prove` fills sidecars. It is `v3/tools/prove.shard`, a program on the toolchain's view (`META.md` §5), built as `v3/bin/prove`:

```
prove --root DIR [--init EXPORT --init-index INDEX] [--fuel N] FILE…
prove --root DIR [--init EXPORT --init-index INDEX] --measure FILE…
```

It loads each FILE as the loader does, with one difference: an `auto` proof — a theorem's, or an
obligation's `fulfills` — without a fitting entry, missing or stale, is answered by `prove`. A
STALE ENTRY IS TRIED FIRST: the block the sidecar holds under the proof's name, made for
another key, is replayed on the present goal, and where it closes it that block is the proof,
kept under the present key — a re-key, with no search (`PROVED`, as for a block found). Where
there is no entry, or the entry no longer closes the goal, the proof is given to a *producer*,
and the block the producer returns is replayed before anything is recorded. Then every file that
gained a block is rewritten whole: the entries it held for other theorems, then the new ones. A
sidecar read at an older schema or another reconstruction version is rewritten at the current
ones, without a search. `prove` prints the load's records, with `PROVED NAME req=S.D.P.E (by …)`
for each new block, and ends with
`PROVE: modules … errors 0  proved 11  unsolved 1  sidecars written 1`. The exit code is refusals
plus errors plus unsolved theorems, at most 255. An entry is replaced only when its theorem is proven anew;
entries of theorems that no longer exist stay in the file.

`--measure` writes nothing. Every proof written in a file is read as usual and the producers
are also run on its statement: `ENGINE NAME solved|unsolved`, `TACTIC NAME M.FN solved|unsolved`,
and the total `ENGINE: solved S of N`. A theorem the toolchain generates — the equations of a
size function it derives for a measure — is not counted.

### The engine

The default producer is the *engine* (`v3/meta/engine.shard`). It tries the following, cheapest
first, and confirms every step by running it:

1. `intro` over every leading binder (named after the binder, else `h1`, `h2`, …; a name an
   earlier binder of the same statement took gets its binder's number, `h_7`), then the rest;
2. `rfl`; then `(reduce)` and `rfl`; then `decide`;
3. `(arith only FACT… (farkas K…))` over the context's comparisons and the hinted lemmas, the
   certificate written out — a denied equation (`x ≠ k`) is no fact;
4. `(simp_only RULE…)` over the equations of the functions in the target, Init's equations of
   `List.length` where the target has it, the context's equations (an induction hypothesis
   among them) and the hinted lemmas, then `rfl` or step 3; where neither closes what is left,
   once more with the rules read from what is left;
5. the steps of a *descent*, each premise by this same list — where the target is a `Prod.Lex`
   (a measure in several parts) `(apply Prod.Lex.right …)`, `.left`, `.right'` in turn; where
   it compares two `Int.natAbs`, `(apply Int.natAbs_lt_natAbs_of_nonneg_of_lt …)`; where it has
   a `Nat.sub`, `(apply Nat.sub_lt …)`. A measure through `Int.natAbs`, alone or under a sum
   or a product, is step 3's, and so is a `Nat` counter's step past a test that is a row:
   `arith` knows what an absolute value brings and what a `Nat` difference brings;
6. `(induction X (…))` on the hinted local, then on each local of an inductive type that the
   target mentions, every arm by this same list; inductions nest two deep, and a descent's
   steps take two levels more.

It emits no `cases`, `rw`, `unfold`, `exact` or `wf`. The lemmas of Init that steps 4 and 5 name
are asked of Init for every file under `prove`, whether or not its source names them; a block
cites one only where it is used, and a build fetches it then as it fetches whatever a sidecar's
block cites. The hints are `(induct X)`, `(lemmas NAME…)` and `(budget N)`, the number of steps
it may try, 400 by default; any other hint is `auto_unsolved`.

What it reaches, measured by `prove --measure` (every hand-written proof's statement given to
the engine unaided): 54 of the 100 theorems of v3/examples/calc (v3/kernel/test/engine_calc.txt);
and of the descent obligations (`F.dec_N`) in the closures of three of the toolchain's files —

| closure of | obligations | closed by the engine |
|---|---|---|
| `v3/meta/ev.shard` | 151 | 144 |
| `v3/kernel/expr.shard` | 53 | 45 |
| `v3/kernel/json.shard` | 20 | 18 |

So an obligation of a measure is as a rule left to it: `(fulfills F.dec_N auto)`, then `prove`
(v3/examples/auto/descent.shard: twelve obligations of the usual measures, every one delegated).
Those it misses need a fact of the program's own (a lemma about a helper's result), a case
split, or a `reduce` before the step.

### A tactic library

`(auto (tactic M.FN) HINT…)` names another producer, a function of a loaded module, for example
`(fn solve ((goal (Init.List Nat)) (hints (Init.List Nat))) (Init.List Nat) …)` in
v3/examples/tactic/bool_split.shard. It receives the goal as text, `(goal ((NAME TYPE)…) TARGET
(applicable STEP…))`, and the hints after `(tactic M.FN)` as text, and answers one block `(STEP…)`
as text, or nothing. The three types are lists of numbers, `(List Nat)` or `(List Int)`,
the list Lean's: the evaluator supplies a text by the type's identity, and a library whose
own lists are the library's names it in full, `(Init.List Nat)`, and crosses at its entry
(`v3/std/list_init.shard`), as the example does.
The function sees no elaborator state and performs no effect. Only `prove` runs it, in the
evaluator, under `--fuel` (10^12 by default); a load replays the sidecar and never runs the
library. A failure is `PENDING NAME auto_unsolved fp=S tactic=M.FN: REASON`: an unknown name, a
wrong signature, no answer, an answer that is not one block, a refused step, an evaluator stuck or
out of fuel. One delegation names one tactic.

### `find`: a search for values and bodies

`prove` looks for proofs. `find` (`v3/meta/prog/find.shard`, built as `v3/bin/find`) looks for programs and
data: given a goal — a function that answers a `Bool` or a decision — it searches for what makes
the goal answer yes: the values of the goal's parameters, the fillings of the holes the goal
reaches (`(hole NAME)` in a function's body, see "Terms"), and the bodies of the functions the
program names and does not define (an `extern`, a view's `sig fn` with no implementation among
the roots) that the command line names. It is a tool beside the build, as `prove` is: a load never
searches. What it finds it prints as source text after replaying it under the evaluator and
reading each piece of code back, in the scope of the file it is to stand in, as the program
that was replayed (where it reads otherwise the record is `… has no source: WHY`) — a
value; for a hole `HOLE F.NAME = EXPRESSION`, the expression for the hole's place, over
the names in scope there, with `MEASURE F (struct x)` where the code makes `F` call itself; a
`(fn …)` for a function named on the command line. With `--write` the code for the holes of
functions' bodies goes to the sidecar of each function's file (`WROTE PATH fill-for FN holes=…`),
where the next load reads it; a `(fn …)` for a function named on the command line is printed for
its author to place. No source file is written. The search is a library, `v3/meta/finder.shard`
— a problem asked of a loaded program, the answer a value — and `find` the command over it. The
command line, the records and what each verdict claims are in `v3/search/README.md`.

## Fingerprints and versions

A plain load persists nothing. Every load reads, elaborates and checks again, and prints one
record per declaration; for an accepted one,
`ACCEPT NAME module=M hash=H axioms=A,… params=P,… req=S.D.P.E`. `hash=` is the
declaration's *content fingerprint*: a 61-bit structural hash of its type, for a definition of its
value too, for an inductive type of its constructors' types. A theorem's is its statement's alone.
Binder names are outside it. It tells records apart and detects change; nothing is accepted on its
strength. `axioms=` is the axiom closure of the proof as written, so two proofs of one statement
may differ in it. `params=` is the parameters the declaration rests on, and `req=`, on theorems
only, the key of the previous section. The names of `axioms=` and of `params=` stand in the
order of their text, byte for byte.

| Version | Value | Where it stands | A mismatch |
|---|---|---|---|
| Sidecar schema | 3 | `(sidecar 3 …)` | older: the `SIDECAR` report; newer: `sidecar_schema` |
| Reconstruction version | 2 | `(sidecar … 2)` | the `RECON` report |
| Engine version | 3 | the sidecar's first comment line; the `PROVE` header | none: it is not read back |

Each tool runs under the bootstrap evaluator (`eval direct v3/tools/load.shard ARGS…`) and as a
native binary under `v3/bin/`. The tests: v3/kernel/test/tactic_test.sh (blocks), engine_test.sh
and tactic_lib_test.sh (`prove`, sidecars).

## Acceptance: axioms and policy

### When a declaration is accepted

A *declaration* is an axiom, a definition, a theorem, an opaque constant or an inductive block.
The loader takes each through five steps and prints `ACCEPT`, or the record of the first step
that fails.

| step | what is done | record when it fails |
|---|---|---|
| 1 | the reader elaborates the form into a raw declaration | `READ-ERROR FILE REASON: DETAIL` |
| 2 | K checks it against the environment so far (KERNEL.md, "K") | `REFUSE NAME REASON` |
| 3 | no constant it adds has a name Init declares under the file's module name | `REFUSE NAME name_taken` |
| 4 | K computes its axiom closure | `LOAD-ERROR FILE closure_bound: NAME` |
| 5 | the file's policy permits every axiom of the closure | `POLICY NAME outside the policy: A,…` |

The *axiom closure* of a declaration is the set of axioms reached from it through the type and
value of every constant it cites, transitively. A declaration that fails is not in the environment
afterwards (a failure at step 5 drops it again), so a later citation of it fails too. A budget K
spent at step 2 prints `REFUSE NAME exhausted_RESOURCE_at_SITE`: a refusal of this run, not a
judgment on the declaration. An accepted declaration prints

    ACCEPT NAME module=M hash=H axioms=A,… params=P,… req=S.D.P.E

| field | meaning |
|---|---|
| `hash` | a 61-bit fingerprint of its type and value, for comparing reports; nothing is decided by it |
| `axioms` | its axiom closure, each discharged obligation replaced by what its proof rests on |
| `params` | the members of `axioms` that are parameters of the load (classes 2 and 3 below) |
| `module`, `req` | the declaring module; on a theorem, the key of its statement (used to match stored proofs) |

### The policy of a file

An axiom `a` of a closure is permitted when one of these holds:

1. `a` is in the standard profile and is the constant the load imported from Init under that name;
2. `a` is a parameter of the load (a view parameter or an obligation, below);
3. a `(trusts …)` line of this file names `a`.

The **standard profile** is three axioms. Init declares seven:

| axiom | in the profile | note |
|---|---|---|
| `propext`, `Quot.sound`, `Classical.choice` | yes | |
| `sorryAx` | no | V3's own `sorry` never uses it (class 4 below) |
| `Lean.trustCompiler`, `Lean.ofReduceBool`, `Lean.ofReduceNat` | no | K refuses the reductions they justify: `native_reduction` |

A name alone is no warrant. A module `Classical` that declares its own `(axiom choice …)` is
refused at step 3 (`REFUSE Classical.choice name_taken`, v3/pins/loader/init_name_taken_l).

### `(trusts NAME…)`

`trusts` is a directive, by convention at the head of a file beside `import` and `use`; it acts
on the forms after it. Each name resolves as a
citation would. It widens the policy of that file only: a file that imports a trusting file and
rests on the same axiom must trust it too, or its theorem is
`POLICY main.t2 outside the policy: a.ax` (v3/pins/loader/policy_cross).

    (trusts ax)
    (axiom ax () (Eq two two))
    (theorem t () (Eq two two) (exact ax))          (v3/pins/loader/policy_trusts/main.shard)

An axiom declared in a file that trusts it is recorded `PARAM NAME axiom` instead of `ACCEPT`.
Without the `trusts` line the axiom itself is outside the policy:
`POLICY main.ax outside the policy: main.ax` (v3/pins/loader/policy_axiom). A `bin` form has a
`(trusts A…)` clause of its own; a requirement that rests on an axiom outside it is
`BAD-BIN NAME untrusted: D rests on A, which the bin does not trust`.

### The four classes of assumption

| class | what K holds | where it comes from | how it is reported | how it ends |
|---|---|---|---|---|
| 1 axiom | an axiom | `(axiom …)`; Init | `axioms=` of every dependent; `PARAM NAME axiom` or `POLICY` at its declaration | never: it stays an assumption |
| 2 view parameter | an axiom-kind constant | `sig type`, `sig fn`, `requirement` in a view | `PARAM NAME type arity=N`, `PARAM NAME fn`, `PARAM NAME requirement`; `params=` of every dependent | the implementation is checked: `DISCHARGE NAME type`, `fn`, `defined` or `proved` |
| 3 obligation | an axiom-kind constant `f.dec_N` | each recursive call of a `fn` with `(measure …)` | `PARAM f.dec_N obligation`; `PENDING f measure`; `params=` and `pending=` of dependents | `(fulfills f.dec_N PROOF)`: `DISCHARGE f.dec_N proved` |
| 4 pending proof | nothing | `sorry` in place of a proof | `PENDING NAME sorry` (in a proof block: `sorry goals=N [GOAL]…`) | a proof is written |

Classes 2 and 3 are assumptions while open: a result whose `params=` is not empty is conditional
on them. When an obligation is discharged the account is recomputed: every record that named it
names what its proof rests on instead, and a proof that rests on its own obligation is refused
(`fulfills_cycle`). Class 4 admits nothing: after `(theorem t3 () (Eq two Nat.zero) sorry)`
(v3/pins/loader/sorry/main.shard) `t3` is not in the environment. A citation of it is
`READ-ERROR FILE pending_obligation: main.t3 is pending: …`, a `fulfills` by `sorry` is
`DISCHARGE NAME pending`, and a `bin` requirement left pending fails the load with `UNMET`.

## What the loader prints

### The command line

The driver is `v3/tools/load.shard`: `eval direct v3/tools/load.shard ARG…` on the bootstrap
evaluator, `v3/bin/load ARG…` as a native binary.

| Argument | Meaning |
|---|---|
| `--root DIR` | the package root; required (`load: --root DIR is required`, exit 2) |
| `--init EXPORT` | the pinned export of Lean's `Init`, one file |
| `--init-index INDEX` | the export's index (built by `v3/meta/prog/initindex.shard`) |
| `--init-whole` | check every proof of Init the files name in this load; without it, where the replay's record stands beside the export, a theorem of Init enters by its statement (above, "Init's proofs") |
| `--std-root DIR2` | the library's root: every path that begins `std/` is read under DIR2 and not under the root (`session_std_root`; `import`, "The library's root") |
| `--instance-budget N` | how many instances of one template the load may build (default 1,024) |
| `--state` | also judge each function that takes or returns the checker's state (`STATE` records) |
| `--both` | print the comparison every load that checks makes of each function's two readings ("One function, one program"): for each `fn`, supplied `realize` and instance that was admitted, and the lambdas each reading lifted (`BOTH` records). A difference refuses the function with the flag and without it |
| `--link` | after the roots, the link (above, "The link"): every declaration that rests on a view's parameter whose implementation was among the roots is checked by K once more, in an environment where the parameter's name is its implementation (`LINK` records) |
| `--kept DIR` | keep the check of each directory among the roots, and of each linked by reach, under DIR, and use the record there where every file it names is unchanged (above, "A kept check": `KEPT` records). DIR must exist. Refused beside `--link`, `--state`, `--both`, `--unchecked` and `--facts` |
| `--proved DIR` | take the proofs of plain files as checked (above, "A file's proofs taken as checked"): write a record of each file's check under DIR, and where the record there names the bytes this load read, take the theorems it names by their statements (`FILES:` line). DIR must exist. Refused beside `--kept`, `--state`, `--both`, `--unchecked` and `--facts`; the link of a load that took a theorem so is refused (`link_proved`) |
| `--unchecked` | read every `fn` as a program alone (`RUNNABLE fn F why=unchecked route=e_first`): nothing checks its types and it has no definition, so a type error is not refused. What is proof is passed over, as the Rust bootstrap's reader passes it: a `theorem` and a `fulfills`; a view's `requirement` that does not read here — a law of a function the view states in full, of which this reading holds no constant of K ("What a view holds") —; a proof written inside a `fn`, whose program is then the one the checked load gives; the equations of a supplied `realize` and the theorems its `(equations …)` clause names — the realized constant is its body's program (`RUNNABLE realize N why=unchecked route=e_first`); and the proof of a theorem of Init, which enters the load by its statement, as an axiom — the `ACCEPT` record of a `def` or a type that rests on one names it under `axioms=`, where the load without the flag names what its proof rests on (`KERNEL.md`, "How Init gets in"). A `fn` or a `realize` with a function-typed binder, a template, is read from its source: `TEMPLATE N static=P equations=`, no equation, and each instance a call takes is the template's body read with the binder standing for the function passed (`INSTANCE N of=T shapes=S equations=`; "A function as an argument, read as a program alone") — the program the checked load gives. A package passed to a template has no reading here. The reading of a build of the toolchain (`v3/build.sh`), and sound only beside its check: the load of the same sources without the flag (`toolchain_check.sh`) |
| `--facts OUT` | after a clean load, also write to OUT what the reading of programs alone takes from K about the constants of Init the loaded files cite — each one's kind, its binders written or not and run or not, an inductive's constructors (`v3/meta/facts.shard` states the format) — and the same for the files of each implementation the load linked. The Rust evaluator reads what a closure cites of Init by that table (`eval dump --root DIR --facts OUT FILE`) |
| `--dump` | after a clean load, print the loaded program as canonical text, and nothing else |
| `--emit DIR` | after a clean load, write the program's C text under DIR: `EMIT: DIR entry=FILE modules=N declarations=M` |
| `--run MODULE.FN` | after a clean load, run the program from that function; only its own output is printed |
| `--fuel N` | with `--run`: the run's step budget (default 1,000,000,000,000). N is digits and nothing else, as for `--instance-budget`: another word is `load: a number is expected after --fuel`, exit 2 |
| `--trace FILE` | with `--run`: write the run's effect trace to FILE |
| `--lowered` | with `--run`: run the program's lowered form in its place — the whole program lowered and linked, as an emit's is ("Linked by reach") |
| `--` | ends the options; what follows is the program's arguments under `--run` |
| anything else | a file or a directory to load, in order; it lies under the root and is spelled from the same base (else `outside_root`) |

An argument is a text: one whose bytes are no UTF-8 is a usage error before anything is read
(`load: an argument is not UTF-8`, exit 2), as it is for `prove`, `find` and every other command
of the toolchain. What follows `--` is not the command's: the program's arguments are handed
to it as the host gave them, bytes. A flag that takes a value and stands last, with none, is `load: a value is
expected after FLAG`, exit 2.

`--dump` wins over `--emit`, which wins over `--run`. With none of the three the output is a header
line, one record per event in the order it happened, and a line of counts:

```
LOAD root=DIR
…records…
INIT: 106 theorems by statement, their proofs checked by the replay (EXPORT.replayed)
FILES: 62 theorems of 4 files by statement, their proofs checked when the files' records were written
LOAD: modules 10  accepted 404  runnable 6  refused 0  pending 0  realized 12  defined 61  errors 0
```

The `INIT:` line stands where the load took theorems of Init by their statements (`import`,
"Init's proofs"), and nowhere else; the `FILES:` line where a load given `--proved` took
theorems of its files so ("A file's proofs taken as checked").

The exit code is `refused` plus `errors`, and 255 where that is more — a process's exit status
is one byte, of which the host keeps the low eight bits —; a pending declaration does not fail a load. Under
`--dump`, `--emit` and `--run` a failed load prints its records and the counts and exits 2. A run
exits 3 out of fuel, 4 stuck, 5 on a link failure, 6 on a refused argument (`RUN: argument 1
not_a_nat: x`), else as its program.

### The records

A `REFUSE`, `POLICY` or `PENDING` record concerns one declaration: the environment stays as it was
and the file goes on. A `READ-ERROR` or `LOAD-ERROR` ends its file, and every file importing it ends
with `import_failed`. "Counts as" names the column of the `LOAD:` line. Every `hash=` and every part
of `req=` is a fingerprint: it tells records apart and detects a change, and nothing is accepted or
trusted because two fingerprints agree.

| Record | Fields | Meaning | Counts as |
|---|---|---|---|
| `MODULE` | `M file=F hash=H sees=M1,…` | a module is done: its file, a fingerprint over its accepted declarations, the modules it sees | modules |
| `ACCEPT` | `N module=M hash=H axioms=A,… params=P,… [req=S.D.P.E]` | the checker admitted N within the file's policy: its file's module, its content fingerprint, the axioms it rests on, the parameters among those axioms; for a theorem, the key of its statement | accepted |
| `PARAM` | `N KIND [arity=K]` | N admitted as a named assumption: a view's `type`, `fn` or `requirement`; an `obligation` — a measured function's descent `F.dec_N`; an `axiom` the file trusts | accepted |
| `DEFINE` | `N equations=E,… [pending=F,…]` | a function defined in the checker with its equations; `pending=` names the functions whose open obligations it rests on | defined |
| `RUNNABLE` | `KIND N [why=W] [route=R]` | a `fn`, `extern` or `type` that is a program with no definition; `why=` the obstacle, `route=` `typed` or `e_first` | runnable |
| `REALIZE` | `N KIND equations=E,… [pending=F,…]` | a body attached to an existing constant N; KIND is `supplied` or `view` | realized |
| `TEMPLATE` | `N static=P,… equations=E,…` | a function with function-typed parameters, defined; it has no program until instantiated. Under `--unchecked` it is read from its source and has no equation | defined |
| `INSTANCE` | `N of=T shapes=S,… equations=E,…` | the template T built at particular function arguments. Without equations where the taker is only a program, and under `--unchecked` | defined |
| `DERIVE` | `N type=T cap=C policy=P fields=F,…` | the derived procedure N registered for type T and capability C | — |
| `PENDING` | `N REASON …` | read, nothing admitted: `sorry` (with its open goals), `measure` (descent obligations open), `auto_missing`, `auto_stale`, `auto_unsolved`, `fill_stale` (a function's stored code made for another text of it) | pending |
| `HOLE` | `N [(x : T)… ⊢ TYPE]` | a hole of a function's body: its constant N, the names it is handed with their types, its own type — a value still to be found (see "Terms") | pending |
| `REFUSE` | `N REASON[: MESSAGE]` | the checker refused N (a bare reason), or the program reader or the definer did (with a message) | refused |
| `POLICY` | `N outside the policy: A,…` | N rests on axioms its file does not trust; N is dropped | refused |
| `DISCHARGE` | `N KIND` | a view parameter met by the implementation (`type`, `fn`, `defined`, `proved`, `pending`), or an obligation proved by a `fulfills` (`proved`) | — |
| `IMPL-ERROR` | `N REASON: MESSAGE` | the implementation check failed at the parameter N, or at N a constant the view states in full (`impl_view_reading`) | errors |
| `IMPL` | another record | a record from the implementation's fork | as that record |
| `REACH` | `D` | the directory D, which no root named, was linked by reach: a program about to leave the load still stood at its view ("Linked by reach"); the check's records follow — a `KEPT` record's under `--kept`, else the lines the check printed | — (the lines: as the records they print) |
| `KEPT` | `D STATE[: WHY]` | under `--kept`: what became of the check of the directory D — `used`, `checked`, `unkept`, `failed` ("A kept check"); the check's records follow as the lines it printed | — (the lines: as the records they print) |
| `LINK` | `N axioms=A,… params=P,…` | under `--link`: K accepted N in the linked environment, where each discharged parameter is its implementation; its closure there, and the view parameters still in it | — |
| `LINK-ERROR` | `N REASON: at C[ — MESSAGE]` | under `--link`: N did not enter the linked environment; K's reason at the constant C, or `link_cycle`, `link_unknown`, `link_shape`, `link_fuel`, `closure_bound` | errors |
| `READ-ERROR` | `FILE REASON: MESSAGE` | a form could not be read | errors |
| `LOAD-ERROR` | `FILE REASON: MESSAGE` | the file could not be loaded: imports, module names, directives, the sidecar | errors |
| `UNUSED` | `M use=P,…` | `use` lines of M that no name in it needs | — |
| `THREAD` | `N VERDICT[: DETAIL]` | whether the function N uses each World token once: `ok`, `world_twice`, `world_unsupported`, `world_forged` | — |
| `STATE` | `N VERDICT[: DETAIL]` | under `--state`, N's use of the checker's state: `ok`, `primitive`, `reused`, `unsupported` | — |
| `BOTH` | `N VERDICT[: DETAIL]` | under `--both`, N's program read without elaboration beside the erasure of its elaborated body — N a `fn`, a supplied `realize`, an instance, or a lambda lifted out of one (`F.lam_1`), that was admitted: `same`; `unread: REASON: MESSAGE`, the refusal of the reading without elaboration. Two programs are no record: the function is refused, `REFUSE N readings_differ: typed: TEXT \| plain: TEXT` | — |
| `BIN` | `N entry F externs K trusts K requires MET/TOTAL` | a `bin` form checked | — |
| `UNMET`, `UNTHREADED`, `BAD-BIN` | `REQUIREMENT`; `FN VERDICT: DETAIL`; `N REASON: MESSAGE` | a bin's failure: a requirement still pending; a function it reaches is not threaded; any other (`bad_entry`, `extern_undeclared`, `closure_unwalked`, `extern_no_world`, `extern_outside`, `unknown_requirement`, `unknown_trust`, `untrusted`) | errors |
| `FILLED` | `N holes=A,B (measure …)` | the function N was read with the code its sidecar holds for those holes, and with the entry's measure where it brings one | — |
| `SIDECAR` | `FILE schema=N current=M` | the file's proof sidecar is of an older schema; it is replayed all the same | — |
| `RECON` | `FILE version=V current=W` | the sidecar was made under another reconstruction version; replayed all the same | — |
| `PROVED`, `ENGINE`, `TACTIC` | `N req=… (by …)`; `N solved`; `N FN solved` | never under `load.shard`; printed by `v3/tools/prove.shard`, which searches for proofs | — |

One example of each, as printed:

```
MODULE main file=main.shard hash=119538086569699698 sees=a,main
ACCEPT a.two_rfl module=a hash=1718361179517844046 axioms= params= req=1718361179517844046.2053102220271226362.0.0
PARAM lib.stack_refl requirement
DEFINE main.four equations=main.four.eq_1
RUNNABLE fn main.main why=no_l_identity route=e_first
REALIZE main.f supplied equations=main.f.realize_1 pending=main.f
TEMPLATE List.foldl static=f equations=std.init_list.List.foldl.realize_1,std.init_list.List.foldl.realize_2
INSTANCE main.main_mapi.of.main_digit_0 of=main.mapi shapes=main.digit/0 equations=
DERIVE main.Tree.size type=main.Tree cap=size policy=structural fields=main.List_Tree.size
PENDING main.t sorry goals=2 [(n : Nat) ⊢ (= n n)] [(n : Nat) ⊢ (= 1 1)]
REFUSE Bool.or name_taken
POLICY main.t2 outside the policy: a.ax
DISCHARGE lib.Stack type
IMPL-ERROR lib.Box impl_type_arity: the view's 1, the implementation's 0
IMPL DEFINE lib.push equations=lib.push.eq_1
READ-ERROR main.shard unterminated_list: at byte 109
LOAD-ERROR a.shard import_cycle: a
UNUSED kernel.prog use=kernel.intmap.IntMap
THREAD tools.shardfmt.shardfmt.main ok
STATE pins.state.main.ok_chain ok
BIN main.hello entry main.main externs 1 trusts 1 requires 1/1
UNMET main.main_output
UNTHREADED main.main world_twice: parameter 1 used twice: main.write_line, main.write_line
BAD-BIN main.hello bad_entry: main.main does not take a World last
SIDECAR main.shard schema=1 current=3
RECON main.shard version=0 current=2
PROVED examples.tactic.use_split.eq_self req=1419798584914156123.0.0.3821081251922503 (by (exact (Eq.refl n)))
```

(Sources: `loader_test.shard`, `template_test.sh`, `derive_test.sh`, `define_test.sh` and
`state_test.sh` under `v3/kernel/test/`; the pins `by_sorry`, `policy_cross`, `view_arity`,
`read_error`, `cycle`, `bin_*`, `auto_schema_old`, `auto_recon_old`. The INIT, TEMPLATE, UNUSED,
THREAD and PROVED lines are from recorded runs; no test states them whole.)
