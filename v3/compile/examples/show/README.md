# `show`

- KIND OF TASK: a program that opens a file and reads ALL of it, whatever its size, into
  memory it does not own — the platform's reader asks for it and it doubles.
- WHAT IT DOES: writes out the file named by the argument after its name. It exits with 2
  given no argument or a path of 4096 bytes or more, with 1 where the path cannot be opened,
  with 74 where a read or a write fails, with 0 after the write; and with 75 where the
  kernel has no memory for the file or does not take the buffer back — a failure its code
  declares and its meaning does not have.
- WHAT A CLIENT WROTE: the meaning (`show_src.shard`: functions over `sys_open`, the
  platform's `whole_bytes` and `whole_world` — a whole file read in rounds of a fixed count,
  `../../../os/whole.shard` — and `write_all`, split so that each step after a call is a
  function of what the call returned; nothing in it says where the bytes are kept); its code
  in the intermediate language (`show_ir.shard`: three functions that import the system
  call, `write_all`, the reader's entry and the memory module's `put`: the path opened, the
  reader called, the count of bytes loaded from the buffer's second word, the bytes written
  from its seventeenth byte, the buffer given back by the count in its first word); the
  claim (`show_claim.shard`: 4 statements, each proof `auto walk`; the two functions that
  open and read are tied in the form that may end early, and what they assume of the three
  modules is stated at every ranges); and the build program (`show_build.shard`: a kit of
  names — it has no lemma of its own).
- PROOF WRITTEN: `show_says.shard` — what the program writes, from the laws of the four
  calls with no model named: where the process still runs after it, there is a file at the
  path, and, of a file of fewer than 2^63 bytes, the output is what was there before and
  then all the file holds. The ties and the file's theorem: none; the build makes them and
  K checks each.
- WRITTEN BY HAND.
- LIBRARIES: `../../plat/whole` (the reader: a whole file into memory that doubles),
  `../../plat/mem` (the platform's memory module, for the buffer's return), `../../plat/io`
  (`write_all`), `../../lib/len.shard`, `../../lib/rep.shard`, `../../lib/path.shard`.
- CHECKED BY: `../../test/claim_build.sh show` (the gate, native only: the ties, the link
  over the kernel's view and the three modules', the file's bytes, and its runs on the
  processor — files of 0 to 5,000,000 bytes, among them the sizes about a round's 65536 and
  about what the first buffer holds, written out byte for byte; a file given in three
  pieces; and, under limits on the process's address space, 75 with nothing written or 0
  with the whole file. No case on the model — its runner gives a kernel no file).
