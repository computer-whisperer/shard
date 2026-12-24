#!/usr/bin/env bash
# K's tests through the V3 loader: every other entrypoint runs on the Rust
# bootstrap, which reads and refuses nothing — no seal — so a test that reached around K's
# view would still pass there. Here each K-facing test is loaded by the V3 loader and run
# under `ev` (`load.shard --run`), the clients outside the directory with `v3/kernel/k` as
# a second root (the directory's own check links the implementation), the tests inside
# with the implementation in their closure — so the sealed-directory rule, the view and
# the E-side visibility are load-bearing at test time. The loads are --unchecked: what is
# tested here is the run and what a file may name; the check of these sources is
# toolchain_check.sh. Exit = the number of tests that did not load or did not pass.
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "k_clients_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"   # the toolchain's sources stand on Init's types
failed=0; n=0; s=$(date +%s)
for t in v3/kernel/test/hostile_test.shard v3/kernel/test/k_client_test.shard v3/kernel/k/test/*_test.shard; do
  n=$((n+1)); name=$(basename "$t" .shard)
  case "$t" in v3/kernel/k/*) main="kernel.k.test.$name.main"; extra="v3/std/text";; *) main="kernel.test.$name.main"; extra="v3/std/text v3/kernel/k";; esac
  out=$("$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked --run "$main" "$t" $extra 2>&1); rc=$?
  if [ "$rc" -ne 0 ] || ! echo "$out" | grep -q "^$name: failures = 0$"; then
    failed=$((failed+1)); echo "k_clients_test: $t: exit $rc"; echo "$out" | grep -vE '^(PASS|RUNNABLE|ACCEPT|MODULE|INIT|PARAM|DISCHARGE|IMPL)' | tail -8
  fi
done
# What K can be written over: a file of the trust core — every file of v3/kernel and v3/kernel/k
# that is no test — imports files of v3/kernel and of the library (v3/std) and no other. The
# public data (v3/ast) and the facilities (v3/meta) are above it; so the symbol of bytes a
# printer built (ast/sexpr.shard `sym_of_chars`), which refuses nothing, is no function K's
# sources can call: a name K reads is made by the one that refuses (kernel/sym.shard).
up=$(grep -HnE '^\(import "' v3/kernel/*.shard v3/kernel/k/*.shard | grep -vE '\(import "(\.\./)*((std|k)/)?[A-Za-z0-9_.]+"\)')
if [ -n "$up" ]; then failed=$((failed+1)); echo "k_clients_test: a file of the trust core imports outside v3/kernel and v3/std:"; echo "$up"
else echo "k_clients_test: the trust core's files import v3/kernel and v3/std alone"; fi
e=$(date +%s)
echo "k_clients_test: $n tests through the V3 loader, $failed failed, in $((e-s)) s"
exit $failed
