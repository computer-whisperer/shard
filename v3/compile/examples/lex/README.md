# `lex`

- KIND OF TASK: a program on values of the meaning's own types, with nothing made or proven
  for a type; it opens a file and reads it.
- WHAT IT DOES: `lex FILE` reads the file named by the argument after its name and runs the
  lexer of the formatter on it (`../../../tools/shardfmt/print/cst.shard`, its source
  unchanged: a list of bytes to a list of tokens, or nothing where a string is left open or
  a brace has no name before it). It writes nothing: its status says how it went — 0 a
  reading, 4 no reading, 2 no argument or a path of 4096 bytes or more, 1 a path that cannot
  be opened, 75 a file of 16384 bytes or more, 74 a read that fails. The room is 786432
  words the file's start leaves under the stack pointer the kernel left
  (`../../x86/startup.shard`): the file is read into its first 16384 bytes, the allotting
  library's memory is the rest, and the file's theorem assumes that many words more of the
  kernel's stack.
- WHY 16384 BYTES: the lexer's code allots as its source says — a cell a byte of an open
  token, a state and a move a byte, a token's bytes turned at its end — and gives nothing
  back: at most 224 bytes a byte read and 80 (`lex_cut.shard` `loop_room_le`, by hand). The
  one comparison of the entry is of the bytes read with what the room affords
  (`docs/LAW.md` §6 ruling 24).
- WHAT A CLIENT WROTE: the lexer's meaning (`lex_src.shard`, the formatter's text line for
  line) and the program's (`lex_main.shard`: functions over `sys_open` and `read_all`, each
  step after a call a function of what the call returned); how each type's values stand in
  memory, a function to descriptions each (`lex_sh.shard`); what the ties state beside the
  source — the loop as one function that hands a move on, what each piece of code allots,
  a run's room and its bound in the input's length (`lex_cut.shard`); the code in the
  intermediate language (`lex_ir.shard`: twenty functions after the libraries' three); the
  lemmas of the kit that are the program's own (`lex_kit.shard`: its room, the bytes read
  as a span, what the lexer gave); the claim (`lex_claim.shard`: 26 statements — the tie of
  each function's code, the libraries' among them, and the file's theorem — each proof
  `auto walk`); and the build program with its kit of lemma names (`lex_build.shard`).
- PROOF WRITTEN: of the ties and of the file's theorem, none — the build makes every proof
  and K checks each. By hand: the lemmas of `lex_cut.shard` — that the loop as its code runs
  it is the lexer's own (`lex_run_go`), a move's state holds at most one byte more
  (`step_len`), a move pays for itself (`step_pays`), the room's bound (`lex_room_le`) —
  and of `lex_kit.shard`. No lemma is written for a type: the layout library's are proven
  once for every type.
- HOW THE CODE IS CUT: a tie is split on a local, never on what a call answered, so a
  function whose source tests a helper's value or matches on a call's result is several
  pieces of code, each holding what it tests as an argument: `step` is seven. AND THE PASS
  COMPILES a call, or a tail call, only of a function before the caller — or the caller
  itself, last —, with locals and numerals as arguments (`../../x86/pass.shard`). So the
  loop is ONE function that calls itself last and hands the move on with no test of it: no
  reading is a move too, which stays no reading over the bytes left (`step_on`, `run_end`,
  `lex_run`).
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/shape.shard`, `../../lib/heap.shard`, `../../lib/span.shard`,
  `../../tie_r.shard`; `../../plat/io` (the platform's module: `read_all`),
  `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh lex` (the gate, native only: the ties, the link over
  the kernel's view and the platform module's, the file's bytes, and sixteen runs on the
  processor, inputs of the room less one among them; no case on the model — its runner
  gives a kernel no file); the libraries and the hand lemmas on both engines by
  `../../test/compile_rel_test.sh`.
