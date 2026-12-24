# shard

shard is a language for programs and for proofs about them, and the toolchain that checks both.
Every declaration becomes a term of Lean 4's type theory and is checked by a small checker, K, that
implements Lean's kernel rules exactly. A function is at once a definition theorems can talk about
and a program that runs. The goal is programs whose behaviour is proven down to the code that runs.

## Where to read

An agent starts at [`CLAUDE.md`](CLAUDE.md): what to read before designing, and the habits this
system has rules against.

| document | what it is |
|---|---|
| [`docs/SHAPE.md`](docs/SHAPE.md) | the system as it stands: its parts, what is solid, what is weak. Start here. |
| [`docs/LAW.md`](docs/LAW.md) | the rules the system and the work are held to; the trust base; the owner's rulings |
| [`docs/OPEN.md`](docs/OPEN.md) | known defects, what is missing, and who needs it |
| [`docs/COMPILE.md`](docs/COMPILE.md) | the statement the compile system is to be built to; of it the tree holds a machine's model, a trial of low-level code, and a first pass with two programs through every layer |
| [`docs/META.md`](docs/META.md) | the interface by which a shard program uses the toolchain as a library — declarations, proofs, runs and searches in memory; built in the order of its §11, and what stands is in its status |
| [`docs/LIBRARIES.md`](docs/LIBRARIES.md) | proposed, not ratified, not built: how a compiled library hands a program that depends on it code and proof — one statement fixed at a function's entry, no format of bytes; and what a view must still come to say of a library's data and memory |
| [`docs/AUTHORING.md`](docs/AUTHORING.md) | how to write a program and prove something about it |
| [`docs/LANGUAGE.md`](docs/LANGUAGE.md) | reference: every form, every proof step, every record the loader prints |
| [`docs/KERNEL.md`](docs/KERNEL.md) | reference: the toolchain's files, the checker, the trust base in detail, build and gates |
| [`docs/LEAN.md`](docs/LEAN.md) | for a reader who knows Lean 4: what is the same, what is refused and what to write instead |
| [`docs/CANON.md`](docs/CANON.md) | the layout every source file is kept in |
| [`docs/CHECKS.md`](docs/CHECKS.md) | each rule in detail with the test that holds it; the soundness mistakes made so far and the tests that pin them |
| [`docs/DECISIONS.md`](docs/DECISIONS.md) | design choices with the alternative each was chosen over |
| [`docs/V2.md`](docs/V2.md) | the previous generation: what it was, what it reached, what to fetch from its tags |

The documents describe the present. History is the commit log and two tags: `v2-last` (the previous
generation's tree and every document written before the cleanup) and `v2-kernel-last` (its kernel).

## The tree

| where | what |
|---|---|
| `v3/kernel/` | the trust core, written in shard: the checker K (`k/`, behind a view) and the data it is written over; the shell tests of the whole toolchain in `test/` |
| `v3/ast/` | the public data of the language: the source tree with its reader and writer, the program trees with the registry of operators, the base definitions |
| `v3/meta/` | the rest of the toolchain, one module behind a view: elaborator, proof steps, loader, evaluator, compiler, search; its programs (`load`, `prove`, `find`, `initindex`) in `prog/`, its tests in `test/` |
| `v3/std/` | the library beyond Lean's `Init` |
| `v3/models/x86/` | a model of the x86-64 processor under Linux, begun, and a trial of low-level code: three functions over buffers, their listing compiled by hand, its contracts proven |
| `v3/compile/` | the compile system (top level and `x86/`), its libraries (`lib/`), one directory an example program (`examples/`) and its tests (`test/`). Its first pieces: an intermediate machine, a pass to x86-64 instructions with its theorem, two programs proven from their definitions to their files' exit status, a compiled caller linked against hand-written instructions and against compiled ones, and three functions deep with each function a module behind a view |
| `v3/examples/` | `calc` and small worked examples of each feature; `prover/`, a program that drives the toolchain through its view |
| `v3/tools/shardfmt/` | the source formatter |
| `v3/search/` | `find`'s README and its test (the code is in `v3/meta/`): search for the unknown values, the fillings of a function's holes and the function bodies that make a goal answer yes; what is found for a hole goes to the file's sidecar, beside the proofs `prove` finds |
| `v3/pins/` | small sources, each stating the outcome it expects |
| `rust_bootstrap/` | the Rust evaluator the toolchain runs on |
| `bin/` | `ci_docs_only.sh`, which lets a push of documents alone skip the gates; `ci_record.sh`, which lets a pass of the gate step aside where it has passed on the same files, and keeps the built toolchain between pipelines |
| `tools/zed-shard/` | an editor grammar |

## Build, run, gate

Needs: Rust (`cargo`), a C compiler (`cc`, GCC), `git`, `curl`, `python3`, Linux, network access for
the first export, and about 30 GB of memory for the full replay only.

```sh
cargo build --release --manifest-path rust_bootstrap/Cargo.toml   # the Rust evaluator; again when
                                   # a merge changes rust_bootstrap/: an old one fails the build
v3/export.sh                       # Lean's Init, exported once into .shard-cache/ (installs Lean)
v3/build.sh v3/meta/prog/initindex.shard v3/bin/initindex            # the index builder, compiled
v3/kernel/test/init_index.sh       # the Init index, into v3/.cache/
V3_TEST_OUT=v3/bin/suite/bootstrap bash v3/test.sh   # the suite on the Rust evaluator
v3/build.sh --all                  # the 33 native binaries and the shim, into v3/bin/
V3_ENGINE=native V3_NATIVE=1 V3_TEST_OUT=v3/bin/suite/native bash v3/test.sh    # and on them
v3/kernel/test/suite_tie.sh v3/bin/suite/bootstrap v3/bin/suite/native   # the two runs compared
V3_T0_SKIP_FULL=1 v3/t0_full.sh    # K against Init: the tie; without the variable, all of it —
                                   # ten minutes and 30 GB, once for an export: it writes the record
                                   # a load then takes Init's proofs as checked on
# load and check one file; then run a program. A program that holds a string literal is
# linked with the library's text module, named before its file: `--run M.main v3/std/text FILE`
read EXPORT INDEX < <(v3/kernel/test/init_index.sh)
v3/bin/load --root v3 --init $EXPORT --init-index $INDEX v3/examples/calc/calc_spec.shard
v3/bin/load --root v3 --init $EXPORT --init-index $INDEX \
  --run examples.calc.calc_main.main v3/examples/calc/calc_main.shard -- "1+2" "10 - 3"
```

After editing a `.shard` file under `v3/`: `v3/fmt.sh --fix FILE`, then the tests that cover it;
before a push, both suite runs. Neither suite checks a toolchain source's own types and proofs
(every run of one reads it `--unchecked`): that is `v3/kernel/test/toolchain_check.sh`, all 33 roots
in forty minutes, or for one root `v3/bin/load --root v3 --init $EXPORT --init-index $INDEX
--init-whole --dump ROOT.shard`, exit 0 — seconds for a test's root. A push of `.md` files alone is
not gated by CI.
