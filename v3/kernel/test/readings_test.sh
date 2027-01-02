#!/usr/bin/env bash
# v3/kernel/test/readings_test.sh — the two readings of a program (docs/LAW.md rule 24).
# A fn's program is the erasure of its elaborated body (the typed route); the classifier reads
# a program from the source and the types its binders state, with no elaborated term. Under
# EVERY load that checks reads each fn the typed route gives a program by the classifier too
# and refuses the fn where the two programs differ (`readings_differ`: the loader's pins
# `readings_*` hold each kind); `load.shard --both` prints the comparison of every fn that
# was admitted: `BOTH NAME same`, or `unread` with the classifier's refusal.
# Over v3/pins/readings/main.shard:
# (1) the fns of its first three parts, and `row_nats`, `say` and `report`, are `same`: the operators by
#     the type expected and by the operands, a comparison as a Bool, Init's operations written
#     by name; then what is written and erased — a type, a proof, a hypothesis, a value in a
#     type — a row's constructor, projection and pattern, a projection at its field's type, a
#     decision as a value, a condition and two cells, `=` at Bool and at a derived equality,
#     `@` with every binder written; then a function as an argument — a lambda closed, over
#     two locals, in a lambda, with a numeral for its body at the result it states, in
#     a call that is itself a template's; a name, a name applied, a constant of the registry
#     bare and applied, a package — each lifted lambda `same` under its own name, and each
#     of the twelve instances those calls take that a build reads `same` too: the template's source read with
#     its function binder standing for what was passed, beside the erasure of the template's
#     elaborated body (the package's instance is not compared: its source has no reading);
#     numeral rows and a let of several bindings; and a supplied realize, under its
#     constant's name;
# (2) the controls: a call that leaves a runtime argument for the elaborator to fill in is
#     `unread`, and so is a package's field read off its constant; so are the four functions
#     a build's reading of the fixture does not hold — a derived equality and a comparison by
#     it, a call that hands a proof to a function of the load, a package's constant —; no fn
#     that was admitted is `differs`, no fn has another verdict, and a load without the flag
#     has no `BOTH` record;
# (3) the part the classifier alone reads runs to ten lines: `-` at Nat stops at zero, `/`
#     and `%` at Int are the Euclidean pair, Int.natAbs is a Nat, a comparison is Init's Bool,
#     `=` at a derived equality is its decision, a lambda lifted there and a registry
#     constant passed run, a package's instance runs, numeral rows are tests in row order, a
#     row built there is its field, written by the numbers of its bytes;
# (4) v3/pins/readings/unchecked.shard: where the classifier's is the only reading a written
#     proof and a refuted row are refused — nothing checks them — and the same row without a
#     proof is a program;
# (5) the reading of a build, `load.shard --unchecked`, over v3/pins/readings/build.shard: a
#     load without the flag defines `total` and refuses `mistyped`, a list of integers where
#     one of naturals is declared, and `main` after it; under the flag each of the six fns is
#     a program (`why=unchecked route=e_first`), nothing is defined or refused, and the
#     program runs to its two lines, the text module's directory among the roots, which links
#     its literals' text — the type error is compiled, not refused. What a load without the flag
#     checks, the flag passes over, as the bootstrap's reader does (build_proof.shard): a proof
#     written inside a fn — `first`, a definition without the flag, is its program under it,
#     the same text —; the equations of a realize and the theorems its clause names —
#     `List.take` is realized without the flag and is its body's program under it —; a
#     function that takes a function, a template in either load, whose instances — one for
#     a function passed by name, by a partial application, by a lambda, by an operation of
#     Init and by a template that passes it on — are under the flag read from the
#     template's source, the same programs; and an arrow that is a proof's, an implication,
#     makes no template in either. Under `--both` the load that checks reads each instance
#     both ways and reports each the same.
#     A `theorem` and a `fulfills` likewise: build_theorem.shard's descent is proven and
#     its theorem accepted without the flag, and under it the load accepts and proves nothing.
# (6) what a call's arguments state (stated.shard): an argument that states no type — `(- 1
#     2)` — stands before the lambda, and before the named function, whose result fixes it:
#     the instance is at Int in the load that checks, under `--unchecked` and under `--both`,
#     where each reading is the same, and the programs of the two loads are one text; a
#     lambda whose body is a numeral is at the result it states; a statement writes a lambda
#     without its result; a `let`'s binding that states its type is read at it — `(d Int (- 1
#     2))` is Int's subtraction and `d` an Int where it is passed, `(b Bool (< x y))` the
#     decision's value, a type that names a type parameter of its function read in the
#     function and in an instance of it —; and a type argument that only the type expected of
#     the call fixes names the instance, at Int, where the data arguments state none and where
#     no argument is at it. stated_short.shard: a lambda passed as a function without its
#     result is refused `lambda_result` by both loads with what to write; a `dite`'s
#     branch, which binds a proof, states none and is read by both; and a `def` that recurses,
#     read by the code that reads a fn, is no program: its lambda states none; nor does a
#     lambda inside a proof that a fn's body writes — a proof is erased, and no program.
# (7) what the reading of a build takes of Init's proofs (by_statement.shard): under
#     `--unchecked` a theorem of Init enters the load's environment by its statement, as the
#     axiom of its name and type, and the record of a `def` that cites it names it among the
#     axioms; the load without the flag checks the proof, and its record of the same `def`
#     names no axiom; the `fn` beside it is one program in both. And a `def` that names a
#     function of Init's that decodes a text (by_statement_text.shard, under the flag alone:
#     the check of that theory is std_test.sh's): its record names the theorems the
#     definitions under `String.toList` cite, each taken by statement, and none of the
#     standard axioms those theorems' proofs rest on but `propext`.
# Runs on either engine (EVAL); under v3/test.sh the two runs are compared byte for byte.
# Exit code = the number of failed checks.
set -u
cd "$(dirname "$0")/../../.."
EVAL=${EVAL:-./rust_bootstrap/target/release/eval}
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "readings_test: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
INIT="--init $EXPORT --init-index $INDEX"
OUT=$(mktemp -d); trap 'rm -rf "$OUT"' EXIT
fail=0; checks=0
bad() { echo "readings_test: $*"; fail=$((fail+1)); }
F=v3/pins/readings/main.shard
M='pins\.readings\.main'

"$EVAL" direct v3/tools/load.shard --root v3 $INIT --both $F > "$OUT/both.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the load under --both failed (exit $rc)"; grep -E '^(READ-ERROR|LOAD-ERROR|REFUSE|LOAD:)' "$OUT/both.txt" | head -5 | cut -c1-300; }

# ---- (1) one program by both readings
for f in sub_nat sub_int numeral_right numerals_at_int numerals_at_nat div_both mod_both under_int under_list cmp_value cmp_cond abs_pred connectives succ_zero by_name bits_nat bits_int bits_expected self_call \
         Coin.ctorIdx row_make row_field row_pattern value_in_type proof_binder alias_type hypothesis decision_value decision_cond decision_cells eq_bool every_binder width_written row_typed \
         inc scale lam_closed lam_closed.lam_1 lam_captures lam_captures.lam_1 lam_nested lam_nested.lam_1 lam_nested.lam_2 lam_expected lam_expected.lam_1 lam_inner lam_inner.lam_1 lam_inner.lam_2 \
         named named_partial by_registry registry_partial rows_local rows_bound let_run \
         row_nats say report; do
  checks=$((checks+1))
  grep -Eq "^BOTH $M\.$f same\$" "$OUT/both.txt" || { bad "$f is not read the same both ways"; grep -E "^BOTH $M\.$f " "$OUT/both.txt" | cut -c1-400; }
done

checks=$((checks+1)); grep -Eq '^BOTH List\.length same$' "$OUT/both.txt" || { bad "the supplied realize is not read the same both ways"; grep -E '^BOTH List\.length ' "$OUT/both.txt" | cut -c1-400; }

# ---- (2) the controls
# what a build's reading of the fixture does not hold at all is compared with nothing: a derived
# equality and a comparison by it (a `derive` is the check's), a call that hands a proof to a
# function of the load, a package's constant
for f in Coin.decEq proof_call eq_derived package; do
  checks=$((checks+1))
  grep -Eq "^BOTH $M\.$f unread: " "$OUT/both.txt" || { bad "$f is not reported unread"; grep -E "^BOTH $M\.$f " "$OUT/both.txt" | cut -c1-300; }
done
checks=$((checks+1)); grep -Eq "^BOTH $M\.width_inferred unread: unwritten_argument: BitVec\.toNat: " "$OUT/both.txt" || { bad "the runtime argument left unwritten is not reported unread"; grep -E "^BOTH $M\.width_inferred " "$OUT/both.txt" | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^BOTH $M\.field_at_constant unread: function_value: $M\.Monoid\.op: " "$OUT/both.txt" || { bad "the package's field at its constant is not reported unread"; grep -E "^BOTH $M\.field_at_constant " "$OUT/both.txt" | cut -c1-300; }
checks=$((checks+1)); if grep -q '^BOTH .* differs' "$OUT/both.txt"; then bad "a function that was admitted has two readings"; grep -m2 '^BOTH .* differs' "$OUT/both.txt" | cut -c1-300; fi
n=$(grep -c '^BOTH ' "$OUT/both.txt")
checks=$((checks+1)); [ "$n" = 82 ] || { bad "$n BOTH records, not the eighty-two of the fixture: its sixty-six programs, the four of the library's crossing between its list and Lean's that the fixture's bytes go by (std/list_init.shard: the two conversions and their two loops), and the twelve instances they take that a build's reading holds"; grep '^BOTH ' "$OUT/both.txt" | cut -c1-120; }
# each instance read from its template's source is the program the erasure of the elaborated body gives
checks=$((checks+1)); [ "$(grep '^BOTH ' "$OUT/both.txt" | grep -c '\.of\..* same$')" = 12 ] || { bad "the fixture's twelve instances are not each read the same both ways"; grep '^BOTH ' "$OUT/both.txt" | grep '\.of\.' | grep -v ' same$' | cut -c1-300; }
"$EVAL" direct v3/tools/load.shard --root v3 $INIT $F > "$OUT/plain.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || bad "the load without the flag failed (exit $rc)"
checks=$((checks+1)); if grep -q '^BOTH ' "$OUT/plain.txt"; then bad "a load without --both has BOTH records"; fi

# ---- (3) the classifier's program, run
printf '%s\n' 'Nat.sub: ok' 'Int.ediv: ok' 'Int.emod: ok' 'natAbs then Nat.sub: ok' 'a comparison is a Bool: ok' 'a derived equality: ok' 'a lifted lambda: ok' 'a package: ok' 'numeral rows: ok' 'ok' > "$OUT/want.txt"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --run pins.readings.main.main $F > "$OUT/run.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || bad "the run failed (exit $rc)"
checks=$((checks+1)); cmp -s "$OUT/run.txt" "$OUT/want.txt" || { bad "the run's lines are not the ten expected"; cut -c1-200 "$OUT/run.txt" | head -10; }

# ---- (4) a written proof has one reader
U='pins\.readings\.unchecked'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT v3/pins/readings/unchecked.shard > "$OUT/unchecked.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" != 0 ] || bad "the load of the unchecked proofs succeeded"
checks=$((checks+1)); grep -Eq "^REFUSE $U\.false_claim unchecked_proof: Fin\.mk: " "$OUT/unchecked.txt" || { bad "a proof with no reader is not refused"; grep -E "$U\.false_claim" "$OUT/unchecked.txt" | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^REFUSE $U\.refuted absurd_e_first: " "$OUT/unchecked.txt" || { bad "a refuted row with no reader is not refused"; grep -E "$U\.refuted" "$OUT/unchecked.txt" | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^RUNNABLE fn $U\.no_proof " "$OUT/unchecked.txt" || { bad "the row without a proof is not a program"; grep -E "$U\.no_proof" "$OUT/unchecked.txt" | cut -c1-300; }

# ---- (5) the reading of a build
B='pins\.readings\.build'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT v3/pins/readings/build.shard > "$OUT/b_checked.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 2 ] || bad "the checked load of the build fixture exits $rc, not 2 (mistyped and main refused)"
checks=$((checks+1)); grep -Eq "^DEFINE $B\.total " "$OUT/b_checked.txt" || { bad "total is not a definition in the checked load"; grep -E "$B\.total" "$OUT/b_checked.txt" | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^REFUSE $B\.mistyped type_mismatch: expected \(List\.\{0\} Nat\), found \(List\.\{0\} Int\)\$" "$OUT/b_checked.txt" || { bad "the type error is not refused in the checked load"; grep -E "$B\.mistyped" "$OUT/b_checked.txt" | cut -c1-300; }
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked v3/pins/readings/build.shard > "$OUT/b_unchecked.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the load under --unchecked failed (exit $rc)"; grep -E '^(READ-ERROR|LOAD-ERROR|REFUSE|LOAD:)' "$OUT/b_unchecked.txt" | head -5 | cut -c1-300; }
for f in say total ints mistyped report main; do
  checks=$((checks+1)); grep -Eq "^RUNNABLE fn $B\.$f why=unchecked route=e_first\$" "$OUT/b_unchecked.txt" || { bad "$f is not a program alone under --unchecked"; grep -E "$B\.$f( |\$)" "$OUT/b_unchecked.txt" | cut -c1-300; }
done
# of the fixture's own: the text module's view, which the fixture is given for its literals,
# states definitions in full, and a view's definitions are made under the flag too
checks=$((checks+1)); if grep -Eq "^(DEFINE|REFUSE) $B\." "$OUT/b_unchecked.txt"; then bad "a load under --unchecked defines or refuses a fn of the fixture"; grep -E "^(DEFINE|REFUSE) $B\." "$OUT/b_unchecked.txt" | head -3 | cut -c1-300; fi
printf '%s\n' 'total: ok' 'integers where naturals are declared: their numbers' > "$OUT/b_want.txt"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked --run pins.readings.build.main v3/pins/readings/build.shard > "$OUT/b_run.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || bad "the run under --unchecked failed (exit $rc)"
checks=$((checks+1)); cmp -s "$OUT/b_run.txt" "$OUT/b_want.txt" || { bad "the run under --unchecked does not print the two lines expected"; cut -c1-200 "$OUT/b_run.txt" | head -5; }
P='pins\.readings\.build_proof'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT v3/pins/readings/build_proof.shard > "$OUT/p_checked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && grep -Eq "^DEFINE $P\.first " "$OUT/p_checked.txt" && grep -Eq "^REALIZE List\.take " "$OUT/p_checked.txt" && grep -Eq "^TEMPLATE $P\.twice static=f equations=$P\.twice\.eq_1\$" "$OUT/p_checked.txt" && grep -Eq "^TEMPLATE $P\.four " "$OUT/p_checked.txt" && grep -Eq "^DEFINE $P\.guarded " "$OUT/p_checked.txt"; } || { bad "without the flag the fixture is not a definition, a realization, two templates and a fn with a proof binder (exit $rc)"; grep -E "$P\.first|List\.take|^TEMPLATE|$P\.guarded|^LOAD" "$OUT/p_checked.txt" | head -5 | cut -c1-300; }
# the five instances: a name, a partial application, a lambda, an operation of Init, a template passing its function on
INSTS=("twice\.of\.pins_readings_build_proof_inc_0 of=$P\.twice shapes=$P\.inc/0" "twice\.of\.pins_readings_build_proof_add_1 of=$P\.twice shapes=$P\.add/1" "twice\.of\.pins_readings_build_proof_by_lam_lam_1_1 of=$P\.twice shapes=$P\.by_lam\.lam_1/1" "twice\.of\.Nat_add_1 of=$P\.twice shapes=Nat\.add/1" "four\.of\.pins_readings_build_proof_inc_0 of=$P\.four shapes=$P\.inc/0")
for i in "${INSTS[@]}"; do
  checks=$((checks+1)); grep -Eq "^INSTANCE $P\.pins_readings_build_proof_$i equations=$P\." "$OUT/p_checked.txt" || bad "the checked load has no instance …$i with its equations"
done
checks=$((checks+1)); [ "$(grep -c '^INSTANCE ' "$OUT/p_checked.txt")" = 5 ] || bad "the checked load builds $(grep -c '^INSTANCE ' "$OUT/p_checked.txt") instances, not 5"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked v3/pins/readings/build_proof.shard > "$OUT/p_unchecked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && grep -Eq "^RUNNABLE fn $P\.first why=unchecked route=e_first\$" "$OUT/p_unchecked.txt"; } || { bad "a fn that writes a proof is not its program under --unchecked (exit $rc)"; grep -E "$P\.first|^LOAD" "$OUT/p_unchecked.txt" | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^RUNNABLE realize List\.take why=unchecked route=e_first\$" "$OUT/p_unchecked.txt" || { bad "a realize whose equations are theorems is not its body's program under --unchecked"; grep -E "List\.take" "$OUT/p_unchecked.txt" | head -3 | cut -c1-300; }
checks=$((checks+1)); if grep -Eq "^(ACCEPT|DEFINE|REALIZE|REFUSE) " "$OUT/p_unchecked.txt"; then bad "a load under --unchecked checks or refuses"; grep -E "^(ACCEPT|DEFINE|REALIZE|REFUSE) " "$OUT/p_unchecked.txt" | head -3 | cut -c1-300; fi
# a template is one under the flag too, read from its source: no equations, and each instance a program alone
checks=$((checks+1)); { grep -Eq "^TEMPLATE $P\.twice static=f equations=\$" "$OUT/p_unchecked.txt" && grep -Eq "^TEMPLATE $P\.four static=f equations=\$" "$OUT/p_unchecked.txt"; } || { bad "the two templates are not read from their source under --unchecked"; grep -E "^TEMPLATE|$P\.(twice|four) " "$OUT/p_unchecked.txt" | head -3 | cut -c1-300; }
for i in "${INSTS[@]}"; do
  checks=$((checks+1)); grep -Eq "^INSTANCE $P\.pins_readings_build_proof_$i equations=\$" "$OUT/p_unchecked.txt" || bad "under --unchecked there is no instance …$i"
done
checks=$((checks+1)); [ "$(grep -c '^INSTANCE ' "$OUT/p_unchecked.txt")" = 5 ] || bad "under --unchecked the load builds $(grep -c '^INSTANCE ' "$OUT/p_unchecked.txt") instances, not 5"
# an arrow that is a proof's makes no template: the fn is its program
checks=$((checks+1)); grep -Eq "^RUNNABLE fn $P\.guarded why=unchecked route=e_first\$" "$OUT/p_unchecked.txt" || { bad "a fn whose binder is an implication is not its program under --unchecked"; grep -E "$P\.guarded" "$OUT/p_unchecked.txt" | cut -c1-300; }
# the programs are the same text in both loads: `first`, `List.take`, the five instances and the lifted lambda; no line for a template
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --dump v3/pins/readings/build_proof.shard > "$OUT/p_checked.dump" 2>&1; rc=$?
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked --dump v3/pins/readings/build_proof.shard > "$OUT/p_unchecked.dump" 2>&1; ru=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && [ "$ru" = 0 ] && grep -q '^fn pins\.readings\.build_proof\.first ' "$OUT/p_checked.dump" && grep -q '^fn List\.take ' "$OUT/p_checked.dump" && grep -q '^fn pins\.readings\.build_proof\.by_lam\.lam_1 ' "$OUT/p_checked.dump" && [ "$(grep -c '^fn pins\.readings\.build_proof\.pins_readings_build_proof_[a-z]*\.of\.' "$OUT/p_checked.dump")" = 5 ] && ! grep -Eq '^fn pins\.readings\.build_proof\.(twice|four) ' "$OUT/p_checked.dump" && cmp -s "$OUT/p_checked.dump" "$OUT/p_unchecked.dump"; } || { bad "the fixture's programs under --unchecked are not the checked load's (exit $rc, $ru)"; diff "$OUT/p_checked.dump" "$OUT/p_unchecked.dump" | head -4 | cut -c1-300; }
# no function value in either: no lambda and no function type in any program line
checks=$((checks+1)); if grep -Eq '\(fun |->' "$OUT/p_unchecked.dump"; then bad "a program under --unchecked holds a lambda or a function type"; fi
# the load that checks, reading each instance from its template's source too: the same program
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --both v3/pins/readings/build_proof.shard > "$OUT/p_both.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && [ "$(grep '^BOTH ' "$OUT/p_both.txt" | grep -c '\.of\..* same$')" = 5 ] && ! grep '^BOTH ' "$OUT/p_both.txt" | grep -qv ' same$'; } || { bad "under --both an instance's two readings are not five and the same (exit $rc)"; grep '^BOTH ' "$OUT/p_both.txt" | grep -v ' same$' | head -3 | cut -c1-300; }
T='pins\.readings\.build_theorem'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT v3/pins/readings/build_theorem.shard > "$OUT/t_checked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && grep -Eq "^DISCHARGE $T\.count\.dec_1 proved\$" "$OUT/t_checked.txt" && grep -Eq "^ACCEPT $T\.count_two " "$OUT/t_checked.txt"; } || { bad "the descent is not proven or the theorem not accepted without the flag (exit $rc)"; grep -E "^(DISCHARGE|READ-ERROR|LOAD-ERROR|REFUSE) " "$OUT/t_checked.txt" | head -3 | cut -c1-300; }
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked v3/pins/readings/build_theorem.shard > "$OUT/t_unchecked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && grep -Eq "^RUNNABLE fn $T\.count why=unchecked route=e_first\$" "$OUT/t_unchecked.txt"; } || { bad "the load of a theorem and a fulfills under --unchecked failed (exit $rc)"; grep -E '^(READ-ERROR|LOAD-ERROR|REFUSE|LOAD:)' "$OUT/t_unchecked.txt" | head -3 | cut -c1-300; }
checks=$((checks+1)); if grep -Eq '^(ACCEPT|DEFINE|DISCHARGE|PARAM|PENDING) ' "$OUT/t_unchecked.txt"; then bad "a load under --unchecked reads a theorem or a fulfills"; grep -E '^(ACCEPT|DEFINE|DISCHARGE|PARAM|PENDING) ' "$OUT/t_unchecked.txt" | head -3 | cut -c1-300; fi

# ---- (6) what a call's arguments state
S='pins\.readings\.stated'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --both v3/pins/readings/stated.shard > "$OUT/s_both.txt" 2>&1; rc=$?
checks=$((checks+1)); [ "$rc" = 0 ] || { bad "the load of stated.shard failed (exit $rc)"; grep -E '^(READ-ERROR|LOAD-ERROR|REFUSE|LOAD:)' "$OUT/s_both.txt" | head -5 | cut -c1-300; }
# the six instances, each at Int: by the lambda's stated result, by the named function's (and
# by the bound variable's stated type before it), by a numeral's lambda's, by the type expected
# of the call — two — and by the variable passed
for i in "pick_Int\.of\.pins_readings_stated_before_lam_1_0 of=$S\.pick" "pick_Int\.of\.pins_readings_stated_inc_0 of=$S\.pick" "conv_Int\.of\.pins_readings_stated_zeros_lam_1_0 of=$S\.conv" "pick2_Int\.of\.pins_readings_stated_pos_0 of=$S\.pick2" "made_of_Int\.of\.pins_readings_stated_inc_0 of=$S\.made_of" "pair_of_Int\.of\.pins_readings_stated_inc_0 of=$S\.pair_of"; do
  checks=$((checks+1)); grep -Eq "^INSTANCE $S\.pins_readings_stated_$i " "$OUT/s_both.txt" || { bad "no instance …$i"; grep -E '^INSTANCE ' "$OUT/s_both.txt" | cut -c1-200; }
done
checks=$((checks+1)); [ "$(grep -c '^INSTANCE ' "$OUT/s_both.txt")" = 6 ] || bad "stated.shard builds $(grep -c '^INSTANCE ' "$OUT/s_both.txt") instances, not 6"
checks=$((checks+1)); { [ "$(grep -c '^BOTH ' "$OUT/s_both.txt")" = 20 ] && ! grep '^BOTH ' "$OUT/s_both.txt" | grep -qv ' same$'; } || { bad "the two readings of stated.shard are not twenty and the same"; grep '^BOTH ' "$OUT/s_both.txt" | grep -v ' same$' | head -3 | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^ACCEPT $S\.before_is " "$OUT/s_both.txt" || bad "a statement with a lambda that states no result is not accepted"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --dump v3/pins/readings/stated.shard > "$OUT/s_checked.dump" 2>&1; rc=$?
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked --dump v3/pins/readings/stated.shard > "$OUT/s_unchecked.dump" 2>&1; ru=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && [ "$ru" = 0 ] && grep -q '^fn pins\.readings\.stated\.before 0 (Int) Int (pins\.readings\.stated\.pins_readings_stated_pick_Int\.of\.pins_readings_stated_before_lam_1_0 (- 1 2) #0)$' "$OUT/s_checked.dump" && grep -q '^fn pins\.readings\.stated\.zeros\.lam_1 0 (Int) Int 0$' "$OUT/s_checked.dump" && cmp -s "$OUT/s_checked.dump" "$OUT/s_unchecked.dump"; } || { bad "the programs of stated.shard under --unchecked are not the checked load's, at Int (exit $rc, $ru)"; diff "$OUT/s_checked.dump" "$OUT/s_unchecked.dump" | head -4 | cut -c1-300; }
# a binding at the type it states — one that names a type parameter too, in a function and in
# an instance —, and the instance the type expected of a call names
for l in 'fn pins\.readings\.stated\.bound 0 (Int) Int (let ((- 1 2)) (pins\.readings\.stated\.pins_readings_stated_pick_Int\.of\.pins_readings_stated_inc_0 #0 #1))' 'fn pins\.readings\.stated\.bound_test 0 (Int Int) Bool (let ((if (< #1 #0) (Bool\.true) (Bool\.false))) #0)' 'fn pins\.readings\.stated\.expected 0 (Int) Int (pins\.readings\.stated\.pins_readings_stated_pick2_Int\.of\.pins_readings_stated_pos_0 (- 1 2) 7 #0)' 'fn pins\.readings\.stated\.made 0 (Int) (List Int) (pins\.readings\.stated\.pins_readings_stated_made_of_Int\.of\.pins_readings_stated_inc_0 #0)' 'fn pins\.readings\.stated\.paired 1 (?0) (Prod ?0 Int) (let ((Prod\.mk #0 (- 1 2))) #0)' 'fn pins\.readings\.stated\.pins_readings_stated_pair_of_Int\.of\.pins_readings_stated_inc_0 0 (Int) (Prod Int Int) (let ((Prod\.mk #0 (- 1 2))) #0)'; do
  checks=$((checks+1)); { grep -q "^$l\$" "$OUT/s_checked.dump" && grep -q "^$l\$" "$OUT/s_unchecked.dump"; } || { bad "not in both loads' programs: $l"; grep -E '^fn pins\.readings\.stated\.(bound|bound_test|expected|made|paired|pins_readings_stated_pair_of)' "$OUT/s_checked.dump" "$OUT/s_unchecked.dump" | cut -c1-300; }
done
SS='pins\.readings\.stated_short'
WANT="lambda_result: a lambda passed as a function states its result type, as a fn does: \(fun \(\(x TYPE\)…\) RESULT E\)"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT v3/pins/readings/stated_short.shard > "$OUT/ss_checked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 1 ] && grep -Eq "^REFUSE $SS\.short $WANT\$" "$OUT/ss_checked.txt" && [ "$(grep -c '^REFUSE ' "$OUT/ss_checked.txt")" = 1 ]; } || { bad "the load that checks does not refuse a lambda without its result, and that alone (exit $rc)"; grep -E '^(REFUSE|LOAD:)' "$OUT/ss_checked.txt" | head -3 | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^DEFINE $SS\.clamp " "$OUT/ss_checked.txt" || bad "a dite's branch without a result is not read by the load that checks"
checks=$((checks+1)); grep -Eq "^DEFINE $SS\.each_twice " "$OUT/ss_checked.txt" || bad "a recursive def's lambda without a result is not accepted: a def is no program"
checks=$((checks+1)); grep -Eq "^DEFINE $SS\.next_same " "$OUT/ss_checked.txt" || bad "a lambda inside a proof, in a fn's body, is not read by the load that checks: a proof is no program"
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked v3/pins/readings/stated_short.shard > "$OUT/ss_unchecked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 1 ] && grep -Eq "^REFUSE $SS\.short $WANT\$" "$OUT/ss_unchecked.txt" && [ "$(grep -c '^REFUSE ' "$OUT/ss_unchecked.txt")" = 1 ]; } || { bad "the load under --unchecked does not refuse a lambda without its result, and that alone (exit $rc)"; grep -E '^(REFUSE|LOAD:)' "$OUT/ss_unchecked.txt" | head -3 | cut -c1-300; }
checks=$((checks+1)); grep -Eq "^RUNNABLE fn $SS\.clamp why=unchecked route=e_first\$" "$OUT/ss_unchecked.txt" || bad "a dite's branch without a result is not read under --unchecked"
checks=$((checks+1)); grep -Eq "^RUNNABLE fn $SS\.next_same why=unchecked route=e_first\$" "$OUT/ss_unchecked.txt" || bad "a lambda inside a proof is not passed over under --unchecked"

# ---- (7) the reading of a build takes a theorem of Init by its statement
BS='pins\.readings\.by_statement'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked v3/pins/readings/by_statement.shard > "$OUT/bs_unchecked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && grep -Eq "^ACCEPT $BS\.le_of module=$BS hash=[0-9]+ axioms=Nat\.le_of_lt params=\$" "$OUT/bs_unchecked.txt"; } || { bad "under --unchecked the record of a def that cites a theorem of Init does not name the theorem as its one axiom (exit $rc)"; grep -E "$BS\.le_of|^LOAD" "$OUT/bs_unchecked.txt" | cut -c1-300; }
"$EVAL" direct v3/tools/load.shard --root v3 $INIT v3/pins/readings/by_statement.shard > "$OUT/bs_checked.txt" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && grep -Eq "^ACCEPT $BS\.le_of module=$BS hash=[0-9]+ axioms= params=\$" "$OUT/bs_checked.txt"; } || { bad "the load that checks names an axiom under a def that cites a theorem of Init, or fails (exit $rc)"; grep -E "$BS\.le_of|^LOAD" "$OUT/bs_checked.txt" | cut -c1-300; }
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked --dump v3/pins/readings/by_statement.shard > "$OUT/bs_unchecked.dump" 2>&1; ru=$?
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --dump v3/pins/readings/by_statement.shard > "$OUT/bs_checked.dump" 2>&1; rc=$?
checks=$((checks+1)); { [ "$rc" = 0 ] && [ "$ru" = 0 ] && grep -q '^fn pins\.readings\.by_statement\.count ' "$OUT/bs_checked.dump" && cmp -s "$OUT/bs_checked.dump" "$OUT/bs_unchecked.dump"; } || { bad "the two loads' programs are not one text where one took a theorem by its statement"; diff "$OUT/bs_checked.dump" "$OUT/bs_unchecked.dump" | head -4 | cut -c1-300; }
BT='pins\.readings\.by_statement_text'
"$EVAL" direct v3/tools/load.shard --root v3 $INIT --unchecked v3/pins/readings/by_statement_text.shard > "$OUT/bt_unchecked.txt" 2>&1; rc=$?
axs=$(grep -E "^ACCEPT $BT\.chars " "$OUT/bt_unchecked.txt" | sed -E 's/.* axioms=([^ ]*) params=$/\1/')
checks=$((checks+1)); { [ "$rc" = 0 ] && [ -n "$axs" ]; } || { bad "under --unchecked a def that names String.toList is not accepted (exit $rc)"; grep -E '^(REFUSE|POLICY|LOAD-ERROR|LOAD:)' "$OUT/bt_unchecked.txt" | head -3 | cut -c1-300; }
for t in 'ByteArray.utf8Decode?._proof_1' 'ByteArray.le_size_of_utf8DecodeChar?_eq_some' 'String.Internal.toArray._proof_1'; do
  checks=$((checks+1)); printf '%s\n' "$axs" | tr ',' '\n' | grep -qxF "$t" || bad "the record of a def that names String.toList does not name $t, a theorem its definitions cite, among the axioms"
done
checks=$((checks+1)); if printf '%s\n' "$axs" | tr ',' '\n' | grep -qxF -e 'Classical.choice' -e 'Quot.sound'; then bad "under --unchecked the record names an axiom that only a proof passed over rests on"; fi

echo "readings_test: $checks checks, $fail failed"
exit $fail
