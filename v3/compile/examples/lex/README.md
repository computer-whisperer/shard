# `lex`

- KIND OF TASK: a program on values of the meaning's own types, with nothing made or proven
  for a type; it opens a file, reads it, and writes what it made of it.
- WHAT IT DOES: `lex FILE` reads the file named by the argument after its name, runs the
  lexer of the formatter on it (`../../../tools/shardfmt/print/cst.shard`, its source
  unchanged: a list of bytes to a list of tokens, or nothing where a string is left open or
  a brace has no name before it), and writes the tokens, a line each: `(`, `)`, `}`, `'`
  for those four, `n` for a line's end, and for a token with bytes a letter — `a` an atom,
  `l` a `NAME.{`, `s` a string, `c` a comment —, a space and the bytes. Its status says how
  it went — 0 a reading, 4 no reading, 2 no argument or a path of 4096 bytes or more, 1 a
  path that cannot be opened, 75 a file of 16384 bytes or more, 74 a read or a write that
  fails. The room is 786432 words the file's start leaves under the stack pointer the
  kernel left (`../../x86/startup.shard`): the file is read into its first 16384 bytes, the
  allotting library's memory is the rest, and the file's theorem assumes that many words
  more of the kernel's stack.
- WHY 16384 BYTES: the code allots as its source says and gives nothing back. The lexer: a
  cell a byte of an open token, a state and a move a byte, a token's bytes turned at its
  end — at most 224 bytes a byte read and 80 (`lex_cut.shard` `loop_room_le`, by hand).
  The writing: a cell a byte written for the lines, as many again for their turning, and
  one block for the copy the kernel is handed; and what is written is at most four bytes a
  byte read — 132 a byte read and 8 (`lex_show_room.shard` `done_need_le`, by hand). The
  one comparison of the entry is of the bytes read with what the room affords
  (`docs/LAW.md` §6 ruling 24).
- WHAT A CLIENT WROTE: the lexer's meaning (`lex_src.shard`, the formatter's text line for
  line), what is written of a reading (`lex_show.shard`: a token's line, the tokens') and
  the program's (`lex_main.shard`: functions over `sys_open`, `read_all` and `write_all`,
  each step after a call a function of what the call returned); how each type's values
  stand in memory, a function to descriptions each (`lex_sh.shard`); what the ties state
  beside the source — the loop as one function that hands a move on, what each piece of
  code allots, a run's room and its bound in the input's length (`lex_cut.shard`), and the
  same of the writing (`lex_show_room.shard`); the code in the intermediate language
  (`lex_ir.shard`: twenty-seven functions after the libraries' three); the lemmas of the
  kit that are the program's own (`lex_kit.shard`: its room, the bytes read as a span, what
  the lexer gave); the claim (`lex_claim.shard`: 34 statements — the tie of each function's
  code, the libraries' among them, and the file's theorem — each proof `auto walk`); and
  the build program with its kit of lemma names (`lex_build.shard`).
- PROOF WRITTEN: of the ties and of the file's theorem, none — the build makes every proof
  and K checks each. By hand: the lemmas of `lex_cut.shard` — that the loop as its code runs
  it is the lexer's own (`lex_run_go`), a move's state holds at most one byte more
  (`step_len`), a move pays for itself (`step_pays`), the room's bound (`lex_room_le`) —,
  of `lex_show_room.shard` — a move adds at most four bytes to what will be written
  (`step_w`), the bound (`done_need_le`) — and of `lex_kit.shard`. No lemma is written for
  a type: the layout library's are proven once for every type.
- HOW THE CODE IS CUT: a tie is split on a local, never on what a call answered, so a
  function whose source tests a helper's value or matches on a call's result is several
  pieces of code, each holding what it tests as an argument: `step` is seven. A cost a
  tie's HYPOTHESIS states is met by a callee's premise and opened by nothing, so a piece
  that tests calls last and the pieces that build state their costs as numbers: a token's
  line is three. AND THE PASS COMPILES a call, or a tail call, only of a function before
  the caller — or the caller itself, last —, with locals and numerals as arguments
  (`../../x86/pass.shard`). So the loop is ONE function that calls itself last and hands
  the move on with no test of it: no reading is a move too, which stays no reading over
  the bytes left (`step_on`, `run_end`, `lex_run`).
- WHAT IS WRITTEN IS THE LINES' NUMBERS AS BYTES (`../../../os/how.shard` `as_bytes`), and
  so the meaning says. A list's cell holds a number; the kernel's view appends what a
  write is handed, as given; and that a token holds nothing but bytes of the file read is
  a fact of the lexer that is not proven here.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/shape.shard`, `../../lib/heap.shard`, `../../lib/span.shard`,
  `../../lib/flat.shard` over `../../lib/fill.shard`, `../../tie_r.shard`; `../../plat/io`
  (the platform's module: `read_all`, `write_all`), `../../lib/len.shard`,
  `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh lex` (the gate, native only: the ties, the link over
  the kernel's view and the platform module's, the file's bytes, and its runs on the
  processor, inputs of the room less one among them — what each writes of a reading held,
  byte for byte, to the meaning run by an engine on the same file,
  `../../test/lex_ref.shard`; no case on the model — its runner gives a kernel no file);
  the libraries and the hand lemmas on both engines by `../../test/compile_rel_test.sh`.
