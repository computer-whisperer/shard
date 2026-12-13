# `lex`

- KIND OF TASK: values of the meaning's own types, with nothing made or proven for a type.
- WHAT IT DOES: the lexer of the formatter (`../../../tools/shardfmt/print/cst.shard`), its source unchanged: a list of bytes to a list of tokens, or nothing where a string or a quote is left open. Eight functions over a state of four constructors, a token of nine, a step's result, lists of bytes and of tokens, an option — functions, with no program and no file: nothing reads an input into it yet.
- WHAT A CLIENT WROTE: the meaning (`lex_src.shard`, 105 lines, the formatter's text line for
  line); how each type's values stand in memory, a function to descriptions each
  (`lex_sh.shard`, 65 lines); what the ties state beside the source — the loop cut at its
  call, what each piece of code allots, a run's room — with nine lemmas of them
  (`lex_cut.shard`, 257 lines); its code in the intermediate language (`lex_ir.shard`, 200
  lines: fourteen functions); the claim (`lex_claim.shard`, 632 lines: 18 statements — the
  tie of each function's code, the libraries' three among them — each proof `auto walk`); and
  the build program with its kit of lemma names (`lex_build.shard`, 77 lines).
- PROOF WRITTEN: of the ties, none — the build makes every proof and K checks each. By hand:
  the nine lemmas of `lex_cut.shard`, of which one is the lexer's own (a move's state holds
  at most one byte more, `step_len`) and the rest unfold a definition and add. No lemma is
  written for a type: the layout library's are proven once for every type.
- HOW THE CODE IS CUT: a tie is split on a local, never on what a call answered, so a
  function whose source tests a helper's value or matches on a call's result is several
  pieces of code, each holding what it tests as an argument: `step` is seven, the loop
  `lex_bytes` four. A piece's tie states the subterm of the source it computes, and names
  after `auto walk` the functions its own walk opens (`(open step atom_cost)`).
- WRITTEN BY HAND.
- LIBRARIES: `../../lib/shape.shard`, `../../lib/heap.shard`, `../../tie_r.shard`.
- CHECKED BY: `../../test/claim_build.sh lex` (the gate, native only) and `../../claim_check.sh lex`
  (about seven minutes); the libraries and the hand lemmas on both engines by
  `../../test/compile_rel_test.sh`.
