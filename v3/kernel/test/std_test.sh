#!/usr/bin/env bash
# v3/kernel/test/std_test.sh — the library's gate: every file under v3/std, its modules'
# directories (v3/std/string, v3/std/uint, v3/std/bytearray, v3/std/list, each checked against
# its view),
# the modules' examples and the files that tie them to Lean's (v3/std/tie/string.shard, with the
# two files beside it that run Lean's text functions, tie/char.shard and tie/bytes.shard) loaded
# in ONE process, Init on demand shared across them, and linked.
# The theorems are held by name, each under no axiom but Lean's own (propext, Quot.sound,
# Classical.choice — what the cited Init theorems carry): std/facts.shard's division, shift
# and bitwise facts, std/migration.shard's one per spelling rule and its small arithmetic
# lemmas, std/bits.shard's, std/init_list.shard's realizations' equations, its list lemmas and
# the sorted list, std/tie/init_bytes.shard's two realizations, std/tie/init_string.shard's and
# std/tie/init_utf8.shard's realizations and the theorems
# that tie them to Init; of the text module, each function of its view defined by the implementation
# and each requirement proved, and a consumer's theorems linked on no parameter of the view; that
# the module is Lean's text — its definition of UTF-8 Lean's, its type Lean's `String`, each
# function Lean's —, each theorem linked on no parameter; that the module's own files cite
# nothing of Lean's text; and the text examples run (v3/examples/string); of the byte's module
# and the byte array's, the same — each function a definition of its implementation, each
# requirement proved, a consumer's theorems linked on no parameter, the two types Lean's `UInt8`
# and `ByteArray` and their functions Lean's (tie/bytes.shard), the modules' own files citing
# nothing of Lean's bytes, and their example run (v3/examples/bytes); of the list's module
# (v3/std/list), the same — each signature a definition of its implementation, each law
# proved, a consumer's theorems linked on no parameter, the type Lean's `List` and each
# function Lean's (tie/list.shard), the module's own files citing nothing of Lean's lists, and
# its example run (v3/examples/list). Exit code = the number of
# checks that failed. The load checks Init's UTF-8 theory, which tie/init_utf8.shard's proofs name: on
# the bootstrap it is five minutes.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "std_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"   # Init on demand from the pinned export and its index
OUT=$(mktemp -d); MANY=$(mktemp -d -p v3 std_many_XXXXXX)   # a scratch root inside the tree: the loader takes a root relative to it
trap 'rm -rf "$OUT" "$MANY"' EXIT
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
MOD=v3/examples/string/module_main.shard   # the text module's consumer, before the module's directory
TIE=v3/std/tie/string.shard                # the module tied to Lean's text: a consumer of the module too; it imports tie/init_string.shard, tie/init_utf8.shard and tie/init_bytes.shard
TIEC=v3/std/tie/char.shard                 # the character tied to Lean's: on the text's tie, a consumer of the module too
BYTES=v3/examples/bytes/bytes_main.shard   # the consumer of the byte's module and the byte array's
TIEB=v3/std/tie/bytes.shard                # the two modules tied to Lean's `UInt8` and `ByteArray`: a consumer of both
LISTS=v3/examples/list/list_main.shard     # the consumer of the list's module
TIEL=v3/std/tie/list.shard                 # the list's module tied to Lean's `List`: a consumer of it
linked() {   # NAME: linked on no parameter, and its axioms Lean's own and no other
  local line ax a
  line=$(grep "^LINK $1 " "$OUT/load.txt") || return 1
  case $line in *" params=") ;; *) return 1;; esac
  ax=$(echo "$line" | sed -E 's/.* axioms=([^ ]*).*/\1/')
  for a in ${ax//,/ }; do case $a in propext|Quot.sound|Classical.choice) ;; *) return 1;; esac; done
  return 0
}
s=$(date +%s)
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --link "${FILES[@]}" "$TIE" "$TIEC" "$TIEB" "$TIEL" "$MOD" "$BYTES" "$LISTS" v3/std/string v3/std/uint v3/std/bytearray v3/std/list > "$OUT/load.txt" 2>&1; rc=$?
e=$(date +%s)
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the std root did not load (exit $rc)"; grep -E 'REFUSE|READ-ERROR|ERROR|POLICY|PENDING' "$OUT/load.txt" | head -5 | cut -c1-300; }
# the files, the ties' seven, the three examples and the four modules: no implementation
# imports a file for itself (the text's and the byte array's are consumers of the list's view,
# and the list file of Init's functions is none of theirs)
checks=$((checks+1)); grep -q "^LOAD: modules $((n+14)) .* refused 0  pending 0 .* errors 0$" "$OUT/load.txt" || { bad "not every one of the $n files, the ties' seven, the three examples and the four modules loaded clean"; grep '^LOAD:' "$OUT/load.txt"; }
# std/facts.shard: division and multiplication at Int, shifts, the bitwise low bits and recurrences
for t in mod_lo mod_hi ediv_mod_id div_unique mod_unique mul_comm mul_assoc mul_dist bshl_z bshl_s bshr_z bshr_s land_low lor_low lxor_low band_rec bor_rec bxor_rec; do
  checks=$((checks+1)); held std.facts.$t || bad "std/facts.shard: $t not accepted under Lean's axioms alone"
done
# std/migration.shard: the spelling rules, one theorem each
for t in int_ops tdiv_zero tmod_zero ediv_zero emod_zero le_decides beq_decides and_bridge bool_literals ctor_names list_names land_nat nat_sub_saturates refine_subtype size_nat record_projections; do
  checks=$((checks+1)); held std.migration.$t || bad "std/migration.shard: $t not accepted under Lean's axioms alone"
done
# and the rules for a byte, a run of bytes and a text, which stand on the three modules' views:
# each linked on no parameter of them
for t in word_wraps bytes_view text_bytes; do
  checks=$((checks+1)); linked std.migration.$t || bad "std/migration.shard: $t is not linked on no parameter under Lean's axioms alone"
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
# std/init_list.shard: the realizations' equations, the list lemmas, sum_append, the sorted list
for t in List.length.realize_1 List.length.realize_2 List.append.realize_1 List.append.realize_2 List.reverseAux.realize_1 List.reverseAux.realize_2 List.reverse.realize_1 List.take.realize_1 List.take.realize_2 List.drop.realize_1 List.drop.realize_2 List.get?Internal.realize_1 List.get?Internal.realize_2 Option.getD.realize_1 Option.getD.realize_2 List.getD.realize_1 List.get.realize_1 List.get.realize_2 \
         take_nil_eq take_cons_eq drop_nil_eq drop_cons_eq get_opt_nil get_opt_cons get_bound get_nil_eq get_cons_eq list_append_nil_left list_append_cons list_rev_nil list_rev_cons list_len_nil list_len_cons list_take_nil list_drop_nil list_take_zero list_take_succ_cons list_drop_zero list_drop_succ_cons list_len_nonneg list_append_nil_right list_append_assoc list_len_append list_len_rev list_rev_append list_rev_rev list_drop_len list_drop_le list_drop_shortens list_take_le list_take_len sum_append insert mem_insert insert_sorted Sorted sorted_insert sorted_insert_val sorted_nil; do
  checks=$((checks+1)); held std.init_list.$t || bad "std/init_list.shard: $t not accepted under Lean's axioms alone"
done
# std/init_list.shard: Init's six higher-order list functions as templates:
# TEMPLATE records — no program of their own — and their equations proven once over the arbitrary function
for t in List.map List.filter List.foldl List.foldr List.any List.all; do
  checks=$((checks+1)); grep -q "^TEMPLATE $t static=" "$OUT/load.txt" || bad "std/init_list.shard: $t is not a template (no TEMPLATE record)"
done
for t in List.map.realize_1 List.map.realize_2 List.filter.realize_1 List.filter.realize_2 List.foldl.realize_1 List.foldl.realize_2 \
         List.foldr.realize_1 List.foldr.realize_2 List.any.realize_1 List.any.realize_2 List.all.realize_1 List.all.realize_2 filter_nil_eq filter_cons_eq; do
  checks=$((checks+1)); held std.init_list.$t || bad "std/init_list.shard: $t not accepted under Lean's axioms alone"
done
# Init's Option.getD, a match there, and the two row projections of std/tie/init_bytes.shard
# run by bodies the library writes, each with its equations
for t in Option.getD BitVec.toNat UInt8.toNat; do
  checks=$((checks+1)); grep -q "^REALIZE $t supplied equations=" "$OUT/load.txt" || bad "$t is not realized by a body the library writes"
done
for t in BitVec.toNat.realize_1 UInt8.toNat.realize_1; do
  checks=$((checks+1)); held std.tie.init_bytes.$t || bad "std/tie/init_bytes.shard: $t not accepted under Lean's axioms alone"
done
# std/tie/init_string.shard: Init's text. Each function a body the library writes, with its equations;
# the theorems that tie a body to Init's value where the two are not one by computation; and
# the one function by a measure, its descent proven
for t in ByteArray.append Array.size ByteArray.size ByteArray.emptyWithCapacity ByteArray.empty List.toByteArray \
         ByteArray.get Array.push UInt32.toNat Char.toNat Char.ofNat Char.utf8Size UInt8.land UInt8.toUInt32 \
         UInt32.ofNat UInt32.lor UInt32.shiftLeft UInt8.ofNat String.utf8EncodeChar List.utf8Encode String.ofList \
         String.append String.utf8ByteSize Nat.digitChar Nat.toDigitsCore Nat.toDigits Nat.repr Int.repr String.decEq; do
  checks=$((checks+1)); grep -q "^REALIZE $t supplied equations=" "$OUT/load.txt" || bad "std/tie/init_string.shard: $t is not realized by a body the library writes"
done
for t in toByteArray_eq bytes_get_eq push_eq char_zero_valid char_ofNat_eq byte_ofNat_eq utf8Encode_nil_eq utf8Encode_cons_eq \
         ByteArray.get.realize_1 Array.push.realize_1 UInt8.land.realize_1 UInt32.shiftLeft.realize_1 Char.utf8Size.realize_1 \
         toDigitsCore_all toDigitsCore_eq int_repr_eq bytesEq_refl bytesEq_sound text_eq_of text_ne_of string_decEq_eq \
         List.utf8Encode.realize_1 List.utf8Encode.realize_2 String.ofList.realize_1 String.append.realize_1 \
         Char.ofNat.realize_1 Nat.repr.realize_1 Int.repr.realize_1 String.decEq.realize_1; do
  checks=$((checks+1)); held std.tie.init_string.$t || bad "std/tie/init_string.shard: $t not accepted under Lean's axioms alone"
done
checks=$((checks+1)); grep -q "^DISCHARGE std.tie.init_string.Tie.digitsCore.dec_1 proved" "$OUT/load.txt" || bad "std/tie/init_string.shard: the descent of Tie.digitsCore is not proved"
# std/tie/init_utf8.shard: Init's text decoded. Each function a body the library writes, with its
# equations; the theorems that tie a body to Init's where the two are not one by computation —
# a byte's tests, the match on a first byte's class, the two loops —; and the loops' descents
D='ByteArray.utf8DecodeChar?'
for t in "$D.isInvalidContinuationByte" "$D.parseFirstByte" UInt8.utf8ByteSize \
         "$D.assemble₂Unchecked" "$D.assemble₃Unchecked" "$D.assemble₄Unchecked" \
         "$D.assemble₂" "$D.assemble₃" "$D.assemble₄" "$D.verify₂" "$D.verify₃" "$D.verify₄" \
         "$D" ByteArray.validateUTF8At ByteArray.validateUTF8.go ByteArray.validateUTF8 'String.fromUTF8?' \
         'ByteArray.utf8Decode?.go' 'ByteArray.utf8Decode?' String.Internal.toArray String.toList String.length; do
  checks=$((checks+1)); grep -qF "REALIZE $t supplied equations=std.tie.init_utf8." "$OUT/load.txt" || bad "std/tie/init_utf8.shard: $t is not realized by a body the library writes"
done
for t in byte_eq_of byte_ne_of byte_bne_eq beqIf_eq eqIf_eq icb_eq pfb_eq pfb_done pfb_oneMore pfb_twoMore pfb_threeMore pfb_invalid \
         byteSize_eq nand_l nand_r asm3_eq ver3_eq ver4_eq fb_match_invalid fb_match_done fb_match_oneMore fb_match_twoMore \
         fb_match_threeMore decodeFirst_eq decodeChar_eq validFirst_eq validAt_eq bool_match_true bool_match_false bool_split \
         validGo_step validGo_all validGo_eq fromUTF8_eq opt_match_plain opt_split decodeGo_step decodeGo_all decodeGo_eq toArray_eq \
         'ByteArray.utf8DecodeChar?.realize_1' ByteArray.validateUTF8At.realize_1 ByteArray.validateUTF8.go.realize_1 \
         'String.fromUTF8?.realize_1' 'ByteArray.utf8Decode?.go.realize_1' String.Internal.toArray.realize_1 \
         String.toList.realize_1 String.length.realize_1; do
  checks=$((checks+1)); held "std.tie.init_utf8.$t" || bad "std/tie/init_utf8.shard: $t not accepted under Lean's axioms alone"
done
for t in Tie.validGo Tie.decodeGo; do
  checks=$((checks+1)); grep -q "^DISCHARGE std.tie.init_utf8.$t.dec_1 proved" "$OUT/load.txt" || bad "std/tie/init_utf8.shard: the descent of $t is not proved"
done
# std/string: the library's own text, a module behind a view. The type its implementation's
# structure; each function of the view — of a text and of a character — a definition of the
# implementation; each requirement
# proved, and the three descents; no proof of the implementation on an axiom but Lean's; and the
# example's theorems, proven from the view's requirements, linked on no parameter
checks=$((checks+1)); grep -qxF "DISCHARGE std.string.String type" "$OUT/load.txt" || bad "std/string: the view's type is not the implementation's"
for t in fromUTF8 toUTF8 'fromUTF8?' fromUTF8Nats append join intercalate utf8ByteSize beq decEq compare ofNat ofInt 'toNat?' 'toInt?' startsWith endsWith contains 'take?' 'drop?' 'dropPrefix?' 'dropSuffix?' splitOn replace ofList toList singleton push 'front?' replicate; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.string.String.$t defined" "$OUT/load.txt" || bad "std/string: String.$t is not a definition of the implementation"
done
for t in 'ofNat?' decEq isWhitespace isUpper isLower isAlpha isDigit isAlphanum; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.string.Char.$t defined" "$OUT/load.txt" || bad "std/string: Char.$t is not a definition of the implementation"
done
for t in utf8_ok_sound utf8_append utf8_ok_complete utf8_two_range utf8_three_range utf8_four_range utf8_ascii_sound String.toUTF8_fromUTF8 String.valid String.ext 'String.fromUTF8?_some' 'String.fromUTF8?_isSome' String.toUTF8_fromUTF8Nats String.toUTF8_append String.join_nil String.join_cons String.intercalate_nil String.intercalate_one String.intercalate_cons String.utf8ByteSize_is String.eq_of_beq String.beq_self String.compare_is String.toUTF8_ofNat String.toUTF8_ofInt 'String.toNat?_is' 'String.toNat?_ofNat' 'String.toInt?_is' 'String.toInt?_ofInt' String.startsWith_is String.endsWith_is String.contains_is 'String.take?_is' 'String.drop?_is' 'String.dropPrefix?_is' 'String.dropSuffix?_is' digits_go.dec_1 String.splitOn.dec_1 String.intercalate_splitOn String.replace_is rep_go.dec_1 String.replicate_is Char.ok_sound Char.ok_complete Char.ext 'Char.ofNat?_some' 'Char.ofNat?_isSome' Char.isWhitespace_is Char.isUpper_is Char.isLower_is Char.isAlpha_is Char.isDigit_is Char.isAlphanum_is String.toUTF8_ofList String.ofList_toList String.toList_ofList String.singleton_is String.push_is 'String.front?_is'; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.string.$t proved" "$OUT/load.txt" || bad "std/string: $t is not proved"
done
checks=$((checks+1)); [ "$(grep -c '^DISCHARGE std\.string\.' "$OUT/load.txt")" = 98 ] || bad "std/string: $(grep -c '^DISCHARGE std\.string\.' "$OUT/load.txt") discharges, not the 98 held by name here: a parameter of the view is not held"
# the text's implementation is a consumer of the byte array's view (a text is a run of the
# library's bytes) and of the list's (what it states of a text's bytes is stated over the
# library's list): its proofs rest on those views' parameters too, which the link leaves
# under no theorem
other=$(grep '^IMPL ACCEPT std\.string\.' "$OUT/load.txt" | sed -E 's/.* axioms=([^ ]*).*/\1/' | tr ',' '\n' | grep -v '^$' | grep -vx -e propext -e Quot.sound -e Classical.choice | grep -v -e '^std\.bytearray\.ByteArray$' -e '^std\.bytearray\.ByteArray\.' -e '^std\.list\.List\.' | sort -u | paste -sd' ')
checks=$((checks+1)); [ -z "$other" ] && [ "$(grep -c '^IMPL ACCEPT std\.string\.' "$OUT/load.txt")" -ge 100 ] || bad "std/string: the implementation's proofs rest on more than Lean's axioms, the byte array's view and the list's ($other), or its records are not there"
for t in hello_bytes number_size read_back equal_self; do
  checks=$((checks+1)); grep -qE "^LINK examples\.string\.module_main\.$t axioms=[^ ]* params=$" "$OUT/load.txt" || bad "the text module's example: $t is not linked on no parameter"
done
left=$(grep '^LINK ' "$OUT/load.txt" | grep -vc ' params=$')
checks=$((checks+1)); [ "$left" = 0 ] && grep -q '^LINK ' "$OUT/load.txt" || bad "the link leaves a parameter under $left declarations, or linked nothing"
# std/tie/string.shard: the module is Lean's text. Lean's validator of a byte array is the
# module's decision of its bytes, so the module's definition of UTF-8 is Lean's; a list the
# definition holds goes to a byte array and back; the two types are each the other's; and each
# function is Lean's under them — every one linked on no parameter of the view, on no axiom
# but Lean's
for t in validateUTF8_eq_utf8_ok utf8_iff_isValidUTF8 toNats_ofNats_of_utf8 isValidUTF8_ofNats utf8_iff_isValidUTF8_ofNats toNats_toInit toNats_ofInit toInit_eq_ofNats isValidUTF8_toInit utf8_ofInit String.toUTF8_ofInit String.toByteArray_toInit String.toByteArray_toInit_ofNats String.toInit_fromUTF8 String.toInit_fromUTF8Nats String.ofInit_toInit String.toInit_ofInit String.toInit_inj String.utf8ByteSize_toInit String.toInit_append String.toInit_join String.toInit_intercalate String.beq_iff_toInit_eq 'String.map_toInit_fromUTF8?' String.toInit_ofNat String.toInit_ofInt; do
  checks=$((checks+1)); linked "std.tie.string.$t" || bad "std/tie/string.shard: $t is not linked on no parameter under Lean's axioms alone"
done
# and the way back from a byte array, which rests on no parameter and so has no line of the link
checks=$((checks+1)); held std.tie.string.ofNats_toNats || bad "std/tie/string.shard: ofNats_toNats not accepted under Lean's axioms alone"
# std/tie/char.shard: the character is Lean's. The definition of a scalar value is Lean's
# `Nat.isValidChar`, the two types are each the other's and keep the number — K sees through
# both, and these rest on no parameter —; the classes, a character's bytes and a text's
# characters are Lean's, each linked on no parameter of the view, on no axiom but Lean's
for t in Char.isScalar_eq Char.toNat_toInit Char.val_ofInit Char.ofInit_toInit Char.toInit_ofInit Char.utf8EncodeChar_toInit; do
  checks=$((checks+1)); held "std.tie.char.$t" || bad "std/tie/char.shard: $t not accepted under Lean's axioms alone"
done
for t in Char.isWhitespace_toInit Char.isUpper_toInit Char.isLower_toInit Char.isAlpha_toInit Char.isDigit_toInit Char.isAlphanum_toInit Char.utf8_valid Char.toNats_utf8EncodeChar_toInit String.toInit_ofList String.toList_toInit String.toInit_singleton String.toInit_push 'String.map_toInit_front?'; do
  checks=$((checks+1)); linked "std.tie.char.$t" || bad "std/tie/char.shard: $t is not linked on no parameter under Lean's axioms alone"
done
# std/uint and std/bytearray: the library's own byte and run of bytes, each a module behind a
# view (docs/LAW.md §6, 68 and 69). The byte is the view's own structure; the run's type is
# its implementation's; each function of the two views a definition of its implementation;
# each requirement proved; no proof of an implementation on an axiom but Lean's; and the
# example's theorems, proven from the views' requirements, linked on no parameter
for t in ofNat 'ofNat?' decEq compare; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.uint.UInt8.$t defined" "$OUT/load.txt" || bad "std/uint: UInt8.$t is not a definition of the implementation"
done
for t in ext toNat_ofNat 'ofNat?_some' 'ofNat?_isSome' compare_is; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.uint.UInt8.$t proved" "$OUT/load.txt" || bad "std/uint: UInt8.$t is not proved"
done
checks=$((checks+1)); [ "$(grep -c '^DISCHARGE std\.uint\.' "$OUT/load.txt")" = 9 ] || bad "std/uint: $(grep -c '^DISCHARGE std\.uint\.' "$OUT/load.txt") discharges, not the 9 held by name here: a parameter of the view is not held"
checks=$((checks+1)); grep -qxF "DISCHARGE std.bytearray.ByteArray type" "$OUT/load.txt" || bad "std/bytearray: the view's type is not the implementation's"
for t in ofList toList empty size push append 'get?' extract decEq compare ofNats toNats; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.bytearray.ByteArray.$t defined" "$OUT/load.txt" || bad "std/bytearray: ByteArray.$t is not a definition of the implementation"
done
for t in toList_ofList ofList_toList ext toList_empty size_is toList_push toList_append 'get?_is' toList_extract compare_is toList_ofNats toNats_is ofNats_toNats toNats_ofNats ext_nats length_toNats toNats_append toNats_extract; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.bytearray.ByteArray.$t proved" "$OUT/load.txt" || bad "std/bytearray: ByteArray.$t is not proved"
done
checks=$((checks+1)); [ "$(grep -c '^DISCHARGE std\.bytearray\.' "$OUT/load.txt")" = 31 ] || bad "std/bytearray: $(grep -c '^DISCHARGE std\.bytearray\.' "$OUT/load.txt") discharges, not the 31 held by name here: a parameter of the view is not held"
other=$(grep '^IMPL ACCEPT std\.uint\.' "$OUT/load.txt" | sed -E 's/.* axioms=([^ ]*).*/\1/' | tr ',' '\n' | grep -v '^$' | grep -vx -e propext -e Quot.sound -e Classical.choice | sort -u | paste -sd' ')
checks=$((checks+1)); [ -z "$other" ] && [ "$(grep -c '^IMPL ACCEPT std\.uint\.' "$OUT/load.txt")" -ge 20 ] || bad "std/uint: the implementation's proofs rest on more than Lean's axioms ($other), or its records are not there"
# the byte array's implementation is a consumer of the byte's view and of the list's (a run
# is known by the library's list of its bytes): its proofs rest on those views' parameters
# too, which the link leaves under no theorem
other=$(grep '^IMPL ACCEPT std\.bytearray\.' "$OUT/load.txt" | sed -E 's/.* axioms=([^ ]*).*/\1/' | tr ',' '\n' | grep -v '^$' | grep -vx -e propext -e Quot.sound -e Classical.choice | grep -v -e '^std\.uint\.UInt8\.' -e '^std\.list\.List\.' | sort -u | paste -sd' ')
checks=$((checks+1)); [ -z "$other" ] && [ "$(grep -c '^IMPL ACCEPT std\.bytearray\.' "$OUT/load.txt")" -ge 70 ] || bad "std/bytearray: the implementation's proofs rest on more than Lean's axioms, the byte's view and the list's ($other), or its records are not there"
for t in push_size empty_append ofNat_small size_ofNats shout_list main; do
  checks=$((checks+1)); grep -qE "^LINK examples\.bytes\.bytes_main\.$t axioms=[^ ]* params=$" "$OUT/load.txt" || bad "the bytes example: $t is not linked on no parameter"
done
# std/tie/bytes.shard: the two modules are Lean's. A byte of either type is a number with its
# bound and K sees through both constructions, so the two maps' laws rest on no parameter; a
# number's byte and the order of two bytes are Lean's `UInt8.ofNat` and `compare`; the two
# types of a run of bytes are each the other's, a run is Lean's `List.toByteArray` of its
# bytes and Lean's `ByteArray.toList` answers them; and made empty, measured, a byte put
# after, two joined, a piece cut out, the byte at an index in range and the run of numbers
# are Lean's — every one linked on no parameter of the two views, on no axiom but Lean's
for t in UInt8.toNat_toInit UInt8.toNat_ofInit UInt8.ofInit_toInit UInt8.toInit_ofInit UInt8.toInit_inj; do
  checks=$((checks+1)); held "std.tie.bytes.$t" || bad "std/tie/bytes.shard: $t not accepted under Lean's axioms alone"
done
for t in UInt8.toInit_ofNat UInt8.compare_toInit ByteArray.ofInit_toInit ByteArray.toInit_ofInit ByteArray.toInit_inj ByteArray.toInit_eq ByteArray.toInit_ofList ByteArray.data_toInit ByteArray.toList_toInit ByteArray.toInit_empty ByteArray.size_toInit ByteArray.toInit_push ByteArray.toInit_append ByteArray.toInit_extract 'ByteArray.get?_toInit' ByteArray.toInit_ofNats; do
  checks=$((checks+1)); linked "std.tie.bytes.$t" || bad "std/tie/bytes.shard: $t is not linked on no parameter under Lean's axioms alone"
done
# std/list: the library's own list, a module behind a view (docs/LAW.md §1, "The library owns
# what runs", and §6, 58 and 64). The type and the six functions that take a function are the
# view's own, stated in full; each of the eight signatures is a definition of the
# implementation; each law is proved; no proof of the implementation rests on an axiom but
# Lean's; and the example's theorems, proven from the view, are linked on no parameter
for t in length append reverse take drop 'get?' 'head?' replicate; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.list.List.$t defined" "$OUT/load.txt" || bad "std/list: List.$t is not a definition of the implementation"
done
for t in length_nil length_cons nil_append cons_append append_nil append_assoc length_append reverse_nil reverse_cons length_reverse reverse_append reverse_reverse take_zero take_nil take_succ_cons length_take drop_zero drop_nil drop_succ_cons length_drop take_append_drop take_of_length_le drop_drop map_take map_drop 'get?_nil' 'get?_cons_zero' 'get?_cons_succ' 'head?_nil' 'head?_cons' replicate_zero replicate_succ length_replicate length_map map_append; do
  checks=$((checks+1)); grep -qxF "DISCHARGE std.list.List.$t proved" "$OUT/load.txt" || bad "std/list: List.$t is not proved"
done
checks=$((checks+1)); [ "$(grep -c '^DISCHARGE std\.list\.List\.' "$OUT/load.txt")" = 43 ] || bad "std/list: $(grep -c '^DISCHARGE std\.list\.List\.' "$OUT/load.txt") discharges, not the 43 held by name here: a parameter of the view is not held"
for t in map filter foldl foldr any all; do
  checks=$((checks+1)); grep -q "^TEMPLATE std\.list\.List\.$t static=" "$OUT/load.txt" || bad "std/list: List.$t, stated in full in the view, is not a template"
done
other=$(grep '^IMPL ACCEPT std\.list\.' "$OUT/load.txt" | sed -E 's/.* axioms=([^ ]*).*/\1/' | tr ',' '\n' | grep -v '^$' | grep -vx -e propext -e Quot.sound -e Classical.choice | sort -u | paste -sd' ')
checks=$((checks+1)); [ -z "$other" ] && [ "$(grep -c '^IMPL ACCEPT std\.list\.' "$OUT/load.txt")" -ge 100 ] || bad "std/list: the implementation's proofs rest on more than Lean's axioms ($other), or its records are not there"
for t in length_three length_snoc reverse_two length_inc main; do
  checks=$((checks+1)); grep -qE "^LINK examples\.list\.list_main\.$t axioms=[^ ]* params=$" "$OUT/load.txt" || bad "the list example: $t is not linked on no parameter"
done
for t in map_inc sum_three sum_foldr; do
  checks=$((checks+1)); held "examples.list.list_main.$t" || bad "the list example: $t, of the functions the view states in full, is not accepted under Lean's axioms alone"
done
# std/list_init.shard: the two types of a list are each the other's — the conversions a file
# on Lean's lists crosses to the library's by, and the host file to its externs —, each a
# definition K computes, on no parameter, with a loop as its program by a `realize`
for t in List.ofInit_toInit List.toInit_ofInit List.toInit_nil List.toInit_cons List.ofInit_nil List.ofInit_cons; do
  checks=$((checks+1)); held "std.list_init.$t" || bad "std/list_init.shard: $t not accepted under Lean's axioms alone"
done
for t in List.toInit List.ofInit; do
  checks=$((checks+1)); grep -q "^REALIZE std\.list_init\.$t supplied equations=" "$OUT/load.txt" || bad "std/list_init.shard: $t does not run as its loop"
done
for t in toInit_loop ofInit_loop; do
  checks=$((checks+1)); linked "std.list_init.$t" || bad "std/list_init.shard: $t, the loop's equation, is not linked on no parameter under Lean's axioms alone"
done
# std/tie/list.shard: the module is Lean's. A function the view states in full is Lean's of
# that name by computing with it, on no parameter; a signature is Lean's by its laws, linked
# on no parameter of the view
for t in List.toInit_map List.toInit_filter List.foldl_toInit List.foldr_toInit List.any_toInit List.all_toInit; do
  checks=$((checks+1)); held "std.tie.list.$t" || bad "std/tie/list.shard: $t not accepted under Lean's axioms alone"
done
for t in List.length_toInit List.toInit_append List.toInit_reverse List.toInit_take List.toInit_drop 'List.get?_toInit' 'List.head?_toInit' List.toInit_replicate; do
  checks=$((checks+1)); linked "std.tie.list.$t" || bad "std/tie/list.shard: $t is not linked on no parameter under Lean's axioms alone"
done
# the list module's own files cite nothing of Lean's lists (docs/LAW.md §6, 58): its directory
# loaded alone, and no constant of Init its sources name is of Lean's `List` or `Array`
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --facts "$OUT/list.facts" v3/std/list > "$OUT/list_alone.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q "^LOAD: modules 1 .* refused 0  pending 0 .* errors 0$" "$OUT/list_alone.txt" && [ "$(grep -c . "$OUT/list.facts" 2>/dev/null)" -ge 5 ] || { bad "the list module's directory did not load alone (exit $rc)"; grep '^LOAD:' "$OUT/list_alone.txt"; }
lean=$(grep -E 'List|Array' "$OUT/list.facts" 2>/dev/null | head -3 | paste -sd' ')
checks=$((checks+1)); [ -z "$lean" ] || bad "the list module's own files cite Lean's lists: $lean"
# the module's own files cite nothing of Lean's text (docs/LAW.md §6, 61): its directory loaded
# alone, and no constant of Init its sources name — the rows the loader prints of them — is of
# Lean's text, bytes, words or characters, nor of Lean's lists: its lists are the library's
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --facts "$OUT/text.facts" v3/std/string > "$OUT/alone.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q "^LOAD: modules 4 .* refused 0  pending 0 .* errors 0$" "$OUT/alone.txt" && [ "$(grep -c . "$OUT/text.facts" 2>/dev/null)" -ge 60 ] || { bad "the text module's directory did not load alone (exit $rc), or the rows of what it cites of Init are not there"; grep '^LOAD:' "$OUT/alone.txt"; }
lean=$(grep -E 'String|Array|UInt8|UInt16|UInt32|UInt64|Char|BitVec|List' "$OUT/text.facts" 2>/dev/null | head -3 | paste -sd' ')
checks=$((checks+1)); [ -z "$lean" ] || bad "the text module's own files cite Lean's text or Lean's lists: $lean"
# and run (v3/examples/string):
# the library's own text: a text of bytes written out and of the last scalar value's; bytes
# that are none — a byte that goes on with none before it, a character written too long, a
# surrogate, one cut short, a value past the last, a byte that begins nothing —; a number's
# digits and a text's size; two texts compared; a prefix and a suffix tested and dropped; a
# text with a character of two bytes cut inside it, at a boundary and past its end; a split at
# a separator of one byte, of two bytes, at an empty one and of an empty text
printf 'h\xc3\xa9llo\n\xf4\x8f\xbf\xbf\nnot a text\nnot a text\nnot a text\nnot a text\nnot a text\nnot a text\nn = 1234567, bytes 7\nn = -42, bytes 3\n0\nsame\ndiffer\nequal\nunequal\nyes no\nno yes\nno no\nyes no\nyes yes\n[name] -\n- [a]\n-\n[h\xc3\xa9]\n[llo]\n-\nkernel|k|tc\n|a||b|\na||b|c\nabc\n\n' > "$OUT/module.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.string.module_main.main "$MOD" > "$OUT/module.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/module.want" "$OUT/module.got" || { bad "the text module's example does not write what it should (exit $rc)"; head -8 "$OUT/module.got" | cut -c1-200; }
# a text as its characters: the numbers of a text's characters, one byte to four; the text of
# those characters again, and of characters made of the numbers; a surrogate and a number past
# the last, which are no character, and the last; one character as a text and one put after
# it; the first character of an empty text and of another; the classes; two characters
# compared. What the example proves of them is linked on no parameter
CHARS=v3/examples/string/chars_main.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --link "$CHARS" v3/std/string v3/std/bytearray v3/std/uint v3/std/list > "$OUT/chars.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the characters' example does not load and link (exit $rc)"; grep -E 'REFUSE|ERROR|PENDING' "$OUT/chars.txt" | head -4 | cut -c1-200; }
for t in singleton_bytes front_of_list same_chars main; do
  checks=$((checks+1)); grep -qE "^LINK examples\.string\.chars_main\.$t axioms=[^ ]* params=$" "$OUT/chars.txt" || bad "the characters' example: $t is not linked on no parameter"
done
printf '104 233 8364 128512\nsame\nsame\nnone none 1114111\nhi\nnone 233\nLWUD-W\nequal differ\n' > "$OUT/chars.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.string.chars_main.main "$CHARS" > "$OUT/chars.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/chars.want" "$OUT/chars.got" || { bad "the characters' example does not write what it should (exit $rc)"; head -8 "$OUT/chars.got" | cut -c1-200; }
# the functions on a text: texts joined with and without a separator, a number and an integer
# read and what is no number, the order, a text found, a text split and its pieces put back,
# a separator replaced, a character a number of times. What the example proves of them — no
# texts joined are the empty literal, a number written is read back — is linked on no
# parameter
FUNCS=v3/examples/string/funcs_main.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --link "$FUNCS" v3/std/string v3/std/bytearray v3/std/uint v3/std/list > "$OUT/funcs.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the functions' example does not load and link (exit $rc)"; grep -E 'REFUSE|ERROR|PENDING' "$OUT/funcs.txt" | head -4 | cut -c1-200; }
for t in empty_join join_one read_back replace_split main; do
  checks=$((checks+1)); grep -qE "^LINK examples\.string\.funcs_main\.$t axioms=[^ ]* params=$" "$OUT/funcs.txt" || bad "the functions' example: $t is not linked on no parameter"
done
printf 'a, b, c\nabc\n[]\n42 none none none\n-7 0 none none\n12345 -12345\nlt eq gt lt\nyes no yes\n3 a|b|c\nx-y-z same\nééé||\n' > "$OUT/funcs.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.string.funcs_main.main "$FUNCS" > "$OUT/funcs.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/funcs.want" "$OUT/funcs.got" || { bad "the functions' example does not write what it should (exit $rc)"; head -12 "$OUT/funcs.got" | cut -c1-200; }
# a string literal is the library's text (docs/LAW.md §6, 61): a plain file that imports no
# text module is given its view, and so is an implementation behind a view that names no
# text; what the two prove of a literal is linked on no parameter; and the example writes
# what it should
LIT=v3/examples/string/literal_main.shard
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --link "$LIT" v3/examples/string/banner v3/std/string v3/std/bytearray v3/std/uint v3/std/list > "$OUT/literal.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q "^LOAD: modules 8 .* refused 0  pending 0 .* errors 0$" "$OUT/literal.txt" || { bad "the literal example does not load clean (exit $rc)"; grep -m3 -E '^(REFUSE|ERROR|READ-ERROR|LOAD-ERROR|PENDING|IMPL-ERROR|IMPL REFUSE) ' "$OUT/literal.txt" | cut -c1-300; }
checks=$((checks+1)); grep -qE '^ACCEPT examples\.string\.literal_main\.greet .* params=std\.string\.String,std\.string\.String\.append,std\.string\.String\.fromUTF8Nats,std\.string\.utf8_ascii_sound$' "$OUT/literal.txt" || bad "the literal example: a literal is not the text module's function from bytes with the evidence of its decision"
checks=$((checks+1)); grep -qE '^ACCEPT examples\.string\.literal_main\.kind .*std\.string\.utf8_ok_sound' "$OUT/literal.txt" || bad "the literal example: a literal with a character of two bytes does not rest on the decision of well-formed UTF-8"
for t in hi_bytes accent_size greet kind codes x_code main; do
  checks=$((checks+1)); grep -qE "^LINK examples\.string\.literal_main\.$t axioms=[^ ]* params=$" "$OUT/literal.txt" || bad "the literal example: $t is not linked on no parameter"
done
checks=$((checks+1)); grep -qxF "DISCHARGE examples.string.banner.banner_size_is proved" "$OUT/literal.txt" || bad "the literal example: the module beside it does not prove what its literal measures"
checks=$((checks+1)); [ "$(grep '^LINK ' "$OUT/literal.txt" | grep -vc ' params=$')" = 0 ] || bad "the literal example: a declaration is linked on a parameter still"
printf 'hello, world!\nplain\naccented\nempty\n8\n128865\n' > "$OUT/literal.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.string.literal_main.main "$LIT" > "$OUT/literal.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/literal.want" "$OUT/literal.got" || { bad "the literal example does not write what it should (exit $rc)"; head -6 "$OUT/literal.got" | cut -c1-200; }
# the library's root (`--std-root`): a root that holds no `std` reads the library there — the
# plain files its program imports and the text module it is given for a literal —, under the
# names every load gives them; the module's directory, named by its path on the host, is
# checked and linked; and without the option, or with one that names a directory holding no
# library, the load names the file it did not find, where it looked for it
FAR=v3/pins/readings/far_text
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT --std-root v3 --link $FAR/main.shard v3/std/string v3/std/bytearray v3/std/uint v3/std/list > "$OUT/far.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q "refused 0  pending 0 .* errors 0$" "$OUT/far.txt" || { bad "a root that holds no library does not load clean under the library's root (exit $rc)"; grep -m3 -E '^(REFUSE|ERROR|READ-ERROR|LOAD-ERROR|PENDING|IMPL-ERROR|IMPL REFUSE) ' "$OUT/far.txt" | cut -c1-300; }
checks=$((checks+1)); grep -q '^MODULE std\.string file=std/string/mod\.req\.shard ' "$OUT/far.txt" && grep -q '^MODULE std\.host file=std/host\.shard ' "$OUT/far.txt" || bad "under the library's root a library module does not bear the name and the path every load gives it"
for t in greet afar_size main; do
  checks=$((checks+1)); grep -qE "^LINK main\.$t axioms=[^ ]* params=$" "$OUT/far.txt" || bad "under the library's root $t is not linked on no parameter"
done
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT $FAR/main.shard > "$OUT/far_none.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" != 0 ] && grep -qxF "LOAD-ERROR std/string missing_interface: no mod.req.shard (nor mod.req/mod.req.shard) in $FAR/std/string" "$OUT/far_none.txt" || { bad "without the library's root a root that holds no library is not refused for the file it lacks, under the root (exit $rc)"; grep -m3 -E '^(LOAD-ERROR|READ-ERROR) ' "$OUT/far_none.txt" | cut -c1-200; }
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT --std-root v3/pins $FAR/main.shard > "$OUT/far_wrong.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" != 0 ] && grep -qxF "LOAD-ERROR std/string missing_interface: no mod.req.shard (nor mod.req/mod.req.shard) in v3/pins/std/string" "$OUT/far_wrong.txt" || { bad "a library's root that holds no library is not refused for the file it lacks, under that root (exit $rc)"; grep -m3 -E '^(LOAD-ERROR|READ-ERROR) ' "$OUT/far_wrong.txt" | cut -c1-200; }
# a library's root that names no directory under the working directory — an absolute path,
# one that climbs above it, an empty one — is refused before any file is read; and so is a
# flag that takes a value and is given none
for bad in "/tmp" "../x" ""; do
  "$EVAL" direct v3/tools/load.shard --root $FAR $INIT --std-root "$bad" $FAR/main.shard > "$OUT/far_bad.txt" 2>&1; rc=$?
  checks=$((checks+1)); [ "$rc" = 2 ] && grep -q '^LOAD-ERROR .*bad_std_root: ' "$OUT/far_bad.txt" && ! grep -q '^MODULE ' "$OUT/far_bad.txt" || { bad "the library's root '$bad' is not refused before a file is read (exit $rc)"; head -3 "$OUT/far_bad.txt" | cut -c1-200; }
done
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT $FAR/main.shard --std-root > "$OUT/far_lacks.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 2 ] && grep -qxF "load: a value is expected after --std-root" "$OUT/far_lacks.txt" || { bad "a flag that lacks its value is not refused (exit $rc)"; head -2 "$OUT/far_lacks.txt" | cut -c1-200; }
# an argument of the command line is a text: one whose bytes are no UTF-8 is a usage error,
# before any file is read; and a flag that takes a number refuses another word
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT "$(printf '%s/\377.shard' "$FAR")" > "$OUT/far_arg.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 2 ] && grep -qxF "load: an argument is not UTF-8" "$OUT/far_arg.txt" && ! grep -q '^MODULE \|^LOAD' "$OUT/far_arg.txt" || { bad "an argument that is no UTF-8 is not a usage error (exit $rc)"; head -2 "$OUT/far_arg.txt" | cut -c1-200; }
"$EVAL" direct v3/tools/load.shard --root $FAR $INIT --fuel 12x $FAR/main.shard > "$OUT/far_num.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 2 ] && grep -qxF "load: a number is expected after --fuel" "$OUT/far_num.txt" || { bad "a flag that takes a number does not refuse another word (exit $rc)"; head -2 "$OUT/far_num.txt" | cut -c1-200; }
# a load's exit code is its count of failures and never wraps: 256 refusals exit 255, where the
# host would keep the low eight bits of 256
{ echo "(use Init Nat)"; for i in $(seq 0 255); do echo "(axiom a$i () (= 0 1))"; done; } > "$MANY/main.shard"
"$EVAL" direct v3/tools/load.shard --root "$MANY" $INIT "$MANY/main.shard" > "$OUT/many.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 255 ] && grep -q "^LOAD: .* refused 256 " "$OUT/many.txt" || { bad "a load of 256 refusals does not exit 255 (exit $rc)"; grep '^LOAD:' "$OUT/many.txt"; }
# the two byte modules' own files cite nothing of Lean's bytes (docs/LAW.md §6, 68): their
# directories loaded alone, and no constant of Init their sources name is of Lean's bytes,
# words, arrays, text or characters
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --facts "$OUT/bytes.facts" v3/std/bytearray v3/std/uint > "$OUT/bytes_alone.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && grep -q "^LOAD: modules 3 .* refused 0  pending 0 .* errors 0$" "$OUT/bytes_alone.txt" && [ "$(grep -c . "$OUT/bytes.facts" 2>/dev/null)" -ge 30 ] || { bad "the byte modules' directories did not load alone (exit $rc), or the rows of what they cite of Init are not there"; grep '^LOAD:' "$OUT/bytes_alone.txt"; }
lean=$(grep -E 'String|Array|UInt8|UInt16|UInt32|UInt64|Char|BitVec|List' "$OUT/bytes.facts" 2>/dev/null | head -3 | paste -sd' ')
checks=$((checks+1)); [ -z "$lean" ] || bad "the byte modules' own files cite Lean's bytes or Lean's lists: $lean"
# and run (v3/examples/bytes): a run of bytes made of numbers, each modulo 256, and of a text's
# bytes; its size; a byte put after one and two joined; a piece cut out, to the end where it
# stops past it, and none where it stops before it starts; the byte at an index and past the
# end; a number's byte decided, none for 256; the order of two runs and of two bytes; the two
# registered decisions of equality; and a scan over the list of a run's bytes
printf 'hello\nsize 5\n104 105 44\nhello, world!\nell lo 0\n104 none\n255 none 0\neq lt gt lt\nsame differ equal differ\n2 HELLO\n' > "$OUT/bytes.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.bytes.bytes_main.main "$BYTES" > "$OUT/bytes.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/bytes.want" "$OUT/bytes.got" || { bad "the bytes example does not write what it should (exit $rc)"; head -10 "$OUT/bytes.got" | cut -c1-200; }
# and run (v3/examples/list): a list built by the list form, measured, joined, turned, cut and
# read by the view's signatures; mapped, filtered, folded and tested by the consumer's own
# instances of the functions the view states in full; and a tree
# that holds a list of trees
printf '1 2 3\nlength 3\n1 2 3 4 5\n3 2 1\n1 2 | 3\n2 none 1\n7 7 7\n2 3 4\n2 3\n6 6\nyes no\ntree 4\n' > "$OUT/list.want"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run examples.list.list_main.main "$LISTS" > "$OUT/list.got" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] && cmp -s "$OUT/list.want" "$OUT/list.got" || { bad "the list example does not write what it should (exit $rc)"; head -12 "$OUT/list.got" | cut -c1-200; }
decls=$(grep -c '^ACCEPT ' "$OUT/load.txt")
echo "std_test: the std root — $n files, the text module, the byte's, the byte array's and the list's, their examples and their ties to Lean's, $decls declarations accepted — loaded and linked in one process in $((e-s)) s"
echo "std_test: $checks checks, $fail failed"
exit $fail
