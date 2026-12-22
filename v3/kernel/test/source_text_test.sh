#!/usr/bin/env bash
# v3/kernel/test/source_text_test.sh — the gate of the writer back (ast/sexpr.shard
# `source_text`; docs/META.md §4.7): every form of every tracked .shard file under v3/ is
# written as a line, and the line reads back as the form. The files are handed to the
# reader's test (ast/test/sexpr_test.shard, which walks files when it is given any) on the
# engine under test. The proofs a claim's build keeps (`*.kept.auto.shard`;
# v3/compile/README.md, "The proofs a build keeps") are left out: that text is this writer's
# own output, megabytes a file, each line read back when it was written and read again by
# every replay on the native engine, and nothing reads it on the bootstrap.
#
#   (1) the run ends 0: no file has a form without a line, none is missing
#   (2) its counts are of every file handed to it, and of at least one form a file
#   (3) the files that do not read are the two pins broken on purpose and nothing else
#   (4) a whole file is read with no frame for each of its bytes: half a megabyte of forms,
#       a file this script writes, is read back on the Rust evaluator under a stack of 64 MiB,
#       where a count of the file's bytes before the read overflowed twice that. A binary's
#       stack is its own, and the check is there of the run and its counts alone
#
# The trees no text reads back to — a symbol holding a space, one made of digits — are the
# test's own cases, run without arguments as an entrypoint of v3/test.sh.
# Exit code = the number of failed checks.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "source_text_test: $*"; fail=$((fail+1)); }

mapfile -t files < <(git ls-files 'v3/*.shard' | grep -v '\.kept\.auto\.shard$' | LC_ALL=C sort)
"$EVAL" direct v3/ast/test/sexpr_test.shard "${files[@]}" > "$OUT/out" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the run ended $rc"; grep -v '^UNREAD ' "$OUT/out" | head -5 | cut -c1-300; }
read -r n_files n_forms n_unread < <(sed -nE 's/^sexpr_test: ([0-9]+) files, ([0-9]+) forms written and read back, ([0-9]+) files that do not read$/\1 \2 \3/p' "$OUT/out")
checks=$((checks+1)); [ "${n_files:-0}" = "${#files[@]}" ] && [ "${n_forms:-0}" -ge "${#files[@]}" ] || bad "the counts are not of the ${#files[@]} files handed over (files ${n_files:-none}, forms ${n_forms:-none})"
want_unread="UNREAD v3/pins/loader/read_error/main.shard UNREAD v3/pins/reader/refuse_unterminated.shard "
checks=$((checks+1)); [ "$(grep '^UNREAD ' "$OUT/out" | tr '\n' ' ')" = "$want_unread" ] && [ "${n_unread:-0}" = 2 ] || { bad "the sources that do not read are not the two pins broken on purpose"; grep '^UNREAD ' "$OUT/out" | head -5; }
yes '(a whole file is read with no frame for each byte "of it" 12)' | head -n 8000 > "$OUT/long.shard"
SHARD_STACK_MIB=64 "$EVAL" direct v3/ast/test/sexpr_test.shard "$OUT/long.shard" > "$OUT/long" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -qx 'sexpr_test: 1 files, 8000 forms written and read back, 0 files that do not read' "$OUT/long" || { bad "a file of 8000 forms was not read on a stack of 64 MiB (the run ended $rc)"; tail -n 2 "$OUT/long" | cut -c1-300; }
echo "source_text_test: ${n_files:-0} files, ${n_forms:-0} forms written and read back, ${n_unread:-0} that do not read (the pins broken on purpose)"
echo "source_text_test: $checks checks, $fail failed"
exit $fail
