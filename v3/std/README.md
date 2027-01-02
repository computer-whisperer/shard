# `v3/std` — the library

The standard library owns the definitions the toolchain and a program run, and is to own all of
them in time, its work standing in modules behind views, a consumer's proof resting on a view's
requirements. Lean's library `Init`, read from the pinned export, is the reference those
definitions are proven against (`docs/LAW.md` §1, "The library owns what runs"; §6, 58, 61, 64
and 69). Built of that, and the library's own: its text (`string/`), a type and functions that
name nothing of Lean's text, which every string literal and every name of the toolchain is, and
its byte and run of bytes (`uint/`, `bytearray/`), which a text's bytes are, with the files that
prove them Lean's (`tie/string.shard`, `tie/char.shard`, `tie/bytes.shard`), which no program's
file imports. Its list is built too (`list/`, proven Lean's in `tie/list.shard`), and the
text's and the byte array's views are stated over it, their implementations its consumers.
The toolchain and K are on it, and the programs written on the toolchain's view. The lists
of the host file and of the tree's other programs — but those that open the library's list,
the examples of the list's, the text's and the byte array's modules among them — are
Init's, a program's run by the programs of `init_list.shard`, and are to move;
where such a file calls a function of the text's or the byte array's view that takes or
answers a list, it writes the crossing at the call (`List.toInit`, `List.ofInit`;
`list_init.shard`), and a file on the library's list writes it where it meets the host's. The rest is still Init's, and the other files here are plain files
still. Today every load reads Init's export, and a file cites a name of Init's in full
(`Init.NAME`) or bare under a `use` line: a statement Init has is cited by Init's name, and the
plain files hold what Init lacks and the programs that Init's functions run as (a `realize`
attaches a program to one of Init's functions and proves the two equal) — the older route, which
the files beside the ties use, and the list file for everything that runs on Init's lists.
The names here are Lean's where Lean has one, on the library's own types where a type is ported
and on Init's elsewhere: a size, an address or a length is a `Nat`; a comparison is the
proposition `(<= a b)`; `/` and `%` at `Int` are the Euclidean pair.

## The files

| file | module | what it holds | tests |
|---|---|---|---|
| `init_list.shard` | `std.init_list` | programs for Init's list functions, each a `realize` on Init's own function — the older route, and what those of the tree's programs that are on Init's lists run their lists by, each until it moves to `list/` —, their equations, list lemmas, a sorted list | `std_test.sh`, `template_test.sh` |
| `list/` | `std.list` | a MODULE behind a view (`list/mod.req.shard`, `list/list.shard`): the library's own list — the type `List` stated in full; the six functions that take a function stated in full with it, `map`, `filter`, `foldl`, `foldr`, `any`, `all`; and eight that take none behind signatures with their laws, `length`, `append`, `reverse`, `take`, `drop`, `get?`, `head?`, `replicate`, none keeping a frame of the stack for an element. The text's and the byte array's views are stated over it | `std_test.sh`, `plain_test.sh` |
| `list_init.shard` | `std.list_init` | the crossing between the library's list and Lean's: `List.toInit` and `List.ofInit`, each a definition by structural recursion, which K computes on a list written out, each the other's inverse, and each run as a loop that keeps no frame of the stack for an element, by a `realize` whose equation is proven in the file. The host file crosses by it, a file on Lean's lists at each call of a function of the text's or the byte array's view that takes or answers a list, and a file on the library's list where it meets the host's | `std_test.sh` |
| `tie/list.shard` | `std.tie.list` | the list module tied to Lean's, through the two maps of `list_init.shard`: each of the fourteen functions is Lean's of its name (`List.get?` Lean's `List.get?Internal`). Proofs alone; a consumer of the module, imported by the ties beside it and by no program's file | `std_test.sh` |
| `string/` | `std.string` | a MODULE behind a view (`string/mod.req.shard`, `string/string.shard`): the library's own text — what well-formed UTF-8 is, a decision for it, an opaque type whose values hold the evidence, and its functions: from bytes, joined, a list joined, compared and ordered, a number's digits written and read back, the cuts, a text found and replaced; a character stated in full, and a text as its characters. Every list its view states is the library's (`list/`) | `std_test.sh`, `plain_test.sh` |
| `tie/string.shard` | `std.tie.string` | the text module tied to Lean's: its definition of UTF-8 is Lean's `ByteArray.IsValidUTF8`, the library's `String` is Lean's `String` and back, and the functions that are Lean's by name and meaning are proven so — not the cuts, the digits read, the order —, a list of the library's taken to Lean's where a statement has both. Proofs alone; a consumer of the module, imported by the character's tie and by no program's file | `std_test.sh` |
| `tie/init_bytes.shard` | `std.tie.init_bytes` | LEAN's bytes as the tie's files need them: a byte of Lean's from a number, a byte array of Lean's from and to a list of its bytes and a list of numbers, and the programs of Lean's `BitVec.toNat` and `UInt8.toNat`. The tie's files beside it cite it; no program imports the file | `define_test.sh`, `std_test.sh` |
| `tie/init_string.shard` | `std.tie.init_string` | programs for LEAN's text functions that build — a text of two, of characters, of a number; the equality of two texts —, and for the operations of a byte, a 32-bit word and an array they are written with; their equations. The tie's proofs stand on them; no program imports the file | `std_test.sh` |
| `tie/char.shard` | `std.tie.char` | the library's character tied to Lean's: its definition of a scalar value is Lean's `Nat.isValidChar`, a `Char` is Lean's `Char` and back, the classes and a character's bytes are Lean's, and so are a text's characters — `String.ofList`, `String.toList`, `singleton`, `push`, `front?`, a list of the library's taken to Lean's. Proofs alone, on the text's tie; imported by nothing | `std_test.sh` |
| `tie/init_utf8.shard` | `std.tie.init_utf8` | programs for LEAN's text functions that decode — a text from bytes, a text's characters, its length —, their equations; the tie's too | `std_test.sh` |
| `uint/` | `std.uint` | a MODULE behind a view (`uint/mod.req.shard`, `uint/uint.shard`): the library's own byte, `UInt8`, stated in full — a number with the evidence that it is below 256 —, made of a number modulo 256 and of one decided, with its equality and its order registered | `std_test.sh`, `plain_test.sh` |
| `bytearray/` | `std.bytearray` | a MODULE behind a view (`bytearray/mod.req.shard`, `bytearray/bytearray.shard`), over the byte's and the list's: the library's own run of bytes, `ByteArray`, an opaque type known by the list of its bytes, the library's list, and functions on it — made of a list and of numbers, measured, a byte put after, two joined, a byte at an index, a piece cut out, compared and ordered —, each stated by a requirement over that list | `std_test.sh`, `plain_test.sh` |
| `tie/bytes.shard` | `std.tie.bytes` | the two modules tied to Lean's: a byte is Lean's `UInt8` and back, a run of bytes Lean's `ByteArray` and back, and the functions that are Lean's by name and meaning are proven so, the list of a run's bytes taken to Lean's; no program's file imports it | `std_test.sh` |
| `derive.shard` | `std.derive` | equality, ordering and rendering for the basic types | `derive_test.sh` |
| `fresh.shard` | `std.fresh` | a supply of fresh names | `define_test.sh` |
| `host.shard` | `std.host` | THE OLDER PATH, frozen: the `World`, the seven host calls on plain data — a run of bytes a list of naturals, the list Init's —, and the same calls over the library's text and run of bytes, each crossing between the host's list and the library's (`list_init.shard`); the toolchain's own programs import it, as every program an engine runs does | `define_test.sh`, `bin_test.sh` |
| `map.shard` | `std.map` | a finite map over `Nat` keys | `std_test.sh`, `x86_test.sh` |
| `mem.shard` | `std.mem` | a byte memory | `std_test.sh`, `x86_test.sh`, `plain_test.sh` |
| `facts.shard` | `std.facts` | division, shift and bitwise facts | `std_test.sh` |
| `bits.shard` | `std.bits` | powers of two, masks, shifts and bounds at `Nat` | `std_test.sh` |
| `migration.shard` | `std.migration` | what each operator and constructor spelling means; small arithmetic lemmas | `std_test.sh` |

`kernel/test/std_test.sh` loads every file of the directory in one process, holds the theorems of
`facts`, `bits`, `migration`, `init_list`, `tie/init_bytes`, `tie/init_string`, `tie/init_utf8`, `tie/string` and `tie/char` by name, each accepted on no
axiom but Lean's `propext`, `Quot.sound` and `Classical.choice`; loads the text module's
directory and its example with them, holds each function of its view to be a definition of the
implementation and each requirement proved, and the example's theorems linked on no parameter;
loads the tie with them and holds its theorems by name, each linked on no parameter of the
view; loads the module's directory alone and refuses a citation of Lean's text or of Lean's
lists in it; and
runs the text examples (`v3/examples/string`) against what they should write. And of the
byte's module and the byte array's the same: each function a definition of its
implementation, each requirement proved, their example's theorems linked on no parameter,
`tie/bytes.shard`'s theorems held by name, the two directories loaded alone with no citation
of Lean's bytes in them, and their example (`v3/examples/bytes`) run. And of the list's
module: each of its eight signatures a definition of its implementation, each of its
thirty-five laws proved, the six functions its view states in full each a template, its
example's theorems linked on no parameter, `tie/list.shard`'s theorems held by name, the
directory loaded alone with no citation of Lean's lists in it, and its example
(`v3/examples/list`) run. The text's and the byte array's implementations are held to rest
on Lean's axioms and on the parameters of the views under them, the list's among them, and
on nothing else. And of `list_init.shard`: the two conversions' equations, and that each is
the other's inverse, held by name on no parameter; each conversion run as its loop; and the
two loops' equations linked on no parameter.

The checker's own sources call this library. K's lists are the list module's (`list/`): the
helper file (`v3/kernel/util.shard`) imports its view, a list measured, joined, turned and
cut is `List.length`, `List.append`, `List.reverse`, `List.take`, `List.drop` and
`List.get?`, and two of K's helpers are `List.map` at an accessor (`k/inductive.shard`
`all_names`, `ctor_names`), each an instance of the view's text, read by a build and by the
Rust bootstrap. And a name's text is the library's own: the symbol file
(`v3/kernel/sym.shard`) and the helper file import the text module's view (`string/`) — K
makes a name of a literal's bytes by `String.fromUTF8Nats`, reads a name of the export by
`String.fromUTF8?`, joins the names it composes by `String.append`, `String.ofNat` and
`String.ofInt` — and by the same three writes what it prints: a name, a level, a term, a
verdict's line, the counts —, compares two names by `String.beq`, orders two by
`String.compare` and reads a name's bytes by `String.toUTF8` and the byte array's
`ByteArray.toNats` (`docs/LAW.md` §4). A text is a run of the library's bytes, so the text
module's programs call the byte array's and the byte's (`bytearray/`, `uint/`), and the
text's and the byte array's run their lists by the list module's, the list K's own files
hold: a list goes between them as it is. And the toolchain's programs reach the host by
`host.shard`, as every program an engine runs does: K's import and the replay's command
print a line through it, and the host's lists being Init's, the host file crosses
(`list_init.shard`). So `host.shard`, `list_init.shard` and the four modules are in the
closure of every toolchain program, and `init_list.shard` in none: a build reads them as
programs alone, as it reads K (`LANGUAGE.md`, `--unchecked`), the modules linked by reach
(`v3/build.sh`), the Rust bootstrap reads them by the table of Init's facts
(`v3/kernel/init.facts`), and `toolchain_check.sh` checks them with K's sources.

## `init_list.shard`

The older route: the list functions here are Init's own, each given its program by a `realize`,
and the file is a plain one, whose bodies a consumer's proof can step into. It is what runs
wherever a list function of Init's is called: what the compile system proves of and
compiles, and every program of the tree that is not on the library's list run their lists by
these programs, each until it moves to the library's own list (the host file's lists are
Init's too, and it calls no function on them but the crossing's two), a module behind a view whose functions are the
library's under Lean's words (`list/`, below; `std.list.List.append`). The modules here do
not: the text's and the byte array's views are stated over the library's list, and neither
implementation imports this file.

**Programs for Init's functions.** `List.length`, `List.append`, `List.reverseAux`, `List.reverse`,
`List.take`, `List.drop`, `List.get?Internal`, `List.getD` and `List.get` each have a body here and
the equations `NAME.realize_1`, `NAME.realize_2` as theorems. `take` and `drop` recurse on the list
where Init recurses on the count; their equations are `take_nil_eq`, `take_cons_eq`, `drop_nil_eq`,
`drop_cons_eq`, proven by cases on the count. `get?Internal` tests the index with an `if`
(`get_opt_nil`, `get_opt_cons`). `Option.getD` is Init's match, written out. `List.get` takes its
index as a `Fin`; its nil row is refuted with `absurd` and its cons
row carries the bound into the tail by `get_bound`.

**Functions that take a function.** `List.map`, `List.filter`, `List.foldl`, `List.foldr`,
`List.any` and `List.all` are templates: each is defined once over an arbitrary function, and a
caller that passes a named function, a partial application, a lambda or a structure's field gets a
compiled instance (`v3/examples/template/`). `filter`'s cons equation is by Init's
`List.filter_cons`.

**Lemmas.** Twenty-four `list_*` theorems give Init's list facts under short names; each is one
citation:

| theorem | Init's name |
|---|---|
| `list_append_nil_left`, `list_append_cons`, `list_append_nil_right`, `list_append_assoc` | `List.nil_append`, `List.cons_append`, `List.append_nil`, `List.append_assoc` |
| `list_rev_nil`, `list_rev_cons`, `list_rev_append`, `list_rev_rev` | `Eq.refl`, `List.reverse_cons`, `List.reverse_append`, `List.reverse_reverse` |
| `list_len_nil`, `list_len_cons`, `list_len_nonneg`, `list_len_append`, `list_len_rev` | `Eq.refl`, `Eq.refl`, `Nat.zero_le`, `List.length_append`, `List.length_reverse` |
| `list_take_nil`, `list_take_zero`, `list_take_succ_cons`, `list_take_le`, `list_take_len` | `List.take_nil`, `List.take_zero`, `List.take_succ_cons`, `List.length_take_le'`, `List.length_take_of_le` |
| `list_drop_nil`, `list_drop_zero`, `list_drop_succ_cons`, `list_drop_len`, `list_drop_le`, `list_drop_shortens` | `List.drop_nil`, `List.drop_zero`, `List.drop_succ_cons`, `List.length_drop`, then `Nat.sub_le` and `Nat.sub_lt` |

**What Init lacks.** `sum_append` at `Nat`, by induction: Init's `sum_append` asks for an instance
the loader's instance table does not hold (`Std.LawfulLeftIdentity`). A sorted list: `insert`,
`mem_insert`, `insert_sorted`, and `Sorted`, the type `Subtype (List.Pairwise Nat.le)`, with
`sorted_insert` keeping the proof. `Sorted` is named by a `def` because a `fn` signature reads
`@Subtype` at the wrong universe. `sorted_nil` is the empty one.

## `tie/init_bytes.shard`

Lean's bytes, as the tie's files need them: `UInt8` and `ByteArray` are Init's types HERE,
each represented by its one runtime field — a byte runs as an integer below 256, a byte array
as a list. The tie's files beside it cite it (`tie/init_string.shard`, `tie/init_utf8.shard`,
`tie/string.shard`, `tie/char.shard`). No program imports it: a program's byte and run of
bytes are the library's own, the two modules below (`uint/`, `bytearray/`), which a file never
opens beside a line that opens Lean's two (`ambiguous_name`).

| name | what it is |
|---|---|
| `BitVec.toNat`, `UInt8.toNat` | Init's own functions, each `realize`d by its body written out: projections of rows |
| `Byte.ofNat n` | `n mod 256` as a byte of Lean's; `Byte.ofNat_eq` says it is Init's `UInt8.ofNat` |
| `Bytes.ofList`, `Bytes.toList` | a byte array of Lean's from and to a list of its bytes; `Bytes.ofList_toList` is a theorem |
| `Bytes.ofNats`, `Bytes.toNats` | a byte array of Lean's from and to a list of numbers |

## `tie/init_string.shard`

Lean's text, for the tie (`tie/string.shard`, below): no program of the tree imports this file
or the next, and a literal in them would be the library's text, so a text of Lean's is built
there by Lean's own functions (`String.ofList`).

Init's `String` is a byte array with the proof that its bytes are UTF-8, and runs as the list of
those bytes. This file gives Init's own text functions their programs: each is `realize`d by a
body, and K checks that Init's definition equals it.

| Init's function | its body here | how the two are tied |
|---|---|---|
| `String.append`, `String.utf8ByteSize`, `String.ofList` | Init's value written out; a `String` is made by its constructor with the proof Init's definition gives (`ByteArray.IsValidUTF8.append`, `String.ofList._proof_1`) | by computation |
| `ByteArray.append`, `ByteArray.size`, `ByteArray.empty`, `Array.size` | list operations | by computation |
| `List.toByteArray` | the list itself | Init's `List.toList_data_toByteArray` |
| `String.utf8EncodeChar` | Init's tests of the scalar value, written out | by computation |
| `List.utf8Encode` | a walk of the list, a character's bytes before the rest's | Init's `List.utf8Encode_nil`, `_cons`, `_singleton` |
| `Char.toNat`, `UInt32.toNat` | projections | by computation |
| `Char.ofNat` | a bound tested at a time, the character built by its constructors | cases on the three decisions |
| `UInt8.ofNat` | `Byte.ofNat` (`tie/init_bytes.shard`) | by computation |
| `Nat.digitChar`, `Nat.toDigits`, `Nat.repr` | Init's value written out | by computation |
| `Nat.toDigitsCore` | `Tie.digitsCore`, a function by a measure (the fuel), its descent proven | induction on the fuel |
| `Int.repr` | a test of the sign, the digits of the absolute value | cases |
| `String.decEq` | the decision itself, over the two texts' bytes compared a byte at a time (`Tie.bytesEq`, a byte by the projections of its rows: no call a byte) | any two decisions of one proposition are equal (`Subsingleton.elim`) |
| `ByteArray.get` | the element of the array's list at the index, by `List.getD`; it takes no evidence | Init's `List.getElem_eq_getD` |
| `Array.push` | the append of a list of one | Init's `List.concat_eq_append` |
| `Char.utf8Size` | Init's tests of the 32-bit value, on its number | by computation |
| `UInt8.land`, `UInt8.toUInt32`, `UInt32.ofNat`, `UInt32.lor`, `UInt32.shiftLeft` | the operation on the numbers, the result built by its constructors with Init's own evidence that it is in range | by computation |

Its own names: `Tie.bytes` (a text's bytes as a list — the projections of three rows, no code),
`Tie.bytesEq` with `bytesEq_refl` and `bytesEq_sound`, `Tie.digitsCore`.

Two rules a body here follows. A `realize`'s signature names no evidence. A function of Init
that needs its own to build its value (`Char.ofNatAux`, `BitVec.ofNatLT`, `Option.get`) has no
body, and its caller builds the value by constructors or goes another way; one that takes
evidence and whose value does not turn on it has a body that takes none, and the theorem of
its equation takes the evidence (`ByteArray.get`). And a library file in a toolchain program's
closure can call no function of its own that takes evidence: a build's load does not read such a
call (`docs/OPEN.md` §1). The text module has two that take it (`String.fromUTF8`,
`String.fromUTF8Nats`), and its own code makes a text by the constructor, the evidence in place.

`(= s t)` at two of Lean's `String`s has no row in the elaborator's table of decisions: a
program tests two of the library's texts, by the decision the text module's view registers,
and `String.decEq` is called by its name where the tie needs it. A `Char` and a `UInt32` run
as their number: no cell.

Not here: Init's functions that DECODE — `String.fromUTF8?`, `String.toList`,
`String.length` —, which are `tie/init_utf8.shard`'s. A file that imports this one alone does not pay
for Init's UTF-8 theory.

## `tie/init_utf8.shard`

Init's text decoded: a text from bytes, a text's characters, its length. Each function is Init's
own, `realize`d by a body that follows Init's definition — an index into the byte array, a test
of a byte's bits, a loop that goes on at the index after a character.

| Init's function | its body here | how the two are tied |
|---|---|---|
| `isInvalidContinuationByte`, `parseFirstByte` (under `ByteArray.utf8DecodeChar?`), `UInt8.utf8ByteSize` | Init's tests of a byte's bits, on the byte's number | Init decides two bytes' equality (`==`, `!=`, `=`); that is the equality of their numbers, by cases on it (`byte_bne_eq`, `beqIf_eq`, `eqIf_eq`) |
| `assemble₂Unchecked`, `assemble₃Unchecked`, `assemble₄Unchecked` | Init's value: `UInt8.land`, `UInt32.shiftLeft`, `UInt32.lor` | by computation |
| `assemble₂`, `assemble₄`, `verify₂` | Init's value, its comparisons of 32-bit words on their numbers; a character made by its constructor with the proof Init's definition gives | by computation |
| `assemble₃`, `verify₃`, `verify₄` | a bound tested at a time where Init decides a conjunction | cases on the bounds |
| `ByteArray.utf8DecodeChar?`, `ByteArray.validateUTF8At` | the byte at the index, then `Tie.decodeFirst` / `Tie.validFirst`: its bits tested, the bytes after it each at its index | Init's match on the byte's class hands each row the equation it was taken by; at a class known the match is that row (`fb_match_done`, …), and the class is known from the bits (`pfb_done`, …) |
| `ByteArray.validateUTF8.go`, `ByteArray.utf8Decode?.go` | `Tie.validGo`, `Tie.decodeGo`: functions by a measure, the bytes left, their descents proven | Init's are by well-founded recursion on the same measure: induction on it, by Init's own unfolding (`go.eq_def`) |
| `ByteArray.validateUTF8`, `ByteArray.utf8Decode?` | the loop from index 0 | by computation |
| `String.fromUTF8?` | the validator run, the text made by Init's theorem that the validator is right (`ByteArray.validateUTF8_eq_true_iff`) | cases on the validator's answer |
| `String.Internal.toArray` | the decoded array, or an empty one that no text reaches (`Option.getD`) | Init's `Option.get_eq_getD` |
| `String.toList`, `String.length` | Init's value | by computation |

Its own names: `Tie.decodeFirst`, `Tie.validFirst`, `Tie.validGo`, `Tie.decodeGo`; and for
the proofs alone `Tie.bne`, `Tie.beqIf`, `Tie.eqIf` (Init's three forms of a test of two
bytes, so that a statement can be restated in them) and `Tie.optCase`.

What it costs. To check: a load that checks every proof and names one of these functions
checks the part of Init's UTF-8 theory the proofs rest on — this file loads in about half a
minute and three gigabytes on the loader's binary, six minutes on the bootstrap, where
`tie/init_string.shard` takes seconds. That is a load with no record of the replay beside the export,
and CI's check of the toolchain's sources; where the record stands a load that checks takes a
theorem of Init by its statement, as a build's read does, and the theory is not checked again
(`docs/KERNEL.md`, "How Init gets in"). To
run: Init's loops go by an index, and on today's engines a byte array is a list — a byte at
an index costs the index, the array's size its length, each asked again at every character —
so `String.fromUTF8?`, `String.toList` and `String.length` cost the square of a text's length.
Nothing of the tree runs them but the tie's proofs' statements.

## `string/`: the library's text, a module

`string/mod.req.shard` is the view and all a consumer knows; `string/string.shard` implements it.
A consumer writes `(import "…/std/string")` and `(use std.string)` — or holds a string literal,
and is given the view —, and names no directory to run its program: the loader links the
implementation by reach (`docs/LANGUAGE.md`, "Linked by reach"). A load whose root holds no `std`
is given where the library lies (`--std-root DIR`, the directory that holds `std`): every
path that begins `std/` is read there, under the names it has in every load. The module's own files name
nothing of LEAN's text — no `Init.String`, `Init.ByteArray`, `Init.UInt8` or `Init.Char`: the
`String` and the `Char` they declare are the library's, and the `ByteArray` a text's bytes are
is the library's too (`bytearray/`, whose view this one imports). Nor do they name anything of
Lean's lists: every list a function of the view takes or answers, and every list in a
requirement or in a definition it states in full, is the library's `List` (`list/`, whose view
this one imports and opens) — `List` in the tables below is that one. The directory loaded
alone, with the byte array's, the byte's and the list's under it, cites no constant of Lean's
`List`: the table of Init's facts the loader prints for it has 75 rows, and none names `List`
(`std_test.sh`).

**What the view states in full** — definitions a consumer's proof may unfold and K computes:

| name | what it is |
|---|---|
| `utf8_one`, `utf8_cont`, `utf8_two`, `utf8_three`, `utf8_four` | the tests of a character's bytes, Unicode's table of well-formed byte sequences (§3.9, table 3-7): one byte; a byte that goes on a character; the first of two; the first two of three and of four |
| `Utf8` | WHAT WELL-FORMED UTF-8 IS: a predicate on the library's list of numbers, a byte's number each, with a rule for the empty list and for a character of each length before a list that is |
| `utf8_lead2`, `utf8_lead3`, `utf8_lead4`, `utf8_go`, `utf8_ok` | a decision for it, a byte a step |
| `String.toDigitsCore`, `String.natDigits`, `String.intDigits` | a number's decimal digits as bytes: Lean's `Nat.toDigitsCore` at base ten, and `Int.repr`'s sign |
| `String.isPrefixOf` | whether one list of bytes begins another |
| `String.isInfixOf` | whether one list of bytes stands somewhere in another |
| `String.digitsVal`, `String.natOfDigits`, `String.intOfDigits` | the number a list of digit bytes spells, nothing where a byte is no digit or there is none; an integer's, a `-` first for one below zero |

The definitions are stated of NUMBERS, and the rules bound every one below 256. A text's bytes
are a run of the library's bytes, `(String.toUTF8 s)`, a `ByteArray`; their numbers are
`(ByteArray.toNats (String.toUTF8 s))`. A requirement is stated over the byte array's own
function where it has the one meant — two runs joined, a run's size, a piece cut out, the
order — and over these definitions, at the numbers, everywhere else.

**What it keeps opaque.** `(sig type String)`: in the implementation a structure, the run of
bytes and the proof that its numbers are `Utf8`. A consumer cannot make one but by the view's
functions, nor take one apart.

| function | binders, result | the requirement that states it |
|---|---|---|
| `String.fromUTF8` | `((b ByteArray) (h (Utf8 (ByteArray.toNats b)))) String` | `String.toUTF8_fromUTF8`: its bytes are `b` |
| `String.toUTF8` | `((s String)) ByteArray` | `String.valid`: their numbers are `Utf8`; `String.ext`: two texts of the same bytes are one |
| `String.fromUTF8?` | `((b ByteArray)) (Option String)` | `String.fromUTF8?_some`: a text it answers has the bytes `b`; `String.fromUTF8?_isSome`: it answers one exactly where `utf8_ok` says yes of `b`'s numbers |
| `String.fromUTF8Nats` | `((bs (List Nat)) (h (Utf8 bs))) String` | `String.toUTF8_fromUTF8Nats`: the numbers of its bytes are `bs`. What a string literal is: the bytes written, as numbers, with the decision's evidence |
| `String.append` | `((s String) (t String)) String` | `String.toUTF8_append`: its bytes are the two texts' joined, `ByteArray.append` |
| `String.join` | `((ss (List String))) String` | `String.join_nil`, `String.join_cons`: no texts are the empty text; a text and more are the text and then the rest joined |
| `String.intercalate` | `((sep String) (ss (List String))) String` | `String.intercalate_nil`, `String.intercalate_one`, `String.intercalate_cons`: none the empty text, one itself, a text and more the text, the separator and the rest |
| `String.utf8ByteSize` | `((s String)) Nat` | `String.utf8ByteSize_is`: the size of its bytes, `ByteArray.size` |
| `String.beq` | `((s String) (t String)) Bool` | `String.eq_of_beq`, `String.beq_self` |
| `String.decEq` | `((s String) (t String)) (Decidable (= s t))` | none: a decision carries its proof. The view REGISTERS it, `(derive String (eq by String.decEq))`, so `(if (= s t) …)` at two texts is its call in every file that sees the view |
| `String.compare` | `((s String) (t String)) Ordering` | `String.compare_is`: `ByteArray.compare` of the two texts' bytes, byte by byte, a prefix first. The view REGISTERS it, `(derive String (ord by String.compare))`: the derived ordering of a type that holds a text calls it, and a sort matches on what it answers |
| `String.ofNat`, `String.ofInt` | `((n Nat)) String`, `((i Int)) String` | `String.toUTF8_ofNat`, `String.toUTF8_ofInt`: the numbers of its bytes are the digits the definitions give |
| `String.toNat?`, `String.toInt?` | `((s String)) (Option Nat)`, `((s String)) (Option Int)` | `String.toNat?_is`, `String.toInt?_is`: `String.natOfDigits`, `String.intOfDigits` of the bytes' numbers — a digit or more, a `-` first for an integer, and nothing else; `String.toNat?_ofNat`, `String.toInt?_ofInt`: what `String.ofNat` and `String.ofInt` write is read back |
| `String.startsWith`, `String.endsWith` | `((s String) (p String)) Bool` | `String.startsWith_is`, `String.endsWith_is`: `String.isPrefixOf` of the bytes' numbers |
| `String.contains` | `((s String) (sub String)) Bool` | `String.contains_is`: `String.isInfixOf` of the bytes' numbers; every text holds the empty one |
| `String.take?`, `String.drop?` | `((s String) (i Nat)) (Option String)` | `String.take?_is`, `String.drop?_is`: within the text's size, `String.fromUTF8?` of the piece of its bytes before `i`, of the piece from it on (`ByteArray.extract`); else nothing |
| `String.dropPrefix?`, `String.dropSuffix?` | `((s String) (p String)) (Option String)` | `String.dropPrefix?_is`, `String.dropSuffix?_is`: the cut where the test holds |
| `String.splitOn` | `((s String) (sep String)) (List String)` | `String.intercalate_splitOn`: its pieces with the separator between each two are the text. Where it cuts is not stated |
| `String.replace` | `((s String) (old String) (new String)) String` | `String.replace_is`: `new` between the pieces `String.splitOn` cuts at `old` |

And of the definition: `utf8_ok_sound` — where the decision says yes the bytes are `Utf8`, so
`(utf8_ok_sound BYTES (Eq.refl Bool.true))` is the evidence of bytes written out, K evaluating
the decision —; `utf8_ok_complete` — the decision says yes on every list that is `Utf8`, so a
text's own bytes are read back as a text —; `utf8_append`, valid bytes joined are valid; and
where a character's first byte lies by the test it passes, with the byte after it one that
goes on a character: `utf8_two_range` (194 to 223), `utf8_three_range` (224 to 239),
`utf8_four_range` (240 to 244).

A second decision stands beside `utf8_ok` for bytes written out: `utf8_ascii`, true where
every byte is below 128, by `List.rec` — K evaluates it a byte a step with nothing carried —,
with `utf8_ascii_sound`, that such bytes are `Utf8`. It is no program (it has no `realize`):
it is what the evidence of a string literal rests on (`docs/LANGUAGE.md`, "A string literal
is the library's text"; `v3/examples/string/literal_main.shard`), a literal with a byte from
128 up resting on `utf8_ok_sound`.

**A character is stated in full.** `Char` is a structure of the view, `(structure Char () (val
Nat) (valid (Char.isScalar val)))`: a Unicode scalar value — a code point that is no
surrogate — and the evidence that it is one, `Char.isScalar` being Lean's `Nat.isValidChar`
written out. A consumer builds one by its constructor and reads its number by `Char.val`;
the proof field is no part of a program. `Char.ok` is the definition's decision
(`Char.ok_sound`, `Char.ok_complete`), so `(Char.mk N (Char.ok_sound N (Eq.refl Bool.true)))`
is the character of a number written out, K evaluating the decision; `Char.ext` makes two
characters of one number one.

| function | binders, result | the requirement that states it |
|---|---|---|
| `Char.ofNat?` | `((n Nat)) (Option Char)` | `Char.ofNat?_some`: a character it answers has the number `n`; `Char.ofNat?_isSome`: it answers one exactly where `Char.ok n` |
| `Char.decEq` | `((a Char) (b Char)) (Decidable (= a b))` | none: a decision carries its proof. The view REGISTERS it, `(derive Char (eq by Char.decEq))`: `(if (= c d) X Y)` at two characters calls it |
| `Char.isWhitespace`, `Char.isUpper`, `Char.isLower`, `Char.isAlpha`, `Char.isDigit`, `Char.isAlphanum` | `((c Char)) Bool` | `Char.isWhitespace_is` and the like: Lean's tests of those names over the ASCII range, written out over `Char.val` |

**A text is its characters.** The bytes of a character are a definition of the view,
`Char.utf8` — the number's bytes by its range, six bits to a byte after the first (Unicode's
table 3-6; Lean's `String.utf8EncodeChar`) —, and `String.utf8Encode` those of a list of
characters, one after the other.

| function | binders, result | the requirement that states it |
|---|---|---|
| `String.ofList` | `((cs (List Char))) String` | `String.toUTF8_ofList`: the numbers of its bytes are `(String.utf8Encode cs)` |
| `String.toList` | `((s String)) (List Char)` | `String.ofList_toList`, `String.toList_ofList`: it and `String.ofList` are each the other's inverse |
| `String.singleton` | `((c Char)) String` | `String.singleton_is`: the text of the list of that one character |
| `String.push` | `((s String) (c Char)) String` | `String.push_is`: `s` with the character's text after it |
| `String.front?` | `((s String)) (Option Char)` | `String.front?_is`: the first of its characters, `List.head?` of them |
| `String.replicate` | `((n Nat) (c Char)) String` | `String.replicate_is`: the text of `(List.replicate n c)`. The library's own: Lean's text has no function of this name (its `String.pushn` puts a character after a text a number of times) |

Inside, `String.toList` is a decoder a byte a step (`chars_go`: the bytes of the character
still to come, and the number its bytes so far have given), each number made a character
through `Char.ofNat?`; that the encoding of scalar values is `Utf8` is arithmetic on a
number as sixty-four of its quotient and its remainder, and that the decoder gives a text's
own bytes back goes by the definition's rules, a rule a case. `String.front?` decodes the
whole text to answer its first character.

**Inside.** Each definition of the view gets its program by a `realize` with the definition's
own body; the digits' definition matches on its fuel, which a program cannot, so its program
is `digits_go`, held equal to it. A text is made by the structure's constructor with the proof
in place. What is asked of a text's bytes as a run is the byte array's own function — two
texts joined, a text's size, a piece cut out, equality and the order —; what a definition
states of numbers runs on the run's numbers, and a text made of numbers is the run of them
(`ByteArray.ofNats`), which gives them back where they are `Utf8`, each then below 256
(`nats_ofNats`): a pass over the bytes each way, which a program at the bytes themselves,
proven equal, would spare. A cut is the piece decided again (`String.fromUTF8?`); `String.splitOn` goes on with the
text after a separator and is a function by a measure, the count of the text's bytes, its
descent `drop?_lt`. That its pieces put back are the text goes by induction on that count
(`split_law`): each of its fallbacks answers the text alone, and where the search answers a
place, the bytes before it, the separator's and the bytes after are the text's. A number
written is read back by three facts of the digits — onto a list they are the digits and then
the list, bytes after digits are read on from the digits' number, a digit's byte adds its
digit — and induction on the fuel. `String.replicate` is a loop that counts down, held to be
the list's `List.replicate`. The implementation is a consumer of the list's view, as of the
byte array's: the list's type is stated in full, so a function here matches on a list and a
proof takes one apart; the signatures it calls — `List.append`, `List.drop`, `List.take`,
`List.length`, `List.head?`, `List.replicate` — are never opened, and a proof step about one
cites a law of that view, `(rw List.cons_append)` (rule 18). Its proofs rest on the two
views' parameters, which the link leaves under no theorem (`std_test.sh`). The lists'
programs are the list module's.

**A string literal is this type**, in every file, and the toolchain's sources stand on it:
K's names (`v3/kernel/sym.shard`), every printer's text, the facilities' messages. A file
that holds a literal is given the view without an import, and its program runs with no
directory named: the loader links the module's implementation by reach, as every view's
(`docs/LANGUAGE.md`, "A string literal is the library's text", "Linked by reach").

The files of the modules under this one (`bytearray/`, `uint/`, `list/`) hold no string literal
and must hold none: this module's view imports theirs, and a file that holds a literal is given
this module — the two would import each other (`docs/OPEN.md` §1).

**Not here** (`docs/OPEN.md` §3): where `String.splitOn` cuts, as a requirement — that its
pieces put back are the text fixes no cut. A command's arguments as texts are the host
file's (`host.shard` `args_text`).

What it costs to check: the module's own proofs, three tenths of a load of its example; nothing of
Init's UTF-8 theory, which the files above name (`docs/DECISIONS.md`, Files, modules and views).

## `tie/string.shard`: the library's text is Lean's

Proofs alone, in a file no program's file imports: a consumer of the text module loads none of
Lean's theory of text, and CI checks this file with the library's (`docs/LAW.md` §6, 58 and
61). It is a consumer of the module — it sees the view and cites its requirements — and the
link leaves no parameter under its theorems. It stands on the bytes' tie beside it
(`tie/bytes.shard`): a text's run of bytes is taken to Lean's byte array by `ByteArray.toInit`
and back by `ByteArray.ofInit`, and Lean's byte array and the list of its bytes' numbers for
one another by `Bytes.toNats` and `Bytes.ofNats` (`tie/init_bytes.shard`).

Two kinds of list meet in it too. What the view states over a list — what well-formed UTF-8
is, a number's digits, a list of texts — it states over the library's (`list/`); a byte
array's bytes and numbers, a `String`'s characters and the list Lean's `String.join` takes are
lists of Lean's. Where a statement has both, the library's list is taken to Lean's by
`List.toInit` and Lean's to the library's by `List.ofInit` (`list_init.shard`), and
`tie/list.shard` carries a list's function across (`List.toInit_map`). In this file `List`,
`cons` and `nil` written bare are the library's, and Lean's are written in full (`Init.List`,
`Init.List.cons`).

| theorem | says |
|---|---|
| `validateUTF8_eq_utf8_ok` | Lean's validator of a byte array is the module's decision of its bytes' numbers, their list taken to the library's |
| `utf8_iff_isValidUTF8` | so a byte array's numbers, as a list of the library's, are `Utf8` exactly where the array is Lean's `ByteArray.IsValidUTF8` |
| `toNats_ofNats_of_utf8`, `ofNats_toNats`, `isValidUTF8_ofNats` | a `Utf8` list, taken to Lean's, is a list of bytes — to a byte array and back —, and its byte array is valid for Lean |
| `utf8_iff_isValidUTF8_ofNats` | of ANY list of numbers: it is `Utf8` exactly where, taken to Lean's, it goes to a byte array and back and that array is valid for Lean |
| `String.toInit`, `String.ofInit`; `String.ofInit_toInit`, `String.toInit_ofInit`, `String.toInit_inj` | the two types, each the other's: definitions for the statements, with no program |
| `toNats_toInit`, `toNats_ofInit`, `toInit_eq_ofNats` | a run of the library's bytes and Lean's byte array of it have the same numbers, either way, the run's list of them taken to Lean's; so `isValidUTF8_toInit` and `utf8_ofInit`: one is `Utf8` by its numbers exactly where the other is valid for Lean |
| `String.toInit_fromUTF8` | `String.fromUTF8` of a run of bytes with its evidence is Lean's `Init.String.fromUTF8` of that run's byte array with its own |
| `String.toInit_fromUTF8Nats` | `String.fromUTF8Nats` of numbers with their evidence — a string literal — is Lean's `Init.String.fromUTF8` of the byte array of those numbers, their list taken to Lean's |
| `String.toByteArray_toInit`, `String.toUTF8_ofInit`, `String.toByteArray_toInit_ofNats` | `String.toUTF8`: a text's bytes are its Lean `String`'s, and a Lean `String`'s its text's, each run taken to the other type's; and a Lean `String`'s byte array is the array of the numbers of its text's bytes, their list taken to Lean's |
| `String.toInit_append` | `String.append` is `Init.String.append` |
| `String.toInit_join`, `String.toInit_intercalate` | `String.join` is `Init.String.join` and `String.intercalate` is `Init.String.intercalate`, each of the list of texts taken to Lean's, every text of it taken to Lean's |
| `String.utf8ByteSize_toInit` | `String.utf8ByteSize` is `Init.String.utf8ByteSize` |
| `String.beq_iff_toInit_eq` | `String.beq` says yes exactly where the two Lean `String`s are one |
| `String.map_toInit_fromUTF8?` | `String.fromUTF8?` of a Lean byte array's run is `Init.String.fromUTF8?` of the array |
| `String.toInit_ofNat`, `String.toInit_ofInt` | `String.ofNat` is `Init.Nat.repr` and `String.ofInt` is `Init.Int.repr` |

The nine cuts have no row (`String.startsWith`, `endsWith`, `contains`, `take?`, `drop?`,
`dropPrefix?`, `dropSuffix?`, `splitOn`, `replace`): a text is cut by functions of the
library's own, where Lean's of those names go by positions, slices and patterns (ruling 58).
Nor have the digits read (`String.toNat?`, `String.toInt?`), which take less than Lean's — no
`_` between digits (ruling 43) —, the order (`String.compare`: that bytes compared are
characters' numbers compared is unproven, nobody needing it), and `String.replicate`, of
which Lean's text has no function.

How it goes. Lean's validator walks a byte array by an index, tests a first byte's bits, puts
a character's bits together as a 32-bit word and tests that value's range; the module's
decision walks a list and tests each byte's range. `tie/init_utf8.shard` holds Lean's loop and
tests as equations over a byte's number, and the tie cites them; it and `tie/init_string.shard`
stand beside the tie for that, as the programs Lean's functions would run as, which nothing
runs — the older route. Their equations taken into the tie as plain theorems, and the two files
deleted, is proof work nobody needs yet (`docs/OPEN.md` §3).
A fact of one byte, or of a class's first byte and the six
bits after it, is tried on every such number, K running the test (`all_below`); an assembled
value is arithmetic on its bytes' low bits, and the bits the later bytes add cross none of the
bounds. To check: the tie with the module is 55 ×10⁹ instructions on the loader's binary,
about six seconds, and a minute and a half on the bootstrap.

## `tie/char.shard`: the library's character is Lean's

Proofs alone, as the text's tie, and on it (it imports `tie/string.shard` for the two types
of a text and for a list of numbers as a byte array). In it `Char` and `String` are the
library's, Lean's are written in full. A list of characters and the numbers of a character's
bytes are lists of the library's in the view, and Lean's functions take lists of Lean's:
where a statement has both, the library's list is taken to Lean's by `List.toInit`
(`list_init.shard`), and `tie/list.shard` carries the list's functions across. `List`, `cons`
and `nil` written bare are Lean's in this file; the library's are written in full
(`std.list.List.cons`).

| theorem | says |
|---|---|
| `Char.isScalar_eq` | the library's definition of a scalar value and Lean's `Nat.isValidChar` are one proposition |
| `Char.toInit`, `Char.ofInit`; `Char.ofInit_toInit`, `Char.toInit_ofInit`, `Char.toNat_toInit`, `Char.val_ofInit` | the two types, each the other's, the number kept: definitions for the statements, with no program |
| `Char.isWhitespace_toInit`, `Char.isUpper_toInit`, `Char.isLower_toInit`, `Char.isAlpha_toInit`, `Char.isDigit_toInit`, `Char.isAlphanum_toInit` | each class test is Lean's of that name |
| `Char.utf8EncodeChar_toInit`, `Char.toNats_utf8EncodeChar_toInit` | the bytes Lean encodes a character to are the numbers of `Char.utf8`, their list taken to Lean's, each as a byte, and back |
| `String.toInit_ofList`, `String.toList_toInit` | `String.ofList` is `Init.String.ofList` of the list taken to Lean's, each character taken to Lean's, and a text's characters, taken so, are Lean's `String.toList` of it |
| `String.toInit_singleton`, `String.toInit_push`, `String.map_toInit_front?` | Lean's functions of those names |

How it goes. Each type is a number with the evidence that it is a scalar value, Lean's
number a 32-bit word, and K sees through both constructions: the laws of the two maps are
`rfl`. Lean's class tests decide propositions where the library's test the number. Lean's
encoding takes a first byte's bits as a remainder by a power of 64 and the library's as a
quotient by 64 again, which below a range's bound are one. The bytes of a list follow a
character at a time, by induction on the library's list (`List.toInit_cons`, and
`List.toInit_append` for the bytes joined). The rest follows from Lean's own
lemmas of `String.ofList`, `String.toList`, `String.singleton`, `String.push` and
`String.front?`, the first character through the list's tie (`List.head?_toInit`). Not tied: `Char.ok` against Lean's decision, `Char.ofNat?`, `Char.decEq`.

## `uint/`: the library's byte, a module

`uint/mod.req.shard` is the view and all a consumer knows; `uint/uint.shard` implements it. A
consumer writes `(import "…/std/uint")` and `(use std.uint)`; its program is linked with the
implementation by the loader itself (`LANGUAGE.md`, "Linked by reach"). The module's own
files name nothing of LEAN's bytes: the `UInt8` they declare is the library's.

**A byte is stated in full.** `UInt8` is a structure of the view, `(structure UInt8 ()
(toNat Nat) (toNat_lt (< toNat 256)))`: a number and the evidence that it is below 256. A
consumer reads a byte's number by `UInt8.toNat` and builds one by a function below or by the
constructor with the evidence; the proof field is no part of a program. `UInt8.ext` makes
two bytes of one number one. No numeral and no operator stands at a byte: its number is
written, `(UInt8.ofNat 65)`, and what is computed is computed on numbers.

| function | binders, result | the requirement that states it |
|---|---|---|
| `UInt8.ofNat` | `((n Nat)) UInt8` | `UInt8.toNat_ofNat`: its number is `(mod n 256)` — Lean's function of that name |
| `UInt8.ofNat?` | `((n Nat)) (Option UInt8)` | `UInt8.ofNat?_some`: a byte it answers has the number `n`; `UInt8.ofNat?_isSome`: it answers one exactly where `(Nat.ble n 255)`. The library's own |
| `UInt8.decEq` | `((a UInt8) (b UInt8)) (Decidable (= a b))` | none: a decision carries its proof. The view REGISTERS it, `(derive UInt8 (eq by UInt8.decEq))`: `(if (= a b) X Y)` at two bytes calls it |
| `UInt8.compare` | `((a UInt8) (b UInt8)) Ordering` | `UInt8.compare_is`: the order of the two numbers. The view REGISTERS it, `(derive UInt8 (ord by UInt8.compare))`: the derived ordering of a type that holds a byte goes through it |

**Not here, each until something needs it** (`docs/LAW.md` §6, 69): arithmetic on a byte — its
rule is fixed: an operation is Lean's of its name, computed on the numbers and taken modulo
two to the width, with a requirement that says so —; and the other widths, `UInt16`,
`UInt32`, `UInt64`, each to be a type of this shape in this module.

## `bytearray/`: the library's run of bytes, a module

`bytearray/mod.req.shard` is the view, which imports the byte's and the list's;
`bytearray/bytearray.shard`
implements it. A consumer writes `(import "…/std/bytearray")`, `(import "…/std/uint")` where
it names a byte, and the two `use` lines. The module's own files name nothing of LEAN's
bytes: the `ByteArray` they declare is the library's. Every list the view states is the
library's `List` (`list/`): a consumer that takes a run's list apart is on that list —
`(import "…/std/list")`, `(use std.list)` —, and a file on Lean's lists crosses at the call,
`(List.toInit (ByteArray.toList b))`, `(ByteArray.ofList (List.ofInit l))` (`list_init.shard`,
below).

**What it keeps opaque.** `(sig type ByteArray)`: in the implementation a structure of one
field, the list of its bytes, and how the bytes are held may change with no consumer
touched. A consumer knows a run by THE LIST OF ITS BYTES, `ByteArray.toList`, which with
`ByteArray.ofList` is each the other's inverse; each function is a signature with a
requirement over that list, and a proof cites those (`unfold` and `reduce` do not step a
function of the view). Code that scans asks for the list once and recurses on it
(`v3/examples/bytes/bytes_main.shard` `count`, `shout`).

| function | binders, result | the requirement that states it |
|---|---|---|
| `ByteArray.ofList` | `((l (List UInt8))) ByteArray` | `ByteArray.toList_ofList`: its bytes are `l`. Lean's `List.toByteArray` |
| `ByteArray.toList` | `((b ByteArray)) (List UInt8)` | `ByteArray.ofList_toList`: the run of them is `b`; `ByteArray.ext`: two runs of the same bytes are one |
| `ByteArray.empty` | `() ByteArray` | `ByteArray.toList_empty`: no bytes |
| `ByteArray.size` | `((b ByteArray)) Nat` | `ByteArray.size_is`: the length of its bytes |
| `ByteArray.push` | `((b ByteArray) (x UInt8)) ByteArray` | `ByteArray.toList_push`: its bytes and then `x` |
| `ByteArray.append` | `((a ByteArray) (b ByteArray)) ByteArray` | `ByteArray.toList_append`: the bytes of `a` and then those of `b` |
| `ByteArray.get?` | `((b ByteArray) (i Nat)) (Option UInt8)` | `ByteArray.get?_is`: the byte at index `i` of its list, the list's `List.get?`; nothing past the end. The library's own: Lean's `ByteArray.get` takes the evidence that the index is in range. Lean's lemmas speak of a list's element as `getElem?`: the list's tie takes `List.get?` to Lean's `List.get?Internal` (`tie/list.shard` `List.get?_toInit`), and `List.get?Internal_eq_getElem?` is the step from there |
| `ByteArray.extract` | `((b ByteArray) (start Nat) (stop Nat)) ByteArray` | `ByteArray.toList_extract`: `(List.take (- stop start) (List.drop start …))` of its bytes — fewer where the run ends first, none where `stop` is not past `start` |
| `ByteArray.decEq` | `((a ByteArray) (b ByteArray)) (Decidable (= a b))` | none: a decision carries its proof. The view REGISTERS it: `(if (= a b) X Y)` at two runs calls it |
| `ByteArray.compare` | `((a ByteArray) (b ByteArray)) Ordering` | `ByteArray.compare_is`: `ByteArray.compareList` of the two lists, a definition the view states in full — byte by byte by their numbers, a prefix first. The view REGISTERS it as the type's ordering. The library's own: Lean's byte array has no order |
| `ByteArray.ofNats` | `((ns (List Nat))) ByteArray` | `ByteArray.toList_ofNats`: `(List.map UInt8.ofNat ns)`, each number modulo 256. The library's own, for the side that holds bytes as numbers: the host's, and a text's |
| `ByteArray.toNats` | `((b ByteArray)) (List Nat)` | `ByteArray.toNats_is`: `(List.map UInt8.toNat …)` of its bytes |

What follows of a run's NUMBERS is stated too, each a requirement a consumer cites in place of
deriving it — the text module's statements are over a text's bytes' numbers:

| requirement | says |
|---|---|
| `ByteArray.ofNats_toNats`, `ByteArray.toNats_ofNats` | a run's numbers make the run; the numbers of a run made of numbers are those numbers modulo 256 |
| `ByteArray.ext_nats` | two runs of the same numbers are one |
| `ByteArray.length_toNats` | a run's numbers are as many as its bytes: their length is `ByteArray.size` |
| `ByteArray.toNats_append`, `ByteArray.toNats_extract` | the numbers of two runs joined, and of a piece cut out, are the numbers joined and cut |

**Inside.** The run's one field is the library's list, and each function is the list's
(`list/`): the implementation is a consumer of that view, the list's signatures never opened,
and what a proof needs of one is a law of the view, cited (rule 18). The two functions
between a run and a list of numbers are loops that keep no frame of the stack for a byte
(`ofNats_onto`, `toNats_onto`), proven the view's maps. Two lists of bytes are compared a
byte at a time by their numbers (`bytes_eq`): that what it passes is one list goes by the
byte module's `UInt8.ext`. The implementation is a consumer of the byte's view too, so its
proofs rest on the two views' parameters, which the link leaves under no theorem
(`std_test.sh`). The order's definition gets its program by a `realize` with the
definition's own body.

**Run.** A program on these types runs on the three engines with nothing of an engine
changed: a byte is a cell of its number, a run of bytes a cell of its list (`docs/OPEN.md`
§3 has what that costs).

## `tie/bytes.shard`: the library's bytes are Lean's

No program is here and no file a program is made of imports this one: it is a consumer of
the two modules, proving from their views alone that they are Lean's `UInt8` and
`ByteArray`. Lean's names are cited in full (`Init.UInt8.toNat`, `Init.ByteArray.push`), the
library's stand bare. The list of a run's bytes is the library's (`list/`), and Lean's side
holds Lean's: where a statement names a list, the library's is taken to Lean's by
`List.toInit` and Lean's to the library's by `List.ofInit` (`list_init.shard`), and the
list's tie carries the list's function to Lean's of that name (`tie/list.shard`:
`List.toInit_append`, `List.toInit_take`, `List.toInit_drop`, `List.get?_toInit`,
`List.length_toInit`, `List.toInit_map`). `List`, `cons` and `nil` written bare are Lean's in
this file.

| theorem | says |
|---|---|
| `UInt8.toInit`, `UInt8.ofInit`; `UInt8.ofInit_toInit`, `UInt8.toInit_ofInit`, `UInt8.toInit_inj`, `UInt8.toNat_toInit`, `UInt8.toNat_ofInit` | a byte of the library's is a `UInt8` of Lean's and back, and the number is kept. Each type is a number with its bound — Lean's through a bit vector — and K sees through both: the laws are `rfl` and rest on no parameter |
| `UInt8.toInit_ofNat` | `UInt8.ofNat` is Lean's `UInt8.ofNat` |
| `UInt8.compare_toInit` | `UInt8.compare` is Lean's `compare` at `UInt8` (`Ord.compare` at `UInt8.instOrd`) |
| `ByteArray.toInit`, `ByteArray.ofInit`; `ByteArray.ofInit_toInit`, `ByteArray.toInit_ofInit`, `ByteArray.toInit_inj` | a run of bytes is a `ByteArray` of Lean's and back: Lean's two constructors over the list of its bytes taken to Lean's, each byte taken to Lean's |
| `ByteArray.toInit_eq`, `ByteArray.toInit_ofList` | a run taken to Lean's is Lean's `List.toByteArray` of its bytes, their list taken to Lean's, so `ByteArray.ofList` is that function of the list taken to Lean's |
| `ByteArray.data_toInit`, `ByteArray.toList_toInit` | the list of a run's bytes, taken to Lean's, is the list Lean's `ByteArray` holds, and the one Lean's `ByteArray.toList` answers — a loop by an index, followed by induction on the bytes left |
| `ByteArray.toInit_empty`, `ByteArray.size_toInit`, `ByteArray.toInit_push`, `ByteArray.toInit_append`, `ByteArray.toInit_extract` | `empty`, `size`, `push`, `append` and `extract` are Lean's of those names |
| `ByteArray.get?_toInit` | where the index is in range, the byte `ByteArray.get?` answers is the one Lean's `ByteArray.get` does |
| `ByteArray.toInit_ofNats` | the run of a list of numbers is Lean's `List.toByteArray` of Lean's bytes of them, the list taken to Lean's |

Not tied: `UInt8.ofNat?` and `ByteArray.compare`, of which Lean's library has no function;
and the two decisions of equality, each a decision of the proposition Lean's decides. A run's
numbers, `ByteArray.toNats`, are tied in the text's tie, which holds Lean's bytes as numbers
(`tie/string.shard` `toNats_toInit`).

## `list/`: the library's list, a module

`list/mod.req.shard` is the view and all a consumer knows; `list/list.shard` implements it. A
consumer writes `(import "…/std/list")`, `(use std.list)` and, for the two constructors bare,
`(use std.list.List cons nil)`; its program is linked with the implementation by the loader
itself (`docs/LANGUAGE.md`, "Linked by reach"). The module's own files name nothing of LEAN's
lists: the `List` they declare is the library's. `Nat`, `Bool` and `Option` are Lean's still.

Its consumers: the toolchain and K, and the programs written on the toolchain's view — the
two commands, the libraries and build programs of the compile system that a build runs, the
search's, a tactic library (`docs/SHAPE.md` §2); the text's and the byte array's modules
above, whose views are stated over it and whose implementations cite its laws; the ties;
its example
(`v3/examples/list/list_main.shard`) and the five examples of the text's and the byte array's
modules (`v3/examples/string/literal_main.shard`, `funcs_main.shard`, `module_main.shard`,
`chars_main.shard`, `v3/examples/bytes/bytes_main.shard`), which import it, open `std.list`
and prove of a list function by its laws, `(rw List.length_cons)`; and, through the crossing,
the host file and every file on Lean's lists that calls a function of those two views over a
list (`list_init.shard`, below). The host file, the formatter, the tree's other
programs, examples and pins are on Init's lists, a list function they call one of
`init_list.shard`'s programs, and so is what the compile system proves of and compiles,
which is not ported (`docs/LAW.md` §6, 68).
Each is to move.

**The type is stated in full.** `(type (List a) (nil) (cons a (List a)))`: a consumer builds a
list — the list form `(list a b c)` builds the `List` of the file's scope, this one under the
two `use` lines —, matches on it, recurses on it and proves by induction on it. A type may
hold a list of itself, and a size derives over such a type (`(derive Tree size)` in the
example); equality derives at an instance of a type with a parameter that a view states in
full (`v3/pins/loader/view_derive_params`).

**The functions that take a function are stated in full**, above the signatures so that the
implementation's functions may call them — Lean's definitions, `filter` testing by `if` where
Lean matches on the test:

| function | binders, result |
|---|---|
| `List.map` | `((f (-> a b)) (xs (List a))) (List b)` |
| `List.filter` | `((p (-> a Bool)) (xs (List a))) (List a)` |
| `List.foldl` | `((f (-> a b a)) (init a) (xs (List b))) a` |
| `List.foldr` | `((f (-> a b b)) (init b) (xs (List a))) b` |
| `List.any`, `List.all` | `((xs (List a)) (p (-> a Bool))) Bool` |

A running program holds no function values (`docs/LAW.md` rule 8), so each consumer makes its
own instance from the view's text, and the checker computes with it. What that shape costs:
`map`, `filter` and `foldr` run as the view states them and so return through each element —
the public text is the program. A function that takes a function cannot stand behind a
signature: the link joins finished programs and holds no template. And a definition stated in
a view with a hidden program proven equal to it is not built for a first-order function. An
instance taken directly at a view's SIGNATURE — `(List.map String.ofNat ns)` — is a program
without a definition (`why=no_l_identity`): a consumer names the signature in a function of
its file and passes that (`docs/OPEN.md` §1).

**The functions that take none are signatures with laws**, the implementation hidden and free
to change: each function's defining equations, under Lean's names, and the facts about it the
tree cites — thirty-five requirements, which a consumer's proof cites and no step reaches
behind (rule 18).

| function | binders, result | the requirements that state it |
|---|---|---|
| `List.length` | `((xs (List a))) Nat` | `List.length_nil`, `List.length_cons` |
| `List.append` | `((xs (List a)) (ys (List a))) (List a)` | `List.nil_append`, `List.cons_append`; `List.append_nil`, `List.append_assoc`, `List.length_append` |
| `List.reverse` | `((xs (List a))) (List a)` | `List.reverse_nil`, `List.reverse_cons`; `List.length_reverse`, `List.reverse_append`, `List.reverse_reverse` |
| `List.take` | `((n Nat) (xs (List a))) (List a)` | `List.take_zero`, `List.take_nil`, `List.take_succ_cons`; `List.length_take`, `List.take_of_length_le`: the first `n` elements, all of them where the list is shorter |
| `List.drop` | `((n Nat) (xs (List a))) (List a)` | `List.drop_zero`, `List.drop_nil`, `List.drop_succ_cons`; `List.length_drop`, `List.drop_drop`, `List.take_append_drop`: what is left after the first `n`, and leaving out twice is leaving out the two counts together |
| `List.get?` | `((xs (List a)) (i Nat)) (Option a)` | `List.get?_nil`, `List.get?_cons_zero`, `List.get?_cons_succ`: the element at an index, counted from 0, nothing past the end. Lean's `List.get?Internal` |
| `List.head?` | `((xs (List a))) (Option a)` | `List.head?_nil`, `List.head?_cons` |
| `List.replicate` | `((n Nat) (x a)) (List a)` | `List.replicate_zero`, `List.replicate_succ`; `List.length_replicate` |

And four laws of a function stated in full, over the signatures: `List.length_map`,
`List.map_append`, `List.map_take` and `List.map_drop` — a list cut and mapped is the mapped
list cut.

**Inside.** Every signature is a definition, and none keeps a frame of the stack for an
element: `length` counts up; `reverse` turns the list onto an empty one; `append` turns its
first list and turns that onto the second; `take` collects turned and turns back;
`replicate` puts the element onto what it has made; `drop` and `get?` are loops as their
equations read, and `head?` is one match. A loop's defining equations are proven of the loop,
from an invariant that says what it makes of what it carries; the further requirements follow
from the requirements above them, by induction on the list. Every law is proven, on Lean's
axioms alone.

**The example** (`v3/examples/list/list_main.shard`) is a consumer: lists built by the list
form, a recursion of its own on the constructors, a tree whose node holds a list of trees,
each signature called and each function stated in full taken at a named function or a lambda;
theorems of a signature by its laws, of a function stated in full by computing with it, and
of the two together by induction; twelve lines written.

## `list_init.shard`: two lists, and the crossing between them

A plain file, the module `std.list_init`. The library's list and Lean's `List` are two types
of one shape (`docs/LAW.md` rule 19): where a value goes from code on the one to code on the
other it is made again, a cell a cell.

| name | what it is |
|---|---|
| `List.toInit` | `((xs (List a))) (Init.List a)`: the library's list as Lean's |
| `List.ofInit` | `((l (Init.List a))) (List a)`: Lean's list as the library's |
| `List.toInit_nil`, `List.toInit_cons`, `List.ofInit_nil`, `List.ofInit_cons` | each conversion's two equations: `nil` to `nil`, a `cons` to a `cons` |
| `List.ofInit_toInit`, `List.toInit_ofInit` | each is the other's inverse |

Each conversion is a DEFINITION by structural recursion, so K computes it on a list written
out and a proof may close by `rfl`; the six theorems rest on no parameter. Each RUNS as a loop
that keeps no frame of the stack for an element — the cells put last first onto what is
carried, the list turned by the list module's `List.reverse` before or after —, so a file of
megabytes crosses on an engine whose stack is small. The loop is the definition's program by a
`realize` in this file, its equation proven here from the list view's laws (`toInit_loop`,
`ofInit_loop`): a `def` and its `realize` may stand in one plain file.

**Who crosses.** The host file, whose externs hand and take Init's lists (`host.shard`); a
derived rendering, once (`derive.shard`); and a file on Lean's lists that calls a function of
the text's or the byte array's view that takes or answers a list. Such a file writes the
crossing at the call — `(List.toInit (ByteArray.toList b))`,
`(ByteArray.ofList (List.ofInit l))`, `(List.toInit (String.splitOn s sep))`,
`(String.intercalate sep (List.ofInit xs))` — and opens `std.list_init` beside Lean's `List`.
It cannot open `std.list` too, a name two visible things answer being refused (`docs/LAW.md`
§6, 11), and needs no name of it. Each such call goes when its file moves to the library's
list; how many stand, and where, is `docs/OPEN.md` §3.

And a file on the library's list crosses where it meets the host's, opening `std.list_init`
beside `std.list` and naming Lean's list in full where it must (`Init.List`,
`Init.List.cons`): a command at its arguments — `(List.ofInit args)` of what `args_text`
answered, or the pattern on Lean's constructors in full —; the evaluator's driver where it
performs a host call (`v3/meta/ev.shard` `host_nats`, `host_held`); and a tactic library
at its entry, whose text the evaluator supplies as Lean's list of numbers and takes back
as one (`v3/examples/tactic/bool_split.shard` `solve`). These go when the host file moves.

The file that ties the list module to Lean's (`tie/list.shard`, below) imports this one and
states Lean's functions through the two conversions.

## `tie/list.shard`: the library's list is Lean's

No program is here and no file a program is made of imports this one: it is a consumer of
the module, proving from its view alone that each function is Lean's of its name, through the
two maps between the library's list and Lean's, `List.toInit` and `List.ofInit` of
`list_init.shard` above — the file a program crosses by, which proves each the other's
inverse. Lean's names are cited in full (`Init.List.length`), the library's stand bare. The
ties beside it import it and carry a list's function across by its theorems.

| theorem | says |
|---|---|
| `List.length_toInit` | a list's length is Lean's `List.length` of it |
| `List.toInit_append`, `List.toInit_reverse`, `List.toInit_take`, `List.toInit_drop`, `List.toInit_replicate` | Lean's functions of those names |
| `List.get?_toInit` | the element at an index is the one Lean's `List.get?Internal` answers, at every index |
| `List.head?_toInit` | the first element is the one Lean's `List.head?` answers |
| `List.toInit_map`, `List.toInit_filter`, `List.foldl_toInit`, `List.foldr_toInit`, `List.any_toInit`, `List.all_toInit` | the functions that take a function are Lean's of those names, at every function given |

How it goes. Both types are a `nil` and a `cons`, and the map to Lean's puts the one type's
constructor for the other's: its two equations, `List.toInit_nil` and `List.toInit_cons`,
are what this file cites of `list_init.shard`. A function's theorem is an induction on the
list (on the count, for `replicate`):
each case rewrites the library's side by the view's requirement for that constructor — the
function's defining equation under Lean's name, and no other requirement — or, for a function
the view states in full, by its own equation, and Lean's side by Lean's lemma of the same
name. So each signature is proven Lean's from its defining equations alone.

## `derive.shard`

A program derives equality, an ordering and a rendering for its own types with
`(derive TYPE CAPABILITY…)`; a field's procedure is the one registered for the field's type. `Nat`,
`Int` and `Bool` have built-in equality, `Nat` and `Int` a built-in ordering. This file registers
the rest: `Bool`'s ordering and rendering; the
library's text's rendering (`String.renderOnto`), its equality and its ordering being those
its own view registers; the renderers `Nat.renderOnto` and `Int.renderOnto`. The library's
byte and its run of bytes register their equality and their ordering in their own views
(`uint/`, `bytearray/`), and neither has a rendering. A file that renders imports
this one: the generated `T.render` answers a run of the library's bytes, made with
`ByteArray.ofNats` (`bytearray/`). The codes are gathered on Init's list, here and in what the
derivation generates, and `T.render` makes the library's list once at the end, where the run
is made: `(ByteArray.ofNats (std.list_init.List.ofInit (T.renderOnto a Init.List.nil)))`. This
file imports the crossing (`list_init.shard`), so a file that renders has it. A rendering is the value as source would write it, built onto a rest
(`T.renderOnto x rest`): a number in decimal, a text quoted with the reader's escapes. Numbers order
by `<`.

## `fresh.shard`

There is no effectful primitive. A function that needs fresh names takes a supply `(Fresh P)` and
returns the advanced one with its result: `Fresh.start prefix`, `Fresh.next s`. A name is the
supply's prefix and an index. `Fresh.next_ne` proves that two successive names of one supply differ.

## `host.shard`

THE OLDER PATH, frozen. A program is to reach the outside through the kernel's view at the level
of system calls (`v3/os/world`), the platform's functions ordinary libraries over it, where what
a call does is a law proven of the machine's model, with no axiom (`docs/LAW.md` rule 10, §6, 42
and 70); the compiled programs (`v3/compile/examples`) stand on it today. This file is what the
toolchain's own programs, `calc` and `shardfmt` still stand on. No host function is added to it
and no contract is added on its axioms; it is not to become a view over the seven externs, and
it goes with the host calls, in an arc of its own (`docs/OPEN.md` §3).

`(type World (World Nat))` and the seven host calls, each an `extern` on PLAIN DATA — a run of
bytes is a list of naturals, each below 256, beside Init's `List`, `Option`, `Prod`, `Bool`
and `Int` —, so that no engine knows a type of the library's: the Rust evaluator's handler
and the runtime's shims perform a call by the last component of its name, and the driver that
runs a program inside the loader (`v3/meta/ev.shard`) builds and reads every value by the type
declared here.

| call | signature |
|---|---|
| `get_args` | `((w World)) (Prod (List (List Nat)) World)` |
| `read_file` | `((path (List Nat)) (w World)) (Prod (Option (List Nat)) World)` |
| `read_range` | `((path (List Nat)) (off Int) (n Int) (w World)) (Prod (Option (List Nat)) World)` |
| `write`, `write_line` | `((bytes (List Nat)) (w World)) World` |
| `write_file` | `((path (List Nat)) (bytes (List Nat)) (w World)) (Prod Bool World)` |
| `exit` | `((code Int) (w World)) World` |

`read_range` answers a byte range of a file: at most `n` bytes from offset `off` — fewer at
the file's end, none past it — or `none` where the file cannot be read or `off` or `n` is
negative. A reader of a file too large to hold reads it so.

Below the externs, the same calls over the library's types, which are what a program writes:
a text is the library's `String` (`string/`) and a run of bytes its `ByteArray`
(`bytearray/`). The run is made of the host's list, and the list of a run, by the byte
array's own two functions (`ByteArray.ofNats`, `ByteArray.toNats`), whose laws a proof about a
program cites. Those two are stated over the library's list (`list/`) and the host's list is
Init's, so each function below that makes a run of the host's list, or the host's list of a
run, crosses, a cell a cell: `(ByteArray.ofNats (List.ofInit a))`,
`(List.toInit (ByteArray.toNats b))` (`list_init.shard`). Every list this file hands or takes
is Init's, as the externs' are — `args_bytes`, `args_text`, `texts_of_runs?`, `runs_of`: a
command line's arguments are a list of the host's. A file's CONTENT is a run of bytes: it is
input not yet read, and what reads it says where it is text.

| function | binders, result | what it is |
|---|---|---|
| `runs_of` | `((as (List (List Nat)))) (List ByteArray)` | the command line's arguments as the host gave them, each a run of bytes, `(ByteArray.ofNats (List.ofInit a))` |
| `args_bytes` | `((w World)) (Prod (List ByteArray) World)` | `get_args`, the arguments each a run, whatever the bytes |
| `texts_of_runs?` | `((bs (List ByteArray))) (Option (List String))` | every run of a list as a text, or `none` where one of them is no UTF-8 |
| `args_text` | `((w World)) (Prod (Option (List String)) World)` | the arguments, each a text; `none` where one of them is no UTF-8 — a usage error of the command that asked |
| `print`, `print_line` | `((s String) (w World)) World` | `write` and `write_line` of a text's bytes, `(List.toInit (ByteArray.toNats (String.toUTF8 s)))` |
| `write_bytes`, `write_bytes_line` | `((b ByteArray) (w World)) World` | `write` and `write_line` of a run, `(List.toInit (ByteArray.toNats b))` |
| `held_run` | `((r (Option (List Nat)))) (Option ByteArray)` | what a read handed back, as a run |
| `read_file_at` | `((path String) (w World)) (Prod (Option ByteArray) World)` | `read_file` of a file named by a text |
| `read_range_at` | `((path String) (off Int) (n Int) (w World)) (Prod (Option ByteArray) World)` | `read_range` of a file named by a text |
| `write_file_at` | `((path String) (b ByteArray) (w World)) (Prod Bool World)` | `write_file` of a file named by a text, a run its content |
| `read_file_at_bytes` | `((path ByteArray) (w World)) (Prod (Option ByteArray) World)` | `read_file` of a file named by a run of bytes, whatever the bytes |

A host call has no body in the logic: it is an opaque constant, and what a program's theorems may
assume of it is stated as axioms in the program's contract, over the externs as they are
declared here (`v3/examples/calc/calc_bin.shard`): assumed, where the kernel's view has a law
proven. The functions over the library's types are ordinary definitions of a plain file, which
such a proof opens by their equations, so a change of one's body reaches the two contracts'
proofs (`calc_bin.shard`, `v3/tools/shardfmt/shardfmt_bin.shard`), whose statements hold the
crossing where they name what the host is handed.

The World of the direction is another, and not this one: the kernel behind a view, `v3/os/world`
(`v3/os/README.md`), which a compiled program's meaning is a function over. The token above is
what the engines' host calls thread: no engine runs a program on the kernel's view yet, and
nothing joins the two (`docs/OPEN.md` §2).

## `map.shard` and `mem.shard`

`(Map V)` is an association list over `Nat` keys: `map_empty`, `map_lookup k m`, `map_insert k v m`.
An insert prepends and a lookup takes the first match, so facts about a map are stated through
`map_lookup` at a key: `map_lookup_empty`, `map_lookup_insert_eq`, `map_lookup_insert_neq`,
`map_insert_shadow`.

`Mem` is one unbounded byte memory over the map: `mem_empty`, `mem_get m a` (the last store at `a`
mod 256; 0 where nothing was stored), `mem_set m a v`, and the little-endian words `load_le w m a`
and `store_le w m a v` of `w` bytes. No bounds and no traps. No law of the memory is stated here.
`v3/models/x86/laws.shard` proves those of a stored byte (`mem_set_same`, `mem_set_other`) and of
the 64-bit words the model reads and writes by functions of its own; of `load_le` over `store_le`,
which the model does not call, none is proven.

## `facts.shard`, `bits.shard`, `migration.shard`

| file | theorems |
|---|---|
| `facts.shard` | at `Int`: `mod_lo`, `mod_hi`, `ediv_mod_id` (under `0 < d`), `div_unique`, `mod_unique`; `mul_comm`, `mul_assoc`, `mul_dist`; at `Nat`: `bshl_z`, `bshl_s`, `bshr_z`, `bshr_s`; the low bit of `land`, `lor`, `xor` (`land_low`, `lor_low`, `lxor_low`) and the halving recurrences `band_rec`, `bor_rec`, `bxor_rec` |
| `bits.shard` | `pow2_z`, `pow2_s`, `pow2_pos`, `pow2_8`, `pow2_32`, `pow2_64`; `band_zero_l`, `band_zero_r`, `bor_zero_l`, `bxor_zero_l`, `bxor_self`, `bxor_cancel_right`; `band_le_l`, `band_le_r`; `bor_le_pow2`, `bxor_le_pow2` and their instances `bor_le32`, `bxor_le32`, `bxor_lt32`, `bxor_lt64`; `shl1_mul`, `shl5_mul`, `shl8_mul`, `shl13_mul`, `shl_pow2`, `shr1_div`, `shr8_div`, `shr17_div`, `shr_pow2`; `mask_pow2`, `mask_byte`, `mask_word32`, `mask_word64`; the lower bounds `band_lo`, `bor_lo`, `bxor_lo`, `shl_nonneg`, `shr_nonneg` |
| `migration.shard` | one theorem per spelling rule (below); `order_*` (21 facts on `Int`'s order), `nat_*` (4 on the cast from `Nat`), `div_*` (7 on division by 10 and by a positive divisor), `arith_*` (7 index identities) |

The recurrences are stated without subtraction — `lor a b + (a%2)·(b%2) = 2·lor (a/2) (b/2) + a%2 +
b%2` — because `arith` reads `Nat.sub` as an opaque term. A power of two is `(Nat.pow 2 k)`. A
literal does not determine an exponent, so a width instance states its bound as a `Nat.pow`
hypothesis first (`bor_le32`).

What `migration.shard` states about the spellings:

| theorem | says |
|---|---|
| `int_ops` | `+ - *` at `Int` are `Int.add`, `Int.sub`, `Int.mul` |
| `ediv_zero`, `emod_zero` | `/` and `%` at `Int` are Euclidean; `x / 0 = 0`, `x % 0 = x` |
| `tdiv_zero`, `tmod_zero` | the truncating pair is `Int.tdiv`, `Int.tmod`, with the same values at zero |
| `le_decides`, `beq_decides` | a comparison is a proposition, decided by the type's decision |
| `and_bridge`, `bool_literals` | `and` at `Bool` operands is `Bool.and`; `Bool.true` and `Bool.false` are values, `True` and `False` propositions |
| `ctor_names`, `list_names` | `Option.some`, `Option.none`, `List.cons`, `List.nil`, `Prod.mk`; `List.length`, `List.get?Internal`, `List.getD` |
| `land_nat`, `nat_sub_saturates` | the bitwise operations are at `Nat`; `0 - n = 0` at `Nat` |
| `refine_subtype`, `size_nat` | a refined value is a `Subtype`; a size is a `Nat` |
| `word_wraps`, `bytes_view`, `text_bytes` | at the library's types, each by its module's requirement: `UInt8.ofNat` wraps mod 256 (`uint/`); the bytes of a `ByteArray` made of a list are that list (`bytearray/`); a text of bytes with their evidence has those bytes (`string/`) |
| `record_projections` | a record's fields are projections |

Most of the `order_*`, `div_*` and `arith_*` lemmas are one `(by (arith))`; a proof that needs
such a fact usually calls `arith` directly.
