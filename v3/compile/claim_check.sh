#!/usr/bin/env bash
# v3/compile/claim_check.sh NAME — THE CHECK a producer of a claim runs (v3/compile/PRODUCER.md):
# the program's build program (v3/compile/NAME_build.shard) is built and run on its claim
# (v3/compile/NAME_claim.shard) — and on its file's theorem (v3/compile/x86/NAME_run.shard)
# where there is one —, and what it prints is shown: each question filled by the walk and K's
# record of each theorem, or the goals that stayed open with what the walk made of them.
# A producer's loop, not a gate: the build program is read as programs alone (`--unchecked`,
# as v3/build.sh reads the toolchain's own roots) so that a turn takes a minute; the gate that
# loads it checked against the view is test/claim_build.sh. Needs `v3/build.sh --all`.
# Exit 0: every question filled, K accepted each, every module closed with no failure.
set -u
cd "$(dirname "$0")/../.."
[ $# = 1 ] || { echo "usage: v3/compile/claim_check.sh NAME"; exit 2; }
N=$1; C=v3/compile
# a file's parentheses: the line of a `)` that closes nothing, or of the top-level form left
# open — the reader's own error names a byte, which costs a producer a turn
parens() {
  awk -v f="$1" '
    { n = length($0); instr = 0
      for (i = 1; i <= n; i++) { c = substr($0, i, 1)
        if (instr) { if (c == "\\") i++; else if (c == "\"") instr = 0; continue }
        if (c == ";") break
        if (c == "\"") { instr = 1; continue }
        if (c == "(") { if (d == 0) top = NR; d++ }
        else if (c == ")") { d--; if (d < 0) { print "CHECK: " f ": line " NR ": a `)` that closes nothing"; bad = 1; exit } } } }
    END { if (!bad && d > 0) { print "CHECK: " f ": the form that begins at line " top " is not closed (" d " `)` short)"; bad = 1 }
          exit bad }' "$1"
}
for f in ${N}_ir ${N}_claim ${N}_build; do
  [ -f "$C/$f.shard" ] || { echo "CHECK: missing $C/$f.shard"; exit 2; }
  parens "$C/$f.shard" || exit 2
done
read EXPORT INDEX < <(v3/kernel/test/init_index.sh --current) || { echo "CHECK: no Init index (v3/export.sh, kernel/test/init_index.sh)"; exit 2; }
[ -x v3/bin/load ] || { echo "CHECK: v3/bin/load is missing (v3/build.sh --all)"; exit 2; }
D=v3/.cache/claim_check/$N
rm -rf "$D"; mkdir -p "$D/emit" "$D/obj"
# the build program's C text by the native loader, the two view directories as further roots
v3/bin/load --root v3 --init "$EXPORT" --init-index "$INDEX" --unchecked --emit "$D/emit" "$C/${N}_build.shard" v3/kernel/k v3/meta > "$D/emit.log" 2>&1 || {
  echo "CHECK: the build program does not load ($C/${N}_build.shard):"
  grep -E 'REFUSE|ERROR|EMIT' "$D/emit.log" | head -8 | cut -c1-700; exit 2; }
(cd "$D/emit" && ls -- *.c) | xargs -P "$(nproc)" -I{} cc -O2 -c -I v3/kernel -o "$D/obj/{}.o" "$D/emit/{}" > "$D/cc.log" 2>&1 \
  && cc -O2 -o "$D/prog" "$D"/obj/*.o >> "$D/cc.log" 2>&1 || { echo "CHECK: the build program's C text does not compile:"; grep -m3 'error' "$D/cc.log" | cut -c1-300; exit 2; }
FILES=("$C/${N}_claim.shard"); [ -f "$C/x86/${N}_run.shard" ] && FILES+=("$C/x86/${N}_run.shard")
"$D/prog" v3 "$EXPORT" "$INDEX" "${FILES[@]}" > "$D/run.txt" 2>&1; rc=$?
cut -c1-"${CHECK_COLS:-1400}" "$D/run.txt" | head -"${CHECK_LINES:-80}"
echo "CHECK: exit $rc; questions filled $(grep -c 'filled by the walk' "$D/run.txt"), left open $(grep -c 'LEFT OPEN' "$D/run.txt"); K accepted $(grep -c '^K: ACCEPT' "$D/run.txt")"
exit $rc
