#!/usr/bin/env bash
# v3/kernel/test/derive_test.sh — deriving under a declared policy, on real files:
#   1. v3/std/derive.shard loads clean and registers the library's procedures —
#      Bool's derived, a text's rendering (its equality and its ordering are its
#      own view's, std/string, as the byte's and the byte array's are theirs,
#      std/uint and std/bytearray), Nat's and Int's renderers;
#   2. v3/examples/derive/derive_main.shard runs on the host and prints its
#      values as source would write them: derived equality in an `if`, the
#      derived ordering as a sort key, the renderings, and every row of
#      Init's Bool connectives and of Bool's equality (K decides the same list);
#   3. v3/examples/derive/convention.shard loads clean — the declaration order
#      is the ordering's convention, decided by K — and the record of a type
#      over a hand-written ordering names the procedure it selected.
# Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "derive_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"   # Init on demand from the pinned export and its index
fail=0; checks=0
load() { "$EVAL" direct v3/tools/load.shard --root v3 $INIT "$@" 2>&1; }
want() {   # NAME TEXT PATTERN
  checks=$((checks+1))
  if ! echo "$2" | grep -q -- "$3"; then echo "derive_test: $1 lacks '$3'"; echo "$2" | grep -E 'REFUSE|ERROR|DERIVE' | head -6; fail=$((fail+1)); fi
}

out=$(load v3/std/derive.shard)
want library "$out" 'runnable 0  refused 0  pending 0  realized 2  defined 25  errors 0'
checks=$((checks+1))
n=$(echo "$out" | grep '^DERIVE ' | grep -vc ' cap=idx ')   # a constructor index is its own record
[ "$n" -eq 12 ] || { echo "derive_test: the library registers $n procedures, not 12"; fail=$((fail+1)); }
want library "$out" 'DERIVE std.uint.UInt8.decEq type=std.uint.UInt8 cap=eq policy=by fields='
want library "$out" 'DERIVE std.bytearray.ByteArray.compare type=std.bytearray.ByteArray cap=ord policy=by fields='
want library "$out" 'DERIVE std.string.String.decEq type=std.string.String cap=eq policy=by fields='
want library "$out" 'DERIVE std.string.String.compare type=std.string.String cap=ord policy=by fields='
want library "$out" 'DERIVE std.string.Char.decEq type=std.string.Char cap=eq policy=by fields='
want library "$out" 'DISCHARGE std.derive.Nat.renderOnto.dec_1 proved'

got=$(mktemp); exp=$(mktemp); trap 'rm -f "$got" "$exp"' EXIT
cat > "$exp" <<'LINES'
(Hand "north" (cons (Card 10 Hearts) (cons Joker (cons (Card 2 Spades) (cons (Card 10 Clubs) nil)))) (some (Card 1 Diamonds)) true -3)
(Hand "south" nil none false 7)
(cons (Card 2 Spades) (cons (Card 10 Clubs) (cons (Card 10 Hearts) (cons Joker nil))))
1
same
different
lt
"a\"b\\c"
true
(cons false (cons false (cons false (cons true (cons false (cons true (cons true (cons true (cons true (cons false (cons true (cons false (cons false (cons true nil))))))))))))))
LINES
checks=$((checks+1))
load --run examples.derive.derive_main.main v3/examples/derive/derive_main.shard > "$got"; rc=$?
if [ "$rc" -ne 0 ] || ! cmp -s "$got" "$exp"; then
  echo "derive_test: the example's output is not the expected lines (exit $rc)"; diff "$got" "$exp" | head -8; fail=$((fail+1))
fi
out=$(load v3/examples/derive/derive_main.shard)
want example "$out" 'refused 0  pending 0  realized 2 '
want example "$out" 'DERIVE examples.derive.derive_main.Hand.decEq type=examples.derive.derive_main.Hand cap=eq policy=structural fields=std.string.String.decEq,examples.derive.derive_main.List_Card.decEq,examples.derive.derive_main.Option_Card.decEq,instDecidableEqBool,Int.decEq'
want example "$out" 'ACCEPT examples.derive.derive_main.sorted '
want example "$out" 'ACCEPT examples.derive.derive_main.truth_is '

out=$(load v3/examples/derive/convention.shard)
want convention "$out" 'runnable 0  refused 0  pending 0  realized 0  defined 8  errors 0'
want convention "$out" 'DERIVE examples.derive.convention.Urgency.first type=examples.derive.convention.Urgency cap=ord policy=by fields='
want convention "$out" 'DERIVE examples.derive.convention.Job.compare type=examples.derive.convention.Job cap=ord policy=structural fields=examples.derive.convention.Urgency.first,Nat.lt'
want convention "$out" 'ACCEPT examples.derive.convention.urgent_first '

# the size of a data value: a nested type's and its list's from the
# recursor, a group measured by them; a plain type's and Init's list's, one function measured
# by a size whose program runs though the measure has none — exit 3, as K proves
R=v3/pins/loader/derive_size
out=$("$EVAL" direct v3/tools/load.shard --root $R $INIT $R/main.shard 2>&1)
want size "$out" 'DERIVE main.Tree.size type=main.Tree cap=size policy=structural fields=main.List_Tree.size'
want size "$out" '^ACCEPT main.List_Tree.size.eq_2 '
want size "$out" '^DEFINE main.weighs equations=main.weighs.eq_1,main.weighs.eq_2$'
want size "$out" 'pending 0  realized 0  defined 2  errors 0'
# types that name each other: the form names the second, each type of the block and the
# auxiliary one has its size, and the group over the three is defined with nothing pending
R=v3/pins/loader/derive_size_group
out=$("$EVAL" direct v3/tools/load.shard --root $R $INIT $R/main.shard 2>&1)
want size_group "$out" 'DERIVE main.A.size type=main.A cap=size policy=structural fields=main.T.size,main.List_A.size'
want size_group "$out" '^ACCEPT main.T.size.eq_2 '
want size_group "$out" '^ACCEPT main.List_A.size.eq_2 '
want size_group "$out" '^DEFINE main.leaves_all equations=main.leaves_all.eq_1,main.leaves_all.eq_2$'
want size_group "$out" 'pending 0  realized 0  defined 3  errors 0'
R=v3/pins/loader/derive_size_plain
out=$("$EVAL" direct v3/tools/load.shard --root $R $INIT $R/main.shard 2>&1)
want size_plain "$out" 'DERIVE main.List_Nat.size type=(List Nat) cap=size policy=structural fields='
want size_plain "$out" '^DISCHARGE main.depth.dec_1 proved'
checks=$((checks+1))
"$EVAL" direct v3/tools/load.shard --root $R --std-root v3 $INIT --run main.main $R/main.shard > /dev/null 2>&1; rc=$?
[ "$rc" -eq 3 ] || { echo "derive_test: derive_size_plain: main exits $rc, K proves 3"; fail=$((fail+1)); }

echo "derive_test: $checks checks, $fail failed"
exit $fail
