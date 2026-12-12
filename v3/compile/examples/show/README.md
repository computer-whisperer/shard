# `show`

- KIND OF TASK: a program that opens a file and reads it.
- WHAT IT DOES: writes out the file named by the argument after its name. It exits with 2
  given no argument or a path of 4096 bytes or more, with 1 where the path cannot be opened,
  with 3 where the file leaves no byte of its room of 1048576 bytes free, with 74 where a
  read or a write fails. The room is 131072 words the file's start leaves under the stack
  pointer the kernel left (`../../x86/startup.shard`): no word of it is in the file, and the
  file's theorem assumes that many words more of the kernel's stack — under a stack limit
  below a mebibyte the kernel ends the process at its first touch of the room.
- WHAT A CLIENT WROTE: the meaning (`show_src.shard`: functions over `sys_open`, `read_all`
  and `write_all`, split so that each step after a call is a function of what the call
  returned); its code in the intermediate language (`show_ir.shard`: three functions that
  import the system call, `write_all` and `read_all`); the lemmas of its kit that are its own
  (`show_kit.shard`, ten: the room as a read and a write ask for it, the count read as the
  code has it, the path from a string whose length was tested); the claim
  (`show_claim.shard`: 4 statements, each proof `auto walk`); and the build program
  (`show_build.shard`).
- PROOF WRITTEN: ten lemmas of the kit, and `show_says.shard` — what the program writes,
  from the laws of the four calls with no model named: where the process still runs after
  it, there is a file at the path, and the output is what was there before and then all the
  file holds. The ties and the file's theorem: none; the build makes them and K checks each.
- WRITTEN BY HAND.
- LIBRARIES: `../../plat/io` (the platform's module: `write_all`, `read_all`),
  `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh show` (the gate, native only: the ties, the link
  over the kernel's view and the platform module's, the file's bytes, and twelve runs on the
  processor, files of 100000 bytes and of the room less one among them; no case on the model — its runner gives a kernel no file).
