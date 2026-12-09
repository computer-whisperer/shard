# `dot`

- KIND OF TASK: a function that answers a number, EVERY STEP PROVEN BY HAND; and the same
  function as HAND-WRITTEN x86 with a proof of its own, behind one interface with the compiled
  one.
- WHAT IT DOES: the sum of the products of two buffers' words. Its file exits with 68, what
  it computes of the two sample buffers.
- WHAT A CLIENT WROTE:
  - the meaning: `dot`, an ordinary function over two lists of words and a count
    (`v3/models/x86/buffers.shard`);
  - the LOW FORM — the function written again over machine words and a memory of bytes, each
    read with the evidence that its address may be read — (`dot/low.shard`, 80 lines;
    `dot/dot.shard`, 40) and the proof that its value is the meaning's (`dot/mean.shard`, 57);
  - the code in the intermediate language (`dot_obj.shard`, 35 lines) and the proof that its
    run answers the low form's value (`dot/tie.shard`, 123 lines);
  - the INTERFACE, a view (`dot/mod.req.shard`, 143 lines): the low form's signature and the
    two facts as laws. A caller, a file and the author of hand-written instructions are
    checked against it alone; the directory `dot/` behind it is the implementation;
  - the executable: the listing the pass gives and the file's layout, every fact closed by
    computation (`dot_file.shard`, 81 lines); the proof that the file exits with the meaning's
    value (`dot_run.shard`, 110 lines); the program that writes the file (`dot_main.shard`);
  - THE HAND-WRITTEN x86: ten instructions and their contract proven on the processor's model
    (`v3/models/x86/buffers.shard` `dot_asm`; `buffers_facts.shard` `dot_contract`, about 200
    lines), and the proof that they answer as the interface says in any file that holds them
    (`dot_hand.shard`, 196 lines). `../sqdiff` and `../gap` are linked against them.
- PROOF WRITTEN: all of it, by hand — about 530 lines here and the contract on the model. The
  low form, its fact, the tie and the run are what a build makes with no proof for the
  programs that write (`../say`, `../rev`); not yet for a function whose answer is a word, or
  one that multiplies.
- LIBRARIES: `../../lo.shard`, `../../lib/two.shard`, `../../lib/sample.shard`.
- CHECKED BY: `../../test/compile_modules_test.sh` (the views, what each proof rests on, the
  link) and `../../test/compile_dot_file_test.sh` (the file run by the model and the processor).
