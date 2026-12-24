# v3/compile

The first pieces of the compile system (`docs/COMPILE.md` §5): an intermediate machine with its
laws, the statement that crosses a module's seam, a pass from intermediate code to x86-64
instructions with its theorem, a link theorem, and twenty-nine programs taken through every layer to
a file the processor runs — six functions over words with calls, a test and a loop; `argsum`,
a program of its command-line arguments, proven for every list of them; `greet`, a program
that writes, proven for every list of the kernel's answers; `say`, a program of its arguments
that writes in a loop, proven for every list of both; `up`, one whose code stores what it
computed, proven likewise; `twice`, `echo`, `shout` and `wrap`, four more that write in a loop;
`skip`, `digits` and `flags`, which test a byte of each argument, and `tally` and `bars`, which count;
`under` and `nums`, which make a line in a buffer and write it in one write; `rev`, `back` and
`sift`, which build a chain of cells in a region and follow it; `thrice`, which frees cells of
a pool and uses them again; `nest` and `mirror`, whose function calls itself and goes on, a
level of calls an argument on the stack; `tree` and `mend`, which read a text into a tree of
blocks in a region and show it or write it back;
`show`, which opens a file and reads it; `lex`, the formatter's lexer as a program; `flat`,
the formatter's lexer, parser and flat printer as one program of three modules, two of them
behind views; `tell`, a program and a library behind a view, each built on its own and
linked; and `scratch`, which asks the kernel for memory and gives it back. The machine's model is `v3/models/x86` (its
README).

THE DIRECTORY: the compile system's own files stand here and in `x86/` (the pass); `lib/`
holds the libraries of how values stand in memory; `examples/` one directory a program, with a
README each and a table by kind of task (`examples/README.md`); `test/` the tests. "Files"
below says what each part is and how long it is meant to stay.

No tool reads a `bin` form, and nothing turns a shard definition into intermediate code by
rule. For twenty-seven programs — `greet`, `say`, `show`, `up`, `skip`, `tally`, `under`, `rev`, `thrice`, `nest`, `tree`, `lex`, `flat`, `tell`, `scratch`, and twelve more, `twice`,
`echo`, `shout`, `wrap`, `digits`, `bars`, `flags`, `nums`, `back`, `sift`, `mirror` and `mend`, whose intermediate code and claim were written
by a PRODUCER, a session of a small model handed the
program's meaning and a brief (`PRODUCER.md`) — the proofs and the executable are made by the
program's own BUILD PROGRAM from a claim: no tie of theirs, no layer of their files and no
lemma of their meanings is written by hand ("A program's file, made by its build", "The facts
of a meaning, made by its build"). What is proven is proven for the files below.

## The chain, for one function

The first program (`docs/COMPILE.md` §8), by hand at every level:

| level | the first program |
|---|---|
| meaning | `calls_lo.shard` `calls_f0` … `calls_f5`: functions over words. An integer that fits a word has one representation, so nothing stands between the meaning and the code but the intermediate code |
| intermediate code | `calls_ir.shard` `calls_prog`, by hand |
| instructions | `test/calls/calls_file.shard` `calls_listing`: what the pass answers for the code (`compile`) |
| file | `test/calls/calls_file.shard` `calls_image`: a start-up, then the instructions, assembled; `test/calls/calls_main.shard` writes it |

and the facts between them:

- `calls_ir.shard` `calls_tie0` … `calls_tie5`: the code's answer is the function's value. By
  hand: a rule of the machine for each statement; at a test a case; for a loop induction on
  the function's own measure; and at a call that returns the callee's tie, as it is stated
  and nothing else about the callee (`iends_call`). A function is tied in any program that
  has its callees where its code calls them.
- `test/calls/calls_run.shard` `calls_realizes`: the instructions realize the code's answer —
  an instance of the pass's theorem, every hypothesis closed by computation.
- `test/calls/calls_run.shard` `calls_file_exits`: the file, started with its stack anywhere
  (`stack_ok`) and whatever the kernel would answer a call (`exits`, `v3/models/x86/linux.shard`:
  it writes nothing), exits with 22, the low byte of what `calls_f5` computes of the words the start-up hands over —
  by the link theorem.

For every other program of the tree but `argsum` the ties and the file's theorem are a claim
its build proves (below).

## A program of its arguments

`argsum` is the sum of the decimal numbers given after the name a program is run by
(`argsum_src.shard`): a function over a list of lists of bytes, in word arithmetic. Its file's
theorem (`test/argsum/argsum_run.shard` `argsum_file_exits`) is for every start `stack_ok` allows and
every list of arguments the start's memory holds at the stack pointer (`args_at`,
`v3/models/x86/linux.shard`): the file exits with the low byte of `argsum` of them.

- The start-up pushes nothing and hands the function it calls one word, the address of word 0
  of no data: the stack pointer as the kernel left it.
- The intermediate code (`argsum_ir.shard`) is three functions: the entry loads the count and
  passes over the first address; a loop over the addresses loads each and calls the third; and
  that one reads a string a byte at a time (`ELoad8`) to the 0 after it. It reads through one
  range, from the stack pointer to the top of the stack's range (`args_rs`).
- The tie is from the meaning straight to the code, by induction on the lists
  (`argsum_tie0`, `argsum_tie1`, `argsum_tie2`): there is no low form. What the code may read
  — each address in the range, each string inside it — is what `args_at` states.
- The link theorem for such a file is `start_exits_top`: the function's data range reaches
  from the data's first word to the top of the stack's range, and its answer is asked on a
  memory that is the start's from the stack pointer up, which therefore holds the same
  arguments (`v3/models/x86/args.shard` `args_at_same`).

## A program that writes

`greet` writes "hello, world" and a line's end, in two pieces (`greet_src.shard`). Its meaning
is a function on a WORLD (`v3/os/world`): one caller's conversation with the outside, BEHIND
A VIEW. A World is opaque: a program and every theorem about it know the system calls a World
takes (`sys_write`, `sys_read`, `sys_open`, `sys_exit`), what a World shows — whether its
process still runs, the bytes it has written, what a file holds and what an open descriptor
has yet to give — and the calls' laws, and no more. The platform's `write_all` is an ordinary
function over those calls (`v3/os/write.shard`), and no axiom: it offers what is left until
the kernel has taken it all, and exits with the status 74 where a write fails; what it comes
to is proven from the laws — every byte written where the process still runs after it,
nothing more in a process that has stopped. `greet`'s value is a word, the status its process
exits with, and the World after.

- The intermediate machine has a second run, with what is outside a process (`ir.shard`
  `wrun`): the kernel's answers still to come, the bytes written and the files
  (`models/x86/linux.shard` `Os`). An outside function's answer may change it, or end the
  process, and a run in which a callee ends the process has ended (`Outcome`). No local holds
  the World.
- THE KERNEL is one function outside a module, the system call (`sys.shard` `sys_ext`): its
  arguments are a call's number and the call's three, and its answer is what the model's
  kernel does. The answer's outcome is tied to the view's call at the World of what is
  outside, by the view's laws, and from that there is a rule for a call of each in a
  function's code (`at_sys_write_by`, `at_sys_read_by`, `at_sys_open_by`, `at_sys_exit`). Its
  code is nine instructions that serve every call (`x86/sys.shard`), the only code written by
  hand for a program's dealings with the kernel: it realizes the answer wherever it stands,
  with no word of stack (`sys_ans_realizes`).
- `write_all` IS COMPILED: a loop in the intermediate language over the system call
  (`plat/wa.shard` `wl_code0`), a function of THE PLATFORM'S MODULE (`plat/io_ir.shard`
  `io_prog`, the loop of `read_all` beside it), which stands behind a view (`plat/io/`). The
  view's law is that the loop's code is tied to the library's function; the module's own
  build proves it with no proof written (`plat/io_build.shard`); and what a caller is given
  names no code (`plat/wa.shard` `writes_at`: an outside function that, on bytes mapped to
  read, answers 1, the memory as it was, and the World `write_all` gives).
- The tie is by the rules of a tie (`tie.shard`) and the rule of a call of `write_all`, used
  twice (`plat/wa.shard` `at_put2`): a call that writes, then what follows where the process
  still runs — and where the write stopped the process nothing, the rest of the program
  writing nothing in a process that has stopped. It is CLAIMED, not written
  (`greet_claim.shard`; below): the text stands in a region a run may read, in the two pieces
  the program writes.
- The file: a start-up that pushes the text as two words and hands over the address of the
  first (`greet_claim.shard` `greet_data`, `greet_argd`), the system call's code, the
  platform's module, and `greet`'s module compiled after them, its one outside function
  `write_all` — function 0 of the part at position 1 (`x86/file.shard` `pf_file`, over
  `lnk.shard`; "A file of several modules" below). The text is known byte for byte in a
  memory that holds the two words (`models/x86/bytes.shard` `held_bytes`).
- The theorem (`greet_claim.shard` `greet_file_ends`, CLAIMED and proven by `greet`'s build;
  below): started with its stack anywhere and on EVERY list of the kernel's answers, the file
  ends as `greet`'s value on the World a process starts with says (`models/x86/world.shard`
  `plain_res`) — the text written and status 0; status 74 and the bytes taken before a failed
  write; or ended by the kernel.

### A loop that writes

`say` writes each of its arguments after the name on a line of its own (`say_src.shard`): a
recursion over the arguments on a World, each written by `write_all` and a line's end after
it. Where a write stops the process the arguments after it write nothing, because `write_all`
writes nothing in a process that has stopped: of each function of the meaning that is a fact
its build states and proves ("The facts of a meaning, made by its build").

- The code is four functions (`say_ir.shard`): a string's length, a loop over its bytes; one
  line, which calls the first and then `write_all` twice; the loop over the arguments'
  addresses, which calls the second for each and then itself; and the entry, which reads the
  count the kernel left.
- A tie is stated with one relation (`tie.shard` `ties`, `fn_ties`): the code's outcome is
  the value's — it returned the word, left a memory the function's condition holds of and
  left outside what the World is of; or the process ended in it as a World that has stopped
  says (`models/x86/world.shard` `tied`). `say` stores nothing: its condition is that the
  memory is the one given (`unchanged`). There is a rule for each statement form: a return, a
  local set, a store, a branch each way, a tail call, and a call of a function (`tie_call`)
  or an outside function (`tie_ext`) that is itself tied.
  The last two ask one thing more than a call that returns: where the process stopped in the
  callee, the caller's World is the callee's.
- The loop's tie is by induction on the arguments, for whatever is outside: the line's tie;
  then, where the process still runs, the function's own tail call on what the line left
  outside; and where the line stopped the process, the code's run has ended, and in the
  meaning the arguments after it write nothing. A function that calls nothing outside has
  the same statement, its World the World of what is outside as it was, and is called by
  `tie_call_same`: the first function, whose word is the count as the code keeps it
  (`say_ir.shard` `count_on`; that it is the string's length, and what that gives a write of
  the string, is `lib/len.shard`'s). The four ties are CLAIMED, not written
  (`say_claim.shard`; below).
- The file: a start-up that pushes one word, the byte of a line's end, and hands over the
  address the kernel left the stack pointer at and the address of that word
  (`say_claim.shard` `say_data`, `say_argd`); `write_all`'s lines; and the four functions
  compiled after them. The code reads through one range, from the pushed word to the top of
  the stack's range.
- The theorem (`say_claim.shard` `say_file_ends`, claimed and proven by `say`'s build):
  started with its stack anywhere, with ANY arguments the kernel leaves at the stack pointer
  and on EVERY list of the kernel's answers, the file ends as `say`'s value on the World a
  process starts with says (`models/x86/world.shard` `prog_res`).

### A program whose code stores

`up` writes each argument after the name with every character replaced by the one after it
(`up HAL` writes IBM), one write a character and a line's end after each argument
(`up_src.shard`). The character written is computed, so the code keeps it somewhere: it stores
the character's word in a scratch word of the file's data and writes one byte from there.

- What a function says of the memory it leaves is a CONDITION on it (`tie.shard`): code that
  stores cannot name that memory ahead of its run. `up`'s four functions each say that it is
  the memory given but for the scratch word (`changed_in`). The rule for a store
  (`tie_store`) goes on in the memory with the word stored; the rule for a call
  (`tie_call`) gives what follows ANY memory the callee's condition holds of; a loop, which
  owes a condition on the memory it was entered with and gets from its tail call one on the
  memory it was called with, weakens it (`tie_weaken`).
- What a function reads is stated by REPRESENTATIONS (`rep.shard`): a relation that says
  where a value stands — inside a region [lo, hi) — with the lemmas a match on the value
  gives, in the terms the code computes (`str_load`, `str_cons_test`, `str_cons_tail`,
  `argv_cons_head`, …), and one `_keep` lemma: the value stands in any memory that is the
  first outside a range apart from its region. Here: a character as a word, a string with its
  0, n bytes, a scratch word a function may store in, a list of strings as addresses with a
  count, the kernel's argument block. What a run may read or write is a fact of its range
  list (`readable`, `writable`).
- A tie's proof is then one rule for each statement of the code, a lemma cited for each load
  and test, and a line for each value carried over the store or over a call that stores — on
  the evidence that the scratch word's region is apart from the value's (`cell_apart`). Its
  hypotheses are the regions: the arguments, read; the scratch word, read and written; the
  line's end, read. It proves no arithmetic of its own. No tie of `greet`, `say` or `up` is
  written out: each is a claim whose proof a program makes (below).
- The same rules stand AT A WORLD (`tie_at.shard`; `LAW.md` §6 ruling 33): a tie said for any
  outside whose World is a given one, so that the World after a write or a call is a term
  over the World before it, no premise names an outside, and a callee's tie fits a call by
  matching. Each rule there is made to be applied by name with nothing written — its words
  are settled by its premises in the order they stand — and the lemmas a write asks for are
  each one fact (`rep.shard` `cell_put1_*`, `bytes_put_*`). A call of a function of the
  program has three: of a callee whose condition is that the memory is left as it was and
  whose World is the caller's (`at_call_pure`: all it gives is its word, and nothing is asked
  of a stop — the World at a call is one a process runs in), of one that leaves the memory
  (`at_call_kept`: what follows runs on the memory the call was made on), and of any callee
  (`at_call`: what follows runs on any memory its condition holds of).
- THE WALK (`walk.shard`; `LAW.md` §6 ruling 32) applies those rules: a library that takes a
  goal saying a function's code is tied at a World and advances it by the shape of the code,
  one rule a statement applied by name, every side premise to one bounded search over the
  hypotheses and a kit of lemma names, the facts about memory carried to the memory after a
  store or a call — and hands back what it could not close, with where in the code it
  stands. A hypothesis or a lemma is tried on a goal only where the two conclude the same
  thing by the constant at their head (for an equation, at the head of its left side too),
  so a kit's lemma is stated at the head its goal has: the facts about `changed_in`, the
  word a tie's condition is written in, are stated in it (`tie_at.shard` `changed_refl`,
  `changed_put64`, `changed_gives`) though it unfolds to the model's `same_outside`. A form
  with more than one rule takes the first whose premises close. The meaning is put in normal
  form once, by the equations of the program's functions and the one that takes a value
  written as a pair apart (`pair_world`). It is a program on the toolchain's view
  (`docs/META.md`), not a proof: K checks what it fills a goal with.
- The ties of `greet`, `say` and `up` are stated at a World with NO proof
  (`greet_claim.shard`, `say_claim.shard`, `up_claim.shard`: each `auto`, with the list it
  is split on and the ties it cites), and each program's own build program
  (`greet_build.shard`, `say_build.shard`, `up_build.shard`) builds its claim as a module
  in memory, answering each `auto` with what the walk filled, the file's theorem the last
  (`test/claim_build.sh`: K accepts each tie and that each file ends as its program says).
  The building is a library's (`claim_build.shard`); a build program is its `main` and what
  it says of its program, the kit — for `up` 28 lemma names, 4 lemmas that carry a fact to
  another memory and 5 source functions; for `say` 21 names and 4 functions, for `greet` 4
  and 1, neither with a fact to carry: no function of theirs stores; the rule of the one
  outside function — and nothing about a statement of the code. The tree holds the claims
  and, beside each, the proofs its build FOUND, kept as an `auto`'s are and run again by
  every build ("The proofs a build keeps" below; `LAW.md` §6, 62). No plain load accepts
  these programs' theorems — they are pending there: a kept proof is run by the claim's own
  build — and their proofs are checked where their builds run, on the native engine; the
  libraries they rest on are checked on both
  engines (`compile/test/compile_file_test.sh`, `compile_greet_test.sh`,
  `compile_say_test.sh`, `compile_up_test.sh`). That K accepted is the build program's
  report: the level a project chooses (`LAW.md` §6 ruling 35).
- One write a character is the meaning's, not only the code's: a World has how each write
  went, so a function that offered an argument's characters in one call is another function
  of its World.
- The file: a start-up that pushes two words — a line's end, and a word of 0 that is the
  scratch word — and hands over three addresses (`up_claim.shard` `up_data`, `up_argd`);
  `write_all`'s lines; the four functions compiled after them.
- The theorem (`up_claim.shard` `up_file_ends`, claimed and proven by `up`'s build): started
  with its stack anywhere, with ANY arguments and on EVERY list of the kernel's answers, the
  file ends as `up`'s value on the World a process starts with says. The regions the tie
  asks for are there the start-up's layout; the tie's condition on the memory left is not
  asked for by a file's end.

### A program's file, made by its build

Until a file's layer was a library, each of these programs had some four hundred lines by
hand between its ties and its executable: the file as definitions with its facts, the glue
to the module's and the link's theorems, and the derivation of what the entry's tie assumes
from what the start-up leaves. The first two differed between programs in three values and
in names; the third in which few steps it took. Now a program states its file in one line.

- THE FILE IS A FUNCTION (`x86/file.shard`) of what a program says of its start — the data
  words the start-up pushes, the count of words it leaves as a room, and the addresses it
  hands the entry (`x86/startup.shard` `Arg`) —, of what stands before its module, of its
  module, its imports and the entry's index: the system call's code and each library's
  module stand after the start-up, the program's module after them, and
  `(pf_file DATA ROOM ARGD LNK PROG IMPORTS I)` is the executable's bytes. What the file
  function ANSWERS is `(pf_out …)` on the same seven: those bytes where its check of the
  assembled file passes, and nothing otherwise (`pf_ok`: the pass answers, the assembler
  answers, the table of the loaded instructions is the table of the parts and the listing,
  every row lies in the code's range, every listing stands in the table, the image ends
  inside the range — fourteen facts as one computation). `file_ends_as` says that WHATEVER
  BYTES THE FILE FUNCTION ANSWERS are a file that ends as a function of the arguments and a
  World says, for every stack `stack_ok` allows, any arguments the kernel left and every
  list of its answers (`file_runs_deep` is that of given bytes); `file_ends_plain` says the
  same of a program that takes no argument, asking nothing of the stack above the pointer.
  Of a code for which the function answers nothing the statement says nothing, and a build
  writes no file of it.
- ONE THEOREM gives either (`file_ends_core`; `file_ends_intro`, `file_ends_plain_intro`)
  from which function the entry is and the entry's
  tie in ANY memory the start-up leaves — one that holds the data words at their base, with
  the room above them, of which nothing is said, and the arguments above that —, to the status and the World the meaning gives of that start:
  a status may be one whatever the program is handed, or differ with it (`fn_gives_word`
  lets a tie say a closed word where the meaning gives one). The memory condition of that tie
  is not the file's business (`fn_gives_at`: under some condition). THE FACTS OF THE
  ASSEMBLED FILE — the pass's answer, the assembler's bytes, the layout, the table's end:
  closed computations once the program is known — ARE NO PREMISE OF IT. They are the check
  the file function makes, the statement is of what it answers, and that the check passed
  gives the facts (`pf_out_some`, `pf_ok_facts`; `file_runs_deep_facts` is the theorem from
  the facts): K evaluates nothing of a file to prove its theorem, whatever the file's size
  (`docs/LAW.md` §6 ruling 55).
- WHAT THE START HANDS OVER is turned into what the entry's tie assumes by lemmas
  (`start_rep.shard`), one for each kind of thing — n bytes of a data word as `bytes_rep`,
  the argument block as `args_rep`, a scratch word as `cell_rep`, several words as a buffer,
  `buf_rep` — and for each fact a tie
  asks of a region: readable, writable, under the top, apart from another. Their premises
  are facts of the theorem's context or closed computations. WHICH lemmas, and which
  premises of a tie are representations, a program's KIT says (`start_kit.shard`: a piece for
  the words, a piece for a buffer, joined by the build program): the step that proves the
  file's theorem names none ("The compile system and its libraries" below).
- A PROGRAM'S CLAIM ends with its start and its file's theorem, written by whoever writes
  the code:

      (fn say_data () (List (BitVec 64)) (list (w64 10)))
      (fn say_argd () (List Arg) (list (AAddr 1) (AAddr 0)))
      (theorem say_file_ends ()
        (file_ends_as say_data 0 say_argd io_lnk say_prog (list (Prod.mk 1 0)) 3 say)
        (auto walk (file) (uses say_at_tie3)))

- THE BUILD PROVES IT (`file_walk.shard`): the library's theorem is applied; the entry's tie
  named after `uses` is applied to its last premise, and the tie's own premises are solved
  together by the walk's search over the context and the lemmas the kit named — the
  representations it named first, so that a region is settled before its facts are asked —; the
  word the tie is stated with is then shown to be the status the meaning gives — by
  computation where the tie says it as the meaning does, by the fact the build made of the
  meaning where it says a closed word —; and which function the entry is, by computation. For `greet`, `say`,
  `up`, `twice` and `echo` the search takes 18 to 45 steps of a budget of 3,000 and no
  arithmetic step.
- THE BUILD WRITES THE FILE (`claim_build.shard`, `--write PATH`). The file function's term
  is taken from the statement K accepted; what it answers is read off the term's normal
  form — `some` of the bytes, a list cell at a time — by the elaborator's reduction, which
  nothing trusts; K IS THEN ASKED that the term is `some` of that list of numbers — a
  theorem by `rfl` in a module made in memory, for which K runs the file function's check —
  and the file is written after K's accept and not otherwise. So the bytes on the disk are
  the list K holds the file function to answer, which the file's theorem is of: no
  evaluator and no second statement of the program stands between the theorem and the
  executable. THAT IS SO OF A FILE OF UP TO SOME EIGHT THOUSAND BYTES. K's evaluation of a
  list nests as deep as the list is long, to a depth of 8192, and a list that long cannot
  be written out to it either: of a longer file the reduction gives out. THE EVALUATOR IS
  ASKED TOO, of every file: the build adds the term to its module as a function of no
  argument and asks the toolchain's evaluator for its value (the view's `program_value`:
  `ev` on what the function reaches, no effect performed). Where K read the bytes the two
  are compared, and a difference writes nothing — one of them is wrong. Where K's
  reduction gave out THE BYTES ARE THE EVALUATOR'S, the file is written of them, and the
  build says so in a line of its own: K holds the theorem, of whatever bytes the file
  function answers, and was not asked what they are; that the evaluator computed the
  function is then believed (`docs/LAW.md` §4 and §6 ruling 55). The lexer's file is the
  one written so.
- What it covers: a program whose module's one outside function is `write_all` and whose
  entry is handed addresses of the start's words.

### The facts of a meaning, made by its build

A tie's rules ask one thing of the MEANING wherever a process may have stopped — at a write,
at a call: that what the meaning does after that point leaves the World as it is. And a
file's theorem asks the status the meaning gives, which an entry's tie may say as one closed
word. Each is a fact of a function of the
meaning, and of a function that calls itself it wants an induction of its own: K does not see
through a recursion. No file holds these facts. A program's build states them and proves them
(`stop_walk.shard`, called by `claim_build.shard`), from the functions its kit already names:

- WHAT IS STATED, of a function `F` that takes one World and gives one: over anything that is
  a World `w` of a process that has stopped, `F` gives `w` —

      (forall (… x w) (-> (= x w) (= (runs (World.life w)) false) (= (F … x …) w)))

  the form in which the fact composes (`v3/os/write.shard` `write_all_dead` is the outside
  write's): of two functions after a stop the outer is this, its premise the inner, and
  where `x` is `w` the premise is `rfl`. One form a function is enough. And of a function
  that gives a word and a World, each equation's right side a pair written out with the same
  closed word: `(= (Prod.fst (F …)) WORD)`.
- HOW: the function's type and its equations are read from the session (`F.eq_N` are
  theorems there). The argument some equation has a pattern for is the one the function
  matches on: the fact is split on it — by induction where a right side names `F`, by cases
  else — with every other argument under the `forall`, so that an induction's hypothesis is
  of any of them. In each case the meaning is put in normal form by the program's equations
  and the walk's search closes it over the hypotheses, the facts made before — a function's
  fact is stated after those of the functions it calls, in whatever order the kit names them
  — and the kit.
- WHERE: the theorems are read into the module the build makes of the claim, where the
  claim's first theorem stands, each with the proof `auto` and the hint `(stops)`; each is a
  question as a tie is, K decides it, and the build prints each as it states it (`fact: …`).
  For the twenty-four programs: 75 facts, each accepted on the laws of the kernel's view alone.
- A FUNCTION THAT TESTS, AND ONE THAT COUNTS. A test in a right side — an `if` over a
  proposition — asks the fact of each side (`v3/os/world` `stop_if`, `stop_dif`). A
  function with no pattern that calls itself does so under a measure, which is read from the
  obligation its definition was accepted with (`F.dec_1`, over the arguments packed as one):
  the fact is by induction on the argument the measure counts on — the one it speaks of
  that the function's call of itself changes —, with the arguments it speaks of that stay
  for parameters beside it; inside the induction the function is opened once — at the
  arguments the statement applies it to, at every place it does —, and the call
  that goes round is the hypothesis', its descent a lemma of the library's (`num.shard`
  `…_falls`, `models/x86/word.shard` `count_descends`) from what the test's side assumed.
  The one equation of such a function REWRITES ITS OWN RESULT, so the normal form takes none
  of them (`walk.shard` `tw_self`): with it a build did not end.
- WHAT IT DOES NOT COVER, and what then: a function that matches on more than one argument,
  or on one that is not a list, or whose measure is of several parts or counts on two
  arguments, has no fact stated and a line says why (a status that is not one closed word
  is passed over with no line: nothing is wanted of it); one that does something in a stopped
  process has its fact stated and its question
  left (`NO FACT MADE`, the record pending with the cause `no_fact_made`), with what is open
  shown. The build goes on either way — the facts are a means, and K accepts a tie or it does
  not: a tie that wants a fact nobody made stays open. The two ways round are the walk's own:
  a lemma the kit names is used whoever proved it, and a claim may state a fact itself with
  the hint `(stops)` (`test/stop_facts.sh` holds each of these of shapes no program has).

### The proofs a build keeps

What a walk finds is KEPT, as the proof of an `auto` is (`docs/LAW.md` §3 rule 14 and §6,
62): beside each claim stands a file of its proofs, `NAME_claim.kept.auto.shard`, and beside
a view's implementation `DIR/DIR.kept.auto.shard`. A build REPLAYS them: K checks every one,
and nothing is searched.

- THE FORM is the sidecar's own (`docs/LANGUAGE.md`, "`auto`, the engine and sidecars"; the
  view's `sidecar_read` and `sidecar_text`): an entry a question,
  `(proof-for NAME (req S D P E) (by (exact TERM)))` — the question's key, and the term the
  walk filled, written as source under the theorem's own hypotheses (the view's
  `term_source`: the tree that reads back as the term). The file is NOT the claim's sidecar
  by its name. The stock loader reads `FILE.auto.shard` for `FILE.shard`, and a kept proof
  cites the facts the build states of the meaning ("The facts of a meaning" above), which
  stand in no file: a plain load of the claim would turn its ties from pending into a read
  error. So a claim's kept proofs are run by its own build alone, and a plain load of a
  claim says what it said before: every theorem pending.
- A RUN ANSWERS A QUESTION ONE OF THREE WAYS (`claim_build.shard`, "the proofs kept for a
  module"; the flag stands before `--write`):
  - with no flag it REPLAYS. The entry whose key is the question's (`proving_key`) is run
    on the goal as a sidecar's script is (`theorem_by`), and the line is `question N:
    replayed from its kept proof`. Nothing is searched and no file of kept proofs is
    written. A question with no such entry is left `PENDING … kept_missing`, one whose
    entry does not close its goal `PENDING … kept_refused`, and the build fails as it does
    for any question left;
  - `--find`: the walk answers and the state it filled goes to K, as every run went before
    proofs were kept; the kept file is neither read nor written. It is the check that the
    walk still FINDS a claim's proofs (`V3_CLAIM_WAY=find test/claim_build.sh`), what the
    tests of the walk itself run (`test/tie_shapes.sh`, `test/stop_facts.sh`, the seam
    test's faults) and what `v3/search/test/cost.sh` costs;
  - `--fill`: an entry that fits and closes its goal is replayed. Where none has the
    question's key, THE ENTRY KEPT FOR THE SAME STATEMENT UNDER ANOTHER KEY is run on the
    goal first, and where it closes it that proof is this run's entry, under the present
    key and with its text as it was — a RE-KEY, the line `question N: its kept proof
    stands under the present key`, nothing searched (`cb_rekey`). The rest are found, and
    what is found is answered AS ITS TEXT — written by `term_source`, run by `theorem_by`
    —, so that an entry is what K accepted of that text; the module's file is then
    written whole, this run's entries and no others. A proof the walk found whose text
    does not run is left `PENDING … found_not_kept`. Only a run asked to fill tries an
    entry under another key; a build finds a kept proof by its whole key or leaves the
    question (`test/claim_build.sh`, (3b) (e) and (f)).

  A fact of the meaning (`(stops)`) is no question of the source: it is made and proven at
  every run, whatever the way.
- FILLING IS DELIBERATE (the owner's steer, the same ruling): no build, no test and no job of
  CI writes a kept file. `v3/compile/fill.sh TARGET…` does — a view's directory by its own
  build program, a program by its row of `test/claim_build.sh` —, and a run asked to fill
  writes the ONE file of the module it is given: a link's session replays the kept proofs
  of every directory it checks and fills none. Whoever changes a claim, its code or a lemma
  a kept proof cites runs it and commits the file with the change; CI replays, and a proof
  that is missing or no longer runs fails there. `--kept FILE` says where a run's kept file
  stands where that is not beside its source: a test's. The sweep holds this on one
  program, `own` (`test/claim_build.sh`, (3b)): with nothing kept a build searches for
  nothing, writes nothing and fails.
- WHEN AN ENTRY STANDS. Its key is the question's: the statement, every declaration of the
  load the statement reaches, the axioms the claim's file trusts, the Init export
  (`docs/LANGUAGE.md`, an `auto`'s key). A change of any of those leaves the entry unread
  by a build (`kept_missing`), and `fill.sh` on the module re-keys it where its proof still
  closes the goal. What a file can merely SEE is no part of the key: a view in the claim's
  closure that gains a function stales nothing. The key does not cover what the PROOF
  cites: a kit's lemma restated leaves the key and breaks the script (`kept_refused`). A
  change of the walk, of its prover or of the search stales nothing.
- WHAT IS BELIEVED: nothing more than before. The session that writes an executable runs
  every kept proof of the claim and of each view's directory it links, and K checks each
  there (`docs/LAW.md` §6, 40): a kept file is read by the elaborator, which nothing trusts.
- NOT HERE: a kept proof with anything SHARED — its text is the whole term, each repeated
  part written out, fifteen to twenty-seven times what the term is with its distinct parts
  once —; a claim's text with SHORT names — a claim is read as a module in memory, which has
  no scope for the writer, so every constant is named in full, about twice the bytes of the
  same proof in a directory's file —; the steps a walk took as a script; and a plain load
  that runs a claim's kept proofs.
- WHAT IT COSTS, on the development machine. In the tree: 38 files, 249 proofs, 31 MB of
  text — the lexer program's 6 MB, the lexer's module's 6 and the parser's module's 10 —,
  about 1 MB compressed. A REPLAY runs an
  entry in about 3 seconds a megabyte of its text: the lexer program's build replays its
  fourteen proofs and those of the four modules under it, links and writes its file in
  five minutes and a half, where the search of its own took near five and the lexer's
  module's eight, and holds 12 GB at most — an entry's
  text is elaborated whole. A FILL pays the search and then the writing, some 15 to 20
  seconds a megabyte: the parser's takes twice the time of its search and holds 10.5 GB
  where the search held 3.9.

### A test on data, and a count

A walk settles a branch of the code by a lemma of the kit that gives the comparison's answer
from the SHAPE of the data — an empty string's first byte is below 1 — and so ties code only
to a meaning whose every choice is a match on a list. Two things most programs do are outside
that, and are the walk's since `skip` and `tally`:

- A TEST NOTHING SETTLES IS WALKED BOTH WAYS. Where neither rule of a branch closes its test
  at any depth, the rule `tie_at.shard` `at_if` is applied: each side tied under what the
  comparison answered, `(= (icmp cc x y) true)` or `false`. In each side the MEANING'S OWN
  TEST is settled from that answer: each `if` in the goal's World over a proposition C — the
  meaning's functions are in normal form, so its test shows — has C or its denial proven by
  the one search, from the lemmas that read a comparison back (`num.shard` `test_…`: what
  `icmp` answered says of the numbers the two words stand for), whose premises the
  hypotheses and the kit close (`rep.shard` `str_cons_val`: the byte read stands for the
  string's first character); the `if` is rewritten to its side, and the proof of C stays
  among the hypotheses for what follows. It is the code that is followed, so a function may
  hold more than one test, and a test of the code the meaning does not make is two sides
  that end alike. `skip_line` tests whether an argument begins with a dash.
- THE CODE'S TEST IS ANY OF THE FOUR COMPARISONS of two words: below, not below, the same,
  not the same (`ir.shard` `ICmp`). Each is tied as any is and read back by its lemmas
  (`num.shard`), and the lowering has the jump for each (`x86/pass.shard` `jcc_not`): the
  jump over the first branch is taken exactly where the comparison does not hold
  (`x86/stmt_if.shard` `jcc_not_ok`, from what a comparison leaves in the flags —
  `models/x86/laws.shard` `cmp_e`, `cmp_ne` for the two of the same). `skip` asks "is the
  byte 45" by `CEq`.
- A LOOP THAT COUNTS IS TIED BY INDUCTION ON ITS COUNT. A meaning's function that calls
  itself under a measure is tied with the hint `(count X)`, X the local it counts on: the
  measure is read from the function (as its fact's is, above), the function opened once
  inside the induction so that its test shows — each counted function of the meaning at the
  arguments the tie applies it to, at EVERY place it does (a tie's word and its condition may
  both name its value), the calls its own body makes left closed —, the code's test walked
  both ways, and the
  tail call that goes round closed by the induction's hypothesis. The rule of a tail call
  (`at_tail`) states that the callee's World is the caller's BEFORE it asks for the callee's
  tie: the walk reads the World off the meaning, so the hypothesis is asked for at the count
  the meaning goes on with, not at one guessed from the code.
- A WORD STANDS FOR A NUMBER. A meaning may count on a machine word — then it says what the
  machine does, wrap and all, and nothing more is asked — or on a natural number. For that a
  tie's hypothesis says of a word x and a number n `(= (w64_val x) n)`, and the library
  carries it through what the code computes (`num.shard` `num_…`: one less, a literal added
  or taken, a sum, a difference). A sum is the meaning's only where it stays below 2^64:
  the premise is closed by linear arithmetic over the goal's hypotheses — the tie's own, the
  tests passed on the way, the range of each word they speak of — so a loop up to a bound
  needs none stated, and a sum of two numbers the tie knows nothing of takes its bound as a
  HYPOTHESIS OF THE CLAIM. A program whose tie has one has a file theorem that is
  conditional on it; none of the tree's has. Where a search asks what a word stands for, a
  fact is asked before `rfl`, which would answer with the word's number as written
  (`tw_asks`).
- THE STOP PREMISE is solved as deep as the meaning goes — a chain of the made facts, one a
  function, with no choice in it — and not to the depth of the other premises: five writes
  in a row were one too many before.
- What is held: `test/tie_shapes.sh`, on shapes no program has — the three kinds of count,
  the same code tied to a meaning in words and to one in numbers, a count and a test asked
  by the comparisons for the same and for not the same, a sum with its bound and, left open
  as it must be, without it.

### A list a function makes, in a buffer its caller gives

Every program above reads values the kernel left in memory, or its file holds. Here is how a
value that code MAKES stands (`fill.shard`): a list of bytes, stored one after another from
an address the caller hands over. It is the form of C's — a caller-given buffer, the answer
the address after the last byte — and no program of the tree is built on it yet: it is held
by ties of code in four shapes (`test/tie_shapes.sh`).

- A function that fills is handed a word d inside a region [lo, hi) it may write. Its tie
  says three things and nothing else of the memory it leaves: its WORD is `(end_of d l)`, the
  address after the bytes of the list l its meaning makes; its CONDITION is
  `(wrote m lo hi d l)` — the memory given but for [d, hi), the bytes of l from d, all inside
  the region —; and it asks of its caller `(room lo hi d s)`, room from d for a byte of each
  element of a list s: the list it reads, where it stores at most a byte for each.
- The condition is stated FROM d ON, with no word for what stands before d. A function that
  stores a byte and goes on at the next address gets from its tail call the bytes of the
  rest from d + 1, and one lemma makes of that its own condition (`wrote_cons`: the byte at d
  is the stored word's lowest; the memory before d is as it was). No list is joined to
  another and nothing is said of a prefix, so the tie is by plain induction on the list
  read.
- `end_of` is a function BY RECURSION ON THE LIST, one address further an element. A kit
  names it among the source's functions, so the walk's normal form of the meaning steps the
  tie's word as the code steps its local: where the meaning makes `(cons c …)` the word
  becomes `(end_of (w64_add d (w64 1)) …)`, the very word the tail call's tie has, and where
  it makes nothing the word is d. No arithmetic on a length is asked of the walk. A
  meaning's own test — a character kept or passed over — stands inside the word and the
  condition and is settled from the code's test as one in a World is.
- `room` says nothing of a memory, so nothing carries it over a store; its lemmas are the
  store's permission (`room_store`), the room left after a byte (`room_tail`) and after an
  element that stores none (`room_skip`), and that the word stored — and all of the buffer
  from d on — is apart from every region apart from the buffer's (`room_apart`,
  `room_apart_on`): what carries a string over the store and over a call that fills.
- A CALLER that writes the bytes out takes their count as the difference of the two words:
  the three facts a write asks for are lemmas of `wrote` in that form (`wrote_put_map`,
  `wrote_put_top`, `wrote_put_bytes`); what it knew of other regions is carried over the
  call by `wrote_same`, and the condition it leaves — the memory given but for the buffer —
  is `wrote_changed`.
- THE STORE IS OF A WORD, a shortcut with a name: the intermediate language has no store of
  one byte, so the byte wanted is the stored word's lowest and the seven above it fall on
  addresses the next stores write again, or after the list — and `room` keeps eight bytes
  past the last. With a store of a byte the eight go, in `room`'s body and in the proof of
  `wrote_cons`; no statement of `fill.shard` and no claim over it changes its form.
- WHERE ROOM COMES FROM is the program's to show, as in C: nothing makes a buffer fit an
  argument of any length. A PROGRAM TESTS THE LENGTH against the buffer's size, and its
  meaning says what is done either way. `under` is the first (`under_src.shard`,
  `under_ir.shard`, `under_claim.shard`, `under_build.shard`; by hand): each argument on a
  line with an underscore for each dash — the line made in a buffer and written in ONE
  write where the argument is shorter than 64 characters, a character a write where it is
  not; the bytes are the same either way, and which writes are made is the meaning's.
  What it took:
  - a BUFFER as a representation (`rep.shard` `buf_rep lo hi d j`: j words from the word d,
    in the region), which a start hands over as j of the data's words, with the region's
    facts (`start_rep.shard` `start_buf…`; the file's step settles a buffer's region before
    its facts, as it does a scratch word's);
  - room FROM A LENGTH: `room_fits`, and `room_fits1` for a list and one byte after it — a
    buffer of j words has room for a list of at most 8 j - 8 bytes, the premise about the
    length a comparison of numbers that the walk closes from what the code's test left
    among the hypotheses. The code's test is of the word a loop counted
    (`say_ir.shard`'s function 0) and settles the meaning's `(< (List.length s) 64)` as a
    test of a count does;
  - a tie that is to have its room SHOWN states the room BEFORE the string's
    representation: the walk settles the last premise first, and the room's lemma can do
    nothing with a string not yet named;
  - one region for all a program writes: the function that writes a character a call keeps
    it in the buffer's first word, a scratch word (`buf_cell`), and says as every other
    function does that the memory left is the one given but for the buffer
    (`changed_put64_in`). Two regions written by one program would want a condition on
    two, which no rule here has.
  Its file is 1914 bytes: a start that pushes a line's end and leaves the buffer's nine
  words as a room, the system call's code and the platform's module, six functions. On the processor an argument of 63 characters is one
  write and one of 64 is 65.
- A PRODUCER'S PROGRAM ON A BUFFER: `nums` (`nums_src.shard`, the meaning it was handed;
  `nums_ir.shard`, `nums_claim.shard`, `nums_build.shard`, its own). Of each argument its
  digits on a line — made in the buffer and written in one write where the argument is
  shorter than 24 characters, a question mark on a line where it is not. Three of its
  functions are `under`'s — the length, the loop over the arguments, the entry —; what is
  not: the list drops what it does not keep (`room_skip`) and ends in a byte the string
  has not, the bound is another, and the long argument is answered from a data word of
  two bytes with no store. A session
  of a small model, handed the brief, the check and no word on how many functions, how
  large a buffer or which data words, wrote five functions, a buffer of FOUR words — the
  least `room_fits1` takes for 24: 23 + 9 = 32 —, a start of the mark's word and the
  buffer, and the five ties with the file's theorem; all proven at its second turn of the
  check, the first lost to a kit copied from `under`'s, which names no lemma for an element
  dropped. No lemma was added and no rule changed. Its file is 1646 bytes; on the
  processor an argument of 23 digits is one write of 24 bytes, and one of 24 characters
  the mark's two.
- What is held (`test/tie_shapes.sh`): a string copied, copied with each character changed
  and copied without its dashes are each tied with NO PROOF WRITTEN, and so is a caller that
  has the copy made and writes it in one write; the copy with no room promised stays open
  at its store, and the copy said to leave other bytes than it stores at what its tail
  call's condition is to give. The walk was not changed for any of it. The library's
  nineteen lemmas are checked on both engines (`compile/test/compile_up_test.sh`).
- WHAT A PRODUCER MADE OF IT (`fills_src.shard`, the meaning it was handed; `fills_ir.shard`,
  `fills_claim.shard`, `fills_build.shard`, its own; `test/claim_build.sh` holds them). Five
  functions no example has: the digits of a string — a test either side of a range —, a
  string with an underscore for each dash — a byte stored that is not the one read —, a
  string with a line's end after it, and two that have one of those lists made and write
  it in one write. A session of a small model, handed the brief and the check, had three
  proven at its second turn (the first lost to a parenthesis) and left two, saying which
  fact was missing and writing no proof of it: the line's end is a byte MORE than the string
  has characters, stored and then answered with no call after it. That took one lemma more
  here, proven by hand in a line from `wrote_cons` — `wrote_step`, the same of one memory —
  and a sentence of the brief: room is stated for a list AS LONG AS WHAT THE CODE STORES,
  `(room blo bhi d (List.append s (cons 10 nil)))`, and the room's lemmas meet it as they
  are, the list joined standing as a `cons` wherever the string does. A second session,
  handed the brief so changed, restated the room in the two ties, named the lemma in the
  kit, and all five were proven at its first turn. Not taken: that the eight bytes kept
  past the last would have held the line's end — they are the word store's, and go with it.

### A producer of claims

The ties of `greet`, `say` and `up` are proven from a claim, but the claim — the intermediate
code, the statement of each tie, the kit — was written by the same hand as the lemmas. For
`twice` (each argument written twice, then a line's end) and `echo` (the arguments with a
space between each two and one line's end) it was not; for `shout` (each argument, then
a mark and a line's end in one write) neither was the start of its file; and `wrap` (each
argument in square brackets on a line) was produced from a meaning that is functions alone.

- A producer is handed a program's MEANING (`twice_src.shard`, `echo_src.shard`,
  `shout_src.shard`, `wrap_src.shard`) and writes three files: the code (`NAME_ir.shard`), the claim
  (`NAME_claim.shard`) — the ties, the start and the file's theorem — and the build program
  with its kit (`NAME_build.shard`). It writes no proof: every proof in a claim is `auto`, and
  the build makes it or leaves a goal open.
- What a producer is told is one document, `PRODUCER.md`: the intermediate language; the
  idioms the representations' lemmas are stated in — the code must compute a list's rest as
  `q + 8` and `n - 1` for `argv_cons_tail` to say anything of it —; the form of a claim and
  the hints after `auto`; which lemmas a kit names — none of the meaning —; and how to read
  the check.
- The check (`claim_check.sh NAME`) builds the build program and runs it on the claim, a
  minute or two a turn: each question filled and K's record of each theorem, or the goals
  left open with the rule and the premise each is under; where the claim states the file's
  theorem, the executable is written beside the check's other output. It loads the build
  program checked against the view, as the gate `test/claim_build.sh` does — a kit that
  does not type is refused with the type expected and the type found —; the gate holds
  more: the names of the ties and facts, the file's bytes, the cases on the model and on
  the processor.
- The files of `twice` and `echo` in the tree were each written by one session of a small
  model (Claude Haiku) given that document and the check, with at most ten turns of the
  check: `twice`, four functions, was proven at the first turn; `echo`, at the fourth,
  three turns lost to an unclosed parenthesis (the check now names the line). `echo` has no
  example to copy: the session chose seven functions — a string's length, a string written,
  a space, a line's end, the loop, the first argument, the entry — where an earlier session
  on the same meaning chose five, and so had the agent that wrote the brief; each choice is
  proven. In that earlier session one design was wrong — a list's count tested a second time
  in one function — and the model changed it on reading the goal the walk left open. The
  start and the file's theorem of the two were added by the hand that wrote the file's
  library.
- `shout` is a producer's from its meaning to its executable: one session of the same small
  model, handed the brief with its section on a file's start, wrote the code, the claim, the
  start and the file's theorem, and the check proved the four ties and the file's theorem
  and wrote the file at its first turn. Its start is one no example has: the two bytes it
  writes in one call, a mark and a line's end, as one data word, the first byte the lowest
  (`shout_claim.shard` `shout_data`). What the session found unclear in the brief — that
  case, and a kit's list against the examples' — is in the brief now.
- `wrap` is the first produced with nothing proven of its meaning by anyone: the session was
  handed three functions and the brief, whose kit rule had lost its sentence on the
  meaning's lemmas. Its build stated and proved the three facts the proofs want, and the four
  ties and the file's theorem were filled at the first turn of the check that got past the
  count of parentheses (two turns went to that). It was the first with two
  data words of different lengths — a bracket, and a bracket with a line's end — and three
  writes a line, the first before the argument.
- `digits` (each argument that begins with a digit, on a line) and `bars` (for each argument
  a row of as many stars as it has bytes) were produced after the walk learned to follow a
  test both ways and to tie a count, from the brief with its two sections on them and the
  examples `skip` and `tally`; neither meaning had been run through a build before. Each is
  one session of the same small model. `digits` was proven at the first turn of the check:
  its session made its files from `skip`'s and changed the function that tests — two tests
  of the byte one after the other, `(< c 48)` and `(< c 58)`, where `skip` asks for one
  number. `bars` was proven at the second turn, the first lost to a count of
  parentheses: four functions in an order of its own, the loop that counts called — not as a
  tail call — from the loop over the arguments, with the length a third function counted
  for its number (`lib/len.shard` `count_on_len`, which the session found for its kit).
- `flags` (of each argument that begins with a dash, what follows the dash, on a line) was
  produced after the lowering was given the jumps for the same and for not the same, from
  the brief as it then stood and a meaning no build had run: one session of the same small
  model, proven to its file at the second turn of the check, the first lost to a count of
  parentheses. Its session kept five of `skip`'s six functions and wrote the one that
  tests: the dash asked by `CEq`, then the string's address one further and a call — not a
  tail call — of the function that writes a string and a line's end, on the REST of the
  string (`rep.shard` `str_cons_tail`), an arrangement no example has.
- What this does not show. The eight programs are of the examples' kind, loops over arguments
  that write; `shout` and `wrap` are near copies of `say`, `digits` of `skip`, `flags` all
  but one function of `skip`, `nums` three of its five functions `under`'s, and one session is one run. The meanings were written first. The code is
  whatever was proven, not the least: `echo`'s seven functions hold two with the same body. And
  the walk proves ties of the kinds its examples show — not a test of a meaning that is not a
  comparison of numbers, a count on two arguments, a product, or a store of a byte.

### A region with a mark, and a value of linked parts

`fill.shard` makes a list of bytes where its caller says. `region.shard` is the first library
in which code ALLOTS: a region is a stretch of memory whose first word holds a mark, the
address of its first free byte; a function that builds a value loads the mark, stores the
value's words from it and stores the mark moved on. Nothing is given back singly: what is under
the mark stays, and the region's holder moves the mark back when all in it is dead (design:
`arc-2026-11-20/region_page.md`; `docs/LAW.md` §6 rulings 24 and 37 — a library a lowering may
choose, not how shard is compiled).

- THE FIRST VALUE BUILT SO is a list of strings as a CHAIN: cells of two words, a string's
  address and the next cell's, 0 where the list ends. The address of what a function builds
  is a function of the mark and of the list (`pushed`, `marked`), as `end_of` is of a list's
  bytes, so a tie's word is a term a walk computes and matches.
- A FUNCTION THAT BUILDS takes room for a cell of each string, the region with its mark, the
  chain so far under the mark and the list, in that order; the accumulator of its meaning
  and the mark are quantified with the words that change. Its condition (`chained`) is that
  the region holds the list as a chain at the word it answers. ROOM is shown once, by the
  function that tested how many strings there are (`chain_room_fits`).
- `rev` (`rev_src.shard`, by hand) is the program: its arguments the last first, turned over
  by a chain built in a region of 31 of the file's data words and then followed. Seven
  functions and the file's theorem, no proof written, proven at the first turn of the check.
  Its file is 1733 bytes; on the processor fifteen arguments come out turned over, and
  sixteen give the status 75 and nothing written, as its file's theorem says.
- NOT ENOUGH ROOM IS THE FILE'S THEOREM'S TO SAY, NOT THE SOURCE'S. `rev`'s meaning says
  nothing of memory. Its code tests at the entry, before anything is done, whether the region
  has room for a cell of each argument, and ends with the status 75 where it has not; the
  theorem is of the meaning WRAPPED (`short.shard`):
  `(file_ends_as … (or_short rev_need 16 (w64 75) rev))` — where what the code needs of the
  arguments (`rev_ir.shard` `rev_need`, a cell of each after the name) is under 16 the file
  ends as `rev` says, else with 75 and the World as it was. So the theorem says exactly which
  inputs are refused. The entry's tie is stated to that meaning's status and World; the walk
  follows the code's test both ways and settles the wrapper's from it, as it does a test in a
  meaning. For this the file's theorem was widened, for any program (`x86/file.shard`): it
  took ONE status of a program whatever its arguments; it now takes the entry's tie to the
  status the meaning gives of the start's arguments and World (`file_ends_intro`,
  `fn_gives_word`).
- WHAT THE WALK NEEDED, neither change naming a region (`walk.shard`):
  - A STATEMENT'S WORDS ARE READ OFF THE ENVIRONMENT. A rule's premise that asks what an
    expression of locals and numerals is was answered with a lookup in the whole
    environment, so a store's memory held the environment twice and a term doubled at each
    statement. The word is now read from the environment's term and `rfl` only checks.
  - STORES ARE MATCHED AS WRITTEN. A lemma whose conclusion names a memory as stores is
    tried only where the goal has those stores as written. One that did not fit was refused
    only after both memories were unfolded: three quarters of the walk's time over a
    function with two stores (measured). No example before had two stores on one path.
  With both, a function that stores three words and calls itself is tied in seconds where
  it did not finish in ten minutes; the fifteen older claims fill as before, to the byte.
  And `tie_at.shard` gained `unchanged_gives`: a callee that changes nothing, tail called
  after a change.
- TWO PRODUCERS' PROGRAMS ON A REGION, each a session of a small model handed a meaning, the
  brief's section "A value built in a region" and the check, each proven at the FIRST run of
  the check with no lemma added and nothing of the walk changed. `back` (`back_src.shard`):
  the arguments the last first, each in square brackets — a region of 21 words, the limit
  11, two more data words handed down to the follower; seven functions, a file of 1536
  bytes. `sift` (`sift_src.shard`), HELD OUT — no example and no other producer's program
  follows a chain and tests what it finds there: the arguments the last first, those that
  begin with a dash left out — the follower calls a function that tests a byte, as `skip`'s
  does; a region of 39 words, the limit 20; nine functions, a file of 1985 bytes. Each
  session chose its region's size and worked the limit out from the brief's bound; each
  file's theorem is of its meaning wrapped (`or_short NAME_need N (w64 75) NAME`), and on
  the processor the last count the region has room for is turned over and the next gives 75.
- NOT HERE: memory other than what a file's start hands over — a region is a room the
  start-up leaves under the stack pointer the kernel left, one instruction whatever its
  size, and what the file's theorem assumes of the kernel's stack grows by it
  (`x86/startup.shard`; a segment declared in the executable, or `mmap` at run time: not
  built, `docs/LAW.md` §6 ruling 37); a value that is not a chain of strings — the
  chain's lemmas are by hand and of that one type; giving a region back.

### Memory a program overwrites: pieces that lie apart

Every library above says what a value is by a fact about the WHOLE memory, and carries it over
a store by a lemma of its own (`_keep`). For blocks that are handed out, written and given
back that does not scale: each block's address must be named, and that two lie apart shown
pair by pair. `lib/own.shard` is ANOTHER WAY TO SAY MEMORY, for code that writes in place
(`docs/LAW.md` §6 rulings 46 and 47: a library, one of any number; the walk, a tie's
statement, the intermediate language and the pass name none).

- A RANGE IS DESCRIBED AS PIECES THAT LIE APART: `(own lo hi m A)`, the bytes of m in [lo, hi)
  are as A says, A built with `star` — this piece and, apart from it, that. A piece is some
  addresses and a memory that holds its bytes there; `star` gives each of its two parts a
  memory of its own, the whole's on that part's addresses. So what one piece says cannot
  turn on another's bytes, and THE STORE IS ONE LEMMA, for any rest: a word stored where a
  piece holds one — that piece holds the word stored, and R is as it was (`own_store`).
  Beside it: the load (`own_load`), that a piece's word is inside the range (`own_in`), that
  the memory outside the range is as it was (`own_out`: what carries a fact of the older
  libraries, in another range), a description in a memory that differs elsewhere
  (`own_keep`), a piece at ANY place brought to the front by one lemma (`own_pick_at`: the
  pieces that stand before it are handed over as a list, and `stars xs R` — those pieces
  in a row, then R — unfolds to the stars a claim writes), pieces grouped (`own_join`,
  `own_split`), a piece let go (`own_drop`), a word a description does not say (`ex1`) and
  a fact it carries (`fact`). It rests on the model's laws of a stored word and on nothing
  new; it defines one piece, a word at an address (`pt`), and no layout.
- A TIE SAYS "FOR ANY REST". The language's run lets code write wherever a run may, so that
  a function touched nothing else cannot be a law of the language: it is in each tie. A
  claim states `(own lo hi m (star PIECES R))` with R A PARAMETER OF THE THEOREM, and what
  the function leaves as the memory given but for the range and the range as
  `(star PIECES' R)` — a condition (`own_at.shard` `own_left`) or, of a function that
  answers an address it made, a relation of the word and the memory (`owned`: the tie whose
  answer is a relation, `tie_r.shard`). An address is SOME word: no list of addresses
  stands in a statement. A piece's LAST argument is its address, so a piece that lacks it
  is what a function is said to make: `(owned lo hi m blk …)`, a block at the word answered.
- THE WALK READS, AND DOES NOT SEARCH (`pieces.shard`; `walk.shard` "facts said as pieces:
  a walk's use"). A kit hands the
  walk the library's names in a row of its rules (`lib/own_kit.shard` `own_pieces`, by
  `tie_pieces`): the fact's head, the connective's, the word's piece, the lemmas by role.
  Then a goal of that head is closed by reading the fact that describes the same range of
  the same memory: each piece wanted is found by its head and its address as written,
  brought to the front by the library's one lemma for any place, and the rest is whatever
  is left — so a
  CALLEE'S TIE IS MET WITH THE PIECES IT NAMES, and what else the caller holds is its rest.
  At a store the fact goes to the memory with the word by the library's one lemma. A piece
  that hides words — a block, a free list's first block, a pool — is OPENED before a
  statement is walked, by a lemma of the kit that concludes the fact under the library's
  other name for it (`opened`): the words it hides are named as the memory's own loads, so
  nothing is bound. A piece a goal wants and the facts hold only the parts of is MADE by a
  lemma that concludes it, the goal first CUT (`own_then`) where it wants more than that
  piece. And a fact that the memory is an EARLIER ONE BUT FOR THE RANGE (`changed_in`, the
  row's `since`) is carried to the memory now at every store and call: a description may
  name the memory a function was entered with — where the strings a chain's cells point at
  stand, outside the range —, and what it says there stays tied to the memory now. With no
  such row in a kit none of this runs, and the twenty-six programs before it are walked as
  they were.
- A POOL ON IT (`lib/blocks.shard`): `blk a`, two words of contents nobody says; `raw hi a`,
  the memory from a to hi not yet handed out; `flist fr hd`, as many free blocks as the list
  `fr` is long, from hd — a count, no address —; `pool hi top fr g0`, the head's word, the
  mark's, the free blocks and the memory above the mark. A piece that names itself is one
  line: `(ex1 (fun nxt (star (fcell nxt hd) (flist r nxt))))`. And A CHAIN OF CELLS,
  `schain slo shi mS l a`: a cell is two words, a string's address and the next cell's; the
  strings stand outside the range, so the chain says them in a memory it NAMES, mS, and a
  tie holds `(changed_in mS lo hi m)` beside it. ROOM is a hypothesis of a function that
  allots (`pool_room`: fresh blocks for the strings the free list has none for). What a
  function leaves of a pool is a term of what it was given: the mark and the count of free
  blocks after one block is taken (`ptop`, `pn`), after a list's (`ptop_n`, `pn_n`), the
  count after a chain's cells are given back (`pfree_n`); and after a list's cells are
  built and a chain as long given back the same list has room again with no fresh block
  (`pool_room_again`). Thirty-one theorems, by hand: four that open, seven that make (a
  block of two words, a block cut from memory not handed out, a free list's first block, a
  pool, a cell said, a chain's first cell, a chain of none), three tests, a cell's string
  in the memory now and an argument's in the memory the chain names, seven of room and of
  counts, eight that those rest on.
- `own` (`examples/own/`) is the evidence: seven functions, each `auto walk`, no proof
  written, a quarter of a minute — a cell's word made one more where it stands; a block's
  two words set; ALLOC, split on the count of free blocks, a fresh block at the mark or the
  first free one; FREE, a block given back, with no lemma that `alloc` had not asked for; a
  cell made, a caller of `alloc`; A CHAIN GIVEN BACK, a loop that frees each cell and goes
  round, by induction on the chain; and THE BUILDER, a loop that calls `alloc` for each of
  its arguments, stores the cell's two words and goes round — the chain its answer, the
  pool beside it as `alloc` left it each time. The builder asked three things of the system
  and none of its proof: that a cut take no level of the search's depth, that the fact
  tying the memory now to the one the chain names be carried, and a bound its claim had
  left out — the walk's report of an open goal now says which premise of a hypothesis that
  applies does not close. Not a program: no file. The program is `thrice`, below.
- WHAT IS BY HAND: the library once (`own.shard`, 47 theorems; `own_at.shard`, 14;
  `blocks.shard`, 31; of them 61 are for any layout), the code and the claim. A PROOF THAT
  ONLY REARRANGES A DESCRIPTION is a composition of lemmas whose descriptions are implicit
  — `(own_pick3 (own_fact_in hp h))` writes none out —, and a lemma that takes a function
  takes the fact first, so that a script's first block settles what the function is of
  (`own_map`, `own_as`); a definition in a piece's place unfolds under such a lemma with
  no lemma of its own. Checked on
  both engines (`test/compile_rel_test.sh`); the ties where the build runs
  (`test/claim_build.sh own`).
- NOT HERE: a store of one byte; a piece that is opened only where a store asks for it — a
  pool held across a call is opened and made again —; a record of several words held as
  ONE piece through its stores (a store finds a word's piece by its address as written:
  `docs/DECISIONS.md`); a second library handed to the walk by the same row; a view that
  states a function's tie in this form across a seam.

### A pool of blocks with a free list, beside a region

A region gives nothing back singly. A POOL is a SECOND WAY TO ALLOT, built to hold the line of
`docs/LAW.md` §6 ruling 37 to a test: blocks of one size — two words, a cell — are given back
ONE AT A TIME and used again. Its memory is said as pieces that lie apart (`lib/blocks.shard`,
the section above), and `thrice` is its program.

- THE POOL STANDS ON A REGION (`LAW.md` §6 ruling 24: a heap is a library over a region). In
  one buffer the first word is the pool's HEAD — the first free block's address, 0 of none —
  and the second the region's mark; a free block's first word holds the next free block's
  address. An ALLOCATION takes the first free block where there is one and a fresh block at
  the mark where there is none; a FREE stores the old head in the block and the block's
  address in the head. THE POOL IS MADE where the region stands (`lib/blocks_reg.shard`
  `pool_make`): with 0 stored in the buffer's first word, the buffer's range is owned as a
  pool with no free block — the head's word, the mark's, the memory above the mark —, and
  what the region built under the mark is let go: a description says of some piece of a
  range, and nothing more is asked of the rest.
- THE CODE'S SHAPE, as the walk has it: `alloc` is a function of its own, its tie split on
  the count of free blocks — none, or a first —; a builder calls it, stores two words in the
  block and goes round; a follower writes a cell's string, loads the next cell, frees the
  cell — two stores — and goes round; a function calls the two, and another calls that
  twice, the second time in the room the first gave back.
- TWO KINDS OF FACT MEET in its ties. The argument list, the line's end and the region's
  chain are facts of the whole memory, carried over each store by their own lemmas
  (`rep.shard`, `region.shard`) — that the memory outside the range is as it was is the
  library's one lemma for them (`own_out`) —; the pool and its chain are pieces of the
  range. An argument's string, read where the list stands now, is the string in the memory
  the chain names by one lemma (`argv_head_back`); a cell's string, for the line that
  writes it, is the string in the memory now by another (`schain_elem_now`). A function
  that leaves a description is called by the library's rule of a call (`own_at.shard`
  `at_call_left`), which a walk tries before the general one: what goes on has the range's
  description as a fact it reads.
- `thrice` (`thrice_src.shard`, by hand) is the program, and it stands on BOTH ways to
  allot: its arguments the last first, three times — once by a chain of the region's, never
  given back, then twice by a chain of the pool's, each cell freed as the chain is followed;
  the third listing's cells are the blocks the second gave back. Thirteen functions and the
  file's theorem, no proof written but one lemma of its meaning (`thrice_len.shard`: a list
  turned over is as long as it was). Its file is 2594 bytes; one buffer of 30 words has room
  for seven arguments — a cell of the region's and one of the pool's for each, where three
  chains of the region's would want a third more —, and with eight the status is 75.
- NOT HERE: a producer's program on the pool, and the brief's section for one; a block of
  another size, or a heap of several; a pool whose chain is not of strings; a free of a
  cell that is not a chain's first.

### A function that calls itself and goes on: the depth of a run

A loop is a function's tail call of itself: the frame is given back before the jump, and the
stack a run needs does not grow. A function that calls itself and THEN GOES ON — the rest
written before this one's line, a tree's children visited before the node is closed — keeps a
frame open for each call it is inside. How much stack such a program has is the owner's
choice of three (`LAW.md` §6 ruling 38): A BOUND THAT IS PROVEN, AND ONE CHECK AT THE ENTRY.
No instruction tests the stack at a call.

- THE RUN COUNTS DEPTH (`ir.shard`). A call that may nest without bound is written
  `(CRec i)`: of the caller itself, or of any function of the module. A run has a DEPTH
  beside its fuel — how many such calls may stand open at once: a `CRec` call needs a depth
  above 0 and runs its callee at one less; nothing else changes it; a run at a depth is a
  run at any greater (`ir_laws.shard` `wrun_deeper`). `(CFn i)` stays the call that costs no
  depth, and the pass admits it where it always did: of an earlier function, or in a tail
  call of the function itself. Code with no `CRec` runs at the depth 0, and every statement
  about it reads as it did.
- A TIE IS WITHIN A DEPTH (`tie_at.shard`): `(fn_ties_in p wx rs CODE ARGS m w0 WORD K WORLD
  D)`, the depth its last word — a term in what the function is tied to: the length of the
  list it recurses on, a tree's size. `fn_ties_at` is that at the depth 0, so no claim that
  stood changed. The rule of a call that may nest (`at_rec`, with `at_rec_kept` and
  `at_rec_pure`) asks the callee's tie within a depth BELOW the caller's; a call that costs
  no depth of a callee tied within a depth of its own asks no more than the caller's
  (`at_call_in…`, `at_tail_in`: an entry calling the recursion). The comparison is a premise
  like any other: the walk closes it — that a list without its first element is shorter is
  among the lemmas every kit has (`num.shard` `len_falls`) —, and a function that calls
  itself is tied by the induction a loop is tied by, the call of itself by the hypothesis.
  Before any of this was built, the walk as it stood tied such a function: nothing of a
  tie's search had to change for a call of the function itself.
- THE PASS (`x86/pass.shard`) compiles a `CRec` call as it compiles any call; its callee's
  entry is looked up in a table of ALL the module's functions, which is the pass's own
  answer (`compile` makes it in a first pass and answers only where the second gives the
  same). A function's stack need becomes two numbers: its STATIC need, as before, and THE
  WORDS A LEVEL (`compile_bw`) — what one more open call adds: for a function that calls
  itself, its frame and the return address. A module with no such call is compiled as it
  was, with none of either.
- THE MODULE'S THEOREM IS AT EVERY DEPTH (`x86/module.shard` `wmodule_deep`): every function
  realizes its answer at the depth d with its static need and the words a level d times
  over. The proof is the old one inside an induction on the depth — at each depth the
  functions in the order they were compiled, a call that may nest by the depth below; at the
  depth 0 no run takes one. `wmodule_realizes` and `module_realizes` are its case at 0, their
  statements as they were.
- THE FILE'S THEOREM NAMES THE DEPTH (`x86/file.shard` `file_ends_deep data argd p i D f`):
  the start is assumed the data's words, the entry's static need, and the words a level D
  times over — on the process's own stack, the number the theorem states. Every file's
  theorem here assumes a number of words under the stack pointer; this one's grows with D.
  `file_ends_as` is the same at the depth 0.
- `nest` (`nest_src.shard`, by hand) is the program: its arguments the last first, a line
  each, with no region — the function writes the rest before its own line, and the string
  still to be written waits in a frame. The entry lets through fewer than a thousand
  arguments and answers 75 else (`short.shard`), so a run is within the depth 999; four
  functions and the file's theorem, each proven at the first run of the check with no proof
  written and no lemma added. Its file is 1331 bytes; the words a level are 7, the stack its
  theorem assumes 7008 words, 56 KB. On the processor 999 arguments come back reversed and a
  thousand give 75; under a stack limit below what the theorem assumes the kernel ends the
  process — which the theorem does not speak of, as no file's theorem here does.
- A PRODUCER'S PROGRAM, HELD OUT: `mirror` (`mirror_src.shard`, the meaning it was handed;
  `mirror_ir.shard`, `mirror_claim.shard`, `mirror_build.shard`, a small model's, one
  session's, from the brief's section "A function that calls itself and goes on" and the
  four files of `nest`): each argument's line, the rest there and back, its line again — of
  `a b c` the lines a b c c b a. Its function writes BEFORE its call of itself and after,
  which the example it was shown does not. Proven at its second run of the check, the first
  lost to a parenthesis; no proof written, no lemma added, its kit `nest`'s. 1359 bytes;
  within the depth 499.
- NOT HERE: a tail call of a later function, or a tail call that may nest (two functions
  that loop through each other); the words a level are one number a module, the costliest
  call's; a depth the walk cannot show to fall by arithmetic; a stack of the program's own
  (the stack is the process's, its size an assumption the theorem states).

### Functions that call each other: an induction on a bound

`duo` (`examples/duo/`) counts a text's bytes in turns with TWO FUNCTIONS THAT CALL EACH OTHER
and go on, a byte of the one's worth 1 and a byte of the other's 2; the count is its exit
status. The intermediate language and the pass had what it needs (the section above): the
call of the LATER function is one that may nest (`CRec`), the call back an ordinary one, and
a run opens a level of the stack for every two bytes. What no program had is how the two are
TIED: a walk's induction hands a function its own tie for the smaller value, and nobody
else's.

- BOTH ARE TIED WITHIN A DEPTH D, FOR EVERY TEXT NO LONGER THAN D
  (`duo_claim.shard`): `(-> (str_rep sp hi m q s) (<= (List.length s) D) (fn_ties_in … D))`.
- THE SECOND FROM THE FIRST'S TIE AS A HYPOTHESIS (`duo_b_of`, by `(cases s)`): its theorem
  takes the first function's tie within D as a premise, and the walk closes the call back
  — a call that costs no depth — by that hypothesis, as it closes a function's call of
  itself by an induction's.
- THE FIRST BY INDUCTION ON D (`duo_a_tie`, by `(induct D) (cases s) (uses duo_b_of)`): its
  call that may nest is closed by `duo_b_of` at the depth below, whose premise is the
  induction's hypothesis. A text without its first byte is within the bound, and within the
  bound below, by two lemmas the kit names (`num.shard` `len_tail_le`, `len_tail_below`).
- A CASE THAT CANNOT BE (`walk.shard`, `tw_cannot_be`). The induction's zero case of a text
  with a byte has a hypothesis that cannot hold, `(<= (List.length (cons c r)) Nat.zero)`,
  and no walk of the code closes it: the call that may nest has no run at the depth 0. So
  at the last case of a claim's splits, WHERE THE KIT HOLDS A LEMMA THAT CONCLUDES `False`
  (`num.shard` `len_none`), the case's goal is taken from `False` (`False.elim`) and
  `False` is handed to the one door: the kit's lemma, then the hypothesis it asks. The
  build says so on a line (`note: a case that cannot be: closed by a lemma of False`). A
  kit with no lemma of `False` is asked nothing: no program that stood takes the path.
- THE ENTRY TESTS THE TEXT'S LENGTH against a thousand and calls the first function within
  the depth 999, the file's theorem within that depth (`file_ends_deep … 999`). The walk
  must find the depth from the test's `(< (List.length s) 1000)`: `num.shard` `below_succ`
  gives `(<= a n)` from `(< a (Nat.succ n))`, and the unifier finds the 999 in the literal.
- PROVEN with no proof written: seven theorems, the file's linked on no parameter, its
  1,538 bytes K's word. On the processor a text of 999 bytes — 500 levels of the call —
  ends with the low byte of 1,498, and one of a thousand with 75. A wrong constant planted
  in the second function leaves its tie open, and no file is written.
- NOT HERE: A GROUP IN WHICH NO ONE FUNCTION STANDS ON EVERY CYCLE. The scheme ties the
  others from one function's tie as a hypothesis; a group with two such functions wants
  its ties proven together, by one induction with a statement for each — a build that
  proves several of a claim's theorems at once, not built (`docs/DECISIONS.md`). And a
  TAIL call of a later function, which the pass refuses (the section above).

### A tree: a split on any type of the meaning

A meaning may have a type of its own. `sx.shard` has the first: `Sx`, a list of items, an item
a word or a list of items — what `(a (b c) d)` writes, in the form where a node names its
first item and the items after it (a type whose constructor takes a list of itself is a nested
one, and a function over it has no structural recursion yet: `docs/OPEN.md` §3). How a tree
stands in memory is a library's (`tree.shard`): a node is a block of four words — a tag; of a
word, its bytes' address, their count and the items after; of a sub-list, its items and the
items after —, the address 0 is no item, and a word's bytes stand where they stood.

- THE WALK SPLITS ON ANY TYPE (`walk.shard` `tw_arms`). The hints `(induct X)` and `(cases X)`
  split a theorem on a local: a list, a number, a tree. The cases are READ FROM THE LOCAL'S
  TYPE — the session holds the type's recursor, whose statement has a premise for each
  constructor: its fields, then a hypothesis for each field of the type itself —, so an
  induction on a tree has a hypothesis for the sub-list and one for the items after. Before,
  the two cases of a list were written into the walk.
- THE FACTS OF A MEANING (`stop_walk.shard`) are stated of a function that matches on an
  argument of any type by name, and proven by the same split: what a function over a tree
  does in a stopped process is made by the build, as a function's over a list is.
- A WALK OF A TREE IS TIED WITH NO PROOF (`test/tie_shapes.sh`, `shapes_tree`): a function
  that writes a tree's words a line each calls ITSELF for a sub-list — a call that may nest
  — and again, by a tail call, for the items after. Its tie is within the depth of the
  tree's brackets (`sx.shard` `ht`), by `(induct t)`; the call that nests is closed by one
  hypothesis of the induction (`at_rec_kept`), each tail call by the other (`at_tail_in`).
  That the depth falls into a sub-list and does not rise along the items after are three
  lemmas of the type (`ht_sub_child`, `ht_sub_tail`, `ht_word_tail`), named by the kit: the
  walk closes the comparison with them as it does a list's with `len_falls`.
- WHAT IS BY HAND is the type's: `tree.shard`'s twenty lemmas (the test of an address
  against 0, the tag's load and test, each field's load, what stands at each field) and the
  three of `ht` — written once for the type, of the kind `rep.shard` has for a list of
  strings. A function over the type is the producer's and has no proof. The lemmas are
  checked on both engines, on Lean's axioms and no parameter
  (`compile/test/compile_up_test.sh`).
- NOT HERE: this layout's lemmas made by a step, or a second type on it. A type laid out
  by a DESCRIPTION brings no lemma at all ("Types of a meaning's own" below).

### A tree built, and read from a text

`tree` (`examples/tree/`) reads its argument — `a (b c) d` — into a tree and writes the items a
line each, indented by their depth of brackets. Its data is a tree whose size and shape the
input decides: built by a function that calls itself TWICE and goes on after both, with
memory allotted between the calls, and walked by the function of the section above with a
depth to indent by. All nine ties and the file's theorem are made by the build; no lemma is
the program's own.

- BLOCKS AT A MARK WHOSE WORD STANDS ABOVE THEM (`lib/grow.shard`). A region is a buffer:
  blocks from its second word up, the mark's word above them (`top_rep`). A block is allotted
  AFTER a node's parts are built, so it is written once, whole, at the mark. Then what a
  builder from the mark f changes is ONE range, and a tree built before stands over a later
  build by one frame; `region.shard`, whose mark's word is below its cells, restates its
  whole chain at each step, which two builds whose memories are not known cannot do. Where a
  tree's top block stands and where the mark is after it are functions of the mark and the
  tree by the code's own order (`sx_root`, `sx_mark`), named among the kit's source
  functions as a region's `pushed` and `marked` are. What a builder leaves is one condition,
  `sx_built`: nothing changed below the mark it started from, the mark moved on, the tree
  at its root.
- TWO RESULTS OF ONE FUNCTION, WITH NO PAIR (`lib/scan.shard`). A reader gives a tree and the
  text it left unread. A tie has one word: the tree's address. The text left goes through
  memory — a CURSOR, a word of the region above the mark's that holds the address of the
  next byte — and the meaning is two functions, `rd_t n s` the tree and `rd_r n s` the text
  left. What the reader leaves is `txt_built`: the tree built, the cursor on the text left.
- THE MEANING TESTS BYTES (`lib/text.shard`): `(hd s)` is the text's first byte, 0 at its
  end, `(tl s)` the text after it — a zero-ended string as the code sees it —, so each test
  of the reader's meaning is one a compare of the code settles, and one hint serves, the
  count on the fuel. A meaning that matched on the text would want a second split inside
  that count. THIS IS A LIBRARY'S FORM AND NO RULE OF THE COMPILE SYSTEM: the owner agreed
  to it for this program "As long as a client program that needs something else is free to
  implement its own solution" (`docs/LAW.md` §6 ruling 39). `scan.shard`'s lemmas are
  stated with `hd` and `tl`; a reader written another way brings lemmas of its own, and
  nothing in the walk, the tie or the brief asks for this form.
- ROOM IS ASKED OF THE INPUT, AND THE CONDITION CARRIES THE BOUND. What a reader needs is
  not known before it has read: `txt_room g f s` asks a block for each byte of the text, and
  `txt_built` says no more blocks were made than bytes read. So the hypothesis names no
  function of the meaning, the bound is proven inside the tie's count by the library's
  lemmas, and the entry shows room by ONE test of the text's length (`txt_room_fits`) —
  sixteen bytes or more, the status 75 (ruling 24). The depth the entry lets through is the
  same number: a tree is no deeper than it has items (`sx.shard` `ht_le_cnt`), and it has no
  more items than the text has bytes (`txt_built_ht`).
- THE FUEL IS IN THE CODE: the reader's code takes the fuel and counts it down, a compare a
  call, so its recursion is the meaning's own and its tie is by `(count n)` with no
  hypothesis that the fuel suffices. A shortcut, named: a reader in C would not carry it.
- THE ENTRY IS FIVE SMALL FUNCTIONS (`tree_ir.shard` 4 to 8), each of whose ties asks of the
  walk one lemma from what it holds: the name passed over; the first argument taken; its
  length taken and tested; the region made — the mark and the cursor stored, `top_made`,
  `cur_made` —; the text read and the tree shown. The two ties between the entry's and the
  region's state the value as the entry's stands once its arguments are taken apart.
- ONE CHANGE OF THE COMPILE SYSTEM, which names no scheme: inside a count's induction a
  counted function is opened at EVERY place the goal applies it to the tie's arguments
  (`walk.shard` `tw_once`) — the reader's tree stands in its tie's word and in its
  condition. `num.shard` has one lemma more (`pred_le`).
- WHAT IS BY HAND is the type's and the library's, written once: `grow.shard` (31 lemmas),
  `scan.shard` (33), `text.shard` (2), two more of `sx.shard`. Checked on both engines
  (`compile/test/compile_up_test.sh`).
- NOT HERE: a word of more than one byte; a reader that fills its parent's field and so
  loops over a list's items (this one's stack is a level an item of the outermost list it
  is in, not a level a bracket); a builder that is no reader — a copy of a tree was tied
  outside the tree and its room lemmas are not kept —; a text that is not an argument.
- A PRODUCER'S PROGRAM ON A TREE, HELD OUT (`examples/mend/`): the text written back on one
  line, mended — what parts two items dropped, each list closed. One session of a small
  model, handed the meaning, the brief's section ("A tree read from a text and built in a
  region"), the check and the bound of twelve bytes with "the smallest region", wrote the
  code, the claim and the kit: eight functions, a region of 47 words, the mark's word 360
  bytes in. The meaning differs from `tree`'s where a copy would hide the result: other
  brackets; two bytes passed over (one more test in the reader); a walker that writes
  before and after its call that nests; a write after the walk; three data words. PROVEN AT
  ITS THIRD RUN OF THE CHECK, no proof written, no lemma added and no change of the compile
  system: the first run met a name of the meaning that a `use` line of the claim also
  brings (`wr`), the second a list of data words ten short. Both are in the brief now.

### Types of a meaning's own, laid out as a C program has them: the lexer

`lex` (`examples/lex/`) is the lexer of the formatter, `v3/tools/shardfmt/print/cst.shard`,
its source unchanged: eight functions over a state of four constructors, a token of nine, a
step's result, lists of bytes and of tokens, an option. ITS CODE IS A MODULE BEHIND A VIEW
(`examples/lex/lexer`: the loop and its ties, `lexer_ir.shard`, `lexer/lexer.shard`; its
entry and what it publishes are "Three modules, one program"'s), proven by its own build.
AS A PROGRAM: `lex FILE` opens the file, READS IT WHOLE whatever its size — the platform's
reader, into memory that doubles (`plat/whole`) —, asks the platform's memory module ONCE
for a range sized by the bytes read, HAS THE LEXER'S MODULE lex the bytes where the reader
left them into a part of that range, WRITES THE TOKENS a line each from the records the
module left, and its status says how it went (`lex_main.shard`; `lex_ir.shard`, thirteen
functions, none of them the lexer's). Thirteen ties and the file's theorem, each
`auto walk`; no proof is written for a tie, and the file's theorem is linked on no
parameter over five directories — the kernel's view, the platform's three modules and the
lexer's. ITS FILE'S BYTES ARE THE EVALUATOR'S WORD: K's evaluation of what the file
function answers gives out on a list of more than some eight thousand elements, this file
— the system call's code, three modules of the platform, the lexer's module and the
program, 9,030 bytes — was the first that long, and the build writes the toolchain's
evaluator's value of the same term and says so (`docs/LAW.md` §6 ruling 55). The bullets
that follow down to the input's span are of the MODULE's code and ties; those after them
of the program.

- NOTHING IS ALLOTTED A BYTE READ (`lib/recs.shard`; the lexer's side, `lex_rec.shard`). The
  meaning holds a state, an open token's bytes as a list and the tokens so far as a list;
  the code holds none of them as cells:
  - THE STATE IS THE LOOP'S OWN WORDS: a tag (0 between tokens, 1 an atom, 2 a string, 3 a
    string after a backslash, 4 a comment), the address of the open token's first byte, and
    for an atom the byte before. How a state stands is said by functions of the state
    (`st_tag_sh`, `st_bytes`, `st_prev_sh`), written in source.
  - THE OPEN TOKEN IS A STRETCH OF THE INPUT: `(rsl slo shi lo hi m s q a)`, the bytes from
    the word s up to the word q are the list a, its last first, in the input's region. A
    byte joins it with no store: the loop's address moves on (`rsl_snoc`).
  - A TOKEN IS A RECORD OF THREE WORDS — its kind's number, and its bytes as the address and
    the count of where they stand in the input: bytes read, not copied (`rec_in`; a type
    brings ONE function from its values to records, `tok_rec` — in `toks.shard`, the
    layout's own file, which a reader of the tokens in another module imports too).
  - THE TOKENS ARE AN ARRAY OF RECORDS OPEN AT THE ALLOTTING LIBRARY'S MARK:
    `(rtop slo shi tb lo hi g m v xs)`, the records xs, the last first, stand from the
    address tb up to the mark, their bytes in the input's region. A token is pushed by the layout library's block of three fields
    (`shape.shard` `blk_mk3`), THE SAME CODE UNDER A SECOND TIE (`rec_push_tie`,
    `rec_pushed`): `alloc`'s block is at the mark (`heap.shard` `fresh`), so the array goes
    on where it ended. The list the lexer holds last-first IS the array in order: the
    meaning's `rev_toks` is no code, and neither is `em` of a token's bytes.
  So a run allots 24 bytes a token and nothing else until the lines are made: of the
  tree's sources below its limit — 1,073 files, 5.9 megabytes, a token every four bytes —
  6.0 bytes a byte read, and 1.3 more for the text written. Nothing else may be allotted
  while an array is open: `rtop` says the array ends at the mark.
- THE LOOP IS ONE FUNCTION (`lexer_ir.shard` 2, `lx_loop`): `lex_bytes` whole — the input's
  end, a byte's move from each state — in six parameter words, calling itself last. ITS TIE
  IS SPLIT FOUR TIMES IN A ROW (`walk.shard` "splits in a row"; `claim_build.shard`
  `cb_splits`): `(induct cs) (cases st (LAtom a) (LStr s esc) (LComment t)) (cases esc)
  (cases a (cons x y))` — the bytes, the state, a string's flag, an atom's bytes. A claim
  names its splits in the order they are made; each case of one is split by the next; a
  later split's local may still be bound in the goal — a tie's `forall` —, and the goal's
  binders are introduced, under their own names, as far as it; a case that has no such
  local is walked as it is; and a split names an arm's fields, `(LStr s esc)`, for a later
  one to split on. One split a tie had cut such a function into a piece a match, each piece
  handing what it tested through memory.
- AN ARM DOES NOT TEST AGAIN. A byte in an atom is compared with the ten delimiters in the
  order of the meaning's `is_delim`, and each arm does what `step_none` does OF THAT BYTE —
  a bracket's arm pushes the atom and the bracket and goes on. The meaning tests the byte
  again there, against the other literals; a walk settles those tests with no code for
  them: a test of the meaning that no fact settles is proven or DENIED by linear arithmetic
  over the goal's hypotheses (`walk.shard` "a test the code did not make") — here by the
  equation the branch learned, WHICH number the byte is; and in any branch by what the tie
  assumes, so a meaning may test a bound or a count that no instruction compares
  (`test/shapes_claim.shard`, `shapes_dash_low` to `shapes_dash_nz`). A helper that answers a Bool is still not tested as a call — the
  tests a walk reads back are of numbers (`tie_tests`) —, so `is_delim`'s compares stand in
  the loop.
- A TIE WHOSE ANSWER IS A RELATION (`tie_r.shard`). `tie.shard` says a function's code
  returned THE word v and left a memory a condition holds of; an address a function made
  would have to be a term of what is known, which follows one way of allotting. Here the
  code returned SOME word and left a memory that a relation holds of TOGETHER (`ties_rat`,
  `fn_ties_rin`), with a rule for each statement form and the calls between the two ties
  (`walk.shard` `tie_rules_rel`). The tie there was is the case of one word and a
  condition, and every program before this one stays on it. It is the compile system's own
  and names no representation.
- AN ALLOTTING LIBRARY BEHIND SHARED NAMES (`lib/heap.shard`). What a claim says of memory
  handed out is said in six names — `heap` (in order), `used`, `cap`, `grown` (a later
  memory: what stood, stands), `fresh` (a block just allotted), `built` (grown, the value
  stands by its statement, and no more than n bytes were handed out; the statement is any
  predicate: here `rtop`, `rbtop`, the lexer's `lexed`). Behind them: a region with a mark,
  nothing given back; its code is one function, `heap_alloc`. An array open at the mark
  rests on more than the names say of every library: that a fresh block IS at the mark.
- THE INPUT IS A SPAN OF BYTES IN A REGION OF ITS OWN (`lib/span.shard`):
  `(span_at slo shi lo hi m q k bs)`, the bytes bs from the word q, k their count, in
  [slo, shi) — a region that shares no address with [lo, hi), all the allotting library may
  touch (`beside`). The bytes are whoever's read them: here the reader's buffer, a range of
  the kernel's that is not the tokens'. That the two regions lie apart is PART OF THE SPAN,
  stated once where it is made; so a span, an open token and a record's bytes are kept over
  a later memory of the library by where they lie (`span_keep`, `rsl_keep`: the library's
  later memory is the one premise), and a tie that reads input bytes states
  one hypothesis more, that the span's region may be read. No tie says where either region
  is.
- THE PROGRAM'S ENTRY is seven functions (`lex_ir.shard` 6 to 12) tied in the form that MAY
  END EARLY, by the word each returns alone (`tie_f.shard` `word_only`): the arguments, the
  open, the platform's reader of a whole file — an outside function that leaves one range
  more, the buffer —, then `run`, the count of bytes loaded from the buffer and the unit
  it sizes; `ask`, ONE RANGE ASKED OF THE MEMORY MODULE, seven units; `carve`, its two
  parts by their addresses (`plat/carve.shard`) and THE LEXER'S MODULE CALLED on the
  bytes and the tokens' part — taken by what its view says it leaves
  (`lexer_at.shard` `fat_lex_by`: the address after the records or 0, the memory as it
  was but for that part, the tokens standing there as `toks.shard` says) —; `lexed`,
  split on what the lexer gave (a walk splits on an argument, never on what a call
  answered): no reading's status, or the text's allotting library started in its part by
  one store (`lib/heap_at.shard`) and `print`, the lines pushed and written. NOTHING IS
  GIVEN BACK: both ranges are the process's to its end, and the file's form takes such an
  entry (`start_kit.shard` `start_keeps`; "Code that may end early" below). A tie's
  hypotheses are settled the last first, so `lexed` states the words' numbers last and
  its room first (`lex_claim.shard` `lx_lexed_tie`).
- A READING IS WRITTEN, a line a token (`lex_show.shard` `tok_out`, `toks_out`): a token
  without bytes is its character, a line's end `n`; one with bytes its kind's letter, a
  space and the bytes. The meaning builds the lines back to front onto an accumulator and
  turns them once; a list held last-first is, in memory, the bytes in order. THE TEXT IS
  PUSHED A BYTE AT A TIME AT THE MARK of an allotting library of its own, in the range's
  second part (`recs.shard` `rbtop`, its code `byte_push`): a token's bytes copied from
  the input by the lexer's own `em` (`lex_ir.shard` 2), a record's line by its kind's
  number — the meaning cut where the code tests, `rec_line`, by hand the meaning's
  `tok_out` (`lex_out.shard` `tok_out_rec`) —, the records' lines in order (4, by
  induction on the records read from one word up to another IN A RANGE OF THEIR OWN,
  `recs.shard` `recs_at`: the tokens the module left, handed over as their records by
  `toks.shard` `toks_recs`, and carried over each push by where the two parts lie,
  `recs_at_keep`); then ONE `write_all` of the bytes between two marks. A STORE IS OF
  A WORD (`ir.shard` has no store of one byte): a pushed byte is a block of one byte
  allotted and a word stored at it, so eight bytes under the library's limit are asked for
  — and a byte written costs a call. What is written is the list AS BYTES (`os/how.shard`
  `as_bytes`), and so the meaning says.
- THE HINT `(open F…)` (`claim_build.shard`): the functions of the meaning ONE tie's walk
  opens, beside the kit's source functions. A function with code of its own is opened in
  its own tie — `lx_copy_tie` has `(open em)`, `lx_rec_out_tie` `(open rec_line)` — and
  stays as written in the tie of code that calls it, where the goal must be what the
  callee's tie says. A name the claim's file does not read opens nothing and is said on a
  line.
- LEMMAS OF SOME TIES ALONE (`claim_build.shard` `kit_serves`). A lemma in a kit's own list
  is tried on every goal of every tie its key fits, the ties of other functions' code among
  them. A build program gives a list of lemmas with the ties it serves —
  `(kit_serves MODULE TIES LEMMAS)`, rows of the kit's first table, one a tie —, and those
  lemmas stand after the kit's own in the walks of those theorems and in no other; the
  facts a build makes of the meaning take none. A claim says nothing of it. A row that
  names a theorem the claim's file does not ask stops the build before its first question,
  with the name. The lexer's program kept the lemmas of the tokens written out and of the
  entry's path and arguments from its loop's tie so, a fifth of its build's work, while
  the loop stood in its claim; with the loop in a module of its own no build program of
  the tree has such a row.
- A LIBRARY'S OWN RULES OF A CALL (`heap.shard`; a kit hands them to `tie_rules_rel`). At a
  call a walk finds the callee's unknown values from the FACTS HELD, in the order a rule's
  premises stand, never from the goal. `rat_call_built` hands what a builder left as flat
  facts for the calls after it. `rat_tail_built` is a tail call's: its conclusion is
  stated with the caller's own `built`, so the value built is read from the goal when the
  rule is applied.
- ROOM IS ASKED OF THE INPUT'S LENGTH. A byte read allots two records at most — a token
  ended and the byte's own — and the input's end one: 48 bytes a byte and 24
  (`lex_rec.shard` `lx_room`; a run in fact allots at most one a byte, and the bound that
  says so wants a count the walk's arithmetic was not asked to carry). A record's line is
  at most its bytes and three, and BY HAND, of the meaning alone, what is written is at
  most four bytes a byte read (`lex_width.shard` `run_w`, `lex_w_le`: a byte's move adds at
  most four to the lines of the tokens so far and of the open token). THE ENTRY ASKS FOR
  WHAT THAT COMES TO AND MORE — for n bytes read, seven units of 8 n + 4096: six for the
  records, the module's stated need (`lexer_at.shard` `lx_need`) and more, one for the
  lines with the eight a byte's store wants and the library's handle — and makes NO
  COMPARISON: the range is granted, or the status is 75 (`lex_kit.shard` `lx_lex_room`,
  `lx_text_room`, `lx_text_made`; by hand there too, what the code's words come to —
  `lx_u_val`, `lx_pages_ge` —, and the tokens after the store that starts the text's
  library, `lx_recs_made`; that the parts lie apart from each other and from the
  reader's buffer is the carving's, `plat/carve.shard`). The count is the proven bound,
  not what a run uses.
- LEMMAS ARE STATED FOR THE SEARCH (`docs/OPEN.md` §1). A kit's lemma that concludes a
  comparison is tried on every comparison a walk meets, and one whose conclusion names a
  computed term costs a computation each time it is refused. So a conclusion names
  variables and the computed term stands in an equation premise at a head of its own
  (`lib/guard.shard`), a project's room has a head of its own (`lx_room`, `ln_room`,
  `cp_room`), and THE LAST PREMISE — the first met — IS ONE A TIE THE LEMMA IS NOT FOR
  REFUSES AT ONCE. And A LEMMA LEAVES NO WORD FREE: one that concludes of any word, which
  nothing it is applied to says, leaves a caller's proof a word no one determined
  (`recs.shard` `rbtop_nil`, `rtop_nil`: stated at a word).
- WHAT IS BY HAND: the libraries and the relational tie, once (`tie_r.shard` 26 theorems,
  `heap.shard` 33 and `heap_f.shard` 1, `shape.shard` 17, `span.shard` 19, `recs.shard` 43);
  for the lexer's module how its values stand (`lex_rec.shard`, 23) and its turning of
  bytes (`lex_em.shard`, 2); for the program the cut of a line and its room
  (`lex_out.shard`, 11), the bound of what it writes (`lex_width.shard`, 13) and its kit's
  own lemmas (`lex_kit.shard`, 9), the code — 150 lines, and the module's 120 — and the
  claim. Checked on both engines
  (`test/compile_rel_test.sh`); the ties and the file where the build runs
  (`test/claim_build.sh lex`, which also holds the source to the formatter's, line for
  line, and runs the file on the processor: what it writes of each reading is held, byte
  for byte, to THE MEANING RUN BY AN ENGINE on the same file — `test/lex_ref.shard`, the
  lexer and the lines as an ordinary program).
- A LAYOUT AS DATA (`lib/shape.shard`) is in the tree and NO PROGRAM STANDS ON ITS BLOCKS
  NOW. How a value stands is said there by a description, a value of `Sh`: `(SNum n)`, the
  word is the number n; `(SBlk FS)`, the address of a block whose words stand as the
  fields FS say; the lemmas a walk wants are stated of descriptions and proven once, and
  a type brings one function from its values to descriptions. The lexer uses its numbers
  (`SNum`: a tag, a byte, a kind) and the code of its block of three; the lemmas of blocks
  (`sh_load0` … `sh_built3`, `blk_mk2`) are held by the library's own test alone.
- THE MODULE HAS TWO CALLERS: this program and `flat` ("Three modules, one program"
  below), each resting on its view and neither on its code. A change of the loop or of a
  lemma its proof cites is one kept file to fill, the module's.
- NOT HERE: memory given back — the buffer, the records and the lines stay until the
  process ends —, and a token array that grows: the range is asked once, by the proven
  bound; a store of one byte, and a value narrower than a word
  (a record is three words, a byte written a call); the bound of one record a byte; a
  second library behind the shared
  names; a caller of a relational function that is not an allotting library's builder or
  its one function (a rule of `tie_r.shard` is proven and no tie in the tree applies it:
  `at_call_rin`, of a callee that changes the World; `at_call_r_same`, an old-form caller's,
  is applied through the library's `at_call_built` alone); a producer's program on these
  libraries, and the brief's section for one.

### Code that may end early, and memory from the kernel

Two things a function may come to do change what it publishes, and so what every caller
above it publishes: it may END EARLY in a failure it declares, and it may ASK THE KERNEL FOR
MEMORY (`docs/LAW.md` §6 rulings 46, 48, 49 and 50; `docs/COMPILE.md` §2, "failures", and
§5, "The ranges").

- A TIE THAT MAY END EARLY (`tie_f.shard`). `(fn_ties_fin p wx rs g vs m w0 R w dp st)`: the
  code's run returns a word and a memory `R` holds of, at the meaning's World `w` — or the
  process has stopped on the way, in a World on the way to `w` (`way st wf w`): `w` itself,
  or one that exited with the declared status `st` or was ended by the kernel, having
  written a beginning of what `w` has written. A function tied so needs no hypothesis that
  there is room, or memory: its code tests, and a test that fails is an `exit` with `st`.
  The rules are a table of the walk's (`walk.shard` `tie_rules_fail`); a call of a function
  tied so is a rule that carries the callee's "or stopped" into the caller's. First tried on
  the pool's `alloc` with a test of its room (`examples/ownf`: five functions, no file — the
  last a loop that builds a chain of cells, tied by induction with no hypothesis of room).
- THE RANGES ARE STATE (`ir.shard`, `sys.shard`). A run of intermediate code is AT the
  ranges of memory a process may touch and goes on at those a call left; an outside function
  is called at the ranges of the moment and its outcome names the ranges it leaves. The
  machine knows neither `mmap` nor `munmap`: each is a case of the kernel's one outside
  function (`sys_ext`), by the kernel's next MEMORY answer — a range granted at the address
  it names, zeros in it, the ranges with it first; a range given back, the ranges without
  it; an error; the process's end. The ties that say nothing of the ranges (`tied`,
  `tied_r`) mean "left as they were", and no claim that existed changed.
- A TIE WHOSE RELATION IS OF THE RANGES TOO (`tie_g.shard`). Inside a function that maps
  and unmaps, what follows the `mmap` is entered at one range more than the function was
  and must leave the function's: its statements are tied by `tied_g`, with a rule for each
  statement form, and the tie that may end early is built on it. The FUNCTION's tie is the
  form above, at the ranges it is entered with and leaves.
- THE TWO CALLS IN A TIE (`map.shard`): a rule for each, taken by what the kernel answered
  (`fat_map_by`, `fat_unmap_by`), with what a granted range gives — its first word mapped
  to read and write, clear of all that was mapped — and the tests of the words the calls
  answer. A function's claim says of the kernel's call that it is the code's outside
  function at EVERY ranges, since the code calls it at more than one.
- A FUNCTION THAT LEAVES OTHER RANGES THAN IT WAS ENTERED WITH (`tie_f.shard` `fn_ties_gin`):
  its relation is the general one, of the word, the memory AND THE RANGES it returns at —
  the form above is this one at "the ranges as entered". A return has a rule for any
  relation (`fat_ret_g`), tried after the one for a function's own ranges. Of an OUTSIDE
  function tied so — another module's — a caller is given `ext_f.shard` `ext_ties_gat`, and
  what follows a call of one is entered at any word, memory and ranges the relation holds
  of (`fat_ext_g`).
- THE PLATFORM'S MEMORY MODULE BEHIND A VIEW (`plat/mem_ir.shard`, `plat/ma.shard`, the view
  `plat/mem`; `docs/LAW.md` §6 rulings 49 and 53). Two functions over the kernel's call,
  `get n` and `put a n`. A meaning never asks for memory, so they have nothing in a
  program's source to be stated against: what the module publishes is WHAT A CALL DOES
  (`mem_gave`, `mem_gone`). Asked for n bytes at any ranges, `get` answers an address — the
  ranges are then one new range there, n rounded up to whole pages (`pages`), to read and
  write, followed by the ranges it had; the new range holds zeros and may be granted where
  it is; all other memory is as it was — or 0, and nothing has changed. `put`, of a range
  that is one of those granted, answers 0 and the ranges are without it, or 1 and nothing
  has changed. Either may find the process ended by the kernel. A FAILURE IS ANSWERED, to
  a caller that decides what to do of it; the module ends no process. Its laws — the code
  is tied so, for any status — are proven by its own build with no proof written
  (`plat/mem_build.shard`: the kernel's call taken by what it answered, the relation closed
  at each return by the lemmas of a kit); a caller's tie has two hypotheses about it
  (`gets_at wx j`, `puts_at wx j`, each AT EVERY RANGES) and two rules that take a call by
  what it answered, in the shape of the kernel's own (`fat_get_by`, `fat_put_by`). By
  hand: that the word the code asks the kernel for — n and 4095, less the low twelve bits
  of that — is the count of whole pages (`pages_word`), and the test that n is neither 0
  nor above 2^47 (`get_guard`).
- WHAT SUCH A FUNCTION LEAVES OF MEMORY is `kept_on rs m`: the memory given on every address
  the ranges hold. Not "unchanged": the bytes it wrote in the page stay where no range is.
  A caller's facts stand in ranges it was handed and go over the call by one lemma of the
  library its claim is written in (`lib/own_map.shard` `own_kept`, for memory said as
  pieces that lie apart).
- THE FILE OF A PROGRAM THAT MAY END EARLY (`x86/file_or.shard`): `(file_ends_plain_or DATA
  ROOM ARGD LNK PROG IMPORTS I MEAN ST)` — the file ends as the meaning's status says on SOME
  World on the way to the meaning's. It is a form of the file's step beside the three
  (`file_walk.shard` `fw_forms_own`), proven from the same core with what the file ends by
  left to the run (`x86/file.shard` `file_ends_some`).
- AT THE SEAM (`x86/seam.shard`; the sentence is `docs/COMPILE.md` §5's). The processor's
  state has the ranges a process was started with and, in a list of their own, those the
  kernel has granted since; the statement's ranges of the moment are the granted ones and
  then the file's DATA RANGES, which are fixed and cover what the process was started with
  — the part of the stack the code may use, to read and write, and the rest at no
  permission (`x86/link.shard` `rest_rs`). The system call's code realizes the kernel's
  answer for all six calls by one lemma of its return (`x86/sys.shard`); it sets the three
  further arguments a request for memory has before every `syscall`.

`scratch` (`examples/scratch`) is the program: a word doubled by way of a page of the
platform's — `get`, a store, a load, `put` —, a caller that reads a word of its own before
the call and after it, and an entry; three ties and the file's theorem with no proof
written. The first tie is proven from what the memory module publishes alone, the caller's
from its callee's tie alone. Its file, 1141 bytes — the system call's code, the memory
module and the program —, exits with 42 on the processor, and with 75 under a limit on its
address space that leaves the kernel no page to grant; the model's run of it is held on
thirteen kernels (a page granted and taken back; no memory; an error or the process's end
at either call; an address a kernel may not grant — below the lowest, no page's, in the
file's code, in the stack, at the top). A module whose `get` answers an error's word as an
address is refused its law by its own build: the relation does not close at that return.

- A LOOP WHOSE RANGES CHANGE FROM ROUND TO ROUND (`examples/hop`): a function that holds a
  page and, n times, asks for a new one and gives the one it held back, tied by induction
  on its count with no proof written. The hypothesis of a round is of the range held and
  the rest — the range may be granted beside `R0` —; the new range, granted beside both,
  may be beside `R0` alone, and the held one given back is the second of the ranges
  (`plat/ma.shard` `grantable_under`, `seg_out_second`); the call of itself is a tail call
  of a function tied by a relation of the ranges (`fat_tail_g`), what the next round
  leaves giving what this one does.
- A WHOLE FILE READ INTO MEMORY THAT DOUBLES (`v3/os/whole.shard`; `plat/whole_ir.shard`,
  `plat/wh.shard`, the view `plat/whole`; `docs/LAW.md` §6 ruling 53). THE MEANING is the
  platform's: an open descriptor read in rounds of a fixed count — `(read_all fd 65536 w)`
  — until a round gives fewer than it asked for; the bytes and the World after are two
  functions of the same rounds (`whole_bytes`, `whole_world`), bounded by a list no run
  reaches. THE MODULE is four functions over the kernel's call, the memory module's `get`
  and `put` and the platform's `read_all`: a copy of words; `ensure`, which returns a
  buffer with room for a round — the one it was given, or a range of twice the count, the
  old one's words copied and the old range given back —; the rounds; the entry. THE BUFFER
  is a range the memory module granted: the count asked for in its first word, the count
  of bytes in its second, the bytes from its seventeenth byte (`whole_at`). Where the
  kernel has no memory, or does not take a range back, the module exits with 75. WHAT IT
  PUBLISHES (`wholes_at`, at every ranges): the address of a buffer, one new range before
  the ranges it was called at, with all that the descriptor had left to give — the memory
  as it was on all that was mapped, at the World the rounds leave —, or the process
  stopped on the way. ONE LAW, the entry's tie; the three ties under it are the
  implementation's own theorems. All four are filled by the module's build with no proof
  written (`plat/whole_build.shard`): the copy by induction on its count; the rounds by
  induction on their bound, at ranges that change from round to round as `hop`'s do, the
  case of no round left closed by a lemma that settles the code's test there (`wh_spent`);
  a call of `ensure` and of the reader taken by what it leaves (`fat_ensure_by`,
  `fat_whole_by`), and a call of `read_all` by a rule that hands on that the descriptor is
  still open (`plat/io_f.shard` `fat_read_by`: a fact of a live World, which a rule has
  inside it and no premise can state). By hand, in `plat/wh.shard`: what the copy comes to
  (`cp_bytes`, `cp_outside`), the buffer after it grew (`grown_at`) and after a round
  (`whole_at_more`), and the lemmas of a caller that holds the buffer.
- FOR IT, IN THE COMPILE SYSTEM'S OWN FILES and naming no reader: a call of a module's own
  function tied by a relation of the ranges (`tie_f.shard` `fat_call_g`); a call of an
  outside function so tied that leaves ANOTHER WORLD (`ext_f.shard` `fat_ext_gw`: where the
  process stopped in it, the callee's World is the caller's, or the caller's grows from
  it); the kernel's `open` taken by what it answered, and an exit the meaning makes, in a
  tie that may end early (`sys_f.shard`); and the file's form for a program OF ITS
  ARGUMENTS that may end early (`x86/file_or.shard` `file_ends_as_or`: the depth 0 of
  `file_ends_deep_or`, the form with a run within a depth, which no program of the tree
  states yet).
- AN ENTRY THAT KEEPS WHAT IT WAS GRANTED (`tie_f.shard` `word_only`; `x86/file_or.shard`
  `fn_gives_or`, `fn_gives_or_kept`). What a file ends by reads the WORD its entry returns
  (`models/x86/linux.shard` `exit_of`), so the file's theorem asks of the entry's tie that
  SOME relation of the memory and the ranges left fixes the word: a tie that leaves the
  ranges as entered meets it, and so does one stated with the word alone — the relation of
  a function that returns holding ranges it asked for. The file's sentence is the same
  (`file_ends_as_or`); a build names the second by a form of its kit (`start_kit.shard`
  `start_keeps`). `lex` (`examples/lex`) is the program: it keeps the reader's buffer and
  its tokens' range to its process's end, as a C program does at its exit. `show` gives
  its buffer back.
- NOT HERE: an allocator over the platform's ranges; a range
  grown in place, given back in part or reserved and committed as it fills, a file mapped;
  a rule by which a fact of the walk's `.both` kind goes over to the memory after a call
  that maps; the growth of each of a meaning's functions as a fact its build makes, as it
  makes the facts of a stop — `show`, which writes and may end early, has its one premise
  of growth from the platform's own facts (`os/grows.shard`) —; a status of the reader's
  failure that its caller names; a proven bound in place of the failure.

### A tree of a type that holds a list of itself, printed by two functions that call each other: checked building

The formatter's flat printer (`v3/tools/shardfmt/print/layout.shard` `em_flat`,
`em_flat_items`; `examples/flat/flat_src.shard`, its text unchanged) writes a node, and a
list of nodes, on one line. Its tree is the formatter's own — `CNode`, whose list holds a
list of nodes —, the two functions call each other, and the text is made a byte at a time.
Six ties, no proof written (`examples/flat/flat_claim.shard`). They are the first six of the
program `flat`, whose module the printer's code is ("Three modules, one program" below).

- HOW THE TREE STANDS (`cst_at.shard`, by hand): a node is a block of five words — its
  kind's number, its bytes' address and count, its parts, the node after it in a list —,
  and a list is the address of its first node, 0 for none: no cell is allotted for a list.
  The two words of a node's bytes are said only of a kind that has bytes (`cn_text`,
  `nd_text`): a list, a quote and a blank line have none, and a parser leaves 0 there.
  `nds_at` is ONE definition by a measure, the list's derived size, of a list and through
  it of each node's parts (a `def` cannot call a `def` that calls it back). What differs
  from kind to kind is said by three functions of the node (`cn_tag`, `cn_bytes`,
  `cn_kids`), so the lemmas of a block, of a load and of a keep are stated once of any
  node. WHAT A SEARCH READS is stated for each kind (`nd_atom_span` and four more,
  `nd_quote_kid`, `nd_list_kids`, `nd_levels_kids`): the unifier does not find the node of
  `(cn_bytes ?n)` from its bytes, so the one general lemma has the bytes a variable, an
  equation a premise and the node's fact last (`nd_span`), and the lemmas by kind are its
  instances. A node's bytes are a span beside the allotting library's range
  (`lib/span.shard`), which is what the lexer's copy loop is tied on.
- CHECKED BUILDING (`lib/heap_f.shard`; `docs/LAW.md` §6, 57). No tie has a hypothesis of
  room. The push tests where the mark stands against the handle's address and ends the
  process with 75 where the eight bytes a store touches do not fit (`flat_ir.shard`
  `fl_push`); else it ends in the library's push, whose room is read off that test
  (`room8_tested`). A builder so made answers for no count of what it handed out: its
  relation is `made` — `built` without the count —, with the rules of a call, of a call
  that may nest and of a tail call of a function tied so (`fat_call_made`, `fat_rec_made`,
  `fat_tail_made`), and of the tail call of a builder that cannot fail (`fat_tail_built`).
- THE TWO THAT CALL EACH OTHER, as `duo`'s: both within a depth D, for every node and list
  no deeper than D (`cst_ht.shard` `ht`, `hts`: a quote, a list and levels are one deeper
  than their parts). The list's function is tied FROM THE NODE'S TIE AS A HYPOTHESIS, by
  induction on the list and a split on whether a node comes after its first
  (`fl_items_of`, `(induct ns (cons h t)) (cases t)`); the node's by induction on D and
  its kind (`fl_node_tie`), its two calls that may nest closed by `fl_items_of` at the
  depth below. A quote's node is printed by the node's function called last, at the depth
  below too — which is why a quote counts a level. The three kinds with parts, no deeper
  than 0, cannot be: three lemmas of `False` (`ht_quote_none`, `ht_list_none`,
  `ht_levels_none`).
- OVER THE PUSHES. The tree's blocks and its bytes lie beside the allotting library's
  range (`span.shard` `beside`), and a fact of the tree is carried to a later memory by a
  keep over what the library handed out (`nds_keep_g`, `nd_keep_g`: the `grown` fact, as
  `span_keep`). ONE WORD IS LOADED BEFORE THE PUSHES AND USED AFTER — the node after a
  list's first. The fact a walk carried is of the memory now, whose own load is another
  term; and a keep carries a hypothesis, it is not among the lemmas a premise is solved
  with. So one lemma says the rest of a list in a later memory at the word loaded in the
  earlier (`nds_next_g`).
- TWO THINGS OF THE WALK. A kit hands a library's rule for a call that may nest as a pair
  of the key `SCall.CRec` in FRONT of the rules' table: `tie_rules_fail` takes a library's
  rules for a call and for a tail call and has no place for a third, and the first pair of
  a key is the one read (`flat_build.shard`). And A SPLIT BY CASES OF A TYPE WITH SEVERAL
  MOTIVES: the recursor of a type that holds a list of itself has a motive for the list,
  and a premise's hypothesis of it was counted as a FIELD, so the `cases` step was handed
  a name too many and refused; the walk reads which leading binders are motives and counts
  a hypothesis of any (`walk.shard` `tw_motives`, `tw_minor_count`). A type of one motive
  is read as before.
- THE CODE WAS RUN BEFORE IT WAS PROVEN (`test/flat_code.shard`): an engine runs the
  lexer's loop, the parser's code and the printer's by the intermediate machine on a
  memory it lays out, reads the tree back from its blocks and compares it and the text
  with what the formatter's own functions give. On 723 sources of the tree under 2,500
  bytes: the same. It proves nothing; it finds a wrong store in seconds, where a tie left
  open is found in minutes and says less. It does not hold a DESCRIPTION to the code: the
  printer's ties first stood on a tree whose every node's bytes lay in the input, which the
  parser's nodes of no bytes do not meet, and the run was the same either way — the
  parser's ties found it.
- PROVEN with no proof written: six theorems in 80 s. A wrong closing bracket planted in
  the node's code leaves its tie open.

### A tree built in place by a loop over tokens: the parser, on memory said as pieces

The formatter's parser (`v3/tools/shardfmt/print/cst.shard` from `;; ---- the parser`;
`examples/flat/cst_src.shard`, its text unchanged) folds the lexer's tokens into the tree
through a stack of open frames. Its code builds the tree WHERE IT WILL STAND
(`examples/flat/parse_ir.shard`, seventeen functions): a node joins a frame by two stores,
a closed frame's nodes are turned round where they stand, and a block is taken at a mark,
each taking tested (`docs/LAW.md` §6, 57). Twenty ties, no proof written, every one in the
form that may end early; and by hand, that the tree so left is the tree the flat printer is
tied on (`cst_stand.shard`). The code is A MODULE BEHIND A VIEW (`examples/flat/parser/`:
the twenty ties are its implementation's own, `parser/parser.shard`; its build program
`parser_build.shard`, its kit `parser_kit.shard`), and its entry and what it publishes are
the section after this one's.

- HOW THE TREE IS HELD WHILE IT IS BUILT (`cst_own.shard`, by hand, on `lib/own.shard`). A
  parser stores into blocks that are already part of a value, and that two lists lie apart
  is what pieces say. `onodes slo shi mS ns a` is ONE description by the list's derived
  size, as `nds_at` is — a recursive call under a `fun` is written applied to ALL its
  arguments, or the definer refuses it —; a node's bytes stand in a memory the claim names,
  mS, the one before the range was written (`txt_in`, only of a kind that has bytes). AN
  OPEN FRAME is six words (`oframes`, by the list of frames): its kind, the levels' bytes,
  its nodes, the frame under it, and HOW MANY FRAMES STAND FROM IT DOWN, with what holds of
  it — the count within the limit, its nodes within the limit at that depth
  (`cst_ht.shard` `fits`: a node's depth and the frames' count are within a thousand
  together) —, which a frame opened shows IN FRONT AS PIECES THAT TAKE NO BYTES
  (`(fact …)`; read by `low_held`, `fits_held`, `txt_held`): a walk finds a piece by how it
  is written, and a fact's statement names no address to find the frame by. THE PLACE
  BLOCKS ARE TAKEN (`arena h`) hides its mark: no tie states what a function leaves of it.
  Its taker is entered with the mark's word and the memory above it as two pieces, which a
  caller makes of its `arena` (`arena_parts`), and leaves a block and the `arena` again
  (`arena_take5`, `arena_take6`: room read off the taker's own test). AN ANSWER THAT MAY BE
  NONE is the word 1 (`ooframes`, `oonodes`), and the parse's answer carries that its nodes
  are no deeper than the limit.
- OPENED AND CLOSED BY KIND. A lemma that opens a piece fits it as written, and
  `(fr_nodes (FList ns))` is not written `ns`: a frame has a lemma that opens it and one
  that closes it for each kind (`oframes_open_list` …, `ooframes_close_list` …,
  `ooframes_new_list` …), all instances of one pair proven once (`oframes_both`,
  `oframes_close_gen`); a node made has one for each kind (`onodes_atom_one` …
  `onodes_blank_on`, of `onodes_make`). A FRAME'S NODES ARE HELD UNDER A SECOND NAME
  (`onodes_r`), which no lemma opens — a walk opens every piece an opener fits, before
  each statement, and a frame opened is not to open its list —: a function that reads the
  first node's kind, the node after it or that node's kind does so by a lemma of the
  closed list (`onodes_r_tag_ld`, `onodes_r_next_ld`, `onodes_r_tag2_ld`, and the tests).
- HOW THE TIES ARE STATED. For any rest R of the range, as `own`'s. A function that answers
  frames answers them as an option, `(some …)` where it cannot answer none: the loop takes
  its frames so and begins by testing them, and a function called last hands its answer on
  as written. A NODE PUSHED fits the frames' depth (`push_ok n st a`: the frames' address
  an argument nothing reads, for a walk to find the frames by). THE PARSE'S ANSWER IS A
  VARIABLE of the loop's tie and what it is an equation — `(= res (parse_o ts ost nl))`,
  `parse_o` the parse from frames that may be none (`parse_mean.shard`) —, and A STEP OF
  THE MEANING IS A LEMMA of the token's kind (`parse_lp` … `parse_comment_1`: from the
  equation of a token and the tokens after, the equation of the tokens after): `parse` is
  never opened by a walk, and the tail call's relation is the caller's word for word.
  Where the source TESTS what the code has in a word (`push_comment`'s "same line", its
  `has_node`), the tie is stated of a function that matches instead, proven the source's
  (`pc`, `pc_is`): a walk takes a meaning's `if` only in a branch of a test the code made.
  THE TOKENS are the lexer's records read forward, in a range of their own and with no
  word of the library that allotted them, BY LEMMAS STATED ONCE FOR EVERY TYPE
  (`lib/recs_as.shard` `recs_as`: a list of any type as records, the type's one function
  from a value to its record a parameter of each lemma — here `toks.shard` `tok_rec`): the
  loop's tie is stated of `(recs_as Tok tok_rec … ts)`, which the entry's `toks_at` gives
  it (`toks_as`), its induction on the tokens leaves a list written by its constructors,
  and the test of the two words, a record's three loads and the tokens after the first
  are the library's. A token's bytes are a node's text by ONE lemma for any type
  (`tok_at.shard` `recs_text`), which bytes an equation that a computation settles. They
  are carried over the parser's stores by where they lie (`recs_as_same`).
- WHAT THE WALK ASKED OF THE LEMMAS, each found by a tie left open. Its search closes a
  lemma's premises three levels deep, a cut taking none: from a return, one lemma to say
  what was left, one to make a piece, ONE more under it — so a fact a description holds
  is read inside the lemma that needs it (`fits_cons_held`, `push_ok_list_closed`), and
  what a function leaves under a word is shown in one step (`lib/own_f.shard`
  `at_left_intro`). A kit lemma's premises are settled the last first, a rule's in the
  order written: the premise that fixes what the others need stands accordingly
  (`arena_take5`: the test's answer last; `fat_tail_left_as`: the callee's tie before the
  description it gives). A piece at an address the lemma's conclusion does not fix is
  never found. A load at an offset of a piece that is not opened has the address a
  variable and an equation (`oframes_count_ld`). A hint's later split is made in every
  open case that has its variable, so the splits multiply: `push_blank`'s code is TWO
  functions (`ps_blank2`: a blank line after a blank line), whose ties split 18 and 12
  ways where the one function's split 144 and ran nine minutes.
- COMMENTS THROUGH THE QUOTES (`ps_comment_at_tie`): the loop goes down the quotes' frames
  to the first that is none and calls itself last; the meaning puts the quotes back over
  what changed. Its tie is for any rest INSIDE the induction, so the frames passed are the
  rest the hypothesis is used at, and the rule of the tail call asks that the callee's
  description give the caller's in every memory (`fat_tail_left_as`) — a goal a walk
  closes by reading the pieces and closing the quote's frame again over frames that are as
  many (`oframes_requote`, `pc_depth`).
- A TREE HELD AS PIECES STANDS (`cst_stand.shard` `onodes_stand_all`, `oonodes_stand`):
  where the memory is mS but for the range and the range lies apart from the input's
  bytes, a list held as pieces at a word is `nds_at` at that word, and the parse's answer
  is no deeper than a thousand. By hand, by induction on a bound of the list's size.
- PROVEN with no proof written: twenty theorems in under five minutes. The limit of a
  thousand made a thousand and one leaves the three ties of a frame opened open; a list's
  node made with the number of levels leaves the closing function's.
- BY HAND: `cst_own.shard` (129 theorems), `cst_stand.shard` (5), `tok_at.shard` (1),
  `parse_mean.shard` (23), 18 more in `cst_ht.shard`; the code and the claim. Checked on
  both engines (`test/compile_rel_test.sh`); the ties where the module's build runs, and
  in the session that links `flat` (`test/claim_build.sh flat`). A block's words are taken
  one at a time by three lemmas
  (`blk_first`, `blk_step`, `blk_last`), and a frame or a node opened, closed and made is
  a composition of the library's lemmas of a few lines.
- NOT HERE: memory given back (a closed frame's block and a dropped blank line's are
  left); a depth of the parser's own run (its loops call themselves last).

### Three modules, one program: the lexer and the parser behind views, and `flat` over them

`flat FILE` (`examples/flat/flat_main.shard`) reads a file, lexes it, parses the tokens into
the formatter's tree and writes each node at the top of the tree on a line of its own, by
the formatter's flat printer: the formatter's lexer, parser and printer, their text
unchanged, in ONE FILE OF THREE MODULES OF COMPILED CODE and the platform's three. The
lexer's code and the parser's are each a module behind a view, proven by its own build; the
printer's is the program's own module, with an entry of nine functions. Sixteen ties and the
file's theorem, each `auto walk`, no proof written; the file's theorem is linked on no
parameter, and the file — 14,568 bytes, the evaluator's word (`docs/LAW.md` §6, 55) — runs
on the processor.

- WHAT CROSSES A SEAM IS PUBLISHED WITH ITS LAYOUT (`docs/LAW.md` §6, 41 and 63: the
  owner's ruling for the tokens, "as the pathfinder"; for the tree the same reading, the
  builder's, which the owner called "fine for now"). The lexer leaves TOKENS: records of three words from an address up to another,
  in a range of their own, their bytes where they stand in the input. That layout is ONE
  FILE both the lexer's module and a reader of its tokens import, as two C files share a
  header (`examples/lex/toks.shard`: `tok_rec`, `recs_of`, `toks_at`; the lemmas of a
  loop over them are a library's, for any type: `lib/recs_as.shard`). The parser leaves A TREE: a node a block of five words, a list
  the chain through its nodes (`examples/flat/cst_at.shard` `nds_rep`), which is what the
  printer in the program's module is tied on. A module that changes a layout changes its
  view, and its readers are proven again; a view that hides one is not designed.
- A MODULE IS HANDED ITS MEMORY BY ITS CALLER: a range, as two words. What it does inside
  the range is its own, and what it leaves outside it is nothing (`changed_in`).
  - THE LEXER (`examples/lex/lexer_ir.shard` `lx_toks(q, k, lo, hi)`; the view
    `examples/lex/lexer`, law `lexer_tied`): handed the k bytes at q — a span in a region
    of its own — and a range of at least 48 bytes a byte and 32 (`lexer_at.shard`
    `lx_need`), it starts the allotting library there, the handle the range's last word,
    runs the loop, and answers 0 where the bytes have no reading and else the address
    after the records, which stand from the range's first address (`toks_got`, `toks_or`).
    It calls nothing outside itself and cannot fail: the room is its caller's premise.
    Five functions: the allotting library's `alloc`, its block of three words and THE
    LOOP ("Types of a meaning's own" above has how its values stand and how its tie is
    split), tied in `lexer/lexer.shard`, the end — by what the loop gave —, and the
    entry. The program `lex` is its other caller.
  - THE PARSER (`examples/flat/parse_ir.shard` `ps_tree(lo, hi, p, e)`; the view
    `examples/flat/parser`, law `parser_tied`): handed the tokens from p up to e and a
    range that holds a word at least, it makes the place blocks are taken there
    (`parser_in.shard` `arena_make`: the mark's word, and the memory under it not handed
    out), parses, and answers 1 where the tokens have no reading and else the address of
    the tree, STANDING and no deeper than a thousand (`parser_at.shard` `tree_got`,
    `tree_or`; by `cst_stand.shard` `oonodes_stand`) — or the process has ended with 75: a
    block did not fit, or more than a thousand frames stood open. Its one outside
    function is the system call.
  - WHAT A CALLER IS GIVEN (`lexes_at wx j`, `parses_at wx j`: outside function j of a run
    is that function, at any ranges) and THE RULE ITS TIE TAKES A CALL BY (`fat_lex_by`,
    `fat_parse_by`): what follows the call is tied in ANY memory that is the call's but for
    the range, with what the module left a hypothesis of its own. A rule's premises are
    settled in the order written: the numbers of the two words that name the range stand
    before the fact that says which bytes, or which tokens.
- ONE RANGE ASKED OF THE PLATFORM, CARVED (`plat/carve.shard`; `flat_ir.shard` 10 and 11).
  For n bytes read the entry asks the memory module ONCE, for ten units of u = 16 n + 4096
  bytes — no memory is the status 75 —, and hands on its parts: [a, a + 3u) to the lexer,
  [a + 3u, a + 9u) to the parser, [a + 9u, a + 10u) to the text, where the allotting
  library is started as the lexer starts it (`lib/heap_at.shard`). The grant's facts are
  shown once of the whole range, at the request (`carve_r`, `carve_w`, `carve_top`,
  `carve_low`, `carve_apart`, `carve_span`: the reader's buffer is still a span of bytes,
  beside the new range, in the memory with its zeros), and a part's are read off the
  whole's (`readable_in`, `writable_in`, `apart_in`, `beside_in`, `span_in`); a part's end
  is `a + c·u` as the code computes it, by one lemma (`carve_at`). Three units hold the
  lexer's need (`flat_kit.shard` `fx_lex_room`). NO BOUND IS PROVEN of the tree or the
  text: each block and each byte is taken where a test found room, and the file's theorem
  says "or 75" (`docs/LAW.md` §6, 57).
- THE ENTRY IS NINE FUNCTIONS, each cut where a walk must split on what a call answered:
  the arguments (15), the path opened and the file read whole (14, 13 a string's length),
  the unit (12), the request (11), the range carved and the lexer called (10), by what the
  lexer gave — no tokens is the status 4 — the parser called (9), by what the parser gave
  — no tree is the status 5 — the text's library started (8), the tree's top nodes
  printed a line each and the text written in one call (7; 6 `fl_tops`, by induction on
  the list). Each is tied in the form that may end early, within the depth 1000 — the
  parser's limit is the printer's bound —, by the word it returns alone: the ranges are
  the process's to its end. A tie's hypotheses are settled the last first, so the numbers
  of the words a callee is handed stand last. An entry's ties state the system call's
  hypothesis at every ranges, and so do the printer's.
- THE FILE (`flat_claim.shard` `flat_file_ends`): `(file_ends_deep_or flat_data 0 flat_argd
  flat_lnk flat_prog IMPORTS 15 1000 flat 75)` — after the stub the platform's input and
  output, its memory module and the reader, then the lexer's module, which imports
  nothing, and the parser's, which imports the system call (`flat_lnk`); the program
  imports the system call, `write_all`, the reader's entry, `get`, the lexer's entry and
  the parser's. It is the first file whose theorem is of a run WITHIN A DEPTH that may
  end early (`x86/file_or.shard` `file_ends_deep_or`).
- THE SESSION THAT WRITES IT checks SIX directories and links: the kernel's view, the
  platform's three, the lexer's and the parser's. Each directory's laws are run from the
  proofs its own build kept ("The proofs a build keeps"); a run asked to find searches
  each of the two modules' under THE KIT ITS OWN BUILD PROVES IT BY (`lib_build.shard`
  `link_build_by`; `flat_build.shard`), where a session's one kit for every directory
  would try each module's lemmas on the other's goals.
- WHAT IT COSTS, on the development machine. Found: the lexer's module's five proofs in 11
  minutes (the loop's all but a minute), the parser's twenty-one in 14, the program's
  seventeen in a little over 3. Kept: 6.3, 10.1 and 2.3 megabytes of text. The session that
  links replays all of it — fifty-one proofs — and writes the file in 4 minutes, holding
  20 GB. The file reads, lexes, parses and prints a source of 400 kilobytes in 10
  milliseconds.
- ON THE PROCESSOR (`test/cases.sh`, `flat`): what the file writes of each source is held,
  byte for byte, to THE MEANING RUN BY AN ENGINE (`test/flat_ref.shard`: the formatter's
  three functions as an ordinary program) — on every source of the tree, the proofs kept
  as text among them —, and its statuses: 2, 1, 4, 5, 0, a failed write's 74; 75 under a
  limit on its address space; and 75 at a thousand brackets open at once, where the
  meaning, which has no limit, prints the tree.
- BY HAND: the layout's file (`toks.shard`, 5 theorems; a reader's lemmas are the
  library's, `lib/recs_as.shard`, 10 for every type), what
  each module leaves with its rule of a call (`lexer_at.shard` 4, `parser_at.shard` 5),
  each module's lemmas of its entry (`lexer_in.shard` 9, `parser_in.shard` 9), the library
  started in a range (`lib/heap_at.shard` 5), a range carved (`plat/carve.shard` 18), the
  program's own (`flat_kit.shard` 8), the code of the thirteen functions that are new, the views, the
  claim. Checked on both engines (`test/compile_rel_test.sh`).
- NOT HERE: a view that hides a layout; a module that asks the platform for its own memory, or for more as it fills; a
  part of the range grown at another's cost — a part that fills ends the process though
  another has room —; memory given back; the tree printed as the formatter lays it out
  (`flat` prints a node on one line, a comment inside a list where it stands); a case of
  the model's runner (it gives a kernel no file).

## A library behind a view, built on its own and linked: `tell`

`tell` is `say` with no code for a string's length. Its module has three functions, and the
length is a call of its second outside function; the loop that counts stands in another
module, the string-length library (`examples/tell/strlen/`), a directory behind a view. Each
is built by its own build program with no proof written, and one file has both: it is
written by the session that links the two, and by no other.

- WHAT THE LIBRARY PUBLISHES (`strlen/mod.req.shard`). To a caller: `count_at wx j rs` — outside
  function j of a run is the library's `count`: of any string that stands in a region the run
  may read it answers the count the meaning gives (`lib/len.shard` `count_on`), the memory and
  the World as they were — and `count_at_use`, the fact a call is tied by. Neither names the
  library's code: the statement is a function's tie with the code taken out (`ext_at.shard`
  `ext_ties_at`). Of its code, as a LAW its own build proves: `count_tied`, the tie of
  `strlen_code0` in any program that has it. And for a build that links it: `count_linked` —
  an outside function that answers as the library's code runs is `count` —, proven in the view
  from the law.
- THE LIBRARY'S BUILD (`strlen_build.shard`, `lib_build.shard`). Its implementation is one
  form, `(fulfills count_tied (auto walk (induct s)))`. The build checks the directory against
  the view in a fork of its session (the toolchain's `check_open`), the reading stops at the
  law as at a claim's theorem, the walk fills it with the library's kit, and K accepts it on
  Lean's axioms and no parameter: `DISCHARGE … count_tied proved`. Ten seconds, 1.4 GB.
- THE CALLER'S TIES (`tell_claim.shard`). Each has ONE hypothesis about the library,
  `(hlen (count_at wx 1 rs))`, beside the one that outside function 0 is `write_all`. The walk
  closes the call by the rule of an outside function tied at a World (`at_ext_pure`), its
  premise by `count_at_use` from the hypothesis and the string's representation. No lemma is
  about the library's inside, no proof is written for the call, and nothing in the walk was
  changed for it; the program's kit is `say`'s with that one lemma, and without the library's
  meaning among its source functions.
- THE FILE (`x86/file.shard`, `tell_file_ends`). After the start-up stand the system call's
  code, the platform's module, the library's module, the program's: what stands before the
  program is `(LThen io_lnk strlen_prog nil)` — the library imports nothing —, and the
  program imports `(list (Prod.mk 1 0) (Prod.mk 2 0))`, `write_all` and the library's
  function ("A file of several modules" below). The program's run is given, for its outside
  function 1, the library's RUN (`ext_at.shard` `run_ext`): the entry's tie asks that this is
  `count`, which is `count_linked`; and that the library's code realizes that answer is the
  module's theorem of the library with one law of a seam (`x86/file.shard` `ext_realizes`).
  In the program's own build K accepts the file's theorem on Lean's axioms and on what the
  three views state — the kernel's, the platform module's law and the library's, parameters
  (`params=…,compile.plat.io.wl_at_tie0,compile.examples.tell.strlen.count_tied,…`): that
  session has opened none of them. 93 s and 9 GB.
- WHERE THE EXECUTABLE IS WRITTEN. A theorem that rests on a law says what the file does IF
  the law holds of the library's code, and K accepts it whatever that code is. So a file is
  written only of a theorem K holds on NO parameter (`claim_build.shard` `cb_held`): the
  program's build alone, asked for the file, writes none, names the parameters, and exits 1.
  THE LINK IN THE LOGIC (`tell_link.shard`, `lib_build.shard` `link_build`) is the session
  that writes it: the program's build and the check of the three directories in one session
  (`v3/os/world`, `plat/io`, `examples/tell/strlen`), K's check of every theorem once more
  with each law its proof —
  `LINK … tell_file_ends axioms=Classical.choice,Quot.sound,propext params=` — and, after
  that record, the bytes: 1288. Each library's law is PROVEN again in it — run from the
  proofs the library's own build kept ("The proofs a build keeps"), K checking each; the
  toolchain's link takes no kept check of a library in its place (`link_kept`), so it is the
  proof that is kept and not the verdict. With
  a library whose loop counts two a byte (`test/badlen/`, and `tell`'s claim word for word
  against it, `test/badtell_claim.shard`) K still accepts the program's file theorem on the
  law; the library's own build leaves the law open, so does the link's session — its record
  of the file's theorem is left on that law —, and no file is written
  (`test/seam_link.sh`). The owner's ruling, after a first
  build that wrote the file of the conditional theorem: `docs/DECISIONS.md`.

The fact published at this seam is stated against the MEANING under a representation — where
a string stands, the call answers the meaning's count — with no low form between. That is the
owner's ruling for a seam (`docs/LAW.md` §6, 41; `docs/COMPILE.md` §5): a low form is a
module's own, to keep or not. The answer of a compiled function by choice and the link for
one library are recorded in `docs/DECISIONS.md` as chosen here and not ruled by the owner.

## A file of several modules

A program's file is a list: the start-up, the system call's code, each library's module,
the program's (`x86/file.shard`; `lnk.shard` names no machine).

- WHAT STANDS BEFORE A MODULE is an `Lnk`: the system call's code alone (`LStub`), or a file
  so far and then a module with its IMPORTS (`LThen`). An import is a pair, the position of
  the part that has the function and the function's index there; positions count from the
  system call's code, 0. A module's outside function j is its import j: the kernel is
  `(Prod.mk 0 0)`, imported like any other, and a module that calls no system call imports
  none. The platform's module on the system call alone is `plat/io_ir.shard` `io_lnk`: its
  `write_all` is `(Prod.mk 1 0)`, its `read_all` `(Prod.mk 1 1)`.
- THE ANSWERS (`lnk.shard` `lk_ans`, `lk_wx`): the system call's code answers as the kernel
  does; a module's function answers as its own run does (`ext_at.shard` `run_ext`), its
  outside functions the answers of its imports. On a file that is written out both compute:
  what outside function j of a program IS is settled by `rfl`, and all a build is handed of
  the link is, for each function a program imports, its library's lemma that an outside
  function which answers as that code runs is what a caller is given (`writes_linked`,
  `reads_linked`, `count_linked`; `start_kit.shard` `start_links`).
- THE LAYOUT (`x86/file.shard` `lk_place`), by computation: the system call's code first,
  each module compiled by the pass at the end of what stands before it, given the entry and
  the stack need of each of its imports. A program carries the WHOLE of each module it
  imports from: every program here holds the read loop, 268 bytes, and one calls it.
- THE THEOREM, proven once by induction on what stands before the program
  (`lk_parts_realize`): every function of every part realizes its answer at its entry — the
  system call's code by its own theorem, a module by the module's theorem with the parts
  below it as its outside functions —; then the program's module the same way, at the depth
  its file's statement names (`lk_mod_deep`), and the start (`file_ends_core`). A file's
  statement is one line of a claim: `(file_ends_as DATA ROOM ARGD LNK PROG IMPORTS I MEANING)`,
  `file_ends_deep` with a depth before the meaning, `file_ends_plain` of a program of no
  argument.
- `show` (`examples/show/`) OPENS A FILE AND READS ALL OF IT, on FOUR parts: the system
  call's code, the platform's input and output, its memory module, and the reader, which
  itself imports from the three before it (`plat/whole_ir.shard` `whole_lnk`: `(LThen
  io_mem_lnk whole_prog (list (Prod.mk 0 0) (Prod.mk 2 0) (Prod.mk 2 1) (Prod.mk 1 1)))`).
  `show` imports the system call, `write_all`, the reader's entry and the memory module's
  `put` — `(list (Prod.mk 0 0) (Prod.mk 1 0) (Prod.mk 3 3) (Prod.mk 2 1))` —, calls `open`
  itself, has the reader read the file, writes the buffer's bytes and gives the buffer
  back. What its entry assumes of the reader is closed in the file by the reader's link
  (`wholes_linked`), whose own premises — what the reader's outside functions are — are
  closed by the links of the modules under it, each at every ranges (`gets_linked`,
  `puts_linked`, `reads_any_linked`): the file step's search goes down the chain of
  modules as it goes down a lemma's premises. Its file has no data and no room: 3,143
  bytes. What it writes is proven from the calls' laws with no model named
  (`show_says.shard` `show_shows`, over `os/whole.shard` `read_rounds_reads`): where the
  process still runs after it, there is a file at the path, and — of a file of fewer than
  2^63 bytes — the output is what was there before and then all that the file holds.
- `flat` (`examples/flat/`) is on SIX parts: those four, then the lexer's module, which
  imports nothing, and the parser's, which imports the system call (`flat_claim.shard`
  `flat_lnk`: `(LThen (LThen whole_lnk lexer_prog nil) ps_prog (list (Prod.mk 0 0)))`); it
  imports `(list (Prod.mk 0 0) (Prod.mk 1 0) (Prod.mk 3 3) (Prod.mk 2 0) (Prod.mk 4 4)
  (Prod.mk 5 17))`. What its entry assumes of the lexer and of the parser is closed by
  their links (`lexes_linked`, `parses_linked`), the parser's own premise — that its
  outside function is the system call — by computation. 14,568 bytes.
- NOT HERE: a LIBRARY's function whose run opens a call that may nest (an answer is a run at
  the depth 0); a part that is neither the system call's code nor a compiled module; leaving
  out a function or a module that nothing calls.

## The compile system and its libraries

How a value stands in memory, and how memory is allotted, is a LIBRARY's and no part of how
shard is compiled (`docs/LAW.md` §6 ruling 37: a project is locked to no scheme). The line, in
this directory (the compile system's own files stand at its top level and in `x86/`, the
libraries in `lib/`):

- THE COMPILE SYSTEM'S OWN: a file's data as one range of words (`stretch.shard`), the
  intermediate language and its laws (`ir.shard`, `ir_laws.shard`), the statement of a tie and
  a rule for each statement form (`tie.shard`, `tie_at.shard`, `ext_at.shard`; a tie whose
  answer is a relation, `tie_r.shard`; one whose relation is of the mapped ranges too,
  `tie_g.shard`, and on it the tie that may end early in a failure the code declares,
  `tie_f.shard`, with what a caller is given of an outside function tied so, `ext_f.shard`;
  the kernel's call, `sys.shard`, and its `open` in a tie that may end early,
  `sys_f.shard`), the words'
  arithmetic (`num.shard`), the pass with its proof, the file's theorem — with its form
  for a program that may end early, `x86/file_or.shard` — and the start
  (`x86/`), and the steps of a build (`walk.shard` with its prover, `keys.shard`,
  `pieces.shard` and `judge.shard`; `file_walk.shard`, `stop_walk.shard`,
  `claim_build.shard`). A tie says what code answers and leaves a CONDITION on the memory
  left, any predicate; none of these files names a representation, a buffer or a way to
  allot memory, and the source of a program never mentions memory.
- A LIBRARY: definitions of how values stand in memory, lemmas of them proven by hand, the
  intermediate code of its operations where it has any, and its pieces of a kit — the lemma
  names a walk may use, and what a start hands over (`start_kit.shard`). In `lib/`: `rep.shard`
  with `start_rep.shard` (a string, a list of strings, the argument block, bytes of a word,
  a scratch word, a buffer of words), `len.shard` (a string's counted length),
  `fill.shard` (a list a function makes in a buffer its caller gives; room), `region.shard`
  (a region with a mark, and a chain of cells built in it), `tree.shard` (a tree of `sx.shard`'s type as blocks of four words,
  followed), `grow.shard` (such a tree built at a mark), `scan.shard` over `text.shard`
  (such a tree read from a text), `heap.shard` (an allotting library behind shared names),
  `shape.shard` (a layout said by a description, for any type), `span.shard` (bytes read,
  as a loop takes them, in a region of their own beside the allotting library's),
  `heap_f.shard` (the allotting library's rule for a caller that may end early),
  `heap_at.shard` (that library started in a range its holder is handed), `recs.shard` (lists as linear memory: an open token a stretch
  of the input, tokens an array of records and a text an array of bytes, each open at the
  allotting library's mark), `recs_as.shard` (a list of any type read as records, its
  lemmas stated once for every type), and `own.shard` with `own_at.shard` and `blocks.shard` (memory
  that code overwrites, said as pieces that lie apart; a pool that gives blocks back, with
  `blocks_reg.shard`, such a pool made where a region stands). A
  program's build program chooses: it names the lemmas and joins the pieces.
- HELD (`compile/test/compile_file_test.sh`, by reading the files): the compile system's own
  import nothing but each other, the machine's model and the toolchain; the steps of a build
  name no constant of this directory but a tie's rules, the numbers' lemmas and the file's
  theorem, and no representation by its bare name.
- FIVE LIBRARIES THAT MAKE VALUES stand on these files: `fill.shard` (bytes in a caller's
  buffer), `region.shard` (cells allotted at a mark), `grow.shard` with `scan.shard` (a
  tree's blocks at a mark, read from a text), `heap.shard` with `shape.shard` and
  `recs.shard` (blocks, records and bytes allotted behind shared names) and `own.shard`
  with `blocks.shard` (blocks of a pool taken, written in place, given back and used
  again). The second came with two changes of the walk and the third with one, none of
  which names a library ("A region with a mark", "A tree built" above); the fourth with a
  second form of the tie, whose answer is a relation, its rules a table of the walk's, a
  hint of a claim, and — for a list as linear memory — splits in a row and the denial of a
  test the code did not make ("Types of a meaning's own" above); the fifth with a mechanism
  of the walk's that names no library — a fact made of pieces is read, its names a row a kit
  hands over ("Memory a program overwrites" above). A pool of blocks was first built with
  no change of the walk at all, its state one predicate of the whole memory; it is the
  fifth's now (`docs/DECISIONS.md`).
- NOT SHOWN: boxes on a heap that gives memory back. Where a library presses: in the tie
  the first three stand on, the answer is a TERM, so an address must be a function of what
  is known (a mark, a tree and the mark it was built from) — the fourth's and the fifth's
  tie answers a relation, and no address is a term there —;
  and a module's view states the representation of a value that crosses its seam by
  PUBLISHING ITS LAYOUT (`docs/LAW.md` §6, 63; "Three modules, one program" above): a view
  that hides one is not designed (`docs/COMPILE.md` §8, `docs/LIBRARIES.md` §5).

## Files

Where a file stands says how long it is meant to stay. THIS DIRECTORY is the compile system:
what every program compiled by it goes through. `x86/` is its pass to instructions, with the
proof. `lib/` holds LIBRARIES — how a value stands in memory, how memory is allotted — which a
program's build chooses among and a project may replace. `examples/` holds one directory a
PROGRAM: the tree's standing evidence of what a client writes for each kind of task
(`examples/README.md`, and a README in each). `test/` holds the tests and the programs that
are tests of the pass and no example of a client's work. Elsewhere in this document a file of
an example is named bare (`rev_claim.shard` stands in `examples/rev/`), and so is a library's
(`rep.shard` is `lib/rep.shard`).

### The compile system (this directory)

| file | what it holds |
|---|---|
| `ir.shard` | the intermediate machine: expressions (a constant, a local, an operation of two, a load of a word, a load of a byte), statements in tail form (a local set, a store, a call, a two-way branch, and at each leaf a return or a tail call — no loop: a loop is a function's tail call of itself), a function (`IFn`: parameters, further locals, a body), ONE run by a fuel, with what is outside a process (`wrun`, `wends`, `wfn_ans`), in which an external's answer is an outcome; and, for code that names nothing outside, its answer as a word and a memory for every outside (`iends`, `fn_ans`: definitions over that run). No proof: the pass reads this file |
| `tie.shard` | a function tied to its code: the statement of a statement's run and of a function's (`ties`, `fn_ties`: the outcome is the value's, a word and a World, under a condition on the memory left), the two conditions functions give (`unchanged`, `changed_in`), and a rule for each statement form — `tie_ret`, `tie_let`, `tie_store`, `tie_if_true`, `tie_if_false`, `tie_tail`, for a call of what is itself tied `tie_call`, `tie_ext` and `tie_call_same` (a callee that leaves the outside as it was), and `tie_weaken` for a weaker condition |
| `tie_at.shard` | the tie AT A WORLD (`ties_at`, `fn_ties_at`: `tie.shard`'s tie for any outside whose World is a given one; at an outside's own World it is that tie, `fn_ties_at_use`), and a rule for each statement form over it, each proven from `tie.shard`'s and made to be applied by name with nothing written — `at_fn`, `at_ret`, `at_let`, `at_store`, `at_if_true`, `at_if_false`, `at_if` (both sides, each under what the comparison answered), `at_tail` (the callee keeps its condition and World: an equation between the Worlds, stated before the callee's tie is asked for, and `cond_gives`, with `cond_gives_refl` and `changed_gives`), `at_call` and, for a callee that leaves the memory as it was, `at_call_kept` and `at_call_pure` (the outside too); the facts about a condition a walk applies, stated in the condition's word (`unchanged_refl`; `changed_refl`, `changed_put64`; `changed_same` for a lemma that asks in the model's); the World of a value written as a pair (`pair_world`); the rule of an outside function is its file's (`plat/wa.shard` `at_put2`; `ext_at.shard` `at_ext`, of any function tied at a World); and `left_any`, the condition that asks nothing of the memory left |
| `tie_r.shard` | A TIE WHOSE ANSWER IS A RELATION: the code returned SOME word and left a memory that a relation of the two holds of (`tied_r`, `ties_r`, `fn_ties_r`) — what a function that returns an address it made is tied with, no formula for the address —, a rule for each statement form (`tr_ret`, `tr_let`, `tr_store`, `tr_if_true`, `tr_if_false`, `tr_tail`, `tr_call`, `tr_weaken`, `tr_fn`), a call of a function so tied from code tied as `tie.shard` has it (`tie_call_r`), and the same AT A WORLD in the form a walk applies (`ties_rat`, `fn_ties_rin`; `rin_fn`, `rat_ret`, `rat_let`, `rat_store`, `rat_if_true`, `rat_if_false`, `rat_if`, `rat_tail_in` with `rel_gives`, `rat_call_in`, `rat_call_same`, and from the other tie `at_call_rin`, `at_call_r_same`). `tie.shard`'s tie is the case of one word and a condition (`tied_r_end`, `tied_end_r`). 26 theorems, by hand; names no representation |
| `tie_g.shard` | A TIE WHOSE RELATION IS OF THE RANGES TOO: the code returned a word, a memory and ranges a relation holds of (`tied_g`, `ties_g`, `fn_ties_g`) — what the statements inside a function that asks the kernel for memory and gives it back are tied with: what follows a grant is entered at more ranges and must leave the function's —, `left`, the relation of code that leaves the ranges as it was entered with, by which the relational tie is this one (`tied_g_of_r`, `tied_r_of_g`), and a rule for each statement form (`g_fn`, `g_ret`, `g_let`, `g_store`, `g_if_true`, `g_if_false`, `g_weaken`, `g_tail`, `g_call`, `g_ext`). By hand; names no representation |
| `tie_f.shard` | A TIE THAT MAY END EARLY: the code's run is tied to the meaning's World, or to a World of a process that stopped on the way — exited with a declared status, or ended by the kernel — having written what a World the meaning's grows from had written (`way`); the statement form over `tie_g.shard`'s (`ties_fat`), the function form with the ranges left as they were (`fn_ties_fin`), and the rules a walk applies (`fin_fn`, `fat_ret`, `fat_let`, `fat_store`, `fat_if`, `fat_exit`, `fat_call_in`, `fat_call`, `fat_call_word` with `at_word`, a known word under a condition, `fat_tail_in`) A FUNCTION THAT LEAVES OTHER RANGES than it was entered with is tied by a relation of the ranges it returns at (`fn_ties_fg`, `fn_ties_gin`; `gin_fn`, `gin_of_fin`), and a return has a rule for any relation (`fat_ret_g`); and `word_only`, the relation of a function that KEEPS what it was granted — the word it returns, at whatever memory and ranges —, by which an entry that gives nothing back is tied |
| `map.shard` | MEMORY FROM THE KERNEL, IN A TIE: the rule of a call of `mmap` and of `munmap`, each taken by what the kernel answered — the range granted, an error, the process's end — (`fat_map_by`, `fat_unmap_by`, `fat_exit_any`; the code's outside function is the kernel's call at EVERY ranges); what a granted range gives — its first word mapped to read and write, clear of all that was mapped (`granted_st0`, `granted_ld0`, `granted_clear0`, `seg_out_granted`) —, the tests of the words the two calls answer (`map_got_test`, `map_err_test`, `unmap_err_test`); and THE MEMORY GIVEN ON ALL THAT WAS MAPPED (`kept_on`, `kept_zero`, `kept_put64`): what code that maps memory, writes it and gives it back leaves |
| `walk.shard` | THE WALK, a library on the toolchain's view (`v3/meta`): `tie_walk STATE GOAL CX` advances a goal that is a tie at a World as far as the rules go by the shape of the code and answers the state with what is left open (each open goal with the rules applied down to it, the rule it is a premise of and which premise) and notes; a test of the code that no rule settles is walked both ways and the meaning's own test settled in each side (`tw_both`, `tw_settle_all`) — and, once a side has learned by an equation which number a local is, a test of the meaning's that the code did not make is denied by linear arithmetic (`tw_denied`); `tie_walk_splits` splits first on the locals a claim names, one split after another — by induction or by cases, the cases read from the local's type (`tw_arms`: a list, a number, a type of the meaning's own, one that holds a list of itself among them — `tw_motives`), each case of one split by the next, the goal's binders introduced as far as a later split's local (`tw_intro_to`), an arm's fields under the names the claim gives (`TwSp`) —, `tie_walk_count` is by induction on what the meaning counts on, the measure read from the meaning's function (`tw_wf`); `tie_explain` says what the first moves make of an open goal — of a hypothesis that applies, which of its premises do not close — and `tie_explain_form`, of a statement no rule closed, what each rule of its form left; `tie_cx` makes what a project hands it (`TwCx`) — the rules of each form (`tie_rules`; `tie_rules_exts` for a module with more than one kind of outside function; `tie_rules_rel`, the same with `tie_r.shard`'s rules beside each form's and a library's own rules of a call and of a tail call, tried before the general ones), the kit, the keeps, its source functions' names, and the search its side goals go to (`judge.shard` `TwHunt`) — and reads each lemma's key (`keys.shard`: what it concludes) from the session; the library's own lemmas of a test (`tie_tests`) and of numbers (`tie_nums`) join every walk; FACTS SAID AS PIECES — where a kit's rules have the row `tie_pieces` makes (the head of a library's fact `(F lo hi M A)`, its connective, its word's piece, the lemmas by role), a piece is opened before a statement is walked by a lemma that concludes the fact's other name (`tw_open_all`), at a store the fact goes to the new memory by the library's one lemma (`tw_carry_own`), and a fact that the memory is an earlier one but for a range, its head the row's `since`, is carried to the memory now (`tw_since_now`); with no such row none of it runs. A premise no rule walks goes through ONE DOOR (`tw_solve`) — and so do the premises of what settles a meaning's test, a fact to carry, the file's facts (`file_walk.shard`) and the cases of a fact of the meaning (`stop_walk.shard`) — to the prover, the three files below: the toolchain's search over the prover's judge (`judge.shard`), which the context holds; behind the door a refused step answers its symbol alone (the view's `proof_quiet`), the text of a refusal, which a search throws away, not built |
| `keys.shard` | A FACT'S KEY, A KIT KEYED, AND WHAT IS TRIED ON A GOAL, the first file of the walk's prover: a key (`TwKey`: the constant at the head of what a fact concludes, and for an equation at the head of its left side); a kit's lemma keyed (`TwL`, `tw_keyed`: its key, what it concludes as written, its room and its needs, read once from the session); which hypotheses and lemmas are tried on a goal (`tw_fit_hyps`, `tw_fit_kit`: the key fits, a level is left for the lemma's premises or it has no more room than the target has binders, its stores fit the goal's as written, and each of its needs may close); a goal made ready (`tw_ready`); and a search's goals and answers (`TwG`, `TwR`, `TwA`, `TwF`; its depth and its count of steps, `tw_depth`, `tw_budget`). It searches nothing |
| `pieces.shard` | FACTS SAID AS PIECES, FOR A SEARCH, the second: the names a kit's row hands over, read back (`TwPc`), and the three ways a search takes on a goal of that head — the fact READ from the hypothesis of the same range and memory (`tw_own_goal`: the pieces wanted matched by head and address, brought to the front by the row's one lemma for any place — `tw_pick_by`, the pieces before it built as a list term —, the rest what is left), a piece MADE by a lemma of the kit (`tw_fit_own`), the goal CUT at the first piece it wants that no fact has (`tw_cut_step`; a cut takes no level of the search's depth). It names no library |
| `judge.shard` | THE WAYS AND THE JUDGE, the third: the ways of a goal (`tw_ways`, `TwWay`) — the words read off the environment (`tw_words`), the computations, the hypotheses and the kit's lemmas whose key fits, arithmetic, and for a fact said as pieces `tw_piece_ways` —, a way applied by `tw_way_step`, what it leaves by `tw_way_left`; and the judge the toolchain's search asks (`tw_hunted`; `v3/search/README.md`): the search decides which way at each state — one walk, depth first, a way taken or skipped for the next —, this file answers each step with the elaborator, and a step is taken once. It applies no lemma that must leave a premise where no level is left for one, none with a premise only a fact closes where no hypothesis of the goal and no lemma of the kit has that premise's key, tries no fact on an equation of two different numerals (`tw_refuted`), and closes a goal with no unknown alone, searching it once: such a goal has ONE way under the judge, a search of the goal's own begun and ended inside that step (`tw_j_alone`) |
| `outline.shard` | THE OUTLINE OF A PROOF, the goal the walk hands the search: a path — at each state a way taken, or skipped for the next —, and the three functions whoever asks answers: how many goals a state has open, how many ways its first goal has, and the state after a way. It imports nothing |
| `claim_build.shard` | THE BUILD OF A CLAIM, a library a project's build program calls (`claim_build NAME KIT WORLD`, the whole of its `main`): each file of the command line built as a module in memory in one session (the view's `module_open`, `add`), named as the file's place under the root spells so that a later file's import finds it — each import passed as a build passes one (`need_load`), the facts of the meaning stated where the file's first theorem stands (`stop_walk.shard`), each `auto` answered by the walk, for a file's theorem by `file_walk.shard`'s step, for a fact of the meaning by `stop_walk.shard`'s (`theorem_close`), or left with what is open shown —, K's record of each theorem printed; with `--write PATH` the file an accepted theorem states is written, after K accepted that the file function answers the bytes read and the toolchain's evaluator gave the same for the same term (`program_value`) — or, of a file past some eight thousand bytes, where K's reduction gives out, of the evaluator's bytes, the build saying whose word they are (`docs/LAW.md` §6 ruling 55) —; the outline's program is loaded into the session first and each walk gives its side goals to the toolchain's search (`walk.shard` `tw_solve`) — a question whose search cannot start is left, and its line says why —; what the project hands it is its kit (`CbKit`: the rules, the lemmas, the keeps, the source functions, what its start hands over and the forms of a file's theorem its libraries bring); what a claim's author writes after `auto` is read here (`(induct X)`, `(cases X)` — a tie may name several, made in the order written, and one may name an arm's fields for a later one to split on, `(cases st (LStr s esc)) (cases esc)` —, `(count X)`, `(file)`, `(uses TIE…)`, and `(open F…)`: functions of the meaning that one tie's walk opens beside the kit's source functions); under a question left open each goal is shown with the facts it holds (`      : `). HOW A QUESTION IS ANSWERED is the run's way ("The proofs a build keeps"): from the proofs kept beside the file, each run on its goal by `theorem_by` — the default, which searches nothing —; by the walk, in a run asked to find (`--find`); or, in a run asked to fill (`--fill`), by the kept proof that fits and else by the walk, what it found written as source and kept (`cb_respond`, `cb_found`, `cb_settle`, `cb_kept_text`, `cb_kept_write`; `--kept FILE`: where the kept file stands, if not beside the claim) |
| `start_rep.shard` | what a start hands an entry, as the representations a tie's hypotheses are written in: n bytes of a data word (`start_bytes`, `start_bytes_in`; of the word after, `start_bytes_next`), the argument block (`start_args`), a scratch word (`start_cell`), a buffer of several of the data's words with its region's facts (`start_buf`, `start_buf_top`, `start_buf_readable`, `start_buf_writable`, `start_buf_apart`, `start_buf_apart_r`, `start_buf_under_args`), and a region's facts — under the top (`start_word_top`), readable and writable (`start_word_readable`, `start_word_writable`, `start_args_readable`, `start_data_readable`), apart (`start_words_apart`, `start_words_apart_r`, `start_word_under_args`); every data parameter is implicit and the premise that settles the unknowns stands last, for a search that solves the last first |
| `file_walk.shard` | THE FILE'S THEOREM FOUND, a library on the toolchain's view: `file_walk STATE GOAL CX USES` applies `x86/file.shard`'s theorem for the statement, closes its last premise by the entry's tie — the tie's premises together, by the walk's search, the representations first; then the tie's word shown to be the status the meaning gives, by computation or by a lemma of the kit — and which function the entry is by computation (the facts of the assembled file are no premise: `x86/file.shard` `pf_out`); `FwStart`, what a kit hands it of a start: the lemmas of what the start hands over, the representations' names, and the FORMS of a file's theorem its libraries bring (`FwForm`: a statement's head, the theorem that gives it, the function that answers the file's bytes or nothing and how many of the statement's arguments it takes; `x86/file.shard`'s three and `x86/file_or.shard`'s two are this file's own). It names no representation itself |
| `start_kit.shard` | WHAT A START HANDS OVER, FOR A KIT: the pieces of `FwStart` for the libraries here — `start_words` (bytes of a data word, the argument block, a scratch word: `rep.shard` over `start_rep.shard`), `start_bufs` (a buffer of several words), `start_links` (what each library's view gives of a function a program imports, linked: the lemmas an entry's tie is met by in a file), `start_keeps` (the file's forms for an entry that keeps what it was granted, of a run of no depth and of one within a depth: `x86/file_or.shard` `fn_gives_or_kept`), `start_with`, `start_none` — which a build program joins and hands over as its kit's last part |
| `stop_walk.shard` | THE FACTS OF A MEANING, MADE, a library on the toolchain's view: `stop_forms STATE FNS` states, as theorems with the proof `auto`, what a build wants of the functions of a meaning — of one that takes a World and gives one, that it gives the World of a process that has stopped back (`F_stops`); of one that gives a word and a World, the word, where its equations give one closed word (`F_status`; of a status that differs nothing is stated, and a tie says it as the meaning does) —, read from each function's type and equations, in the order a function's fact stands after its callees'; `stop_walk`, `stop_walk_list` and `stop_walk_count` find a fact's proof: the split on the argument the function matches on (of any type by name: its cases are read from the type), or the induction on the argument its measure counts on (`st_count`), each case in normal form and closed by the walk's search; `stop_lemmas`, the lemmas the step brings to a kit, the outside's of a write and of a test |
| `num.shard` | WORDS AS NUMBERS: a word x stands for a number a where `(= (w64_val x) a)` (and a word less a literal, the literal added back: `num_sub_back`). What each answer of each comparison says of two words' numbers (`ltu_says`, `ltu_denies`, … for `CLtu`, `CGeu`, `CEq`, `CNe`), and the same as the fact a meaning's test states of the numbers the words stand for (`test_…`, with what "below 1" says of a count); the word of a number computed — a sum below 2^64, a literal added or taken, a difference that is there, a count one less (`num_…`) —; and a count that falls (`…_falls`). The premise that names the words stands last in each, a bound first: a walk's search solves the last premise first |
| `PRODUCER.md`, `claim_check.sh` | what a producer of a claim is told, as it is handed to a model; and the check it runs, a minute or two a turn — the build program loaded checked against the view and run on the claim, each file's parentheses counted first; the executable written where the claim states its file |
| `short.shard` | A PROGRAM THAT REFUSES SOME INPUTS: `(or_short NEED LIMIT STATUS MEANING)`, the meaning of a file whose code does what a source says only where what the arguments need — a number the lowering states of them — is under a limit it tests at its entry, and ends with a status of its own for the others before anything is done; a file's theorem stated of it says which inputs are refused. It names no way of allotting memory |
| `sys.shard` | THE KERNEL'S CALLS AS ONE OUTSIDE FUNCTION, the system call: its answer AT THE RANGES OF THE MOMENT on what is outside the process (`sys_ext`: `write`, `read`, `open`, `exit`, each by the kernel's next answer, and `mmap` and `munmap`, each by its next MEMORY answer: a range granted — its address the word, its bytes zeros, the ranges with it first —, or given back — the ranges without it —, an error, or the process's end; `sys_ext_inv`, what the answer is where it has an outcome), that the answer's outcome is tied to the view's call at the World of what is outside (`v3/os/world`), and the rule of a call of each in a function's code — `at_sys_exit`, and `at_sys_write_by`, `at_sys_read_by`, `at_sys_open_by`, which take a call by what it answered: each way it can answer is walked |
| `lnk.shard` | WHAT A MODULE IS LINKED AGAINST: `Lnk`, what stands before a module in a file — the system call's code, then modules, each with its imports, a position and a function's index —; `lk_ans`, the answer of a function of a part, and `lk_wx`, the outside functions of a module that stands on a file with its imports. Both compute on a file written out. Nothing in it names a machine |
| `plat/` | THE PLATFORM'S MODULE, `write_all` and `read_all` compiled: `wa.shard` (the write loop over the system call in the intermediate language; what a caller is given of it, `writes_at`; the rule of a call of it, `at_put2`), `rl.shard` (the read loop, and the lemmas its tie is made with), `wl.shard` (the write loop's), `io_ir.shard` (the module of the two, `io_prog`; where it stands in a file, `io_lnk`; what a caller is given of `read_all`, `reads_at`, `reads_use`), `io/` (THE VIEW: the two loops' ties as laws, and of them the ties a caller's proof asks for and the links, `writes_linked`, `reads_linked`), `io_kit.shard` (the module's kit, and what a program's kit is handed of it for its file), `io_build.shard` (the module's own build) AND THE PLATFORM'S MEMORY MODULE (`docs/LAW.md` §6 rulings 49 and 53): `mem_ir.shard` (its code, `get n` and `put a n` over the kernel's `mmap` and `munmap`, and where it stands in a file, `mem_lnk`), `ma.shard` (what a call does, as relations of the word, the memory and the ranges — `mem_gave`, `mem_gone` —; the count of whole pages a request comes to, `pages`, with the lemma that the code's word is that count; what a caller is given, `gets_at`, `puts_at`; the rules of a call taken by what it answered, `fat_get_by`, `fat_put_by`), the view `mem/` (the laws `get_tied`, `put_tied`, their proofs the module's own build's, and the links `gets_linked`, `puts_linked`), `mem_kit.shard`, `mem_build.shard` AND THE READER OF A WHOLE FILE INTO MEMORY THAT DOUBLES (`docs/LAW.md` §6 ruling 53): `whole_ir.shard` (its code, four functions over the system call, the memory module and `read_all`, and where it stands in a file, `whole_lnk`), `wh.shard` (the copy as the code makes it, `cp`, and what it comes to; the buffer, `whole_at`, and what `ensure` and the rounds leave, `roomy`, `whole_got`; the lemmas of the buffer grown, of a round and of the return; what a caller is given, `wholes_at`, with the rule of a call taken by what it leaves, `fat_whole_by`, and the lemmas of a caller that holds the buffer), `io_f.shard` (the rules of a call of `read_all` and of `write_all` in a tie that may end early, at any ranges: `fat_read_by`, `fat_write_by`), the view `whole/` (ONE law, the entry's tie `whole_tied`; the three ties under it in the implementation; the link `wholes_linked`), `whole_kit.shard` (the module's kit; one kit for a session that links a program with the three modules, `whole_link_kit`; what a program's kit is handed), `whole_build.shard`; `io_ir.shard` and the view `io/` also say the two functions AT EVERY RANGES (`reads_any`, `writes_any`, with their links) AND ONE RANGE ASKED OF THE MEMORY MODULE, CARVED INTO PARTS: `carve.shard` (the word of a part's end, `carve_at` over `num_mul_lit`; a part of a range a run may read or write, of a region apart from the whole, of a span beside it — `readable_in`, `writable_in`, `apart_in`, `beside_in`, `beside_under`, `span_in` —; what the grant gives of the range's first n bytes — `carve_r`, `carve_w`, `carve_top`, `carve_low`, `carve_apart`, `carve_span` —; and of the reader's buffer, a file's bytes as a span beside no range yet, fewer than a process has addresses, their range still the run's to read under one granted after it — `whole_span0`, `whole_len_lt`, `readable_under`: 18 theorems, by hand; `flat`'s and `lex`'s) |
| `ext_at.shard` | AN OUTSIDE FUNCTION TIED AT A WORLD: `ext_ties_at` — outside function j of a run answers an outcome that is the value's, a function's tie with the code taken out — and the rule of a call of one that leaves the memory and the World as they were (`at_ext_pure`), applied by a walk with the callee's fact a premise a kit's lemma gives; a run has one outcome (`wends_one`, `wfn_ans_one`); `run_ext`, THE ANSWER OF A COMPILED FUNCTION CALLED FROM OUTSIDE ITS MODULE — its run's outcome where it has one, by choice (`run_ext_is`, `run_ext_inv`) —; and `ext_of_tie`: where an outside function answers so, the function's tie is that outside function's. Names no machine |
| `ext_f.shard` | AN OUTSIDE FUNCTION TIED BY A RELATION OF THE RANGES TOO, THAT MAY END EARLY: `ext_ties_gat` — outside function j, called at the ranges of the moment, has an outcome a relation of the word, the memory and the ranges it leaves holds of, at a World on the way to the function's —; the link from a function's tie (`fn_ties_gin`) to that fact of an outside function that answers as the code runs (`ext_of_tie_g`); the rule of a call of one that leaves the World as it was (`fat_ext_g`: what follows is entered at any word, memory and ranges the relation holds of) and of one that leaves another World (`fat_ext_gw`); and the rule of a call, inside a tie that may end early, of an outside function tied at a World (`fat_ext_at`). Names no way to allot |
| `sys_f.shard` | THE KERNEL'S `open`, AND AN EXIT THE MEANING MAKES, IN A TIE THAT MAY END EARLY: the call as an outside function tied at a World (`opens_ext`), the rule of an `open` taken by what it answered — a descriptor below 2^31 that is open with all of the file to give, or an error; the facts from the kernel's promise of `open`, had where the process still runs (`fat_sys_open_by`) —, and the rule of an exit that is the meaning's own (`fat_sys_exit`) |
| `lib_build.shard` | THE BUILD OF A LIBRARY BEHIND A VIEW, a library a library's build program calls (`lib_build NAME KIT WORLD`): the directory checked against its view in a fork of the session (the toolchain's `check_open`), each proof left `auto` — a law's `fulfills` among them — answered by the walk with the library's kit, K deciding; it fails where a law is left pending. And `link_build NAME KIT LIBKIT WORLD`: one session with a program's claim built, its library checked, and the link in the logic (`session_linked`), the `LINK` records printed; `link_build_by NAME KIT KITS LIBKIT WORLD` is that with A KIT FOR A DIRECTORY BY ITS MODULE'S NAME — the one its own build proves it by —, the libraries' kit for the others: a run asked to find searches each module's laws under its own lemmas (`flat`: the lexer's module and the parser's). A run's way is `claim_build.shard`'s: a directory's laws are answered from the proofs kept beside its implementation (`DIR/DIR.kept.auto.shard`), found in a run asked to find, and written only by the directory's own build asked to fill — a link's session fills the last claim's kept proofs and no directory's |
| `fill.sh` | THE ONE WAY A FILE OF KEPT PROOFS IS WRITTEN: `v3/compile/fill.sh TARGET…` — a view's directory (`plat/io`, `plat/mem`, `plat/whole`, `examples/tell/strlen`, `examples/lex/lexer`, `examples/flat/parser`) by its own build program asked to fill, a program by its row of `test/claim_build.sh` under `V3_CLAIM_WAY=fill`, `all` for every one, the directories first ("The proofs a build keeps"); and the files it writes: beside each claim `NAME_claim.kept.auto.shard`, beside a view's implementation `DIR/DIR.kept.auto.shard` — the proofs a walk found, in the sidecar's form, which every build runs again and no author edits |
| `ir_laws.shard` | the machine's laws: an expression's word; what a run of a statement says of its parts (`wrun_let_inv` and its like) and a run of a statement from its parts; that a run with an outcome has it on any fuel above (`wrun_more`); a rule of `wends` for each statement form — a return, a local set, a store, a branch each way, a tail call, and a call, of an outside function or of a function of the program, that returns (the two runs it joins brought to one fuel) and one in which the process ends —; and from those the rules of `iends` for code that names nothing outside (`iends_let`, `iends_call`, `iends_call_ext` and the rest), each its rule of `wends` for every outside |
| `stretch.shard` | ONE range of n words from ANY address b (a file's data: where a kernel puts it is not the file's to know): the range, before whatever else the ranges of the moment hold (`data_rs`), and that the address of its word `off`, as a start-up computes it, does not wrap (`start_addr`). All that is asked of b: the range ends at or below 2^47 |

### `x86/` — the pass, its proof, the file

| file | what it holds |
|---|---|
| `x86/seam.shard` | the statement at a seam: `(wrealizes tbl clo chi entry k ds ans)` — the code at `entry`, called by the convention (arguments in rdi rsi rdx rcx r8 r9, the result in rax, rbx rbp r12–r15 kept) with room for `k` words of stack, in a state whose RANGES OF THE MOMENT are `rs` — what the kernel has granted the process so far, then the data ranges `ds` (`ranges_at`) —, arrives at what the answer `ans` says on `rs` and on any memory the machine's agrees with on them (`arrives`): a return with the answer's word, the ranges the answer names as the ranges of the moment and as the answer's memory has them, every other byte of the process's own ranges outside the `k` words as it was (`kept_mem`), and the outside as the code left it; or the process's end. `(realizes …)` is the same of an answer that names nothing outside and leaves the ranges as they were (`lift_ans`, `realizes_lift`). `data_ok`: what the data ranges permit the process's own ranges permit, clear of the frame and of the code (`acc_ok`); they cover what the process's own ranges cover; and none of them may be given back. Both forms say where the run comes to (`models/x86/laws.shard` `comes`) |
| `x86/seam_laws.shard` | laws of the statement that name no pass: a table in place where memory agrees on the bytes mapped to execute (`same_code`, `code_in_on`); what the ranges of the moment permit the state permits, clear of the frame and off the code's bytes — of a granted range because it holds no address the process's own hold (`rs_may`, `rs_clear_frame`, `rs_off_code`) —; memories that agree on the ranges, and a list that stands in one standing in the other (`holds_agree`); a table still in place after code that kept memory has returned (`kept_code`); one range of what a process was started with, and the rest at no permission, are data ranges (`data_ok_own`); what a grant and a return of memory leave of the statement's facts (`ranges_grantable`, `ranges_got`, `ranges_gone`, `agree_zero`, `agree_gone`, `kept_zero_own`); code that realizes an answer realizes every answer that says no more (`realizes_sub`), in every table that has its rows (`realizes_part`) |
| `x86/pass.shard` | the pass, `(compile xs p base)`: a module's functions to instructions from the address `base`, given each outside callee's entry and stack need; it answers the listing and each function's entry and need. Each of a function's first six locals lives in a register a callee keeps, a local past the sixth in a word of the function's frame (`ld_loc`, `st_loc`; made on entry by `slots_in`, given back by `slots_out`); a function takes at most six arguments; an expression is evaluated on a stack of nine temporary registers; a tail call is a jump |
| `x86/lists.shard` `x86/code.shard` `x86/mem.shard` `x86/regs.shard` `x86/inv.shard` | what the proof stands on: lists of words; a listing in place in a table (`placed`; as a decision `placedb`, which seeks each instruction from the table's start, and `placedw`, ONE WALK of the table, which a file's theorem asks — K's evaluation of the first grows with the square of a listing's length) and each instruction's rule for a table; memories and a frame's description across a callee's return and across a store; the registers of locals and temporaries, and a function's locals in a state (`locs`: the first six in their registers, the rest words of the frame); what the pass's answer for a statement says of its parts |
| `x86/expr.shard` `x86/entry.shard` `x86/stmt.shard` `x86/stmt_store.shard` `x86/call.shard` `x86/stmt_call.shard` `x86/stmt_if.shard` `x86/tail.shard` | the proof by cases: an expression (`cexp_all`), into a function and out of it (the six pushes, the frame's locals made and given back, the six pops), a local set from rax in its register or its word of the frame (`set_loc`) and a return, a store, the law of a call and a call as a statement, a branch, a tail call |
| `x86/function.shard` `x86/module.shard` | the statement for every statement (`sim_all`), a compiled function (`cfn_ok`), the module's theorem for runs with the outside (`wmodule_realizes`) and from it the one for answers that name nothing outside (`module_realizes`, by `lift_ext` and `unlift_fn`), what a list of one outside function, and of two, has at an index (`pair_at_one`, `pair_at_two`), and that code which realizes the answer of a module's one outside function, or of each of two, meets the theorem's hypothesis about outside functions (`one_out_realizes`, `two_outs_realize`) |
| `x86/sys.shard` | THE SYSTEM CALL'S CODE at the seam: nine instructions — the call's number and its three arguments into their registers, the three further arguments a request for memory has (r10 34, r8 -1, r9 0: the same for every request the model has a rule for, read by no other call), `syscall`, `ret` —, and that they realize the kernel's answer in any table that has them, for every call (`sys_ans_realizes`: `exit`, `write`, `read`, `open`, and `mmap` and `munmap`, after which the ranges of the moment are the kernel's — one more granted, or one given back), by ONE lemma of the return for whatever the kernel left of memory and of the granted ranges (`sys_ret`): the only code written by hand for a program's dealings with the kernel |
| `x86/startup.shard` | a file's start-up as data: the room it leaves — `nroom` words under the stack pointer the kernel left, by one `sub rsp, 8·nroom` (`reserve_lines`; no instruction for no room), written by nothing —, the words `data` it pushes under the room, the last first, and at most six arguments (`Arg`), each a word or the address of a word of the data or of the room, taken from the stack pointer when the start-up runs; then a call, and exit with the low byte of rax. The listing (`start_listing`) and the table its instructions lay out to (`start_table`), what the start-up hands the function it calls (`start_base`, `start_rs`, `arg_words`), the sample the tree's files share — two buffers of three words and their count —, and a compiled listing as lines with a label at one entry. No proof: a file's writer reads this file |
| `x86/link.shard` | `start_exits_top`: for any data, any room and any arguments, the start-up followed by any lines, where the function called realizes an answer over a range from the data's first word to any address of the stack's range, the file exits as the answer says, the answer asked on a memory that is the start's from the stack pointer up (`first_above`: the image lies below the stack; the start-up pushes below the stack pointer); `start_exits`, its corollary for the range of the data and the room alone. The room by one step or none (`reserve_run`), then by induction on the data (`pushes_run`) and on the arguments (`args_run`), over a table known from an address on (`tail_at`). `holds_app`, `holds_mid`: a memory that holds the data holds each stretch of it. For every start `stack_ok` allows: the stack's range and the stack pointer are unknowns. `link_exits`: the theorem for the sample. `start_ends_top` and `start_ends` are the theorems for a function whose answer is an outcome — the file ends as the outcome says —, proven first; the three above are their corollaries for an answer that names nothing outside; the entry's data ranges are a part of the stack to read and write and the rest of the file's own ranges at no permission (`rest_rs`), nothing granted yet; and `start_ends_some`, the theorem with what the file ends by left to the outcome — a result a predicate holds of —, from which the others follow |
| `x86/file.shard` | A PROGRAM'S FILE AND THE MODULES IT RESTS ON, LINKED: the layout by computation (`lk_place`: the system call's code, then each module compiled at the end of what stands before it, given its imports' entries and stack needs); the file as a function of its start's data, room and handed addresses, what stands before the program (`lnk.shard` `Lnk`), its module, its imports and the entry's index (`pf_parts`, `pf_base`, `pf_xs`, `pf_listing`, `pf_entries`, `pf_at`, `pf_need`, `pf_bw`, `pf_lines`, `pf_tbl`, `pf_chi`, `pf_image`, `pf_instrs`; `pf_file`, the executable's bytes); THE FACTS OF THE ASSEMBLED FILE AS ONE CHECK (`pf_ok`: fourteen, each a computation — a stage answers, `is_some`; two tables are one, `rows_eq`; a number is under another) and WHAT THE FILE FUNCTION ANSWERS, `pf_out`: the bytes where the check passes and nothing otherwise, with `pf_ok_facts` and `pf_out_some`, that an answer gives the facts and is the file's bytes; that every function of every part realizes its answer, by induction on what stands before the program (`ext_realizes`, `lk_parts_realize`), and the program's module at a depth (`lk_mod_deep`); `file_runs_deep` and `file_runs_plain`, that given bytes are a file that ends as a program of its arguments, or of none, says (`models/x86/world.shard` `prog_res`, `plain_res`), and `file_ends_deep`, `file_ends_as` and `file_ends_plain`, the statement a claim makes: that of WHATEVER BYTES `pf_out` ANSWERS (`docs/LAW.md` §6 ruling 55); `fn_gives_at`, a tie at a World under some condition on the memory; `file_ends_core`, from the file's facts and the entry's tie in any memory that holds the data words under a room nothing is said of (`file_runs_deep_facts`, `file_runs_plain_facts`: of the file's own bytes), and the theorems a build applies, `file_ends_deep_intro`, `file_ends_intro` and `file_ends_plain_intro`, each from which function the entry is and the entry's tie — and no fact of the assembled file — to the status and the World the meaning gives of a start (a status may differ with the arguments), with `fn_gives_word` for a tie that says its word otherwise. The files of `greet`, `say`, `up`, `twice` and `echo` are this function at their claims' values; `file_ends_some`, the core with what the file ends by left to the run (for `x86/file_or.shard`). The entry's tie is asked for EVERY tail of ranges after the part of the stack it is handed |
| `x86/file_or.shard` | THE FILE OF A PROGRAM THAT MAY END EARLY: `file_ends_plain_or`, that a file given no argument ends as its meaning's status says on a World on the way to the meaning's — the meaning's own, or one of a process that exited with the declared status or was ended by the kernel, having written a beginning of what the meaning writes —, and `file_ends_deep_or`, the same of a program of its arguments whose run stays within a depth D — the stack assumed is the entry's static need and the words a level for each of the D levels, as `x86/file.shard` `file_ends_deep` has it —, with `file_ends_as_or` its depth 0 — each of whatever bytes the file function answers (`file_runs_plain_or`, `file_runs_deep_or` of given bytes) —, with `file_ends_plain_or_intro`, `file_ends_deep_or_intro` and `file_ends_as_or_intro`, from which function the entry is and the entry's tie in the form that may end early, within the depth (`fn_gives_or`), by `x86/file.shard` `file_ends_some` (`file_runs_plain_or_facts`, `file_runs_deep_or_facts`: from the file's facts). WHAT IS ASKED OF THE ENTRY'S TIE is that some relation of the memory and the ranges left fixes the word (`fn_gives_or`, `tied_g_exit`: a file's end reads the word alone): a tie that leaves the ranges as entered meets it (`fn_gives_or_intro`), and so does one stated with the word alone, of an entry that keeps what it was granted (`fn_gives_or_kept`) |

### `lib/` — libraries

| file | what it holds |
|---|---|
| `lib/region.shard` | A REGION WITH A MARK, AND A CHAIN OF CELLS IN IT, one way to allot memory: `reg_rep` (the mark, the address of the region's first free byte, in its first word), `reg_load`, `reg_mark_store`, `reg_init` (a buffer made a region); a list of strings as cells of two words (`chain_at`, `chain_rep` for a function that follows, `chain_in` for one that builds), room for a cell a string (`chain_room`, `chain_room_fits` from a count tested, `chain_room_tail`), the layout as functions of the mark and the list (`pushed`, `marked`), a cell's three stores (`cell_store0`, `cell_store1`, `cell_alloc_frame`, `chain_push`, `reg_bump`), the condition a builder leaves (`chained`, with `chained_refl`, `chained_step`, `chained_chain`, `chained_same`, `chained_changed`), and a chain followed (`chain_nil_test`, `chain_cons_test`, `chain_cons_load`, `chain_cons_head`, `chain_next_load`, `chain_cons_tail`); 25 lemmas, by hand |
| `lib/sx.shard` | A TREE OF A MEANING: the type `Sx` — no item, a word and the items after it, a sub-list and the items after it —, the depth of its brackets (`ht`, with `top`, the greater of two numbers) and the three lemmas that the depth falls into a sub-list and does not rise along the items after; the number of its items (`cnt`), and that a tree is no deeper than it has items (`ht_le_cnt`); nothing of memory |
| `lib/tree.shard` | A TREE IN MEMORY, one layout: a node a block of four words (`sx_at`, `sx_rep`), the test of an address against 0 (`sx_nil_test`, `sx_word_test`, `sx_sub_test`), the tag's load and test (`sx_word_tag`, `sx_sub_tag`, `sx_word_tag_test`, `sx_sub_tag_test`), a field's load (`sx_word_load8`, `…16`, `…24`, `sx_sub_load8`, `…16`, over `sx_word_block`, `sx_sub_block`, `blk_val`, `blk_load`), and what stands at each field (`sx_word_bytes`, `sx_word_tail`, `sx_sub_child`, `sx_sub_tail`); twenty lemmas, by hand |
| `lib/grow.shard` | A TREE BUILT, the half of the tree's library for a function that makes one: the mark's word above the blocks (`top_rep`, `top_load`, `top_store`, kept over a change elsewhere by `scan.shard`'s `top_keep`), where a tree's top block stands and the mark after it as functions of the mark and the tree (`sx_root`, `sx_mark`, with `sx_mark_val`: no wrap where there is room), room for a tree (`sx_room`), a free block's four stores and what five stores leave (`blk_store0` … `blk_store24`, `blk_set`, `blk_made`), a node's block made (`sx_word_made`, `sx_sub_made`, `sx_push_word`, `sx_push_sub`), what a builder leaves (`sx_built`, with what it gives: `sx_built_top`, `sx_built_tree`, `sx_built_same`, `sx_built_changed`, `sx_built_from`), a tree in another memory and a wider range (`sx_at_keep`, `sx_at_widen`), and a region made of a buffer (`top_made`, `top_made_changed`; a buffer's word is `rep.shard` `buf_word`). By hand, for the one type |
| `lib/text.shard` | A TEXT AS A ZERO-ENDED STRING IS SEEN: `hd`, its first byte or 0, and `tl`, the text after it, with the two lemmas that the text after is no longer and is shorter where there is a byte; nothing of memory. One way to write a reader's meaning — a library's, and no rule of the compile system |
| `lib/scan.shard` | A TREE READ FROM A TEXT: the cursor, a word of the region above the mark's that holds the address of the text left (`cur_rep`, `cur_at`, its load and store, the byte at it and its test, `cur_step`, `cur_frame`, `cur_over`); room asked of the text (`txt_room`, `txt_room_tl`, `txt_room_next`, `txt_room_fits` from a length tested); what a reader leaves (`txt_built`: the tree built, the cursor on the text left, no more blocks than bytes read) at each of a reader's ends (`txt_nil`, `txt_close`, `txt_skip`, `txt_push_word`, `txt_push_sub`) and what a caller has of it (`txt_built_tree`, `txt_built_top`, `txt_built_cur`, `txt_built_same`, `txt_built_changed`, `txt_built_ht`: the tree no deeper than the text is long); and the region with its cursor made of a buffer (`cur_fits`, `cur_made`). By hand, for the one type |
| `lib/heap.shard` | AN ALLOTTING LIBRARY BEHIND SHARED NAMES, a third way to allot memory and the first whose claims name no layout of the library: `heap` (the library in order, by its handle word), `used`, `cap`, `grown` (a later memory, what stood untouched), `fresh` (`heap_alloc`'s relation: a block of n bytes), `built` (grown, a value at the word returned by its type's statement, no more than n bytes handed out; `Was`, a memory named as the one before); behind them a region with a mark, nothing given back; the code of `heap_alloc`; the mark's load and store, a fresh block's stores (`heap_load`, `heap_store`, `alloc_fresh`, `fresh_store0`, `fresh_store`), a block filled word by word (`filling`, `fill_start`, `fill_put`, `fill_put0`, `fill_grown`, `fill_in`, `fill_used`), what carries over a later memory (`grown_keep`, `grown_changed`, `grown_refl`, `grown_frame`, `grown_le`), a builder's end (`built_intro`, `built_gives`), ITS OWN RULES OF A CALL — `rat_call_built`, `at_call_built`: what a builder left, as flat facts; `rat_tail_built`: a tail call whose value is read from the caller's relation —, room for a list a cell an element (`len_room_head`, `len_room_tail`, `len_use_cons`), and THE LIBRARY'S START in a buffer, the mark stored above what a program read there (`used_made`, `cap_made`, `heap_made`); 33 theorems, by hand |
| `lib/heap_at.shard` | THE ALLOTTING LIBRARY STARTED IN A RANGE ITS HOLDER IS HANDED, as two words: the handle the range's last word, the mark stored in it the range's first address — the store's permission, that it changes the handle's word alone, the mark after it, the library in order, and that the handle lies in the range (`heap_at_map`, `heap_at_same`, `heap_at_used`, `heap_at_made`, `heap_at_in`); 5 theorems, by hand; `flat`'s text and `lex`'s |
| `lib/heap_f.shard` | THE ALLOTTING LIBRARY UNDER A CALLER THAT MAY END EARLY: `fat_call_built`, a call of a function whose relation is `built` from code tied in the form that may end early (`tie_f.shard`) — what the builder left, as flat facts, as `at_call_built` hands them to an older caller —, and the same of a builder that may itself end early, called and called by a call that may nest (`fat_call_built_f`, `fat_rec_built_f`); and A BUILDER THAT TESTS ITS ROOM AT EACH ALLOTMENT: its relation `made`, `built` without the count of what was handed out (`made_intro`, `made_gives`, `made_of_built`), the rules of a call, of a call that may nest and of a tail call of a function tied so (`fat_call_made`, `fat_rec_made`, `fat_tail_made`), the tail call of a builder that cannot fail (`fat_tail_built`), and the room of a byte's push read off the test (`room8_tested`, `room1_tested`); 12 theorems, by hand |
| `lib/span.shard` | A SPAN OF BYTES IN A REGION OF ITS OWN, its count a word — what a file read into a buffer is to code that reads it a byte at a time, where the bytes are no memory of the allotting library's: `bytes_on`, `beside` (a region that shares no address with the library's and ends where a process's addresses do), `span_at slo shi lo hi m q k bs` (the fact that the regions lie apart is part of the span), its parts by name (`span_len`, `span_lo`, `span_hi`, `span_bytes`, `span_beside`, `span_top`) and from its parts (`span_of`); kept over a memory that differs between two addresses (`bytes_on_keep`, `bytes_on_kept`, `beside_out`) and over the library's later memory (`span_keep`); the lemmas of a loop over one (`span_nil_test`, `span_cons_test`, `span_load8` — its region is one the run may read —, `span_head` — the byte's word as a number of `shape.shard` —, `span_step`, `span_tail`); 19 theorems, by hand |
| `lib/guard.shard` | GUARDS FOR A SEARCH: an equation said at a head of its own (`num_is`, `word_is`, one lemma each), for a lemma's premise that is there to say which number or which word and to refuse the lemma at once where it is another — a bare equation whose side is a local or a numeral is tried against every lemma of a kit that concludes an equation (`docs/OPEN.md` §1) |
| `lib/path.shard` | A PATH FOR AN `open`: a string whose counted length the code found below 4096 is the path the system call finds at its address, its bytes mapped to read (`str_open_path`, `str_open_map`), and its length as the code counted it (`path_len_is`); `show`'s, `lex`'s and `flat`'s |
| `lib/recs.shard` | LISTS AS LINEAR MEMORY, on the allotting library's shared names and a span of bytes in a region of its own, which each fact here names: the layouts a C program gives a list it reads or makes in order. `rsl` (a list that grows at its head as bytes are READ: the bytes from one word up to another, the last first — an open token; `rsl_nil`, `rsl_nil_next`, `rsl_one`, `rsl_one_as`, `rsl_snoc`, `rsl_span`, kept by `rsl_keep`); a RECORD, a number and a list of bytes as three words — the number, the bytes' address and count, bytes of the span's region (`rec_in`) —; `rtop` (the records, the last first, an array from an address up to the mark; pushed by `shape.shard`'s `blk_mk3` under a second tie, `rec_pushed`, `rtop_grow`; `rtop_nil`); the same read in order from one word up to another (`frecs`, `frecs_move`, `rrecs_fwd`); THE RECORDS IN A RANGE OF THEIR OWN, which no allotting library is named for — what a reader of records ANOTHER MODULE left goes by (`recs_at`; the loop's test `recs_at_nil_test`, `recs_at_cons_test`, the loads `recs_at_load0` to `recs_at_load2`, `recs_at_kind`, `recs_at_span`, `recs_at_tail`, and `recs_at_keep`, over the growth of a library that lies beside the records and their bytes; `rec_in_kept`, `frecs_kept`, over any change of memory apart from them); `rbtop` (a text being WRITTEN: the bytes from an address up to the mark, the last first; its code `byte_push` — a block of one byte and a word's store, eight bytes under the limit asked —, `byte_store`, `byte_pushed`, `rbtop_nil`, `rbtop_any`); what a write of such a text is handed (`rbtop_put_bytes`, `rbtop_put_map`, `rbtop_put_top`); `span_none`, `span_head_lt`, `mark_word`. 43 theorems, by hand; the lexer's module's and `lex`'s |
| `lib/recs_as.shard` | A LIST OF ANY TYPE AS RECORDS IN A RANGE OF THEIR OWN, its lemmas stated once for every type: `(recs_as T f … xs)`, the values xs standing as the records `(f x)` from one word up to another (`recs.shard` `recs_at` of the list mapped) — a type brings the ONE function `f` and no lemma. For a list written by its constructors, as a tie's induction on the meaning's own list leaves it: the test of the two words (`recs_as_nil_test`, `recs_as_cons_test`), the first record (`recs_as_first`) and its three words loaded — the first its kind's number, `(Prod.fst (f t))` (`recs_as_kind_ld`, `recs_as_addr_ld`, `recs_as_cnt_ld`) —, the values after the first (`recs_as_tail`), the list over a change of memory elsewhere (`recs_as_same`, a kit's keep), and the records themselves (`recs_as_recs`, `recs_as_cons`). The parser's loop over the lexer's tokens is tied on it |
| `lib/shape.shard` | A LAYOUT AS DATA, ITS LEMMAS PROVEN ONCE: a description of how a value stands (`Sh`: `SNum`, a number's word; `SBlk`, the address of a block, 256 or above, of the fields `SCons … SNil`), a word standing as a description says (`sh_in`, in a range and naming no library; `sh_at`, among the blocks an allotting library handed out), a value kept over a later memory (`sh_in_move`, `sh_keep`), a number's word (`sh_num_lit`, `sh_num_as`, `sh_num_val`), its test against a literal and against 256 (`sh_num_eq`, `sh_num_ne`, `sh_num_small`, `sh_blk_big`), a field's load and what stands at it, for a block's first three words (`sh_load0`, `sh_part0` … `sh_load2`, `sh_part2`), and a block built: the code of a builder of two words and of three (`blk_mk2`, `blk_mk3`) and what their stores leave (`sh_built2`, `sh_built3`). A type brings one function from its values to descriptions and no lemma; 17 theorems, by hand |
| `lib/own.shard` | OWNED MEMORY, one way to say memory that code overwrites: addresses and memories that agree on them (`d_sub`, `d_off`, `m_on`), two parts apart (`cut`, `star`), the bytes of a range as a description says (`own`), a word at an address (`pt`); the load, the range and THE STORE for any rest (`own_load`, `own_in`, `own_store`), the memory outside the range (`own_out`), a description kept where another range changed (`own_keep`); the algebra (`star_comm`, `star_swap`, `star_assoc_r`, `star_assoc_l`, `star_mono_r`, `star_mono_l`), a piece brought to the front — at ANY place by one lemma, the pieces before it a list (`stars`, `spick_at`, `own_pick_at`: what a walk applies), and by its place, the second to the seventh, for a proof by hand (`own_pick2` … `own_pick7`, `own_last2`) —, let go (`own_drop`), grouped and said another way (`own_join`, `own_flat1`, `own_split`, `own_front`, `own_front_keep`, `own_weaken`, and with the fact first for a script, `own_map`, `own_as`); a word a description hides (`ex1`, `own_ex1`, `own_ex1_in`) and a fact it carries (`fact`, `own_fact_is`, `own_fact_in`, `own_fact_out`); the fact's other name for a lemma that opens a piece (`opened`, `opened_own`) and the cut (`own_then`). 47 theorems, by hand, the descriptions implicit in those a proof composes; names no layout |
| `lib/own_at.shard` | OWNED MEMORY IN A TIE: what a function that writes in place leaves, as a condition (`own_left`) and as a relation of the word answered (`owned`), with `own_left_intro`, `owned_intro`; a store into a piece changes the range alone (`own_changed_put`); a tail call's condition and relation (`own_left_gives`, `owned_gives`); the load of a piece's word and the store's permission (`own_ld`, `own_st`); the library's rules of a call — of a function that answers an address it made (`rat_call_owned`, `at_call_owned`) and of one tied with the library's condition, which may write and change the World (`at_call_left`) — and of a tail call, where the callee's relation or condition is said of the memory of the call and the caller's of its own (`rat_tail_owned`, `at_tail_left`); what a callee leaves, for a caller that says only that the memory is its own but for the range (`own_left_changed`); and one change after another (`changed_then`). 14 theorems, by hand |
| `lib/blocks.shard` | BLOCKS OF OWNED MEMORY, a pool that gives blocks back: `blk` (two words, contents unsaid; `blk_parts`, `blk_open`, `blk_intro`, `blk_close`), `raw` (memory not yet handed out; `pt_of_mem`, `raw_carve`, `blk_carve`: a fresh block), `own_nz` (a word's address is not 0), `fcell` and `flist` (free blocks, a count of them; `flist_nil_test`, `flist_open`, `flist_close`), `pool` (`pool_open`, `pool_close`), the mark and the count after an allocation (`ptop`, `pn`), room for a block (`pool_room1`, `pool_room_fresh`) and for a list's (`pool_room`, `pool_room_head`, `pool_room_step`, `pool_room_rest`), a cell of two said words (`pair2`, `pair2_close`), A CHAIN OF CELLS whose strings stand outside the range in a memory it names (`schain`; `schain_nil_test`, `schain_parts`, `schain_open`, `schain_close`, `schain_nil`; `schain_elem_now`: a cell's string in the memory now; `argv_head_back`, over `changed_back`: an argument's string, the list said in the memory now, in the memory the chain names), what a pool is after a list's blocks are taken or a chain's given back (`ptop_n`, `pn_n`, `pfree_n`; `pfree_n_len`), ROOM AGAIN (`pool_room_done`, `pool_room_again`), and memory not handed out, from further up and from nothing (`raw_up`, `own_raw`). 31 theorems, by hand |
| `lib/blocks_reg.shard` | A POOL MADE WHERE A REGION STANDS (`blocks.shard` on `region.shard`): a buffer whose first word is to be the pool's head and whose second is the region's mark — the second word a cell and the region made from it (`buf_cell1`, `reg_init_at`), THE POOL MADE (`pool_make`, over `pt_as` and `le64_put_other`: with 0 stored in the first word the buffer's range is owned as a pool with no free block, the memory above the region's mark its to hand out), and the room of both for a list from the buffer's length (`marked_val`, `pool_fits_region`, `pool_fits_pool`). 8 theorems, by hand |
| `lib/own_f.shard` | OWNED MEMORY, FOR CODE THAT MAY END EARLY: the library's rules of a call and of a tail call in the tie that may fail (`tie_f.shard`) — of a function that answers a piece it made (`fat_call_owned`, `fat_tail_owned`), and of one that leaves a description under a word its meaning names (`fat_call_left`, `fat_tail_left`; `fat_tail_left_as`, where the callee's description gives the caller's in every memory; `at_left_intro`, what such a function is shown to leave at a return) —, and the pool's room read off the test its checked `alloc` makes (`room_tested`) |
| `lib/own_kit.shard` | OWNED MEMORY, FOR A KIT: `own_pieces` — the row that hands a walk the library's names —, `own_lemmas`, `own_keeps`, `own_calls`, `own_tails`, the pool's and the chain's `blocks_lemmas`, `blocks_fns`, and `blocks_reg_lemmas` |
| `lib/rep.shard` | representations: how a value stands in memory and words, as a relation with a region — a character as a word (`chr_rep`), a string (`str_rep`), n bytes (`bytes_rep`), a scratch word (`cell_rep`), a buffer of several words (`buf_rep`, whose first word is a scratch word: `buf_cell`), a list of strings (`argv_rep`), the kernel's argument block (`args_rep`) —, each with the lemmas a match on the value gives in the terms code computes, the number a word of it stands for (`str_cons_val`: the byte read, the first character; `argv_count`, `args_cons_count`: a count, the list's length) and a `_keep` lemma for a memory changed elsewhere; the facts a write asks of n bytes and of a scratch word, each also as a lemma of its own with the byte's value a variable under an equation (`bytes_put_*`, `cell_put1_*`); and what a run may read and write as facts of its range list (`readable`, `writable`); a word of a buffer as a scratch word (`buf_word`) |
| `lib/fill.shard` | A LIST A FUNCTION MAKES, in a buffer its caller gives: the address after its bytes (`end_of`, by recursion on the list — a kit names it among the source's functions), the room a function that fills asks for (`room`, with the store's permission, the room after a byte and after an element that stores none, and that the buffer from the address on is apart from other regions), the condition it leaves (`wrote`: the memory given but for the buffer from that address, the list's bytes from it) with `wrote_nil`, `wrote_cons` — a stored word's lowest byte, then the rest —, `wrote_step` — the same of a function that stores and then answers —, what carries a fact over the call, the condition of a caller, and the three facts a write of the bytes asks for, their count the difference of the two words. And what a PROGRAM needs: room in a buffer of j words from a length tested (`room_fits`, `room_fits1`), that the buffer from its address on is apart from other regions (`buf_apart_on`), and the condition of a store in a scratch word of a region (`changed_put64_in`). Its lemmas are proven by hand; the ties that cite them are `test/tie_shapes.sh`'s |
| `lib/len.shard` | the count `say`'s first function keeps is the string's length (`count_on_val`, `count_on_len`), and the three facts a write of a string with that count asks for, one a lemma (`count_put_map`, `count_put_top`, `count_put_bytes`) |

### `examples/` — one directory a program

| file | what it holds |
|---|---|
| `examples/under/`: `under_src.shard`, `under_ir.shard`, `under_claim.shard`, `under_build.shard` | a program that MAKES A LIST IN A BUFFER and shows the buffer has room by a TEST OF A LENGTH: each argument on a line with an underscore for each dash, whole in one write where it is shorter than 64 characters, a character a write where not. Six functions — a length, a line made in the buffer, the same a character a write with the buffer's first word for scratch, one argument, the arguments, the entry —; nine words of the file's data are the buffer. By hand; no proof kept |
| `examples/skip/`: `skip_src.shard`, `skip_ir.shard`, `skip_claim.shard`, `skip_build.shard` | a program that TESTS A BYTE: each argument on a line but one that begins with a dash. Six functions; the dash asked by `CEq`; the tie of the function that tests is split on its string and its second test walked both ways. No proof kept |
| `examples/tally/`: `tally_src.shard`, `tally_ir.shard`, `tally_claim.shard`, `tally_build.shard` | a program that COUNTS: a star for each argument, then a line's end. Its meaning counts a number down under a measure; its loop counts a word; the tie says the word stands for the number and is by induction on the count (`(count n)`). No proof kept |
| `examples/greet/greet_claim.shard`, `examples/say/say_claim.shard`, `examples/up/up_claim.shard` | the CLAIMS: each program's ties at a World, its start (`NAME_data`, `NAME_argd`) and its file's theorem (`NAME_file_ends`), each proof `auto` with the hints the build reads; loaded alone, two, five and five pending |
| `examples/greet/greet_build.shard`, `examples/say/say_build.shard`, `examples/up/up_build.shard` | each program's build program: its kit, and a `main` that is the library's (`lib_build.shard` `link_build`): the claim built, then the views it rests on checked and linked where their directories are named — the kernel's (`v3/os/world`), the platform module's (`plat/io`) —, the session that writes the executable |
| `examples/nums/`: `nums_src.shard`; `nums_ir.shard`, `nums_claim.shard`, `nums_build.shard` | a PRODUCER'S program on a buffer: the meaning it was handed — of each argument its digits on a line, whole in one write where the argument is shorter than 24 characters, a question mark on a line where not — and what it wrote: five functions of code, a buffer of four words, five ties, the start and the file's theorem, a kit; no proof |
| `examples/back/`: `back_src.shard`; `back_ir.shard`, `back_claim.shard`, `back_build.shard` | a PRODUCER'S program on a region: the meaning it was handed — the arguments the last first, each in square brackets on a line — and what it wrote: seven functions of code, a region of 21 words with the limit 11, `back_need`, seven ties, the start and the file's theorem of the meaning wrapped, a kit; no proof |
| `examples/sift/`: `sift_src.shard`; `sift_ir.shard`, `sift_claim.shard`, `sift_build.shard` | a PRODUCER'S program on a region, HELD OUT: the meaning it was handed — the arguments the last first, each on a line, one that begins with a dash left out — and what it wrote: nine functions of code, the follower calling one that tests a byte, a region of 39 words with the limit 20, `sift_need`, nine ties, the start and the file's theorem of the meaning wrapped, a kit; no proof |
| `examples/thrice/`: `thrice_src.shard`, `thrice_len.shard`, `thrice_ir.shard`, `thrice_claim.shard`, `thrice_build.shard` | a program on TWO WAYS OF ALLOTTING, the first that frees memory and uses it again: the arguments the last first, three times — once by a chain of a region's, twice by a chain of a pool's whose cells are freed as it is followed, the pool's memory said as pieces that lie apart (`lib/blocks.shard`, `lib/blocks_reg.shard`) —; with eight arguments or more the status is 75 and nothing is written. Thirteen functions, thirteen ties and the file's theorem, by hand; one lemma of the meaning by hand (`thrice_len.shard`); no other proof |
| `examples/tree/`: `tree_src.shard`, `tree_ir.shard`, `tree_claim.shard`, `tree_build.shard` | a program whose data is A TREE READ FROM ITS INPUT: the items of a text of a small bracket language, a word a line, each indented by its depth of brackets — the meaning (a reader on a fuel as two functions, the tree and the text left, written with the text's first byte and the text after; an indent; the tree shown; none of which names where anything is kept), the code by hand (nine functions: a length, an indent, the tree shown by a call that may nest and a tail call, the reader by two calls that may nest with its blocks stored after them, and five of the entry — the name passed over, the first argument, its length tested, the region made, the text read and shown), the claim (nine ties and the file's theorem within the depth 15, each `auto walk`) and the build program with its kit. A text of sixteen bytes or more: the status 75, nothing written |
| `examples/mend/`: `mend_src.shard`; `mend_ir.shard`, `mend_claim.shard`, `mend_build.shard` | a PRODUCER'S program on a tree read from its input, HELD OUT: the meaning it was handed — a text of a small bracket language written back on one line, what parts two items dropped and each list closed —; the code, the claim and the build program a small model wrote from the brief and `tree`'s four files: eight functions (a length, the tree written by a write, a call that may nest, a write and a tail call, the reader with one more byte passed over, and five of the entry), a region of 47 words for a text under twelve bytes, the ties and `file_ends_deep … 11 …`; proven at its third run of the check, no proof written and no lemma added |
| `examples/mirror/`: `mirror_src.shard`; `mirror_ir.shard`, `mirror_claim.shard`, `mirror_build.shard` | a PRODUCER'S program with a function that calls itself and goes on, HELD OUT: the meaning it was handed — each argument's line, the rest there and back, its line again —; the code, the claim and the build program a small model wrote from the brief and `nest`'s four files: four functions, the recursion's tie within the depth `(List.length ss)`, the entry's within 499, `file_ends_deep … 499 …`; proven at its second run of the check, no proof written |
| `examples/duo/`: `duo_src.shard`, `duo_ir.shard`, `duo_claim.shard`, `duo_build.shard` | a program with TWO FUNCTIONS THAT CALL EACH OTHER and go on, by hand: a text's bytes counted in turns, the count its exit status, nothing written. Six functions; the two are one definition by a measure in the meaning, and in the code the call of the later one is a call that may nest. Each is tied within a depth for every text no longer than it — the second from the first's tie as a hypothesis, the first by induction on the depth —, and the induction's case that cannot be is closed by the kit's lemma of `False` ("Functions that call each other" above) |
| `examples/flat/`: `flat_main.shard`; `cst_src.shard`, `flat_src.shard`, `cst_ht.shard`, `cst_at.shard`; `flat_ir.shard`, `flat_kit.shard`, `flat_claim.shard`, `flat_build.shard`; `parse_ir.shard`, `parse_mean.shard`, `tok_at.shard`, `cst_own.shard`, `cst_stand.shard`, `parser_at.shard`, `parser_in.shard`, `parser/`, `parser_kit.shard`, `parser_build.shard` | THE PROGRAM `flat FILE` — THE FORMATTER'S LEXER, PARSER AND FLAT PRINTER IN ONE FILE OF THREE MODULES — and, in its directory, THE PARSER'S MODULE BEHIND A VIEW ("Three modules, one program"): the program's meaning (`flat_main.shard`: the file read whole, lexed, parsed, each node at the top written on a line; its statuses); the parser and the flat printer, their text unchanged (`cst_src.shard`, `flat_src.shard`: a tree of a type that holds a list of itself, and two functions that call each other over it); how such a tree stands in memory, by hand — a node a block of five words, a list the chain through its nodes — with the lemmas a walk wants (`cst_at.shard`), and a tree's depth (`cst_ht.shard`); THE PROGRAM'S CODE, sixteen functions — the allotting library's two, the printer's four with the top nodes a line each, a byte pushed only where there is room, and the entry's nine (`flat_ir.shard`) —, its own lemmas (`flat_kit.shard`: the one range's unit and parts, the text written, the tree over the store that starts the text's library), its sixteen ties and the file's theorem within the depth 1000, in the form that may end early (`flat_claim.shard`), and the build program, whose kit names a kit for each of the two modules' directories (`flat_build.shard`); and THE PARSER: its code, eighteen functions, the tree built in place of blocks at a mark, a frame opened only under a limit of a thousand open at once, the last THE MODULE'S ENTRY, which makes that place in a range its caller hands it (`parse_ir.shard`), its meaning as the ties state it (`parse_mean.shard`), a token's bytes as a node's text (`tok_at.shard`), the tree and the open frames as pieces that lie apart while they are built (`cst_own.shard`), that a tree so held stands as the printer reads it (`cst_stand.shard`), what the module leaves and what a caller is given, with the rule of a call (`parser_at.shard`: `tree_or`, `tree_got`, `parses_at`, `fat_parse_by`), the entry's own lemmas (`parser_in.shard`), THE VIEW (`parser/mod.req.shard`: the law `parser_tied`, the link `parses_linked`) with its implementation, the twenty ties of the code under the entry and the law (`parser/parser.shard`), the proofs its build kept (`parser/parser.kept.auto.shard`), its kit and what a caller's kit is handed (`parser_kit.shard`), its build program (`parser_build.shard`); an engine's run holds the three codes to their meanings beside the ties (`test/flat_code.shard`) |
| `examples/nest/`: `nest_src.shard`, `nest_ir.shard`, `nest_claim.shard`, `nest_build.shard` | a program with A FUNCTION THAT CALLS ITSELF AND GOES ON: the arguments the last first, a line each, by recursion on the stack — the meaning (three functions, none of which names where anything is kept), the code by hand (four functions: a string's length, a line, the function that calls itself by a call that may nest and then writes its own line, the entry that lets through fewer than a thousand arguments and answers 75 else), the claim (the recursion's tie within the depth `(List.length ss)`, the entry's within 999, the file's theorem `file_ends_deep … 999 …`) and the build program; proven at the first run of the check, no proof written, no lemma added |
| `examples/rev/`: `rev_src.shard`, `rev_ir.shard`, `rev_claim.shard`, `rev_build.shard` | a program that BUILDS A VALUE OF LINKED PARTS: the arguments the last first, a line each, turned over by a chain of cells built in a region of 31 words of the file's data and then followed; with sixteen arguments or more the status is 75 and nothing is written — said by the file's theorem, of the meaning wrapped (`short.shard`, `rev_need`), not by the source. Seven functions — a length, a line, the follower, the builder, the two joined, the region made of the buffer, the entry —, seven ties and the file's theorem, by hand; no proof |
| `examples/tell/`: `tell_ir.shard`, `tell_claim.shard`, `tell_build.shard`; `strlen/`, `strlen_ir.shard`, `strlen_build.shard`; `tell_link.shard` | A PROGRAM AND A LIBRARY BEHIND A VIEW, each built on its own with no proof written, and linked: `say`'s meaning with no code for a string's length — three functions, the length a call of a second outside function —; the string-length library, a directory whose view states what a caller is given (`count_at`, `count_at_use`), the law of its code (`count_tied`, its proof `auto`) and what its code linked is (`count_linked`), with its code as data beside it and a build program of its own; the program's claim, three ties each with one hypothesis about the library and the theorem of the linked file, and its build program; and a program that holds both in one session, links them in the logic and WRITES THE FILE — which the program's own build, its theorem resting on the library's law, is refused. The file is `say`'s, byte for byte |
| `examples/lex/`: `lex_src.shard`, `lex_show.shard`, `lex_main.shard`, `toks.shard`, `lex_em.shard`, `lex_out.shard`, `lex_width.shard`, `lex_kit.shard`, `lex_ir.shard`, `lex_claim.shard`, `lex_build.shard` | THE FORMATTER'S LEXER AS A PROGRAM over the lexer's module (the rows below: `lexer/` and its files): the lexer's meaning, a copy of its text line for line (`v3/tools/shardfmt/print/cst.shard`; the test holds the two together), what it writes of a reading (`tok_out`, `toks_out`: a line a token), and the program's (`lex FILE`: the file opened, READ WHOLE by the platform's reader and lexed, the tokens' lines written in one call; its status says how it went); the tokens' layout, the file both sides of the module's seam import (`tok_rec`, `recs_of`, `toks_at`; `toks_recs`, the tokens as their records); the lexer's turning of bytes (`em_app`, `em_rev`, 2 lemmas); a line cut where the code tests (`rec_line`, `recs_out`, by hand the meaning's `tok_out` and `toks_out`), the text as the bytes the meaning writes, and the room's heads (`ln_room`, `cp_room`, `text_room`), 11 lemmas by hand; the bound of what is written — at most four bytes a byte read (`tok_w`, `pend`, `step_w`, `run_w`, `lex_w_le`), 13 lemmas by hand —; the lemmas of the kit that are the program's own (of its entry on one range asked of the platform: what the code's words come to, that the range's parts hold the lexer's need and the lines' bound, the text's library made in its part and the tokens after that store as records: 9); the code by hand, eleven functions after the allotting library's one and the record library's push of a byte — a token's bytes copied, a record's line, the records' lines; a string's length; seven of the entry, the lexer's module called by one of them —; the claim, thirteen ties and the file's theorem, each `auto walk`; the build program with its kit, which links five directories, the lexer's under that module's own kit |
| `examples/lex/`: `lexer_ir.shard`, `lex_rec.shard`, `lexer_at.shard`, `lexer_in.shard`, `lexer/`, `lexer_kit.shard`, `lexer_build.shard` | THE LEXER AS A MODULE BEHIND A VIEW, for the programs that lex, `lex` and `flat` ("Types of a meaning's own", "Three modules, one program"): its code — the allotting library's `alloc`, its block of three words, THE LOOP, ONE function, the end by what the loop gave, and THE ENTRY, which is handed the bytes and a range and starts the library there (`lexer_ir.shard` `lexer_prog`) —; how its values stand inside it (`lex_rec.shard`: `st_tag_sh`, `st_bytes`, `st_prev_sh`, the state's three words; what the loop gave, `lexed`; what the loop is first called with; the room's head, `lx_room`: 23 lemmas by hand); what it leaves and what a caller is given, with the rule of a call (`lexer_at.shard`: `lx_need`, `toks_or`, `toks_got`, `lexes_at`, `fat_lex_by`); the entry's own lemmas (`lexer_in.shard`); THE VIEW (`lexer/mod.req.shard`: the law `lexer_tied`, the link `lexes_linked`) with its implementation, the four ties under the entry and the law (`lexer/lexer.shard`), and the proofs its build kept (`lexer/lexer.kept.auto.shard`); its kit and what a caller's kit is handed (`lexer_kit.shard`); its build program (`lexer_build.shard`). THE LAYOUT OF ITS TOKENS is `toks.shard`, above: `tok_rec`, `recs_of`, `toks_at` and the lemmas of a loop over the records, the file a reader of the tokens imports |
| `examples/twice/twice_src.shard`, `examples/echo/echo_src.shard`, `examples/shout/shout_src.shard`, `examples/wrap/wrap_src.shard`, `examples/digits/digits_src.shard`, `examples/bars/bars_src.shard`, `examples/flags/flags_src.shard` | seven meanings a producer was handed: functions on a World, and nothing proven of them but, of `bars`' function that counts, that it ends |
| `examples/own/`: `own_src.shard`; `own_ir.shard`, `own_claim.shard`, `own_build.shard` | FUNCTIONS THAT WRITE IN PLACE, with no file, by hand: seven functions on owned memory (`lib/own.shard`) and a pool of blocks on it (`lib/blocks.shard`) — a cell's word made one more, a block's two words set, `alloc`, `free`, a caller of `alloc`, a chain of cells given back and the builder of one —, each tie stated for any rest of the range and `auto walk`; the kit hands the walk the library's names (`lib/own_kit.shard`) |
| `examples/ownf/`: `ownf_ir.shard`, `ownf_claim.shard`, `ownf_build.shard` | FUNCTIONS WHOSE CODE MAY END EARLY, with no file, by hand: the pool's `alloc` with a test of its room — an `exit` with the status 75 where a block does not fit —, a cell made, a line's end written, the two mixed, and the builder of a chain of cells; four ties in the form that may end early (`tie_f.shard`), with no hypothesis of room, and one that cannot fail; the build program's kit is `own`'s with the rules of that tie ("Code that may end early, and memory from the kernel") |
| `examples/hop/`: `hop_src.shard`, `hop_ir.shard`, `hop_rel.shard`, `hop_claim.shard`, `hop_build.shard` | A LOOP WHOSE MAPPED RANGES CHANGE FROM ROUND TO ROUND, by hand, no file: a function that holds a page of the platform's and, n times, asks for a new one and gives the one it held back; its meaning a count taken down on a World left as it is; what it leaves as a relation of the word, the memory and the ranges it returns at; its tie `auto walk` by induction on the count ("Code that may end early, and memory from the kernel") |
| `examples/scratch/`: `scratch_src.shard`, `scratch_ir.shard`, `scratch_claim.shard`, `scratch_build.shard` | a program that ASKS THE PLATFORM FOR MEMORY, uses it and gives it back, by hand: its meaning — the status 42, nothing written —; three functions — a word doubled by way of a page of the platform's (the memory module's `get`, a store, a load, its `put`; no memory or none taken back an `exit` with 75), a caller that reads a word of its own before the call and after it, the entry —; their ties, the first from what the module publishes alone, and the file's theorem in the form of a program that may end early (`x86/file_or.shard`), each `auto walk`; and the build program, its kit the rules of that tie and of a call of the module (`plat/ma.shard`) (the same section) |
| `examples/fills/`: `fills_src.shard`; `fills_ir.shard`, `fills_claim.shard`, `fills_build.shard` | FUNCTIONS, with no file: a meaning a producer was handed — three lists made of a string (its digits; an underscore for each dash; the string and a line's end) and two functions on a World that write one whole — and what the producer wrote of it over `fill.shard`: five functions of code, five ties, a kit; no proof |
| `examples/twice/`: `twice_ir.shard`, `twice_claim.shard`, `twice_build.shard`; `echo_…`; `shout_…`; `wrap_…`; `digits_…`; `bars_…`; `flags_…` | what a producer wrote of each: the intermediate code, the claim — four ties, seven, four, four, six, four and six —, the build program and its kit; no proof. The start and the file's theorem at the end of `twice`'s and `echo`'s claims were added with the file's library; those of the other five are their producers' |
| `examples/greet/`: `greet_src.shard`, `greet_ir.shard` | a program that writes: its meaning on a World, and its intermediate code — one function that calls `write_all` twice; that the code is tied and that its file ends as the meaning says is `greet_claim.shard`'s, with no proof kept |
| `examples/up/`: `up_src.shard`, `up_ir.shard` | a program whose code stores: its meaning on a World — each character replaced by the next, one write a character —; and its intermediate code — four functions, the first of which stores; that each function's code is tied and that its file ends as the meaning says is `up_claim.shard`'s, with no proof kept |
| `examples/say/`: `say_src.shard`, `say_ir.shard` | a program of its arguments that writes in a loop: its meaning on a World; and its intermediate code — four functions — and the count the first keeps (`count_on`); that each function's code is tied and that its file ends as the meaning says is `say_claim.shard`'s, with no proof kept; `say_says.shard`: what `say` writes, proven from the calls' laws with no model named |
| `examples/show/`: `show_src.shard`, `show_ir.shard`, `show_claim.shard`, `show_build.shard`, `show_says.shard` | a program that OPENS A FILE, READS ALL OF IT WHATEVER ITS SIZE and writes it out, by hand: its meaning over `open`, the platform's whole-file read and `write_all`; three functions that import the system call, `write_all`, the reader's entry and the memory module's `put`; its claim, whose two functions that open and read may end early, and its build, a kit of names; and what it writes, from the calls' laws alone ("A file of several modules") |

### `test/`

| file | what it holds |
|---|---|
| `test/tie_shapes.sh`, `test/shapes_src.shard`, `test/shapes_ir.shard`, `test/shapes_claim.shard`, `test/shapes_build.shard` | the test of a walk's reach, native only: meanings that count and that test, code for them, their ties and a build program of their own; held: that the build ends, which facts are made and how each is stated, which ties are filled — five writes in a row, a count on a word, on a number down, up to a bound, a count down and a test of a number asked by `CEq` and `CNe`, a second test of the meaning's that no instruction makes and arithmetic settles from a hypothesis, a sum with its bound, a test the meaning does not make, three functions that fill a buffer and a caller that writes it out (`fill.shard`), a walk of a tree that calls itself for a sub-list and by a tail call for the items after (`tree.shard`), its fact by induction on the tree — and that the sum with no bound, the copy with no room and the copy of other bytes are left open |
| `test/stop_facts.sh`, `test/stops_src.shard`, `test/stops_claim.shard`, `test/stops_build.shard` | the made facts' test, native only: functions of a World in shapes no program has, a file that ties no code and a build program of their own; held: which facts are stated and K accepts, which are not stated and why, which are stated and left — one that is not so —, the two ways round, and that the build goes on |
| `test/claim_build.sh`, `test/cases.sh`, `test/says.shard`, `test/lex_ref.shard`, `test/flat_ref.shard` | the build programs' test, native only: of each, the claim alone pending, the program built checked against the view, the meaning's file holding no theorem of what a build makes, its run stating the facts of the meaning and filling each question, K accepting each fact, each tie and the file's theorem, the two views' directories checked and THE LINK leaving each of them on Lean's axioms and no parameter, the equation of the file's bytes on no axiom, the file written at its size; then the file's cases — the theorem's right side evaluated (`says.shard`) against what was expected and against the model's run — and the processor's runs (`cases.sh`); with no argument all thirty-two — `tell` by `seam_link.sh` —, `V3_CLAIM_JOBS` at a time; of `fills`, `own` and `ownf`, functions with no file, the claim, the build, the ties and the link are held; of `scratch`, whose end is by the kernel's answers to requests for memory, the model's run on thirteen kernels that answer them (`cases.sh` `model_runs`) and the processor's under limits on its address space; of `lex` also that its meaning is the formatter's text, and that what its file writes of each reading is what the meaning gives run by an engine (`lex_ref.shard`: the lexer and the tokens' lines as an ordinary program on the host, built here); of `flat` that its meanings are the formatter's text, that its run proves the laws of the lexer's module and of the parser's, and that what its file writes of each source is what the meaning gives run by an engine (`flat_ref.shard`), with the limit of a thousand frames and the kernel's refusal of memory. BY ITS WAY (`V3_CLAIM_WAY`): with nothing said each run replays, and the test asks that every theorem of the claim is replayed from its kept proof, that nothing is searched but the facts of the meaning, and that no file of kept proofs is written or touched; `find`: every run searches, as before proofs were kept, and writes none; `fill`: `fill.sh`'s. And on `own`, whatever the way, what a run does with kept proofs that are not there or not right, each on a kept file of the test's own (`--kept`): a build with none searches for nothing, writes nothing, leaves each question pending and fails; one whose first two entries carry each other's keys is refused those two questions and fails; a run asked to fill finds every proof and writes the file it was pointed at, the tree's untouched; and a build replays what it wrote |
| `test/compile_rel_test.sh` | the test of the tie whose answer is a relation and of the libraries on it, on either engine: `tie_r.shard`, `lib/heap.shard`, `lib/shape.shard`, `lib/span.shard`, `lib/guard.shard`, `lib/recs.shard`, `lib/recs_as.shard` the lexer's own hand lemmas (`examples/lex/lex_show.shard`, `lex_rec.shard`, `lex_width.shard`, `lex_kit.shard`), the allotting library's rules for code that may end early, memory said as pieces with the pool on it, the formatter's tree as it stands and as a parser holds it, and of the program `flat` and its two modules the tokens' layout, what each module leaves with its rule of a call, each entry's lemmas, the library started in a range, a range carved and the program's own (`examples/lex/toks.shard`, `lexer_at.shard`, `lexer_in.shard`, `examples/flat/parser_at.shard`, `parser_in.shard`, `lib/heap_at.shard`, `plat/carve.shard`, `examples/flat/flat_main.shard`, `flat_kit.shard`) load with nothing pending, the functions definitions with their equations, each of the 621 theorems accepted on Lean's axioms and the kernel's view alone |
| `test/seam_link.sh`, `test/badlen_ir.shard`, `test/badlen/`, `test/badtell_claim.shard`, `test/badtell_link.shard` | the test of a program and a library behind a view, native only, run by `claim_build.sh` as its program `tell`: the claim and the library's directory alone pending, with no file of the program naming the library's code; the four programs built checked; the library's build discharging its law on no parameter; a library whose code is wrong under the same law (`badlen/`: two a byte) left open by its own build; the program's build alone — its ties on no parameter, its linked file's theorem on ONE, the library's law — asked for the file and REFUSED it, exit 1; the link in the logic, the file's theorem on no parameter and then the file written; `say`'s cases on the model and the processor; and `tell`'s claim word for word of a program that links the wrong library (`badtell_claim.shard`, its link program `badtell_link.shard`): K accepts its file theorem on the law, the library's check leaves the law open, and no file is written. The library's build, the wrong library's, the program's alone and the wrong link are asked to FIND whatever the way — they are the test of what a walk finds, and leaves, at a seam —; the link that writes the file goes the sweep's way: replayed, it runs the claim's four kept proofs and the three laws', searches nothing but the facts and writes no kept file |
| `test/calls/calls_lo.shard`, `test/calls/calls_ir.shard` | the first program: its six functions with the loop's two cases, and their intermediate code with a tie for each |
| `test/argsum/argsum_src.shard`, `test/argsum/argsum_ir.shard` | a program of its command-line arguments: its meaning over a list of lists of bytes — a string's digits, the sum over the strings, the first argument passed over —, and its intermediate code, three functions, with a tie for each from the meaning straight to the code where a memory holds the arguments (`args_at`) |
| `test/calls/wide_ir.shard` | intermediate code of five functions of more than six locals each, tied to no meaning: what a compiled file is run on to compare the pass's code for locals in the frame with the intermediate machine |
| `test/calls/cmp_ir.shard` | intermediate code of four functions, one for each comparison, tied to no meaning: what a compiled file is run on to compare the pass's jump for each with the intermediate machine |
| `test/calls/calls_file.shard` `test/calls/calls_run.shard` `test/calls/calls_main.shard` | the first program compiled and its file; the module's theorem met by it and the theorem that the file exits with 22; the file written |
| `test/argsum/argsum_file.shard` `test/argsum/argsum_run.shard` `test/argsum/argsum_main.shard` | `argsum` compiled after a start-up that pushes nothing and hands over the stack pointer's address, and its file; the module's theorem met by it and the theorem that the file exits with `argsum` of any arguments; the file written, and the evaluator's status for lists of arguments |
| `test/calls/calls_cases_main.shard` | a module run one call at a time — the first program's, `wide_ir.shard`'s or `cmp_ir.shard`'s —: a file of six first instructions for a function of two parameters on two given words, and the word the intermediate machine's run returns, for a test to compare |
| `test/flat_code.shard` | CODE RUN AGAINST ITS MEANING BEFORE ITS TIES ARE PROVEN, by an engine: the lexer's loop, the parser and the flat printer of `examples/flat`, each a module run by the intermediate machine (`ir.shard` `wrun`) on a memory the program lays out; the tree the code left is read back from its blocks and written out with each node's kind, the text after it, and both are compared with what the formatter's own functions give of the same bytes — `same N`, or `DIFFER` with both. Built by `v3/build.sh v3/compile/test/flat_code.shard OUT --native --root v3 v3/os/world`; `claim_build.sh` builds it and runs it on fourteen small sources in its program `flat`. Its memory is a list of stores, a run's cost the square of what it stores. It proves nothing |

## The theorems proven once

`wrun_more` and `wends_call` (`ir_laws.shard`): a run with an outcome has it on any fuel
above; so where a callee's body answers `w` and leaves `m1`, and what follows the call answers
with the local set to `w` on `m1`, the call statement answers — the callee's fact used as
`wfn_ans` states it, the same statement the pass's theorem realizes. `wends_call_ext`: the
same for a function outside the module, by its answer. The rules of `iends`, for code that
names nothing outside, are these for every outside (`iends_call`, `iends_call_ext`).

`realizes_sub` and `realizes_part` (`x86/seam_laws.shard`): code that realizes an answer
realizes every answer that says no more, and realizes it in every table that has the code's
rows at their addresses. By the first, code proven against one form of its answer — a run of
intermediate code, a contract over lists — stands for a caller that runs with another; by the
second, a proof over a function's own rows holds in any file that has them.

`wmodule_realizes` (`x86/module.shard`): if `(compile xs p base)` answers a listing and that
listing stands in a table (`placed`), and each outside callee realizes its answer at the entry
and with the need `xs` gives, then every function of `p` realizes its own answer — `wfn_ans`,
the run of its intermediate code with what is outside the process — at the entry and with the
need the pass answered — of a run at the depth 0, one that opens no call that may nest. It is
the case at 0 of `wmodule_deep`: at the depth d, with that need and the words a level d times
over (`compile_bw`), by induction on d around the induction over the functions. The proof is
one, over `wrun`: the law of a call is by the callee's
outcome, a return or the process's end. `module_realizes` is its corollary for code that names
nothing outside (`fn_ans`: the same run, for every outside, the outside left as it was), and
its statement is as it was. It covers every
form the pass accepts and nothing else: the pass refuses what it does not compile (a seventh
parameter, an expression deeper than the temporaries, a call's argument that is not a
constant or a local, a call at no cost of depth of a function that is not an earlier one, a
tail call that may nest).

`start_ends_top` (`x86/link.shard`) is the link for a function whose answer is an outcome: the
file ends as the outcome says (`models/x86/linux.shard` `exit_of`) — the function returned,
and the start-up exits with its word's low byte, the process having written what it then had;
or the process ended in the function. `start_ends` is that for the data's range alone, and
`start_exits_top` its corollary for an answer that names nothing outside:

`start_exits_top`: for the listing of any start-up — any data, any arguments —
with any lines after it, assembled, where the function the start-up calls realizes an answer
over the range from the data's first word to an address `top` of the stack's range, and that
answer has a value on the arguments' words in any memory that holds the data and is the start's
from the stack pointer up, the file exits with the value's low byte. `start_exits` is that
theorem with `top` the data's end, the answer asked of nothing above the data: what a file
that takes no arguments from its kernel is linked by. `link_exits` is that theorem for the sample: two buffers of
three words and their count. The theorem is for every start `(start_at lo sp hi r f m)` that
`stack_ok` allows (`v3/models/x86/linux.shard`): the stack's range begins above the table's end,
the words the file needs — its data's, the function's stack need, the return address — stand
under the stack pointer, and nothing else is known of where the stack is. So no address of a
buffer is a number: the evidence about a buffer is that of a stretch of the data from any
address (`stretch.shard` `data_rs`; `start_rep.shard`), and the start-up's
instructions take the stack pointer as they find it.

A file's own facts — the pass answers this listing, the assembler these bytes, the listing lies
at these addresses, the code ends at or below the table's end — are closed computations (`rfl`,
`decide`): ten in `test/calls/calls_file.shard`. For a file made by its build they are the
check its file function makes (`x86/file.shard` `pf_ok` — those for the module, that each
part's code stands in the table, and that the table ends below 2^47), and the file's
theorem is of whatever that function answers: K runs the check only where it is asked that
the function answers the bytes a build read.

## Not here

- the step from a definition to intermediate code by rule, and, for all but thirty-two build programs and two modules, the
  proofs above the pass made by a tool: the intermediate code and the ties of `calls` and
  `argsum` are by hand, but for the ties and the files of `greet`, `say`, `show`, `up`, `skip`,
  `tally`, `under`, `rev`, `thrice`, `nest`, `duo`, `tree`, `lex`, `flat`, `tell`, `scratch`, `twice`, `echo`, `shout`, `wrap`, `digits`, `bars`, `flags`, `nums`, `back`, `sift`, `mirror` and `mend`, which each program's build
  proves and writes — and the ties of `fills`, of `own`, of `ownf` and of `hop`, functions with no file, and of the lexer's module and the parser's —, and the code and claims of the last twelve and of `fills`, which a producer wrote; and no fact is made of a function of a meaning that matches on more than
  one argument or on one whose type is not a type by name, or whose measure counts on two arguments
  (`stop_walk.shard`): a lemma the kit names stands in;
- a walk that settles a meaning's test which is not a comparison of numbers, ties a loop
  whose measure two arguments change, or carries a word through a product;
- a rule of `iends` for a tail call of an outside function: no proof here uses one;
- hand-written code at the seam but the system call's: the trial's three contracts
  (`v3/models/x86/buffers_facts.shard`: a sum of products over two buffers, a sum written
  into the first, a caller of the two that keeps a frame) are the model's own, in their own
  form over the trial's one table, and none is met through the seam's statement; the law by
  which a contract of another form would be (`x86/seam_laws.shard` `realizes_sub`) has no
  use in the tree;
- a module that keeps a low form, and a file linked by hand of modules behind views: the
  six modules that did are retired (`docs/LAW.md` §6, 51);
- a library's function that writes a buffer its caller names, behind a view, with what each
  caller above it then states of itself; two functions in one chain that write different
  buffers, and a function that writes what its arguments do not name;
- `say`'s and `argsum`'s ties by the representations of `rep.shard`: each proves in place
  the facts those lemmas give;
- a store of one byte, a division: `up` stores a word and writes its first byte, and code
  that fills a buffer stores a word a byte with eight bytes kept past the last
  (`fill.shard`); a room of a program's own file whose size it asks for — `under` shows a
  buffer of its file's data has room by a test of a length, and says what is done where it
  has not; memory asked of the platform is the reader's, of a whole file —, a
  list made back to front or in place, a function that stores more than one byte past the
  list it reads and a program that writes two regions;
- a view that states a value of a type the meaning declares WITHOUT ITS LAYOUT: the lexer's
  view and the parser's publish the tokens' and the tree's ("Three modules, one program");
  `tell`'s library takes a string of bytes;
- an outside function's answer that a program computes: a compiled callee's is its run's
  outcome, taken by choice, so the evaluator does not run a caller's intermediate code
  against it;
- a file of the tree's two hand-proven programs with data other than the sample's: the
  first program's entry takes the sample's three words, two of them addresses it does not
  use; a file whose data is initialized otherwise than by its start-up's pushes;
- of what is outside a process: a function that reads, a descriptor other than the standard
  output, a call of the evaluator's host
  (`v3/std/host.shard`); a module behind a view whose answer is an outcome — the views state
  answers that name nothing outside; a rule of a tie for a store and for a tail call of an
  outside function — no tie here uses one; a program that writes what it computed: `say`
  writes bytes the kernel left, `greet` bytes its file holds, two programs, `under` and `nums`, fill
  a buffer and write it (`fill.shard`), and `lex` pushes its lines a byte at a time at the
  allotting library's mark and writes the bytes between two marks (`recs.shard`); and a tool that writes a claim: the intermediate code of `greet`, `say` and
  `up`, the statements of their ties and the kits their build programs hand the walk are
  by hand — the proofs are not —, and the World a meaning takes is a parameter no code
  holds, which nothing in the language marks;
- a file's facts stated once for any module, for a file written by hand: `calls`'s and
  `argsum`'s each state their own (a file made by its build has them as premises of
  `x86/file.shard`'s theorem);
- of a library behind a view linked by a build: a library whose function opens calls that
  may nest, its depth and stack across the seam; and a view that hides how a value of the
  library's stands in memory (`docs/LIBRARIES.md` §5). (`tell`'s file is `write_all`, one
  library and the program; `flat`'s is six parts, two of them modules of the program's own
  that write memory their caller hands them.)
- the first program as a module behind a view: its six functions are plain files.

## Tests

Twelve entrypoints of the suite, in `test/` (they source `v3/kernel/test/x86_common.sh`,
which the model's tests share): `compile_file_test.sh` (the
libraries a file made by its build rests on, `x86/file.shard` and `start_rep.shard`, and for a
file with a library linked `ext_at.shard` and `lnk.shard`: the file's
functions definitions, the statements and each theorem accepted; and the line between the
compile system's own files and a library's, by reading them);
`compile_rel_test.sh` (the tie whose answer is a relation, the allotting library behind
shared names, the layout said by a description, the span of bytes, the list of bytes
written out, the lexer's descriptions and hand lemmas, the allotting library's rules for
a builder that tests its room, how the formatter's tree stands in memory with its depth,
and memory said as pieces that lie apart with the pool of blocks on it: each theorem
accepted; the ties over them are `claim_build.sh`'s);
`compile_greet_test.sh`, `compile_say_test.sh` and `compile_up_test.sh` (the program that
writes, the one that writes in a loop, the one whose code stores: the libraries each one's
claim rests on accepted — the rules of a run and of a tie, the representations' lemmas, the
module's theorem and the link —, and its meaning and code as definitions; the ties, the
file's theorem, the file's cases and the processor's runs are `compile/test/claim_build.sh`'s,
native only);
`compile_produced_test.sh` (the twenty meanings a producer was handed or that were the examples for
them, `twice` to `mend`: their
functions definitions with their equations, which is what a build reads of them, and the
outside write's two facts of a stop accepted);
`compile_argsum_test.sh` (the program
of its arguments: the chain accepted to the theorem for every list of them) and
`compile_argsum_file_test.sh` (its file run with seven lists of arguments by the model and the
processor); `compile_pass_test.sh` (the machine's
laws, the pass and its theorem accepted), `compile_calls_test.sh` (the first program's chain
accepted, to the theorem of its exit status), `compile_calls_file_test.sh` (its file run by
the model and the processor), `compile_calls_cases_test.sh` (calls of the first program's
functions, of functions with locals in the frame and of the four comparisons, each compared
between the intermediate machine, the model and the processor). Natively
each takes under two minutes:

```sh
EVAL=v3/bin/eval v3/compile/test/compile_calls_test.sh
```

Three more, native only. Two are entrypoints of the suite under `V3_NATIVE=1` and steps of
CI's `native` job. `v3/compile/test/claim_build.sh`, the
build programs of `greet`, `say`, `up`, `twice`, `echo`, `shout`, `wrap`, `skip`, `tally`,
`digits`, `bars`, `flags`, `under`, `nums`, `rev`, `back`, `sift`, `thrice`, `nest`, `mirror`, `tree`, `mend`, `duo`, `hop`, `show`, `lex`, `flat` and `scratch`, of `fills`, `own` and `ownf`, each a claim of functions with no file, and of `tell` with its library (`test/seam_link.sh`, run as a program of the sweep: the library's build, a wrong library's, the program's alone — refused a file —, the link, which writes it, and the link with the wrong library, which writes none) — where the facts
each build makes of its meaning, the ties of each and the files' theorems are checked, the
files written, and each file's cases and
processor's runs made: the theorem's right side against what was expected and against the
model's run (twelve cases for `greet`, `twice`, `shout`, `wrap`, `tally`, `bars`, `nest` and `mirror`, seventeen for
`say`, sixteen for `up`, thirteen for `echo`, `digits`, `flags` and `back`, fourteen for `skip`, `under`, `nums`, `rev` and `thrice`, fifteen for `sift`, `tree` and `mend`), the text or the lines and status 0, a failed write's status, the
process ended at a
pipe nobody reads, for `say` and `up` a pipe that does not block and fills, for `echo`
the bytes the system's own `echo` writes, and for `scratch` — no case of whose is the
theorem's right side evaluated, a World not showing the kernel's answers to requests for
memory — the model's run on thirteen kernels that answer them and the processor's under
limits on its address space: 42, and 75 where the kernel has no page to grant. Each program's build is a checked load that links the
implementations of the toolchain's two views: half a minute on their kept checks
(`v3/build.sh --keep` makes them, about three minutes, once for a loader; the test runs it
before its builds start), about three minutes where a build checks the two itself, and
about 4 GB while it lasts; its run REPLAYS the
proofs kept for it and for each view's directory it links ("The proofs a build keeps") and
is a minute or two on the development machine (`lex`'s three, `show`'s and `flat`'s four), most of a
small program's in its cases and its link; a run asked to find or to fill is as long as
its search (`lex`'s eighteen minutes). The memory a run holds is measured of runs that
searched (`docs/OPEN.md` §1), and the bounds the sweep starts programs by are those;
`V3_CLAIM_JOBS` of them go side by side (3 by default) where their peaks fit the memory
there is. The model runs a file's cases as a program of its own: the test builds the model's
runner (`v3/models/x86/run_main.shard`) natively, 8 seconds, and a program's cases take
seconds — under the loader's `--run` of the runner `thrice`'s fourteen take a quarter of an
hour:

```sh
v3/compile/test/claim_build.sh          # or some of them by name: v3/compile/test/claim_build.sh rev thrice
V3_CLAIM_WAY=find v3/compile/test/claim_build.sh rev   # every proof searched for again, none kept or read
v3/compile/fill.sh rev                  # after a change of rev's claim, code or lemmas: its kept proofs found and written
```

And `v3/compile/test/stop_facts.sh`, what a build makes of a meaning, on functions in shapes
no program has: which facts are stated and accepted, which are not stated, which are stated
and left, and that the build goes on (one checked build, half a minute on the toolchain's
kept checks):

```sh
v3/compile/test/stop_facts.sh
```

And `v3/compile/test/tie_shapes.sh`: what a walk ties,
on code and meanings in shapes no program has: that a build of meanings that count ends, the
facts made of them, the ties filled — those of code that makes a list in a buffer among
them — and the three that must be left (one checked build and its run, two minutes on the
toolchain's kept checks):

```sh
v3/compile/test/tie_shapes.sh
```

A fault planted in the pass is refused by its proof, one in a function, its code or its file by
the fact at that joint, a hand-written line changed in a file by the file's layout fact, one
changed together with its rows by its author's proof, a caller's proof that opens the body of
what it calls by the view, a low form that writes a buffer it has no evidence for and a caller
that passes one buffer twice where they are written, and a view that claims less written than
its function writes by the proof of what it leaves alone; none of this is a test in the suite.
