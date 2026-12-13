# Rules and the tests that hold them

Two tables for anyone changing the toolchain. The first lists what the system must do, in more
detail than `LAW.md` §3, and the test or pin that holds each rule; "no test found" is a gap, and the
gaps are collected in `OPEN.md` §4. The second lists the soundness mistakes made so far, in this
generation and the last, and the test that would catch each kind again. A soundness bug is fixed
and pinned (`LAW.md` §5): a new one adds a row here.

Tests are under `v3/kernel/test/` and pins under `v3/pins/loader/` unless a path is given.

## Rules


### The checker K

| rule | held by |
|---|---|
| K implements the rules of the pinned Lean 4 kernel exactly; a departure is a decision that names what it gives up. | `v3/t0_full.sh` against `v3/t0_expected.txt`; `t0_fixture_test.sh` |
| K's verdict and axiom closure for a declaration are Lean's. | `v3/t0_axioms_cmp.sh`; `t0_fixture_test.sh` |
| K refuses hostile input, each case for a stated reason. | `hostile_test.shard` |
| The standard profile has three axioms: `propext`, `Quot.sound`, `Classical.choice`. | pins `policy_axiom`, `policy_cross`, `policy_trusts`, `init_name_taken_l`; `std_test.sh` |
| K answers Accepted, Rejected with one of four reasons, or Exhausted; Exhausted is neither; every negative names its subject. | `v3/kernel/verdict.shard`; `hostile_test.shard` case 12; `t0_gate_test.sh` |
| A "not established" answer is never read as a disproof and never widened to a region of candidates. | no test found |
| K holds no unification, elaboration, type classes, tactics, arithmetic procedure, measure recogniser, file access or global state. | no test of the absence; clients reach K through its view only (pins `private_module`, `k_client_reach`; `k_clients_test.sh`) |
| A checked environment comes only from admission and cannot be built or forged by a client. | `v3/kernel/k/mod.req.shard`; pins `k_client_reach`, `k_client_admit`, `k_client_transfer` |
| What a client hands K is a claim: K re-derives every node's data before reading it. | `hostile_test.shard` cases 16, 19, 19b, 20, 21 |
| A shortcut for a primitive or a literal is enabled only for an admitted declaration that matches the reference structurally, never by name. | `v3/kernel/k/test/accel_test.shard`; `hostile_test.shard` cases 7, 7b, 7e, 8, 8b |
| Building declarations as data through K's interface is a normal route. | `k_client_test.shard` |
| Acceptance by K implies the judgment holds. | not proven; the evidence is the comparison with Lean |

### Programs (E)

| rule | held by |
|---|---|
| A running program holds no function value: a function-typed expression is a call head or a template argument, nothing else. | pins `template_escape`, `template_transform`, `ev_fn_value`; `template_test.sh` |
| Specialization is finite; exceeding the budget is a refusal. | pins `template_growth`, `template_budget` |
| The toolchain is itself first-order, closure-free programs over the logic as data. | `parity_test.sh`; `v3/build.sh` compiles every root |
| The toolchain's functions are total by verified measure. | no test found, and no load checks it for most: a function that is a program only — because a function it calls is one, or for its own recursion — has its measure read by nothing, and there a measure that grows, a recursion with no measure and a `struct` call on no subterm each load without a record of it. The 9,782 definitions of the loader's closure are held to theirs: such a function recurses on a part of its argument, or states an obligation for each call — proven beside it in the toolchain's sources, where none is pending —, or is not a definition (`realize_descent`, `realize_recursion`); `toolchain_check.sh` loads every root so |
| A `fn` either lowers or is refused. | no test found; `v3/pins/emit/refused_*` show four programs the interpreter runs and the back end refuses |
| What runs is written: a `fn` read as a program alone is the program its elaborated body erases to. | `readings_test.sh` over `v3/pins/readings`: fifty-nine programs read both ways to one text — operators, what is written and erased, a function as an argument with each lambda it lifts, numeral rows, a `let` of several bindings, a supplied `realize` — and the thirteen instances those programs take, each read from its template's source and from the elaborated body; three controls reported (a runtime argument left unwritten, a package's field at its constant, a local only a proof names), and the reading without elaboration run. No load refuses a difference (`OPEN.md` §4) |
| A function the checker cannot define is a program with its reason; one that does not read or whose types do not check is refused (rule 25). | pins, each one case: a program with its reason — `define_refused` (no measure), `define_descent` (a structural clause that is not one), `define_nested`, `define_measure_int`, `mutual_no_measure`, `route_callee`; refused — `callee_refused` (the callers of a refused function, to the second), the type-error pins (`ev_fn_value`, `literal_type`, `if_type`). `messages_test.sh` reads the sentence on two of them |
| No type is special in the language by its name; an engine's own form of a type gives what the declaration gives (rule 26). | the toolchain's `Symbol` is an ordinary declaration (`kernel/sym.shard`) and the readers refuse the old literal (pin `quote_refused`, `sexpr_test.shard`); no engine stores a type in a form of its own, so there is no second form to compare. `Nat` and `Int` are Init's, run as the integers both engines hold: `prims_test.shard` |
| A written proof has a reader: in a load that checks, the reading without elaboration passes a proof over only in a function the typed route read. (A build's load, `--unchecked`, passes every proof over, and its reader is the load without the flag: the row on the reading of a build, below.) | `readings_test.sh` over `v3/pins/readings/unchecked.shard`; pins `dif_scope`, `absurd_e_first` |
| One name for one mathematical object, in a body, a definition and a theorem. | pins `one_meaning`, `one_spelling`, `rename_refused`, `rename_refused_e`, `rename_refused_kernel` |
| A `fn`'s meaning in L is its body's elaboration; its defining equations are theorems K checks. | pins `define_basic`, `define_depth`, `realize_equations`; `define_test.sh` |
| A wrong executable body is refused whatever its provenance. | pin `realize_wrong`; `path_test.sh` |
| Progress is a separate obligation: a looping body gets no definition, and a group needs a joint well-founded argument. | pins `realize_loop`, `realize_measure_loop`, `define_refused`, `mutual_measure`, `mutual_no_measure`; a descent in several parts: `measure_parts`, `measure_parts_group`, `measure_parts_uneven` |
| A type is declared with the types below it that it names — one named above its form, and types that name each other as one block of K's — each with its record, its `casesOn` and its constructors' injectivity. | pins `type_forward`, `type_group`, `type_group_records`, `type_chain`, `type_group_params`; where it ends, a program with the reason: `type_e_only` (a `use` between), `type_group_arity` (parameters that differ), `derive_group_eq` (no derivation over a block but its size); `messages_test.sh` (each type's record, the reasons' text); K: `nested_test` (a block of two, one under `List`); `toolchain_check.sh` — the toolchain's types all load as types of the logic, and every root's program is the bootstrap reader's text |
| A function waiting for one declared below it is read again once that one has a declaration, and the records are those of reading it again after every later function. | no test: the two loaders compared once, record for record, over the toolchain's 29 roots and 557 other files (`DECISIONS.md`, Measured; `OPEN.md` §4) |
| A group is found whatever is read between its members: what the search for it keeps of a reading ends with what the reading rested on. | pins `mutual_forward_after`, `mutual_callee_settles`, `mutual_type_between`, `mutual_use_between`, each failing on a loader without the rule it names; not held at an import, at a fetch from Init or in a directory's implementation, where every reading kept is dropped (`OPEN.md` §4) |
| Every `fn` with a meaning in L is total by its admission; an unbounded process takes fuel. | pins `define_measure`, `discharge_measure`, `by_wf`; `ev_test.shard` |
| Proofs and static structure are erased or specialised; runtime data is kept. | pins `realize_param_use`, `realize_prop`, `handle_door`, `template_package` |
| A subtype over any proposition is a runtime value of its base type. | pin `refined_row`; `std_test.sh` |
| A decision keeps its tag and drops its proof; a proof used inside one branch costs nothing at run time. | pins `dif_ok`, `dif_scope`, `project_bool`, `decidable_cells` |
| Erasure never produces a runtime value that exists only by noncomputable choice. | refusal `noncomputable` in `v3/meta/erasure.shard`; no pin found |
| A definition is not executable until a realization is attached under its existing identity. | pins `realize_supplied`, `realize_view`, `realize_order`, `realize_dup`, `realize_theorem`, `realize_imported` |
| An imported name is never identified with a native declaration by spelling. | pins `same_spelled`, `init_name_taken_l`, `registry_native`, `realize_name_taken` |
| The shared mathematical types are the pinned `Init`'s, imported once and given representations. | pins `row_types`, `refined_row`, `str_bad_utf8`; `std_test.sh` |
| A conditional or approximate realization is selected only with its conditions discharged, and the selection is recorded. | no test found; no mechanism found |
| A quotient's lift runs the underlying function and erases its respect proof. | no test found |
| `ev` defines "run"; routes are compared on results and observations. | `ev_test.shard`, `route2_test.sh`, `lower_test.sh`, `native_tie_test.sh`, `suite_tie.sh` |
| A native result is not a proof; a result's evidence is a computation K checks. | no test found; not built |
| A `bin`'s closure uses each World token at most once on every path, through aggregates, helpers and branches. | pins `thread_branches`, `thread_pair_twice`, `thread_helper_twice`, `thread_forged`, `thread_proof_ref`, `bin_unthreaded` |
| Pure evaluation refuses a reachable extern. | `ev_test.shard` |
| The effect semantics is a trace; assumed effect laws are tested on a concrete model. | `bin_test.sh` (the drivers' trace and output against the model world); a compiled binary is tied on output and exit status only |
| A replacement carries the relation it preserves and its evidence; an interpreter is never inserted because lowering failed. | no test found |
| Division by zero is a defined value; `Nat` subtraction saturates. | `prims_test.shard`; `std_test.sh` (`std/migration.shard`); `v3/pins/emit/init_prim` |

### Elaboration and the surface

| rule | held by |
|---|---|
| The elaborator is untrusted: K checks what it produces. | no test found; the elaborator reaches the environment only through K's view, as any client does (pins `k_client_reach`, `k_client_admit`; `k_clients_test.sh`) |
| Inference fills in what the inputs determine and never chooses among alternatives; an undetermined argument is a refusal. | pins `elab_unsolved`, `elab_instance`, `elab_no_decision`, `match_motive` |
| An unknown identifier is never turned into a parameter. | `v3/pins/reader/refuse_unknown_constant` |
| A requirement is identified by its statement, the declarations it refers to, the policy and the environment; a changed proof strategy leaves it alone. | pins `auto_stale`, `auto_stale_deps`, `auto_stale_policy`, `auto_stale_env`, `auto_strategy_free` |
| A numeral takes the type its position expects, `Nat` otherwise; the one unwritten coercion between data types is `Nat → Int`; it never changes an operation already resolved. (A proposition and a `Bool` are also bridged: `LANGUAGE.md`, "Terms".) | pins `elab_numeral`, `op_expected`, `elab_mismatch` |
| A `Fin` literal that reaches its bound is refused. | no test found; no mechanism found |
| Lean's names and theorem-naming grammar are the default. | pin `one_spelling`; `std_test.sh` |
| A Lean form that hides failure or choice is refused with a pointer to its replacement. | pins `lean_form`, `lean_symbol`, `inhabited_default`, `infix_form`, `lean_by_term` |
| No user-defined notation, macro or syntax extension. | pin `lean_notation` |
| Deriving is generation under a declared policy; an unsupported derivation is refused and the type stays. | pins `derive_eq`, `derive_policy`, `derive_field`, `derive_refusals`, `derive_size`, `derive_size_group`; `derive_test.sh` |
| The surface has one canonical form; the gate refuses and does not rewrite; identity is never over source text. | `v3/tools/shardfmt/test/shardfmt_test.sh`; `reader_test.shard` |
| `arith` closes a comparison through `Int.natAbs` where the rows settle the sign under it, and refuses where they do not; a certificate made before an absolute value brought rows weights the rows it weighted. | pins `arith_abs`, `arith_abs_sign`; `engine_test.sh` (the measures of `examples/auto/descent.shard`, each one `arith`) |
| A module made in memory is read as a file's forms are; each `auto` among its forms is asked of its caller, in order, and answered by a proof state — the theorem K accepted, recorded as a load records it —, left pending, or, where the goal is not filled, a reading error that ends the module; an `add` answers with the records its own forms made; a closed module is imported under its name, by a second module and by a file loaded afterwards; a call the module's state does not allow is refused with its reason; the session a failed reading answered, and the session a question handed out, hold nothing of that reading — the next thing read into either is read as it would be alone. | `v3/examples/prover/module_test.shard` (34 cases; its checked load and its link are `toolchain_check.sh`'s) |
| A file a program opens is a reading it holds: it stops at each import, a need that names the file and its module, which the program passes as a build does or by reading that file itself; at each `auto`, which it answers with a proof state or a script — a script that closes the goal recorded `PROVED` with its key, one that does not refused with nothing recorded —; and its module joins the session at its last form. | `module_test.shard` (the eight cases of `opened.shard`); `v3/tools/prove.shard`, whose every run is such a program's: `engine_test.sh`, `tactic_lib_test.sh` |
| A project's build program, through the view alone, proves a claim and makes its program's file: the claim alone loads with its theorems pending; built as a module in memory in one session, each `auto` — the facts the build states of the meaning's functions, the tie of each function's code, then the theorem that the program's file ends as its meaning says — is answered by a walk over the function's equations, over the code, or over the premises of the file's theorem, and K's record of each is an ACCEPT on Lean's three axioms and on no parameter; the meaning's own file holds no theorem of what the build makes; the executable is written only after K accepted, on no axiom, that the theorem's file is the bytes written; and the file does what the theorem says in the cases the model runs and the processor runs. Held of twenty-two programs, each with its own build program over one library: one that writes, one that writes in a loop, one whose code stores, one that tests a byte of each argument — the test walked both ways —, one that counts — tied by induction on its count —, one that makes a list in a buffer and shows by a test of a length that the buffer has room, one that builds a chain of cells at a mark in a region and follows it — its file's theorem saying which arguments it refuses, with a status of its own, for want of room —, one that allots from a pool of blocks with a free list beside a region, frees each cell and uses the blocks again, one whose function calls itself and goes on — a level of calls an argument, its file's theorem within the depth its entry lets through and the stack it assumes of a start stated for that depth —, one whose data is a tree read from its input — a text read into blocks in a region by a function that calls itself twice, room asked of the text and shown by one test of its length, the tree shown within the depth that length bounds —, and twelve whose intermediate code and claim a producer wrote from a brief (`v3/compile/PRODUCER.md`), ten of them with the start of their files, nine from a meaning nothing was proven of, the last eight two programs that test a byte — one by the comparison for the same —, one that counts, one that makes a list in a buffer whose room it shows, two that build a chain of cells in a region, one of those held out, one whose function calls itself and goes on, held out, and one that reads a text into a tree and writes it back, held out. And of one claim with NO FILE'S THEOREM, a producer's too: five functions that make a list in a buffer their caller gives or write one whole (`v3/compile/lib/fill.shard`) — its facts and ties accepted so, and nothing written. | `v3/compile/test/claim_build.sh` (`greet`, `say`, `up`, `twice`, `echo`, `shout`, `wrap`, `skip`, `tally`, `digits`, `bars`, `flags`, `under`, `nums`, `rev`, `back`, `sift`, `thrice`, `nest`, `mirror`, `tree`, `mend`, and `fills`, the functions with no file; native only: each program is built by `v3/build.sh SRC OUT --native` and run; an entrypoint of `v3/test.sh` under `V3_NATIVE=1`; K's records are read from the program's own printing: the level its project chose — `LAW.md` §6 ruling 35); the libraries on both engines: `compile_file_test.sh` |
| What a build makes of a meaning, on functions of a World in shapes no example program has: a fact is stated and K accepts it, on no axiom, of a function that writes after the call of itself, of one with an argument that is another at each call, of one whose World stands first, of five writes one inside another, of a function over two that call themselves, of a match that is no recursion, and the word of one that gives a word and a World; no fact is stated, and a line says why, of a function that matches on two arguments and of one whose word differs by case; a fact that is not so — of a function that gives another World in a stopped process — is stated and left pending with its cause, as is its caller's; a lemma proven by hand that the kit names, and a fact an author states with the hint `(stops)`, serve as a made one does; and the build goes on: the module closes and the exit code is 0. | `v3/compile/test/stop_facts.sh` (native only; one checked build; an entrypoint of `v3/test.sh` under `V3_NATIVE=1`) |
| What a walk ties, on code and meanings in shapes no example program has: a build of meanings that call themselves under a measure ENDS; a fact is stated and K accepts it of a function that counts on a word, of one that counts a number down, of one that counts up to a bound — each by induction on the argument its measure counts on — and of one that tests a number, and none is stated, with the reason, of one whose measure counts on two arguments; a tie is filled and K accepts it of five writes in a row, of a loop counting a word down against a meaning written with words and against one written with a number the word stands for, of a loop up to a bound whose step is shown not to wrap, of a loop counting down whose code asks whether the count is the same as zero, of a test of a number whose code asks whether it is not the same as another, of a sum with its bound a hypothesis, and of a test of the code the meaning does not make, each test nothing settled walked both ways; of code that MAKES A LIST IN A BUFFER its caller gives (`v3/compile/lib/fill.shard`) — a string copied, copied with each character changed, copied without its dashes, and a caller that writes the bytes in one write —; of code that WALKS A TREE of a type of the meaning's own (`v3/compile/lib/sx.shard`, `tree.shard`) — a function that calls itself for a sub-list, a call that may nest, and by a tail call for the items after, tied within the depth of the tree's brackets by induction on the tree, the split's cases read from the type, and the fact of its meaning in a stopped process made by the same induction —; and the sum with NO bound, the copy with NO ROOM promised and the copy said to leave other bytes than it stores are left open, nothing accepted of them, the build's exit code saying so. | `v3/compile/test/tie_shapes.sh` (native only; one checked build; an entrypoint of `v3/test.sh` under `V3_NATIVE=1`) |
| How a value stands in memory, and how memory is allotted, is a library's and reaches a build by its kit alone (`LAW.md` §6 ruling 37): the compile system's own files — the form of low-level code, the intermediate language, the statement of a tie and its rules, the pass with its proof, the file's theorem and the start, the steps of a build — import nothing but each other, the machine's model and the toolchain, and the steps of a build name no constant of `v3/compile` but a tie's rules, the numbers' lemmas and the file's theorem, and no representation by its bare name. | `compile_file_test.sh` (its last checks, by reading the files; a file joins the list there by an edit of the test). Not held: that a second library which allots memory another way needs no change to those files — there is one library, for buffers |
| A root read after a root that failed is read as it would be alone: the failed root's error is not taken for the failure of a declaration that records nothing, and a function the failed root left waiting is not read as the next root's. | `loader_test.shard` over `v3/pins/loader/after_failed` (after a root that failed before its forms, and after one that failed with a function waiting) |
| A checked term written as source reads back, in the same state and at its type, as that term, or is not written. | `loader_pins_test.shard` (every goal of the pins' proofs: the mode `goals`; a run that meets fewer than 4,500 goals fails, so a proof read without the mode is seen); `prover_test.shard` (the spellings, hypotheses by name, the refusals `hidden_local` and `unsolved_unknown`) |
| A goal or a term shown to a person is always answered: the short tree, a mark where there is no source, each mark once beside it with its kind; a solved unknown is shown as what it was solved to. Not read back. | `prover_test.shard` (a goal's hypotheses and target, hidden hypotheses, a premise with an open unknown and after it is solved, a statement's three unknowns, a term that has its source) |
| What a search finds is written as a source tree that reads back, in the scope of the module it is to stand in, as the program that was replayed, or is not written and says why. | `v3/search/test/find_test.sh` (every `HOLE` and `FN` record of its 28 answers; `tasks/clash.shard` for the refusal) |
| A tree written to text to be kept reads back as that tree, or is not written. | `source_text_test.sh` (every form of every tracked source); `sexpr_test.shard` (each kind of tree with no text); the sidecar's refusal has no fixture: no tool of the tree makes such an entry |
| A diagnostic names its subject and best origin and never invents a span. | `entry_test.shard`; origins per occurrence are not built |
| K refuses a declaration that holds a metavariable. | `hostile_test.shard`; pin `by_witness_open` |
| A failed or exhausted attempt on a goal leaves no hidden assignment. | no test found; no attempt/commit interface |

### The proof language

| rule | held by |
|---|---|
| A value an `apply` leaves to unification is good in every goal the step opens: what one premise's block settles holds none of that block's locals. | pin `by_witness_scope` |
| A premise an `apply` leaves open is a goal where its type is a proposition, also where that type applies a predicate the step was not given. | pin `by_premise_unknown` |
| A tactic block is a certificate: replay elaborates it without search and K checks the term. | `tactic_test.sh`; pins `auto_missing`, `auto_stale` |
| `exact TERM` reaches every proof term. | pin `by_exact_external` |
| A step carries its choices or names a versioned, bounded reconstruction. | pins `arith_only`, `arith_certificate`, `simp_budget`, `auto_recon_old` |
| A rewrite addresses an occurrence together with the subterm expected there. | pins `by_rw_occ`, `by_rw_occ_guard`, `by_rw_occ_spine` |
| Schema and reconstruction versions are apart from the rules; a version change is reported, not overwritten. | pins `auto_schema_old`, `auto_schema_2`, `auto_schema_future`, `auto_recon_old` |
| Proof steps are functions over data, and an engine is a program composing them. | `tactic_lib_test.sh`; pin `auto_tactic` (a library exchanges text once) |
| One engine's solution is checked the same way as any other's. | `tactic_lib_test.sh` |
| A failed proof refutes neither the statement nor the program. | no test found |
| `sorry` is reported and never accepted. | pins `sorry`, `by_sorry`, `bin_unmet`; `v3/pins/reader/pending_sorry` |
| No tool writes into an authored source; a missing or stale delegated proof is pending, never searched for at build. | `engine_test.sh`, `tactic_lib_test.sh`; pins `auto_missing`, `auto_stale` |

### Identity, views and acceptance

| rule | held by |
|---|---|
| Assumption policy is checked at every acceptance; two proofs of one statement keep their own assumption sets. | pins `policy_axiom`, `policy_cross`, `bin_untrusted`; `tactic_lib_test.sh` |
| The checking engine, its version and the route are part of an acceptance. | no test found; no such record found |
| A view is well-formed on its own. | pins `view_req_scope`, `view_form`, `view_sig_outside` |
| An implementation gives each signature a body and each requirement a proof. | pins `view_missing_fn`, `view_missing_type`, `view_missing_fulfills`, `view_signature`, `view_pending` |
| A consumer checks against the view alone, and K cannot unfold a view's constant. | pins `view_eq_hidden`, `view_rfl`, `private_module` |
| A program outside the toolchain reaches its facilities through their view alone; the view's implementation gives each call its function, and K accepts the program where each call is that function. | `toolchain_check.sh` on `v3/examples/prover/prover_test.shard`, `module_test.shard`, `v3/tools/prove.shard` — its loop, defined by a measure, among the linked — and `v3/tools/load.shard`, the loader's own command: checked against the view, loaded with `v3/meta` as a root (every entry of the view discharged), and linked, no parameter of the view left under a declaration of theirs; pin `private_module` for an import past the view; `prover_test` run under both engines |
| A file read twice in one load — by the check of an implementation that imports it and by the main line, in either order — is one module there, and the programs under its names are the main line's reading. | pins `view_read_twice`, `view_read_twice_main_first`, `view_read_twice_late`; the refusal `module_differs` on loads made by hand (`loader_test`): no pin can make a file read differently twice |
| Identity is the qualified name under the package root plus content; location is separate. | no relocation test found |
| Types never collapse by shape or spelling. | pins `same_spelled`, `collision`, `qualified_collision`, `entry_shape` |
| A changed body is a new identity for everything that cites it; a proof made against the old one is not carried over. | pin `auto_stale_deps` |
| Invalidation follows dependency classes, never a shared directory. | pins `auto_stale*` for stored proofs; nothing else caches |

### Execution and trust

| rule | held by |
|---|---|
| The Rust evaluator executes programs and defines no rule of its own: what its reader reads of a closure is what the V3 loader reads of the same files. | `parity_test.sh` (every toolchain root); `plain_test.sh` (ordinary closures: calc's, two with records, one with a directory module, the formatter's sources with their two, three closures of functions that take a function, the two readings' fixture — not every ordinary root, `OPEN.md` §4) |
| A program's command-line arguments are bytes on every engine: an argument that is not UTF-8 reaches the program as it was given. | `plain_test.sh` (calc's `main` on a line `9`, the byte 255, `1`: the loader's run and the Rust reader's print the same) |
| A compiled engine is confirmed against the interpreter byte for byte. | `native_tie_test.sh`, `suite_tie.sh`, `route2_test.sh`, `t0_gate_test.sh` |
| A root the loader's binary emits is the root the bootstrap emits: no binary rests on another unchecked. | `v3/build.sh --tie`, on every pipeline (CI's `native` job): each of the 32 roots emitted on the bootstrap and again by `v3/bin/load`, every file of the C text byte for byte; a control, one altered byte reported. `native_tie_test.sh` (2c): one closure emitted under both engines |
| The program a build compiles is the program the bootstrap's reader reads. | `parity_test.sh`: for each of the 32 roots the loader's `--unchecked --dump` against `eval dump`, byte for byte, under both engines |
| The reading of a build (`load --unchecked`) checks nothing and says so: each `fn` a program with `why=unchecked`, no definition, a type error compiled; what is proof passed over — a `theorem`, a `fulfills`, a proof written in a `fn` (its program the checked load's), a realize's equations —, and a function that takes a function read from its source: a template with no equation, each instance the program the checked load gives. | `readings_test.sh` (5) over `v3/pins/readings/build.shard`, `build_proof.shard` — five instances: a name, a partial application, a lambda, an operation of Init, a template that passes its function on; and an arrow that is a proof's — and `build_theorem.shard`. The check of the toolchain's sources is the load without the flag: `toolchain_check.sh` loads every toolchain root so, on the loader's binary, and the seven smallest roots on the bootstrap too |
| A build of a root outside the inventory is a checked one: `v3/build.sh` has no flag for the reading of the toolchain's roots, and no word of its command reaches the loader as a flag. | `build_test.sh` (7–8): a source with a type error fails the build at the emit and the stamp of the binary that stands is kept; the loader's `--unchecked` on the build's command is refused before anything is built |
| The toolchain's sources are written in the language every file uses. | every toolchain root loads as an ordinary closure (`v3/build.sh`, `parity_test.sh`); pin `rename_refused_kernel`; no rule reads a file by its module path |
| Every entry from outside is checked or preconditioned; a value built as data is not thereby well-typed. | `entry_test.shard`, `handle_test.shard`, `wire_test.sh`; pins `entry`, `entry_shape`, `handle_door` |
| A run with effects ends: the host calls it may make are counted, and a run that has none left ends exhausted with the call not made. | `toolchain_check.sh` (the loop's descent, checked by K); `handle_test.shard` (a run allowed no host call) |
| Bulk buffers cross a boundary through explicit views. | no test found; no packed buffer exists |
| Limits cover decoding, sizes, depth and primitives; exhaustion changes no state and is never cached. | `hostile_test.shard`; `prims_test.shard`; `index_test.sh` |

## Soundness lessons

| what happened | caught again by |
|---|---|
| A user function named like a built-in ran as written while the arithmetic procedure read the built-in: `0 = 1`. | pins `same_spelled`, `registry_native`, `derive_name_taken`; `hostile_test.shard` case 7 |
| A user `extern` under a primitive's name took the primitive's value: `0 = 1`. | pin `realize_primitive`; `prog_test.shard`; no pin for a user `fn` or `extern` under an operator's spelling |
| A non-terminating definition's equation became a theorem. | pins `define_refused`, `realize_loop`, `realize_measure_loop`, `mutual_no_measure`, `discharge_self_cycle` |
| A descent recogniser inside the gate would have been trusted code. | measures are written and verified; pin `mutual_no_measure` |
| Hand-written axioms shipped false. | three axioms only (`policy_axiom`); the fifteen old axioms are theorems (`std_test.sh`) |
| An induction rule with a missing case ("zero-case induction", named only). | recursors are K's, compared with the export (`v3/t0_full.sh`); one declaration per name (`hostile_test.shard` case 9) |
| A reducer bound a multi-binding `let` in the wrong order. | `let` is sequential in both readers: `parity_test.sh`; `v3/pins/emit/nested_shadow` |
| The gate did not read one failure line shape, so must-fail tests gated nothing. | each pin's header is compared; `loader_pins_list_test.sh` compares the list of cases with the directory |
| A stamp written at the end of a build marked old code as fresh. | `build_test.sh`: a source edited while its build runs fails the build and no stamp is written; a stale stamp is refused by `v3/bin/eval` |
| A fast engine's verdict taken with no other engine's beside it; agreement on a shared failure. | `native_tie_test.sh`, `suite_tie.sh`, `t0_gate_test.sh` |
| The evaluator's integers wrapped silently at 64 bits. | `prims_test.shard`; `v3/pins/emit/prims`, `refused_numeral_pattern` |
| A shortcut authorised by a hash: a forged `Nat.add` gave `Nat.add 2 3 = 5`. | `hostile_test.shard` case 7b; `k/test/accel_test.shard` |
| A theorem under a primitive's name was authorised (no false theorem). | `hostile_test.shard` case 7e |
| K trusted node data its caller wrote: two literals under one id gave `0 = 1`. | `hostile_test.shard` case 16 |
| Two environments joined through K's interface: `(p : Prop) → p` accepted with no axiom. | `hostile_test.shard` case 18; pins `k_client_transfer`, `k_client_admit`; `state_test.sh` |
| Unnumbered nodes compared without names; a caller's memo table answered a query; one id on two nodes. | `hostile_test.shard` cases 19b, 20, 21 |
| A native axiom named `Classical.choice` passed the policy as Lean's. | pin `init_name_taken_l`; beside it `def_takes_fn` |
| A registry row answered for any constant of its name; a decision had two runtime forms. | pins `registry_native`, `decidable_cells`, `derive_name_taken`, `derive_visible`; a row speaks for a native declaration only where it is the base's, whose module no file can be: pins `reserved_module`, `bit_ops` |
| `(- 1 2)` at `Int` was read as 0, and K proved the statement so read. | pin `op_expected` |
| A module's meaning depended on load order. | pins `init_step_lemma`, `impl_init_demand`, `init_late_file_import`; `loader_pins_test.shard` loads every case a second time in the reverse order and compares the records |
| An entry decoded by constructor shape let a value of no type in. | pin `entry_shape`; `entry_test.shard` |
| `decide` erased as the identity; a descent obligation nearly stated without its branch fact. | pins `project_bool`, `discharge_measure`, `if_rec_call` |
| A primitive let a negative through a `Nat` operation; a host call died instead of sticking. | `prims_test.shard` |
| The two readers agreed on a text that hid two same-named functions. | `parity_test.sh` checks one declaration per short name |
| An admit flag was trusted. | pin `k_client_admit` |
| A rewrite's motive was typed and not checked; K refused the certificate. | pins `reduce_dependent`, `rw_dependent` |
| Unique use of the World does not follow from a monotone clock. | pins `thread_sequential`, `thread_pair_twice`, `thread_helper_twice`, `bin_unthreaded` |
| A native binary took the else-branch of every `if` whose condition was not a `Bool` (a program's own two-constructor type, `Option`, `List`): the generated C tested for the `true` tag alone, and every test branched on `Bool`. Wrong output, not a false theorem. | `v3/pins/emit/if_second` (run by `native_tie_test.sh`) |
