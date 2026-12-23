# v3/compile/test/cases.sh — what the example programs' files are to do, for claim_build.sh,
# which sources this with P a program's name (greet, say, show, up, twice, echo, shout, wrap, skip, tally,
# digits, bars, flags, under, nums, rev, back, sift, thrice, nest, mirror, tree, mend, scratch, duo, lex, flat), its scratch
# directory OUT, its counters and RUN, the model's runner. Not an entrypoint.
# Set here: SIZE, the bytes of the program's file; STEPS, a bound for the model's run of a case;
# CASES and WANT — the cases, each the kernel's answers and then the arguments a process is
# given, the first the name it is run by (models/x86/run_main.shard `cases`), and what each
# ends in, as the runner prints a run —; `wrote NAME ARG…`, what a process run with these
# arguments ends in where every byte is taken; `chip_runs FILE`, the checks of the file
# run by the processor; and, of a program whose theorem leaves its end to the kernel's answers
# to requests for memory, `model_runs`, the model's run on kernels that answer them.

# bytes on the standard input as the runner prints them, a space before each
hex() { od -An -tx1 -v | tr -s ' \n' ' ' | sed 's/ $//'; }
# a run that took every byte, of what it wrote on the standard input
all_taken() { local o; o=$(hex); [ -n "${o// /}" ] && echo "exit 0, wrote$o" || echo "exit 0"; }
CASES=(); WANT=()
add() { local want=$1; shift; [ ${#CASES[@]} = 0 ] || CASES+=(/); CASES+=("$@"); WANT+=("$want"); }
AZ=abcdefghijklmnopqrstuvwxyz

# the file F run by the processor with arguments, as the runner prints a run
ran() { local rc o; "$F" "$@" > "$OUT/chip.out" 2>/dev/null; rc=$?; o=$(hex < "$OUT/chip.out"); [ -s "$OUT/chip.out" ] && echo "exit $rc, wrote$o" || echo "exit $rc"; }
# with these arguments the file writes: what its status is where the write cannot be made —
# the output closed, a full device, a pipe nobody reads (the kernel ends the process, and with
# that signal ignored the write fails)
fails() {
  local rc
  "$F" "$@" >&- 2>/dev/null; rc=$?
  checks=$((checks+1)); [ "$rc" = 74 ] || bad "with its output closed the file's status is $rc, the model's on a failed write 74"
  if [ -c /dev/full ]; then
    "$F" "$@" > /dev/full 2>/dev/null; rc=$?
    checks=$((checks+1)); [ "$rc" = 74 ] || bad "writing to a full device the file's status is $rc, the model's on a failed write 74"
  fi
  # a pipe with no reader: opened for both, then for writing, and the first closed
  rc=$( bash -c 'p=$1; shift; mkfifo "$p"; exec 3<>"$p"; exec 4>"$p"; exec 3>&-; "$0" "$@" >&4; echo $?' "$F" "$OUT/pipe" "$@" 2>/dev/null ); rm -f "$OUT/pipe"
  checks=$((checks+1)); [ "$rc" = 141 ] || bad "writing to a pipe nobody reads the shell reports $rc, not the signal's 141: the model's answer that ends the process"
  rc=$( bash -c 'trap "" PIPE; p=$1; shift; mkfifo "$p"; exec 3<>"$p"; exec 4>"$p"; exec 3>&-; "$0" "$@" >&4; echo $?' "$F" "$OUT/pipe" "$@" 2>/dev/null ); rm -f "$OUT/pipe"
  checks=$((checks+1)); [ "$rc" = 74 ] || bad "writing to a pipe nobody reads with the signal ignored the file's status is $rc, the model's on a failed write 74"
}
# a program of its arguments: four of them — one with a space, one empty — as `wrote` says and
# as the model's run of the file; none, and with the output closed too: nothing and status 0
# unless the program writes without one (NOARG, what it ends in then); two hundred
args_runs() {
  local got m rc
  got=$(ran hello "big world" "" x)
  checks=$((checks+1)); [ "$got" = "$(wrote $P hello "big world" "" x)" ] || bad "the processor's run with four arguments is: $got"
  m=$("${RUN[@]}" cases $STEPS "$F" 0 "$F" hello "big world" "" x 2>&1 | tail -1)
  checks=$((checks+1)); [ "$m" = "$got" ] || bad "the model's run with the four arguments is: $m — the processor's: $got"
  got=$(ran)
  checks=$((checks+1)); [ "$got" = "$NOARG" ] || bad "the processor's run with no argument is: $got"
  got=$(ran $(seq 1 200))
  checks=$((checks+1)); [ "$got" = "$(wrote $P $(seq 1 200))" ] || bad "the processor's run with two hundred arguments is: $got"
  if [ "$NOARG" = "exit 0" ]; then
    "$F" >&- 2>/dev/null; rc=$?
    checks=$((checks+1)); [ "$rc" = 0 ] || bad "with its output closed and no argument the file's status is $rc: it writes nothing, and the theorem says 0"
  fi
}
# A pipe set not to block (`dd` sets the flag on the pipe it is given as its output) takes of
# an argument of 100,000 bytes what it has room for; the write after that fails. The file's
# status is a failed write's; the pipe's bytes are left in $OUT/taken, their count in TAKEN
big_arg() {
  local res n
  head -c 100000 /dev/zero | tr '\0' 'q' > "$OUT/big"
  res=$( bash -c 'mkfifo "$1"; exec 3<>"$1"; exec 4<"$1"; dd oflag=nonblock count=0 >&3 2>/dev/null; "$0" "$(cat "$2")" >&3; rc=$?; exec 3>&-; cat <&4 > "$3"; echo $rc' "$F" "$OUT/pipe" "$OUT/big" "$OUT/taken" 2>/dev/null ); rm -f "$OUT/pipe"
  n=$(stat -c %s "$OUT/taken" 2>/dev/null || echo 0)
  checks=$((checks+1)); [ "$res" = 74 ] || bad "after the pipe filled the file's status is $res, the model's on a failed write 74"
  checks=$((checks+1)); [ "$n" -gt 0 ] && [ "$n" -lt 100000 ] || bad "the pipe took $n of the 100000 bytes: it did not fill"
  TAKEN=$n
}

case $P in
  greet)
    # one function, two writes: eight bytes of the text, then five
    SIZE=848; STEPS=6000
    TEXT="68 65 6c 6c 6f 2c 20 77 6f 72 6c 64 0a"
    # all at once; one byte a call; counts that split the first piece; more than was offered;
    # a failure at the first call, inside the first piece, at the second piece's first call,
    # inside the second; the process ended at the first call, between the pieces, inside each
    add "exit 0, wrote $TEXT" 0
    add "exit 0, wrote $TEXT" 1,1,1,1,1,1,1,1,1,1,1,1,1
    add "exit 0, wrote $TEXT" 3,1,1,2,1
    add "exit 0, wrote $TEXT" 100,100
    add "exit 74" e5
    add "exit 74, wrote 68 65" 2,e9
    add "exit 74, wrote 68 65 6c 6c 6f 2c 20 77" 8,e1
    add "exit 74, wrote 68 65 6c 6c 6f 2c 20 77 6f 72 6c" 8,3,e4095
    add "killed" k
    add "killed, wrote 68 65 6c 6c 6f 2c 20 77" 8,k
    add "killed, wrote 68 65 6c 6c 6f 2c 20 77 6f 72 6c" 8,3,k
    add "killed, wrote 68 65 6c 6c" 2,2,k
    chip_runs() {
      local got m
      got=$(ran)
      checks=$((checks+1)); [ "$got" = "exit 0, wrote $TEXT" ] || bad "the processor's run of the file is: $got"
      m=$("${RUN[@]}" run $STEPS "$F" 2>&1 | tail -1)
      checks=$((checks+1)); [ "$m" = "$got" ] || bad "the model's run of the file is: $m — the processor's: $got"
      fails
    };;
  say)
    # each argument after the name on a line of its own
    SIZE=1310; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do printf '%s\n' "$a"; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; counts that split an argument;
    # twelve arguments; no argument; no name; an empty argument, and a failure at the line's
    # end after it (an empty argument offers nothing and takes no answer); a failure at the
    # first call, inside an argument, at a line's end, in the loop's third turn; the process
    # ended at the first call, at a line's end, in the third turn
    add "$(wrote say hi yo)" 0 say hi yo
    add "$(wrote say hi yo)" 1,1,1,1,1,1 say hi yo
    add "$(wrote say hi yo)" 100,100,100,100 say hi yo
    add "$(wrote say $AZ 0123456789)" 0 say $AZ 0123456789
    add "$(wrote say $AZ)" 7,7,7,7,7,7 say $AZ
    add "$(wrote say 1 2 3 4 5 6 7 8 9 10 11 12)" 0 say 1 2 3 4 5 6 7 8 9 10 11 12
    add "exit 0" 0 say
    add "exit 0" 0
    add "$(wrote say "" x)" 0 say "" x
    add "exit 74" e1 say ""
    add "exit 74" e5 say hi
    add "exit 74, wrote 68" 1,e9 say hi yo
    add "exit 74, wrote 68 69" 2,e9 say hi yo
    add "exit 74, wrote 61 0a 62" 0,0,0,e4095 say a b c
    add "killed" k say hi
    add "killed, wrote 68 69" 3,k say hi yo
    add "killed, wrote 61 0a 62" 0,0,0,k say a b c
    chip_runs() {
      local n
      args_runs
      fails hi yo
      # A SHORT WRITE: the argument is taken in part, the next call fails, and the pipe holds
      # exactly the bytes taken — the model's answers `N,e11`, N the count the kernel took
      big_arg; n=$TAKEN
      checks=$((checks+1)); head -c "$n" "$OUT/big" | cmp -s - "$OUT/taken" || bad "the pipe does not hold the first $n bytes of the argument"
    };;
  up)
    # code that stores: each character of an argument replaced by the next, one write a
    # character, then a line's end
    SIZE=1347; STEPS=120000; NOARG="exit 0"
    wrote() { shift; local o="" a b; for a in "$@"; do for b in $(printf '%s' "$a" | od -An -tu1 -v); do o="$o $(printf '%02x' $(( (b + 1) % 256 )))"; done; o="$o 0a"; done; [ $# = 0 ] && echo "exit 0" || echo "exit 0, wrote$o"; }
    # every write taken; a count for each; more than was offered; a long argument; twelve
    # arguments; no argument; no name; an empty argument; the character 255; a failure at the
    # first write (of a character, and of the line's end of an empty argument), inside an
    # argument, at a line's end, in the second argument; the process ended at the first
    # write, at a line's end
    add "exit 0, wrote 49 42 4d 0a" 0 up HAL
    add "$(wrote up HAL)" 1,1,1,1 up HAL
    add "$(wrote up HAL az)" 100,100,100,100,100,100,100 up HAL az
    add "$(wrote up $AZ 0123456789)" 0 up $AZ 0123456789
    add "$(wrote up 1 2 3 4 5 6 7 8 9 10 11 12)" 0 up 1 2 3 4 5 6 7 8 9 10 11 12
    add "exit 0" 0 up
    add "exit 0" 0
    add "$(wrote up "" x)" 0 up "" x
    add "exit 0, wrote 00 0a" 0 up $'\xff'
    add "exit 74" e5 up hi
    add "exit 74" e1 up ""
    add "exit 74, wrote 69" 0,e9 up hi yo
    add "exit 74, wrote 69 6a" 0,0,e9 up hi yo
    add "exit 74, wrote 69 6a 0a 7a" 0,0,0,0,e4095 up hi yo
    add "killed" k up hi
    add "killed, wrote 69 6a" 0,0,k up hi yo
    chip_runs() {
      local got n
      got=$("$F" HAL 2>/dev/null)
      checks=$((checks+1)); [ "$got" = "IBM" ] || bad "the processor's run of \`up HAL\` wrote: $got"
      args_runs
      got=$(ran $'\xff\xfe')
      checks=$((checks+1)); [ "$got" = "exit 0, wrote 00 ff 0a" ] || bad "the processor's run with the characters 255 and 254 is: $got"
      fails hi yo
      # A PIPE THAT FILLS: the characters are taken one write each until the pipe has no room,
      # and it holds exactly the characters taken, each the one after the argument's
      big_arg; n=$TAKEN
      checks=$((checks+1)); head -c "$n" /dev/zero | tr '\0' 'r' | cmp -s - "$OUT/taken" || bad "the pipe does not hold $n times the character after the argument's"
    };;
  twice)
    # each argument after the name written twice, then a line's end: three writes an argument
    SIZE=1324; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do printf '%s%s\n' "$a" "$a"; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; twelve arguments; no argument; no
    # name; an empty argument; a failure at the first call, inside the first writing of an
    # argument, at the second argument's first write; the process ended at the first call and
    # between an argument's two writings
    add "$(wrote twice hi yo)" 0 twice hi yo
    add "$(wrote twice hi yo)" 1,1,1,1,1,1,1,1,1,1 twice hi yo
    add "$(wrote twice hi yo)" 100,100,100,100,100,100 twice hi yo
    add "$(wrote twice 1 2 3 4 5 6 7 8 9 10 11 12)" 0 twice 1 2 3 4 5 6 7 8 9 10 11 12
    add "exit 0" 0 twice
    add "exit 0" 0
    add "$(wrote twice "" x)" 0 twice "" x
    add "exit 74" e5 twice hi
    add "exit 74, wrote 68" 1,e9 twice hi yo
    add "exit 74, wrote 61 61 0a" 0,0,0,e4095 twice a b
    add "killed" k twice hi
    add "killed, wrote 68 69" 3,k twice hi yo
    chip_runs() {
      args_runs
      fails hi yo
    };;
  echo)
    # the arguments after the name, a space between each two, and one line's end — a line's
    # end alone where there is none; with no name nothing
    SIZE=1692; STEPS=60000; NOARG="exit 0, wrote 0a"
    wrote() { [ $# = 0 ] && { echo "exit 0"; return; }; shift; printf '%s\n' "$*" | all_taken; }
    # all at once; one byte a call; more than was offered; twelve arguments; no argument; no
    # name; an empty argument first; a failure at the first call, inside the first argument,
    # at the last line's end, at the line's end that is all there is; the process ended at
    # the first call and at a space
    add "$(wrote echo hello world)" 0 echo hello world
    add "$(wrote echo hi yo)" 1,1,1,1,1,1,1,1,1,1,1,1 echo hi yo
    add "$(wrote echo hi yo)" 100,100,100,100 echo hi yo
    add "$(wrote echo 1 2 3 4 5 6 7 8 9 10 11 12)" 0 echo 1 2 3 4 5 6 7 8 9 10 11 12
    add "exit 0, wrote 0a" 0 echo
    add "exit 0" 0
    add "$(wrote echo "" x)" 0 echo "" x
    add "exit 74" e5 echo hi
    add "exit 74, wrote 68" 1,e9 echo hi yo
    add "exit 74, wrote 61 20 62" 0,0,0,e4095 echo a b
    add "exit 74" e1 echo
    add "killed" k echo hi
    add "killed, wrote 68 69" 3,k echo hi yo
    chip_runs() {
      args_runs
      # the system's own `echo` writes the same bytes for plain arguments
      if [ -x /usr/bin/echo ]; then
        "$F" hello brave new world > "$OUT/ours" 2>/dev/null; /usr/bin/echo hello brave new world > "$OUT/theirs"
        checks=$((checks+1)); cmp -s "$OUT/ours" "$OUT/theirs" || bad "the file and /usr/bin/echo write different bytes for four plain arguments"
      fi
      fails
      fails hi yo
    };;
  shout)
    # each argument after the name, then a mark and a line's end, those two in one write from
    # one word of the file's data
    SIZE=1310; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do printf '%s!\n' "$a"; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; twelve arguments; no argument; no
    # name; an empty argument; a failure at the first call, inside an argument, between the
    # mark and the line's end; the process ended at the first call and at a mark
    add "$(wrote shout hi yo)" 0 shout hi yo
    add "$(wrote shout hi yo)" 1,1,1,1,1,1,1,1 shout hi yo
    add "$(wrote shout hi yo)" 100,100,100,100 shout hi yo
    add "$(wrote shout 1 2 3 4 5 6 7 8 9 10 11 12)" 0 shout 1 2 3 4 5 6 7 8 9 10 11 12
    add "exit 0" 0 shout
    add "exit 0" 0
    add "$(wrote shout "" x)" 0 shout "" x
    add "exit 74" e5 shout hi
    add "exit 74, wrote 68" 1,e9 shout hi yo
    add "exit 74, wrote 68 69 21" 0,1,e9 shout hi
    add "killed" k shout hi
    add "killed, wrote 68 69" 3,k shout hi yo
    chip_runs() {
      args_runs
      fails hi yo
    };;
  wrap)
    # each argument after the name in square brackets on a line of its own: the opening
    # bracket from one word of the file's data, the argument, then the closing bracket and a
    # line's end in one write from another
    SIZE=1358; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do printf '[%s]\n' "$a"; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; twelve arguments; no argument; no
    # name; an empty argument; a failure at the first call, at the argument after its bracket,
    # between the closing bracket and the line's end; the process ended at the first call and
    # after a bracket
    add "$(wrote wrap hi yo)" 0 wrap hi yo
    add "$(wrote wrap hi yo)" 1,1,1,1,1,1,1,1,1,1 wrap hi yo
    add "$(wrote wrap hi yo)" 100,100,100,100,100,100 wrap hi yo
    add "$(wrote wrap 1 2 3 4 5 6 7 8 9 10 11 12)" 0 wrap 1 2 3 4 5 6 7 8 9 10 11 12
    add "exit 0" 0 wrap
    add "exit 0" 0
    add "$(wrote wrap "" x)" 0 wrap "" x
    add "exit 74" e5 wrap hi
    add "exit 74, wrote 5b" 1,e9 wrap hi yo
    add "exit 74, wrote 5b 68 69 5d" 0,0,1,e9 wrap hi
    add "killed" k wrap hi
    add "killed, wrote 5b" 3,k wrap hi yo
    chip_runs() {
      args_runs
      fails hi yo
    };;
  skip)
    # each argument after the name on a line of its own, but one that begins with a dash; the
    # line's end from one word of the file's data
    SIZE=1562; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do case $a in -*) ;; *) printf '%s\n' "$a";; esac; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; arguments that begin with a dash
    # among others, one a dash alone, one with a dash inside; arguments that begin with the
    # byte before a dash and the byte after it; every argument with a dash; no
    # argument; no name; an empty argument; a failure at the first call, inside an argument,
    # at a line's end; the process ended at the first call and at a line's end
    add "$(wrote skip hi yo)" 0 skip hi yo
    add "$(wrote skip hi yo)" 1,1,1,1,1,1 skip hi yo
    add "$(wrote skip hi yo)" 100,100,100,100 skip hi yo
    add "$(wrote skip a -b c -- - d-e)" 0 skip a -b c -- - d-e
    add "$(wrote skip ,x .y)" 0 skip ,x .y
    add "exit 0" 0 skip -x -y
    add "exit 0" 0 skip
    add "exit 0" 0
    add "$(wrote skip "" x)" 0 skip "" x
    add "exit 74" e5 skip hi
    add "exit 74, wrote 68" 1,e9 skip hi yo
    add "exit 74, wrote 68 69" 0,e9 skip hi
    add "killed" k skip hi
    add "killed, wrote 68 69" 3,k skip hi yo
    chip_runs() {
      local got
      args_runs
      got=$(ran a -b c -- - d-e)
      checks=$((checks+1)); [ "$got" = "$(wrote skip a -b c -- - d-e)" ] || bad "the processor's run with arguments that begin with a dash is: $got"
      fails hi yo
    };;
  tally)
    # a star for each argument after the name, a write each, then a line's end; with the name
    # alone the line's end
    SIZE=1053; STEPS=60000; NOARG="exit 0, wrote 0a"
    wrote() { shift; { for a in "$@"; do printf '*'; done; printf '\n'; } | all_taken; }
    # all at once; one byte a call; more than was offered; twelve arguments; no argument; no
    # name; an empty argument; a failure at the first call, at the second star, at the line's
    # end; the process ended at the first call and after a star
    add "$(wrote tally hi yo)" 0 tally hi yo
    add "$(wrote tally hi yo)" 1,1,1 tally hi yo
    add "$(wrote tally hi yo)" 100,100,100 tally hi yo
    add "$(wrote tally 1 2 3 4 5 6 7 8 9 10 11 12)" 0 tally 1 2 3 4 5 6 7 8 9 10 11 12
    add "$(wrote tally)" 0 tally
    add "exit 0" 0
    add "$(wrote tally "" x)" 0 tally "" x
    add "exit 74" e5 tally hi
    add "exit 74, wrote 2a" 0,e9 tally hi yo
    add "exit 74, wrote 2a 2a" 0,0,e9 tally hi yo
    add "killed" k tally hi
    add "killed, wrote 2a" 1,k tally hi yo
    chip_runs() {
      args_runs
      fails hi yo
    };;
  digits)
    # each argument after the name that begins with a digit, on a line of its own; the line's
    # end from one word of the file's data
    SIZE=1584; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do case $a in [0-9]*) printf '%s\n' "$a";; esac; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; arguments that begin with a digit
    # among others — the bytes just below and just above the digits (a `/` alone parts two cases, so it has a letter after it), a dash before a digit —;
    # no argument with a digit; no argument; no name; an empty argument; a failure at the
    # first call, inside an argument, at a line's end; the process ended at the first call
    # and at a line's end
    add "$(wrote digits 1x 22)" 0 digits 1x 22
    add "$(wrote digits 1x 22)" 1,1,1,1,1,1 digits 1x 22
    add "$(wrote digits 1x 22)" 100,100,100,100 digits 1x 22
    add "$(wrote digits 7 a 0 /x : 9z -1 58)" 0 digits 7 a 0 /x : 9z -1 58
    add "exit 0" 0 digits a -b
    add "exit 0" 0 digits
    add "exit 0" 0
    add "$(wrote digits "" 3)" 0 digits "" 3
    add "exit 74" e5 digits 12
    add "exit 74, wrote 31" 1,e9 digits 12 34
    add "exit 74, wrote 31 32" 0,e9 digits 12
    add "killed" k digits 12
    add "killed, wrote 31 32" 3,k digits 12 34
    chip_runs() {
      local got
      args_runs
      got=$(ran 7 a 0 /x : 9z -1 58)
      checks=$((checks+1)); [ "$got" = "$(wrote digits 7 a 0 /x : 9z -1 58)" ] || bad "the processor's run with arguments that begin with a digit among others is: $got"
      fails 12 34
    };;
  bars)
    # for each argument after the name a row of as many stars as it has bytes, a write each,
    # then a line's end
    SIZE=1424; STEPS=120000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do printf '%*s' ${#a} '' | tr ' ' '*'; printf '\n'; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; six arguments, each a byte longer;
    # no argument; no name; an empty argument; a failure at the first call, at the second
    # star, at the line's end; the process ended at the first call and after a star
    add "$(wrote bars hi y)" 0 bars hi y
    add "$(wrote bars hi y)" 1,1,1,1,1 bars hi y
    add "$(wrote bars hi y)" 100,100,100,100,100 bars hi y
    add "$(wrote bars 1 22 333 4444 55555 666666)" 0 bars 1 22 333 4444 55555 666666
    add "exit 0" 0 bars
    add "exit 0" 0
    add "$(wrote bars "" x)" 0 bars "" x
    add "exit 74" e5 bars hi
    add "exit 74, wrote 2a" 0,e9 bars hi y
    add "exit 74, wrote 2a 2a" 0,0,e9 bars hi y
    add "killed" k bars hi
    add "killed, wrote 2a" 1,k bars hi y
    chip_runs() {
      args_runs
      fails hi yo
    };;
  flags)
    # of each argument after the name that begins with a dash, what follows the dash, on a
    # line of its own; the line's end from one word of the file's data
    SIZE=1574; STEPS=60000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do case $a in -*) printf '%s\n' "${a#-}";; esac; done; } | all_taken; }
    # all at once; one byte a call; more than was offered; arguments that begin with a dash
    # among others — a dash alone, two dashes, a dash inside, the byte before a dash and the
    # byte after it —; no argument with a dash; no argument; no name; an empty argument; a
    # failure at the first call, inside an argument, at a line's end; the process ended at the
    # first call and at a line's end
    add "$(wrote flags -hi -yo)" 0 flags -hi -yo
    add "$(wrote flags -hi -yo)" 1,1,1,1,1,1 flags -hi -yo
    add "$(wrote flags -hi -yo)" 100,100,100,100 flags -hi -yo
    add "$(wrote flags a -b c -- - d-e ,x .y)" 0 flags a -b c -- - d-e ,x .y
    add "exit 0" 0 flags x y
    add "exit 0" 0 flags
    add "exit 0" 0
    add "$(wrote flags "" -x)" 0 flags "" -x
    add "exit 74" e5 flags -hi
    add "exit 74, wrote 68" 1,e9 flags -hi -yo
    add "exit 74, wrote 68 69" 0,e9 flags -hi
    add "killed" k flags -hi
    add "killed, wrote 68 69" 3,k flags -hi -yo
    chip_runs() {
      local got
      args_runs
      got=$(ran a -b c -- - d-e ,x .y)
      checks=$((checks+1)); [ "$got" = "$(wrote flags a -b c -- - d-e ,x .y)" ] || bad "the processor's run with arguments that begin with a dash among others is: $got"
      got=$(ran $(seq -f "-%g" 1 200))
      checks=$((checks+1)); [ "$got" = "$(wrote flags $(seq -f "-%g" 1 200))" ] || bad "the processor's run with two hundred arguments that begin with a dash is not what they give and status 0"
      fails -hi -yo
    };;
  under)
    # each argument on a line of its own with an underscore for each dash: made in a buffer
    # of the file's data and written in ONE write where it is shorter than 64 characters, a
    # character a write and then the line's end where it is not
    SIZE=1936; STEPS=300000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do printf '%s\n' "$a" | tr - _; done; } | all_taken; }
    # 63 characters, the longest made whole, and 64, the shortest that is not
    L63=$(printf 'a-%.0s' $(seq 1 31))b; L64=$(printf 'a-%.0s' $(seq 1 32))
    # all at once; one byte a call — a line is one write, and what is not taken is offered
    # again —; more than was offered; the longest argument made whole and the shortest that
    # is not, a short one after it; no argument; no name; an empty argument and a dash alone;
    # a failure at the first call, inside a line, at the second line, at the third character
    # of a long argument; the process ended at the first call and at the second line
    add "$(wrote under a-b -)" 0 under a-b -
    add "$(wrote under a-b -)" 1,1,1,1,1,1 under a-b -
    add "$(wrote under a-b -)" 100,100 under a-b -
    add "$(wrote under $L63)" 0 under $L63
    add "$(wrote under $L64 x-)" 0 under $L64 x-
    add "exit 0" 0 under
    add "exit 0" 0
    add "$(wrote under "" -)" 0 under "" -
    add "exit 74" e5 under a-b
    add "exit 74, wrote 61" 1,e9 under a-b
    add "exit 74, wrote 61 5f 62 0a" 0,e9 under a-b -
    add "exit 74, wrote 61 5f" 0,0,e9 under $L64
    add "killed" k under a-b
    add "killed, wrote 61 5f 62 0a" 4,k under a-b -
    chip_runs() {
      local got
      args_runs
      got=$(ran $L63)
      checks=$((checks+1)); [ "$got" = "$(wrote under $L63)" ] || bad "the processor's run with an argument of 63 characters is: $got"
      got=$(ran $L64 x- $L64$L64$L64 -)
      checks=$((checks+1)); [ "$got" = "$(wrote under $L64 x- $L64$L64$L64 -)" ] || bad "the processor's run with arguments of 64 characters and more among short ones is: $got"
      got=$(ran $(seq -f "-%g-" 1 200))
      checks=$((checks+1)); [ "$got" = "$(wrote under $(seq -f "-%g-" 1 200))" ] || bad "the processor's run with two hundred arguments with dashes is not what they give and status 0"
      fails a-b -
      fails $L64
    };;
  nums)
    # of each argument its digits on a line of their own: made in a buffer of the file's data
    # and written in ONE write where the argument is shorter than 24 characters; a question
    # mark on a line, and nothing of the argument, where it is not. A producer's code
    SIZE=1668; STEPS=300000; NOARG="exit 0"
    wrote() { shift; { for a in "$@"; do if [ ${#a} -lt 24 ]; then printf '%s\n' "$(printf '%s' "$a" | tr -cd 0-9)"; else printf '?\n'; fi; done; } | all_taken; }
    # 23 characters, the longest whose digits are written — all of them digits, the most the
    # buffer is to hold —, and 24, the shortest answered with the mark
    L23=12345678901234567890123; L24=${L23}4
    # all at once; one byte a call — a line is one write, and what is not taken is offered
    # again —; more than was offered; the longest argument whose digits are written and the
    # shortest that is not, a short one after it; no argument; no name; an empty argument and
    # one with no digit; a failure at the first call, inside a line, at the second line,
    # inside the mark's line; the process ended at the first call and at the second line
    add "$(wrote nums a1b2 x)" 0 nums a1b2 x
    add "$(wrote nums a1b2 x)" 1,1,1,1 nums a1b2 x
    add "$(wrote nums a1b2 x)" 100,100 nums a1b2 x
    add "$(wrote nums $L23)" 0 nums $L23
    add "$(wrote nums $L24 7)" 0 nums $L24 7
    add "exit 0" 0 nums
    add "exit 0" 0
    add "$(wrote nums "" x-y)" 0 nums "" x-y
    add "exit 74" e5 nums a1b2
    add "exit 74, wrote 31" 1,e9 nums a1b2
    add "exit 74, wrote 31 32 0a" 0,e9 nums a1b2 x
    add "exit 74, wrote 3f" 1,e9 nums $L24
    add "killed" k nums a1b2
    add "killed, wrote 31 32 0a" 3,k nums a1b2 x
    chip_runs() {
      local got
      args_runs
      got=$(ran $L23)
      checks=$((checks+1)); [ "$got" = "$(wrote nums $L23)" ] || bad "the processor's run with an argument of 23 digits is: $got"
      got=$(ran $L24 7 $L24$L24$L24 a1b2c3)
      checks=$((checks+1)); [ "$got" = "$(wrote nums $L24 7 $L24$L24$L24 a1b2c3)" ] || bad "the processor's run with arguments of 24 characters and more among short ones is: $got"
      got=$(ran $(seq -f "a%gb" 1 200))
      checks=$((checks+1)); [ "$got" = "$(wrote nums $(seq -f "a%gb" 1 200))" ] || bad "the processor's run with two hundred arguments with letters about their digits is not what they give and status 0"
      fails a1b2 x
      fails $L24
    };;
  rev)
    # the arguments the last first, each on a line of its own: turned over by a chain of cells
    # built in a region of the file's data; with sixteen arguments or more after the name —
    # more cells than the region has room for — the status is 75 and nothing is written
    SIZE=1755; STEPS=600000; NOARG="exit 0"
    wrote() { shift; if [ $# -lt 16 ]; then { for a in "$@"; do printf '%s\n' "$a"; done; } | tac | all_taken; else echo "exit 75"; fi; }
    # all at once; one byte a call — a string and its line's end are a write each, and what
    # is not taken is offered again —; more than was offered; fifteen arguments, the most the
    # region has room for, and sixteen, the fewest it has not; no argument; no name; an empty
    # argument among others; a failure at the first call, inside a string, at the first
    # line's end, at the second line; the process ended at the first call and after a line
    add "$(wrote rev a bc def)" 0 rev a bc def
    add "$(wrote rev a bc)" 1,1,1,1,1 rev a bc
    add "$(wrote rev a bc def)" 100,100 rev a bc def
    add "$(wrote rev 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15)" 0 rev 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
    add "exit 75" 0 rev 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16
    add "exit 0" 0 rev
    add "exit 0" 0
    add "$(wrote rev x "" y)" 0 rev x "" y
    add "exit 74" e5 rev a bc
    add "exit 74, wrote 62" 1,e9 rev a bc
    add "exit 74, wrote 62 63" 0,e9 rev a bc
    add "exit 74, wrote 62 63 0a" 0,0,e9 rev a bc
    add "killed" k rev a bc
    add "killed, wrote 62 63 0a" 0,0,k rev a bc
    chip_runs() {
      local got
      args_runs
      got=$(ran $(seq 1 15))
      checks=$((checks+1)); [ "$got" = "$(wrote rev $(seq 1 15))" ] || bad "the processor's run with fifteen arguments is: $got"
      got=$(ran $(seq 1 16))
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with sixteen arguments is: $got"
      got=$(ran "a b" "" "$AZ$AZ$AZ" x)
      checks=$((checks+1)); [ "$got" = "$(wrote rev "a b" "" "$AZ$AZ$AZ" x)" ] || bad "the processor's run with a long argument among short ones is: $got"
      fails a bc
    };;
  back)
    # a producer's: the arguments the last first, each in square brackets on a line of its
    # own, turned over by a chain of cells built in a region of 21 words of the file's data;
    # with eleven arguments or more after the name the status is 75 and nothing is written
    SIZE=1803; STEPS=600000; NOARG="exit 0"
    wrote() { shift; if [ $# -lt 11 ]; then { for a in "$@"; do printf '[%s]\n' "$a"; done; } | tac | all_taken; else echo "exit 75"; fi; }
    # all at once; one byte a call; more than was offered; ten arguments, the most the region
    # has room for, and eleven, the fewest it has not; no argument; no name; an empty argument
    # among others; a failure at the first call, at the argument after its bracket, between
    # the closing bracket and the line's end; the process ended at the first call and after a
    # bracket
    add "$(wrote back a bc def)" 0 back a bc def
    add "$(wrote back a bc)" 1,1,1,1,1,1,1,1,1 back a bc
    add "$(wrote back a bc def)" 100,100,100,100,100,100,100,100,100 back a bc def
    add "$(wrote back 1 2 3 4 5 6 7 8 9 10)" 0 back 1 2 3 4 5 6 7 8 9 10
    add "exit 75" 0 back 1 2 3 4 5 6 7 8 9 10 11
    add "exit 0" 0 back
    add "exit 0" 0
    add "$(wrote back x "" y)" 0 back x "" y
    add "exit 74" e5 back a bc
    add "exit 74, wrote 5b" 1,e9 back a bc
    add "exit 74, wrote 5b 62 63 5d" 0,0,1,e9 back a bc
    add "killed" k back a bc
    add "killed, wrote 5b" 3,k back a bc
    chip_runs() {
      local got
      args_runs
      got=$(ran $(seq 1 10))
      checks=$((checks+1)); [ "$got" = "$(wrote back $(seq 1 10))" ] || bad "the processor's run with ten arguments is: $got"
      got=$(ran $(seq 1 11))
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with eleven arguments is: $got"
      fails a bc
    };;
  sift)
    # a producer's, held out: the arguments the last first, each on a line of its own, but one
    # that begins with a dash; turned over by a chain of cells built in a region of 39 words
    # of the file's data; with twenty arguments or more after the name the status is 75 and
    # nothing is written
    SIZE=2007; STEPS=600000; NOARG="exit 0"
    wrote() { shift; if [ $# -lt 20 ]; then { for a in "$@"; do case $a in -*) ;; *) printf '%s\n' "$a";; esac; done; } | tac | all_taken; else echo "exit 75"; fi; }
    # all at once; one byte a call; more than was offered; nineteen arguments, the most the
    # region has room for, and twenty, the fewest it has not; no argument; no name; an empty
    # argument and one with a dash among others; every argument with a dash; a failure at the
    # first call, inside a string, at the first line's end, at the second line; the process
    # ended at the first call and after a line
    add "$(wrote sift a -x bc)" 0 sift a -x bc
    add "$(wrote sift a bc)" 1,1,1,1,1 sift a bc
    add "$(wrote sift a -x bc def)" 100,100 sift a -x bc def
    add "$(wrote sift 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19)" 0 sift 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19
    add "exit 75" 0 sift 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20
    add "exit 0" 0 sift
    add "exit 0" 0
    add "$(wrote sift x "" -y)" 0 sift x "" -y
    add "exit 0" 0 sift -a - -b
    add "exit 74" e5 sift a bc
    add "exit 74, wrote 62" 1,e9 sift a bc
    add "exit 74, wrote 62 63" 0,e9 sift a bc
    add "exit 74, wrote 62 63 0a" 0,0,e9 sift a bc
    add "killed" k sift a bc
    add "killed, wrote 62 63 0a" 0,0,k sift a bc
    chip_runs() {
      local got
      args_runs
      got=$(ran $(seq 1 19))
      checks=$((checks+1)); [ "$got" = "$(wrote sift $(seq 1 19))" ] || bad "the processor's run with nineteen arguments is: $got"
      got=$(ran $(seq 1 20))
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with twenty arguments is: $got"
      got=$(ran -a x "" -- y)
      checks=$((checks+1)); [ "$got" = "$(wrote sift -a x "" -- y)" ] || bad "the processor's run with dashed arguments among others is: $got"
      fails a bc
    };;
  thrice)
    # the arguments the last first, each on a line of its own, three times over: once by a
    # chain of cells of a region's, twice by a chain of a pool's, its cells freed as it is
    # followed and used again; one buffer of 30 words of the file's data; with eight
    # arguments or more after the name the status is 75 and nothing is written
    SIZE=2616; STEPS=1200000; NOARG="exit 0"
    wrote() { shift; if [ $# -lt 8 ]; then { for i in 1 2 3; do { for a in "$@"; do printf '%s\n' "$a"; done; } | tac; done; } | all_taken; else echo "exit 75"; fi; }
    # all at once; one byte a call; more than was offered; seven arguments, the most the
    # buffer has room for, and eight, the fewest it has not; no argument; no name; an empty
    # argument among others; a failure at the first call, inside a string, in the second
    # listing, in the third; the process ended at the first call and after the first listing
    add "$(wrote thrice a bc def)" 0 thrice a bc def
    add "$(wrote thrice a bc)" 1,1,1,1,1,1,1,1,1,1,1,1,1,1,1 thrice a bc
    add "$(wrote thrice a bc def)" 100,100 thrice a bc def
    add "$(wrote thrice 1 2 3 4 5 6 7)" 0 thrice 1 2 3 4 5 6 7
    add "exit 75" 0 thrice 1 2 3 4 5 6 7 8
    add "exit 0" 0 thrice
    add "exit 0" 0
    add "$(wrote thrice x "" y)" 0 thrice x "" y
    add "exit 74" e5 thrice a bc
    add "exit 74, wrote 62" 1,e9 thrice a bc
    add "exit 74, wrote 62 63 0a 61 0a 62 63" 0,0,0,0,0,e9 thrice a bc
    add "exit 74, wrote 62 63 0a 61 0a 62 63 0a 61 0a 62 63 0a" 0,0,0,0,0,0,0,0,0,0,e9 thrice a bc
    add "killed" k thrice a bc
    add "killed, wrote 62 63 0a 61 0a" 0,0,0,0,k thrice a bc
    chip_runs() {
      local got
      args_runs
      got=$(ran $(seq 1 7))
      checks=$((checks+1)); [ "$got" = "$(wrote thrice $(seq 1 7))" ] || bad "the processor's run with seven arguments is: $got"
      got=$(ran $(seq 1 8))
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with eight arguments is: $got"
      fails a bc
    };;
  duo)
    # the first argument's bytes counted in turns by TWO FUNCTIONS THAT CALL EACH OTHER and go
    # on, a byte of the one's worth 1 and a byte of the other's 2: the count is the status and
    # nothing is written; a level of calls for every two bytes, on the process's own stack;
    # with a text of a thousand bytes or more the status is 75
    SIZE=1538; STEPS=100000
    # a text of three bytes; of one; of two; of eleven; an empty text; no argument; no name;
    # a second argument, which is not read
    add "exit 4" 0 duo abc
    add "exit 1" 0 duo a
    add "exit 3" 0 duo ab
    add "exit 16" 0 duo "hello world"
    add "exit 0" 0 duo ""
    add "exit 0" 0 duo
    add "exit 0" 0
    add "exit 4" 0 duo abc xyz
    # on the processor: the same, and with the output closed (nothing is written); 999 bytes,
    # the longest text the entry lets through — 500 levels of the call that may nest on the
    # stack, 500 bytes of the one and 499 of the other: 1498, the status its low byte — and
    # a thousand, the shortest it does not
    chip_runs() {
      local got m rc
      got=$(ran "hello world")
      checks=$((checks+1)); [ "$got" = "exit 16" ] || bad "the processor's run of a text of eleven bytes is: $got"
      m=$("${RUN[@]}" cases $STEPS "$F" 0 "$F" "hello world" 2>&1 | tail -1)
      checks=$((checks+1)); [ "$m" = "$got" ] || bad "the model's run of the text of eleven bytes is: $m — the processor's: $got"
      got=$(ran)
      checks=$((checks+1)); [ "$got" = "exit 0" ] || bad "the processor's run with no argument is: $got"
      "$F" abc >&- 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 4 ] || bad "with its output closed the file's status is $rc: it writes nothing, and the theorem says 4"
      got=$(ran "$(head -c 999 /dev/zero | tr '\0' 'q')")
      checks=$((checks+1)); [ "$got" = "exit 218" ] || bad "the processor's run of a text of 999 bytes is: $got"
      got=$(ran "$(head -c 1000 /dev/zero | tr '\0' 'q')")
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run of a text of a thousand bytes is: $got"
    };;
  nest)
    # the arguments the last first, each on a line of its own, by a function that calls itself
    # and goes on: a level of calls an argument, on the process's own stack; with a thousand
    # arguments or more after the name the status is 75 and nothing is written
    SIZE=1353; STEPS=1200000; NOARG="exit 0"
    wrote() { shift; if [ $# -lt 1000 ]; then { for a in "$@"; do printf '%s\n' "$a"; done; } | tac | all_taken; else echo "exit 75"; fi; }
    # all at once; one byte a call; more than was offered; seven arguments; no argument; no
    # name; an empty argument among others; a failure at the first call, inside a string,
    # after the first line; the process ended at the first call and after the first line
    add "$(wrote nest a bc def)" 0 nest a bc def
    add "$(wrote nest a bc)" 1,1,1,1,1 nest a bc
    add "$(wrote nest a bc def)" 100,100 nest a bc def
    add "$(wrote nest 1 2 3 4 5 6 7)" 0 nest 1 2 3 4 5 6 7
    add "exit 0" 0 nest
    add "exit 0" 0
    add "$(wrote nest x "" y)" 0 nest x "" y
    add "exit 74" e5 nest a bc
    add "exit 74, wrote 62" 1,e9 nest a bc
    add "exit 74, wrote 62 63 0a" 0,0,e9 nest a bc
    add "killed" k nest a bc
    add "killed, wrote 62 63 0a" 0,0,k nest a bc
    # on the processor: 999 arguments, the deepest the entry lets through — 999 levels of the
    # call on the stack — and a thousand, the fewest it does not
    chip_runs() {
      local got
      args_runs
      got=$(ran $(seq 1 999))
      checks=$((checks+1)); [ "$got" = "$(wrote nest $(seq 1 999))" ] || bad "the processor's run with 999 arguments is not their 999 lines, the last first"
      got=$(ran $(seq 1 1000))
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with a thousand arguments is: $got"
      fails a bc
    };;
  mirror)
    # the arguments each on a line of its own, in the order given and then back, the last
    # first: a function that writes one's line, calls itself on the rest, and writes that line
    # again; with five hundred arguments or more after the name the status is 75 and nothing
    # is written
    SIZE=1381; STEPS=1200000; NOARG="exit 0"
    wrote() { shift; if [ $# -lt 500 ]; then { for a in "$@"; do printf '%s\n' "$a"; done; { for a in "$@"; do printf '%s\n' "$a"; done; } | tac; } | all_taken; else echo "exit 75"; fi; }
    # all at once; one byte a call; more than was offered; seven arguments; no argument; no
    # name; an empty argument among others; a failure at the first call, inside a string,
    # on the way back; the process ended at the first call and on the way back
    add "$(wrote mirror a bc def)" 0 mirror a bc def
    add "$(wrote mirror a bc)" 1,1,1,1,1,1,1,1,1,1 mirror a bc
    add "$(wrote mirror a bc def)" 100,100 mirror a bc def
    add "$(wrote mirror 1 2 3 4 5 6 7)" 0 mirror 1 2 3 4 5 6 7
    add "exit 0" 0 mirror
    add "exit 0" 0
    add "$(wrote mirror x "" y)" 0 mirror x "" y
    add "exit 74" e5 mirror a bc
    add "exit 74, wrote 61 0a 62" 0,0,1,e9 mirror a bc
    add "exit 74, wrote 61 0a 62 63 0a 62 63 0a" 0,0,0,0,0,0,e9 mirror a bc
    add "killed" k mirror a bc
    add "killed, wrote 61 0a 62 63 0a 62 63 0a" 0,0,0,0,0,0,k mirror a bc
    # on the processor: 499 arguments, the deepest the entry lets through, and five hundred
    chip_runs() {
      local got
      args_runs
      got=$(ran $(seq 1 499))
      checks=$((checks+1)); [ "$got" = "$(wrote mirror $(seq 1 499))" ] || bad "the processor's run with 499 arguments is not their lines there and back"
      got=$(ran $(seq 1 500))
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with five hundred arguments is: $got"
      fails a bc
    };;
  tree)
    # the items of the first argument, a small bracket language, a word a line, each after a
    # space for each bracket it stands in: the text read into a tree of blocks in a region of
    # the file's data, and the tree shown. A word is one byte; a space parts two items; a `)`
    # that closes nothing ends the text. With a text of sixteen bytes or more — more blocks
    # than the region has room for — the status is 75 and nothing is written
    SIZE=2725; STEPS=1200000; NOARG="exit 0"
    wrote() {
      shift; [ $# = 0 ] && { echo "exit 0"; return; }
      local t=$1 d=0 i c
      [ ${#t} -lt 16 ] || { echo "exit 75"; return; }
      { for ((i = 0; i < ${#t}; i++)); do c=${t:i:1}
          case $c in
            ' ') ;;
            '(') d=$((d+1));;
            ')') [ $d = 0 ] && break; d=$((d-1));;
            *) printf '%*s%s\n' $d '' "$c";;
          esac
        done; } | all_taken
    }
    # a text of words and lists; lists three deep; a list left open; a `)` that closes
    # nothing, with a word after it; fifteen bytes, the most the region has room for, and
    # sixteen, the fewest it has not; an empty text; no text; no name; a second argument,
    # which is not read; a failure at the first call, after a word, after a line; the process
    # ended at the first call and after a line
    add "$(wrote tree 'a (b c) d')" 0 tree 'a (b c) d'
    add "$(wrote tree '(a (b (c)))')" 0 tree '(a (b (c)))'
    add "$(wrote tree '((a b')" 0 tree '((a b'
    add "$(wrote tree 'a ) b')" 0 tree 'a ) b'
    add "$(wrote tree '(a(b(c(d(e(f(g(')" 0 tree '(a(b(c(d(e(f(g('
    add "exit 75" 0 tree '0123456789abcdef'
    add "exit 0" 0 tree ''
    add "exit 0" 0 tree
    add "exit 0" 0
    add "$(wrote tree 'x y' z)" 0 tree 'x y' z
    add "exit 74" e5 tree 'a (b)'
    add "exit 74, wrote 61" 0,e9 tree 'a (b)'
    add "exit 74, wrote 61 0a" 0,0,e9 tree 'a (b)'
    add "killed" k tree 'a (b)'
    add "killed, wrote 61 0a 20" 0,0,0,k tree 'a (b)'
    # on the processor: fifteen bytes of one list inside another — fifteen levels of each
    # call that may nest —, fifteen words, and sixteen bytes, the fewest the entry does not
    # let through
    chip_runs() {
      local got
      args_runs
      got=$(ran '(((((((((((((((')
      checks=$((checks+1)); [ "$got" = "exit 0" ] || bad "the processor's run with fifteen lists one inside another is: $got"
      got=$(ran '((((((((((((((a')
      checks=$((checks+1)); [ "$got" = "$(wrote tree '((((((((((((((a')" ] || bad "the processor's run with a word fourteen lists deep is: $got"
      got=$(ran 'abcdefghijklmno')
      checks=$((checks+1)); [ "$got" = "$(wrote tree 'abcdefghijklmno')" ] || bad "the processor's run with fifteen words is: $got"
      got=$(ran '0123456789abcdef')
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with a text of sixteen bytes is: $got"
      got=$(ran '(a (b c)) d (e)')
      checks=$((checks+1)); [ "$got" = "$(wrote tree '(a (b c)) d (e)')" ] || bad "the processor's run with lists and words is: $got"
      fails a bc
    };;
  mend)
    # the first argument, a small bracket language, written back on one line, mended: what
    # parts two items is dropped, every list is closed, and nothing is written of what
    # follows a `]` that closes nothing; then a line's end. The text is read into a tree of
    # blocks in a region of the file's data, and the tree written. A producer's. A word is
    # one byte; a space or a comma parts two items. With a text of twelve bytes or more —
    # more blocks than the region has room for — the status is 75 and nothing is written
    SIZE=2702; STEPS=1200000; NOARG="exit 0"
    wrote() {
      shift; [ $# = 0 ] && { echo "exit 0"; return; }
      local t=$1 d=0 i c
      [ ${#t} -lt 12 ] || { echo "exit 75"; return; }
      { for ((i = 0; i < ${#t}; i++)); do c=${t:i:1}
          case $c in
            ' '|',') ;;
            '[') printf '['; d=$((d+1));;
            ']') [ $d = 0 ] && break; printf ']'; d=$((d-1));;
            *) printf '%s' "$c";;
          esac
        done
        for ((; d > 0; d--)); do printf ']'; done
        printf '\n'; } | all_taken
    }
    # a text of words and lists, parted by spaces and commas; lists three deep; lists left
    # open; a `]` that closes nothing, with a word after it; eleven bytes, the most the
    # region has room for, and twelve, the fewest it has not; an empty text, of which the
    # line's end is written; no text; no name; a second argument, which is not read; a
    # failure at the first call, after a word, after a bracket; the process ended at the
    # first call and inside a list
    add "$(wrote mend 'a [b, c] d')" 0 mend 'a [b, c] d'
    add "$(wrote mend '[a[b[c]]]')" 0 mend '[a[b[c]]]'
    add "$(wrote mend '[a [b')" 0 mend '[a [b'
    add "$(wrote mend 'a] b')" 0 mend 'a] b'
    add "$(wrote mend '[a[b[c[d[e[')" 0 mend '[a[b[c[d[e['
    add "exit 75" 0 mend '0123456789ab'
    add "$(wrote mend '')" 0 mend ''
    add "exit 0" 0 mend
    add "exit 0" 0
    add "$(wrote mend 'x,y' z)" 0 mend 'x,y' z
    add "exit 74" e5 mend 'a [b]'
    add "exit 74, wrote 61" 0,e9 mend 'a [b]'
    add "exit 74, wrote 61 5b" 0,0,e9 mend 'a [b]'
    add "killed" k mend 'a [b]'
    add "killed, wrote 61 5b 62" 0,0,0,k mend 'a [b]'
    # on the processor: eleven bytes of one list inside another — eleven levels of each call
    # that may nest —, a word ten lists deep, eleven words, and twelve bytes, the fewest the
    # entry does not let through
    chip_runs() {
      local got
      args_runs
      got=$(ran '[[[[[[[[[[[')
      checks=$((checks+1)); [ "$got" = "$(wrote mend '[[[[[[[[[[[')" ] || bad "the processor's run with eleven lists one inside another is: $got"
      got=$(ran '[[[[[[[[[[a')
      checks=$((checks+1)); [ "$got" = "$(wrote mend '[[[[[[[[[[a')" ] || bad "the processor's run with a word ten lists deep is: $got"
      got=$(ran 'abcdefghijk')
      checks=$((checks+1)); [ "$got" = "$(wrote mend 'abcdefghijk')" ] || bad "the processor's run with eleven words is: $got"
      got=$(ran '0123456789ab')
      checks=$((checks+1)); [ "$got" = "exit 75" ] || bad "the processor's run with a text of twelve bytes is: $got"
      got=$(ran '[a,[b c]]d[')
      checks=$((checks+1)); [ "$got" = "$(wrote mend '[a,[b c]]d[')" ] || bad "the processor's run with lists and words is: $got"
      fails a bc
    };;
  scratch)
    # a function that asks the platform's memory module for a page (plat/mem_ir.shard: `get`,
    # the kernel's `mmap` under it), stores a word in it, reads it back and gives the page
    # back (`put`), under an entry that hands it 21: no argument read, nothing written. The
    # meaning's status is 42. Beside it the file's theorem allows the declared status 75 —
    # the kernel had no memory, or failed the return of it — and the process ended by the
    # kernel (x86/file_or.shard). WHICH of the three a run ends in is by the kernel's answers
    # to requests for memory, which a World does not show: so no case is the theorem's right
    # side evaluated (says.shard), and the model's run on each kernel is held to what the
    # model's rules of the two calls say (models/x86/linux.shard `map_to`, `on_munmap`) — each
    # one of the three. A kernel's memory answers stand after the `:` of a case
    # (models/x86/run_main.shard `kern_of`)
    SIZE=1141; STEPS=100000
    mm() { # WANT SPEC WHAT: the model's run of the file on the kernel SPEC
      local got; got=$("${RUN[@]}" cases $STEPS "$F" "$2" scratch 2>&1 | tail -1)
      checks=$((checks+1)); [ "$got" = "$1" ] || bad "the model's run where $3 is: $got — expected: $1"
    }
    model_runs() {
      mm "exit 42" ":1073741824,0" "the kernel grants a page at a free address and takes it back"
      mm "exit 75" "" "the kernel has no memory answer (it names address 0, which it may not grant)"
      mm "exit 75" ":e12" "the request for memory fails"
      mm "killed" ":k" "the kernel ends the process at the request"
      mm "exit 75" ":1073741824,e22" "the return of the page fails"
      mm "killed" ":1073741824,k" "the kernel ends the process at the return"
      mm "exit 75" ":4096" "the kernel names an address below the lowest a process may map"
      mm "exit 75" ":1073741825" "the kernel names an address that is no page's"
      mm "exit 75" ":4194304" "the kernel names the address of the file's own code"
      mm "exit 75" ":140737479962624" "the kernel names the first address of the stack"
      mm "exit 75" ":140737488347136,0" "the kernel names the last page of the stack"
      mm "exit 75" ":140737488355328,0" "the kernel names an address at the top of a process's addresses"
      mm "exit 42" ":140737488351232,0" "the kernel grants the last page below the top, above the stack"
    }
    chip_runs() {
      local rc v first= n42=0 n75=0 late= order=
      "$F" > "$OUT/chip.out" 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 42 ] || bad "the file's status is $rc, the meaning's 42"
      checks=$((checks+1)); [ ! -s "$OUT/chip.out" ] || bad "the file wrote, and its meaning writes nothing"
      # THE KERNEL REFUSES THE REQUEST: under a limit on the process's address space (in
      # kilobytes, from too little to start a process to plenty). A process that starts ends
      # with the declared status 75 where the limit leaves no page to grant, and with 42 above
      # that; nothing else, and the refusals below the grants
      for v in $(seq 4 4 2048); do
        rc=$( (ulimit -v $v; "$F" > /dev/null 2>&1) 2> /dev/null; echo $? )
        case $rc in
          42) n42=$((n42+1)); first=${first:-$v};;
          75) n75=$((n75+1)); first=${first:-$v}; [ $n42 = 0 ] || order="$order $v";;
          *) [ -z "$first" ] || late="$late $v:$rc";;
        esac
      done
      checks=$((checks+1)); [ $n75 -gt 0 ] || bad "under no limit on its address space did the file end with 75: the kernel's refusal of memory is not shown"
      checks=$((checks+1)); [ $n42 -gt 0 ] || bad "under no limit on its address space did the file end with 42"
      checks=$((checks+1)); [ -z "$late" ] || bad "a process that started under a limit ended otherwise than with 42 or 75:$late"
      checks=$((checks+1)); [ -z "$order" ] || bad "the file ended with 75 under a limit above one it ended with 42 under:$order"
    }
    ;;
  show)
    # the file named by the argument after the name, written out: opened, ALL OF IT read into
    # memory the reader asks the platform for — a buffer of 131072 bytes that doubles
    # (plat/whole_ir.shard) —, written, the buffer given back. Its theorem leaves to the
    # kernel's answers to requests for memory whether a run ends as the meaning says or with
    # 75 (x86/file_or.shard). NO CASE ON THE MODEL: the runner gives a kernel no file; the
    # processor's runs are these
    SIZE=3143; STEPS=0
    shown() { # WHAT STATUS EXPECTED-OUTPUT|- ARG…: the file run with ARG…
      local what=$1 want=$2 exp=$3 got; shift 3
      "$F" "$@" > "$OUT/chip.out" 2>/dev/null; got=$?
      checks=$((checks+1)); [ "$got" = "$want" ] || bad "$what: the status is $got, not $want"
      checks=$((checks+1)); if [ "$exp" = - ]; then [ ! -s "$OUT/chip.out" ]; else cmp -s "$exp" "$OUT/chip.out"; fi || bad "$what: the output is not what was expected"
    }
    chip_runs() {
      local rc n v first= n0=0 n75=0 late= order=
      printf 'hello, file\nsecond line\n' > "$OUT/small"; : > "$OUT/empty"
      shown "a small file" 0 "$OUT/small" "$OUT/small"
      shown "no argument" 2 -
      shown "a path that is not there" 1 - "$OUT/absent"
      shown "an empty file" 0 - "$OUT/empty"
      # sizes about a round's 65536 bytes, about what the first buffer holds (131072 less its
      # two words), and past it: the buffer doubles once, three times, six times
      for n in 5000 65535 65536 65537 131055 131056 131057 262144 1048576 5000000; do
        head -c $n /dev/urandom > "$OUT/b$n"
        shown "$n bytes" 0 "$OUT/b$n" "$OUT/b$n"
      done
      shown "a path of 5000 bytes" 2 - "$OUT/$(printf 'a%.0s' $(seq 1 5000))"
      shown "a directory, whose read fails" 74 - "$OUT"
      if [ -c /dev/full ]; then
        "$F" "$OUT/small" > /dev/full 2>/dev/null; rc=$?
        checks=$((checks+1)); [ "$rc" = 74 ] || bad "writing to a full device the file's status is $rc, not 74"
      fi
      # a pipe that gives the file in three pieces: every piece is read
      printf 'one\ntwo\nthree\n' > "$OUT/three"
      { printf 'one\n'; sleep 0.2; printf 'two\n'; sleep 0.2; printf 'three\n'; } | "$F" /dev/stdin > "$OUT/chip.out" 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/three" "$OUT/chip.out" || bad "a file given in three pieces is not written whole (status $rc)"
      # THE KERNEL REFUSES A REQUEST: under a limit on the process's address space (in
      # kilobytes), on a file of 1048576 bytes — four buffers asked for. A process that starts
      # ends with the declared status 75, nothing written, where the limit leaves no room for
      # a buffer, and with 0 and the whole file above that; nothing else, and the refusals
      # below the grants
      for v in $(seq 64 64 4096) 8192 16384; do
        rc=$( (ulimit -v $v; "$F" "$OUT/b1048576" > "$OUT/lim.out" 2>/dev/null) 2> /dev/null; echo $? )
        case $rc in
          0) n0=$((n0+1)); first=${first:-$v}; cmp -s "$OUT/b1048576" "$OUT/lim.out" || late="$late $v:0-but-not-the-file";;
          75) n75=$((n75+1)); first=${first:-$v}; [ $n0 = 0 ] || order="$order $v"; [ ! -s "$OUT/lim.out" ] || late="$late $v:75-but-wrote";;
          *) [ -z "$first" ] || late="$late $v:$rc";;
        esac
      done
      checks=$((checks+1)); [ $n75 -gt 0 ] || bad "under no limit on its address space did the file end with 75: the kernel's refusal of memory is not shown"
      checks=$((checks+1)); [ $n0 -gt 0 ] || bad "under no limit on its address space did the file end with 0"
      checks=$((checks+1)); [ -z "$late" ] || bad "a process that started under a limit ended otherwise than with 0 and the file, or with 75 and nothing:$late"
      checks=$((checks+1)); [ -z "$order" ] || bad "the file ended with 75 under a limit above one it ended with 0 under:$order"
    };;
  lex)
    # the file named by the argument after the name, READ WHOLE by the platform's reader into
    # memory that doubles, and lexed BY THE LEXER'S MODULE (examples/lex/lexer) in a part of
    # ONE range the entry asks the platform for, sized by the bytes read; a reading is
    # WRITTEN, a line a token, its text in the range's other part, and the status says how
    # it went. Its theorem leaves to the kernel's answers to
    # requests for memory whether a run ends as the meaning says or with 75
    # (x86/file_or.shard). NO CASE ON THE MODEL: the runner gives a kernel no file. The
    # processor's runs are these, and what each writes of a reading is held to THE MEANING RUN
    # BY AN ENGINE on the same file (test/lex_ref.shard, built here): the lexer and the lines
    # of its tokens as an ordinary program. The file's bytes are the evaluator's word, not K's
    # (claim_build.sh `WORD`; docs/LAW.md §6 ruling 55): these runs are what holds the file to
    # its theorem beside that word
    SIZE=9030; STEPS=0
    lexed() { # WHAT STATUS ARG…: the file run with ARG…; of a reading, what it wrote is the reference's
      local what=$1 want=$2 got; shift 2
      "$F" "$@" > "$OUT/chip.out" 2>/dev/null; got=$?
      checks=$((checks+1)); [ "$got" = "$want" ] || bad "$what: the status is $got, not $want"
      if [ "$want" = 0 ]; then
        "$REF" "$@" > "$OUT/ref.out" 2>/dev/null
        checks=$((checks+1)); cmp -s "$OUT/chip.out" "$OUT/ref.out" || bad "$what: what was written is not what the meaning gives ($(wc -c < "$OUT/chip.out") bytes written, $(wc -c < "$OUT/ref.out") by the reference)"
      else
        checks=$((checks+1)); [ ! -s "$OUT/chip.out" ] || bad "$what: something was written"
      fi
    }
    chip_runs() {
      local rc n v first= n0=0 n75=0 late= order=
      REF="$OUT/lex_ref"
      v3/build.sh $C/test/lex_ref.shard "$REF" --native --root v3 > "$OUT/ref.txt" 2>&1; rc=$?
      checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$REF" ]; } || { bad "the reference did not build (exit $rc)"; tail -5 "$OUT/ref.txt" | cut -c1-300; }
      printf '(fn f ((x Nat)) Nat  ; one\n  (g x "a \\" b" name.{u} %sq))\n' "'" > "$OUT/small"; : > "$OUT/empty"
      printf '(a "not ended' > "$OUT/open"; printf 'a {b}' > "$OUT/brace"
      head -c 300000 /dev/zero | tr '\0' 'a' > "$OUT/atom"       # one atom
      yes 'a' | tr '\n' ' ' | head -c 1048576 > "$OUT/atoms"     # an atom every second byte
      yes '; c' | head -c 500000 > "$OUT/coms"                    # comments, two tokens a line's end
      yes '(' | tr -d '\n' | head -c 200000 > "$OUT/parens"      # a token a byte
      lexed "a small source" 0 "$OUT/small"
      # the reference itself, held to the lines written out here: a line a token
      printf '%s\n' '(' 'a fn' 'a f' '(' '(' 'a x' 'a Nat' ')' ')' 'a Nat' 'c ; one' 'n' '(' 'a g' 'a x' 's a \" b' 'l name.' 'a u' '}' "'" 'a q' ')' ')' 'n' > "$OUT/small.want"
      checks=$((checks+1)); cmp -s "$OUT/chip.out" "$OUT/small.want" || bad "a small source: its lines are not the ones expected"
      lexed "no argument" 2
      lexed "a path that is not there" 1 "$OUT/absent"
      lexed "an empty file" 0 "$OUT/empty"
      lexed "a string that is not ended" 4 "$OUT/open"
      lexed "a brace no name opens" 4 "$OUT/brace"
      lexed "the lexer's own source" 0 v3/compile/examples/lex/lex_src.shard
      lexed "one atom of 300000 bytes" 0 "$OUT/atom"
      lexed "1048576 bytes, an atom every second" 0 "$OUT/atoms"
      lexed "500000 bytes of comments" 0 "$OUT/coms"
      lexed "200000 brackets, a token a byte" 0 "$OUT/parens"
      # sizes about a round's 65536 bytes, about what the reader's first buffer holds (131072
      # less its two words), the count the lexer once stopped at, and past them. The status is
      # the reference's: a count that cuts the text inside a string (118000 does) is a string
      # not ended, 4 and nothing written
      for n in 65535 65536 65537 118000 131055 131056 131057 5000000; do
        yes '(ab "c d" ; e' | head -c $n > "$OUT/s$n"
        "$REF" "$OUT/s$n" > /dev/null 2>&1; lexed "$n bytes of source" $? "$OUT/s$n"
      done
      lexed "a path of 5000 bytes" 2 "$OUT/$(printf 'a%.0s' $(seq 1 5000))"
      lexed "a directory, whose read fails" 74 "$OUT"
      # a pipe that gives the file in three pieces: every piece is read, and the lines are
      # those of the pieces as one file
      printf '(one\n "two" three)\n' > "$OUT/pieces"; "$REF" "$OUT/pieces" > "$OUT/ref.out" 2>/dev/null
      { printf '(one\n'; sleep 0.2; printf ' "two'; sleep 0.2; printf '" three)\n'; } | "$F" /dev/stdin > "$OUT/chip.out" 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 0 ] || bad "a file given in three pieces is not lexed whole (status $rc)"
      checks=$((checks+1)); cmp -s "$OUT/chip.out" "$OUT/ref.out" || bad "a file given in three pieces: what was written is not its lines"
      # and one whose string is ended only by the last piece's missing byte
      { printf '(one\n'; sleep 0.2; printf ' "two'; } | "$F" /dev/stdin > "$OUT/chip.out" 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 4 ] || bad "a file whose string is not ended is given the status $rc, not 4"
      # EVERY SOURCE FILE OF THE TREE, whatever its size: what the file writes of it is what
      # the meaning gives — those of 118000 bytes and more among them, which the lexer once
      # refused for a room fixed in its file
      local d=0 big=0 f a b
      n=0
      while IFS= read -r f; do
        [ "$(stat -c %s "$f")" -lt 118000 ] || big=$((big+1))
        n=$((n+1)); "$F" "$f" > "$OUT/chip.out" 2>/dev/null; a=$?; "$REF" "$f" > "$OUT/ref.out" 2>/dev/null; b=$?
        { [ "$a" = "$b" ] && cmp -s "$OUT/chip.out" "$OUT/ref.out"; } || { d=$((d+1)); [ $d -gt 3 ] || echo "   ($NAME: $f: status $a, the reference's $b)"; }
      done < <(find v3 -name '*.shard' -not -path 'v3/.cache/*' | sort)
      checks=$((checks+1)); { [ "$d" = 0 ] && [ "$n" -gt 900 ] && [ "$big" -gt 3 ]; } || bad "of the tree's $n sources — $big of 118000 bytes and more — $d are not lexed as the meaning says"
      echo "   ($NAME: the tree's sources: $n written as the meaning gives, $big of them of 118000 bytes and more)"
      # a write that fails: to a full device, and with the output closed
      "$F" "$OUT/small" > /dev/full 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 74 ] || bad "to a full device the status is $rc, not 74"
      "$F" "$OUT/small" >&- 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 74 ] || bad "with the output closed the status is $rc, not 74"
      # THE KERNEL REFUSES A REQUEST: under a limit on the process's address space (in
      # kilobytes), on the source of 1048576 bytes — the reader's four buffers, then one range
      # of fifty-six bytes a byte read for the tokens and the text. A process that starts ends with the
      # declared status 75, nothing written, where the limit leaves no room for one of them,
      # and with 0 and the reading above that; nothing else, and the refusals below the grants
      "$REF" "$OUT/atoms" > "$OUT/lim.want" 2>/dev/null
      for v in $(seq 64 64 2048) 4096 8192 16384 32768 49152 57344 61440 65536 81920 131072 262144; do
        rc=$( (ulimit -v $v; "$F" "$OUT/atoms" > "$OUT/lim.out" 2>/dev/null) 2> /dev/null; echo $? )
        case $rc in
          0) n0=$((n0+1)); first=${first:-$v}; cmp -s "$OUT/lim.want" "$OUT/lim.out" || late="$late $v:0-but-not-the-reading";;
          75) n75=$((n75+1)); first=${first:-$v}; [ $n0 = 0 ] || order="$order $v"; [ ! -s "$OUT/lim.out" ] || late="$late $v:75-but-wrote";;
          *) [ -z "$first" ] || late="$late $v:$rc";;
        esac
      done
      checks=$((checks+1)); [ $n75 -gt 0 ] || bad "under no limit on its address space did the file end with 75: the kernel's refusal of memory is not shown"
      checks=$((checks+1)); [ $n0 -gt 0 ] || bad "under no limit on its address space did the file end with 0"
      checks=$((checks+1)); [ -z "$late" ] || bad "a process that started under a limit ended otherwise than with 0 and the reading, or with 75 and nothing:$late"
      checks=$((checks+1)); [ -z "$order" ] || bad "the file ended with 75 under a limit above one it ended with 0 under:$order"
    };;
  flat)
    # the file named by the argument after the name, READ WHOLE by the platform's reader,
    # LEXED BY THE LEXER'S MODULE, PARSED BY THE PARSER'S and PRINTED, a line a node at the
    # top, by the formatter's flat printer — three modules of code behind views in one file,
    # their memory ONE range the entry asks the platform for, sized by the bytes read (ten
    # units of sixteen bytes a byte and 4096: three for the tokens, six for the tree, one
    # for the text); the status says how it went. Its theorem leaves to the kernel's answers
    # to requests for memory whether a run ends as the meaning says or with 75, and 75 is
    # also where the tree would stand more than a thousand frames deep, or a part of the
    # range has no room (x86/file_or.shard; docs/LAW.md §6, 57). NO CASE ON THE MODEL: the
    # runner gives a kernel no file. The processor's runs are these, and what each writes is
    # held to THE MEANING RUN BY AN ENGINE on the same file (test/flat_ref.shard, built
    # here): the formatter's lexer, parser and flat printer as an ordinary program. The
    # file's bytes are the evaluator's word, not K's (claim_build.sh `WORD`; docs/LAW.md §6
    # ruling 55): these runs are what holds the file to its theorem beside that word
    SIZE=14568; STEPS=0
    printed() { # WHAT STATUS ARG…: the file run with ARG…; of a tree printed, what it wrote is the reference's
      local what=$1 want=$2 got; shift 2
      "$F" "$@" > "$OUT/chip.out" 2>/dev/null; got=$?
      checks=$((checks+1)); [ "$got" = "$want" ] || bad "$what: the status is $got, not $want"
      if [ "$want" = 0 ]; then
        "$REF" "$@" > "$OUT/ref.out" 2>/dev/null
        checks=$((checks+1)); cmp -s "$OUT/chip.out" "$OUT/ref.out" || bad "$what: what was written is not what the meaning gives ($(wc -c < "$OUT/chip.out") bytes written, $(wc -c < "$OUT/ref.out") by the reference)"
      else
        checks=$((checks+1)); [ ! -s "$OUT/chip.out" ] || bad "$what: something was written"
      fi
    }
    nest() { local k=$1; { head -c $k /dev/zero | tr '\0' '('; printf a; head -c $k /dev/zero | tr '\0' ')'; } > "$OUT/nest$k"; }
    chip_runs() {
      local rc n v first= n0=0 n75=0 late= order=
      REF="$OUT/flat_ref"
      v3/build.sh $C/test/flat_ref.shard "$REF" --native --root v3 > "$OUT/ref.txt" 2>&1; rc=$?
      checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$REF" ]; } || { bad "the reference did not build (exit $rc)"; tail -5 "$OUT/ref.txt" | cut -c1-300; }
      printf '(fn f ((x Nat)) Nat  ; one\n  (g x "a \\" b" name.{u} %sq))\n\n\n; top\n(use  a   b)\n' "'" > "$OUT/small"; : > "$OUT/empty"
      printf '(a "not ended' > "$OUT/open"; printf 'a {b}' > "$OUT/brace"
      printf '(a (b c)' > "$OUT/unclosed"; printf '(a) b)' > "$OUT/closes"
      head -c 300000 /dev/zero | tr '\0' 'a' > "$OUT/atom"                # one atom
      yes 'a' | tr '\n' ' ' | head -c 1048576 > "$OUT/atoms"              # an atom every second byte
      yes '; c' | head -c 500000 > "$OUT/coms"                             # comments, a line each
      yes '(a (b "c d") e.{u v}) ; f' | head -n 200000 > "$OUT/five"      # 5200000 bytes of lists, a line each
      head -c 5000000 "$OUT/five" > "$OUT/cut"                             # the same, ended inside a list
      printed "a small source" 0 "$OUT/small"
      # the reference itself, held to the lines written out here: a line a node at the top,
      # a list on one line with one space between two of its nodes
      printf '%s\n' "(fn f ((x Nat)) Nat ; one (g x \"a \\\" b\" name.{u} 'q))" '' '' '; top' '(use a b)' > "$OUT/small.want"
      checks=$((checks+1)); cmp -s "$OUT/chip.out" "$OUT/small.want" || { bad "a small source: its lines are not the ones expected"; head -c 300 "$OUT/chip.out"; }
      printed "no argument" 2
      printed "a path that is not there" 1 "$OUT/absent"
      printed "an empty file" 0 "$OUT/empty"
      printed "a string that is not ended" 4 "$OUT/open"
      printed "a brace no name opens" 4 "$OUT/brace"
      printed "a bracket that is not closed" 5 "$OUT/unclosed"
      printed "a bracket that closes nothing" 5 "$OUT/closes"
      printed "the parser's own source" 0 v3/compile/examples/flat/cst_src.shard
      printed "one atom of 300000 bytes" 0 "$OUT/atom"
      printed "1048576 bytes, an atom every second" 0 "$OUT/atoms"
      printed "500000 bytes of comments" 0 "$OUT/coms"
      printed "5200000 bytes of lists" 0 "$OUT/five"
      printed "5000000 bytes that end inside a list" 5 "$OUT/cut"
      # THE LIMIT OF A THOUSAND FRAMES: 999 brackets open at once, with the frame at the top,
      # are a thousand, and the tree is printed; one more is the declared status 75, where
      # the meaning — which has no limit — would print it; and 200000 never closed are 75
      # before the parser comes to their end, where the meaning has no tree
      nest 999; nest 1000
      printed "999 brackets open at once" 0 "$OUT/nest999"
      printed "1000 brackets open at once, past the limit of frames" 75 "$OUT/nest1000"
      "$REF" "$OUT/nest1000" > /dev/null 2>&1; rc=$?
      checks=$((checks+1)); [ "$rc" = 0 ] || bad "the meaning does not print 1000 brackets open at once (status $rc): the limit is not the code's alone"
      head -c 200000 /dev/zero | tr '\0' '(' > "$OUT/parens"
      printed "200000 brackets never closed" 75 "$OUT/parens"
      # sizes about a round's 65536 bytes and about what the reader's first buffer holds
      # (131072 less its two words). The status is the reference's: a count that cuts the
      # text inside a string is a string not ended, inside a list a bracket not closed
      for n in 65535 65536 65537 131055 131056 131057; do
        yes '(ab "c d") ; e' | head -c $n > "$OUT/s$n"
        "$REF" "$OUT/s$n" > /dev/null 2>&1; printed "$n bytes of source" $? "$OUT/s$n"
      done
      printed "a path of 5000 bytes" 2 "$OUT/$(printf 'a%.0s' $(seq 1 5000))"
      printed "a directory, whose read fails" 74 "$OUT"
      # a pipe that gives the file in three pieces: every piece is read, and the lines are
      # those of the pieces as one file
      printf '(one\n "two" three)\n(four)\n' > "$OUT/pieces"; "$REF" "$OUT/pieces" > "$OUT/ref.out" 2>/dev/null
      { printf '(one\n'; sleep 0.2; printf ' "two'; sleep 0.2; printf '" three)\n(four)\n'; } | "$F" /dev/stdin > "$OUT/chip.out" 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 0 ] || bad "a file given in three pieces is not printed whole (status $rc)"
      checks=$((checks+1)); cmp -s "$OUT/chip.out" "$OUT/ref.out" || bad "a file given in three pieces: what was written is not its lines"
      # EVERY SOURCE FILE OF THE TREE, whatever its size — the proofs kept as text among
      # them, of megabytes a line —: what the file writes of it, and its status, are what the
      # meaning gives
      local d=0 big=0 f a b
      n=0
      while IFS= read -r f; do
        [ "$(stat -c %s "$f")" -lt 118000 ] || big=$((big+1))
        n=$((n+1)); "$F" "$f" > "$OUT/chip.out" 2>/dev/null; a=$?; "$REF" "$f" > "$OUT/ref.out" 2>/dev/null; b=$?
        { [ "$a" = "$b" ] && cmp -s "$OUT/chip.out" "$OUT/ref.out"; } || { d=$((d+1)); [ $d -gt 3 ] || echo "   ($NAME: $f: status $a, the reference's $b)"; }
      done < <(find v3 -name '*.shard' -not -path 'v3/.cache/*' | sort)
      checks=$((checks+1)); { [ "$d" = 0 ] && [ "$n" -gt 900 ] && [ "$big" -gt 3 ]; } || bad "of the tree's $n sources — $big of 118000 bytes and more — $d are not printed as the meaning says"
      echo "   ($NAME: the tree's sources: $n written as the meaning gives, $big of them of 118000 bytes and more)"
      # a write that fails: to a full device, and with the output closed
      "$F" "$OUT/small" > /dev/full 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 74 ] || bad "to a full device the status is $rc, not 74"
      "$F" "$OUT/small" >&- 2>/dev/null; rc=$?
      checks=$((checks+1)); [ "$rc" = 74 ] || bad "with the output closed the status is $rc, not 74"
      # THE KERNEL REFUSES A REQUEST: under a limit on the process's address space (in
      # kilobytes), on the source of 1048576 bytes — the reader's four buffers, then ONE
      # range of a hundred and sixty bytes a byte read. A process that starts ends with the
      # declared status 75, nothing written, where the limit leaves no room for one of them,
      # and with 0 and the text above that; nothing else, and the refusals below the grants
      "$REF" "$OUT/atoms" > "$OUT/lim.want" 2>/dev/null
      for v in $(seq 64 64 2048) 4096 8192 16384 32768 65536 131072 163840 180224 196608 262144 524288; do
        rc=$( (ulimit -v $v; "$F" "$OUT/atoms" > "$OUT/lim.out" 2>/dev/null) 2> /dev/null; echo $? )
        case $rc in
          0) n0=$((n0+1)); first=${first:-$v}; cmp -s "$OUT/lim.want" "$OUT/lim.out" || late="$late $v:0-but-not-the-text";;
          75) n75=$((n75+1)); first=${first:-$v}; [ $n0 = 0 ] || order="$order $v"; [ ! -s "$OUT/lim.out" ] || late="$late $v:75-but-wrote";;
          *) [ -z "$first" ] || late="$late $v:$rc";;
        esac
      done
      checks=$((checks+1)); [ $n75 -gt 0 ] || bad "under no limit on its address space did the file end with 75: the kernel's refusal of memory is not shown"
      checks=$((checks+1)); [ $n0 -gt 0 ] || bad "under no limit on its address space did the file end with 0"
      checks=$((checks+1)); [ -z "$late" ] || bad "a process that started under a limit ended otherwise than with 0 and the text, or with 75 and nothing:$late"
      checks=$((checks+1)); [ -z "$order" ] || bad "the file ended with 75 under a limit above one it ended with 0 under:$order"
    };;
esac
