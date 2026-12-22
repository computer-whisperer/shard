#!/usr/bin/env bash
# v3/compile/claim_check.sh NAME — THE CHECK a producer of a claim runs (v3/compile/PRODUCER.md):
# the build program of the program in the directory v3/compile/examples/NAME (NAME_build.shard)
# is built and run on its claim (NAME_claim.shard) — the tie of each function's code and, where the claim states
# it, the theorem of the program's file —, and what it prints is shown: the facts the build
# states of the meaning's functions (stop_walk.shard), each question filled by the walk and
# K's record of each theorem, or the goals that stayed open with what the walk made of them. Then, where every question was filled, the views the
# claim rests on are checked and LINKED in the same run (the kernel's, v3/os/world; the
# platform module's, v3/compile/plat/io): where the claim states the file's theorem the
# executable is written to v3/.cache/claim_check/NAME, after the link left that theorem on
# no parameter and K accepted that its file is those bytes.
# A producer's loop: the build program is loaded checked against the view, as the gate loads it
# (test/claim_build.sh) — a kit that does not type is refused here with the type expected and
# the type found, where the reading of programs alone built it and its run ended in a trap of
# the runtime. The build is half a minute on the kept checks of the toolchain's two views
# (v3/build.sh, KEPT CHECKS; three minutes the one time it makes them), and a turn two to
# five minutes with the run — a run that leaves a question open ends before the link, sooner. What the gate checks beyond this: the names of the ties and facts, the
# file's bytes, the cases on the model and on the processor. Needs `v3/build.sh --all`.
# Exit 0: every question filled, K accepted each, every module closed with no failure, and the
# file written where the claim states one.
# NOT THIS CHECK'S: the proofs a build KEEPS (docs/LAW.md §6, 62). A build of the tree replays
# the proofs kept beside a claim and searches nothing; this check searches every time and keeps
# none. A claim taken into the tree gets its kept proofs by `v3/compile/fill.sh NAME`, run by
# whoever takes it in, and the file that writes is committed with the claim.
set -u
cd "$(dirname "$0")/../.."
[ $# = 1 ] || { echo "usage: v3/compile/claim_check.sh NAME"; exit 2; }
N=$1; C=v3/compile/examples/$N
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
D=v3/.cache/claim_check; mkdir -p "$D"
# the binary has a name of its own, NAME_check: a build keeps its text and its log by that name
# (v3/bin/emit/, v3/bin/NAME_check.build.log), and the gate's build of the same program
# (test/claim_build.sh) keeps its own by another
P=$D/${N}_check
# a build that fails: the build's own line, then the loader's — what it refused and why, whole
v3/build.sh "$C/${N}_build.shard" "$P" --native --root v3 > "$D/$N.build.txt" 2>&1 || {
  echo "CHECK: the build program does not build ($C/${N}_build.shard):"
  grep -v -E '^(REFUSE|ERROR|READ-ERROR|LOAD-ERROR) ' "$D/$N.build.txt" | head -4 | cut -c1-700
  grep -E '^(REFUSE|ERROR|READ-ERROR|LOAD-ERROR) ' "v3/bin/${N}_check.build.log" 2>/dev/null | head -8 | cut -c1-700; exit 2; }
# the file is asked for where the claim states its theorem (the hint `(file)`)
WRITE=(); grep -q '(auto walk (file)' "$C/${N}_claim.shard" && WRITE=(--write "$D/$N")
# THE VIEWS the claim's theorems rest on — the kernel's, and the platform module's where the
# claim imports it —: the same run checks their directories and links, after every question
# of the claim is filled, and it is the link that leaves the file's theorem on no parameter
VIEWS=(v3/os/world); grep -q '^(import "../../plat/io")' "$C/${N}_claim.shard" && VIEWS+=(v3/compile/plat/io)
R=$D/$N.run.txt
# every question is SEARCHED for (`--find`): a producer's turn asks what the walk finds of the
# claim as it stands, and neither reads nor writes kept proofs (claim_build.shard, "the proofs
# kept for a module")
"$P" v3 "$EXPORT" "$INDEX" "$C/${N}_claim.shard" "${VIEWS[@]}" --find "${WRITE[@]}" > "$R" 2>&1; rc=$?
cut -c1-"${CHECK_COLS:-1400}" "$R" | head -"${CHECK_LINES:-80}"
file="no file's theorem in the claim"; [ ${#WRITE[@]} = 0 ] || file="file not written"
grep -q "^written: $D/$N\$" "$R" && { chmod +x "$D/$N"; file="file written: $D/$N ($(stat -c %s "$D/$N") bytes)"; }
echo "CHECK: exit $rc; questions filled $(grep -c 'filled by the walk' "$R"), left open $(grep -c 'LEFT OPEN' "$R"); facts stated $(grep -c '^fact: ' "$R"), not made $(grep -c 'NO FACT MADE' "$R"); K accepted $(grep -c '^K: ACCEPT' "$R"); $file"
exit $rc
