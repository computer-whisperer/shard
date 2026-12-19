#!/usr/bin/env bash
# v3/kernel/test/std_test.sh — the library's gate: every file under v3/std loaded in ONE
# process, Init on demand shared across the files.
# The theorems are held by name, each under no axiom but Lean's own (propext, Quot.sound,
# Classical.choice — what the cited Init theorems carry): std/facts.shard's division, shift
# and bitwise facts, std/migration.shard's one per spelling rule and its small arithmetic
# lemmas, std/bits.shard's, std/list.shard's realizations' equations, its list lemmas and
# the sorted list, std/string.shard's realizations and the theorems that tie them to Init; and
# the text example run (v3/examples/text). Exit code = the number of checks that failed.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "std_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"   # Init on demand from the pinned export and its index
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "std_test: $*"; fail=$((fail+1)); }
held() {   # NAME: accepted, and its axioms Lean's own and no other
  local line ax a
  line=$(grep "^ACCEPT $1 " "$OUT/load.txt") || return 1
  ax=$(echo "$line" | sed -E 's/.* axioms=([^ ]*).*/\1/')
  for a in ${ax//,/ }; do case $a in propext|Quot.sound|Classical.choice) ;; *) return 1;; esac; done
  return 0
}
FILES=(v3/std/*.shard)
n=${#FILES[@]}
s=$(date +%s)
"$EVAL" direct v3/tools/load.shard --root v3 $INIT "${FILES[@]}" > "$OUT/load.txt" 2>&1; rc=$?
e=$(date +%s)
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the std root did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|ERROR|POLICY|PENDING' "$OUT/load.txt" | head -5 | cut -c1-300; }
checks=$((checks+1)); grep -q "^LOAD: modules $n .* refused 0  pending 0 .* errors 0$" "$OUT/load.txt" || { bad "not every one of the $n files loaded clean"; grep '^LOAD:' "$OUT/load.txt"; }
# std/facts.shard: division and multiplication at Int, shifts, the bitwise low bits and recurrences
for t in mod_lo mod_hi ediv_mod_id div_unique mod_unique mul_comm mul_assoc mul_dist bshl_z bshl_s bshr_z bshr_s land_low lor_low lxor_low band_rec bor_rec bxor_rec; do
  checks=$((checks+1)); held std.facts.$t || bad "std/facts.shard: $t not accepted under Lean's axioms alone"
done
# std/migration.shard: the spelling rules, one theorem each
for t in int_ops tdiv_zero tmod_zero ediv_zero emod_zero le_decides beq_decides and_bridge bool_literals ctor_names list_names land_nat nat_sub_saturates refine_subtype size_nat word_wraps bytes_view str_buffer record_projections char_of_nat; do
  checks=$((checks+1)); held std.migration.$t || bad "std/migration.shard: $t not accepted under Lean's axioms alone"
done
# its small lemmas: 21 on Int's order, 4 on the cast from Nat, 7 on division, 7 index identities
for t in order_le_refl order_lt_irrefl order_eq_refl order_lt_succ_from_lt order_le_implies_not_lt order_not_le_implies_lt order_le_trans order_lt_implies_ne order_lt_trans_to_ne order_lt_pred_from_lt order_lt_implies_ne_flip order_lt_trans_to_ne_flip order_le_succ_from_lt order_le_pred_from_lt order_lt_self_succ order_le0_succ order_le_succ_r order_le_succ_l order_lt_from_le_succ order_le_succ_shift order_le_succ_shift_r \
         nat_int_of_nat_nonneg nat_int_of_nat_succ nat_int_of_nat_zero nat_half_bound \
         div_ediv_mod_10_id div_mod_10_lo div_mod_10_hi div_div_lt div_div_nonneg div_ediv_nonneg div_mod_small \
         arith_idx_inner_simp arith_sub_zero arith_sub_sub_one arith_reassoc_succ arith_idx_cancel arith_cap_idx arith_idx_pred; do
  checks=$((checks+1)); held std.migration.$t || bad "std/migration.shard: the lemma $t not accepted under Lean's axioms alone"
done
# std/bits.shard: powers of two, masks, shifts and bounds at Nat
for t in pow2_z pow2_s pow2_pos pow2_8 pow2_32 pow2_64 band_zero_l bor_zero_l bxor_zero_l bxor_self bxor_cancel_right band_zero_r band_lo bor_lo bxor_lo shl_nonneg shr_nonneg band_le_l band_le_r bor_le_pow2 bxor_le_pow2 bor_le32 bxor_le32 bxor_lt32 bxor_lt64 shl1_mul shl_pow2 shl5_mul shl8_mul shl13_mul shr1_div shr_pow2 shr8_div shr17_div mask_pow2 mask_byte mask_word32 mask_word64; do
  checks=$((checks+1)); held std.bits.$t || bad "std/bits.shard: $t not accepted under Lean's axioms alone"
done
# std/list.shard: the realizations' equations, the list lemmas, sum_append, the sorted list
for t in List.length.realize_1 List.length.realize_2 List.append.realize_1 List.append.realize_2 List.reverseAux.realize_1 List.reverseAux.realize_2 List.reverse.realize_1 List.take.realize_1 List.take.realize_2 List.drop.realize_1 List.drop.realize_2 List.get?Internal.realize_1 List.get?Internal.realize_2 Option.getD.realize_1 Option.getD.realize_2 List.getD.realize_1 List.get.realize_1 List.get.realize_2 \
         take_nil_eq take_cons_eq drop_nil_eq drop_cons_eq get_opt_nil get_opt_cons get_bound get_nil_eq get_cons_eq list_append_nil_left list_append_cons list_rev_nil list_rev_cons list_len_nil list_len_cons list_take_nil list_drop_nil list_take_zero list_take_succ_cons list_drop_zero list_drop_succ_cons list_len_nonneg list_append_nil_right list_append_assoc list_len_append list_len_rev list_rev_append list_rev_rev list_drop_len list_drop_le list_drop_shortens list_take_le list_take_len sum_append insert mem_insert insert_sorted Sorted sorted_insert sorted_insert_val sorted_nil; do
  checks=$((checks+1)); held std.list.$t || bad "std/list.shard: $t not accepted under Lean's axioms alone"
done
# std/list.shard: Init's six higher-order list functions as templates:
# TEMPLATE records — no program of their own — and their equations proven once over the arbitrary function
for t in List.map List.filter List.foldl List.foldr List.any List.all; do
  checks=$((checks+1)); grep -q "^TEMPLATE $t static=" "$OUT/load.txt" || bad "std/list.shard: $t is not a template (no TEMPLATE record)"
done
for t in List.map.realize_1 List.map.realize_2 List.filter.realize_1 List.filter.realize_2 List.foldl.realize_1 List.foldl.realize_2 \
         List.foldr.realize_1 List.foldr.realize_2 List.any.realize_1 List.any.realize_2 List.all.realize_1 List.all.realize_2 filter_nil_eq filter_cons_eq; do
  checks=$((checks+1)); held std.list.$t || bad "std/list.shard: $t not accepted under Lean's axioms alone"
done
# Init's Option.getD, a match there, and the two row projections of std/bytes.shard run by
# bodies the library writes, each with its equations
for t in Option.getD BitVec.toNat UInt8.toNat; do
  checks=$((checks+1)); grep -q "^REALIZE $t supplied equations=" "$OUT/load.txt" || bad "$t is not realized by a body the library writes"
done
for t in BitVec.toNat.realize_1 UInt8.toNat.realize_1; do
  checks=$((checks+1)); held std.bytes.$t || bad "std/bytes.shard: $t not accepted under Lean's axioms alone"
done
# std/string.shard: Init's text. Each function a body the library writes, with its equations;
# the theorems that tie a body to Init's value where the two are not one by computation; and
# the one function by a measure, its descent proven
for t in ByteArray.append Array.size ByteArray.size ByteArray.emptyWithCapacity ByteArray.empty List.toByteArray \
         UInt32.toNat Char.toNat Char.ofNat UInt8.ofNat String.utf8EncodeChar List.utf8Encode String.ofList \
         String.append String.utf8ByteSize Nat.digitChar Nat.toDigitsCore Nat.toDigits Nat.repr Int.repr String.decEq; do
  checks=$((checks+1)); grep -q "^REALIZE $t supplied equations=" "$OUT/load.txt" || bad "std/string.shard: $t is not realized by a body the library writes"
done
for t in toByteArray_eq char_zero_valid char_ofNat_eq byte_ofNat_eq utf8Encode_nil_eq utf8Encode_cons_eq \
         toDigitsCore_all toDigitsCore_eq int_repr_eq bytesEq_refl bytesEq_sound text_eq_of text_ne_of string_decEq_eq \
         List.utf8Encode.realize_1 List.utf8Encode.realize_2 String.ofList.realize_1 String.append.realize_1 \
         Char.ofNat.realize_1 Nat.repr.realize_1 Int.repr.realize_1 String.decEq.realize_1; do
  checks=$((checks+1)); held std.string.$t || bad "std/string.shard: $t not accepted under Lean's axioms alone"
done
checks=$((checks+1)); grep -q "^DISCHARGE std.string.Text.digitsCore.dec_1 proved" "$OUT/load.txt" || bad "std/string.shard: the descent of Text.digitsCore is not proved"
# and run (v3/examples/text): a number's text, texts appended and compared, characters of one,
# two and four bytes — what is written, byte for byte
TEXT=v3/examples/text/text_main.shard
printf 'n = 1234567, bytes 7\nn = -42, bytes 3\nsame\ndiffer\n\xce\xbbx\xf0\x9f\x98\x80\n7\n0\n' > "$OUT/text.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.text.text_main.main "$TEXT" > "$OUT/text.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/text.want" "$OUT/text.got" || { bad "the text example does not write what it should (exit $rc)"; head -8 "$OUT/text.got" | cut -c1-200; }
decls=$(grep -c '^ACCEPT ' "$OUT/load.txt")
echo "std_test: the std root — $n files, $decls declarations accepted — loaded in one process in $((e-s)) s"
echo "std_test: $checks checks, $fail failed"
exit $fail
