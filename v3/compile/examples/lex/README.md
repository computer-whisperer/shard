# `lex`

- KIND OF TASK: a program on values of the meaning's own types, laid out as a C program has
  them, with nothing made or proven for a type; it opens a file, reads it WHOLE whatever
  its size, and writes what it made of it, on memory it asks the platform for and keeps to
  its end.
- WHAT IT DOES: `lex FILE` reads the file named by the argument after its name, runs the
  lexer of the formatter on it (`../../../tools/shardfmt/print/cst.shard`, its source
  unchanged: a list of bytes to a list of tokens, or nothing where a string is left open or
  a brace has no name before it), and writes the tokens, a line each: `(`, `)`, `}`, `'`
  for those four, `n` for a line's end, and for a token with bytes a letter — `a` an atom,
  `l` a `NAME.{`, `s` a string, `c` a comment —, a space and the bytes. Its status says how
  it went — 0 a reading, 4 no reading, 2 no argument or a path of 4096 bytes or more, 1 a
  path that cannot be opened, 74 a read or a write that fails; and 75, which is no status
  of the meaning's, where the kernel had no memory for the file or for its tokens: the
  file's theorem says the meaning's end, or stopped on the way with 75, or ended by the
  kernel (`../../x86/file_or.shard`). The file has no data and no room.
- WHERE ITS MEMORY COMES FROM: the file is read by the platform's reader of a whole file
  (`../../plat/whole`), which hands back a buffer with all of it — a range of the memory
  module's that doubled as the file was read. The tokens and the lines stand in A SECOND
  RANGE the entry asks the memory module for (`../../plat/mem`), sized by the bytes read:
  56 bytes a byte and 64. The allotting library starts in that range. Neither range is
  given back: they are the process's to its end.
- HOW ITS VALUES STAND (`lex_rec.shard`, `../../lib/recs.shard`, `../../lib/span.shard`):
  NOTHING IS ALLOTTED A BYTE READ. The input is a span of bytes in a region of its own —
  the reader's buffer —, beside the allotting library's. The lexer's state is three words
  of the loop — a tag, the address of the open
  token's first byte, the byte before —; the open token is the input's bytes from that
  address up to the byte being read; a token is a record of three words — its kind's
  number, the address and the count of its bytes in the input —; the tokens are an array
  of records open at the allotting library's mark, the order the lexer's source turns them
  into at the end being the order they are made in.
- WHY 56 BYTES A BYTE READ: nothing is given back, and the range is asked of the input's
  length, once. A byte read makes two records at most and the input's end one — 48 bytes a
  byte and 24 (`lex_rec.shard` `lx_room`; a run makes one a byte at most, a bound not
  taken) —, and what is written is at most four bytes a byte read (`lex_width.shard`
  `lex_w_le`, by hand) with the eight a byte's store wants; the library's handle is the
  last word. The entry makes no comparison: the range is granted, or the status is 75. It
  is the proven bound and not what a run touches — some six bytes a byte read.
- WHAT A CLIENT WROTE: the lexer's meaning (`lex_src.shard`, the formatter's text line for
  line), what is written of a reading (`lex_show.shard`: a token's line, the tokens') and
  the program's (`lex_main.shard`: functions over `sys_open`, `read_all` and `write_all`,
  each step after a call a function of what the call returned); how the values stand, what
  the lexer gave, a line cut where the code tests, and the rooms (`lex_rec.shard`); the
  bound of what is written (`lex_width.shard`); the code in the intermediate language
  (`lex_ir.shard`: nine functions after the libraries' three — the loop is one); the
  lemmas of the kit that are the program's own (`lex_kit.shard`: what the entry's words
  come to, the tokens' range mapped and apart from the reader's buffer, the library's
  start in it, the buffer's bytes as a span, the rooms); the claim (`lex_claim.shard`: 13 statements — the tie of
  each function's code, the libraries' among them, and the file's theorem — each proof
  `auto walk`); and the build program with its kit of lemma names (`lex_build.shard`).
- PROOF WRITTEN: of the ties and of the file's theorem, none — the build makes every proof
  and K checks each. By hand: the lemmas of `lex_rec.shard` — the lexer's turning of a
  token's bytes and of the tokens is the order they stand in (`em_rev`, `recs_of_turned`),
  a record's line is the meaning's (`tok_out_rec`, `toks_out_recs`), the rooms' steps —, of
  `lex_width.shard` — a byte's move adds at most four bytes to what will be written
  (`step_w`), the bound (`lex_w_le`) — and of `lex_kit.shard`. No lemma is written for a
  type: the record library's are proven once.
- HOW THE CODE IS WRITTEN: THE LOOP IS ONE FUNCTION, the source's `lex_bytes` whole, and its
  tie is split four times in a row — `(induct cs) (cases st (LAtom a) (LStr s esc)
  (LComment t)) (cases esc) (cases a (cons x y))`: the bytes, the state, a string's flag,
  an atom's bytes. A byte in an atom is compared with the ten delimiters in the order of
  the source's `is_delim`, and each arm does what the source's `step_none` does of that
  byte with no test made again: the meaning's tests the code did not make are settled by
  what the arm knows. What is written of a reading is pushed a byte at a time at the mark,
  after the records: a token's bytes by the lexer's own `em`, a record's line by its kind
  (`rec_line`, by hand the meaning's `tok_out`), the lines in order; then one `write_all`.
  A function that splits on what the lexer GAVE is a function of its own (`lx_done`): a
  tie is split on its locals, never on what a call answered. THE ENTRY (8 to 11) is tied
  in the form that may end early, by the word it returns alone: it keeps what it was
  granted.
- WHAT IS WRITTEN IS THE LINES' NUMBERS AS BYTES (`../../../os/how.shard` `as_bytes`), and
  so the meaning says. The kernel's view appends what a write is handed, as given.
- THE SAME LEXER AS A MODULE BEHIND A VIEW (`lexer/`, `lexer_ir.shard`, `lexer_at.shard`,
  `lexer_in.shard`, `lexer_kit.shard`, `lexer_build.shard`): for a program in another module
  — `../flat` —, an entry that is handed the bytes and a range to write its tokens in, and
  a view that publishes what it leaves with the tokens' layout (`toks.shard`, the file a
  reader of the tokens imports: `tok_rec`, `recs_of`, `toks_at`). The module holds the loop
  and the two library functions under it as this program does, and states their ties
  again; this program does not call the module.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/recs.shard` over `../../lib/heap.shard` (with `../../lib/heap_f.shard`,
  its rule for a caller that may end early), `../../lib/span.shard` and
  `../../lib/shape.shard` (its numbers, and its block of three as a record's push),
  `../../tie_r.shard`, `../../tie_f.shard`; the platform's modules, each behind a view:
  `../../plat/io` (`write_all`), `../../plat/mem` (`get`), `../../plat/whole` (the reader);
  `../../lib/len.shard`, `../../lib/rep.shard`.
- ITS EXECUTABLE'S BYTES ARE THE EVALUATOR'S WORD: the file's theorem is proven and linked
  on no parameter, of whatever bytes the file function answers. The checker's own
  evaluation of that answer gives out on a list of more than some eight thousand elements,
  and this file — the system call's code, the platform's three modules and the lexer,
  8,481 bytes — is the first that long: the build writes the toolchain's evaluator's value
  of the same term and says that the bytes are its word (`../../../../docs/LAW.md` §6
  ruling 55).
- CHECKED BY: `../../test/claim_build.sh lex` (the gate, native only: the ties and the link
  over the kernel's view and the three modules'); the libraries and the hand lemmas on
  both engines by `../../test/compile_rel_test.sh`. ITS RUNS ON THE PROCESSOR are that
  gate's too (`../../test/cases.sh`: files past the 118,000 bytes it once stopped at, sizes
  about the reader's rounds, every source of the tree, limits on the address space; what
  each writes held, byte for byte, to the meaning run by an engine,
  `../../test/lex_ref.shard`) — beside the evaluator's word they are what holds the file's
  bytes to its theorem, and a run does not stand in for that word: of three single-bit
  faults planted in the file these cases caught one.
