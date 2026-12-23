#!/usr/bin/env bash
# v3/compile/test/compile_calls_cases_test.sh — three modules run one call at a time
# (v3/compile/test/calls/calls_cases_main.shard), each function put through the compile system's pass
# and written as a file of six first instructions and the module. The first program's module:
# functions of two parameters — word arithmetic, an `if` with a call that returns each way, a
# loop as a tail call of itself, a tail call of another function. The module of functions with
# more than six locals (v3/compile/test/calls/wide_ir.shard), whose locals past the sixth live in the
# frame: set and read, one far up the frame, a comparison and calls on them, a loop and a tail
# call out of such a function. The module of the four comparisons (v3/compile/test/calls/cmp_ir.shard),
# a function for each — below, not below, the same, not the same —, each on a word below, the
# same as and above the other, and on two that agree in the low byte alone. Held here: for
# each call the word the intermediate machine's run returns, the model's run of the compiled
# file and the processor's run of it agree in the low byte. That the pass's theorem holds of
# the first module and what its code computes are compile_calls_test.sh's.
# Exit code = the number of checks that failed.
NAME=compile_calls_cases_test; . "$(dirname "$0")/../../kernel/test/x86_common.sh"
no_chip
C=v3/compile

# written MODULE CASE…: the files of the module's calls written, and added to FILES.
# held MODULE CASE…: each call's file as the model ran it and as the processor runs it.
# Between the two the model runs every file of the three modules in ONE start of its runner
# (a start of the loader costs more than the runs), a line each in the order of FILES
FILES=()
written() {
  local mod=$1; shift; local args=() n=0 c
  for c in "$@"; do args+=("$OUT/$mod$n" $c); FILES+=("$OUT/$mod$n"); n=$((n+1)); done
  "${LOAD[@]}" --run compile.test.calls.calls_cases_main.main $C/test/calls/calls_cases_main.shard v3/std/text -- "$mod" "${args[@]}" > "$OUT/${mod}run.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 0 ] || { bad "$mod: the files of the $# calls were not written (exit $rc)"; tail -3 "$OUT/${mod}run.txt" | cut -c1-200; }
}
line=0
held() {
  local mod=$1; shift; local n=0 c v want m
  for c in "$@"; do
    line=$((line+1))
    v=$(grep "^$c = " "$OUT/${mod}run.txt" | sed 's/.* = //')
    checks=$((checks+1)); [ -n "$v" ] || { bad "$mod: the intermediate machine's run of $c printed no word"; v=0; }
    want="exit $((v % 256))"
    m=$(sed -n "${line}p" "$OUT/model.txt")
    checks=$((checks+1)); [ "$m" = "$want" ] || bad "$mod, function and arguments $c: the model's run is $m, the intermediate machine's word gives $want"
    if [ $onchip = 1 ]; then
      checks=$((checks+1)); [ "$(chip "$OUT/$mod$n")" = "$want" ] || bad "$mod, function and arguments $c: the processor's run is $(chip "$OUT/$mod$n"), the model's $want"
    fi
    n=$((n+1))
  done
}
calls=("2 3 5" "2 9 5" "3 3 0" "3 10 0" "4 3 5" "3 12 7" "1 9 4" "0 7 8")
wide=("0 3 5" "0 250 9" "1 7 8" "1 200 77" "2 3 5" "2 9 5" "3 4 0" "3 10 1" "4 6 2")
cmp=("0 3 5" "0 5 5" "0 9 5" "0 261 5" "1 3 5" "1 5 5" "1 9 5" "1 261 5" \
  "2 3 5" "2 5 5" "2 9 5" "2 261 5" "3 3 5" "3 5 5" "3 9 5" "3 261 5")
written calls "${calls[@]}"
written wide "${wide[@]}"
written cmp "${cmp[@]}"
"${RUN[@]}" run 2000 "${FILES[@]}" 2>&1 | tail -${#FILES[@]} > "$OUT/model.txt"
held calls "${calls[@]}"
held wide "${wide[@]}"
held cmp "${cmp[@]}"
echo "$NAME: $checks checks, $fail failed"
exit $fail
