#!/usr/bin/env bash
# v3/compile/test/claim_build.sh [PROGRAM…] — the BUILD PROGRAMS of the example programs whose
# proofs are claimed, not written: `greet`, `say`, `up`, `skip` — a test on a byte, walked both
# ways — and `tally` — a loop that counts —, and `twice`, `echo`, `shout`, `wrap`, `digits`,
# `bars` and `flags`, whose code and claim a producer wrote (v3/compile/PRODUCER.md)
# (v3/compile/examples/NAME/NAME_build.shard) — `under`, by hand, the first program whose code makes a list
# in a buffer and shows by a test of a length that the buffer has room, `nums`, a
# producer's program on such a buffer, `rev`, by hand, the first whose code BUILDS A VALUE
# OF LINKED PARTS, a chain of cells in a region (v3/compile/lib/region.shard), `back` and
# `sift`, two producers' programs on such a region, `thrice`, by hand, the first that
# FREES MEMORY AND USES IT AGAIN: a pool of blocks with a free list beside a region, the
# pool's memory said as pieces that lie apart (v3/compile/lib/blocks.shard,
# blocks_reg.shard), `nest`, by hand, the first with A FUNCTION THAT CALLS ITSELF
# AND GOES ON, its file's theorem within a stated depth (v3/compile/x86/file.shard
# `file_ends_deep`), `mirror`, a producer's program with such a function, `duo`, by hand, the
# first with TWO FUNCTIONS THAT CALL EACH OTHER, each tied within a depth by an induction on a
# bound whose case that cannot be a lemma of `False` closes, and `tree`, by hand,
# the first whose data is A TREE: a text read into blocks in a region by a function that calls
# itself twice, and shown by one that calls itself and goes round (v3/compile/lib/grow.shard,
# scan.shard, tree.shard), `mend`, a producer's program on such a tree — and `fills`, a
# producer's too, which is FUNCTIONS WITH NO
# FILE: three that make a list in a buffer their caller gives and two that write one whole
# (v3/compile/lib/fill.shard); of it the claim, the build, the facts and the ties are held, and
# nothing of a file — and `own`, by hand, functions with no file too: seven that WRITE IN
# PLACE, on memory said as pieces that lie apart (v3/compile/lib/own.shard, blocks.shard) — a
# block taken from a pool and given back, a chain of cells built and given back —, the walk
# handed the library's names by the kit — and `lex`, by hand, the lexer of the formatter (v3/tools/shardfmt), its
# source unchanged, as a PROGRAM: the file named by its argument READ WHOLE by the platform's
# reader (v3/compile/plat/whole) and lexed BY THE LEXER'S MODULE (examples/lex/lexer, a
# directory behind a view with its own build and its own kept proofs: the loop's ONE tie is
# there, split on the input, the state, a string's flag and an atom's bytes), in a part of
# ONE range the program asks the platform's memory module for and keeps to its process's
# end, the tokens written a line each and the status saying how it went. The program's own
# code reads the tokens BY THE LAYOUT THE MODULE PUBLISHES (examples/lex/toks.shard; records
# in a range of their own, v3/compile/lib/recs.shard `recs_at`; ties whose answer is a
# relation, v3/compile/tie_r.shard), the input a span of bytes in a region of its own, the
# reader's buffer (lib/span.shard), the lines pushed a byte at a time at the mark of an
# allotting library of the text's own, their room by a bound proven by hand:
# thirteen ties, and its file's theorem linked on no parameter over FIVE directories. ITS
# FILE'S BYTES ARE THE EVALUATOR'S:
# a build reads what the file function answers by K's evaluation, which gives out on a list
# of more than some eight thousand elements, and this file of five modules was the first that
# long — the toolchain's evaluator runs the same term, and the build says whose word the
# bytes are (docs/LAW.md §6 ruling 55). Its cases are the processor's runs, what each writes held to THE
# MEANING RUN BY AN ENGINE on the same file (cases.sh; test/lex_ref.shard) — and `show`, by hand, the first that OPENS A FILE AND READS IT, ALL OF
# IT WHATEVER ITS SIZE: it calls the kernel's `open` itself and the platform's reader of a
# whole file across its view (v3/compile/plat/whole: memory asked of the platform that
# doubles), on four parts — the system call, the platform's input and output, its memory
# module, the reader —, and of its file the processor's runs are held, under limits on its
# address space among them, and no case on the model (the runner gives a kernel
# no file) — and `flat`, by hand, THE FORMATTER'S LEXER, PARSER AND FLAT PRINTER, their text
# unchanged, AS ONE PROGRAM OF THREE MODULES: the lexer's module and the parser's, each a
# directory behind a view with its own build and its own kept proofs
# (examples/lex/lexer, examples/flat/parser; the tokens' layout and the tree's published:
# docs/LAW.md §6, 63), and the program's own, the printer — two functions that call each
# other over the formatter's tree, a type that holds a list of itself, tied within a depth
# in the form that may end early — with an entry that reads a file whole, asks the platform
# ONCE for memory sized by the bytes read, carves it for the tokens, the tree and the text,
# calls the lexer and the parser across their views and writes each node at the top on a
# line. Its run checks and links SIX directories; with its ties are held the copies of the
# formatter's parser and printer, line for line, A RUN OF THE CODE AGAINST THE MEANING BY AN
# ENGINE (test/flat_code.shard), and of its file the processor's runs, each held to the
# meaning run by an engine (cases.sh; test/flat_ref.shard) —
# and `tell`, which is `say` with its string-length loop in A LIBRARY BEHIND
# A VIEW, built on its own and linked: a script of its own (seam_link.sh), run here as a
# program of the sweep. Each is a
# project's own program: it links the toolchain's view (v3/meta) and the library that builds a
# claim (v3/compile/claim_build.shard, over the walk, v3/compile/walk.shard, and the file's
# step, v3/compile/file_walk.shard), hands it the program's kit, and builds the claim
# (v3/compile/examples/NAME/NAME_claim.shard) as a module in memory: the tie of each function's code, stated
# at a World, and the theorem that the program's FILE ends as its meaning says
# (v3/compile/x86/file.shard), each with its proof `auto` and each answered with the proof
# state the library filled the goal in; K decides each. Before them the build states what the
# proofs want of the MEANING's functions — that each leaves the World of a process that has
# stopped as it is, and the status the meaning gives — and proves that the same way
# (v3/compile/stop_walk.shard): no file holds those. Then the program writes the file: its
# bytes are read off the term the accepted theorem names, K is asked that the term is those
# bytes, and the file is written after K's accept.
# Held here, of each program: the claim alone loads with nothing refused and its theorems
# pending — only the claim is in the tree, no proof of it —; the build program loads checked
# against the view and builds; the meaning's file holds no theorem of what the build makes;
# run, the facts of the meaning are stated, each question is filled, K accepts each fact, each
# tie and the file's theorem; THE SAME RUN then checks the directories of the views they rest
# on — the kernel's (v3/os/world), the platform module's (v3/compile/plat/io) — and LINKS:
# K's check of each once more, where every law of a view is its proof, leaves it on Lean's
# three axioms and no parameter, and nothing of the session is left on one; the equation of
# the file's bytes is accepted on no axiom, the module closes in a session with no failure,
# and the file is written at its size. Of the
# file (v3/compile/test/cases.sh): for cases of the kernel's answers and arguments — every byte
# taken at once, a byte or a few a call, more than was offered, no argument, no name, an empty
# argument, failures and the process ended by the kernel at several places — the theorem's
# right side, evaluated (v3/compile/test/says.shard), is what was expected and is the model's
# run of the file, one line each — the model's runner (v3/models/x86/run_main.shard) built as
# a program of its own for it: a build of seconds, and a program's cases run in seconds where
# the loader's `--run` of the runner took a quarter of an hour for `thrice`'s fourteen —; and
# the processor's runs: what the program is to write and
# status 0, the same as the model's run; with the output closed, to a full device and to a
# pipe nobody reads the status of a failed write or the kernel's signal; for `say` and `up` a
# pipe that fills.
# K's records are read from the program's own printing of what the view handed it: a build
# program is a project's, and its report is the level of verdict these projects chose
# (docs/LAW.md §6 ruling 35). So these programs' proofs and files are checked here, on the
# native engine alone; the libraries they rest on are checked on both by
# compile/test/compile_file_test.sh, compile_NAME_test.sh and compile_produced_test.sh.
#
# With no argument every program is checked, at most V3_CLAIM_JOBS of them at a time (default
# 3) AND BY MEMORY: a program's build holds about 4 GB while it lasts, and the built
# program's run after it — the claim's proofs, the two views' directories checked, and every
# theorem checked once more linked — from 1 GB to 20, by the program (measured of runs
# that searched: docs/OPEN.md §1; a bound for each: `peak`, below). A program
# is started where the peaks of those running and its own stay within V3_CLAIM_GB (default:
# seven tenths of the memory free at the start, at most 280). NATIVE ONLY — an entrypoint of
# v3/test.sh under V3_NATIVE=1 and a step of CI's `native` job —: each program is built by the
# native loader (`v3/build.sh SRC OUT --native`, a checked load that links the implementations
# of the toolchain's two views: half a minute on their kept checks, which `v3/build.sh --keep`
# makes — about three minutes, once for a loader — and the sweep runs before its builds start;
# about three minutes for a build that finds none and checks the two itself. Its run, which
# replays, is a minute or two on the development machine — `lex`'s three, `show`'s four —;
# asked to find or to fill it is as long as its search, `lex`'s eighteen) — after
# `v3/build.sh --all`.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
ME=v3/compile/test/claim_build.sh
# THE WAY A PROGRAM'S RUN ANSWERS ITS QUESTIONS (v3/compile/claim_build.shard, "the proofs kept
# for a module"; docs/LAW.md §6, 62). With nothing said every run REPLAYS: each tie and each
# file's theorem is answered from the proofs kept beside its claim, each law of a view from
# those kept beside its implementation, K checks every one, and nothing is searched — what a
# build is, and what CI runs. V3_CLAIM_WAY=find: every run searches and keeps nothing, as a
# build did before proofs were kept: the check that the walk still finds these proofs, run on
# request. V3_CLAIM_WAY=fill is v3/compile/fill.sh's: each run is asked to fill its claim's
# kept proofs. No other run writes one, and this script checks that
WAY=${V3_CLAIM_WAY:-replay}
case $WAY in
  replay) FLAG=();;
  find) FLAG=(--find);;
  fill) FLAG=(--fill);;
  *) echo "$ME: V3_CLAIM_WAY is replay (the default), find or fill, not $WAY"; exit 2;;
esac
# the most a program's run holds, in GB (docs/OPEN.md §1), for the sweep's lanes
peak() {
  case $1 in
    show) echo 36;;
    lex) echo 16;;
    flat) echo 24;;
    tell) echo 18;;
    tree|mend) echo 15;;
    rev|echo|sift|nest|nums|digits|up|flags) echo 9;;
    fills|own|ownf|scratch|hop) echo 5;;
    *) echo 7;;
  esac
}
if [ $# != 1 ]; then
  # each program by a run of this script, V3_CLAIM_JOBS at a time; their lines in the order given
  [ $# = 0 ] && set -- greet say show up twice echo shout wrap skip tally digits bars flags under nums rev back sift thrice nest mirror duo tree mend scratch hop fills own ownf flat lex tell
  mkdir -p v3/.cache
  ALL=$(mktemp -d "v3/.cache/claim_build.XXXXXX")
  trap 'rm -rf "$ALL"' EXIT
  # the kept checks of the toolchain's two views, made or found standing before the builds
  # start: builds started at the same moment find no record and each makes the two itself
  # (v3/build.sh, KEPT CHECKS). No check of this test — a build that finds no record checks
  # the directories itself, and its own checks decide
  echo "   (claim_build: $(v3/build.sh --keep 2>&1 | tail -1))"
  # BY MEMORY: a program is started where fewer than V3_CLAIM_JOBS run and the peaks of those
  # running and its own (`peak`, below) stay within V3_CLAIM_GB — or where none runs. The
  # default budget is seven tenths of the memory free when the sweep starts, and no more than
  # 280 GB, what CI's job was sized for; the largest programs then run with few beside them
  budget=${V3_CLAIM_GB:-$(awk '/^MemAvailable:/ { g = int($2 * 0.7 / 1048576); print (g > 280 ? 280 : (g < 1 ? 1 : g)) }' /proc/meminfo 2>/dev/null)}
  budget=${budget:-90}
  declare -A held=()
  pending=("$@"); used=0; running=0
  while [ ${#pending[@]} -gt 0 ] || [ $running -gt 0 ]; do
    for pid in "${!held[@]}"; do
      kill -0 "$pid" 2>/dev/null || { used=$((used - held[$pid])); running=$((running - 1)); unset "held[$pid]"; }
    done
    rest=()
    for p in ${pending[@]+"${pending[@]}"}; do
      w=$(peak "$p")
      if [ $running -lt "${V3_CLAIM_JOBS:-3}" ] && { [ $((used + w)) -le "$budget" ] || [ $running = 0 ]; }; then
        "$ME" "$p" > "$ALL/$p.txt" 2>&1 &
        held[$!]=$w; used=$((used + w)); running=$((running + 1))
      else
        rest+=("$p")
      fi
    done
    pending=(${rest[@]+"${rest[@]}"})
    [ $running = 0 ] || sleep 2
  done
  wait
  total=0; failed=0
  for p in "$@"; do
    cat "$ALL/$p.txt"
    line=$(grep -E "^${p}_build: [0-9]+ checks, [0-9]+ failed$" "$ALL/$p.txt" | tail -1)
    if [ -z "$line" ]; then echo "claim_build: no summary of $p"; failed=$((failed+1)); continue; fi
    total=$((total + $(echo "$line" | sed -E 's/.*: ([0-9]+) checks.*/\1/')))
    failed=$((failed + $(echo "$line" | sed -E 's/.* ([0-9]+) failed$/\1/')))
  done
  echo "claim_build: $total checks, $failed failed"
  exit $failed
fi

P=$1
# a program and a library behind a view: its own script, which ends with this one's summary line
[ "$P" = tell ] && exec v3/compile/test/seam_link.sh
# TIES: the claim's theorems before the file's. FACTS: what the build makes of the meaning, in
# the order it states them — a function's after those of the functions it calls. FILE: the
# name of the file's theorem; none for functions that are no program
FILE=${P}_file_ends
# WORD: whose word the file's bytes are (docs/LAW.md §6 ruling 55). K: K accepted that the file
# function answers them, and the evaluator's run of the same term gave the same. EV: a file of
# more than some eight thousand bytes, which K's reduction does not reach — the evaluator's
# run answers them, K was not asked, and the build says so (the lexer)
WORD=K
# VIEWS: the views a program's theorems rest on, where they are not the two below — `scratch`,
# whose file has the platform's memory module and not its `write_all`; `ownf`, functions with
# no file that call the platform's `write_all`
VIEWS=
LAWS=
# D: the directory of a program that stands in another program's
D=
case $P in
  greet) TIES="greet_at_tie"; FACTS="greet_status";;
  say)   TIES="say_at_tie0 say_at_tie1 say_at_tie2 say_at_tie3"; FACTS="say_line_stops say_status say_each_stops";;
  show)  TIES="show_at_tie0 show_at_tie1 show_at_tie2"; FACTS="show_status show_file_stops show_opened_stops show_path_stops show_rest_stops"; VIEWS="v3/os/world v3/compile/plat/io v3/compile/plat/mem v3/compile/plat/whole";;
  up)    TIES="up_at_tie0 up_at_tie1 up_at_tie2 up_at_tie3"; FACTS="up_each_stops up_status up_line_stops up_all_stops";;
  twice) TIES="twice_at_tie0 twice_at_tie1 twice_at_tie2 twice_at_tie3"; FACTS="twice_line_stops twice_status twice_each_stops";;
  echo)  TIES="echo_at_tie0 echo_at_tie1 echo_at_tie2 echo_at_tie3 echo_at_tie4 echo_at_tie5 echo_at_tie6"; FACTS="echo_more_stops echo_status echo_first_stops";;
  shout) TIES="shout_at_tie0 shout_at_tie1 shout_at_tie2 shout_at_tie3"; FACTS="shout_line_stops shout_status shout_each_stops";;
  wrap)  TIES="wrap_at_tie0 wrap_at_tie1 wrap_at_tie2 wrap_at_tie3"; FACTS="wrap_line_stops wrap_status wrap_each_stops";;
  skip)  TIES="skip_at_tie0 skip_at_tie1 skip_at_tie2 skip_at_tie3 skip_at_tie4 skip_at_tie5"; FACTS="skip_line_stops skip_status skip_each_stops";;
  tally) TIES="tally_at_tie0 tally_at_tie1"; FACTS="tally_go_stops tally_status";;
  digits) TIES="digits_at_tie0 digits_at_tie1 digits_at_tie2 digits_at_tie3 digits_at_tie4 digits_at_tie5"; FACTS="digits_line_stops digits_status digits_each_stops";;
  bars)  TIES="bars_at_tie0 bars_at_tie1 bars_at_tie2 bars_at_tie3"; FACTS="bar_stops bars_status bars_each_stops";;
  flags) TIES="flags_at_tie0 flags_at_tie1 flags_at_tie2 flags_at_tie3 flags_at_tie4 flags_at_tie5"; FACTS="flags_line_stops flags_status flags_each_stops";;
  under) TIES="under_at_tie0 under_at_tie1 under_at_tie2 under_at_tie3 under_at_tie4 under_at_tie5"; FACTS="under_each_stops under_status under_line_stops under_all_stops";;
  nums)  TIES="nums_at_tie0 nums_at_tie1 nums_at_tie2 nums_at_tie3 nums_at_tie4"; FACTS="nums_line_stops nums_status nums_all_stops";;
  rev)   TIES="rev_at_tie0 rev_at_tie1 rev_at_tie2 rev_at_tie3 rev_at_tie4 rev_at_tie5 rev_at_tie6"; FACTS="rev_line_stops rev_status rev_each_stops";;
  back)  TIES="back_at_tie0 back_at_tie1 back_at_tie2 back_at_tie3 back_at_tie4 back_at_tie5 back_at_tie6"; FACTS="back_item_stops back_status back_each_stops";;
  sift)  TIES="sift_at_tie0 sift_at_tie1 sift_at_tie2 sift_at_tie3 sift_at_tie4 sift_at_tie5 sift_at_tie6 sift_at_tie7 sift_at_tie8"; FACTS="sift_line_stops sift_status sift_each_stops";;
  thrice) TIES="thrice_at_tie0 thrice_at_tie1 thrice_at_tie2 thrice_at_tie3 thrice_at_tie4 thrice_at_tie5 thrice_at_tie6 thrice_at_tie7 thrice_at_tie8 thrice_at_tie9 thrice_at_tie10 thrice_at_tie11 thrice_at_tie12"; FACTS="thrice_line_stops thrice_status thrice_each_stops";;
  nest)  TIES="nest_at_tie0 nest_at_tie1 nest_at_tie2 nest_at_tie3"; FACTS="nest_line_stops nest_status nest_each_stops";;
  mirror) TIES="mirror_at_tie0 mirror_at_tie1 mirror_at_tie2 mirror_at_tie3"; FACTS="mirror_line_stops mirror_status mirror_each_stops";;
  duo)   TIES="duo_b_of duo_a_tie duo_at_tie2 duo_at_tie3 duo_at_tie4 duo_at_tie5"; FACTS=;;
  tree)  TIES="tree_at_tie0 tree_at_tie1 tree_at_tie2 tree_at_tie3 tree_at_tie4 tree_at_tie5 tree_at_tie6 tree_at_tie7 tree_at_tie8"; FACTS="pad_stops tree_status show_stops tree_first_stops";;
  mend)  TIES="mend_at_tie0 mend_at_tie1 mend_at_tie2 mend_at_tie3 mend_at_tie4 mend_at_tie5 mend_at_tie6 mend_at_tie7"; FACTS="wr_stops mend_status mend_first_stops";;
  fills) TIES="fills_at_tie0 fills_at_tie1 fills_at_tie2 fills_at_tie3 fills_at_tie4"; FACTS="digits_out_stops whole_line_stops"; FILE=;;
  own)   TIES="own_at_tie0 own_at_tie1 own_at_tie2 own_at_tie3 own_at_tie4 own_at_tie5 own_at_tie6"; FACTS=; FILE=;;
  ownf)  TIES="ownf_tie0 ownf_tie1 ownf_tie2 ownf_tie3 ownf_tie4"; FACTS=; FILE=; VIEWS="v3/os/world v3/compile/plat/io";;
  flat)  TIES="heap_alloc_tie byte_push_tie fl_push_tie fl_copy_tie fl_items_of fl_node_tie fl_tops_tie fx_print_tie fx_parsed_tie fx_lexed_tie fx_carve_tie fx_ask_tie fx_run_tie fx_strlen_tie fx_path_tie fx_entry_tie"; FACTS="flat_parsed_stops flat_status flat_lexed_stops flat_file_stops flat_opened_stops flat_path_stops flat_rest_stops"; WORD=EV; LAWS="compile.examples.lex.lexer.lexer_tied compile.examples.flat.parser.parser_tied"; VIEWS="v3/os/world v3/compile/plat/io v3/compile/plat/mem v3/compile/plat/whole v3/compile/examples/lex/lexer v3/compile/examples/flat/parser";;
  scratch) TIES="scratch_tie0 scratch_tie1 scratch_tie2"; FACTS="scratch_status"; VIEWS="v3/os/world v3/compile/plat/mem";;
  hop) TIES="hop_tie0"; FACTS="idle_stops"; FILE=; VIEWS="v3/os/world v3/compile/plat/mem";;
  lex)   TIES="heap_alloc_tie byte_push_tie lx_copy_tie lx_rec_out_tie lx_lines_tie lx_strlen_tie lx_print_tie lx_lexed_tie lx_carve_tie lx_ask_tie lx_run_tie lx_path_tie lx_entry_tie"; FACTS="lex_done_stops lex_status lex_file_stops lex_opened_stops lex_path_stops lex_rest_stops"; WORD=EV; LAWS="compile.examples.lex.lexer.lexer_tied"; VIEWS="v3/os/world v3/compile/plat/io v3/compile/plat/mem v3/compile/plat/whole v3/compile/examples/lex/lexer";;
  *) echo "$ME: no program $P (greet, say, show, up, twice, echo, shout, wrap, skip, tally, digits, bars, flags, under, nums, rev, back, sift, thrice, nest, mirror, duo, tree, mend, scratch, hop, fills, own, ownf, flat, lex, tell)"; exit 1;;
esac
NAME=${P}_build
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
OUT=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "$NAME: $*"; fail=$((fail+1)); }
C=v3/compile
# the program's directory and the module prefix of its files (D: a program that stands in
# another's directory)
E=$C/examples/${D:-$P}
M=compile.examples.${D:-$P}
LOAD=(v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX")
# the model's runner, built in (4), and the theorem's right side evaluated
MODEL="$OUT/${NAME}_model"
RUN=("$MODEL")
# the meaning runs on the model's World: the kernel's view is a root, its implementation linked
SAYS=("${LOAD[@]}" --run compile.test.says.main $C/test/says.shard v3/os/world -- "$P")
# THE VIEWS a program's theorems rest on, whose directories its run checks and links: the
# kernel's, and the platform module's for a program that has a file — but one that says its
# own (`scratch`: the kernel's and the platform's memory module's)
[ -n "$VIEWS" ] || { VIEWS="v3/os/world v3/compile/plat/io"; [ -n "$FILE" ] || VIEWS="v3/os/world"; }
THEOREMS="$TIES $FILE"
n=$(echo $THEOREMS | wc -w)

# ---- (1) the claim alone: read, nothing refused, its theorems pending
"${LOAD[@]}" $E/${P}_claim.shard > "$OUT/claim.txt" 2>&1
checks=$((checks+1)); grep -q "^LOAD: .* refused 0  pending $n .* errors 0\$" "$OUT/claim.txt" || { bad "the claim alone is not 0 refused, $n pending, 0 errors"; grep -E '^LOAD:|READ-ERROR|LOAD-ERROR|REFUSE' "$OUT/claim.txt" | head -5 | cut -c1-300; }
for t in $THEOREMS; do
  checks=$((checks+1)); grep -q "^PENDING $M.${P}_claim.$t auto_missing" "$OUT/claim.txt" || bad "$t is not pending in the claim alone"
done
# `lex`'s meaning is the formatter's lexer, ITS TEXT UNCHANGED: the copy the claim is stated of
# is the span of the printer's file, line for line (blank lines at the span's end apart)
if [ "$P" = lex ]; then
  trim() { awk '{ l[NR] = $0 } END { n = NR; while (n > 0 && l[n] == "") n--; for (i = 1; i <= n; i++) print l[i] }'; }
  checks=$((checks+1)); diff <(sed -n '/^;; ---- bytes/,$p' $E/lex_src.shard | trim) <(sed -n '/^;; ---- bytes/,/^;; ---- the parser/p' v3/tools/shardfmt/print/cst.shard | sed '$d' | trim) > "$OUT/copy.txt" 2>&1 && [ -s $E/lex_src.shard ] || { bad "lex_src.shard is not the lexer of v3/tools/shardfmt/print/cst.shard, line for line"; head -6 "$OUT/copy.txt" | cut -c1-200; }
fi
# `flat`'s meanings are the formatter's parser and its flat printer, THEIR TEXT UNCHANGED: the
# copies are the spans of the printer's two files, line for line. And THE CODE IS RUN AGAINST
# THE MEANING by an engine (test/flat_code.shard): the lexer's loop, the parser's code and
# the printer's, each a module run by the intermediate machine, on sources that have every kind of node,
# a blank line, both kinds of comment, and no reading: the tree read back from its blocks
# and the text are what the formatter's own functions give
if [ "$P" = flat ]; then
  trim() { awk '{ l[NR] = $0 } END { n = NR; while (n > 0 && l[n] == "") n--; for (i = 1; i <= n; i++) print l[i] }'; }
  F=v3/tools/shardfmt/print
  checks=$((checks+1)); diff <(sed -n '/^(type CNode/,/^;; ---- the parser/p' $E/cst_src.shard | sed '$d' | trim) <(sed -n '/^(type CNode/,/^;; ---- bytes/p' $F/cst.shard | sed '$d' | trim) > "$OUT/copy.txt" 2>&1 && grep -q '^(type CNode' $E/cst_src.shard || { bad "cst_src.shard's tree is not the type of $F/cst.shard, line for line"; head -5 "$OUT/copy.txt" | cut -c1-200; }
  checks=$((checks+1)); diff <(sed -n '/^;; ---- the parser/,$p' $E/cst_src.shard | trim) <(sed -n '/^;; ---- the parser/,$p' $F/cst.shard | trim) > "$OUT/copy.txt" 2>&1 && grep -q '^(fn parse ' $E/cst_src.shard || { bad "cst_src.shard is not the parser of $F/cst.shard, line for line"; head -5 "$OUT/copy.txt" | cut -c1-200; }
  checks=$((checks+1)); diff <(sed -n '/^;; ---- flat emission/,$p' $E/flat_src.shard | trim) <(sed -n '/^;; ---- flat emission/,/^;; ---- the head line/p' $F/layout.shard | sed '$d' | trim) > "$OUT/copy.txt" 2>&1 && grep -q '^(fn em_flat ' $E/flat_src.shard || { bad "flat_src.shard is not the flat printer of $F/layout.shard, line for line"; head -5 "$OUT/copy.txt" | cut -c1-200; }
  v3/build.sh $C/test/flat_code.shard "$OUT/flat_code" --native --root v3 v3/os/world > "$OUT/code_build.txt" 2>&1; rc=$?
  checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$OUT/flat_code" ]; } || { bad "the program that runs the code did not build (exit $rc)"; tail -3 "$OUT/code_build.txt" | cut -c1-300; }
  mkdir -p "$OUT/src"
  printf 'a' > "$OUT/src/1"; printf "(fn f ((x Nat)) Nat\n  (+ x 1))\n" > "$OUT/src/2"
  printf "'a '(b 'c) \"str\" x.{u v}\n" > "$OUT/src/3"; printf "; top comment\n(a ; trail\n  b)\n\n\n\n(c)\n" > "$OUT/src/4"
  printf "(a\n\n b\n\n)\n\n" > "$OUT/src/5"; printf "((((a))))  (b (c (d 'e)))\n; c1\n; c2\n\n(z)" > "$OUT/src/6"
  printf ')' > "$OUT/src/7"; printf '(a' > "$OUT/src/8"; printf "x.{a ; c\n}" > "$OUT/src/9"; printf "'" > "$OUT/src/10"; : > "$OUT/src/11"
  ( ulimit -s unlimited; "$OUT/flat_code" "$OUT"/src/{1,2,3,4,5,6,7,8,9,10,11} $E/flat_src.shard $C/examples/duo/duo_src.shard v3/std/host.shard > "$OUT/code.txt" 2>&1 ); rc=$?
  checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the code and the meaning differ on $rc sources"; grep -v '^same' "$OUT/code.txt" | head -4 | cut -c1-300; }
  checks=$((checks+1)); [ "$(grep -c '^same [0-9]' "$OUT/code.txt")" = 10 ] && [ "$(grep -cx 'same none' "$OUT/code.txt")" = 4 ] || { bad "the code's run is not ten readings and four sources with none"; cut -c1-80 "$OUT/code.txt" | head -14; }
fi
# and the meaning's file proves nothing of what the build makes: the family has no instance
# written by hand
# (functions tied to no meaning of a file of their own — `ownf` — have none)
[ ! -f $E/${P}_src.shard ] || { checks=$((checks+1)); [ "$(grep -c -E '^\(theorem [a-z0-9_]+_(status|stopped|dead|stops)[ )]' $E/${P}_src.shard)" = 0 ] || bad "$E/${P}_src.shard states a fact the build makes"; }

# ---- (2) the program: loaded checked against the view, built natively. The build keeps its
# text under the binary's name (v3/bin/emit/), so each program's binary has a name of its own
PROG="$OUT/${NAME}_prog"
s=$(date +%s)
v3/build.sh $E/$NAME.shard "$PROG" --native --root v3 > "$OUT/build.txt" 2>&1; rc=$?
b=$(( $(date +%s) - s ))
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$PROG" ]; } || { bad "the program did not build (exit $rc)"; tail -5 "$OUT/build.txt" | cut -c1-300; }

# ---- (3) the run: each question filled, K's record of each theorem, the module closed, the
# file's bytes accepted by K and the file written
ok() { # NAME: accepted, and LINKED — K's check once more where each view is its implementation
        # — on Lean's axioms alone, on no parameter
  local t=$1 axs other
  checks=$((checks+1)); grep -q "^K: ACCEPT $t " "$OUT/run.txt" || bad "K did not accept $t"
  checks=$((checks+1)); [ "$(grep -c "^LINK $t " "$OUT/run.txt")" = 1 ] || bad "the link has not one record of $t"
  axs=$(grep "^LINK $t " "$OUT/run.txt" | sed -E 's/.* axioms=([^ ]*) params=.*/\1/')
  other=$(echo "$axs" | tr ',' '\n' | grep -v -x -e propext -e Quot.sound -e Classical.choice | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t, linked, rests on $other"
  checks=$((checks+1)); grep "^LINK $t " "$OUT/run.txt" | grep -q ' params=$' || bad "$t, linked, rests on a parameter"
}
F="$OUT/$P"
s=$(date +%s)
WRITE=(); [ -z "$FILE" ] || WRITE=(--write "$F")
# the claim's kept proofs: as they stand before the run
KEPT=$E/${P}_claim.kept.auto.shard
kept0=none; [ ! -f "$KEPT" ] || kept0=$(sha256sum < "$KEPT")
"$PROG" v3 "$EXPORT" "$INDEX" $E/${P}_claim.shard $VIEWS ${FLAG[@]+"${FLAG[@]}"} ${WRITE[@]+"${WRITE[@]}"} > "$OUT/run.txt" 2>&1; rc=$?
r=$(( $(date +%s) - s ))
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the program's run failed (exit $rc)"; grep -v -E '^question|^  note|^K: ACCEPT' "$OUT/run.txt" | head -12 | cut -c1-400; }
# the facts of the meaning are the first questions, in the order they are stated
checks=$((checks+1)); [ "$(grep -c '^fact: ' "$OUT/run.txt")" = "$(echo $FACTS | wc -w)" ] || { bad "the facts stated are not $FACTS"; grep '^fact: ' "$OUT/run.txt" | cut -c1-120; }
for f in $FACTS; do
  checks=$((checks+1)); grep -q "^fact: (theorem $f " "$OUT/run.txt" || bad "the fact $f is not stated"
done
# a fact of the meaning is made and proven by every run; a theorem of the claim is answered
# the run's way — replayed from its kept proof, found by the walk, or, in a run asked to fill,
# either, or by the proof kept for its statement under another key (a re-key)
k=0
for t in $FACTS; do
  checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k (the fact $t) is not filled by the walk"
  ok $M.${P}_claim.$t
  k=$((k+1))
done
for t in $THEOREMS; do
  case $WAY in
    replay) checks=$((checks+1)); grep -qx "question $k: replayed from its kept proof" "$OUT/run.txt" || bad "question $k ($t) is not replayed from its kept proof";;
    find) checks=$((checks+1)); grep -qx "question $k: filled by the walk" "$OUT/run.txt" || bad "question $k ($t) is not filled by the walk";;
    fill) checks=$((checks+1)); grep -qx -e "question $k: filled by the walk" -e "question $k: replayed from its kept proof" -e "question $k: its kept proof stands under the present key" "$OUT/run.txt" || bad "question $k ($t) is neither found, replayed nor re-keyed";;
  esac
  ok $M.${P}_claim.$t
  k=$((k+1))
done
# what a run searched and what it wrote, by its way: a replay searches nothing but the facts —
# in the claim and in every view's directory — and neither it nor a run that finds writes or
# touches a file of kept proofs; a run asked to fill writes the claim's, and no library's
kept1=none; [ ! -f "$KEPT" ] || kept1=$(sha256sum < "$KEPT")
case $WAY in
  replay)
    checks=$((checks+1)); [ "$(grep -c ': filled by the walk$' "$OUT/run.txt")" = "$(echo $FACTS | wc -w)" ] || bad "a replay searched for more than the facts of the meaning"
    checks=$((checks+1)); [ "$(grep -c '^kept: ' "$OUT/run.txt")" = 0 ] && [ "$kept0" = "$kept1" ] || bad "a replay wrote kept proofs";;
  find)
    checks=$((checks+1)); [ "$(grep -c ': replayed from its kept proof$' "$OUT/run.txt")" = 0 ] || bad "a run that finds replayed a kept proof"
    checks=$((checks+1)); [ "$(grep -c '^kept: ' "$OUT/run.txt")" = 0 ] && [ "$kept0" = "$kept1" ] || bad "a run that finds wrote kept proofs";;
  fill)
    checks=$((checks+1)); [ "$(grep -c '^kept: ' "$OUT/run.txt")" = 1 ] && grep -q "^kept: $KEPT: $n proofs, " "$OUT/run.txt" || { bad "the run asked to fill did not write the $n proofs of $KEPT and no other file"; grep '^kept: \|NOT KEPT\|NOT WRITTEN' "$OUT/run.txt" | head -3 | cut -c1-200; };;
esac
checks=$((checks+1)); [ "$(grep -c -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|^IMPL-ERROR|^LINK-ERROR|LEFT OPEN|NO FACT MADE|^no fact stated| pending$' "$OUT/run.txt")" = 0 ] || { bad "the run has a refusal, an error, a question left or a fact not made"; grep -E '^K: REFUSE|^PENDING|^READ-ERROR|^LOAD-ERROR|LEFT OPEN|NO FACT MADE|^no fact stated' "$OUT/run.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -qx "module $M.${P}_claim: closed; failures of the session: 0" "$OUT/run.txt" || bad "the module $M.${P}_claim did not close in a session with no failure"
# a run that links a module of the examples' own — `lex` the lexer's, `flat` the lexer's and
# the parser's (LAWS) — checks it: each law's proof is K's in this session, run from the
# proofs that module's own build kept, or found under its own kit
for l in $LAWS; do
  checks=$((checks+1)); grep -qx "DISCHARGE $l proved" "$OUT/run.txt" || bad "the law $l is not proved in the session that links"
done
# the link left nothing on a parameter
checks=$((checks+1)); [ "$(grep '^LINK ' "$OUT/run.txt" | grep -vc ' params=$')" = 0 ] || { bad "the link left a theorem on a parameter"; grep '^LINK ' "$OUT/run.txt" | grep -v ' params=$' | head -3 | cut -c1-200; }
# ---- (3b) WHAT A RUN DOES WITH KEPT PROOFS THAT ARE NOT THERE OR NOT RIGHT, on one program
# (`own`: seven ties, no fact, no file, a run of seconds), whatever the sweep's way, each on a
# kept file of the test's own (`--kept`): a build with NO kept proof of a question searches
# for none, writes none, leaves each pending and fails; one whose kept proof is another
# question's is refused that question and fails; a run asked to fill, given no file, finds
# every proof and writes the file it was pointed at and not the tree's; and a build replays
# what that run wrote; and THE RE-KEY: of kept proofs that stand under another key — as a change
# of the key's form leaves every one — a build tries none and fails, a run asked to fill runs
# each on its question, searches for none and writes the tree's file byte for byte, and where
# one of them no longer closes its goal that question alone is searched for
if [ "$P" = own ] && [ -f "$KEPT" ]; then
  again() { "$PROG" v3 "$EXPORT" "$INDEX" $E/${P}_claim.shard $VIEWS "$@"; }
  count() { grep -c "$1" "$2"; }
  # (a) nothing kept
  again --kept "$OUT/none.kept.auto.shard" > "$OUT/none.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" != 0 ] || bad "a build with no kept proofs did not fail"
  checks=$((checks+1)); [ "$(count ': NO KEPT PROOF of this statement' "$OUT/none.txt")" = "$n" ] && [ "$(count '^PENDING .* kept_missing' "$OUT/none.txt")" = "$n" ] || bad "a build with no kept proofs did not leave its $n questions pending as kept_missing"
  checks=$((checks+1)); [ "$(count ': filled by the walk$' "$OUT/none.txt")" = 0 ] || bad "a build with no kept proofs SEARCHED"
  checks=$((checks+1)); [ "$(count '^kept: ' "$OUT/none.txt")" = 0 ] && [ ! -e "$OUT/none.kept.auto.shard" ] || bad "a build with no kept proofs WROTE a kept file"
  # (b) the first two entries with each other's keys: each question finds the other's proof
  k1=$(awk '/^\(proof-for/ { print $4 " " $5; exit }' "$KEPT")
  k2=$(awk '/^\(proof-for/ { c++; if (c == 2) { print $4 " " $5; exit } }' "$KEPT")
  sed -e "s/(req $k1 /(req @ /" -e "s/(req $k2 /(req $k1 /" -e "s/(req @ /(req $k2 /" "$KEPT" > "$OUT/swap.kept.auto.shard"
  checks=$((checks+1)); { [ -n "$k1" ] && [ -n "$k2" ] && ! cmp -s "$KEPT" "$OUT/swap.kept.auto.shard"; } || bad "the test did not exchange two keys of $KEPT"
  swap0=$(sha256sum < "$OUT/swap.kept.auto.shard")
  again --kept "$OUT/swap.kept.auto.shard" > "$OUT/swap.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" != 0 ] || bad "a build whose kept proofs are two other questions' did not fail"
  checks=$((checks+1)); [ "$(count ': ITS KEPT PROOF IS REFUSED' "$OUT/swap.txt")" = 2 ] && [ "$(count '^PENDING .* kept_refused' "$OUT/swap.txt")" = 2 ] || { bad "the two questions given each other's proofs are not refused them"; grep -E 'KEPT PROOF|^PENDING' "$OUT/swap.txt" | head -4 | cut -c1-200; }
  checks=$((checks+1)); [ "$(count ': replayed from its kept proof$' "$OUT/swap.txt")" = $((n - 2)) ] && [ "$(count ': filled by the walk$' "$OUT/swap.txt")" = 0 ] || bad "the other questions are not replayed, or one was searched for"
  checks=$((checks+1)); [ "$(sha256sum < "$OUT/swap.kept.auto.shard")" = "$swap0" ] || bad "a build changed the kept file it refused"
  # (c) asked to fill, at a file of the test's: every proof found, that file written, the
  # tree's untouched
  again --fill --kept "$OUT/fresh.kept.auto.shard" > "$OUT/fresh.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 0 ] && [ "$(count ': filled by the walk$' "$OUT/fresh.txt")" = "$n" ] || bad "a run asked to fill, with nothing kept, did not find its $n proofs (exit $rc)"
  checks=$((checks+1)); [ "$(count '^kept: ' "$OUT/fresh.txt")" = 1 ] && grep -q "^kept: $OUT/fresh.kept.auto.shard: $n proofs, " "$OUT/fresh.txt" || bad "a run asked to fill did not write the file it was pointed at"
  checks=$((checks+1)); [ "$(sha256sum < "$KEPT")" = "$kept1" ] || bad "a run pointed at a kept file of its own touched the tree's"
  # (d) and a build replays what it wrote
  again --kept "$OUT/fresh.kept.auto.shard" > "$OUT/refresh.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 0 ] && [ "$(count ': replayed from its kept proof$' "$OUT/refresh.txt")" = "$n" ] && [ "$(count ': filled by the walk$' "$OUT/refresh.txt")" = 0 ] || bad "a build does not replay the proofs a fill just wrote (exit $rc)"
  # (e) every entry of the tree's file under another policy part, the key's third number
  sed -E 's/^(\(proof-for [^ ]+ \(req [0-9]+ [0-9]+) [0-9]+ /\1 7 /' "$KEPT" > "$OUT/rekey.kept.auto.shard"
  checks=$((checks+1)); [ "$(count '^(proof-for [^ ]* (req [0-9]* [0-9]* 7 ' "$OUT/rekey.kept.auto.shard")" = "$n" ] && ! cmp -s "$KEPT" "$OUT/rekey.kept.auto.shard" || bad "the test did not put the $n entries of $KEPT under another key"
  rekey0=$(sha256sum < "$OUT/rekey.kept.auto.shard")
  # a build finds a kept proof by its whole key and tries no other
  again --kept "$OUT/rekey.kept.auto.shard" > "$OUT/rekey_build.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" != 0 ] && [ "$(count '^PENDING .* kept_missing' "$OUT/rekey_build.txt")" = "$n" ] || bad "a build did not leave pending, as kept_missing, the $n questions whose kept proofs stand under another key (exit $rc)"
  checks=$((checks+1)); [ "$(count ': its kept proof stands under the present key$' "$OUT/rekey_build.txt")" = 0 ] && [ "$(count ': filled by the walk$' "$OUT/rekey_build.txt")" = 0 ] && [ "$(sha256sum < "$OUT/rekey.kept.auto.shard")" = "$rekey0" ] || bad "a build TRIED a kept proof under another key, searched, or wrote the file"
  # a run asked to fill runs each, searches for none, and writes the tree's file
  cp "$OUT/rekey.kept.auto.shard" "$OUT/rekey1.kept.auto.shard"
  again --fill --kept "$OUT/rekey1.kept.auto.shard" > "$OUT/rekey_fill.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 0 ] && [ "$(count ': its kept proof stands under the present key$' "$OUT/rekey_fill.txt")" = "$n" ] && [ "$(count ': filled by the walk$' "$OUT/rekey_fill.txt")" = 0 ] || { bad "a run asked to fill did not re-key its $n kept proofs with no search (exit $rc)"; grep -E '^question |^PENDING' "$OUT/rekey_fill.txt" | head -4 | cut -c1-200; }
  checks=$((checks+1)); cmp -s "$OUT/rekey1.kept.auto.shard" "$KEPT" || bad "the file a re-key wrote is not the tree's, byte for byte"
  # (f) and with the first of them a proof that does not close its goal: that question is
  # searched for, the others re-keyed
  awk 'BEGIN { done = 0 } /^\(proof-for/ && !done { print $1, $2, $3, $4, $5, $6, $7, "(by (exact Nat.zero)))"; done = 1; next } { print }' "$OUT/rekey.kept.auto.shard" > "$OUT/broke.kept.auto.shard"
  checks=$((checks+1)); [ "$(count '(by (exact Nat.zero)))$' "$OUT/broke.kept.auto.shard")" = 1 ] || bad "the test did not break one kept proof"
  again --fill --kept "$OUT/broke.kept.auto.shard" > "$OUT/broke.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 0 ] && [ "$(count ': its kept proof stands under the present key$' "$OUT/broke.txt")" = $((n - 1)) ] && [ "$(count ': filled by the walk$' "$OUT/broke.txt")" = 1 ] || { bad "a kept proof that no longer closes its goal was not searched for alone (exit $rc)"; grep -E '^question |^PENDING' "$OUT/broke.txt" | head -4 | cut -c1-200; }
  checks=$((checks+1)); [ "$(sha256sum < "$KEPT")" = "$kept1" ] || bad "a re-key at a file of the test's own touched the tree's"
fi
if [ -z "$FILE" ]; then
  # functions with no file: nothing is written, and nothing is said of one
  checks=$((checks+1)); [ "$(grep -c -E '^file of |^written: ' "$OUT/run.txt")" = 0 ] || bad "a file is spoken of, and the claim states none"
  echo "   ($NAME: built in $b s, run in $r s)"
  echo "$NAME: $checks checks, $fail failed"
  exit $fail
fi
. $C/test/cases.sh
checks=$((checks+1)); grep -qx "file of $M.${P}_claim.${P}_file_ends: $SIZE bytes" "$OUT/run.txt" || { bad "the file read off the theorem is not $SIZE bytes"; grep '^file of' "$OUT/run.txt"; }
# WHOSE WORD THE BYTES ARE, said once. K's: K accepted that the file function answers the bytes
# read, on no axiom at all, and the evaluator's run of the same term gave the same bytes. The
# evaluator's, of a file K's reduction does not reach: K was asked no such thing
checks=$((checks+1)); [ "$(grep -c '^the bytes are ' "$OUT/run.txt")" = 1 ] || { bad "the run does not say, once, whose word the file's bytes are"; grep '^the bytes are ' "$OUT/run.txt" | cut -c1-160; }
if [ "$WORD" = K ]; then
  checks=$((checks+1)); grep "^K: ACCEPT $M.${P}_claim_file.written " "$OUT/run.txt" | grep -q ' axioms= params=$' || bad "the equation of the file's bytes rests on an axiom"
  checks=$((checks+1)); grep -qx "the bytes are K's: it accepted that the file function answers them; the evaluator's run of the same term gives the same" "$OUT/run.txt" || { bad "the evaluator's run of the file function's term did not give K's bytes"; grep '^the bytes are \|DIFFER' "$OUT/run.txt" | cut -c1-240; }
else
  checks=$((checks+1)); grep -q "^the bytes are THE EVALUATOR'S: its run of the file function's term answers them; K's reduction does not reach them, and K was not asked what they are\$" "$OUT/run.txt" || { bad "the run does not say that the bytes are the evaluator's"; grep '^the bytes are ' "$OUT/run.txt" | cut -c1-240; }
  checks=$((checks+1)); [ "$(grep -c "^K: ACCEPT $M.${P}_claim_file.written " "$OUT/run.txt")" = 0 ] || bad "K is recorded as accepting the bytes of a file it cannot read"
fi
checks=$((checks+1)); grep -qx "written: $F" "$OUT/run.txt" && [ "$(stat -c %s "$F" 2>/dev/null)" = "$SIZE" ] || bad "the file is not written at its $SIZE bytes"

# ---- (4) the cases: what the theorem says of each is what was expected, and is the model's
# run of the file. The runner links no view of the toolchain: its build is a load of the
# model's files and a compile
v3/build.sh v3/models/x86/run_main.shard "$MODEL" --native --root v3 > "$OUT/model.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -x "$MODEL" ]; } || { bad "the model's runner did not build (exit $rc)"; tail -5 "$OUT/model.txt" | cut -c1-300; }
# (a program with no case on the model — `show`, whose kernel must hold a file — has none here)
: > "$OUT/says.txt"; : > "$OUT/runs.txt"
if [ ${#WANT[@]} != 0 ]; then
  "${SAYS[@]}" "${CASES[@]}" 2>&1 | tail -${#WANT[@]} > "$OUT/says.txt"
  "${RUN[@]}" cases $STEPS "$F" "${CASES[@]}" 2>&1 | tail -${#WANT[@]} > "$OUT/runs.txt"
fi
for i in "${!WANT[@]}"; do
  sy=$(sed -n "$((i+1))p" "$OUT/says.txt"); rn=$(sed -n "$((i+1))p" "$OUT/runs.txt")
  checks=$((checks+1)); [ "$sy" = "${WANT[$i]}" ] || bad "in case $((i+1)) the theorem says: $sy — expected: ${WANT[$i]}"
  checks=$((checks+1)); [ "$rn" = "$sy" ] || bad "in case $((i+1)) the model's run is: $rn — the theorem says: $sy"
done
# and the runs a theorem leaves to the kernel's answers to requests for memory, which a World
# does not show: the model's run on each such kernel (cases.sh `model_runs`, of `scratch`)
! declare -F model_runs > /dev/null || model_runs

# ---- (5) the processor
if [ "$(uname -s)-$(uname -m)" = "Linux-x86_64" ]; then
  chmod +x "$F"
  chip_runs
else
  echo "$NAME: not an x86-64 Linux machine: the processor's runs are skipped"
fi

echo "   ($NAME: built in $b s, run in $r s)"
echo "$NAME: $checks checks, $fail failed"
exit $fail
