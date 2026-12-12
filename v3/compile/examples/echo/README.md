# `echo`

- KIND OF TASK: a program that writes.
- WHAT IT DOES: writes the arguments with a space between each two and one line's end.
- WHAT A CLIENT WROTE: the meaning (`echo_src.shard`, 31 lines); its code in the intermediate
  language (`echo_ir.shard`, 77 lines); the claim (`echo_claim.shard`, 211 lines: 8 statements —
  the tie of each function's code, then the theorem of the program's file — each proof `auto walk`); and
  the build program with its kit of lemma names (`echo_build.shard`, 60 lines).
- PROOF WRITTEN: none. The build makes every proof and K checks each; the same run checks the views the program rests on — the kernel's, the platform module's — and links, and the executable is written after the link left the file's theorem on no parameter and K accepted that its file is the bytes written.
- WRITTEN BY A SMALL MODEL: a producer session handed the meaning, `../../PRODUCER.md` and the check. One session; proven at the fourth turn (three lost to an unclosed parenthesis). It has no example to copy: the session chose seven functions.
- LIBRARIES: `../../lib/len.shard`, `../../lib/rep.shard`.
- CHECKED BY: `../../test/claim_build.sh echo` (the gate, native only) and `../../claim_check.sh echo`
  (a producer's loop, two to five minutes).
