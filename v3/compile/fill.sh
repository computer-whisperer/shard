#!/usr/bin/env bash
# v3/compile/fill.sh TARGET… — FILL THE KEPT PROOFS of the modules named. This is the one way a
# file of kept proofs is written (docs/LAW.md §6, 62): a build, a test and CI replay the proofs
# kept beside a claim and beside a view's implementation, search nothing and write nothing
# (v3/compile/claim_build.shard, "the proofs kept for a module"); a proof that is missing or
# out of date fails them, and whoever changed the claim, its code or a lemma its proof cites
# runs this on the module and commits the file it writes with the change.
#   TARGET   a view's directory under v3/compile — plat/io, plat/mem, plat/whole,
#            examples/tell/strlen, examples/lex/lexer, examples/flat/parser —: its own build
#            program (plat/io_build.shard, …) run on the
#            directory and asked to fill; DIR/DIR.kept.auto.shard is written.
#            A program of the sweep by its name (own, up, parse, lex, tell, …): its row of
#            test/claim_build.sh with every check of it, the run asked to fill;
#            NAME_claim.kept.auto.shard is written.
#            `all`: the six directories, then every program of the sweep.
# A run asked to fill replays every kept proof that still fits and closes its goal; where no
# entry has a question's key it first runs the proof kept for the same statement under
# ANOTHER key, and where that closes the goal keeps it under the present key, its text as it
# was (a re-key: nothing searched — what a change of a key's form, or of something the key
# counts and the proof does not use, asks for); it searches for the rest, and writes the
# module's file whole; a file whose proofs all stand is written again byte for byte.
# DIRECTORIES ARE FILLED FIRST: a program's run replays the kept proofs of the directories it
# links and fills none of them. The programs go V3_CLAIM_JOBS at a time (test/claim_build.sh).
# After `v3/build.sh --all`. Exit: the targets that did not fill.
set -u
cd "$(dirname "$0")/../.."
ME=v3/compile/fill.sh
C=v3/compile
DIRS="plat/io plat/mem plat/whole examples/tell/strlen examples/lex/lexer examples/flat/parser"
[ $# -gt 0 ] || { echo "usage: $ME TARGET… (a view's directory: $DIRS; a program of test/claim_build.sh; all)"; exit 2; }
dirs=(); progs=(); all=0
for t in "$@"; do
  case " $DIRS " in
    *" $t "*) dirs+=("$t"); continue;;
  esac
  case $t in
    all) all=1;;
    */*) echo "$ME: no view's directory $t (one of: $DIRS)"; exit 2;;
    *) progs+=("$t");;
  esac
done
[ $all = 0 ] || dirs=($DIRS)
read EXPORT INDEX < <(v3/kernel/test/init_index.sh) || { echo "$ME: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 1; }
[ -x v3/bin/load ] || { echo "$ME: v3/bin/load is missing (v3/build.sh --all)"; exit 1; }
mkdir -p v3/.cache
TMP=$(mktemp -d "v3/.cache/fill.XXXXXX")
trap 'rm -rf "$TMP"' EXIT
failed=0
for d in ${dirs[@]+"${dirs[@]}"}; do
  b=$(echo "$d" | tr '/' '_')
  v3/build.sh "$C/${d}_build.shard" "$TMP/${b}_prog" --native --root v3 > "$TMP/$b.build" 2>&1 || { echo "$ME: $d: its build program did not build"; tail -3 "$TMP/$b.build" | cut -c1-300; failed=$((failed+1)); continue; }
  "$TMP/${b}_prog" v3 "$EXPORT" "$INDEX" "$C/$d" --fill > "$TMP/$b.run" 2>&1; rc=$?
  if [ "$rc" = 0 ] && grep -q "^kept: $C/$d/$(basename "$d").kept.auto.shard: " "$TMP/$b.run"; then
    echo "$ME: $d: $(grep -c ': filled by the walk$' "$TMP/$b.run") found, $(grep -c ': replayed from its kept proof$' "$TMP/$b.run") replayed, $(grep -c ': its kept proof stands under the present key$' "$TMP/$b.run") re-keyed; $(grep '^kept: ' "$TMP/$b.run")"
  else
    echo "$ME: $d: NOT FILLED (exit $rc)"; grep -E 'LEFT OPEN|NOT KEPT|NOT WRITTEN|PENDING|REFUSE|ERROR|stopped' "$TMP/$b.run" | head -6 | cut -c1-300; failed=$((failed+1))
  fi
done
if [ $all = 1 ]; then
  V3_CLAIM_WAY=fill $C/test/claim_build.sh || failed=$((failed+1))
elif [ ${#progs[@]} -gt 0 ]; then
  V3_CLAIM_WAY=fill $C/test/claim_build.sh "${progs[@]}" || failed=$((failed+1))
fi
exit $failed
