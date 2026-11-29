#!/usr/bin/env bash
# v3/kernel/test/handle_cost_test.sh — the prepared handle's two standing checks beside
# handle_test.shard:
#   1. no hidden preparation: linking happens in `prepare` alone —
#      ev.shard calls `link` in one place — and the linked representation stays ev.shard's:
#      no other toolchain source names Linked, IVal, the linker's results or the handle's
#      own fields, and none makes or restates a handle (the record's constructor MkHandle and
#      its updaters Handle.with_FIELD are ordinary declarations any file could call: this
#      check is what holds the convention: ev.shard's directory is one module, so no view
#      keeps these names from the files beside it). The one reader, by design, is the search's
#      narrowing machine — v3/meta/narrow.shard, task.shard, drive.shard, finder.shard
#      (ev.shard's header) — and those four files are the ones not looked at.
#   2. the link-once ratio, printed: N invocations of one entry through `ev` — N links of a
#      program of D functions — against one `prepare` and N `invoke`s; the two sums of the
#      answers must agree and be the sum the entry's definition gives.
# The times are printed, never judged. Exit code = the checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
fail=0; checks=0
bad() { echo "handle_cost_test: $*"; fail=$((fail+1)); }
ms() { echo $(( $(date +%s%N) / 1000000 )); }

n=$(grep -c '(link p)' v3/meta/ev.shard)
checks=$((checks+1)); [ "$n" = 1 ] || bad "ev.shard links in $n places (prepare alone links)"
leak=$(grep -lE '\b(Linked|IVal|LinkRes|LkOk|LkErr|MkHandle|Handle\.(lk|id|token|inds)|Handle\.with_[a-z]+)\b' \
         v3/kernel/*.shard v3/ast/*.shard v3/meta/*.shard v3/meta/prog/*.shard v3/kernel/k/*.shard v3/kernel/test/*.shard v3/ast/test/*.shard v3/meta/test/*.shard v3/kernel/k/test/*.shard v3/std/*.shard 2>/dev/null \
       | grep -vE '^v3/meta/(ev|narrow|task|drive|finder)\.shard$' | tr '\n' ' ')
checks=$((checks+1)); [ -z "$leak" ] || bad "the linked representation or the handle's making is named outside ev.shard and the search's machine: $leak"

N=${HANDLE_COST_N:-100}; D=${HANDLE_COST_D:-1000}
want=$(( N * (N + 1) / 2 + 6 * N ))   # total n [1 2 3] = n + 6, for n = 1..N
s=$(ms); each=$("$EVAL" direct v3/meta/test/handle_test.shard each "$N" "$D" 2>&1 | tail -1); t_each=$(( $(ms) - s ))
s=$(ms); once=$("$EVAL" direct v3/meta/test/handle_test.shard once "$N" "$D" 2>&1 | tail -1); t_once=$(( $(ms) - s ))
s=$(ms); "$EVAL" direct v3/meta/test/handle_test.shard once 0 "$D" > /dev/null 2>&1; t_zero=$(( $(ms) - s ))
checks=$((checks+1)); [ "$each" = "each $want" ] || bad "through ev the answers sum to '$each', not $want"
checks=$((checks+1)); [ "$once" = "once $want" ] || bad "on one handle the answers sum to '$once', not $want"
echo "handle_cost_test: $N invocations of one entry, a program of $D functions: $t_each ms through ev (a link each), $t_once ms on one handle; the process with one preparation and no invocation $t_zero ms"
echo "handle_cost_test: $checks checks, $fail failed"
exit $fail
