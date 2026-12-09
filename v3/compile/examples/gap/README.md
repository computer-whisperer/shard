# `gap`

- KIND OF TASK: MODULE BOUNDARIES THREE DEEP: `gap` calls `sqdiff` (`../sqdiff`), which calls
  `dot` (`../dot`); one statement crosses each boundary.
- WHAT IT DOES: `sqdiff` of two buffers less `sqdiff` of the same two the other way round.
  Its file — the hand-written `dot`, `sqdiff` compiled after it, `gap` after that — exits
  with 54.
- WHAT A CLIENT WROTE: the meaning (`gap_src.shard`, 20 lines); the code (`gap_obj.shard`, 21);
  the interface (`gap/mod.req.shard`, 163 lines) and its implementation (`gap/gap.shard`, 59),
  which rests on `sqdiff`'s interface alone — nothing of `dot` is in what its proofs rest on;
  the file (`gap_file.shard`, 128 lines) and the proof that it exits with the meaning's value
  (`gap_run.shard`, 176 lines).
- PROOF WRITTEN: all of it, by hand.
- LIBRARIES: `../../lib/two.shard`, `../../lib/sample.shard`.
- CHECKED BY: `../../test/compile_modules_test.sh`, `../../test/compile_gap_file_test.sh`.
