# `both`

- KIND OF TASK: a caller of a function that writes (`../addto`) and of one that reads
  (`../dot`), across their interfaces: what is kept across the first call is known from the
  callee's law of what it leaves alone.
- WHAT IT DOES: adds the second buffer into the first, then answers the sum of the squares of
  the first as it then is (`v3/models/x86/buffers.shard` `both`).
- WHAT A CLIENT WROTE: the code (`both_obj.shard`, 19 lines); the interface
  (`both/mod.req.shard`, 157 lines) and its implementation (`both/both.shard`, 84 lines),
  which rests on the interfaces of `addto` and `dot` alone. No file of its own: `../total`'s
  holds it.
- PROOF WRITTEN: all of it, by hand.
- LIBRARIES: `../../lib/two.shard`, `../../lib/upd.shard`.
- CHECKED BY: `../../test/compile_writer_test.sh`.
