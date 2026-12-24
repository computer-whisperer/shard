#!/usr/bin/env bash
# v3/search/test/cost.sh [--out DIR] [--against DIR] [PROGRAM…] — WHAT A BUILD OF THE COMPILE
# STEP COSTS, question by question: a measurement, not a gate. Nothing runs it but a person or
# an agent at work on the prover (v3/compile/keys.shard, pieces.shard, judge.shard), the walk
# or the search under them, who wants the cost of a change on real ties under real kits — the
# search's test theorems (findproof.sh) hold what a search tries, and are too small to cost.
#   PROGRAM   a program of v3/compile/examples by its name: its build program NAME_build.shard
#             built by the native loader and run on NAME_claim.shard. DIR/NAME where the
#             build program and the claim stand in a directory of another name; and where
#             examples/DIR/NAME is A MODULE BEHIND A VIEW (lex/lexer, flat/parser,
#             tell/strlen), its build program DIR/NAME_build.shard run on that directory and
#             no other view checked — the lexer's loop, the tree's longest search, is
#             lex/lexer's. NAME@CLAIM for another claim of that
#             directory, CLAIM_claim.shard — a part of a claim, a variant of a kit against
#             the same claim. NAME:VIEW,VIEW… names the directories of the views the run
#             checks and links; by default the kernel's and the platform module's, for `own`
#             the kernel's alone. With none named: own, up, thrice — seven, eleven and
#             nineteen questions, about three minutes together.
#   --out DIR      what each run printed is kept there: NAME.out, NAME.times (each line with
#                  the moment it was written; NAME.t0 the run's start and end), NAME.err
#                  (the runtime's figures)
#   --against DIR  a run kept so, beside this one: each question's seconds then and now, the
#                  function entries' change, and whether the two runs printed the same lines
# Printed for each program: the seconds of each part of its run — the loads, each question,
# the file's theorem, K's check of each view's directory, the link (`parts`, below) —; and
# of the whole run the seconds, the FUNCTION ENTRIES as the runtime counts them (SHARD_STATS=1,
# `calls_total`), the largest resident set, and a digest of what it printed. The entries do
# not move with what else the machine runs; the seconds do — compare seconds only between
# runs on a quiet machine. A change that is to find what was found prints the same lines:
# read the digest before the cost.
# Each run is asked to FIND (`--find`): a build with nothing said replays the proofs kept for its
# claim and searches nothing (v3/compile/claim_build.shard, "the proofs kept for a module"), and
# what is costed here is the search.
# After `v3/build.sh --all`. Exit: the programs that did not build or did not run to their end.
set -u
cd "$(dirname "$0")/../../.."
NAME=cost
OUTD=; AG=; progs=()
while [ $# -gt 0 ]; do
  case $1 in
    --out) OUTD=$2; shift 2;;
    --against) AG=$2; shift 2;;
    --*) echo "$NAME: usage: cost.sh [--out DIR] [--against DIR] [PROGRAM…]"; exit 2;;
    *) progs+=("$1"); shift;;
  esac
done
[ ${#progs[@]} -gt 0 ] || progs=(own up thrice)
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$NAME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$NAME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
TMP=$(mktemp -d "v3/.cache/$NAME.XXXXXX")
# what a build leaves under v3/bin for each program built here — its emit directory and its
# log, by the output's name (v3/build.sh) — goes with the scratch directory when the script
# ends: a hundred megabytes a program, which nothing reads again
made=()
tidy() { local m; for m in ${made[@]+"${made[@]}"}; do [ -n "$m" ] && rm -rf "v3/bin/emit/$m" "v3/bin/$m.build.log"; done; rm -rf "$TMP"; }
trap tidy EXIT
[ -n "$OUTD" ] || OUTD=$TMP/out
mkdir -p "$OUTD"
E=v3/compile/examples
failed=0
stat() { grep -o "$1 [0-9]*" "$2" 2>/dev/null | grep -o '[0-9]*$'; }
# the seconds of each part of a run, from its lines with their moments, each part from the
# part before it to the line that ends it, so that the parts are the whole: `load` to the
# first line; a question to its own line (`lib q`: a question of a view's own build, in the
# check); `file` to the claim's module closed — the file's theorem, its bytes —; `check` to
# the next view's check or to the link — K's check of a view's directory —; `link` to the
# last line; `exit` to the process's end. A label that comes again is numbered.
parts() {
  awk -v t0="$2" -v t1="$3" '
    function put(k, w) { n[k]++; printf "%s\t%.1f\t%s\n", (n[k] > 1 ? k " (" n[k] ")" : k), $1 - last, w; last = $1 }
    NR == 1 { printf "load\t%.1f\t\n", $1 - t0; last = $1 }
    { end = $1 }
    $2 == "question" { k = $3; sub(/:$/, "", k); w = $0; sub(/^[^:]*: /, "", w); put((lib ? "lib q" : "q") k, w); next }
    $2 == "module" && $0 ~ /: closed; / { put(lib ? "lib file" : "file", ""); next }
    $0 ~ /-- the library.s check --$/ { if (lib) put("check", ""); else { put("file+", "") } lib = 1; next }
    $0 ~ /-- the link --$/ { put("check", ""); link = 1; next }
    END { $1 = end; put(link ? "link" : "rest", ""); printf "exit\t%.1f\t\n", t1 - end }' "$1" | awk -F'\t' '$1 != "file+" || $2 + 0 >= 0.05'
}
for spec in "${progs[@]}"; do
  what=${spec%%:*}
  case $spec in
    *:*) views=$(echo "${spec#*:}" | tr ',' ' ');;
    own) views="v3/os/world";;
    *) views="v3/os/world v3/compile/plat/io";;
  esac
  prog=${what%%@*}; n=${prog##*/}; d=${prog%/*}
  case $what in *@*) c=${what#*@};; *) c=$n;; esac
  BUILD="$E/$d/${n}_build.shard"; CLAIM="$E/$d/${c}_claim.shard"
  # a module behind a view: its build program is run on its directory, with the views named and no other
  if [ ! -f "$CLAIM" ] && [ -f "$E/$d/$n/mod.req.shard" ]; then
    CLAIM="$E/$d/$n"
    case $spec in *:*) ;; *) views=;; esac
  fi
  p=$(echo "$what" | tr '/@' '__')
  [ -f "$BUILD" ] && [ -e "$CLAIM" ] || { echo "== $what: no $BUILD with $CLAIM"; failed=$((failed+1)); continue; }
  PROG="$TMP/cost_${p}_prog"; made+=("cost_${p}_prog")
  s=$(date +%s)
  v3/build.sh "$BUILD" "$PROG" --native --root v3 > "$TMP/$p.build" 2>&1 || { echo "== $what: its build program did not build"; tail -3 "$TMP/$p.build" | cut -c1-300; failed=$((failed+1)); continue; }
  b=$(( $(date +%s) - s ))
  t0=$EPOCHREALTIME
  SHARD_STATS=1 "$PROG" v3 "$EXPORT" "$INDEX" "$CLAIM" $views --find 2> "$OUTD/$p.err" \
    | while IFS= read -r l; do printf '%s %s\n' "$EPOCHREALTIME" "$l"; done > "$OUTD/$p.times"
  rc=${PIPESTATUS[0]}
  t1=$EPOCHREALTIME
  echo "$t0 $t1" > "$OUTD/$p.t0"
  cut -d' ' -f2- "$OUTD/$p.times" > "$OUTD/$p.out"
  calls=$(stat calls_total "$OUTD/$p.err"); rss=$(stat maxrss_kb "$OUTD/$p.err")
  q=$(grep -c '^question ' "$OUTD/$p.out"); f=$(grep -c '^question .*: filled by the walk$' "$OUTD/$p.out")
  sum=$(sha256sum < "$OUTD/$p.out" | cut -c1-12)
  printf '== %s: exit %s; %s questions, %s filled; %.1f s (its program built in %s s); function entries %s; resident %s MB; lines %s, digest %s\n' \
    "$p" "$rc" "$q" "$f" "$(echo "$t1 - $t0" | bc -l)" "$b" "${calls:-?}" "$(( ${rss:-0} / 1024 ))" "$(grep -c '' "$OUTD/$p.out")" "$sum"
  [ -n "$calls" ] || { echo "   the run did not reach its end: no figures (its last lines:)"; tail -2 "$OUTD/$p.out" | cut -c1-200; failed=$((failed+1)); }
  parts "$OUTD/$p.times" "$t0" "$t1" > "$TMP/$p.parts"
  if [ -n "$AG" ] && [ -f "$AG/$p.times" ]; then
    read -r a0 a1 < "$AG/$p.t0"
    parts "$AG/$p.times" "$a0" "$a1" > "$TMP/$p.parts0"
    awk -F'\t' 'NR == FNR { then[$1] = $2; next } { printf "   %-12s %8.1f s   (then %8s s)  %s\n", $1, $2, ($1 in then ? then[$1] : "-"), $3 }' "$TMP/$p.parts0" "$TMP/$p.parts"
    c0=$(stat calls_total "$AG/$p.err")
    [ -n "$c0" ] && [ -n "$calls" ] && printf '   function entries then %s, now %s: %+.2f %%\n' "$c0" "$calls" "$(echo "($calls - $c0) * 100 / $c0" | bc -l)"
    if cmp -s "$AG/$p.out" "$OUTD/$p.out"; then echo "   the two runs printed the same lines"
    else echo "   THE TWO RUNS PRINTED DIFFERENT LINES ($(diff "$AG/$p.out" "$OUTD/$p.out" | grep -c '^[<>]') differ):"; diff "$AG/$p.out" "$OUTD/$p.out" | head -6 | cut -c1-200; fi
  else
    awk -F'\t' '{ printf "   %-12s %8.1f s   %s\n", $1, $2, $3 }' "$TMP/$p.parts"
  fi
done
exit $failed
