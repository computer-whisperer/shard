# `v3/os` — the kernel as a program has it

A program that writes or reads does so through a `World`: one caller's conversation with what
is outside its process. Here the World stands BEHIND A VIEW at the level of system calls
(`docs/LAW.md` §6 ruling 42), and the platform's functions are ordinary libraries over it.
This is the direction for a program that is run as well as for one that is proven of
(`docs/LAW.md` rule 10; §6 ruling 70). The compiled programs (`v3/compile/examples`) stand on it
today; the toolchain's own programs, `calc` and `shardfmt` do not yet: they call the seven host
calls (`v3/std/host.shard`), the older path, which is frozen and goes in an arc of its own.

| file | module | what it holds |
|---|---|---|
| `how.shard` | `os.how` | the plain data a statement about the kernel is written over: how the outside answers a call that offers it bytes (`How`, `took`), what a call returns (`Wrote`, `Opened`, `Got`), whether a process still runs (`Life`, `runs`), bytes (`as_bytes`), a kernel's files (`Fs`, `file_at`), the status of a failed call (`status_io`, 74) |
| `world/mod.req.shard` | `os.world` | THE VIEW. For a program: `World`, opaque; what it shows — `life`, `output`, `file path w`, `unread fd w` —; the calls `sys_write`, `sys_read`, `sys_open`, `sys_exit`; and their LAWS — what each call does in a process that runs (`sys_write_live`, `sys_read_live`, `sys_open_live`, `sys_exit_live`: a `read` gives between one byte and what was asked, or none at the end of the file, or fails; an `open` gives a descriptor with all the file holds, or fails; each may end the process), that a process that has stopped stays as it is (`…_stopped`), and that what a `read` gives is bytes, never more than asked (`sys_read_bytes`, `sys_read_most`). For the machine's model: the World of what is outside a process (`os_world`) and that the model's rule of each call is the view's call there (`os_…`) |
| `world/world.shard` | | THE MODEL, the view's implementation: a World is the answers still to come, the bytes written, whether the process runs, and the files; each call by cases on the next answer; every law proven |
| `write.shard` | `os.write` | `write_all`: all of some bytes written to the standard output, a loop over `sys_write` that exits with 74 where a write fails; what it comes to, from the view's laws alone (`write_all_writes`, `write_all_dead`) |
| `read.shard` | `os.read` | `read_all`: at most n bytes read from an open descriptor, rounds of `sys_read` until the file ends or the room is used; from the laws alone, that what was read is all the descriptor had left, or fills the room (`read_go_reads`), and that the descriptor is still open after the rounds where the process still runs (`read_go_open`) |
| `grows.shard` | `os.grows` | a World that has written what another had, and perhaps more after it (`grows`): every call of the view grows its World, and so do `write_all` and `read_all` — what a statement about a run that ended early is made with |
| `whole.shard` | `os.whole` | A WHOLE FILE READ, WHATEVER ITS SIZE (`docs/LAW.md` §6 ruling 53): rounds of `(read_all fd 65536 w)` until a round gives fewer bytes than it asked for; the bytes and the World after as two functions of the same rounds (`whole_bytes`, `whole_world`; `read_whole` the pair), the rounds bounded by a list no run reaches; that the rounds do nothing in a process that has stopped, and write nothing |
| `whole_reads.shard` | `os.whole_reads` | what the rounds read, from the laws alone: `read_all` takes a beginning of what a descriptor has left and leaves the rest to give (`read_go_takes`), and the rounds of a whole file read ALL that was left, of a file shorter than their bound lets them read (`read_rounds_reads`). For a theorem of a program's output; no claim's load reads it |

A program's meaning is a function over the view (`v3/compile/examples/*/NAME_src.shard`), so
every theorem about it rests on the view's laws as parameters; the session that links a
program checks this directory and closes them (`v3/compile/README.md`, "A file of several
modules"). `v3/kernel/test/x86_write_test.sh` holds that every law is proven of the model, on
both engines.

Not here: a whole-file read an engine can run as written — its rounds are bounded by a list
of 2^47, which no engine builds (`docs/OPEN.md` §2) —; `close`; a file changed while it is read (a file is what it was when the process
started); a call the model has no rule for is stuck there, not failed. The view's second
part names the x86 model's state: a second implementation — the host's, by which an engine
would run a program on this view — is the direction and is not designed, so no engine runs a
program on it yet (`docs/OPEN.md` §2).
