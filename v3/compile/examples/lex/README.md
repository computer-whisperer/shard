# `lex`

- KIND OF TASK: a program on values of the meaning's own types, laid out as a C program has
  them, with nothing made or proven for a type; it opens a file, reads it WHOLE whatever
  its size, and writes what it made of it, on memory it asks the platform for and keeps to
  its end. THE LEXING IS A MODULE'S, behind a view (`lexer/`): this program calls it and
  reads what it leaves by the layout its view publishes.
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
  RANGE the entry asks the memory module for (`../../plat/mem`), ONCE, sized by the bytes
  read — seven units of 8 bytes a byte and 4096 — and CARVED (`../../plat/carve.shard`):
  six units are handed to the lexer's module for the tokens, and the text's allotting
  library is started in the seventh. Neither range is given back: they are the process's
  to its end.
- HOW THE VALUES STAND (`toks.shard`, the layout both sides of the module's seam import;
  inside the module, `lex_rec.shard`; `../../lib/recs.shard`, `../../lib/span.shard`):
  NOTHING IS ALLOTTED A BYTE READ. The input is a span of bytes in a region of its own —
  the reader's buffer —, beside the allotting library's. The lexer's state is three words
  of the loop — a tag, the address of the open
  token's first byte, the byte before —; the open token is the input's bytes from that
  address up to the byte being read; a token is a record of three words — its kind's
  number, the address and the count of its bytes in the input —; the tokens are an array
  of records open at the module's allotting library's mark, the order the lexer's source
  turns them into at the end being the order they are made in. What this program is given
  of them is the view's: the records from the range's first address up to the address the
  call answers (`toks_at`), which its lines' loop reads as records in a range of their
  own (`../../lib/recs.shard` `recs_at`).
- WHY 56 BYTES A BYTE READ: nothing is given back, and the range is asked of the input's
  length, once. A byte read makes two records at most and the input's end one — the
  module states its need, 48 bytes a byte and 32 (`lexer_at.shard` `lx_need`; a run makes
  one record a byte at most, a bound not taken) —, and what is written is at most four
  bytes a byte read (`lex_width.shard` `lex_w_le`, by hand) with the eight a byte's store
  wants and the library's handle, the part's last word. Six units and one hold the two
  (`lex_kit.shard` `lx_lex_room`, `lx_text_room`). The entry makes no comparison: the
  range is granted, or the status is 75. It is the proven bound and not what a run
  touches — some six bytes a byte read.
- WHAT A CLIENT WROTE: the lexer's meaning (`lex_src.shard`, the formatter's text line for
  line), what is written of a reading (`lex_show.shard`: a token's line, the tokens') and
  the program's (`lex_main.shard`: functions over `sys_open`, `read_all` and `write_all`,
  each step after a call a function of what the call returned); a line cut where the code
  tests, the text as the bytes the meaning writes, and the rooms (`lex_out.shard`); the
  bound of what is written (`lex_width.shard`); the code in the intermediate language
  (`lex_ir.shard`: eleven functions after the libraries' two, none of them the lexer's);
  the lemmas of the kit that are the program's own (`lex_kit.shard`: what the entry's
  words come to, that the range's parts hold what is put in them, the text's library made
  in its part, the tokens after that store as records); the claim (`lex_claim.shard`: 14
  statements — the tie of each function's code, the libraries' among them, and the
  file's theorem — each proof `auto walk`); and the build program with its kit of lemma
  names (`lex_build.shard`). The module's files are its own: its code
  (`lexer_ir.shard`), how its values stand inside it (`lex_rec.shard`), its view and
  ties (`lexer/`), what a caller is given (`lexer_at.shard`).
- PROOF WRITTEN: of the ties and of the file's theorem, none — the build makes every proof
  and K checks each. By hand: the lemmas of `lex_out.shard` — a record's line is the
  meaning's (`tok_out_rec`, `toks_out_recs`), the rooms' steps —, of `lex_width.shard` — a
  byte's move adds at most four bytes to what will be written (`step_w`), the bound
  (`lex_w_le`) —, of `lex_kit.shard`, and the lexer's turning of bytes (`lex_em.shard`
  `em_rev`). No lemma is written for a type: the record library's are proven once.
- HOW THE CODE IS WRITTEN: what is written of a reading is pushed a byte at a time at the
  mark of the text's library: a token's bytes by the lexer's own `em`, a record's line by
  its kind (`rec_line`, by hand the meaning's `tok_out`), the lines in order, read from
  the tokens' part of the range; then one `write_all`. A function that splits on what the
  lexer GAVE is a function of its own (`lx_lexed`): a tie is split on its locals, never
  on what a call answered. THE ENTRY (6 to 12) is tied in the form that may end early, by
  the word it returns alone: it keeps what it was granted. THE CALL OF THE LEXER
  (`lx_carve`) is taken by what the module's view says it leaves (`lexer_at.shard`
  `fat_lex_by`).
- WHAT IS WRITTEN IS THE LINES' NUMBERS AS BYTES (`../../../os/how.shard` `as_bytes`), and
  so the meaning says. The kernel's view appends what a write is handed, as given.
- THE LEXER'S MODULE (`lexer/`, `lexer_ir.shard`, `lex_rec.shard`, `lexer_at.shard`,
  `lexer_in.shard`, `lexer_kit.shard`, `lexer_build.shard`): an entry that is handed the
  bytes and a range to write its tokens in, and a view that publishes what it leaves with
  the tokens' layout (`toks.shard`: `tok_rec`, `recs_of`, `toks_at`). THE LOOP IS ONE
  FUNCTION there, the source's `lex_bytes` whole, its tie split four times in a row —
  `(induct cs) (cases st (LAtom a) (LStr s esc) (LComment t)) (cases esc) (cases a (cons x
  y))`: the bytes, the state, a string's flag, an atom's bytes —, and an arm does what
  the source's `step_none` does of the byte it tested with no test made again. The module
  is proven by its own build and has two callers, this program and `../flat`.
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/recs.shard` over `../../lib/heap.shard` (with `../../lib/heap_f.shard`,
  its rule for a caller that may end early, and `../../lib/heap_at.shard`, its start in a
  range handed over), `../../lib/span.shard` and `../../lib/shape.shard` (its numbers; its
  block of three as a record's push is the module's), `../../plat/carve.shard`,
  `../../tie_r.shard`, `../../tie_f.shard`; the platform's modules, each behind a view:
  `../../plat/io` (`write_all`), `../../plat/mem` (`get`), `../../plat/whole` (the reader);
  `../../lib/len.shard`, `../../lib/rep.shard`.
- ITS EXECUTABLE'S BYTES ARE THE EVALUATOR'S WORD: the file's theorem is proven and linked
  on no parameter, of whatever bytes the file function answers. The checker's own
  evaluation of that answer gives out on a list of more than some eight thousand elements,
  and this file — the system call's code, the platform's three modules, the lexer's module
  and the program, 9,030 bytes — was the first that long: the build writes the toolchain's evaluator's value
  of the same term and says that the bytes are its word (`../../../../docs/LAW.md` §6
  ruling 55).
- CHECKED BY: `../../test/claim_build.sh lex` (the gate, native only: the ties and the link
  over the kernel's view, the platform's three modules and the lexer's); the libraries and the hand lemmas on
  both engines by `../../test/compile_rel_test.sh`. ITS RUNS ON THE PROCESSOR are that
  gate's too (`../../test/cases.sh`: files past the 118,000 bytes it once stopped at, sizes
  about the reader's rounds, every source of the tree, limits on the address space; what
  each writes held, byte for byte, to the meaning run by an engine,
  `../../test/lex_ref.shard`) — beside the evaluator's word they are what holds the file's
  bytes to its theorem, and a run does not stand in for that word: of three single-bit
  faults planted in the file these cases caught one.
