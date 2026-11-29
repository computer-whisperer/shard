#!/usr/bin/env bash
# v3/kernel/test/source_text_test.sh — the gate of the writer back (ast/sexpr.shard
# `source_text`; docs/META.md §4.7): every form of every tracked .shard file under v3/ is
# written as a line, and the line reads back as the form. The files are handed to the
# reader's test (ast/test/sexpr_test.shard, which walks files when it is given any) on the
# engine under test.
#
#   (1) the run ends 0: no file has a form without a line, none is missing
#   (2) its counts are of every file handed to it, and of at least one form a file
#   (3) the files that do not read are the two pins broken on purpose and nothing else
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

mapfile -t files < <(git ls-files 'v3/*.shard' | LC_ALL=C sort)
"$EVAL" direct v3/ast/test/sexpr_test.shard "${files[@]}" > "$OUT/out" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the run ended $rc"; grep -v '^UNREAD ' "$OUT/out" | head -5 | cut -c1-300; }
read -r n_files n_forms n_unread < <(sed -nE 's/^sexpr_test: ([0-9]+) files, ([0-9]+) forms written and read back, ([0-9]+) files that do not read$/\1 \2 \3/p' "$OUT/out")
checks=$((checks+1)); [ "${n_files:-0}" = "${#files[@]}" ] && [ "${n_forms:-0}" -ge "${#files[@]}" ] || bad "the counts are not of the ${#files[@]} files handed over (files ${n_files:-none}, forms ${n_forms:-none})"
want_unread="UNREAD v3/pins/loader/read_error/main.shard UNREAD v3/pins/reader/refuse_unterminated.shard "
checks=$((checks+1)); [ "$(grep '^UNREAD ' "$OUT/out" | tr '\n' ' ')" = "$want_unread" ] && [ "${n_unread:-0}" = 2 ] || { bad "the sources that do not read are not the two pins broken on purpose"; grep '^UNREAD ' "$OUT/out" | head -5; }
echo "source_text_test: ${n_files:-0} files, ${n_forms:-0} forms written and read back, ${n_unread:-0} that do not read (the pins broken on purpose)"
echo "source_text_test: $checks checks, $fail failed"
exit $fail
