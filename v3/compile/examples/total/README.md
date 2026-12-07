# `total`

- KIND OF TASK: a program of three modules, one of which writes memory: `total` calls `both`
  (`../both`), which calls `addto` (`../addto`) and `dot` (`../dot`); linked into one
  executable.
- WHAT IT DOES: `both` of two buffers, and to that the sum of the squares of the second, which
  `both` did not write.
- WHAT A CLIENT WROTE: the meaning (`total_src.shard`, 21 lines); the code (`total_obj.shard`,
  19); the interface (`total/mod.req.shard`, 220 lines) and its implementation
  (`total/total.shard`, 104 lines), which rests on the interfaces of `both` and `dot` — nothing
  of `addto` is in what its proofs rest on; the file of the four modules (`total_file.shard`,
  148 lines) and the proof that it exits with the meaning's value (`total_run.shard`, 233).
- PROOF WRITTEN: all of it, by hand.
- LIBRARIES: `../../lib/two.shard`, `../../lib/upd.shard`, `../../lib/sample.shard`.
- CHECKED BY: `../../test/compile_writer_test.sh`, `../../test/compile_total_file_test.sh`.
