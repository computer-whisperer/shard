# `sqdiff`

- KIND OF TASK: A CALLER ACROSS A MODULE BOUNDARY, in one executable with a callee that is
  compiled, and in another with the same callee hand-written.
- WHAT IT DOES: the difference of two buffers' sums of squares, each a call of `dot`
  (`../dot`). Each of its two files exits with 27.
- WHAT A CLIENT WROTE: the meaning (`sqdiff_src.shard`, 19 lines); the code, which calls an
  outside function (`sqdiff_obj.shard`, 21 lines); the interface (`sqdiff/mod.req.shard`, 165
  lines) and behind it the low form, its fact and its tie (`sqdiff/sqdiff.shard`, 56 lines),
  which rest on `dot`'s INTERFACE and on nothing of `dot` behind it; and two executables —
  with the hand-written `dot` (`sqdiff_hand_file.shard`, 96 lines; `sqdiff_hand_run.shard`,
  135) and with the compiled one (`sqdiff_comp_file.shard`, 93; `sqdiff_comp_run.shard`, 169).
  The two differ in what the pass was told of `dot` — an entry and a stack need — and in
  nothing else on the caller's side.
- PROOF WRITTEN: all of it, by hand.
- LIBRARIES: `../../lib/two.shard`, `../../lib/sample.shard`.
- CHECKED BY: `../../test/compile_modules_test.sh`, `../../test/compile_sqdiff_hand_file_test.sh`,
  `../../test/compile_sqdiff_comp_file_test.sh`.
