# `addto`

- KIND OF TASK: A FUNCTION THAT WRITES INTO A BUFFER ITS CALLER GIVES, behind an interface
  that states what it leaves alone; every step proven by hand.
- WHAT IT DOES: adds the second buffer's words into the first. Its meaning returns a new list
  (`v3/models/x86/buffers.shard` `addto`); its low form writes into the first buffer.
- WHAT A CLIENT WROTE: the code (`addto_obj.shard`, 31 lines); the interface
  (`addto/mod.req.shard`, 119 lines): the low form's signature with the evidence it asks for —
  the first buffer to read and to write, the second to read, the two apart — and its laws: the
  memory after holds the meaning's list, and what is outside the first buffer is as it was;
  behind it the low form (`addto/low.shard`, 78 lines; `addto/addto.shard`, 57), its facts
  (`addto/mean.shard`, 172 lines) and the tie (`addto/tie.shard`, 101 lines). It has no
  file of its own: `../total`'s holds it.
- PROOF WRITTEN: all of it, by hand.
- LIBRARIES: `../../lo.shard`, `../../lib/upd.shard`.
- CHECKED BY: `../../test/compile_writer_test.sh`.
