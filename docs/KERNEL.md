# The toolchain's sources

The system's own code, written in shard, stands in three directories. `v3/kernel/` is the
trust core: the checker K (`k/`, sealed behind a view) and the data it is written over.
`v3/ast/` is the public data of the language: the source tree with its reader and writer
(`sexpr.shard`), the program trees with the registry of operators (`prog.shard`), the base
definitions (`base.shard`), a proof script and the small types of the interface
(`script.shard`), the records of a load and what a sidecar keeps (`records.shard`). `v3/meta/` is everything else — elaborator, proof steps, loader,
evaluator, compiler, search — one module, `meta`, sealed behind a view (`mod.req.shard`) that
offers its calls (`META.md` §4; `api.shard`); its four programs are in `prog/`, and each test program stands in
the `test/` of the directory it tests. This file is the map: what each source
file is for, how the checker K is built and guarded, what the trust base is file by file, how
programs run and are compiled, and how the whole thing is built and gated. The language itself is
in `LANGUAGE.md`.

How a source file flows through these files:

```
 FILE.shard
   │  sexpr, reader, scope, spelling, elab, unify      the front end: text to declarations (untrusted)
   ▼
 declarations ───────────► k/ (the checker K) ───────► ACCEPT, with the assumptions listed
   │   predef, define, derive, realize, template        a `fn` becomes a definition with equations
   │   tactic, arith, engine, prove                     proof steps become proof terms
   ▼
 erase, erasure, prog, thread                           the program of a `fn`; the World use check
   ├──► ev, run                                         the evaluator: what "run" means
   └──► lower, cgen, emit, rt.h  ──► cc                 the compiler to native binaries (unproven)
```

`loader.shard` drives all of it for one load; `v3/tools/load.shard` is its command line, a program on the view.

## The files

A bare file name is under `v3/meta/`, with these exceptions: `sexpr.shard`, `prog.shard`,
`base.shard`, `script.shard` and `records.shard` are under `v3/ast/`; `initindex.shard` and `find.shard`
under `v3/meta/prog/`; `load.shard` and `prove.shard` under `v3/tools/`, programs on the view; K's files under `v3/kernel/k/`; and the vocabulary K is written over, `t0.shard`,
`init.facts`, `rt.h` and every shell script under `v3/kernel/`. "Rests on" is what a file imports;
"called by" is who uses it.

### Source text, modules, the loader

| File | What it does | Rests on | Called by |
|---|---|---|---|
| `sexpr.shard` | The source tree, its reader and its writer back: a run of the library's bytes (`ByteArray`; its list asked once, `ByteArray.toList`, made Init's by the crossing (`List.toInit`, `v3/std/list_init.shard`), and scanned a `UInt8` a step, each tested by its number) → `SExpr` (numeral, symbol, symbol with universe list, string — a `ByteArray`, any bytes —, list); `read_all` for a whole file with the error's byte offset — counted where a read fails (`read_offset`), so a file that reads is read with no frame of the stack for each of its bytes; `show_sexpr`, the printer, which writes any tree as a text (`String`): a symbol's text, a number's digits, and a string token's bytes with the five printable escapes written back where that is UTF-8, and with every byte as `\xHH` where the token is none (`shown_str`), which reads back as the same bytes; `source_text`, the printer with its check — the line where it reads back as the tree (`sexpr_eq`), none otherwise —, which text that is kept goes through; `size_sexpr`. No file of the trust core imports this one (`k_clients_test.sh`); a symbol of bytes is made by `sym_of_bytes?` alone, which refuses, and no function makes one of bytes that are no text. No name has a meaning here. Every function of it is a definition: the reader of a string descends by the bytes left, the four that call each other by a fuel. | `util.shard`, `sym.shard` | `scope.shard`, `record.shard` (imports); `loader.shard` and `reader.shard` (`read_all`), `derive.shard`, `engine.shard`, `prove.shard`; `v3/tools/shardfmt/reads` (the formatter's judge) |
| `script.shard` | The public data a caller of the toolchain's interface builds and reads: `Node`, a proof script's step, one constructor per form, its terms source trees (with its derived size); `EArg`, an argument of an application built by name — a source tree, or a checked term with its type; `(Tried A)`, the answer of a call that can refuse — `Done`, or `Refused` with a reason and a message; `Shown` and `Gap`, a term or a goal shown to a person — a tree, a mark standing at each place the writer had no source for, and the marks with their kinds. | `sexpr.shard`, `name.shard`, `sym.shard`, `expr.shard` | `tactic.shard` (reads a block into nodes, runs them), `engine.shard` (writes them back), `elab.shard` (`op_apply`), `api.shard` and the view; a client of the view |
| `records.shard` | The public data a load answers with: `Rec`, one record for each thing a reading did (a declaration accepted, one refused and why, a proof pending, a module read, and the rest — what the drivers print a line each), with what a record carries — `Req` (a requirement's key), `Fill` (the code of a function's holes), `SrcTally` (the goals of a proof written back); what a sidecar keeps — `Auto` (a proof for an `auto`: the name, the key, the script) and `Side` (a file's proofs and code); and `(Added S M P)`, the answer of a call that reads on in a reading a program holds: `Added` with the records made, `Wants` with a question, or `Needs` with the path and the module's name an import gives. | `sexpr.shard`, `name.shard`, `sym.shard`, `expr.shard` | `loader.shard` (makes the records), `reader.shard`, `sidecar.shard`, `source.shard`, the drivers, the view; a client of the view |
| `descent.shard` | The descent facts of the toolchain's integer measures, theorems alone: `natAbs_lt`; `natAbs_pred`, a counter stepping down past a test that it is at least 1; `natAbs_div10`, a number losing a decimal digit; `natAbs_shr2_le` and `natAbs_shr2_lt`, an integer losing its two low bits. A function that recurses on an `Int` states `(measure (Int.natAbs n))` and each `fulfills` beside it cites one (133 functions in 33 files, K's directory among them; the forms: `LANGUAGE.md`, "Toolchain files and ordinary files"). No program is made of this file, and a build passes it over. | — | `util.shard`, `intmap.shard` (imports); every file with such a function (`(use kernel.descent)`) |
| `util.shard` | List, byte and decimal utilities: `append rev` (a list's length, an element, a prefix and a suffix are Init's `List.length`, `List.get?Internal`, `List.take` and `List.drop`, run as the list file's programs (`v3/std/init_list.shard`), in every toolchain source), `mem_int mem_nat index_of_nat` (membership in a list of integers and of naturals, a natural's position), `halves` (a list dealt into two piles, what the merge sorts of `dump`, `index` and `initload` halve by, with the fact that each pile of a list of two or more is shorter), `starts_with_run` (the rest after a prefix of bytes, with the fact that what it leaves is shorter where the prefix has a byte), `run_lit` (a literal's list of bytes, made Init's, is the bytes written — the library's list of the numbers, mapped to bytes and made Init's, `(List.toInit (std.list.List.map UInt8.ofNat NUMBERS))`, which K computes —, from the views' requirements: what a proof cites where it needs them, `json.shard`) and `hex_val` (a hex digit's value, −1 for a byte that is none); the library's bytes (`v3/std/uint`, `v3/std/bytearray`): a byte tested by its number (`byte_is`, `byte_in`, `byte_ws`, `byte_digit`, `byte_hex`, `byte_hex_val`), bytes shown (`hex_of_bytes`, and `shown_run`, what a PRINTER writes of raw bytes, which cannot refuse — a string literal of a term, a string token, an argument a run did not read —: the text a run spells where it is UTF-8, every byte as `\xHH` where it is not), and a run against a list of integers, `run_of_ints` and `ints_of_run` — for what holds bytes as integers: the cells the evaluator's wire reads, the compile step's driver, a tactic library —, each by an accumulator and one reverse, a file's bytes being more than a stack holds frames; `text_nats`, the numbers of a text's bytes (the byte array's `ByteArray.toNats` of `String.toUTF8`, made Init's list); `text_lt`, one text before another by the library's order (`String.compare`); `int_list_eq`, two lists of integers compared. Bytes from outside become a text by the text module's decision alone, `String.fromUTF8?` on a run, where each reader or command takes them, and are refused where it answers none; the file holds no way of its own from bytes to a text. The lowest file a program is made of. | `descent.shard`, the library's list file (`../std/init_list.shard`), the views of its text, its run of bytes and its byte (`../std/string`, `../std/bytearray`, `../std/uint`), the crossing (`../std/list_init.shard`) | `sym.shard`; nearly every kernel file (`sexpr`, `json`, `record`, `index`, `initload`, …) |
| `base.shard` | The base: the definitions every file sees, beside what it cites of Lean's `Init` by its lines (`LAW.md` §6, 66), as text the loader reads as the module `shard.int` when a file's forms first use one of its operators — `land`, `lor`, `xor` on `Int`, by cases on an integer's two constructors over Init's `Nat.land`, `Nat.lor`, `Nat.xor`. `base_decl` (a declaration of the base: the one native declaration a row of the registry speaks for), `uses_base`, `base_reserved` (no file's module is `shard`). | `util.shard`, `sym.shard`, `name.shard`, `sexpr.shard` | `elab.shard` (the operators at `Int`), `prog.shard` (the rows), `erasure.shard`, `loader.shard` |
| `sym.shard` | `Symbol`, an ordinary type: its text, the library's `String` (`MkSym`; `v3/std/string`, a module behind a view). `sym` (the symbol of a text), `sym_str` (its text), `sym_eq` (two texts compared: the module's `String.beq`), `sym_text` (the text's bytes, naturals: the helper file's `text_nats`), `sym_append` (two joined: `String.append`), `sym_nat` and `sym_int` (a number's digits: `String.ofNat`, `String.ofInt`), and `sym_of_bytes?`, the one maker of a symbol from bytes here: the module's decision of well-formed UTF-8 on a run of the library's bytes, `String.fromUTF8?`, none where the bytes are no UTF-8. The file names nothing of Lean's text; that each of these is Lean's function is the tie's (`v3/std/tie/string.shard`), which no program reads. Ordinary functions; no reader knows the name and no engine stores a symbol in a form of its own. | `util.shard`, the text module's view (`../std/string`) | `name.shard`, `sexpr.shard`; every file that names a symbol |
| `name.shard` | Hierarchical names (`Anon`/`Str`/`Num`, Lean's `Name`) and the structural hash (`mix`, `hash_name`, `name_key`) every table is keyed by, a component's over the bytes of its text as they stand; a name's hash under a prefix from the prefix's hash and the name's components (`comp_hashes`, `hash_under`, `key_under`); `name_eq name_lt names_eq mem_name`, `name_sym` (the symbol of a name's rendering), `show_name` (that rendering as a text) and `name_last_sym`, `n1`, `n2`. | `sym.shard`, `util.shard` | `level.shard`, `expr.shard`, `verdict.shard`, `index.shard`, `initload.shard`, … — the base of everything that names |
| `intmap.shard` | Persistent map keyed by a non-negative Int (4-ary trie): `im_find im_insert im_has`, each a definition: the lookup and the insert recurse on the map, and `im_split`, which parts two keys, under a measure over both with its descent proven. | `descent.shard` | `expr.shard`, `prog.shard`, `ev.shard`, `index.shard`, `initload.shard`; through them `scope`, `loader`, K's tables |
| `scope.shard` | What a citation means in a file: `Scope` (declaration prefix, module tag, opened prefixes, visible set; each prefix held with its hash, built by `scope_of`, `open_of`, `open_some`), the elaboration context `Cx`, `resolve` / `scope_candidates`, the heads a visible file declared that K does not hold and a resolution counts beside a constant (`HeadEnt`, `ahead_at`), a pattern's constructor by the scope (`scope_ctor`), `scope_keyed` (the candidates of a citation, each with its key in the environment: the citation's bytes are hashed once), the lookups at a key the caller holds (`tbl_find_at`, `visible_at`, `native_decl_at`, `ords_find_at`, `ords_add_at`; `keyed_all` gives names their keys), `visible`, `init_cited` (`Init.NAME`), the renamed-primitive table, `type_head`; the list a string literal's bytes are written out as, the library's `List` by its identity (`text_list`, `text_nil`, `text_cons`: one definition for the elaborator's term and the reading of programs alone). | `sexpr.shard`, K's view (`k`: `CheckedEnv`, `env_find`, `env_find_at`), `expr`, `intmap`, `name`, `util` | `etable.shard`, `matcher.shard`, `elab.shard` (imports); used by `reader`, `classify`, `erase`, `predef`, `loader` |
| `spelling.shard` | Two fixed tables over Init's names: `sp_canon` (a class method under Init's instance read as its function, e.g. `HAdd.hAdd Nat …` → `Nat.add`), `sp_instance` (the instance term for an instance-implicit binder at Nat/Int/Bool/List), and `sp_kit` (every constant the tables can write, for the Init demand). | `kw.shard` (K's view, `expr`, `level`, `name`) | `unify.shard` (import); `elab`, `tactic`, `arith`, `engine`; `loader.shard` (`sp_kit` in `init_kit`) |
| `reader.shard` | The reader of the logic's forms: one S form → K `Declaration`s (`def abbrev opaque theorem axiom inductive type structure`; the `type` forms of types that name each other → one block, `read_types`), view parameters (`sig`, `requirement`; the binders of a `fn` and of a `sig fn` by one function, `fn_binders`: a binder at a sort is implicit in the signature and no call writes it, so a view's signature is called as the function that implements it — `read_signature`, and `predef.shard` for a `fn`), `fulfills` and discharge proofs, the proof forms (`exact`, `by`, `auto`, `sorry`) with the sidecar key (`Req`, `req_key`, `auto_fit`) and the memo of its walk (`ReqMemo`: a declaration's part of every key that reaches it, `req_node`; `req_seed`, the part of a theorem held by its statement, given as the load that checked its proof had it); routes `fn extern realize fulfills bin` and the directives to the loader; refuses reserved and Lean keywords with a pointer. | `elab.shard`, `engine.shard`, `ev.shard`, `etable.shard`, `inhabit.shard`; `tactic`, `scope`, `sexpr` | `loader.shard`, `predef.shard`; tests through `test/reader_kit.shard` |
| `loader.shard` | The loader: package root, paths → module paths, imports (file, directory, Init) with cycle/collision/seal checks, `use`/`trusts`, the Init demand per file, per-form dispatch (K admission, policy check, `fn`/`extern`/`realize`/`derive`/`bin`/`fulfills` pipelines), views and the implementation check in a fork — each discharge handed to K at the view's type (`same_in_fork`), and, when the check ends, what the view states in full held to ONE READING: the fork reads the view's text a second time, beside the implementation's names, and every constant the main line accepted of the view's module must be the same declaration in the fork's environment by structure — level parameters, type, a definition's value; a theorem by its statement, one the fork does not hold being the view's own —, else `IMPL-ERROR NAME impl_view_reading` and the fork is not kept for the link (`check_close`, `view_reread`, `reread_same`, `ci_same`; a type's constructors with it, `ctors_same`; an axiom the view trusts and a measured function's obligation as an acceptance is; a theorem's own matcher, which the fork does not hold, let be; the terms walked node for node with no node's id or hash read, within a bound whose end is a refusal, `term_alike`; `LANGUAGE.md` "Checking an implementation") —, the link of a program by reach (`ld_reached`: of the functions within reach of the entries, `reach_within`, those the linked table still holds as a view's sig, `reach_need`; each such directory checked on its own from the fresh start of a kept check and its programs taken, `reach_take`, `own_check`; `LANGUAGE.md` "Linked by reach"), the comparison of what two lines of a load both read after each root (`forks_agree`: a file by its modules' hashes, `module_differs`; an identity by its programs, `clashes_in` over `etable.shard` `es_clashes`, `duplicate_name` — `LANGUAGE.md` "One identity, one program"), the link (`link_load`: the linked environment, built on demand by K's `check` from the constants the main line's and the forks' environments hold), kept checks (a load that keeps checks has a directory given as a root checked on its own from a fresh start, `kc_check`: the record read and compared with the tree file by file, `kc_same`, and used, `kc_use`, or the check run with its reads noted and the record made, `kc_fresh`, `kc_made`; every read of the tree goes through `ld_read`, which is where a record's files stand in for the host's; `LANGUAGE.md` "A kept check"), files' proofs taken as checked (a load given a directory for the records of files' checks logs every read of the tree, `Load.seen`; before a plain file's first declaration its record is read and held to that log, `pv_try`, `pv_stands`; a theorem form the record names is read as the axiom of its statement and admitted where the statement's key is the record's, `load_proved`, `admit_proved`, its name joining those whose place in a closure the record's axioms take, `Load.ptaken`, `ld_stated_out`; at the end of a file read whole its record is written, `pv_keep`; the link refuses a load that took one, `pv_unlinked`; `LANGUAGE.md` "A file's proofs taken as checked"), the sidecar, the records (`ast/records.shard` `Rec`) with `show_rec`, the counts and the exit code. A module — a file's, the base's, one a program makes in memory (`mod_open`, `mod_add`, `mod_answer`, `mod_close`; `META.md` §4.2, §4.3) or opens from a file — is read by one chain of stages over `ModSt`, the module beside the load: `mod_list` (every head registered), `mod_dirs` (the directives), `mod_base` and `mod_init` (the base, the demand of Init, a view's fork point), `mod_decls` (the declarations), `mod_rests` (the functions judged; a file's module joined and recorded: `module_joined`, `module_judged`, `module_recorded`). The reading is flat: at an import `load_forms` stops with a need (`Load.needs`), as it stops at a question (`Load.asked`: an `auto`, with the form that asked — `Asking`), and whoever holds the module has the import loaded and resumes it (`mod_met`), or answers (`mod_answered`; the answer settled as a declaration's reading is, `asked_settled`). `mod_follow` is the build's loop: a file's question is answered from its sidecar (`mod_sided`, `asked_sided`), and the module a need names is opened (`needed_open`: `path_open`, `dir_open`, `text_open` — once, a cycle and a collision refused) and read one level deeper (`load_need`); the two are measured by the import depth, a rank and a count of steps. A program that holds a reading is handed each stop instead (`api.shard`). The implementation's check of a directory is a reading that stops too: `ck_open` forks the load at the view's fork point and makes the check beside the fork (`Ck`: the state `Im`, a phase, and the frames it is inside — the view declaration being replayed, the parameter sought, the implementation form being read, each with the load it began from, which `settle_missed` reads it again from); `ck_step` reads or settles one form, `ck_run` loops to an import, a question or the end, `check_follow` — the build's loop — has the import loaded into the fork and resumes (`ck_met`) or answers the question from the implementation's sidecar (`ck_passed`, `ck_answer`), and `check_close` compares the two readings of what the view states in full (`view_reread`) and takes the fork's records and programs into the main line, the fork kept for the link where the readings are one. `recs_since` is the records a reading made. | `host`, `reader`, K's view, `realize`, `define`, `template`, `record`, `derive`, `initload`, `elab`, `tactic`, `arith`, `thread` | `load.shard`, `api.shard`, `run.shard`, `test/calc_harness.shard`, `test/loader_kit.shard` |
| `v3/tools/load.shard` | The loader's command (`main`), a program on the view: parses the command line, sets the session's flags, loads the files (`load_file`), prints the records and the counts; the modes `--dump` (`program_text`), `--emit` (`program_c`), `--run` (`program_run`, with `--fuel`, `--trace`, `--lowered`); `--facts OUT` (`facts_text`); `--link` (`session_linked`); `--unchecked`, the reading of a build; `--kept DIR` (`session_kept`), refused beside `--link`, `--state`, `--both`, `--unchecked` and `--facts`; `--proved DIR` (`session_proved`), refused beside `--kept`, `--state`, `--both`, `--unchecked` and `--facts`, with the line `FILES: …` for what was taken by statement (`proved_stated`, `proved_files`). | the view (`v3/meta/mod.req.shard`), `ast/prog.shard`, `ast/records.shard`, `ast/script.shard` | nothing imports it; run as `eval direct v3/tools/load.shard` or `v3/bin/load` by every test script and `v3/build.sh` |
| `kept.shard` | The record of a kept check as a file (`LANGUAGE.md` "A kept check"): `KcRec` — the directory, the export's records and bytes, the instance budget, the modules read with their hashes, the order of the check's declarations among those the reading of programs alone gives, every file read with its bytes, a run of the library's (`ByteArray`), or noted absent, the check's records as lines with the count each adds to —; its text, a run of bytes — lines throughout, a file's bytes standing between them —, ending in a count and a sum of the lines (`kc_text`), and the text read back by one pass over its lines (`kc_parse`: a text cut short or altered is no record); `KcSrc`, where a load's files come from — the host, the host with each read noted, a record's files —; `kc_once`, a check's reads with each path once, or the path read twice with two answers. | `scope.shard`, `name.shard`, `util.shard`, `sexpr.shard` | `loader.shard` |
| `proved.shard` | The record of a FILE's check as a file (`LANGUAGE.md` "A file's proofs taken as checked"): `PvRec` — the module, the export's records and bytes, the instance budget, every file the check read by its path, its count of bytes and the SHA-256 of them, or noted absent (`PvFile`), and each theorem K accepted on Lean's three axioms alone, with K's hash of it, the mask of those axioms, the key of its statement and the load's own declarations its statement and proof cite (`PvThm`) —; its text, lines ending in a count of them (`pv_text`), and the text read back (`pv_parse`: a text cut short is no record); a file's identity from its bytes (`pv_id`), a load's log of what it read (`pv_seen`, `pv_find`), and the comparison of a record's files with that log (`pv_same`). | `scope.shard`, `sha256.shard`, `name.shard`, `util.shard` | `loader.shard` |
| `sha256.shard` | The SHA-256 of a run of the library's bytes (FIPS 180-4), by which a record of a file's check names the bytes that were checked: `sha256`, the digest's thirty-two numbers, and `sha_hex`, its sixty-four digits, a text. A word is a number below 2^32; every function a definition. Held to `sha256sum` on fixed inputs (`test/sha256_test.shard`) and on the files a load reads (`proved_test.sh`). | `util.shard`, `descent.shard` | `proved.shard` |
| `initload.shard` | Init on demand: opens the export by its index (meta line against the pin `init_pin_*`, index header, export size), looks names up (`od_lookup`, `od_names_under`, `od_has_under`), walks the closure of a set of records by range reads and feeds it to K in export order (`od_load`). A range is a run of the library's bytes (`ByteArray`), cut into lines that go to the JSON reader as they are; the names under a prefix are texts. | `host`, `json`, `intmap`, `name`, `util`, `index`, K's view | `loader.shard` |
| `index.shard` | The Init index's format, builder (`ix_build`) and verifier (`ix_verify`): header row, record table (ordinal, kind, offset, length, first ids), name table (sorted, name → ordinal), declaration table (name id → ordinal); all read by range, each range a run of the library's bytes. A key and a row are a `ByteArray`: a key is a name's text's bytes, and a lookup orders two by the byte array's order (`ByteArray.compare`: by the bytes' numbers, a proper prefix first — the order the table is sorted in). | `host`, `json`, `intmap`, `name`, `util` | `initindex.shard`, `initload.shard` |
| `initindex.shard` | Driver for the index: `initindex.shard EXPORT INDEX` builds, `--verify EXPORT INDEX` reads back; one line of output, exit 0 or 1 (2 on usage). | `index.shard` | nothing imports it; run by `test/init_index.sh` and `test/index_test.sh` |
| `verdict.shard` | The public vocabulary of K's answers beside the sealed checker: `Resource`, `Reason`, `(Outcome E)`, `Verdict`, `Failure`, `(KRes A)`. Data only. | `expr.shard`, `name.shard` | K (`k/env.shard`, `k/mod.req.shard` and the files using `kernel.verdict`), `kw.shard`, `loader.shard` (`Outcome`, `Resource`), `initload.shard`, `test/decls_kit.shard` |
| `dump.shard` | A loaded program as canonical text, one sorted line per declaration (`type`/`fn`/`extern`/`sig`/`sigtype`), for comparison with the bootstrap's `eval dump`. A name prints in full, its module's path and its own (`std.list.List.cons`; `List.cons` is Init's): two declarations of one last name in two modules are two names in the text. A line is a `String`, built by the text module's `String.append`, `String.ofNat` and `String.ofInt` over literals and symbols' texts; the lines are sorted by their bytes (`String.toUTF8`). | `prog.shard` | `load.shard` (`--dump`); compared in `test/parity_test.sh` |
| `json.shard` | A JSON reader over a run of the library's bytes (`json_parse`, a `ByteArray`: its list asked once, made Init's by the crossing, and scanned a `UInt8` a step; `json_parse_bytes` the same from the list, for a reader that goes on from what a parse left); numbers kept as their characters, key order kept. The tree holds text as TEXT: a string, a key and a number's characters are the library's `String`, escapes decoded, and the parser is where bytes become one — the text module's decision, `String.fromUTF8?`, where a string ends (`text_of_rev`) —, so a line whose string holds bytes that are no UTF-8 is no JSON. The accessors read the tree: a key is asked for as a text (`jget`), `jstr` gives a string, `jkind_of_record` a record's kind, and `jstr_bytes` a string's bytes as a run (`String.toUTF8`), for K's string literal. Every function a definition: a value, an array and an object, which go on from the rest a call of their own returned, are bounded by a fuel handed down beside the input — the input itself, less a byte at each call made after one was read. Proven beside them, branch by branch: a parsed value leaves less input than it was given (`json_parse_lt`), and the parse is the same at every fuel as long as the input or longer (`json_parse_fuel`). | `util.shard` | `index.shard`, `initload.shard`, `k/import.shard`, K's view (imported there as public vocabulary), `test/json_test.shard` |

### Declarations, definitions, programs

| file | lines | what it does | rests on | called by |
|---|---|---|---|---|
| `decl.shard` | 186 | The data of K's declarations: `Declaration` (raw input: axiom, definition, theorem, opaque, inductive block, quotient) and `ConstantInfo` (a checked environment entry), reducibility hints, safety. Shapes follow Lean's export format field for field. | `expr.shard` | K (`k/`), `reader`, `elab`, `define`, `realize`, `derive`, `loader` — everything that builds or inspects a declaration |
| `prog.shard` | 734 | The program representation: `EType`, `ELit`, `EPat`, `ETerm` (ten forms of a program, and the lambda of a body as read), `ERec` (recursion clause), `EDecl` (inductive, function, extern, sig fn, sig type), `Prog`, values `Val`, results `EvRes`, what a run with effects ends as (`RunRes`) and a program's C text (`Emitted`: the files, the one that holds `main`, the counts); `ETerm.size`, a term's derived size, with its arm's and their lists', by which the walkers `calls_acc`, `calls_all` and `calls_arms` — a body's call heads — and `ext_acc`, `ext_all` and `ext_arms` — whether it holds an extern — are measured, their descent proven beside them; `edecl_same`, whether two declarations are one program term for term — every name in full, the measure clause and a numeral's kind aside —, with `eterm_same`, `epat_same` and `elit_same` under it, by which a loader holds two lines' declarations under one identity to each other; the primitive table (identity → operation code, arity); the registry both readers write by (`realization_of`: an operation of Init → its entry; `realization_expr`, `realization_type`: an expression row and its type); the identities of the runtime's cells. | `util`, `intmap`, `name` | `etable`, `classify`, `erase`, `erasure`, `thread`, `ev`, `lower`, `dump`, `loader` |
| `etable.shard` | 522 | The program table `ESt`: every program-side identity findable by any suffix of its spelling, registered per file before any body is read (forward references), and beside the declarations the signatures of a file's fns and externs read ahead of them (`es_find_sig`: what a call of a function declared later is typed by); a re-registered identity overrides (how a view's signature is linked to its implementation: `es_merge_in`, the linked table of a check's declarations over a load's); `es_clashes`, that merge's walk with each identity both sides hold judged — one program, the link that the check of a view makes of its own sigs, or a clash (`EClash`), a declaration's constructors held with its name. `EInfo` kinds incl. `EITemplate`. | `scope`, `prog` | `erase`, `classify`, `erasure`, `realize`, `define`, `template`, `thread`, `loader` |
| `erase.shard` | 842 | Roles over the checked environment: which inductives may appear in programs (`ind_eligible`), an L type as a program type (`l_to_etype`), the role of each binder of a constant (`BType`, `BErased`, `BData`, `BStatic`), level solving, the registry's one-field structures (`rep_row`), package types. A type is read into the types it names to a depth the caller hands down (`budget_depth`); every function is a definition. | `etable`, `kw` (the walk over K) | `classify`, `erasure`, `realize`, `define`, `template`, `loader` |
| `classify.shard` | 4690 | The program-first reader (`route=e_first`): `fn`, `extern`, `type`, `sig` forms read straight into `prog.shard` data with every head resolved and saturated; a call's written arguments sorted by the head's declared signature (`written_data`: runtime data kept, a type or a proof passed over, a proof only where the typed route read the form — `classify_checked`); Init's constants with a fixed program (`init_row`), the registry's rows, projections, `dite` and decisions (`k_head`, `read_cond`); binders that are proofs, types that name values (`read_params`, `type_args`); numeral rows as tests and a `let` of several bindings as lets (`read_ematch_lit`, `let_chain`); the operators' entries from the types the binders state (`settle_ops`: the type expected, else the operands'; `=` at Bool and at a derived equality; a template's call at the type arguments its arguments state, in no order — `own_type`, the type a term states with nothing by default, `tm_stated`, `settle_tm`; a `let`'s binding at the type it states and a template's call at the closed type expected of it, each held in the body as read by the typed node with no binder, `held_at`), a row's expression and a held term written out last (`expand_rows`); exhaustiveness, private-match and comparison-type checks; pre-registration of a file's heads; static types of program terms (`c_type`); the instances a body takes and the lambdas it lifts (`take_instances`, `take_lambda`: a lambda — its result the type it states, `read_elam` refusing one that states none —, a name, a registry constant, a package as shapes; `take_held`: a held call's instance at the type arguments its arguments and the type expected of it fix); a supplied `realize` read as the fn it is (`classify_realize`); a template read from its source where no typed route reads it — its written binders' signature (`template_sig`) and an instance, its binders, result and body read with each function-typed binder standing for its shape (`classify_instance`; a call of such a binder `shape_call`). | `etable`, `erase` | `loader` (`load_e_first`, twins of `type`/`sig`), `realize`, `thread`, `template` |
| `elab.shard` | 3093 | The elaborator: source terms → K's `Expr`, bidirectional, a definition by a depth its callers hand down (`elab` tests it and hands on one less; a term nested deeper is refused `term_depth`), with metavariables for implicit arguments and levels solved by first-order unification; operators by operand type; `if`/`dif`; `match` (generates and admits a matcher); numerals, strings, `list`, `let`, binders — a lambda with its result written (`elab_binding`), and in the body of a `fn` or a `realize` (`el_program`) the refusal of one that is a function at run time and states none (`lam_runs`, `lambda_result`), off where the body writes a proof or a type: an argument or a `let`'s binding read at a proposition or a sort (`el_at_type`) —; the three coercions; instance table lookup. | `scope`, `unify`, `matcher`, `spelling`, `kw` | `reader` (every L form), `predef`, `realize`, `derive`, `tactic`, `loader` |
| `predef.shard` | 247 | Reads a `fn` form once into a *pre-definition*: declared type, binder locals (the reader's `fn_binders`), a local for the function's own name, the elaborated body, the recursion clause, callee-locals for program-only callees. `PdSkip` = signature has no L reading; `PdErr` = refusal. | `reader`, `elab` | `erasure` (`erase_predef`), `define`, `template`, `loader` (`load_fn_with`, `probe_fn`, `read_group`, `load_ldef`) |
| `erasure.shard` | 2704 | The erasure of an L term to a program term by `erase.shard`'s roles; the walk state `Tr` and its K procedures; `erase_predef` (a `fn`'s program, or the verdict "template"); template calls → instance demands, lambda lifting (`CALLER.lam_N`), shapes and instance names. | `predef`, `erase`, `prog`, `matcher` | `realize`, `define`, `template`, `loader` |
| `realize.shard` | 1174 | `(realize NAME …)`: the supplied form (signature against the erased type, body elaborated at the constant's telescope, descent and callee-order checks) and the derived view; the equation generator `pj_equations` (leaves of the leading matchers, `eq_N` / `realize_N`, `fix_eq` proofs) shared with `define`. | `erasure`, `classify` | `define`, `template`, `loader` (`load_realize`) |
| `define.shard` | 2987 | The K projection of a pre-definition: non-recursive value; structural recursion by `T.brecOn` (`pj_struct`, generating `T.below`/`T.brecOn` for a program's type); measure by `WellFounded.fix` with obligations `f.dec_N`, each stated over the function's type parameters and every local in scope at the call (`pj_wf`, `pj_self`) — the data parameters as one tuple, a pair of it `PSigma` over its first component where a later parameter's type names that component and `PProd` where none does (`wf_tuple_type`, `wf_tuple`, `wf_projs`) —, in the order of the measure's type — `Nat.lt`, or Init's `Prod.Lex` for a measure of several parts (`measure_order`); a group as one fixpoint over a generated `f.args` type (`define_group`); `casesOn`, `noConfusion`, `inj` bundle for a new inductive, each type of a block its own — `T.noConfusionType`, `T.noConfusion` and, through it, `T.C.inj` per constructor with fields for a type without parameters or indices (`gen_injs`); for a type WITH parameters `T.C.inj` alone, Lean's statement with the parameters implicit, by a proof that goes through no noConfusion: the equation's recursor at a motive that is `T.casesOn` into `Prop` (`gen_pinjs`). The proof of a type without parameters stays the one through noConfusion: a stored proof's key takes in what its statement reaches, a derived equality's injectivity among it — (`rec_app_dep`: the type's motive and minors at its place in the block, `block_place`, the other types' constant at `PUnit`, `block_tail`). Verdicts `DfOk`/`DfSkip` (RUNNABLE)/`DfErr` (REFUSE)/`DfAux`. | `realize`, `erasure`, `predef`, `matcher`, `kw` | `loader` (`load_fn_with`, `load_ldef`, `load_template`, `load_group`, `bundle_after`) |
| `template.shard` | 773 | Templates (a `fn` or supplied `realize` with a function-typed binder): checks the declaration at placeholder shapes (`check_template`), builds an instance — program, L definition (the template applied), equations — for a demand (`build_instance`), or the program alone for a program-first taker (`build_instance_e`). | `erasure`, `realize`, `classify` | `loader` (`load_template`, `build_demands`, `build_e_demands`, `register_template`) |
| `derive.shard` | 1323 | `(derive TYPE CAPABILITY…)`: reads the type's constructors from K's environment and writes source forms — `ctorIdx`, `decEq`, `compare`, `renderOnto`/`render` as `fn`s, a rendering a run of the library's bytes (`std.bytearray.ByteArray`, made by its `ofNats` of the codes, which are gathered on Init's list and made the library's once at the end by `std.list_init.List.ofInit`, each cited in full); `size` as `def`s over the recursor with `eq_K` theorems, one per type of a block and per auxiliary type — which the loader then loads as the file's own; checks a `(CAP by NAME)` procedure's type. | `elab`, `matcher`, `unify`, `scope` (`derived_for`) | `loader` (`load_derive`) |
| `record.shard` | 432 | `(record …)` expanded at the s-expression level before anything is read: the `type`, accessor and updater `fn`s; `(make …)` and `(with …)` rewritten in every form of the file, also over a parameterless `structure`. `expand_records_from` does it for a list of forms that follows others of one module, whose records it is handed (a module made in memory). | `sexpr`, `util` | `loader` (`expand_records`, per file) |
| `inhabit.shard` | 128 | Builds a default value of a K type structurally (a lambda for a function type; the first constructor whose fields all close) — the value an `extern`'s opaque constant is declared with. | `kw` | `reader` (`read_extern`) |
| `thread.shard` | 1376 | The use check over programs: World types and carriers (`th_kinds`: the carriers a fixpoint over the table, bounded by its count), an extern that takes the World last (`th_extern_threaded`), abstract tokens and boxes, the walk (`th_term`), a function's verdict (`th_fn`: `ok`, `world_twice`, `world_unsupported`, `world_forged`); second half: the same walk over the checker's own state, on request (`--state`). | `classify` (static types), `etable`, `prog` | `loader` (`rec_threads` at each file's end, `bin_threads`, `rec_states`) |
| `loader.shard` (declaration parts) | 8556 | `load_decl_go` dispatches each form, and `decl_done` takes what the reader read — admitted, refused (under `--unchecked` a `requirement` that does not read is passed over, as a theorem is: it states something of a `fn`, of which that reading holds no constant of K), pending, or a question kept in `Load.asked` for whoever holds the reading (a build's loop, or a program through the view), at which `load_forms` stops with the forms below it unread (`Load.later`), as it stops at an import with the path it names (`Load.needs`); a file's reading ends at a reading or load error that the declaration just read made (`ended_reading`), and a file that fails leaves no function waiting (`ld_add_failed`); `load_e_form`/`load_fn_with` (the `fn` pipeline: pre-definition → erasure → definition; parking on a forward reference, read again once the callee has a declaration: `retry_each`, `callee_awaited`), `load_unheld_type` (a `type` naming types K does not hold: those below it gathered with their forms, `gather_types`, and admitted where it stands, block by block, `admit_gathered`/`admit_types`; the ones admitted ahead of their forms, `Load.tahead`, get their program's declaration there; else a program with its reason), `settle_groups`/`find_group`/`load_group` (groups; the search keeps how the readings of the waiting functions ended, `Reads`, and forgets one when what it rested on changes: `reading`, `reads_settled`, `ld_forget`, `ld_forget_all`), `load_ldef` (a recursive `def`), `load_extern`, `load_realize`, `load_derive`, `load_discharge` (obligations), `load_template`/`build_demands` (instances; under `--unchecked` a template is registered from its source before its file's bodies and its instances are the classifier's reading of that source, `src_templates`, `build_src_demands`), ONE FUNCTION, ONE PROGRAM (`plain_root`: before a root is checked it is read as a build reads it, from a fresh start, and that program held in the load; `both_recs`, `instance_recs`, `realize_recs`, `readings_refused`, `admit_lifted_read`: each function, instance, supplied realize and group member the typed route would admit is compared with the function of its name there, and refused where the two differ; `plain_refused`: a function the load reads as a program alone the same; `plain_dir`: a directory checked on its own is read so first; `sigs_again`: the signatures read ahead, again after a form that declares a type), `admit_core`/`policy_pass` (K admission and the axiom policy, each type of a block a subject: `decls_subjects`), `bundle_after` (the bundle of every type admitted), `check_bin`, `rec_threads`, `show_rec` (the printed records). | `reader`, `k`, `realize`, `define`, `template`, `record`, `derive`, `elab`, `tactic`, `thread`, `initload` | `load.shard` (the driver), `run.shard`, `api.shard` (the view's calls), tests |

Related files outside the list that the area depends on: `reader.shard` (the L declaration forms
`def`, `abbrev`, `opaque`, `theorem`, `axiom`, `inductive`, `type`, `structure`, `sig`,
`requirement`, `extern`'s L constant; the refused Lean keywords), `matcher.shard` (generated
matchers and their read-back), `spelling.shard` (the instance table; class methods read as their
functions), `scope.shard` (name resolution, `renamed_prim`, the derivation table's lookup),
`ev.shard` (running a program; entry argument codec; effect trace).

### Proofs

| File | What it does | Rests on | Called by |
|---|---|---|---|
| `tactic.shard` (3,473) | The step elaborator. Reads a `(by STEP…)` block into `Node` data (`read_block`, `read_node`), runs each step on a goal (`tac_step`, one `step_*` function per form), threads the block depth-first (`tac_block`) and returns the closed proof term, the sorried goals, or a refusal (`tac_prove`: the statement made a goal; `tac_proof`: the block on a goal the state holds, which a question's answer runs). Also renders goals (`goal_of`, `goal_sx`), lists the steps a goal admits (`applicable`), and declares `reconstruction_version` (2). | `elab.shard` (terms, metavariables), `arith.shard`, `unify.shard` (`assign`, levels), `matcher.shard` (`mt_is_matcher`, for case steps in `reduce`), `spelling.shard` (`sp_canon`), `kw.shard`, K through its view. | `reader.shard` (`read_proof`, `read_block_proof`, `run_tactic`), `engine.shard`, `loader.shard` (`reconstruction_version`, `tc_kit`), `api.shard` (`script_read`; the sidecar's text). |
| `arith.shard` (1,423) | `arith`'s back end. Reads a statement as a comparison (`ar_rel`), linearizes terms over atoms (`ar_lin`), builds the rows, finds weights by Fourier–Motzkin elimination (`fm_find`) or checks the given ones, and builds the proof from `Lean.Omega`'s lemmas (`ar_prove`). What an absolute value brings — its two bounds, and its equation where the rows settle the sign under it, by an elimination of its own (`ar_abs_rows`, `ar_sign_rows`) — is brought in stages after the rows without it, and after that what a truncated `Nat` difference brings: its two bounds, and its equation where the rows settle which side is the greater (`ar_sub_rows`; `ar_refute`, `ar_refute_more`). | `elab.shard` (locals, visibility of the kit), `spelling.shard`, `kw.shard`. | `tactic.shard` (`step_arith`, `applicable`), `engine.shard` (`eng_arith`), `loader.shard` (`ar_all_kit`). |
| `engine.shard` (718) | The default producer for `auto`: a fixed ladder of steps, each confirmed through `tac_step`, under a step budget and hints, run on a goal that stands in a proof state (`engine_goal`); renders `Node` data back to source text for the sidecar (`nodes_sx`). Declares `engine_version` (3) and the lemmas of Lean's library its blocks cite (`eng_kit`). | `tactic.shard`, `arith.shard`, `elab.shard`. | `api.shard` (`engine_prove`, `script_source`, `engine_version`, `engine_kit`: what `prove` calls), `sidecar.shard` (the version, in the file's comment). |
| `producer.shard` (113) | A tactic library's run, the text interface (`META.md` §10 choice 2; deleted at §11 step 8). `tactic_hint` finds the delegation among an `auto`'s hints, `(tactic M.FN)`; `run_tactic` runs the named function of the loaded programs under `ev` on the goal and the hints as text and reads the block it answers. No function takes a load. | `reader.shard`, `ev.shard`, `etable.shard`. | `api.shard` (`tactic_named`, `tactic_run`). |
| `api.shard` (1,038) | The calls the directory's view offers (`mod.req.shard`; `META.md` §4), each over the function that does the work: a session over a load (`session_start`, `load_file`, `failures`, `records`, `record_line`, `counts_line`, `session_root`, `session_citing`, `session_stating`, `roots_agree`), a load's flags and what follows a load — what the loader's command does besides reading (`session_budget`, `session_states`, `session_both`, `session_unchecked`; `session_linked`, `program_text`, `facts_text`, `program_c`, `program_run`; `name_read`), a function's value by the evaluator over what it reaches of the session's program (`program_value`), a proof state over the elaborator's (`proof_start`; `proof_quiet`, the mark under which a refused step says its symbol alone, `said`), a reading a program holds — a module made in memory (`module_open`, `add`, `module_close`), a file opened (`file_open`), the check of a directory's implementation (`check_open`) — and its stops: a need (`need_open`, `need_met`, `need_load`) and a question (`proving_state`, `proving_goal`, `proving_hints`, `proving_key`, `proving_entry`, `proving_held`; `theorem_close`, `theorem_leave`, `theorem_pending`, `theorem_sided`, `theorem_by`, `theorem_counted`). `Module` is one of three — a `ModSt`, a check with the main line it ends in (`Ck`), or nothing to read —, and `stood` and `checked` turn where a reading stands into the answer: the records made, a question, or a need, the base's need met on the way (`based`). Then goals (`goal_new`, `goal_open`, `goal_term`), steps (`goal_step`, `run_script`, and `exact_term`, `apply_term`, `have_term`, `rw_term`, which take their term checked), terms (`read_term`, `apply_const`, `type_of`, `head_normal`, `unify_terms`, `resolved`, `statement_of`), a term written as source (`term_source`, over `source.shard`), a term and a goal shown (`term_show`, `goal_show`), the producers (`engine_prove`, `script_source`, `script_read`, `tactic_named`, `tactic_run`) and the sidecar's text (`sidecar_path`, `sidecar_read`, `sidecar_text`). `Session`, `Proof` and `Proving` are types of their own around `Load`, `El` and `Asking`. | `loader.shard`, `engine.shard`, `producer.shard`, `sidecar.shard`, `source.shard`, `dump.shard`, `facts.shard`, `emit.shard`, `lower.shard`, `run.shard`, `ast/script.shard`, `ast/records.shard`, `ast/prog.shard`. | Nothing in the directory: programs outside it, through the view (`v3/tools/load.shard`, `v3/tools/prove.shard`, `v3/examples/prover/`). |
| `source.shard` (958) | A checked term written back as source (`META.md` §4.7). `src_term` writes the tree in the short spelling — implicit arguments and levels left out, operators and the forms `if`, `dif`, `exists` as written, each constant by the shortest name the scope resolves to it, a hypothesis by its name, a bound variable under a name nothing in scope hides — or in the explicit one, `@NAME.{LEVEL…}` with every argument; it always answers a tree, with a gap (`src_gap`) where it could not write. `term_source_in` is the writer with its check: the short tree read back by the elaborator in the same state at the term's type and compared (`expr_eq`), then the explicit one, then the refusal. `term_show_in` is the writer for a person, which always answers: the short tree, a mark at each gap (`src_marks_in`), the marks beside it (`src_gaps_in`; `ast/script.shard` `Shown`). `goal_show_in` shows a goal from its closed statement, `(goal ((NAME TYPE)…) TARGET)`: the hypotheses the bound names of the tree, a hidden one with a `✝` a later one of its name (`src_hyp_names`); nothing is opened. `src_goals` counts a finished proof's goals written exactly (`SrcTally`), for the proofs' mode `goals`. | `elab.shard`. | `api.shard` (`term_source`, `term_show`, `goal_show`), `reader.shard` (`rd_proved`, the mode `goals`), `loader.shard` (the `GOALS` record). |
| `code.shard` (420) | A program's term written back as source (`META.md` §4.7): what a search finds. `code_tree` writes a variable, a numeral, a constructor, a call and a `match` whose rows are constructors over variables, and leaves a gap (`src_gap`) for a primitive, a `let`, an `if`, a lambda and a refuted row. `code_source_at` is the writer with its check for a term at a place — a module's scope, the variables there with their types, the type expected: the tree read back by `classify.shard` `read_et` with the passes a `fn`'s body goes through (`settle_body`, `expand_rows`) and compared (`code_same`: a call to a function and to an extern of one name are one term). `code_fn_source` is the same for a function's form, read back by `classify_form`. `value_source` writes a value. | `classify.shard`, `source.shard` (the gaps). | `finder.shard` (an answer's code), `prog/find.shard` (a value printed). |
| `v3/tools/prove.shard` (455) | The `prove` program, on the view alone. One loop defined by a measure (`pv_drive`) passes every stop of every reading it holds — each root's module (`file_open`), the module of each file a root imports (`need_open`, read one level deeper, then `need_met`), an implementation's check (`check_open`): a question by `pv_answer` — the sidecar's entry where it fits (`proving_entry`, `theorem_sided`; a schema-2 entry re-keyed by `theorem_by`), else the entry the sidecar holds under another key, run on the goal and kept under the present key where it closes it (`proving_held`, `theorem_by`: a re-key, nothing searched), else the script of the tactic library the hints name or of the engine, handed to `theorem_by`, and `PENDING auto_unsolved` with the reason where none closes the goal (`theorem_pending`); under `--measure` the session shows written proofs too (`session_stating`) and the answer is the build's with the two findings (`theorem_counted`). Prints the records and counts, and rewrites the sidecars of the files that gained a script (the `PROVED` records) — an implementation's beside the implementation file — or were read at an older schema or reconstruction version, keeping the code they hold for functions' holes (`sidecar_path`, `sidecar_read`, `sidecar_text`). | The view (`v3/meta/mod.req.shard`), `ast/records.shard`, `ast/script.shard`, `kernel/descent.shard`. |
| `sidecar.shard` (365) | The sidecar file, `FILE.auto.shard`: its two kinds of entry — a proof (`Auto`) and the code of a function's named holes (`Fill`; both `ast/records.shard`, with `Side`, a file's entries) — read (`sidecar_split`, `sidecar_entries`; `sidecar_schema` is 3) and written back whole (`render_sidecar`: a line an entry, each the text that reads back as the entry's tree, and the file refused where an entry has none); the fingerprint of a function's form as written (`form_fp`); and the form with an entry's code put in (`fill_form`: each `(hole NAME)` the entry names becomes `(hole NAME is CODE)`, the entry's measure goes before the body; `FitStale` where the entry was made for another text). | `engine.shard`, `tactic.shard` (the versions), `sexpr.shard`, `ast/records.shard`. | `loader.shard` (`read_sidecar`, `apply_fills`), `api.shard` (the view's three calls, for `prove`), `v3/meta/finder.shard` (`write_fills`); `elab.shard` (`hole_code`) and `classify.shard` (`read_eapp`) read the form it makes. | A root program: `eval direct v3/tools/prove.shard`, `v3/bin/prove`; tests `engine_test.sh`, `tactic_lib_test.sh` (`parity_test.sh` lists it among the drivers). |
| `unify.shard` (1,082) | Metavariables and first-order unification: the metavariable context (`MCtx`), assignment with occurs and scope checks (`assign`), `unify` with four outcomes (yes, no, stuck, exhausted), level unification, instantiation (`inst_mvars`: a solved metavariable replaced by its value, and by its value applied where it stands applied and the value is a function — `inst_beta`). A metavariable applied to distinct locals is solved by abstracting them (`assign_pattern`), the metavariables still open in the value raised over those locals first (`raised`), so that none is later given a local the value no longer binds. The context lists the metavariables still OPEN apart, newest first: every unassigned one is among them — an assignment is never taken back —, and the two passes that ask each unassigned one something walk that list and drop from it what was assigned since: a binder that closes takes its locals from their telescopes (`mc_drop_fvars`), and a term's end gives an instance its table's term (`elab.shard` `el_solve_instances`). A closed mismatch is decided by K's `is_def_eq`. The twelve functions of `unify_go` call each other and are one definition, measured as K's checker is: the depth, a rank, a list's length (47 descents at the end of the group). | `kw.shard`, `spelling.shard`, K's view. | `elab.shard` (every term), `tactic.shard` (`tac_match`, `rfl`, `apply`), `engine.shard`, `derive.shard`. |
| `matcher.shard` (650) | Generates the auxiliary definition a `match` elaborates to (`mt_generate`) and recognizes one by regenerating it from its type (`mt_is_matcher`). | `kw.shard`, `scope.shard`, K's view. | `elab.shard` (`elab_match`), `tactic.shard` (the case step of `reduce`), `define.shard`, `realize.shard`, `erasure.shard`, `derive.shard`, `template.shard`. |
| `kw.shard` (190) | The walk over K's terms from outside K: an environment, a local context and checker state (`W`), with K's `whnf`, `infer`, `is_def_eq`, `is_prop`, local creation and binder closing wrapped so that a failure is a value. | K's view only. | Every elaborating file: `unify`, `elab`, `tactic`, `arith`, `spelling`, `matcher`, `reader`, `loader`, `define`, `realize`, `derive`, `erase`, `erasure`, `template`, `classify`, `inhabit`, `run`, `predef`. |
| `elab.shard` (3,057), proof-related parts | The term elaborator the steps call for every TERM, PROP, LEMMA and FACT (`elab`, `elab_type`); the elaborator state `El`; `el_finish` and `unsolved_msg` (the refusals for undetermined arguments); `decision_of` and `no_decision` (what `decide` and `if` can decide); `el_sees` (can the module cite this constant); the `pending_obligation` refusal on citing a pending name. | `unify.shard`, `matcher.shard`, `scope.shard`, `spelling.shard`, `kw.shard`. | `reader.shard`, `tactic.shard`, `arith.shard`, `engine.shard`, `derive.shard`, `loader.shard`. |
| `loader.shard` (8,556), proof-related parts | Reads the sidecar once per file, and once for the implementation file of a view where its check begins (`read_sidecar`, over `sidecar.shard`), and puts the code it holds for functions' holes into their forms before any form is read (`apply_fills`: `FILLED`, or `PENDING fill_stale`); computes the file's parts of the key (`req_ctx`) and gives each accepted theorem its key (`accept_key`), the walk's memo kept in one field with K's memo of axiom closures (`Memos`); turns a reading and a question's answer into records (`RPending`, `RProved`, `REngine`, `RTactic`, `RSidecar`, `RRecon`; `rd_plain`, and `asked_plain` for an answer, applied to the load as it stood before the form that asked so that a form read again leaves one record); keeps the pending names (`Load.pending`); handles `(fulfills f.dec_N PROOF)` (`load_discharge`, `discharge_done`, `settle_discharge`, `fulfills_cycle`); keeps the question a reading stopped at (`Load.asked`), leaves one that a derivation's form asks (`rd_at`), finds the sidecar's entry for it (`asked_filed`: by the theorem's or the obligation's name) and answers it as a build does (`asked_sided`, over the reader's `asked_entry`); holds the names a prover wants fetched with every file (`Load.kit`); and handles a view's `fulfills` (`fulfil`, `fulfil_done`); checks a `bin`'s `requires` against pending theorems (`bin_requires`); prints every record (`show_rec`) and the counts. | `reader.shard`, `tactic.shard`, `elab.shard`, K. | `load.shard`, `api.shard`, `run.shard`, the loader tests. |

#### Other files on the path of a proof

| File | Why it matters here |
|---|---|
| `reader.shard` (970) | The entry for every proof: `read_proof` and `read_proof_go` choose among `(exact …)`, `(by …)`, `sorry`, `auto` (the `bad_proof` refusal is here). An `auto` is looked for nowhere: the statement is closed, made a goal and handed back with its key (`read_asked`, `RDWants` with an `Asked`; `req_key_alone`: `req_key` from no memo, `req_walk`), and its answer comes in as a sidecar's entry, whose block is run on the goal where its key is the statement's (`auto_fit`, `asked_entry`, `asked_by`: a build), as the proof state in which the goal is filled (`asked_close`), as a script a program found, recorded with its key, or the measure's findings (`RDSolved`, `RDMeasured`: `api.shard` `theorem_by`, `theorem_counted`) or as nothing (`asked_leave`). The load's mode is what a reading reports besides: under `goals` a block's goals are counted as they are written back as source (`rd_proved`, over `source.shard`); under `stated` a written proof that read is handed back as a question is, with what it declared (`read_stated`, `Stated`). `read_fulfills` and `read_discharge` do the same for `fulfills`. `read_decl` reads a form with nobody to ask and leaves an `auto` pending. |
| `spelling.shard` | `sp_canon`: Lean's class-method spellings read as this language's function spellings in goals, lemmas and `arith` rows; `sp_instance`: the fixed instance table behind `instance_needed`. |
| `v3/tools/load.shard` (337) | The `load` program: the records printed, the exit code (refusals plus errors). |
| `k/add.shard` | `identity_hash`, the content fingerprint. |

### K, the Init import, the replay gate

#### `v3/kernel/k/` — the sealed directory (one module, `kernel.k`)

- `mod.req.shard` (108) — the view: 8 `sig type`s (CheckedEnv AxMemo Tabs Run Ctx LDecl Loc Limits)
  and 64 `sig fn`s; the only way in. Rests on the public vocabulary (host name level expr
  decl intmap json verdict). Imported (`(import "k")`) by kw, loader, scope, initload, t0;
  tests hostile_test, k_client_test; pins k_client_{reach,admit,transfer}.
- `k.shard` (13) — the implementation's import list; declares nothing. The view's signatures are
  matched against what these imports declare (`load.shard --root v3 v3/kernel/k`).
- `env.shard` (39) — `CheckedEnv` (constants by 24-bit name key with buckets, quotInitialized,
  pinned names, node-id watermark) and `env_empty`; states the one-environment invariant.
  Rests on decl, intmap, verdict. Used by every other K file.
- `tc.shard` (2,756) — the type checker: `infer` (checking and inference-only modes), `whnf_core`,
  `whnf`, `is_def_eq` in Lean's order (quick check, proof irrelevance, lazy delta, eta, structure
  eta, string literal expansion, unit-like); a structure's recursor at a major premise that
  reduces to no constructor takes the fields as the projections of the major as written, where
  Lean takes those of what it reduced to (`to_cnstr_when_structure`); memo tables; `guard` (depth and heartbeat budgets);
  literal typing gated on pins; `reduce_nat` / `nat_apply` (the 14 accelerators); `reduce_native`
  (Unsupported). Its 60 functions that call each other, `infer` to `defeq_step7`, are one
  definition of the logic, each measured by the depth — a `Nat`, as the heartbeats are —, then its rank among the calls that stay
  at one depth, then what a walk or a loop of its own descends by; the 189 descents are proven
  at the end of the file. The depth steps at the three guard sites (`infer`, `whnf_core_c`,
  `is_def_eq_core`) and where `reduce_nat` normalizes an argument; a loop (`whnf_loop`, the two
  lazy-delta loops) goes round only when the heartbeat count advanced (`loop_advanced`), and
  is out of heartbeats otherwise; the walk to a projection's field ends at its index. Also `Ctx`, `LDecl`, `Loc`, `env_find`, `env_add`, `st_for`, `st_seed`.
  Rests on env, expr, level, name, intmap, util, verdict. Called by inductive, nested, add,
  axioms; through the view by kw (hence elaborator, unifier, tactics, definer, erasure).
- `inductive.shard` (1,364) — `add_inductive_core`: check the types, declare them, check and
  declare constructors (positivity, universes), elimination level, K-target, recursor types and
  rules, then `check_recursors` (each rule type-preserving). Budgets `budget_depth` 8192,
  `budget_ticks` 100,000,000, both `Nat`. Its nine walks down a telescope (`cit_binders`, `is_rec_argument`,
  `check_positivity`, `cc_binders`, `eoz_single`, `mri_open_type`, `open_ctor`, `open_pis`,
  `open_ctor_plain`) go on with a body they substituted into, or with what `whnf` made of it,
  so no term measures them: each spends a heartbeat at every binder (`a_step`, the checker's
  guard) and calls itself only when the count advanced below the limit since it was entered
  (`a_advanced`), out of heartbeats otherwise; the heartbeats left are the measure, and the 16
  descents are proven beside the walks. The fresh universe name is looked for among one more
  candidate than there are names taken. Rests on tc. Called by nested.
- `nested.shard` (1,047) — nested inductives: uniform-occurrence check, translation to auxiliary
  mutual types (`_nested` prefix reserved), admission through inductive.shard, translation back;
  `add_inductive` is the entry. The worklist of auxiliary types and the search for an unused
  auxiliary name stop at 100,000 (`nested_max`), out of heartbeats: the pin's two loops have no
  bound. Rests on inductive. Called by add.
- `add.shard` (518) — admission: `check_decl_core` per kind, `add_quot` (checks `Eq`'s shape,
  builds the four constants), `identity_hash` (a report fingerprint), the pin match
  (`pin_if_matches`, `ref_closure_ok`, `ref_matches`), the raw entry `check` / `check_with`
  (ingest, then check, then pin), `Limits` (a depth and a heartbeat count, `Nat`). Rests on nested, accel_pins. Called by import
  (`check_decl_pinning`, no ingestion) and, through the view's `check`, by loader, kw (`w_admit`),
  tests.
- `axioms.shard` (284) — `axioms_of`: a constant's axiom closure as a least fixpoint over
  "cites in type or value", inductive blocks resolved as a unit, memo (`AxMemo`) kept outside the
  environment; `ci_used`, `induct_ctors`, `names_union`. Rests on tc. Called by import (`-a`),
  loader (`policy_pass`, `check_bin`), reader (`ci_used` for requirement keys).
- `import.shard` (868) — the lean4export NDJSON import: table records (names, levels, terms,
  each compound term minted from the run's state), declaration records → `Declaration` →
  `check_decl_pinning`; an index or a count is read as a natural number, a negative one no
  field (`fnat`); an inductive record's exported types, constructors and recursors compared
  field by field with what K generated (`MISMATCH`); `Run` (tables, environment, state, five
  counts, axiom mode); `empty_run`, `run_on`, `run_resume`, `process_record`, `process_lines`,
  `show_verdict`, `show_counts` (a verdict's line and the counts' as texts, joined by the
  text module's `String.append` over literals, names' renderings and `String.ofInt`; the
  kind of a record that did not read is a text, and one whose kind is no UTF-8 is malformed
  as `kind`), `record_constants`. A key, a kind and each word the import tells apart is a
  text, compared by the text module's decision of equality. Rests on add, axioms, json,
  host.
  Called by t0, initload (`od_feed`), hostile_test.
- `accel_pins.shard` (5,135, generated below its marker) — `pin_candidates` (20 names),
  `is_pin_candidate`, then 206 reference declarations `rd_H` over shared term nodes `re_K` and
  names `rn_H`, the lookup `accel_ref` and `accel_ref_closure`. Produced by `gen_pins.sh`;
  checked by `t0_full.sh` (all 20 pinned on the export) and `k/test/accel_test.shard`.
  Rests on decl. Called by add (the match), t0 (`pin_candidates`), loader (`k_kit`).
- `refgen.shard` (651) — `show_refs`: prints each candidate's identity closure as `REF ` lines
  (the generated section of accel_pins), what a row cites above it: the names — each
  component a literal, `(sym "…")`, so that the table calls no maker of a symbol —, the term nodes,
  the rows, the table's buckets and the table, the closures. Generation only. Rests on add, host. Called by t0 under
  `--pins`.
- Six of these files (`tc`, `add`, `inductive`, `nested`, `axioms`, `refgen`) hold the proofs that their counters'
  recursion ends, beside the functions (`fulfills`), over the facts of `../descent.shard`, which
  reaches the directory through `../intmap.shard`. They are no part of K's program: a build
  passes them over, and `toolchain_check.sh` checks them.
- `test/tc_test.shard` (105 cases), `test/inductive_test.shard` (29), `test/nested_test.shard`
  (11), `test/add_test.shard` (321, with the one-counter census), `test/accel_test.shard` (98) —
  tests inside the seal; run by `v3/test.sh` on the bootstrap and by `k_clients_test.sh` through
  the V3 loader.

#### The vocabulary K is written over (`v3/kernel/`, public)

- `expr.shard` (1,545) — `Expr` (11 node kinds, each with node data `D`: id, hash, loose-bvar
  range, three flags — a bound variable's index, a projection's and the range are `Nat`, an id
  is an `Int` —), `Literal`, `BinderInfo`, `Memo`, `St` (fvar counter, heartbeats — a `Nat` —, node
  counter, memo); `mk_*` (anonymous) and `new_*` (identified) constructors; `ingest_expr` (the
  raw entry's rebuild); `Expr.size`, a term's derived size, by which `expr_eq` and
  `expr_eq_core`, which call each other, are measured, their descent proven beside them;
  the application spine (`get_app_fn`, `get_app_args`) with the facts a walk by the spine
  descends by — the head and the arguments together weigh what the term does
  (`exprs_weight`, `get_app_fn_lt`, `get_app_args_lt`, `app_arg_lt`);
  `same_node`, `used_consts`/`expr_consts`; instantiate, abstract,
  lift/lower, level instantiation, beta; `show_expr`, a term as a text in a notation that
  is not shard's (a string literal's bytes, a run of the library's, through `shown_run`). The header comments carry the typing,
  reduction and definitional-equality rules. Rests on level, intmap, name. Used by everything
  that builds or reads terms.
- `level.shard` (650) — `Level` (zero succ max imax param, and the elaborator's `LMVar`),
  `normalize`, `is_equivalent`, `is_geq`, `undef_param`; every function a definition, `normalize`
  and the order it sorts by through two facts about their helpers (`to_offset_le`,
  `push_max_args_weight`). Its sizes — a level's offset, its depth, the comparison's fuel —
  are `Nat`, and a counter is its own measure (`mk_succ_n`, `is_geq_core`); a metavariable's
  number is an `Int`, an id and no size. Rests on util. Used by expr, tc, elab.
- `decl.shard` (186) — `Declaration` (raw) and `ConstantInfo` (checked entries), hints, safety,
  recursor rules; the admission rules as comments. A declaration's counts — parameters, indices,
  fields, motives, minors, a constructor's place — and a definition's height are `Nat`. `verdict.shard` (66) — `Outcome`, `Reason`,
  `Resource`, `Verdict`, `Failure`, `KRes`. `name.shard` (200) — `Name`, `hash_name`, `name_key`,
  `mix`, `hash_under`. Also `intmap` (96), `util` (317), `json` (1,082); and `descent` (43), theorems that `util` and `intmap` cite.
- `kw.shard` (190) — the walk over K from outside the seal: `W` = environment + local context +
  state; `w_infer`, `w_whnf`, `w_is_def_eq` (and `_r` forms that keep K's failure), `w_local`,
  `w_pis`/`w_lams` (K's `mk_binding`), `w_admit` (K's `check` into the walk's environment),
  `reason_of`. Rests on the view. Called by elab, unify, tactic, arith, define, derive, erase,
  erasure, realize, matcher, reader, loader.

#### The Init side

- `t0.shard` (76) — the replay driver: `[-v] [-a] [-p] [--pins] CHUNK…`; reads each chunk,
  `process_lines`, prints non-ACCEPT verdicts and counts; `-a` axiom closures, `-p` the pins
  line, `--pins` the reference table; exit = rejected + exhausted + mismatched. Rests on the
  view, host. Called by `t0_full.sh`, `gen_pins.sh`, t0_fixture_test, route2_test, native_tie.
- `index.shard` (1,131) — the Init index: header, record table (64-byte rows, a theorem's with
  the closure the oracle lists for it), sorted name table (218-byte rows), declaration table
  (9-byte rows); `ix_build` (one pass, the oracle read first), range readers (`ix_read_row`,
  `ix_lookup`, `ix_names_under`, `ix_decl_of`), `ix_verify`. Rests on host, json, name, util.
  Called by initindex, initload.
- `initindex.shard` (66) — driver: build an index over an export and its oracle, or
  `--verify` one. Called by `kernel/test/init_index.sh` (keeps `v3/.cache/init.index` current
  and compares the hashes the replay's record names) and index_test.
- `initload.shard` (976) — the load on demand: `od_open` (meta line against the pin, index
  header, export size, and whether the replay's record stands: `od_licence`), `od_lookup`
  (name → ordinal), `od_walk` (the closure of the demanded records by range reads; in which
  mode a theorem is followed by its statement: `od_taken`), `od_feed` (lines through K's
  `process_record` on `run_on env`), `od_load`. Rests on index, the view, json, host. Called
  by loader (`init_through`, `init_demand`, `init_load`).

#### Scripts and fixed files

- `v3/export.sh` (63) — builds `init.ndjson` (lean4export `15f6055`, toolchain v4.33.1) and
  `init.axioms` under `$V3_EXPORT_DIR` (default `.shard-cache/v3-export`, untracked); writes the
  pin marker `init.ndjson.pin`; removes the replay's record with either.
- `v3/axioms.lean` (79) — the oracle: Lean computes each `Init` constant's axiom closure as a
  least fixpoint; one `AX name: axioms` line each.
- `v3/t0_full.sh` (124) — the replay gate, and the record of a full replay that passed
  (`init.ndjson.replayed`). `v3/t0_expected.txt` (1) — the pinned verdict line.
  `v3/t0_axioms_cmp.sh` (26) — K's `AX` lines against the oracle's.
- `v3/kernel/gen_pins.sh` (25) — regenerates accel_pins.shard below its marker.
- Tests: `state_test.sh` (the state discipline + `v3/pins/state/main.shard`, 28 controls),
  `t0_gate_test.sh` (the gate on stub engines, 5 scenarios), `t0_fixture_test.sh` (3,000 lines,
  closures vs oracle, one altered record a `MISMATCH`), `route2_test.sh` (K under `ev` vs K direct, byte-identical),
  `k_clients_test.sh` (K's tests through the V3 loader), `index_test.sh` (build, verify, six
  tampered inputs), `init_stated_test.sh` (a load that checks by statement gives the records
  of the load that checks every proof), `init_index.sh` (not a test: keeps the index current).

### Running, the back end, the build

#### Sources

| file | lines | what it does | rests on | called by |
|---|---|---|---|---|
| `prog.shard` | 734 | Programs as data: `EType`, `ELit`, `EPat`, `ETerm`, `ERec`, `EDecl`, `Prog`, `Val`, `EvRes`, `RunRes`, `Emitted`; the primitive table (36 entries, code and arity by identity); the identities of the runtime's cells. | `name`, `util`, `intmap` | the classifier and loader (build a `Prog`), `ev`, `lower`, `cgen`, `emit`, `dump`, `run` |
| `ev.shard` | 1,900 | `ev`, the definition of "run": links a `Prog` into a private form (constructors as tags, functions as indices) and runs it as a machine with an explicit continuation, fuel spent per function entry. Also `prepare`/`invoke`/`invoke_run` (the handle and its two doors), the argument validation, the text codec for command-line arguments, `run_prog`, the loop over a run's host calls (`run_loop`: a definition by the calls the run may still make, 10^18 at its start, `host_calls_max`), the extern wire by declared type (the seven host calls: a byte type at a subject's extern is `(List Nat)` or `(List Int)`, the subject's numbers kept as the wire's own list and handed to the host each by its remainder modulo 256, `host_nats`), the effect trace. | `host`, `prog`, `intmap`, `util` | `run.shard` (the door on a load), `api.shard` (`program_run`, through `run.shard`; a tactic library's run, through `producer.shard`), tests `ev_test`, `prims_test`, `entry_test`, `handle_test`, `rows_test`, `project_test`, `loader_test`, `calc_harness` |
| `run.shard` | 206 | A load's program run from an entry, the command line's `--run`: `run_load`/`run_load_as` prepare the entry at `ev`'s checked door with effects, refuse it `preconditioned` for what the load's environment shows of it that the program does not state (an evidence binder, a proposition field of a parameter's constructor), read the arguments by the text codec and invoke once. `value_load`: a function's value, the same door without effects — the arguments handed over as values and held to the parameters' types, the answer how the run ended or a refusal. | `loader`, `ev`, K's view (`kernel.k`), `kw`, `etable`, `prog`, `script` | `api.shard` (`program_run`: the command's `--run`, `--lowered`; `program_value`), `test/entry_test.shard` |
| `lower.shard` | 1092 | Back end stage 1, `lw_prog : Prog → Prog`: to a named form, the six expression rows for Init's primitives whose runtime operation differs (`Nat.div mod`, `Int.tdiv tmod ediv emod`), lifting of `if`/`match` in operand position, nested patterns to flat chains, a body's constants — applications with no variable in them — lifted to functions of no parameters, every operand an atom, back to indices. `lw_role` gives the eight wire roles. Refuses unlinked `sig`s, primitives with no runtime operation, string patterns. | `prog`, `name`, `util` | `emit.shard`, `cgen.shard` (`lw_role`), `load.shard` (`--lowered`) |
| `cgen.shard` | 1019 | Back end stage 2, `cg_prog`: the restricted form transcribed to C over `rt.h` — name mangling, tags (900–908 by role, others from 1000, odd for a type's second constructor), per-function text, a constructor's cell filled before the next allocation (an operand that allocates is bound first: the collector's rule), a function of no parameters that reaches no extern computed once (`cg_reach`: which functions reach one; `cg_once`: the slot's reader), the files (`prog.h` with what every unit reads, `main.c` with the tables and `main`, parts of 400 functions), each `.c` a translation unit of its own. Refuses anything outside the restricted form, a numeral pattern past the small integers, an extern with no shim, a missing `main` or one with parameters before the World, a constructor of more than 125 fields, a constructor named as a cell of the runtime at another place in its type. | `lower`, `prog`, `intmap`, `name`, `util` | `emit.shard` |
| `emit.shard` | 102 | The back end's driver `emit_prog`: lowering, generation, the `map` lines (C name, kind, identity, source file), the module count. | `prog`, `etable`, `lower`, `cgen` | `load.shard` (`--emit`) |
| `rt.h` | 1052 (C) | The runtime under the generated C, in two halves. Every unit's: tagged small integers, cells, the primitives' inline paths, declarations of the rest. `main.c`'s alone (`RT_MAIN`), once in a program: the allocator, the conservative mark–sweep collector that keeps its marks between collections, the slots of the functions computed once as its roots (`rt_once_bind`), bignum arithmetic, seven extern shims, traps, `SHARD_STATS` counters, `rt_init`. | libc, GNU C extensions, Linux `mmap`/`setrlimit` | generated C (`cc … -I v3/kernel`: `v3/build.sh`) |
| `std/host.shard` | 95 | THE ONE HOST FILE, the library's (`v3/std/host.shard`, module `std.host`; `LAW.md` §6, 69), which the toolchain imports as every program an engine runs does — the older path, frozen (`LAW.md` §6, 70) —: the World type and seven extern declarations, what crosses to the host as plain data, a run of bytes a list of naturals (`get_args read_file read_range write write_line write_file exit`); and the same calls over the library's types: `args_bytes` (the arguments, each a run of bytes) and `args_text` (each a text, or none where one is no UTF-8: a usage error of the command; `texts_of_runs?`), `print`, `print_line`, `write_bytes`, `write_bytes_line`, `read_file_at`, `read_range_at`, `write_file_at`, `read_file_at_bytes` (a file named by a text, or by a run of bytes whatever they are, its content a run of the library's bytes, `ByteArray`: made of the host's list and back by the byte array's own `ByteArray.ofNats` and `ByteArray.toNats`, loops that keep no frame a byte; those two are stated over the library's list and the host's list is Init's, so each call crosses, `(ByteArray.ofNats (List.ofInit a))`, `(List.toInit (ByteArray.toNats b))`). No function of it hands a toolchain program the host's list of numbers; the lists it hands and takes — a command line's arguments — are Init's, as the externs' are. | the text module's view, the byte array's, the crossing (`std/list_init.shard`) | every toolchain entrypoint; `ev.shard` (its driver performs the seven through the externs) |
| `v3/tools/load.shard` | 470 | The loader's command line, on the view. In this area: `--run MODULE.FN … -- ARG…` with `--fuel`, `--trace`, `--lowered` (`main_run` over `program_run`, the exit codes 2–6; a run is linked by what its entry reaches, a lowered run as an emit is, by what every function of the program calls), `--emit DIR` (`main_emit` over `program_c`: writes the C parts, `map`, `sources`; the `EMIT:` line), `--dump` (`main_dump` over `program_text`), `--facts OUT` (`write_facts` over `facts_text`). | the view; `api.shard` puts each call over `run.shard`, `emit.shard`, `dump.shard`, `facts.shard`, `lower.shard` | `eval direct v3/tools/load.shard …`, `v3/bin/load …`; `v3/build.sh` (the emit); most shell tests |
| `dump.shard` | 314 | A `Prog` as the canonical text that the bootstrap's `eval dump` also prints: one line per declaration, sorted; every name in full (`dm_name`), so a call prints the identity it was resolved to; outside the text, the measure clause and a literal's kind. A printer on `String` (`dump_prog` answers texts; the view's `program_text` hands their bytes on, a copy), its sort of lines by their bytes (`dm_sort`) also the facts table's; `dm_decl`, one declaration's line, is also what the loader compares two readings of a function by (`--both`) and a kept check's program with the tree's. | `prog` | `load.shard --dump`; `loader.shard`; `test/parity_test.sh`, `test/plain_test.sh`, `test/template_test.sh` |
| `facts.shard` | 259 | What the program-first reading asks K about Init's constants, as a table (`facts_lines`): for each constant a token of the closure's files can resolve to — with an inductive's constructors, a constructor's inductive, the types its fields are at and a projection function's structure — its kind, its binders' flags (written or not; runtime data, a type, a proof), an inductive's parameters, constructors and E view, a projection function's structure and field, whether its type ends in Prop. The driver prints the load's table joined with that of each implementation it linked, whose fork fetched what the main line did not (`facts_join`). The Rust bootstrap reads what a closure cites of Init by it. Its lines are texts, sorted by their bytes (`dump.shard` `dm_sort`). | `classify`, `erase`, `dump` | `load.shard --facts OUT`; `test/plain_test.sh` |
| `base.shard` | 108 | The base every file sees, beside what it cites of Init: the text of the module `shard.int` (`land`, `lor`, `xor` on `Int`), the test for its declarations and for a file that uses its operators. | `util`, `sym`, `name`, `sexpr` | `elab`, `prog`, `erasure`, `loader`, `load` |
| `intmap.shard` | 96 | A persistent map keyed by non-negative integers (a 4-ary trie). | `descent` | `ev` (function and tag tables), `cgen` (tags), K and the loader |

The other three roots of the build's inventory are drivers of other areas: `t0.shard` (K over the
export's chunks), `v3/tools/prove.shard` (the prover's command), `initindex.shard` (the Init index).

#### The Rust bootstrap (`rust_bootstrap/src/`, 9,022 lines; no README)

| file | lines | what it does |
|---|---|---|
| `bin/eval.rs` | 302 | The `eval` executable: `direct [--root DIR] [--facts F] [--std-root DIR2] FILE ARGS…` and `dump [--root DIR] [--facts F] [--std-root DIR2] FILE…` (DIR is `v3` where none is named; under `--std-root` every path that begins `std/` is read under DIR2, the loader's option of that name); runs on a thread with a 4 GiB stack (`SHARD_STACK_MIB`); the host handler for seven extern names, answering an extern declared over Init's types in Init's cells and any other in the runtime's. |
| `plain/mod.rs` | 1,275 | The reader's data and tables: programs as `prog.shard` has them — and the lambda of a body as read, a template with its signature and source, a shape and a demanded instance —, names as identities, a file's scope (`use`, its own types, the visible modules), the E table and its resolution (`etable.shard`), resolution over K's constants (`scope.shard`), the closure's files as modules (`loader.shard`: paths, imports, views, the seal's prefix; `std` and every path under it read under the library's root where one is given, `path_of`; a file named on the command line compared by its parts from the working directory, as the loader compares, `load_root_file`), every view linked to its implementation (`link_views`), Init's inductives and the closure's structures registered on citation. A file's bytes are read by the reader's own reader of source text (`plain/sexpr.rs`), and a file that does not read refuses the closure with the language's reason and byte; so does a top-level tree that is no list headed by a word (`unknown_form`), and an import of more than its path. A declaration of the logic is named `NAME` or `NAME.{u…}`, its universe parameters names and no one twice (`declared_name`, `reader.shard`'s `read_head`). A string literal's file is given the text module, and its literal is that module's function at the cells of the library's list (`std.list.List`), both by identity, whatever the file's scope makes of `List` (`read.rs` `text_literal`); where that list is not in sight the literal is refused (`no_list`), and a string registers no inductive of Init. |
| `plain/sexpr.rs` | 530 | The source tree and its reader, `ast/sexpr.shard`'s twin function for function: a file's BYTES to trees — a numeral of any size, a symbol, a symbol with its universe list, a string as its bytes, a list — by the language's whitespace, delimiters and escapes and no other reader's (`\xHH` one byte, `\u{H…}` as UTF-8; no quote form, no character or boolean syntax, a bracket a character of a symbol), with the language's refusals and the byte where reading stopped; the tree shown on a line for a message; 142 of the lines its unit tests. A symbol with a universe list is no plain symbol to the code that reads programs (`as_symbol`), which so has no reading of it, as `classify.shard` refuses it; the three places whose shard twins read through the list ask for the name (`as_name`). A string that is a term is refused unless its bytes are UTF-8 (`read.rs` `text_literal`, `char_literal`). One difference from the shard text, in no verdict: a `\u{…}` escape from U+400000 up, whose first byte the shard reader computes past 255, stands as the byte 255. |
| `plain/read.rs` | 2,017 | A derivation that registers and generates nothing, `(derive T (eq by F))`, as an entry of the decisions of equality (`registered`; `Tables::eqs`). `classify.shard`'s reading, function by function: types, terms, patterns, the written arguments that run, decisions, rows, numeral rows, `let` chains — a binding at the type it states —, signatures and bodies; a template's call and its static arguments — a name, a partial application, a lambda, a constant of the registry —, a template's signature and an instance read from the template's source (`template_sig`, `classify_instance`). It refuses nothing; a form with no reading is recorded and left out (a package passed to a template, a derivation that writes functions, a derived view). A derivation of `size` alone writes definitions with no program: it is passed over. |
| `plain/settle.rs` | 760 | `classify.shard`'s `c_type`, `settle_ops`, `expand_rows`: static types, the operators by their operands' types — `=` at a type the call of the one registered decision in sight of the body where neither operand is seen at another type (two texts' is the one the text module's view registers; no type has a row by its name), and said where there is none or the operands differ (`cmp_cond`, `Tables::eqs_in_sight`) —, the rows written out; the type a term states (`own_type`) and a template's call at the type arguments its arguments state (`tm_stated`, `settle_tm`, `tm_solve`); a term held at a type (`held_at`) and a held call's type arguments (`tm_solve_at`). |
| `plain/take.rs` | 389 | `classify.shard`'s `take_instances`, `take_lambda`, `take_held`: a template's call made the call of its instance, a lambda lifted to `OWNER.lam_N`, the instance's name, a held call's instance taken with the type expected of it; and the loop that reads the instances demanded from their templates' sources, to a fixpoint (`enter`). |
| `plain/record.rs` | 330 | `record` expansion, `make` and `with` over a record and over a structure of the file (`record.shard`'s twin). |
| `plain/structure.rs` | 394 | A `structure` of the closure read off its form, in K's place: the constants K holds of it by name — the structure, `NAME.mk`, a projection function a field —; what it is to a program (`erase.shard` `ind_eligible`, `package_fields`): an E type where every parameter is `(x Type)` or `(x Prop)`, every field a proof — by the classifier's test of a written type, under the variables a quantification binds — or at a type a program holds, and no name of a field's type is one two declarations answer; a package where every field is a proof, data, a function over such types or a package, one function at least; else no reading, said once and at each fn that has a binder or a result at it; its registration on the first citation by a program form, with its constructor's flags and the types its fields are at. |
| `plain/facts.rs` | 211 | The table `load.shard --facts` prints, read by the reader of source text: what the reader has in K's place. |
| `plain/out.rs` | 269 | The canonical text for a closure read (`dump.shard`'s format, every name in full), the evaluator's module — the runtime's cells under the runtime's names —, the entry of a run. |
| `eval.rs` | 1,067 | The evaluator: an environment machine over one value stack, reference-counted values; `if` by the constructor's position; `SHARD_PROF` call counts. |
| `prim.rs` | 182 | The primitives over arbitrary-precision integers: the eighteen bare-named ones and Init's twenty-one (`Int.tdiv` … `Nat.decLe`). |
| `ast.rs` | 81 | The AST. |
| `lib.rs` | 1,214 | The crate root, the allocator (mimalloc), 43 unit tests. |

#### Scripts

| script | what it does | called by |
|---|---|---|
| `v3/build.sh` | the emit — on the bootstrap or by the loader's binary —, then `cc` on the text's units side by side and the link; the inventory, the stamp, the shim `v3/bin/eval`; the emit tie (`--tie`); the kept checks of the toolchain's two views made ahead of the builds that use them (`--keep`) | CI, `v3/fmt.sh`, the shim (`--stamp`), `native_tie_test.sh`, `bin_test.sh`, `build_test.sh`, `shardfmt_test.sh` |
| `v3/native.sh` | CI's `native` job in one script: the toolchain built on the bootstrap and, beside it, the kept checks as soon as the loader's binary stands; then the emit tie, the toolchain check, the native tie, the suite on the binaries and the compile step's three scripts at the same time, each one's output held and printed in a fixed order | CI (`native`) |
| `v3/test.sh` | every entrypoint on one engine, in parallel; keeps outputs for the suite tie | CI (`v3`, `native`), authors |
| `v3/fmt.sh` | lists or rewrites sources that are not canonical; builds `v3/bin/shardfmt` when stale | authors; `shardfmt_test.sh` (`--list`) |
| `v3/t0_full.sh` | the engines' tie on 100,000 lines, then the full Init replay against its pins | CI (`replay`), `test/t0_gate_test.sh` (with stub engines) |
| `v3/t0_axioms_cmp.sh` | K's axiom closures against Lean's oracle file | `v3/t0_full.sh`, `test/t0_fixture_test.sh` |
| `v3/export.sh` | installs Lean (elan), builds lean4export, exports `Init` and the axiom oracle into `.shard-cache/v3-export` | CI, authors (once) |
| `v3/kernel/test/init_index.sh` | keeps `v3/.cache/init.index` current and prints `EXPORT INDEX`; `--current` never builds | `v3/test.sh`, `v3/build.sh`, most shell tests |
| `v3/kernel/test/suite_tie.sh` | compares two kept suite runs | CI (`suite_tie`), `native_tie_test.sh` (its self-test) |
| `bin/ci_docs_only.sh` | exit 0 when a push changed only `.md` files; `--self-test` | CI (every gate job's first line; `host` runs the self-test) |
| `bin/ci_record.sh` | `--stands PASS…`: exit 0 when each pass named is on record for the commit's files; `--passed PASS…` writes the record after checking what the pass read; `--stamp CLASS`; `--toolchain use` / `keep`: the toolchain a pipeline built, kept for the next of the same files; `--replayed keep` / `use` / `stands`: the Init replay's record, kept by the `replay` job and put beside the export a suite job built where it names that export's bytes; `--self-test` | CI (`v3`, `replay`, `native` through `v3/native.sh`, `suite_tie`; `host` runs the self-test) |
| `.gitlab-ci.yml` | the five jobs `host`, `v3`, `replay`, `native`, `suite_tie` | GitLab |

## K


K is the checker of L. It takes a checked environment and one declaration and answers. It has no
elaboration, unification, tactics or global state, and reads no file. The data it is written over
is public and outside its directory: `name`, `level`, `expr` (terms, node data, the state), `decl`,
`verdict`.

| file (`v3/kernel/k/`) | lines | holds |
|---|---|---|
| `env.shard` | 39 | `CheckedEnv`: constants by name hash, whether `Quot` is declared, the pinned names, the node-id watermark |
| `tc.shard` | 2,756 | type inference, weak-head normal form, definitional equality; memo tables; budgets; literal rules; the `Nat` accelerators; the descent of its 60 functions. K's `append`, `reverse` and a list's length are Init's `List.append`, `List.reverse` and `List.length`, and an element, a prefix and a suffix of a list its `List.get?Internal`, `List.take` and `List.drop`, run as the programs the library's list file realizes (`v3/std/init_list.shard`, which `util.shard` imports) |
| `inductive.shard` | 1,364 | inductive blocks: the checks, the constructors, the recursors and their rules; the descent of its walks. The names it composes — a motive's, a fresh universe's, an induction hypothesis's, and an auxiliary type's in `nested.shard` — are joined as text (`sym_append`, `sym_nat`: the text module's `String.append` and `String.ofNat`) |
| `nested.shard` | 1,047 | nested inductives through auxiliary mutual types |
| `add.shard` | 518 | `check`: admission per kind, the `Quot` constants, the pin match, the raw entry |
| `axioms.shard` | 284 | axiom closures |
| `import.shard` | 878 | export records → tables → declarations → checks; generated constants against exported ones. A chunk of the export is a run of the library's bytes (`process_lines`: its list asked once and made Init's by the crossing, the loop going on from what each record's parse left). A string of the export is a text in the JSON reader's tree — a key asked for, a record's kind, a name's component, the word of a binder, a hint and a safety —: a line whose string holds bytes that are no UTF-8 is no JSON, and the read of its chunk ends there (`MALFORMED json`). A number literal's digits and a string literal's bytes are taken as a run (`fstr_bytes`) |
| `accel_pins.shard`, `refgen.shard` | 5,135, 651 | the generated reference rows for the pins; their generator, on no checking path |
| `mod.req.shard`, `k.shard` | 108, 13 | the view; the implementation's import list |

### What `check` does

`check env st decl` answers `Accepted env'`, `Rejected reason subject` or `Exhausted resource
site`. First it rebuilds every term of `decl` from its structure. Then, by kind:

| kind | checked |
|---|---|
| axiom | the name is free; level parameters are distinct; no free or meta variable; the type checks and is a sort |
| definition | the same, and the value checks with a type definitionally equal to the declared one |
| theorem | as a definition, and the type is a proposition |
| opaque | as a definition; the value is never unfolded afterwards |
| inductive block | parameters, universes, strict positivity; K generates the constructors and recursors and checks that each recursor rule preserves types |
| `Quot` | `Eq` has the expected shape; K builds the four constants itself |

| reason | meaning |
|---|---|
| `Malformed` | not a well-formed input: `loose_bvar`, `fvar_in_type`, `mvar_in_value`, … Definitive. |
| `RuleViolation` | a rule refuses it: `already_declared`, `unknown_constant`, `app_type_mismatch`, … Definitive. |
| `Unsupported` | outside the profile: `unsafe_declaration`, `mutual_unsafe_block`, `native_reduction`, an unpinned literal |
| `ConversionNotEstablished` | the procedure did not find two terms equal; not a proof that they differ. Printed `conversion`. |

`Exhausted` is neither acceptance nor rejection, and is never cached. The budgets are a recursion
depth of 8,192 and 100,000,000 steps for each declaration; a numeral is capped at 128 MiB, a `pow`
or `shiftLeft` count at 32 bits. A result reached under a budget is the same under a larger one;
the loader has no option to raise them. Inference, reduction and definitional equality follow
Lean's kernel in its order, but for one term: where a structure's recursor meets a major premise
that reduces to no constructor, K takes the structure apart as the projections of the major as
written, Lean as those of what it reduced to — convertible terms, and the same rule
(`DECISIONS.md`, the checker K). Memo tables are fresh for each declaration and change cost only.

### The boundary

`mod.req.shard` is the only way in: eight sealed types and 64 signatures.

    (sig type CheckedEnv)
    (sig fn check ((env CheckedEnv) (st St) (d Declaration)) (Outcome CheckedEnv))
                                                    (v3/kernel/k/mod.req.shard)

The signatures are admission (`env_empty`, `check`, `check_with`, `limits`), readers of an
environment (`env_find`, `env_find_at`, `ci_*`, `identity_hash`, `env_pinned`), axiom closures
(`axioms_of`), the record import (`empty_run`, `run_on`, `process_record`, `process_lines`, …)
and the checker as a service (`ctx_new`, `st_for`, `infer`, `whnf`, `is_def_eq`, `is_prop`,
`mk_local`, `mk_binding`). A client cannot build a `CheckedEnv`: `env_empty` is the empty one,
and only `check` and the record import extend it. A client that names the constructor gets
`REFUSE NAME function_expected` (v3/pins/loader/k_client_reach). No signature takes two
environments. The service signatures answer about terms a client built; an answer extends nothing.

The view's importers are `kw.shard` (the walk the elaborator, the tactics, the definer and the
erasure build terms with), `loader.shard`, `scope.shard`, `initload.shard` and `t0.shard`.
`load.shard --root v3 v3/kernel/k` checks the implementation against the view;
`k_clients_test.sh` runs K's tests through the V3 loader, where the seal holds.

### The state discipline

Every term node carries a structural hash and cached flags, and a compound node an id. Ids come
from a counter in the checker state `St`, which every function takes and returns. An environment
records the highest id in it, the *watermark*. Equality takes two nodes with one positive id and
one hash as equal. Comparing two large terms (past 8,192 nodes walked as trees), it also keeps the
pairs of nodes it has found equal in that comparison — two positive ids and the hash both bear —
and takes such a pair as equal when it meets it again: a value used twice is compared once
(`expr.shard` `expr_eq`; `DECISIONS.md`, "The checker K"). A change to K must keep these rules
("hostile N" is a case of the battery):

| rule | held by |
|---|---|
| 1. Inside a check, no version of the state is advanced twice. | `state_test.sh` |
| 2. A state is made from nothing only in `empty_run` and `run_on`. | `state_test.sh` |
| 3. A run goes back to an earlier state only through `run_resume`: three uses in `check_into`, one in `process_record`. | `state_test.sh` |
| 4. Twelve named functions open or build a state. A thirteenth is an edit of the test. | `state_test.sh` |
| 5. A check mints above both the environment's watermark and the caller's counter, and writes the new watermark. | `k/test/add_test.shard` (census) |
| 6. Nothing takes two environments or puts one run's tables on another's environment. | hostile 18; pins `k_client_transfer`, `k_client_admit` |
| 7. The raw entry rebuilds every node, mints only what its table lacks, and starts from empty memo tables. | hostile 16, 19, 20 |
| 8. Every reader of an id reads the hash with it. | hostile 21 |
| 9. A positive id is written only by the five `new_*` constructors. | no test |

`state_test.sh` loads K with `load.shard --state`, requires every function that handles the state
(at least 300) to be judged `ok` or `primitive`, and runs the 28 controls of
`v3/pins/state/main.shard`. Its limits: a declared type is believed (control `lim_lie_out`), memo
tables are plain values to it, the primitives are read as given. The layers above K do reuse
states; what they build is admitted only as rule 7 rebuilds it.

### How Init gets in

`v3/export.sh` writes Lean's `Init` as text, one JSON record a line (`init.ndjson`: name, level
and term table lines, then declaration records in dependency order), and Lean's own axiom closures
(`init.axioms`, from `v3/axioms.lean`). K reads the export in two ways. *Whole*, by `t0.shard`,
every line in order: the replay gate. *On demand*, in a load: `initindex.shard` builds an index
over the export once (`index.shard`: a record table, a sorted name table, a table from name ids
to records), and a module may cite any declaration of the export, in full under `Init.` or bare
under a `use` line of `Init`: Lean's library is open in no file but by its lines (`LAW.md` §6,
66; `v3/pins/loader/init/main.shard`).
Before a file's first declaration the loader takes the names the file cites and a fixed kit of
names the toolchain itself builds (`init_kit` in `loader.shard`), walks their dependencies through
the index (`initload.shard`) and feeds those lines to K in export order, into the load's own
environment. Every record K is handed is checked; none is admitted on trust — a theorem that
enters by its statement (below) is handed as its statement. A name the toolchain builds from
a type it meets, outside both, is fetched when a declaration's reading is refused for lack of it,
and the declaration is read again (`settle_missed`). What a file is given does not depend on what
the load fetched for another file. The loader pins are loaded a second time in the reverse order and each
case's records compared with the first (`loader_pins_test.shard`). Only `Init` is exported; no
other Lean library can be imported.

*By statement.* A theorem of Init can enter a load as its statement alone. Its record is
followed through its name, its level parameters and its type, not through its proof, and K is
handed the axiom of that name and type (`initload.shard` `od_stated`) — an ordinary record of
K's, admitted by K's rule for an axiom; nothing of K is asked to believe a proof. What the
proof alone rests on is not fetched, and K's closure of axioms names the statement on whatever
rests on it. Two kinds of load read so (`loader.shard` `ld_init_mode`).

A load that reads programs alone (`--unchecked`: a build's read) passes Init's proofs over as
it passes a file's own. Every theorem is taken so, and the record of a `def` or a type
accepted there lists it under `axioms=`. The loader's policy permits such an axiom in that
load and in no other (`ld_stated`). A session's flag is set before its first file and no call
clears it; a load that checks, handed such an environment by hand, refuses what rests on a
statement (`POLICY`: `loader_test.shard`).

A load that CHECKS takes a theorem so where the replay's record stands for the export it
reads ("The replay gate" below: K accepted every declaration of that export, in another
process) and the index holds the theorem's closure: the axioms Lean's own closure of the
theorem lists, a mask of the three standard ones, written into the theorem's row when the
index is built (`index.shard`; `init.axioms` is the oracle the replay holds K's closures to).
A theorem whose closure names another axiom, or that the oracle does not list, is read
whole. In every closure a theorem taken so gives its place to those axioms (`loader.shard`
`stated_out`); then, as in any load, each discharged obligation gives its place to what its
proof rests on; and the names stand in the order of their text. So the records of such a
load are, byte for byte, those of the load that checks every proof (`init_stated_test.sh`;
`DECISIONS.md`, Measured), and the command says once what it took: `INIT: N theorems by statement, their proofs checked by the replay
(RECORD)`. The record stands where its first line is `shard init replay 1` and the byte
counts it names for the export and for the oracle are those the index was built over
(`initload.shard` `od_licence`). The hashes it names are compared by
`kernel/test/init_index.sh`, which sets a record that names other bytes aside, and
`v3/export.sh` removes the record with the export. With no record, or under `--init-whole`
(`session_init_whole`), a load that checks checks every proof it names: CI's check of the
toolchain's sources runs so, and so does every load of a CI job that found no record kept
for the export it built ("Build and gates", the replay's record kept).

Some closures are fetched whole in either kind of load, before anything else
(`init_whole_first`). In both, the twenty constants K computes on directly ("The accelerated
primitives" below, 539 declarations with what they rest on): K enables a shortcut only where
the closure under the name equals its reference kind for kind, and a theorem a pinned
definition cites must be a theorem. In a load that checks, also the definer's kit
(`define.shard` `df_kit`) — K computes a function defined by a measure at a closed argument
by unfolding Init's proofs of accessibility, and whole they unfold — and the three standard
axioms, so that an axiom a record states for a theorem's closure is a constant the load
imported. The set is fixed and fetched first. A theorem an environment holds by its
statement cannot be made whole afterwards, so nothing is read whole because of what reached
it: a theorem is read by what it is, and a load's records do not turn on the order of its
files. What differs, loudly: a reduction through a stated theorem's proof sticks. In a
build's read a function of Init's defined by well-founded recursion, outside the pinned
ones, does not compute at a closed argument, and a `def` or a type that needs it is refused
there where the check accepts it. In a load that checks by statement the same holds of such
a function over a relation the definer's kit does not reach, and `--init-whole` accepts
what needs it; none in the tree. The toolchain's kit is 775 declarations in a build's read,
where it is 1,083 whole; a function of Init's that decodes a text adds some 140, where it
adds 2,500 (`DECISIONS.md`, Measured).

| refusal | when |
|---|---|
| `export_pin_mismatch` | the export's first line names another Lean commit, exporter or format |
| `init_index_stale` | no index, or one built over another byte count |
| `init_unavailable` | the load was given no export: no file loads |
| `bad_import` | `(import Init)`: Lean's library is no file; the message says to cite a name of it in full or to open it, `(use Init NAME…)` |
| `init_refused` | K did not accept a record; its verdict follows |

### The replay gate

`v3/t0_full.sh` replays the whole export and passes when all of these hold:

1. On the first 100,000 lines the bootstrap and the compiled K each exit 0, each print a verdict
   line, and their outputs are byte-identical.
2. The compiled K's verdict line over the whole export equals the one line of `v3/t0_expected.txt`:
   `T0: accepted 57977  rejected 0  exhausted 0  mismatched 0  unsupported 0`.
3. The axiom closure K prints for every constant equals Lean's (`v3/t0_axioms_cmp.sh`).
4. All 20 pin candidates are pinned (`PINS pinned: … | unpinned:`).

*The record.* A full replay that passed the four writes `init.ndjson.replayed` beside the
export: `shard init replay 1`, the verdict line, the export's and the oracle's byte counts
and sha256, the pin, and the commit and time that wrote it. It is what a load that checks
takes Init's theorems by statement on ("How Init gets in"). It is not written under
`V3_T0_SKIP_FULL=1`, nor where a stand-in engine ran. The script replays chunks of the
export; chunks that are not the export's bytes are split again first. In CI the `replay`
job's record is kept for the jobs that run the suites ("Build and gates").

`mismatched` counts the inductive blocks and `Quot` constants where what K generated differs in
any field from what Lean exported. The driver does not check the export's first line; the pin of
a replayed file is the marker `export.sh` writes beside it. `V3_T0_SKIP_FULL=1` runs condition 1
alone. `t0_gate_test.sh` runs the script on stub engines (two that fail alike, or a log without
its verdict line, fail it); `t0_fixture_test.sh` and `route2_test.sh` replay 3,000 lines, and the
first replays them again with one inductive's exported `isRec` altered: `MISMATCH isRec Subtype`,
`mismatched 1`, exit 1.

### The accelerated primitives

K computes directly, instead of unfolding definitions: `Nat.succ` of a literal and the binary
operations `Nat.add sub mul pow gcd mod div beq ble land lor xor shiftLeft shiftRight` on two
literals; the type of a `Nat` or `String` literal; the expansion of a string literal. Each is
enabled for a name only when the declaration admitted under it, and every definition, opaque,
axiom and inductive type it cites transitively, equals a reference row structurally. There are 20
candidates (the fourteen operations, `Nat`, `String`, `Char`, `List`, `String.ofList`,
`Char.ofNat`) and 206 rows. A user's own `Nat.add`, or the genuine one over a respelled
dependency, is an ordinary definition and reaches no shortcut. A literal in an environment whose
`Nat` is not pinned is refused `nat_literal_unpinned_Nat`.

`v3/kernel/gen_pins.sh` regenerates the rows (`t0.shard --pins` replays the export on the
bootstrap, `refgen.shard` prints each closure). They are checked by condition 4 above, by
`k/test/accel_test.shard` (the rows replayed from the empty environment pin) and by hostile 7, 8.

## The trust base, file by file

`LAW.md` §4 states the trust base in short. This is the detail.

To *believe* a component is to rely on it without a check inside the system. Tests are named as
evidence; none of them is a proof.

### (a) For an accepted theorem to be true

The claim: when a load prints `ACCEPT T … axioms=A params=P`, the proposition K holds as the type
of `T` is derivable in Lean 4's type theory from the axioms `A` (the parameters `P` among them).

1. **The logic.** Lean 4's type theory as its kernel at v4.33.1 implements it, and the consistency
   of the axioms in `A` over it. K adds no rule.
2. **K implements the logic.** `v3/kernel/k/`: `env tc add inductive nested import axioms`
   (6,877 lines) and the generated table `accel_pins.shard`; the data they are written over,
   `v3/kernel/`: `sym name level expr decl verdict intmap util`, and `json` for the record
   import; and the programs of the library's functions those files call (`v3/std/`): the
   list file's (`v3/std/init_list.shard`: Init's `List.append`, `List.reverse`,
   `List.length`, `List.take`, `List.drop`, `List.get?Internal`, and `List.map` at two
   accessors), for K's own lists, which are Init's; and for a name's text, which is the
   library's own, the text module's (`string/`): `String.fromUTF8Nats`, a text of the bytes a
   literal writes, and `String.toUTF8`, a text's bytes read — a name's hash, a symbol's
   bytes, as numbers by the helper file's `text_nats` —; `String.fromUTF8?`, its decision of
   well-formed UTF-8, by which the import reads a name; `String.append`, `String.ofNat` and
   `String.ofInt`, by which K joins the names it composes and writes what it prints — a
   name, a level, a term, a verdict's line, the counts (`show_name`, `show_level`,
   `show_expr`, `show_verdict`, `show_counts`), which decide nothing: no check reads a
   printed text —; `String.beq`, by which two names are compared, and `String.compare`,
   by which two are ordered. A text is a run of the library's bytes, so those programs
   call the byte array's and the byte's (`bytearray/`, `uint/`): a run made of numbers and
   read as numbers (`ByteArray.ofNats`, `ByteArray.toNats`, each a loop of the byte array's
   own at `UInt8.ofNat` and `UInt8.toNat`), two runs joined, their size, their equality decided
   a byte at a time by its number, and their order. The text's and the byte array's views
   are stated over the library's list, so those programs call the list module's (`list/`:
   `list/list.shard` behind `list/mod.req.shard`): among them a list joined, measured,
   turned and cut, each a loop that keeps no frame of the stack for an element. And K's own lists being
   Init's, its files cross where they hand those functions a list or take one from them
   (`json`, `util`, `expr`, `k/import`, `k/tc`; and `k/refgen`, the generator of the table,
   on no checking path), by the two loops of the
   crossing (`v3/std/list_init.shard`: `List.toInit`, `List.ofInit`). That these are Lean's is
   proven in `tie/string.shard`, `tie/bytes.shard` and `tie/list.shard`, which no program
   reads; K's run rests on the programs.
   K is reviewed source, written function for function after Lean's kernel. It is not
   proved. `toolchain_check.sh` checks the declared types of its functions, and the logic
   holds every function of the directory as a definition — 617 written, and the 4,812 of the
   generated table's file —; nothing is stated about them but that their recursion ends.
   Evidence: the replay gate; the hostile battery (`v3/kernel/test/hostile_test.shard`,
   78 cases, declarations that must be refused and what K answers of those it accepts); the tests in `k/test/`.
   Two beliefs inside this item are easy to miss:
   - *Node identity.* Two terms with the same positive node id and the same hash are taken as
     equal without being compared, and within one comparison a pair of nodes found equal once —
     by their two ids and one hash — is not compared again. This is right only while an id names
     one node within an environment: the state discipline ("The state discipline" above), held
     by `state_test.sh` to the limits stated there.
   - *Accelerated primitives.* K computes fourteen `Nat` operations on literals, types literals
     and expands string literals itself. One believes each computes what the pinned definition
     defines (`k/test/tc_test.shard`: results, large operands, a wrong result for each).
3. **The engine that runs K.** The Rust bootstrap, `rust_bootstrap/src/`
   (9,022 lines, 1,328 of them its unit tests; the crates `num-bigint`, `num-traits`,
   `mimalloc`; the Rust compiler): its reader (`plain/`, 6,176 lines, the reader of source
   text among them: no parser but its own stands between a file's bytes and K) reads K's sources — every
   name to an identity through the file's scope, K's view linked to its implementation — and the
   evaluator runs them and supplies integer arithmetic and the host calls. What the reader reads
   is compared with the V3 loader's program on every toolchain root (`parity_test.sh`). It reads
   them by a table of facts about Init's constants kept in the tree (`v3/kernel/init.facts`,
   76 lines: which arguments of `List.cons` or `Prod.mk` exist at run time, which types run
   as their one field (`Fin`, `Subtype`), and the like; nothing of Lean's text, which no
   toolchain source names). The
   table is believed; the same test has the loader print it again from K. A `structure` of a
   closure the reader reads off its form, deciding itself what the loader has K decide — which
   fields are proofs, whether the structure is a type of a program (`plain/structure.rs`) —:
   believed as the rest of the reader is, and held to the loader's text where a closure with
   one is compared (`plain_test.sh`; no toolchain root declares one). So with a view: a call
   of a view's function is read by the `sig`'s own binders — which arguments are written, and
   which of them are evidence and no part of the program —, and a structure of the
   implementation takes the place of the view's `sig type` where it is declared, cited or
   not (the same test, on two pins). A checker
   run as a native binary (`v3/bin/load`, `v3/bin/t0`, …) adds the back end (`lower.shard`,
   `cgen.shard`, `emit.shard`), the runtime `rt.h`, `cc -O2`, and the bootstrap run that wrote the
   C text. The binaries are tied to the bootstrap by comparing outputs byte for byte
   (`t0_full.sh`, `native_tie_test.sh`, `suite_tie.sh`), not by a proof.
4. **Init is Lean's Init.** `v3/export.sh` builds the export from the toolchain
   `leanprover/lean4:v4.33.1` and `lean4export` at `15f6055`, both fetched from the network; it is
   not in the repository. A load checks four fields of its first line (the Lean commit, the
   exporter's name and version, the format version) and the byte count of the file its index was
   built over. Nothing fixes its bytes. K checks every declaration it reads, so another file
   cannot get an ill-typed term admitted; but axioms are admitted as written, and the policy takes
   the three standard names found in the file for the standard axioms. So one believes the file
   is the genuine export. Evidence: the replay gate on a fresh export — the count, the closures
   against Lean's own, and 206 declarations equal to rows committed in `accel_pins.shard`.
   In a load on demand, `index.shard`, `initindex.shard` and `initload.shard` choose which lines
   K reads. K still parses and checks each. One wrong choice is not refused: a name or level line
   left out reads as the anonymous name or level zero (`k/import.shard`). An index with one row
   altered, so that a record is read without the line that names it, is not refused either: the
   load prints the same records and exits 0, and the constant is no longer found under its name
   (`unknown_constant: Nat.mul._f`). So the index and the walk are inside the trust base for "a
   constant named as Init's is Lean's". No inconsistency has been built through them, and none is
   shown to be impossible.
   *By statement, in a load that checks.* Where the replay's record stands, such a load does
   not have K check the proof of a theorem of Init: K is handed the statement, and the proof
   is the replay's to have checked. One believes that the record is what `v3/t0_full.sh`
   wrote after a full replay that passed, on the export and the oracle whose byte counts it
   names; that the export, the oracle and the record are those bytes still — a load compares
   the byte counts with its index's, `init_index.sh` the sha256 before it, and nothing
   compares at the moment of a load —; and that the index's closure byte for a theorem is
   the oracle's line for it (`ix_verify` reads every row back against both files). A record
   written by hand makes a load take every listed theorem on trust: the directory of the
   export is believed as a build's outputs are. In CI the record is an earlier job's,
   carried by the runner's cache to a job that built the export again: there the export
   read and the export replayed are two files, held to be one by the byte counts and the
   sha256 the record names (`bin/ci_record.sh`, `replayed_names`), and the cache is believed
   as it is for a pass on record. Against a damaged theorem record, what the
   load that checks every proof gives and this one does not is K's refusal of the proof; an
   axiom's record is admitted as written by both. `--init-whole` is the load that believes
   none of this; CI's check of the toolchain's sources runs under it, and a pipeline that is
   not a push's uses no record.
5. **The account above K.** To K, view parameters and obligations are axioms. Which axioms are
   permitted, the replacement of a discharged obligation by its proof's closure and the refusal
   of a cyclic discharge are the loader's (`loader.shard`: `policy_pass`, `permitted`,
   `discharge_axs`, `load_discharge`). An `ACCEPT` record with an empty `params=` is
   unconditional only if that code is right. A view's parameters leave this account under
   `--link`: a `LINK` record is K's acceptance of the declaration in an environment where each
   discharged parameter is the implementation's constant, and that a discharge is of the view's
   type is K's answer too (`LANGUAGE.md`, "The link"). There the loader chooses the environment
   a constant is read from and compares nothing — a wrong choice hands K other terms, and
   yields no acceptance K did not make. The obligations stay in the account: in the linked
   environment too a measured function's descents are axioms to K, and a record lists what
   their proofs rest on in their place — what each proof rests on THERE, K checking the
   proof in the linked environment: an obligation the main line proved, and one an
   implementation proved where its own check left it on a parameter the link stands for
   (`link_proved`, `link_asked`: an implementation that consumes another view, as the
   library's text does the byte array's); any other by its account where it was proved. A theorem of Init that a load which reads programs
   alone took by its statement ("How Init gets in") is an axiom to K as well: the loader
   permits it in that load and in no other (`ld_stated`), and the record names it — the claim
   above holds of such a record as it stands, `A` naming what was not checked there. One a
   load that checks took by its statement, under the replay's record, is not named: the
   loader states the axioms of the theorem's own closure in its place (`stated_out`), and
   the claim above then rests on the replay for that proof (item 4). The order of the names
   in `A` and `P` is the order of their text, the loader's too.
   *A file's theorems by statement.* A load given `--proved` does not have K check the proof
   of a theorem that the record of its file's check names, where that record stands
   (`LANGUAGE.md`, "A file's proofs taken as checked"): K is handed the axiom of the
   theorem's name and of its statement, elaborated again from the source, and the loader
   states the axioms the record's mask lists in the theorem's place (`admit_proved`,
   `ld_stated_out`). The claim above then rests, for that proof, on the record: that it is
   what this loader wrote at the end of a load that read the file whole and in which K
   accepted the theorem on those axioms; that nothing altered it since — whoever can write
   the directory can write a record that makes a load pass over a false "proof", as whoever
   can write the binary can —; that the files it names by size and SHA-256 are the bytes
   that load read (`sha256.shard`: a collision or a wrong digest function would let other
   bytes stand; `sha256_test.shard`, `proved_test.sh`); and that the loader's comparison is
   right — every read of the tree logged (`ld_read`), the base's own text among them
   (`pv_seen0`), each file a record names found in that log with the same identity
   (`pv_same`), and the statement's key the record's (`load_proved`), so that a theorem whose
   statement this loader reads otherwise is checked. A record's `uses` line and the hash on
   a `thm` line reach nothing K decides: they set the keys of later statements and the hash
   a record prints. What the load that checks every proof gives and this one does not is
   K's refusal of a proof that is wrong in a file whose record names it; `proved_test.sh`
   holds that a file whose bytes changed is read whole. The link is not made over such a
   load (`pv_unlinked`: `link_proved`), so a `LINK` record never rests on a record of a
   file's check.
6. **What the statement says.** K checks the term the elaborator built. Which proposition a
   source statement denotes is decided by `reader.shard` and `elab.shard`; a mistake there gives a
   true theorem about something other than what the author wrote.

### (b) For a compiled binary to behave as its contract says

This is the older path (`LAW.md` rule 10; §6, 70): the seven host calls, the axioms about them and
the `bin` form, which the toolchain's own programs, `calc` and `shardfmt` still stand on. It is
frozen — no host function is added and no contract is added on axioms — and goes in an arc of its
own. What is believed of an executable a build of the compile system wrote, whose theorem is
stated on the machine's model and the kernel's with no axiom about a call, is not this list but
`LAW.md` §4's, "For an executable a build of the compile system wrote to end as its file's
theorem says".

The contract of a binary is its `bin` form: the requirements are theorems about the entry
function's definition and about observables of the World. Believe (a) for each requirement, and:

| component | files | what is believed | evidence |
|---|---|---|---|
| host-call axioms | the axioms the `bin` trusts | they are consistent together and true of the host | none |
| program = definition | `erase erasure predef realize template`; the registry that runs `Nat` and `Int` as integers, and its rows for the bit-level five (`base.shard`, `prog.shard`) | the program derived from a `fn` computes what its definition denotes | tests; no proof |
| the World used once | `thread.shard` | each World value is consumed at most once, so the axioms' order of effects is the run's; the types that box a World are the fixpoint over the whole table (`th_kinds`) | pins `thread_*`, `thread_carrier_chain` among them; `UNTHREADED` fails the load |
| the roster | `loader.shard` (`check_bin`) | the entry's closure calls no extern outside `externs`, and every extern of the roster takes the World last (`bin_no_world`: the host performs an extern by its name) | pins `bin_extern_outside`, `bin_extern_no_world` |
| the closure walked whole | `loader.shard` (`bin_closure`) | the functions the three checks above judge are every function the entry reaches: a step of the walk is a function seen for the first time, bounded by the table's count, and a walk that gives out refuses the bin (`closure_unwalked`) | `bin_test.sh` (4): 460 functions, more than 100,000 calls |
| the run, interpreted | `ev.shard` on the bootstrap | it computes the program | the suite |
| the run, compiled | `lower.shard`, `cgen.shard`, `emit.shard`, `rt.h`, `cc -O2`, libc, the OS | the binary computes the program | `lower_test.sh`, `native_tie_test.sh`, `bin_test.sh` |
| host calls | `rust_bootstrap/src/bin/eval.rs`; `rt.h` (`rt_get_args` … `rt_exit`) | each does what its axioms state | none |
| the entry | `ev.shard`, `run.shard` | command-line text becomes values of the entry's types | `entry_test.shard` |

An extern is an opaque constant in L. Nothing in L says what it does except axioms a file states
and trusts, such as `(axiom exit_exit ((code Int) (w World)) (= (w_exit (exit code w)) (some
code)))` (v3/examples/calc/calc_bin.shard). The compiled route carries no proof (`v3/build.sh`
says so), and the erasure's source calls itself a stated trust dependency. The contract says
nothing about memory, time, or a host call that has no axiom.

### What is not trusted, and why

A checked environment is extended in two ways only: by K's `check`, which rebuilds every node of
the declaration it is handed and reads none of the node data its author wrote, and by K's record
import, which builds its terms from text. The type is sealed ("The boundary" above). So a mistake
in a component below cannot get a declaration admitted that the logic does not derive.

| component | files | what a mistake can still do |
|---|---|---|
| reader, elaborator, unifier | `reader elab unify scope spelling matcher predef` | refuse good input; change which statement is proved (a.6) |
| proof steps | `tactic.shard`, `arith.shard` | fail to prove |
| automation | `engine.shard`, `prove.shard`, sidecar files, tactic libraries | fail; leave a stale stored proof, which is reported `pending auto_stale` and not used |
| the definer | `define derive template record inhabit` | define something other than intended; state a false obligation, which then stays in `params=` |
| clients of K's services | any caller of `infer`, `whnf`, `is_def_eq` | get a wrong answer for forged input; no acceptance follows from an answer |
| formatter, scripts | `v3/tools/shardfmt`, `v3/*.sh` | a gate script that passes wrongly hides a failure |

Not cleanly outside the trust base:

- *The seal.* The V3 loader enforces it; the bootstrap, which runs the toolchain, does not. The
  toolchain's own files are held to it by loads through the V3 loader (`parity_test.sh`,
  `k_clients_test.sh`, `v3/build.sh`). Such a load refuses a breach: a file that imports
  `kernel/k/env.shard` from outside the directory gets `LOAD-ERROR FILE private_module:
  kernel/k/env.shard is inside the sealed directory kernel/k — import the directory`. The
  bootstrap reads the same file without a complaint (`eval dump`, exit 0).
- *The index and the on-demand walk* (a.4) and *the loader's account* (a.5): above K, yet inside
  the trust base for the claims named there.
- *The erasure*: its source calls it untrusted. That holds for (a); for (b) it is trusted.

## The back end

The back end turns the program a load yielded into a native binary. It runs inside the loader's
process (`load.shard --emit DIR FILE…`); no program text is printed and read back.

| stage | file | from → to |
|---|---|---|
| representation | `prog.shard` | a `Prog`: declarations with every name an identity, every call head one of constructor, function, primitive, extern, every variable an index |
| lowering | `lower.shard`, `lw_prog` | `Prog` → `Prog` in the restricted form, or refusals |
| generation | `cgen.shard`, `cg_prog` | restricted form → C text over `rt.h`, or refusals |
| driver | `emit.shard`, `emit_prog` | writes `DIR/main.c`, `DIR/prog.h`, the functions in `DIR/pNNNN.c` (400 a file), `DIR/map` (each declaration: C name, kind, identity, source file) and `DIR/sources` (each module's file and hash); prints `EMIT: DIR entry=main.c modules=N declarations=M` |
| compiler | `cc -O2 -c` on each `.c` of DIR with `-I v3/kernel`, then `cc -O2` over the objects | a translation unit a file, `V3_CC_JOBS` of them compiled side by side (`v3/build.sh`, THE COMPILE); `rt.h` uses GNU C extensions and Linux `mmap` |

**The restricted form.** An atom is a variable or a numeral. A right-hand side is an atom
or a constructor, call, primitive or extern over atoms. A body is a right-hand side, a `let` of
one right-hand side, an `if` on an atom, or a `match` on an atom whose arms are flat (a
constructor over variables, a numeral, a variable). The lowering gets there by lifting
an `if` or `match` in operand position to a new function over its free variables (named `f.7`: a
numeric component no source name has), compiling a nested pattern to a chain of flat matches, and
binding every operand. The restricted form is still a `Prog`, so `ev` runs it (`--lowered`).

**Constants.** An application with no variable in it — its operands numerals and such
applications: a literal's cells, `(sym "Nat")`, a name built from literals — has one value
wherever it stands. The lowering lifts the largest such in a body to a function of no parameters
(`f.9`, as a join point is lifted, over no variable) and leaves the call; a function that has no
parameters already is left whole. Under `ev` the call computes what the application did. In a
binary a function of no parameters that reaches no extern — neither holds one nor calls a
function that does (`cgen.shard` `cg_reach`) — is computed once: at its first call, and every
later call answers the same cells (`v3/pins/emit/once`). So a literal is built at its first use,
and a table or a text a source file states as a function of no parameters (`prim_table`) is built
once in a run. Such a value is held to the end of the run. One with an extern in reach runs at
every call, as any other function does.

**Primitives.** The fifteen bare-named ones (`= + - < <= band bshr * mod / tmod ediv bor
bxor bshl`) and `Nat.sub land lor xor shiftLeft shiftRight beq ble` map to
runtime operations (`Nat.sub` to one of its own, zero where the second operand is the greater). The bit-level five are the engines' side of definitions — Init's
`Int.shiftLeft` and `Int.shiftRight`, the base's `land`, `lor`, `xor` on `Int`
(`base.shard`) — by rows of the registry (`prog.shard` `realization_of`): two's complement
on integers of any size, a shift by any count that is a natural number. `tmod` and `ediv`
are the lowering's own: no source writes them (`renamed_primitive`). `Nat.div`, `Nat.mod`, `Int.tdiv`, `Int.tmod`, `Int.ediv`,
`Int.emod` become an expression that tests for the zero divisor first. Any other
primitive of the table is refused: `Nat.gcd`, `Nat.pow`, and `Nat.add`, `Nat.mul` and the three
`Nat` decisions under those names (a function with a definition carries them as `+ * = < <=`).

**The generated C.** One `value_t s_NAME(value_t p_0, …)` per function, the name mangled
injectively from the identity. A self tail call reassigns the parameters and jumps; any other call
is a C call. A function computed once is two: its body as `static value_t k_NAME()`, and
`s_NAME()`, which answers the value in the function's slot of `rt_once_g` (a slot a function, at
its place among the functions) and fills an empty slot from the body — no value is the zero word,
so an empty slot is told from a full one. A `match` is a `switch` on the tag or the integer. An
`if` tests the low bit of the condition's tag, which says "second constructor of its type" as the
evaluator's tags do, so a binary takes the branch `ev` takes on a value of any type
(`v3/pins/emit/if_second`).

### The runtime's data (`v3/kernel/rt.h`)

| value | representation |
|---|---|
| every value | one machine word |
| `Nat`, `Int` | the same thing: an odd word holding a 63-bit integer, or beyond that a heap cell of sign and 32-bit limbs; arithmetic is exact up to 2^3840 |
| a constructor | a pointer to a 16-byte-aligned cell: a 32-bit tag, a 32-bit field count, the fields. `true`, `false`, `nil`, `none` are one shared cell each |
| tags | odd for the second constructor of a type, even for every other. 900–908 for the constructors the runtime itself builds and reads (false 900, true 901, nil 902, cons 903, none 904, some 905, pair 906, the World 908) — Init's `Bool`, `List`, `Option` and `Prod`, `Decidable`'s two as `Bool`'s, and a constructor so named in a file's own type; every other constructor two tags from 1000 in program order, of which it carries the odd one where it is its type's second |
| a list of Init's; `ByteArray`, Lean's `String`, `Array` | cons cells ending in nil, one per element; a byte is a small integer in a 32-byte cons cell |
| the library's list (`std.list.List`) | ordinary constructor cells, a `cons` over an element and the rest: its two constructors carry no role of the runtime's, whose `nil` and `cons` are Init's by identity, and each has a tag of its own |
| a text (`std.string.String`); a string literal | an ordinary constructor cell, the implementation's `String.mk`, over its run of bytes — itself a cell over the list of its bytes, a cell a byte (the row below) —; the evidence that they are UTF-8 is erased. A literal is the call of `String.fromUTF8Nats` at the bytes written, as numbers, a list of the library's: its cells are built at its first use and are the same cells at every later one (Constants, above) |
| the library's byte and its run of bytes (`std.uint.UInt8`, `std.bytearray.ByteArray`) | ordinary constructor cells: a byte `UInt8.mk` over its number, the evidence that it is below 256 erased; a run of bytes the implementation's `ByteArray.mk` over the list of its bytes, the library's list, each of them such a cell. No engine has a form of its own for either (rule 26) |
| a symbol | an ordinary constructor cell, `MkSym` over its text (`kernel/sym.shard`): the runtime has no form of its own for it, and equality is the text module's comparison of the bytes |
| a closure | none exists: every call is saturated and names a top-level function |
| the World | one cell; the host operations return the cell they were given |

**Memory.** Cells are bump-allocated in a 64 GB reserved region and reclaimed by a conservative,
non-moving mark–sweep collector that runs only inside an allocation. Its roots are the C stack,
the callee-saved registers, the five cells the runtime keeps and the slots of the functions
computed once (`rt_once_g`, bound by `main` — the one place the generated text holds a value
outside its functions); a per-slot bitmap of cell starts rejects words
that only look like pointers, and a freed cell carries a tag of its own, so a stale word that
names one marks nothing. Freed cells go to free lists by size and are used before the heap
grows. The marks are a second per-slot bitmap that a sweep leaves set: a cell that outlived a
collection is not read by the next one, which marks only through the cells made since. A full
collection clears the marks and reads every reachable cell; it runs when the marked bytes have
doubled since the last full one. A collection is due after an allocation of twice the marked
bytes, 64 MiB at the least, so a binary's memory stays near three times what is marked. What
is marked is the live cells and those that died since the last full collection — twice the
live ones before a full collection is due —, so the heap reaches three to six times the live
data (measured on the runs of the compile step's build programs, `DECISIONS.md` Measured).

The region does not move or grow. A run that fills it to its last byte goes on: from there every
request no freed cell serves runs a full collection, and the run ends, by name, only where that
leaves no cell of the size asked — a freed cell serves its own size alone, so the region can be
exhausted for one size while cells of another are free (`rt_heap_end_test.sh`, on the runtime
compiled over a region of 1 MiB).

The collector rests on one rule of whoever fills a cell: every field is stored before the next
allocation, and none is stored a second time. A marked cell then names marked cells only. The
generator keeps it — a constructor's operands are variables and small numerals, and a numeral
past 63 bits, which is a cell of its own, is bound before the constructor's cell is made
(`cg_ctor`; `v3/pins/emit/big_field`) — and so do the runtime's own builders of lists, pairs
and numbers.

| limit | what happens |
|---|---|
| a `match` no arm takes; a refuted branch reached | `rt trap: inexhaustive match in F`, exit 3 |
| the bare `/` and `mod` by zero, where a function nothing type-checks leaves them bare; Init's `Nat.div`, `Int.ediv` and their kin are total | `rt trap: div by zero (stuck on the interpreted engines)` and its like, exit 3 (under `ev`: exit 4) |
| `bshl` or `bshr` by a negative count, which only a function nothing type-checks can pass | `rt trap: bshl shift out of range (stuck on engines)`, `bshr` likewise, exit 3. A shift takes a count of any size at `Nat` and at `Int`, as under `ev`: `(bshl 1 64)` is 18446744073709551616, `(bshr -5 64)` is −1 (`v3/pins/emit/int_bits`, `init_prim`) |
| an `if` on a number | `rt trap: if on a value that is no constructor (stuck on the interpreted engines)`, exit 3 |
| an integer of 2^3840 or more | `rt trap: bignum too large (exceeds 2^3840)`, exit 3: a sum, a product, a `Nat.shiftLeft` whose result is that large (any count past 3840 on a nonzero number), where `ev` computes it. The toolchain's own binaries too: `v3/bin/load` ends so on a `--run` that reaches such a number and on a theorem K evaluates past it, where the loader on the bootstrap accepts both |
| the 64 GB region filled, and a full collection that leaves no freed cell of the size asked | `rt trap: heap exhausted`, exit 3 |
| recursion depth | a call that is not a self tail call uses the C stack; the limit is raised to 2 GB at start, best effort |

A program stuck at a primitive ends differently on each engine: the Rust bootstrap run directly
(`eval direct`) exits 2 with `error running entrypoint: …`; `load --run`, on either engine, exits
4 with `RUN: stuck guard in F`; a binary exits 3 with `rt trap: …`.

**Refused at the emit** (`EMIT: MESSAGE`, exit 2, nothing written; `v3/build.sh` prints
`FAIL: NAME: the emit (exit 2); EMIT: …`):

| message | cause |
|---|---|
| `unlinked sig fn NAME: no implementation stands under the view's signature (link the program by reach, or give the directory as a root)` | the program was handed over before it was linked: a program over the toolchain's view that did not ask (`program_linked`); the loader's own command links by reach before it emits (also `unlinked sig type`) |
| `the primitive NAME has no operation in a native binary (those that have one: the eighteen bare-named primitives; Nat.sub div mod land lor xor shiftLeft shiftRight beq ble; Int.tdiv tmod ediv emod) in F` | a primitive with no runtime operation |
| `a string pattern has no arm in a native binary (match its cons and nil cells) in F` | a string literal as a pattern; a source file does not get this far, the loader refuses the row first (`pattern_literal`) |
| `a numeral pattern outside the runtime's small integers in F` | a numeral pattern beyond ±2^62; one stands under a constructor, a numeral that is a whole row being read as a test (`v3/pins/emit/refused_numeral_pattern`) |
| `the extern NAME has no shim in the runtime in F` | an extern other than `get_args read_file read_range write write_line write_file exit` |
| `no fn MODULE.main to start from` | the root module has no `main` |
| `MODULE.main takes N parameters: a binary's main takes the World alone (a main with parameters before the World runs under the loader's --run only)` | a `main` with parameters before the World, which `--run` reads from the arguments (`v3/pins/emit/refused_main_params`); `takes no parameter` for a `main` of none |
| `the constructor NAME has N fields: a cell of the runtime holds at most 125` | a constructor of more than 125 fields: the allocator's size classes end at a cell of 1 KiB (`v3/pins/emit/refused_wide_ctor`; `wide_ctor` runs 125). Both evaluators run such a program |
| `the constructor NAME is the World's cell and must not be the second constructor of its type` | a constructor named `World` carries the World's tag, whose low bit is fixed (`v3/pins/emit/refused_world_place`). Both evaluators run such a program |

**What is proven, and what is not.** Nothing about the back end is proven — not the lowering, the
generator, the runtime or the C compiler. A theorem about a function, or a `bin`'s requirement, is
about the program's meaning in the logic, not about the binary. What holds a binary to that
meaning is agreement by test: the lowering against the program under `ev` (`lower_test.sh`), and
the binaries against the Rust evaluator (the ties below). Where a binary's answer is used as a
verdict — the full Init replay runs on compiled K — it rests on those tests.

## The two engines

The toolchain — the loader, the checker K, the provers, the tests — is itself a set of shard
programs under `v3/kernel/` and `v3/meta/`. Two engines run it.

**The Rust bootstrap** (`rust_bootstrap/`, about 9,000 lines; the binary is
`rust_bootstrap/target/release/eval`) is a reader and an evaluator and nothing else, with two
commands. `eval direct [--root DIR] [--facts F] FILE ARGS…` reads FILE and the files it imports
and runs FILE's `main` on `(World 0)` with ARGS as the arguments; the exit code is the program's,
or 2 when the closure does not load or the run fails. `eval dump [--root DIR] [--facts F] FILE…`
prints the closure read as a canonical text and runs nothing; its exit code is 3 when a form was
left unread. DIR is the package root, `v3` where none is named, as for `v3/build.sh`. It performs
the host calls itself and is trusted by review; its unit tests run in CI. A panic — an
internal error of the evaluator, never a program's — ends the process at once, exit 134 under
a shell: the release build compiles nothing in for unwinding (`Cargo.toml`, `panic = "abort"`),
and what runs on the evaluator takes 15 to 21 % less time for it.

*Its reader* (`plain/`) reads the toolchain's own sources and an ordinary program alike. A file
is a module named by its path under DIR, a name an identity resolved through the file's scope,
and a body is read as the loader's program-first reader reads it (`classify.shard`), from the
source and the types its binders state. The Rust side has no K: what that reading asks K about a
constant of Init it takes from the table F, which the loader prints for the closure (`load.shard
--facts F`, `facts.shard`). For the toolchain's own closure the table is a file of the tree,
`v3/kernel/init.facts` — `eval` takes it where no `--facts` is named — and it is believed: it is
how the authority reads K. `parity_test.sh` has the loader print it again from K over every
toolchain root and fails on a line that differs. A directory
import brings the view, and every view loaded is then linked to its implementation, whose `fn`s
and `type`s take the places of the view's `sig`s — the loader links a directory it is given as
a root, and checks it there. The reader refuses nothing — no seal, no view's privacy, no
mismatch between a view and its implementation: the loader is where a closure is refused — and
names on standard error each form it has no reading for, leaving its program out: a package
passed to a template, a `derive` that writes functions, a `(realize NAME (view))`. A function
that takes a function it reads as the loader does: the call names an instance, a lambda is
lifted, and the instance is the template's source read with its function binder standing for
what was passed (`plain/take.rs`; `LANGUAGE.md`, "An instance read from its template's
source"). A `(derive T size)` writes definitions with no program, and the reader passes it over
as it passes a `theorem`.

A `structure` of the closure it reads off its form, where the loader asks K
(`plain/structure.rs`; `erase.shard` `ind_eligible`). On its first citation by a program form,
a structure whose parameters are each `(x Type)` or `(x Prop)` and whose fields are each a
proof or at a type a program holds is a type of the program: its constructor `NAME.mk` at the
fields that are data, a projection `NAME.FIELD` the field's variable under a match, `make` and
`with` rewritten as the loader rewrites them. Whether a field is a proof is the classifier's
test of a written type, by its head and under the variables a quantification binds: a
comparison's or a connective's spelling, a constant whose type ends in Prop — of Init by the
table, of the closure by its declaration, a predicate declared by `inductive` among them —, a
function type or a quantification into one. A structure whose fields are proofs, data and
functions over a program's types, one function at least, is a package, and a fn with a binder
at it has no program of its own. What the form does not settle is said and nothing that rests
on it is printed: a parameter that is a value, a field at an `inductive` of the closure that
is data — which this reader reads as no program's type —, a field that is a function and no
package's, and a field whose type names what two declarations answer — K read the form where
it stands, with the declarations above it, and this reader holds the whole file's. Such a
structure is named on standard error where a program form first cites it, and so is each fn
with a binder or a result at it, which is left out.

*The runtime's cells.* A comparison answers `True` or `False`, and the host speaks `Cons`,
`Nil`, `Some`, `None` and `Pair` cells, as the bytes of a literal of Lean's `String` do in a
program erased from Init's material. A string literal of a source file is the library's
text, and its bytes are cells of the library's list, which go by their identity as every
other constructor does. Those seven are the constructors of
Init's `Bool`, `List`, `Option` and `Prod`, by identity: the reader hands them to the evaluator
under the cells' names, a native binary gives them the cells' tags (`lower.shard`, the wire
roles), and the loader's own evaluator `ev` builds them by those identities and an extern's
values by its declared types (`LANGUAGE.md`, Host calls). Every other constructor goes by its
identity; a native binary also takes the constructor named `World` of a program's own type as
the World's cell, by that name.

`parity_test.sh` compares the reader's text with the loader's over every toolchain root, and
`plain_test.sh` over ordinary closures, where it also runs calc's `main` on what was read.

**The native binaries** (`v3/bin/NAME`) are the same sources compiled by the back end above. To
build one, the loader is run over the root's closure with `--emit`: it loads the closure, lowers
it and writes C, and `cc` compiles that. The loader's own binary is built with the loader
running on the bootstrap; every other root of `v3/build.sh --all` is emitted by that binary,
seconds where the bootstrap takes minutes. A binary the loader's binary emitted rests on that
binary being a right compile of the loader, and `v3/build.sh --tie` is the check: each root's C
text produced again by the other engine and compared byte for byte. CI builds every root on the
bootstrap and runs the tie on every pipeline. A build loads a toolchain root `--unchecked`:
each `fn` is read as a program alone, whatever is proof is passed over — a proof written in
a body among it, and the proof of a theorem of Init, which enters by its statement ("How Init
gets in") —, a function that takes a function is read from its source, as are its
instances, and the check of the toolchain's sources is a load without the flag. The binaries are faster and unproven, and must agree with the bootstrap: a
difference fails a gate, one of the two is wrong, and what a program computes is what the
evaluator written in shard computes (`ev.shard`; `LAW.md` rule 21).

`eval direct` is the one spelling for "run this toolchain program". The test scripts call
`$EVAL direct FILE ARGS…`; `EVAL` is the bootstrap by default, or the shim `v3/bin/eval`, which
answers `direct FILE ARGS…` by running `v3/bin/STEM ARGS…` and exits 70 with a message when that
binary is missing or stale. It never falls back to the bootstrap; `dump` always goes to it. The
loader does not detect its engine, and its records do not name one.

| use | engine |
|---|---|
| the suite by default; every emit; the reference side of every tie; `eval dump` | bootstrap |
| the full Init replay (`v3/bin/t0`); the index build when `v3/bin/initindex` is newer than its sources; the formatter (`v3/bin/shardfmt`); the suite's second run | native |

| check of their agreement | compares |
|---|---|
| `parity_test.sh` | the bootstrap's reader and the V3 loader over every toolchain root: the two programs printed as one canonical text, byte for byte. The loader reads each root `--unchecked`, the reading a build compiles and a test runs |
| `toolchain_check.sh` | the same roots loaded checked by the loader's binary: nothing refused, every proof in them accepted, and the program again the bootstrap reader's text; the smallest roots, under 400 declarations (seven), loaded so on the bootstrap too, with the same text; the client of the facilities' view loaded with `v3/meta` as a further root — the check of the view's implementation against it — and once more with `--link`: no link fails and no parameter of the view is left under a linked declaration |
| `plain_test.sh` | the same over ordinary closures: byte for byte where the reader reads the whole closure, line for line where it does not; calc's `main` run on what it read against the loader's run, one of its arguments a line that is not UTF-8 |
| `route2_test.sh` | K run directly by the engine against K loaded by the V3 loader and run under `ev` (`k_clients_test.sh` runs K's tests the second way) |
| `lower_test.sh` | a program under `ev` as loaded and in its restricted form |
| `native_tie_test.sh` | fixed workloads under the bootstrap and the binaries: stdout, stderr, exit status and every file written, byte for byte, nothing normalized. The workloads are independent and run `V3_TIE_JOBS` at a time (default 8), each under both engines in turn; the log's order is fixed |
| `suite_tie.sh A B` | two whole runs of the suite, one per engine, entrypoint by entrypoint; only counts of seconds and of milliseconds and scratch names are normalized |
| `v3/t0_full.sh` | K's verbose output on the export's first 100,000 lines under both engines, before the full replay |

A difference is a defect of the back end; the fix goes there and the build is rerun.

## Build and gates

### `v3/build.sh`

| command | does |
|---|---|
| `v3/build.sh [SRC [OUT]] [--native] [--root DIR] [EXTRA…]` | builds SRC's closure (default `v3/kernel/t0.shard`) into OUT (default `v3/bin/STEM`); `--root` is the loader's root (default `v3`); EXTRA are further root directories and can only follow OUT. The emit runs on the bootstrap, or under `--native` by `v3/bin/load`, which must be current. Exit 1 on failure |
| `v3/build.sh --all [--bootstrap]` | builds the inventory: the loader on the bootstrap, then the other roots by its binary, `V3_BUILD_JOBS` at a time (default 8); under `--bootstrap` every root on the bootstrap. Keeps a binary whose stamp is current, writes the shim; exit = the roots that failed |
| `v3/build.sh --tie` | after `--all`: every root's C text produced again by the engine that did not build it (`v3/bin/emit/NAME/engine`) and compared with the build's, every file byte for byte; a control at the end, one altered byte that must be reported; exit = the roots not the same |
| `v3/build.sh --list`, `--stamp NAME`, `--shim` | the inventory, `NAME SRC` per line; the stamp `v3/bin/NAME` would carry now (empty: never emitted); writes `v3/bin/eval` |

*The inventory* is 33 roots: the four drivers (`load` and `prove`, programs on the facilities' view under `v3/tools/`; `t0`, `initindex`), the
search's driver (`find`), `v3/meta/test/calc_harness`, and every `*_test.shard` of
`v3/kernel/test/`, `v3/ast/test/`, `v3/meta/test/`, `v3/kernel/k/test/` and
`v3/examples/prover/`. The formatter is built on demand by `v3/fmt.sh`. A root of the inventory
is loaded `--unchecked`; any other SRC is loaded checked, as every load is. The build has no
flag for the other reading, and it refuses a word beginning with `--` that it does not know,
so none reaches the loader's command.

*The engine of an emit.* The loader's own root is emitted on the bootstrap and never by a
binary, so no binary builds its successor. A missing or stale `v3/bin/load` fails a build that
names it (`--native`, or a root of `--all` after the loader's); nothing falls back to the
bootstrap. On the dev box `--all` builds the loader in 141 s of emit and 10 s of compile, then
the other 31 at 8 roots at a time, whose compiles fill the machine, in about 180 s.
The tie of that build, the bootstrap emitting 31 roots again 8 at a time, is 393 s.

*The readings of a toolchain root.* A build compiles the reading of programs alone, and so
does every test that runs or dumps a toolchain root: `--unchecked`. `parity_test.sh` holds
that reading to the bootstrap reader's text (`eval dump`) on every root, under both engines.
The load without the flag is the check of the toolchain's sources, and it runs on the
loader's binary: `kernel/test/toolchain_check.sh` loads every root checked — under
`--init-whole`: every proof of Init the sources name is checked there, the replay's record
or none —, requires that nothing is refused and compares the program with the same text. On the bootstrap that load
is the loader interpreted, running the checker over the sources it is written in; the script
runs it there for the six roots under 400 declarations and compares the two engines
(`LAW.md` rule 21).

*Linked by reach.* A root that uses a directory module through its view names no further
root for it: an emit prints every program, and the loader checks the implementation in each
such view's directory on its own and links it (`LANGUAGE.md`, "Linked by reach") — K's, the
facilities', the library's text with its run of bytes, its byte and its list under it, the
formatter's `print` and `reads`. The emit's `REACH DIR`
lines say which, and `v3/build.sh` puts those directories' files into the binary's stamp.

*The stamp* (`v3/bin/NAME.stamp`) is a hash over the root's closure sources, the `.shard` files of
the directories its emit linked by reach and of any named as a root, every `.shard` file of `v3/kernel/`, `v3/kernel/k/`, `v3/ast/`, `v3/meta/` and `v3/meta/prog/`, the loader's command `v3/tools/load.shard`, `rt.h` and the compiler
flags. Any edit of a kernel source makes every binary stale. It does not cover the Rust evaluator
or the C compiler. A build hashes every file that can enter its stamp before the emit reads any,
and compares the stamp's files with those hashes after the compile: when one was edited, created
or removed while the build ran, the build fails with `FAIL: NAME: changed during the build:
FILE…` and leaves no stamp beside the binary. A file outside the stamp, or one touched with its
content unchanged, fails nothing (`build_test.sh`). A stamp says the binary is a build of
sources that are checked where a load checks them, and the shim runs no binary without a
current one.

*What a build writes.* By default everything is under `v3/bin/` (untracked): `NAME`,
`NAME.stamp`, `NAME.build.log`, `emit/NAME/` (`main.c`, `prog.h`, the parts, `map`, `sources`,
`root`, `extra`, `engine`). The objects of the compile are scratch and removed after the link. NAME is OUT's last component. With an OUT elsewhere the binary and `OUT.stamp` stand
there, and the log and the emit directory are still written under `v3/bin/` by that name, so two
builds whose outputs share a last component overwrite each other's. A failed C compile prints
`FAIL: NAME: cc:` with the compiler's first `error:` line, then the path of the log, which holds
the compiler's whole output. A root over Init needs a current Init index; the build never builds
one.

### `v3/test.sh`

`bash v3/test.sh` runs every *entrypoint* — a test program or script — `V3_TEST_JOBS` at a time
(default 8) and exits with the number that failed. Those that take longest on the bootstrap
start first (the script's `first`, a hint kept by hand), so a run is as long as its longest
entrypoint; the log is in the list's order whatever started first. The entrypoints are found by pattern:
`v3/kernel/test/*_test.shard` and `v3/kernel/k/test/*_test.shard` (run as `$EVAL direct FILE`; the
exit code is the failure count), `v3/kernel/test/*_test.sh`, the compile system's
`v3/compile/test/*_test.sh` (the `compile_…` rows below) and `v3/tools/*/test/*_test.sh`.
`V3_ENGINE=native` runs them on the binaries through the shim; `V3_TEST_OUT=DIR` keeps each
entrypoint's output, exit status and seconds for `suite_tie.sh`; `V3_NATIVE=1` adds the native tie, the compile step's three tests of a project's build program (`v3/compile/test/claim_build.sh`, `stop_facts.sh`, `tie_shapes.sh`) and the search's of its proofs (`v3/search/test/findproof.sh`), four which run in a lane of their own beside the pool, one after the other: a build of theirs is a load of the view's implementation checked at 4 GB — on the kept checks of the view when they stand, in minutes when they do not —, and the built program's run after it holds from 1 to 20 GB by the program for one to five minutes, the lexer's for twenty (`OPEN.md` §1; `V3_CLAIM_JOBS` is how many `claim_build.sh` starts at a time).
Some shell tests keep a scratch root under `v3/` (`v3/NAME_XXXXXX`) and remove it on exit.

| entrypoint | purpose |
|---|---|
| `entry_test.shard` | command-line arguments validated against an entry's parameters before it runs; an entry with an evidence binder or a proposition field refused by a load's run |
| `ev_test.shard` | `ev` on hand-built programs: each rule, guards, fuel, externs, deep recursion |
| `expr_test.shard` | K's term utilities and a node's hash, range and flags |
| `handle_test.shard` | `prepare` and `invoke`: refusals by name, the two doors, one handle invoked many times, a run with effects, and a run allowed no host call (exhausted `host_calls`) |
| `hostile_test.shard` | declarations K must refuse, each for its stated reason, through K's view |
| `json_test.shard` | the JSON reader |
| `k_client_test.shard` | a client of K's view builds a raw declaration, checks it, reads the result |
| `prover_test.shard` (`v3/examples/prover/`) | a client of the facilities' view (`v3/meta/mod.req.shard`): a session, a project file loaded, goals stated and worked one step at a time — script steps, steps handed a checked term taken from the goal or built by a call, a premise left as a goal, a refusal after which the kept state goes on; each closed goal's term has, as K infers and checks it, the statement for its type; and terms written back as source (`term_source`): each spelling pinned, a goal's hypotheses by their names, the refusals for a hidden hypothesis and for an unknown; and a goal and a term shown (`goal_show`, `term_show`): the hypotheses under their names, hidden ones marked, a premise with the unknown `apply` left open and the same premise once a sibling solved it, a statement's unknowns each once beside the tree |
| `level_test.shard` | universe levels |
| `module_test.shard` (`v3/examples/prover/`) | a client of the view that builds modules in memory: forms added as source trees, each `auto` asked in order with its hints and answered by the program's own prover (a checked term from the goal, script steps, `arith`), one left pending, one answered with an unfilled state (a reading error; the kept question answered again), a measured function's obligation asked and closed in a later `add`, the records each `add` answers with, a closed module imported by a second and by a file loaded afterwards (`after.shard`), the refusals of a module's state and of `module_open`, a session that goes on after readings that failed, a record made in a later `add` than it was declared in, another module read between a question and its answer, and a function of a module it built run for its value (`program_value`): a list, a number through a call, out of fuel, and the refusals before a run — an argument of another type or one too many, evidence, a name the program does not hold |
| `loader_pins_test.shard` | every `v3/pins/loader/CASE` loaded and compared with its `;; expect:` line; loaded again, last first, with the same records; and in that second run, under the proofs' mode `goals`, every goal a block's proof met written back as source and read again — a goal refused for any reason but an unknown fails the test, and so does a run that meets fewer goals than `goals_floor` (4,500; the pins' blocks meet 4,790) |
| `loader_test.shard` | the loader beyond the pins: records, visibility, a loaded program run, a load with no export, a root read after a root that failed; a theorem of Init taken by its statement named on the record, and a load that checks refusing what rests on it |
| `matcher_test.shard` | a generated matcher is recognized from its type; an imposter is not |
| `prims_test.shard` | every primitive under `ev`: a positive, a negative and a boundary case |
| `prog_test.shard` | a `Prog` built by hand and looked up |
| `project_test.shard` | definitions erased to programs and run: decisions as conditions, a matcher |
| `reader_pins_test.shard` | every `v3/pins/reader/*.shard` read and compared with its `;; expect:` line |
| `reader_test.shard` | the reader: every form, scope resolution, the refusals with their reasons |
| `rows_test.shard` | `String`, `ByteArray`, `UInt8`, `Fin` and structure projections as run-time values |
| `sexpr_test.shard` | the s-expression reader and every one of its errors; the writer back: a tree's line, none for each kind of tree no text reads back to; the symbol of bytes a printer built: the text where they are UTF-8, across the cuts of a long one, and the spelling where they are not or begin with its mark. Given files, every form of each written and read back |
| `sha256_test.shard` | `sha256.shard` on twelve inputs, each digest the text `sha256sum` gave: no byte, the standard's two examples, and lengths on each side of a block's end and of the padding's second block |
| `unify_test.shard` | the unifier's outcomes: exhausted, blocked, assigned, refused; the open metavariables — every unassigned one and, gone through, no other — and a closed local taken from their telescopes alone |
| `k/test/accel_test.shard` | the accelerated primitives' reference matcher, inside K's directory |
| `k/test/add_test.shard` | admission to the environment, quotients, the one node counter |
| `k/test/inductive_test.shard` | inductive types admitted, their recursors generated |
| `k/test/nested_test.shard` | nested inductives |
| `k/test/tc_test.shard` | the type checker on a hand-built environment |
| `bin_test.sh` | calc's `bin`: record, requirements, trace, native binary, two negatives |
| `build_test.sh` | `v3/build.sh` on one small program through a stand-in C compiler: the first error of a failed compile shown, a source edited during the build refused a stamp; a source with a type error fails the build at the emit; the loader's `--unchecked` on the build's command refused |
| `calc_main_test.sh` | calc's `main` under `--run` prints the model's output, byte for byte |
| `calc_test.sh` | calc's functions under `ev` against recorded reference answers |
| `define_test.sh` | calc's functions get definitions with equations; theorems citing them accepted |
| `derive_test.sh` | `derive`: the library's procedures register; a program over derived equality runs |
| `engine_test.sh` | the proof engine: sidecars replay and regenerate identically; an obligation delegated with `auto` is proved, entered under its name and discharged; `auto` inside an implementation is proved into the sidecar beside the implementation file and replayed; the `auto`s of a file the root imports are proved into that file's sidecar; its reach over calc |
| `source_text_test.sh` | every form of every tracked `.shard` file under `v3/` written as a line that reads back as the form (`sexpr_test.shard` over the files); the sources that do not read are the two pins broken on purpose; and half a megabyte of forms the script writes, read back on the Rust evaluator under a stack of 64 MiB: a whole file's read keeps no frame for each byte |
| `handle_cost_test.sh` | only `prepare` links; no other file names a handle's internals, but for the search's machine (`narrow`, `task`, `drive`, `finder`) |
| `x86_test.sh` | the x86-64 model loads, its first theorem is accepted, and its runs of programs assembled by hand are the processor's (on an x86-64 Linux machine). It and the three below are entrypoints of their own so that the suite runs them side by side; what they share is `x86_common.sh` |
| `x86_asm_test.sh` | the model's assembler: its fact accepted, two listings refused, its bytes for three listings the bytes assembled by hand; the demonstration's file run by the model and the processor |
| `x86_write_test.sh` | the kernel at the model's boundary and a program's view of it: the rules of the system calls `write`, `read` and `open`, each by the kernel's next answer, accepted on Lean's axioms and no parameter; and the view `v3/os/world` checked against the model, its implementation — every law discharged by a proof on Lean's axioms and no parameter, none pending, none in error; what the view proves of its own laws accepted on the view alone |
| `x86_trial_test.sh` | the trial of low-level code as shard: the model's laws and those of a function's frame (`frame.shard`), the contracts of the trial's code (`models/x86/buffers_facts.shard`), a listing's code in place in its loaded file, a state of a process whose stack is anywhere (`process.shard`), and the theorems that the trial's file exits with 19 (`buffers_run.shard`) and the demonstration's with the low byte of what its function computes (`demo_run.shard`), each started with its stack anywhere, are accepted, and the trial's file runs to what the evaluator computes |
| `x86_derive_test.sh` | the tactic library that derives nine of the trial's proofs (`models/x86/derive.shard`) loads, every function of it a definition, and `prove` on a copy of the model without the stored blocks writes the committed file again, byte for byte |
| `compile_pass_test.sh` | the compile system's pass (`v3/compile`): the intermediate machine and the pass are definitions; the machine's laws (`ir_laws.shard`: more fuel changes no answer, a greater depth changes none, the rule of a call that returns and of a call that may nest), the pass's theorem (`x86/module.shard` `module_realizes`, and `wmodule_deep`, the same at every depth of a run with the words a level for each) with what `compile` answers of a module that has a call that may nest (`compile_inv`), and the laws under it are accepted; the functions the pass finds its table and its words a level by are definitions with their equations. It and the ten below are entrypoints of their own for the reason the model's four are, and share `x86_common.sh` with them |
| `compile_calls_test.sh` | the first program through every layer: six functions over words with calls, a test and a loop; each function's intermediate code against the function, a call by its callee's tie; the compiled module's statement at the seam, the link theorem and the theorem that the file exits with 22 are accepted |
| `compile_calls_file_test.sh` | that file run: the evaluator's status of the function the file enters, the model's run of the file and the processor's are 22 |
| `compile_calls_cases_test.sh` | that module, one of functions with locals in the frame and one of the four comparisons, each run one call at a time: thirty-three calls agree between the intermediate machine's run, the model's run of the compiled file and the processor's |
| `compile_argsum_test.sh` | a program of its command-line arguments through every layer: `argsum`, the sum of the decimal numbers after the program's name. The model's statement of a process's arguments carried to the memory a function is entered with, the rule for a byte's read and the pass's proof of a byte load, the intermediate code against its meaning where a memory holds the arguments, the link theorem for a data range that reaches above the data, and the file's theorem for every list of arguments, on Lean's three axioms and no parameter |
| `compile_argsum_file_test.sh` | that file run with seven lists of arguments: the evaluator's status of `argsum` of each, the model's run of the file started with those arguments and the processor's are one status |
| `compile_file_test.sh` | a program's file made by no hand: the libraries a World program's build proves its executable from — `compile/x86/file.shard`, the file as a function of what a program says of its start, of its module and of the entry's index, with what it is for that file to end as the program's meaning says — within a depth the statement names (`file_ends_deep`), and at the depth 0 — and the theorems that give it from the file's facts and the entry's tie in any memory the start leaves, to the status and the World the meaning gives of that start; `compile/start_rep.shard`, what a start hands an entry as the representations a tie's hypotheses are written in; `compile/short.shard`, the meaning of a file that refuses the inputs its code has no room for — load, the file's functions are definitions with their equations, and each theorem is accepted on Lean's axioms and no parameter; and THE LINE between the compile system's own files and a library of representations, by reading them: the first import nothing of the second, and the steps of a build name no representation (`LAW.md` §6 ruling 37); the step that proves a program's file from them, and the programs it is used for, are checked by `compile/test/claim_build.sh` (native only), not here |
| `compile_greet_test.sh` | a compiled program that writes: the libraries of its chain accepted on Lean's axioms and, beyond them, on the kernel's view alone (`v3/os/world`: `compile/test/held.sh`) — the run of intermediate code with what is outside a process, the pass's theorem and the link over it, the system call's code at a seam, the rules that tie a function that writes and the same at a World with the lemmas the tie's proof cites — and its meaning and code as definitions; the tie and the file's theorem (`compile/examples/greet/greet_claim.shard` `greet_file_ends`) are a claim whose proofs the program's own build makes; they, the file's cases and the processor's runs are checked by `compile/test/claim_build.sh` (native only), not here |
| `compile_say_test.sh` | a compiled program that writes in a loop over its arguments: the libraries of its chain accepted on Lean's axioms and, beyond them, on the kernel's view alone (`v3/os/world`: `compile/test/held.sh`) — the rules of a run with what is outside for a branch, a tail call and a call of a function of the program, the rules of a tie (`compile/tie.shard`), the rules at a World of a call whose callee leaves the memory as it was, and those of a tie within a depth: of a call that may nest and of a call of a function tied within a depth of its own (`compile/tie_at.shard`), what the count its code keeps gives a write (`compile/examples/say/say_len.shard`) — and its meaning and code as definitions; the ties of the four functions and the file's theorem (`compile/examples/say/say_claim.shard` `say_file_ends`) are a claim whose proofs the program's own build makes; they, the file's cases and the processor's runs are checked by `compile/test/claim_build.sh` (native only), not here |
| `compile_up_test.sh` | a compiled program whose code stores what it computed: the libraries of its chain accepted on Lean's axioms and, beyond them, on the kernel's view alone (`v3/os/world`: `compile/test/held.sh`) — the rule of a run for a store, the rules of a tie with a condition on the memory left (`compile/tie.shard`) and the same at a World (`compile/tie_at.shard`), the representations' lemmas the ties cite (`compile/lib/rep.shard`), the library of a list a function makes in a buffer its caller gives (`compile/lib/fill.shard`: nineteen lemmas, the address after the bytes a definition with its equations; `compile/lib/rep.shard` `buf_cell`), a library in which code allots — a region with a mark and a chain of cells (`compile/lib/region.shard`), with the one lemma by hand of the meaning of `thrice`, which has a pool beside such a region (`compile/examples/thrice/thrice_len.shard`; the pool's library is `compile_rel_test.sh`'s): their lemmas, and their layout functions definitions with their equations —, the library of a tree of a meaning's own type (`compile/lib/sx.shard`: the depth of its brackets a definition with its equations, five lemmas; `compile/lib/tree.shard`: a node a block of four words, the representation a definition with its equations, twenty lemmas), the module's theorem and the link — and its meaning and code as definitions; the ties of the four functions and the file's theorem (`compile/examples/up/up_claim.shard` `up_file_ends`) are a claim whose proofs the program's own build makes; they, the file's cases and the processor's runs are checked by `compile/test/claim_build.sh` (native only), not here |
| `compile_rel_test.sh` | libraries a build's ties rest on that no other entrypoint holds, the files loaded with nothing refused and nothing pending, their functions definitions with their equations and each theorem accepted on Lean's axioms and the kernel's view alone: the tie whose answer is a relation (`compile/tie_r.shard`), the allotting library behind shared names and the layout said by a description (`compile/lib/heap.shard`, `shape.shard`), bytes read as a span and lists as linear memory (`span.shard`, `guard.shard`, `recs.shard`), the lexer's descriptions and hand lemmas (`compile/examples/lex/`), and memory said as pieces that lie apart with a pool of blocks on it (`compile/lib/own.shard`, `own_at.shard`, `blocks.shard`, `blocks_reg.shard`); the ties over them are their programs' builds' (`claim_build.sh`) |
| `compile_produced_test.sh` | the meanings of the seven programs whose intermediate code and claim a producer wrote (`compile/examples/twice/twice_src.shard`, `compile/examples/echo/echo_src.shard`, `compile/examples/shout/shout_src.shard`, `compile/examples/wrap/wrap_src.shard`, `compile/examples/digits/digits_src.shard`, `compile/examples/bars/bars_src.shard`, `compile/examples/flags/flags_src.shard`; `compile/PRODUCER.md`), of five functions with no file a producer was handed too (`compile/examples/fills/fills_src.shard`: three lists made of a string in a buffer, two functions that write one whole), of the example of a program on a buffer (`compile/examples/under/under_src.shard`), of the program on a buffer a producer was handed after it (`compile/examples/nums/nums_src.shard`), of the example that builds a chain of cells in a region (`compile/examples/rev/rev_src.shard`), of the two programs on a region producers were handed after it (`compile/examples/back/back_src.shard`, `compile/examples/sift/sift_src.shard`), of the example on a pool beside a region (`compile/examples/thrice/thrice_src.shard`), of the example whose function calls itself and goes on (`compile/examples/nest/nest_src.shard`), of the program with such a function a producer was handed after it (`compile/examples/mirror/mirror_src.shard`), of the example that reads a text into a tree (`compile/examples/tree/tree_src.shard`), of the program on such a tree a producer was handed after it (`compile/examples/mend/mend_src.shard`) and of the two examples the last three were produced after, one that tests a byte and one that counts (`compile/examples/skip/skip_src.shard`, `compile/examples/tally/tally_src.shard`): they load, their functions are definitions with their equations — what a program's build reads of a meaning to state and prove the facts its proofs want of it (`compile/stop_walk.shard`) —, and the outside's facts of a process that has stopped, of a write and of a test (`v3/os/write.shard` `write_all_stopped`, `write_all_dead`; the view `v3/os/world` `stop_if`, `stop_dif`), are accepted on Lean's axioms and, beyond them, on the kernel's view alone (`compile/test/held.sh`); that the produced code is tied to them and that the programs' files end as they say is claimed, and checked with the facts each build makes by `compile/test/claim_build.sh` (native only), not here |
| `index_test.sh` | the Init index built and read back, each theorem's row with the closure the oracle lists; six tampered inputs refused; built with no oracle, no row has a closure |
| `init_stated_test.sh` | a load that checks by statement, on a record the test writes with the true byte counts: its records are those of the load under `--init-whole`, byte for byte, on a fixture of theorems that rest on each of Lean's axioms through a theorem of Init and on a library file whose measured function K computes at a closed argument; it says once what it took; with no record, or one of another export's or another oracle's byte count or another first line, it checks every proof |
| `k_clients_test.sh` | K's tests loaded by the V3 loader (`--unchecked`) and run under `ev`, so K's view is enforced; and that every file of the trust core imports files of `v3/kernel` and `v3/std` alone |
| `kept_test.sh` | kept checks on the fixture `v3/pins/kept`: the first load with `--kept` checks and writes, the second uses the record, and both print what a load without the flag prints; the record's lines are the lines the directory's check prints when it is loaded alone; the C text on a used record is the checked load's, every file; a directory that does not read as programs alone is never written; ten changes that must not use a record — a byte in a private source, in the sidecar, in the view, in a file outside the directory, the sidecar removed, one created, a view created in the other place, the record cut short, a line of it altered, another instance budget — beside an unchanged directory that still does; a planted type error refused, the record that stood there left as it was; `--kept` beside `--link` refused |
| `proved_test.sh` | a file's proofs taken as checked, on the fixture `v3/pins/proved` copied to a scratch root: the first load with `--proved` writes a record of each file with a theorem to name and prints what a load without the flag prints; the second takes twelve theorems of three files by statement, says so once, and prints the same records; a record names each file by the size and the digest `sha256sum` gives, an absent sidecar as absent, the base by its path, the theorems accepted on Lean's axioms alone with the axioms each rests on, not the one that rests on the file's own axiom, and after a theorem the lemma its proof cites; a record is not used and the file is read whole after a byte added to a file it sees, a sidecar created, the record cut short, another instance budget; a proof broken in a recorded file is refused by that load and the next, and the failed load writes no record; no record of a file that sees a view or stands in a sealed directory; the link of a load that took a theorem by a record is refused; a library file with two files under it (`v3/std/tie/init_string.shard`) by its records gives the checking load's records; `--proved` beside `--kept` or `--unchecked` refused |
| `loader_pins_list_test.sh` | the cases `loader_pins_test.shard` lists are the directories of `v3/pins/loader/`: none unlisted, none missing, none twice |
| `lower_test.sh` | seven programs as loaded and under `--lowered`: same streams, same exit |
| `messages_test.sh` | what a refusal says after its reason: the counts of an arm's names, what to do with an `(import Init)` line, the file a refusal inside an implementation names, the row that makes rows unreachable, what to write for `mutual`, `instance`, a bare `true` |
| `parity_test.sh` | the Rust reader and the loader agree on every toolchain root, and the table of Init's facts in the tree is what the loader prints from K over those roots (above) |
| `plain_test.sh` | the Rust reader reads twenty-one closures to the loader's program, byte for byte: calc's, two with records, one with a directory module, the formatter's sources with their two directory modules (their derivation of a size passed over), four of functions that take a function — an instance read from its template's source, and a call at the type arguments its arguments state —, one of calls that stand before their callees, one of a definition of the file itself given its program by a `realize` and called below it, three on the library's text (`v3/examples/string`) — two on the files that run Init's functions, one on the library's own text module with its directory —, two with a `structure` in programs, and three with a view: one whose function takes evidence, one whose opaque type a structure of the implementation holds an invariant in, one whose implementation proves the descent of a function by a measure (`v3/pins/loader/view_evidence`, `view_invariant`, `view_fulfills_obligation`); nine of them read by a load that checks and once more by the build's reading, which is given the four views' directories and passes over the proofs of their requirements and of that descent; on the two readings' fixture every line it prints is the loader's but three of a function the two readings give differently (92 of 105, 8 forms named unread); calc's `main` run on it prints what the loader's run prints, a line that is not UTF-8 among its arguments (a program's arguments are bytes on every engine), and the structure pin's `main` its eleven lines |
| `path_test.sh` | one example end to end — load, run — and three breaks that must fail |
| `reach_test.sh` | linked by reach, on `v3/pins/reach`: a run links what its entry reaches — a view's implementation and the one behind the view that consumes — with no directory named, and as with the directories named in any order; a view the entry does not reach is never checked; a load that only checks reads no implementation; a dump and an emit ask for every view, and one whose implementation does not check fails the load; a proof of a reached implementation that does not hold fails the run; in a load that keeps checks the check is the kept one, the C text the same bytes |
| `readings_test.sh` | a `fn`, a lambda it lifts and a supplied `realize` read as programs alone are the programs their elaborated bodies erase to, on one fixture — held against the program a build's reading of the fixture makes, as every load that checks holds them —; what that reading does not hold reported `unread`, six functions; that reading run; a written proof refused where that reading is the only one; a build's reading over a theorem and a fulfills, passed over, and over functions that take a function, each instance from its template's source; a call at the type arguments its arguments state, in all three readings — a `let`'s binding at the type it states and a type argument that only the type expected of the call fixes among them —, a lambda without its result refused by both loads, and one inside a proof read by both; a theorem of Init taken by its statement in a build's reading, named on the record of what rests on it |
| `route2_test.sh` | K under `ev` prints what K run directly prints, on 3,000 lines of the export |
| `rt_heap_end_test.sh` | the runtime at the end of its region, compiled over one of 1 MiB (`test/rt_heap_end.c`): filled to the last byte it collects in full and goes on, the five cells it keeps and a kept list whole after 64 times the region's size in dropped lists; full of kept cells it ends as `heap exhausted` |
| `state_test.sh` | K's sources never advance one version of the checker's state twice |
| `std_test.sh` | every file of `v3/std` loaded in one process with the text module's directory, its example and the file that ties the module to Lean's text, and linked: the files' theorems held by name on Lean's axioms alone, the module's functions and requirements by name, the tie's theorems linked on no parameter; the module's directory loaded alone, citing nothing of Lean's text or of Lean's lists; the three text examples (`v3/examples/string`) run against the bytes they should write; and of the byte's module, the byte array's and the list's the same — each signature a definition of its implementation, each requirement proved, the six functions the list's view states in full templates, the example's theorems and the tie's linked on no parameter (`v3/std/tie/bytes.shard`, `v3/std/tie/list.shard`), the directories loaded alone citing nothing of Lean's bytes or lists, the examples run (`v3/examples/bytes`, `v3/examples/list`); the text's and the byte array's implementations resting on no parameter but those of the views under them, the list's among them; and of the crossing (`v3/std/list_init.shard`) the two conversions each the other's inverse on no parameter, each run as its loop, the loops' equations linked on no parameter |
| `t0_fixture_test.sh` | K on 3,000 lines of the export: all accepted, axiom closures equal the oracle's; one inductive record altered is `MISMATCH`, exit 1 |
| `t0_gate_test.sh` | `t0_full.sh`'s tie under stub engines: agreeing on a failure does not pass |
| `tactic_lib_test.sh` | a tactic library as an ordinary program: replay, regeneration, two producers; a block citing a lemma no file names, replayed after the lemma is fetched and proved once |
| `tactic_test.sh` | calc's 100 claims as theorems by proof steps, each accepted by name |
| `template_test.sh` | templates: instances within the budget; the dumped programs hold no lambda |
| `wire_test.sh` | the seven externs declared on plain data — a run of bytes a list of naturals — and Init's types, performed by the driver against the real host, a checked entry's parameters that are runs and integers; bad ones stuck |
| `tools/shardfmt/test/shardfmt_test.sh` | the formatter: scenarios, command line, contract, and the format gate |
| `native_tie_test.sh` (`V3_NATIVE=1`) | the native tie (above); needs every binary of the inventory current |
| `compile/test/claim_build.sh` (`V3_NATIVE=1`) | the build programs of the example programs whose proofs are claimed, and of one claim of functions with no file (`compile/examples/fills/fills_claim.shard`: its facts and ties, and that nothing is written): each built by the loader's binary checked against the view and run — the facts it states of the meaning, each function's tie and the file's theorem accepted by K, the directories of the views they rest on checked in the same run — the kernel's, the platform module's — and THE LINK leaving each on Lean's axioms and no parameter, the file written after that and run in the model and on the processor (`v3/compile/README.md`); native only (`LAW.md` §6 ruling 35) |
| `compile/test/stop_facts.sh` (`V3_NATIVE=1`) | what a build makes of a meaning, on functions in shapes no example program has: which facts are stated and accepted, which are not stated, which are stated and left pending, and that the build goes on (`v3/compile/README.md`); native only |
| `compile/test/tie_shapes.sh` (`V3_NATIVE=1`) | what a walk ties, on code and meanings in shapes no example program has: that a build of meanings that call themselves under a measure ends, which facts are stated and accepted, which ties are filled and accepted — those of code that makes a list in a buffer among them — and the three that must be left (`v3/compile/README.md`); native only |
| `search/test/findproof.sh` (`V3_NATIVE=1`) | a proof looked for by the search, the elaborator its judge (`v3/search/findproof.shard` over the compile step's prover): of 34 theorems — chains over a relation, the longest three levels reach and one fact past it, facts with a quantified premise, statements that hold once a function is unfolded, comparisons that follow by arithmetic, statements nothing proves, lemmas of the compile system stated again — K's verdict on the proof found, the search's own, and the judge's counts of what it tried, a line a theorem; its measure of four written theorems, which of them the search finds again; and the same 34 asked of a proof checker written in shard that the search runs (`v3/search/proof/`), whose proofs are the judge's term for term and none of which the toolchain's steps refuse (`v3/search/README.md`); native only |

### The other gates

**The format gate.** `shardfmt_test.sh` fails when a tracked `.shard` file under `v3/` that an
author writes is not its own canonical text. `v3/fmt.sh [FILE…]` lists such files (exit 1 when
there is one, or when the formatter refuses a file), `v3/fmt.sh --fix [FILE…]` rewrites them (exit
1 when a file is refused), `v3/fmt.sh --list` names the gated files; exit 2 when the formatter
did not build.
Not gated: `*.auto.shard` and `v3/kernel/k/accel_pins.shard`, which tools write.

**The tree-unchanged check** is the native tie's last step: after its workloads, `git status`
must show no tracked file under `v3/` modified and no new file under `v3/kernel`, `v3/ast`, `v3/meta`, `v3/pins`,
`v3/examples`, `v3/std`, `v3/tools` or `v3/models`. Tools and tests write only to untracked
places: `v3/bin/`, `v3/.cache/`, `.shard-cache/` and scratch directories.

**The Init replay.** `v3/t0_full.sh [LOG]` needs `v3/bin/t0` (`v3/build.sh`) and the export. It
ties the two engines on the first 100,000 lines, then replays the whole export on the binary and
requires three things: the verdict line of `v3/t0_expected.txt`, which reads
`T0: accepted 57977  rejected 0  exhausted 0  mismatched 0  unsupported 0`; every constant's axiom
closure equal to Lean's own (`v3/t0_axioms_cmp.sh`); and all 20 accelerator candidates pinned.
A full replay that passed writes its record beside the export ("The replay gate"): run once
on a development machine for an export, it is what the machine's loads go by statement on;
CI's `replay` job keeps its own for the jobs that run the suites (below).
`V3_T0_SKIP_FULL=1` stops after the tie. The replay holds about 30 GB resident;
`V3_T0_RSS_CAP_KB` (default 400 GB) kills it past the cap.

**CI** (`.gitlab-ci.yml`), one pipeline per push:

| job | stage | runs |
|---|---|---|
| `host` | host | `bin/ci_docs_only.sh --self-test`; `bin/ci_record.sh --self-test`; the Rust evaluator built; `cargo test` |
| `v3` | gate | where the suites and their comparison are not on record for the commit's files: the export; the replay's record put beside it, where one is kept that names its bytes; the Init index; the suite on the bootstrap, 24 entrypoints at a time (outputs kept) |
| `replay` | gate | where no replay of the commit's files is on record, or no record of a replay is kept: the export; the Init index; `v3/build.sh`; `v3/t0_full.sh`; the pass written into the record, and the replay's record kept |
| `native` | gate | where a pass of the job is not on record: the export; the replay's record, as in `v3`; the Init index; then `v3/native.sh`, each step below run where it is not on record, on the toolchain kept from an earlier pipeline of the same files where there is one: `v3/build.sh --all --bootstrap`, 28 roots and 28 compiles at a time, with `v3/build.sh --keep` beside it once the loader's binary stands; then, at the same time, `v3/build.sh --tie`, 4 roots at a time; `toolchain_check.sh`, 14 roots at a time; the native tie, 4 workloads at a time; the suite on the binaries, 10 entrypoints at a time (outputs kept); and, once the kept checks stand, the compile step's build programs (`claim_build.sh`, all its builds side by side; `stop_facts.sh`; `tie_shapes.sh`) |
| `suite_tie` | tie | where the suites and their comparison are not on record: `suite_tie.sh` over the two kept runs; the pass written into the record the two suites read |

The three gate jobs run side by side on one machine, each held to 32 of its 64 cores by the
runner; the work inside a job is processes of one thread each, so a job's time is its longest
single process — in `v3`, the suite's longest entrypoint under the bootstrap. In `native` the
job is the build and then its longest chain of single processes: one build program of the
compile step, the kept checks it waits for, its build and its run. The runner's limit is on
all a job's processes together — asked for more than the 32, every process is held back with
the rest, whatever its priority —, so the four steps that start when the build ends have 32
between them, and the compile step's scripts come on top at the ordinary priority, the four
under `nice` (`v3/native.sh`). The three jobs' processes are more than the machine's 32
physical cores, and each job is the slower for the others: `v3` took 1 h 07 with `native`
at one to 28 processes beside it and 1 h 35 beside two `native` jobs, one of them at its
limit throughout (pipelines 902, 903).

*Documents-only pushes.* When every file a push changed ends in `.md`, `v3`, `replay`, `native`
and `suite_tie` print `DOCUMENTATION-ONLY PUSH` and end green in seconds
(`bin/ci_docs_only.sh`). Such a green pipeline says nothing about the tree: cite the pipeline of
the push that carried the code.
The whole push is examined, so code pushed with its documents is gated, and any doubt (a new
branch, a manual run) runs the gates. `glab ci run -b main` forces a full run.

*Passes on record.* A pass of the gate reads some of the tree, and most pushes change
nothing a given pass reads. A pass that passes writes a stamp into a record the runner's cache
carries from job to job (`bin/ci_record.sh`), and a job whose commit has that stamp on record
for a pass does not run it: the log has the record's line — the pipeline and the job that ran
the pass — and `ON RECORD`. That green says the pass passed on these files, in the job named;
the question is about the commit's files and not about the push, so a push that follows one
whose pass failed or has not ended runs the pass itself, and a run that is not a push's —
`glab ci run -b main` — runs every pass. There are three stamps, each a sha256 over the files
of the commit as git names them — mode, content, path — and over the image's `rustc` and `cc`
versions: `toolchain` leaves out `.md` files and `v3/compile/`, `tree` leaves out `.md` files
alone, and `prover` is `toolchain`'s files with eleven of `v3/compile/` — the walk, its
prover and its outline, the two other walks, the two drivers of a build, the kits every
program shares. A file is in a stamp until the script names it as left out, and a record is
written only after a check of what the pass read against that list, where a list exists.
A build of the compile step replays the proofs kept beside a claim (`LAW.md` §6, 62), so
`claims` does not show that the walk still FINDS them: `finds` is the same build programs
asked to find, and it runs where a push changed the toolchain, the walk or its prover — and
in every run that is not a push's, which goes by no record. A push that changes a program
or a library replays alone (`OPEN.md` §3 has what that leaves).

| pass | stamp | written by | what it stands for | checked when written |
|---|---|---|---|---|
| `replay` | toolchain | `replay` | the Init replay | the sources of K's binary are in the stamp |
| `toolchain` | toolchain | `native` | every root built on the bootstrap, its C text the loader's binary's (`--all --bootstrap`, `--tie`) | the sources of every root of the inventory are in the stamp |
| `toolchain_check` | toolchain | `native` | `toolchain_check.sh` | the same |
| `native_tie` | toolchain | `native` | the byte-tie gate | its script names nothing of the compile step or the search, and no source outside those two imports from the compile step |
| `claims` | tree | `native` | the compile step's build programs | — |
| `finds` | prover | `native` | the same build programs asked to find their proofs again (`V3_CLAIM_WAY=find`), after `claims` has ended | each file of the stamp's list of `v3/compile/` is in the commit |
| `suites` | tree | `suite_tie` | the suite on both engines and their comparison | — |

The suites have one record, written by the comparison alone and read by both suite jobs: a
suite that stepped aside keeps no output, so the three run or step aside together. Each job
that writes has a record file and a cache key of its own (`v3/.cache/ci/NAME.record`; a job
may have four caches); two
jobs of one kind that end side by side lose the lines of the one that ends first, which costs
one run of those passes. The `native` job's record is saved whatever the job's result — a
step that passed beside one that failed is on record.

*The toolchain kept.* The `native` job that builds the toolchain and ties it keeps what a
later pipeline needs of it — the 33 binaries, their stamps, the shim, each emit's lists and
the kept checks, under 200 MB — in the cache of its record, with the `toolchain` stamp it was built
under. A later `native` job starts on it only where that stamp is its commit's and the pass
`toolchain` is on record for it; `v3/build.sh --all --bootstrap` then finds every binary at
its stamp and builds none (a binary that is not is built), `--keep` finds both kept checks
standing, and the emit tie is not run again. So no binary of a pipeline rests on another
binary of it, and a pipeline's binaries may be those an earlier pipeline built on the
bootstrap and tied, on the same files. One toolchain is kept, the last built.

*The replay's record kept.* Each gate job builds its own export, so the record a replay
writes beside its export ("The replay gate") is of no use to another job as it stands. The
`replay` job keeps it in the cache of its own record (`bin/ci_record.sh --replayed keep`:
`v3/.cache/ci/init.replayed`, with the job that kept it named on a last line), and `v3` and
`native` put it beside the export they built where it names that export's and that oracle's
byte counts and sha256 (`--replayed use`), and nowhere else; `init_index.sh` compares the
same four figures again. The job's log says which it was — `the replay's record: yes`, or
`no` with the reason —, and with `yes` every load of the job that checks takes Init's
theorems by statement: the two suites, and the compile step's build programs. The record is
of an export and not of a commit: the suites of a pipeline that changes K go by an earlier
job's replay, and that pipeline runs the replay itself, beside them, and is green only if
it passes. With no record kept — the first pipeline, a cache lost, a pipeline that is not a
push's — every load checks every proof; the `replay` job steps aside only where a record is
kept, so a lost one costs one replay. The check of the toolchain's own sources takes no
theorem so, whatever is kept (`toolchain_check.sh`, `--init-whole`). The two suites may
stand on different sides — one job found the record, the other started before it was kept
—, and they tie all the same: a load's records are the same bytes either way
(`init_stated_test.sh`), and no entrypoint's kept output holds the one line by which a
load's command says what it took, `INIT: …` — the suite's outputs with a record and with
none are the same under the comparison's own normalization (`DECISIONS.md`, Measured). An
entrypoint that came to print that line would differ there between two such jobs, and
nothing is normalized for it.

*Durations:* the loader's own closure (10,406 declarations) emits in about 140 s on the
bootstrap as a build reads it, and in 16 s by the loader's binary, on the dev box, and its C text — 35 units — compiles in 11 s side by side; the checked load of that closure, the toolchain's check, is 188 s on the binary at 3 GB; the export takes 77 s and its axiom oracle 15 s; the full
replay 540 s on the dev box and near four times that on the CI runner, at 28 GB; the index about 1,950 s on
the bootstrap on the CI runner, 14 times the binary's. The runner takes 2 to 3 times the dev
box's time for a step (`DECISIONS.md`, Measured, has a pipeline's minutes). CI's timeouts
are 30 min (`host`), 4 h (`v3`: the suite on the bootstrap takes 60 min with no other
pipeline on the runner, as long as its longest entry, the loader pins' harness, with the
replay's record or with none, and 85 beside two `native` jobs), 6 h (`native`: 1 h 12 where every
pass but `finds` ran, other jobs beside it on the runner for its first half hour (pipeline 1001) — the
build is 11 min, the check of the toolchain's sources 57 min from its end, the job's longest
chain, and beside that the compile step's build programs, which replay the proofs kept for
them and wait for the memory their runs hold, 37 min, the lexer's run 9 of them; where the
toolchain, the walk or its prover changed the same programs are then asked to find, 81 min as
the claim build of pipeline 993, which searched, so some two and a half hours, not yet
measured as one job), 3 h (`replay`: 38 to
51 min, 1 h beside two `native` jobs) and 20 min
(`suite_tie`). The runner takes four jobs at a time, so of two pipelines at once the later
one's jobs wait for a place: pipeline 905 was 3 h 11, its `native` job 1 h 14 of that in
the queue.
