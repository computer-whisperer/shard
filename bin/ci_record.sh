#!/usr/bin/env bash
# bin/ci_record.sh — has this pass of the gate passed on these very files before?
#
# A pipeline's passes are long and most pushes change nothing a given pass reads: the Init
# replay is one process of three quarters of an hour on the runner, the check of the
# toolchain's sources as long, the suite on the bootstrap over an hour. So a pass that passes
# leaves a record — the stamp of what it read, and the job that ran it — and a later job
# whose files have the same stamp steps aside and names that job. A green then says: this
# pass passed on these files, in this pipeline or in the job the log names.
#
#   bin/ci_record.sh --stands PASS…    exit 0: the record holds a pass of each PASS for the
#                                      stamp of this commit — its line is printed and the pass
#                                      steps aside; exit 1: anything else, and every doubt
#   bin/ci_record.sh --passed PASS…    reached only when each PASS passed: its stamp written
#                                      into its record; a PASS whose check of what it read
#                                      fails is not written, and the exit is the count of those
#   bin/ci_record.sh --stamp CLASS     the stamp of CLASS (`toolchain`, `tree`, `prover`), printed
#   bin/ci_record.sh --toolchain use   exit 0: the toolchain kept from an earlier pipeline is
#                                      of this commit's files, built and tied on record, and
#                                      now stands in v3/bin; exit 1: anything else — build it
#   bin/ci_record.sh --toolchain keep  the toolchain in v3/bin kept for the next pipeline
#                                      (after the build and its tie passed, and were written)
#   bin/ci_record.sh --replayed keep   the record the Init replay wrote beside the export,
#                                      kept for later jobs (the `replay` job, after its pass)
#   bin/ci_record.sh --replayed use    the record kept put beside the export this job built,
#                                      where it names that export's bytes; says which, exit 0
#   bin/ci_record.sh --replayed stands exit 0: a record is kept; exit 1: none — the replay
#                                      runs, whatever `--stands replay` said
#   bin/ci_record.sh --self-test       the cases at the foot of this file on a scratch
#                                      repository (the host job runs it); exit = the cases
#                                      that failed
#
# THE PASSES, each with the stamp it stands under and the record it is written in:
#   replay           toolchain  replay     the Init replay (v3/t0_full.sh)
#   toolchain        toolchain  native     every root built on the bootstrap and its text tied
#                                          to the loader's binary's (v3/build.sh --all
#                                          --bootstrap, --tie)
#   toolchain_check  toolchain  native     the toolchain's sources loaded checked
#                                          (kernel/test/toolchain_check.sh)
#   native_tie       toolchain  native     the byte-tie gate (kernel/test/native_tie_test.sh)
#   claims           tree       native     the compile step's build programs (compile/test/
#                                          claim_build.sh, stop_facts.sh, tie_shapes.sh) and
#                                          the search's proofs (search/test/findproof.sh)
#   finds            prover     native     the compile step's build programs asked to FIND
#                                          (V3_CLAIM_WAY=find compile/test/claim_build.sh):
#                                          the walk, its prover and the search still find
#                                          the proofs those builds replay
#   suites           tree       suite_tie  the suite on the bootstrap, the suite on the binaries
#                                          AND their comparison: one record, written by the
#                                          comparison alone and read by the two suites, so that
#                                          the three run or step aside together — a suite that
#                                          stepped aside leaves no output to compare
#
# THE STAMPS. sha256 over every file of the commit as git names it — mode, content hash, path
# (`git ls-tree -r HEAD`) — and over the image's compilers (`rustc --version`, the first line
# of `cc --version`: the image is `rust:latest` and moves). A file is in a stamp unless
# `left_out` names it for that stamp:
#   tree        *.md          no gate reads one (bin/ci_docs_only.sh)
#   toolchain   *.md, and v3/compile/ — the compile step, a client of the toolchain: nothing a
#               pass under this stamp runs imports from it
#   prover      *.md, and v3/compile/ but for the files that decide what EVERY walk finds
#               (`PROVER`, below): the walk, its prover and its outline, the two other walks,
#               the two drivers that set a question's lemmas, the kits every program shares
# So a new file, and a new directory, is read as something a pass may read until it is named
# here. What makes the second line sound is checked where it can be, when a record is written
# (`reads`): the replay's against the sources the loader gave for K's binary
# (v3/bin/emit/t0/sources), the build's and the toolchain check's against those of every root
# of the inventory (`v3/build.sh --list`), the byte-tie gate's by its script naming nothing of
# the compile step and no source outside it and the search's importing from it. A list that
# is not there is a refusal. What is not in the repository is pinned from inside it: Lean's
# toolchain and the exporter by v3/export.sh, the replay's verdict by v3/t0_expected.txt.
# THE THIRD STAMP is not a list of what its pass reads — a run asked to find reads every
# claim, library and kit, as a replay does — but of what can lose a proof of ANY program
# with no kept proof going stale: a build replays the proofs kept beside a claim (docs/LAW.md
# §6, 62), so a change of the walk, of its prover or of the toolchain under them shows in no
# replay, and this pass is what runs for it. A claim or a library that changed fails in the
# replay where a kept proof no longer fits, and is filled by whoever changed it. Left out, and
# said in docs/OPEN.md §3: the kit of ONE program, a change of which stales nothing and can
# leave a tie of that program unfound until its claim is filled whole. When a record of the
# pass is written each file of the list must be in the commit (`reads`): one renamed or moved
# would leave the stamp, and a change of it would then run no find.
# A stamp is a fingerprint that picks a record's line and nothing more: the record names the
# job, whose log holds the pass.
#
# THE RECORDS. v3/.cache/ci/NAME.record for NAME one of `replay`, `native`, `suite_tie` — the
# job that writes it —, a line a pass: `PASS STAMP pipeline=… job=… commit=… at=…`, the newest
# last, the last 32 of each pass kept. The runner's cache carries each under a key of its own
# (.gitlab-ci.yml), so that a job writes one file and no other job's cache takes its place; a
# job that only reads another's has that key to read. A record that is lost costs one run of
# the pass: two jobs of one kind that end side by side each write the file they started with
# and their own lines, and the one that ends first loses its lines.
#
# THE TOOLCHAIN KEPT. v3/.cache/toolchain/: one archive of what a later pipeline needs of a
# build — the binaries of the inventory, their stamps, the shim, each emit's lists (sources,
# root, extra, engine) and the kept checks (v3/bin/kept) — and beside it the `toolchain` stamp
# it was built under. `--toolchain use` puts it in v3/bin only where that stamp is this
# commit's and the pass `toolchain` is on record for it: the binaries are then those a named
# job built on the bootstrap and tied, on these files. `v3/build.sh` still holds each binary to
# its own stamp, so a kept binary that is not of these sources is built again. One toolchain
# is kept, the last one built.
#
# THE REPLAY'S RECORD KEPT. v3/t0_full.sh writes, when the full replay passed, a record
# beside the export (init.ndjson.replayed): K accepted every declaration of the export of
# these bytes. Where it stands, a load that checks takes a theorem of Init by its statement
# and does not check its proof again (docs/KERNEL.md, "How Init gets in"). Each gate job
# builds its own export, so the `replay` job keeps that record (v3/.cache/ci/init.replayed,
# in the cache of its own record, with the job that wrote it named on a last line), and a
# suite job puts it beside the export it built — where the record names that export's and
# that oracle's byte counts and sha256, and nowhere else. So what ties the export a suite
# read to the export the replay passed on is those four figures, compared here and once
# more by kernel/test/init_index.sh; the loads of a job that has no such record, or one of
# other bytes, check every proof, and the job's log says which it was. The record is of an
# EXPORT, not of a commit: a pipeline that changes K runs the replay itself, beside its
# suites, and is green only if that passes — the suites of that pipeline went by an
# earlier replay's record. The `replay` job steps aside only where a record is kept, so a
# lost one costs one replay. The check of the toolchain's own sources takes no theorem so
# (kernel/test/toolchain_check.sh, --init-whole), and a run that is not a push's uses no
# record: every load of it checks every proof.
#
# The answer of --stands, of `--toolchain use` and of `--replayed use` is "no" whenever it
# cannot be had: not a push pipeline (a manual, API or scheduled run — `glab ci run -b main`
# is how every pass is forced); no stamp (git or a compiler does not answer); no record, or
# none with this stamp.
# And the caller's line is
#   if bin/ci_record.sh --stands PASS…; then …; fi
# so a script that is missing or broken is a "no" as well: nothing here can stop a pass from
# running, only let it step aside. Nothing is written outside a CI job.
set -u
KEEP=32

# pass_of PASS — "CLASS RECORD" (THE PASSES); 1 when PASS names none
pass_of() {
  case $1 in
    replay)          echo "toolchain replay";;
    toolchain)       echo "toolchain native";;
    toolchain_check) echo "toolchain native";;
    native_tie)      echo "toolchain native";;
    claims)          echo "tree native";;
    finds)           echo "prover native";;
    suites)          echo "tree suite_tie";;
    *) return 1;;
  esac
}

# the files of v3/compile/ in the `prover` stamp (THE STAMPS, the third)
PROVER="walk.shard keys.shard pieces.shard judge.shard outline.shard file_walk.shard stop_walk.shard claim_build.shard lib_build.shard start_kit.shard lib/own_kit.shard"

# left_out CLASS PATH — 0 when CLASS's stamp leaves the file out (THE STAMPS)
left_out() {
  case $2 in
    *.md) return 0;;
  esac
  if [ "$1" = toolchain ]; then
    case $2 in
      v3/compile/*) return 0;;
    esac
  fi
  if [ "$1" = prover ]; then
    case $2 in
      v3/compile/*)
        case " $PROVER " in
          *" ${2#v3/compile/} "*) return 1;;
        esac
        return 0;;
    esac
  fi
  return 1
}

# tools — the image's compilers, a line each; nothing when one does not answer
tools() {
  local r c
  r=$(rustc --version 2>/dev/null) || return 1
  c=$(cc --version 2>/dev/null | head -1)
  [ -n "$r" ] && [ -n "$c" ] || return 1
  printf '%s\n%s\n' "$r" "$c"
}

# stamp REPO TOOLS CLASS — the stamp of REPO's head commit under the compilers TOOLS; 1 and
# nothing printed when it cannot be had
stamp() {
  local repo=$1 tools=$2 class=$3 list e
  [ -n "$tools" ] || return 1
  case $class in toolchain|tree|prover) ;; *) return 1;; esac
  list=$(mktemp) || return 1
  git -C "$repo" ls-tree -r -z HEAD > "$list" 2>/dev/null && [ -s "$list" ] || { rm -f "$list"; return 1; }
  {
    while IFS= read -r -d '' e; do   # MODE TYPE HASH<tab>PATH
      left_out "$class" "${e#*$'\t'}" || printf '%s\n' "$e"
    done < "$list"
    printf '%s\n%s\n' "$class" "$tools"
  } | sha256sum | cut -c1-16
  rm -f "$list"
}

# stands RECORD PASS STAMP — 0 and the record's line when RECORD holds a pass of PASS for STAMP
stands() {
  local line
  [ -n "$3" ] || { echo "record of $2: no — no stamp (git or a compiler did not answer)"; return 1; }
  [ -s "$1" ] || { echo "record of $2: no — no record here (stamp $3)"; return 1; }
  line=$(grep -m 1 "^$2 $3 " "$1") || { echo "record of $2: no — no pass on these files on record (stamp $3)"; return 1; }
  echo "record of $2: yes — it passed on these files: $line"
}

# reads_emit REPO CLASS NAME — 0 when the sources of NAME's emit are all in CLASS's stamp; 1
# when one is left out or the list is not there
reads_emit() {
  local repo=$1 class=$2 dir=$1/v3/bin/emit/$3 root m f bad=0 n=0
  [ -s "$dir/sources" ] || { echo "record: no list of the sources of $3 ($dir/sources): what it read cannot be checked"; return 1; }
  root=$(cat "$dir/root" 2>/dev/null || echo v3)
  while read -r m f _; do
    n=$((n+1))
    if left_out "$class" "$root/$f"; then echo "record: the build of $3 read $root/$f, which the stamp leaves out (bin/ci_record.sh, left_out)"; bad=1; fi
  done < "$dir/sources"
  [ "$bad" = 0 ] && [ "$n" -gt 0 ]
}

# reads_roots REPO CLASS NAMES — reads_emit for every root named (one a line); 1 on none
reads_roots() {
  local repo=$1 class=$2 n=0 bad=0 name
  while read -r name _; do
    [ -n "$name" ] || continue
    n=$((n+1)); reads_emit "$repo" "$class" "$name" || bad=1
  done <<< "$3"
  [ "$bad" = 0 ] && [ "$n" -gt 0 ]
}

# reads_tie REPO — 0 when the byte-tie gate can read nothing of the compile step: its script
# names no path of it or of the search's tests, and no source outside the two imports from it
reads_tie() {
  local repo=$1 t=$1/v3/kernel/test/native_tie_test.sh hit
  [ -s "$t" ] || { echo "record: no byte-tie script ($t): what it reads cannot be checked"; return 1; }
  if grep -q 'v3/compile\|compile/\|v3/search' "$t"; then echo "record: the byte-tie gate's script names the compile step or the search (bin/ci_record.sh, reads_tie)"; return 1; fi
  hit=$(git -C "$repo" grep -l '(import "[^"]*compile/' -- 'v3/*.shard' ':!v3/compile' ':!v3/search' 2>/dev/null | head -3)
  [ -z "$hit" ] || { echo "record: a source outside the compile step imports from it: $hit (bin/ci_record.sh, reads_tie)"; return 1; }
}

# reads_prover REPO — 0 when every file of the `prover` stamp's list is in REPO's head commit
reads_prover() {
  local f bad=0
  for f in $PROVER; do
    git -C "$1" cat-file -e "HEAD:v3/compile/$f" 2>/dev/null \
      || { echo "record: v3/compile/$f, a file of the prover's stamp, is not in the commit (bin/ci_record.sh, PROVER)"; bad=1; }
  done
  [ "$bad" = 0 ]
}

# reads REPO PASS — the check of what PASS read against its stamp (THE STAMPS); 0 when it holds
reads() {
  case $2 in
    replay) reads_emit "$1" toolchain t0;;
    toolchain|toolchain_check) reads_roots "$1" toolchain "$("$1/v3/build.sh" --list 2>/dev/null)";;
    native_tie) reads_tie "$1";;
    claims|suites) return 0;;
    finds) reads_prover "$1";;
    *) return 1;;
  esac
}

# passed RECORD PASS STAMP WHO — the pass's line written last, the newest KEEP of each pass kept
passed() {
  local tmp
  mkdir -p "$(dirname "$1")" && tmp=$(mktemp "$1.XXXXXX") || return 1
  { grep -v "^$2 $3 " "$1" 2>/dev/null; echo "$2 $3 $4"; } \
    | tac | awk -v k="$KEEP" '{ c[$1]++; if (c[$1] <= k) print }' | tac > "$tmp" && mv "$tmp" "$1"
}

# kept_files REPO NAMES — the paths under REPO that a later pipeline needs of a build
kept_files() {
  local name f
  while read -r name _; do
    [ -n "$name" ] || continue
    for f in "v3/bin/$name" "v3/bin/$name.stamp" "v3/bin/emit/$name/sources" "v3/bin/emit/$name/root" "v3/bin/emit/$name/extra" "v3/bin/emit/$name/engine"; do
      [ -e "$1/$f" ] && echo "$f"
    done
  done <<< "$2"
  for f in v3/bin/eval v3/bin/kept; do [ -e "$1/$f" ] && echo "$f"; done
  return 0
}

# toolchain_keep REPO DIR STAMP NAMES — the archive and its stamp written under DIR; 1 when a
# binary of the inventory is missing
toolchain_keep() {
  local repo=$1 dir=$2 st=$3 names=$4 name list
  [ -n "$st" ] || return 1
  while read -r name _; do
    [ -n "$name" ] || continue
    [ -x "$repo/v3/bin/$name" ] && [ -s "$repo/v3/bin/$name.stamp" ] || { echo "toolchain kept: no — v3/bin/$name is not built"; return 1; }
  done <<< "$names"
  list=$(mktemp) || return 1
  kept_files "$repo" "$names" > "$list"
  mkdir -p "$dir" && rm -f "$dir/stamp" \
    && tar -C "$repo" -cf "$dir/toolchain.tar.part" -T "$list" && mv "$dir/toolchain.tar.part" "$dir/toolchain.tar" \
    && echo "$st" > "$dir/stamp"
  local rc=$?; rm -f "$list"; return $rc
}

# toolchain_use REPO DIR STAMP — the archive under DIR put in REPO when it is of STAMP
toolchain_use() {
  [ -n "$3" ] || { echo "toolchain kept: no — no stamp"; return 1; }
  [ -s "$2/stamp" ] && [ -s "$2/toolchain.tar" ] || { echo "toolchain kept: no — none here (stamp $3)"; return 1; }
  [ "$(cat "$2/stamp")" = "$3" ] || { echo "toolchain kept: no — the one here is of other files ($(cat "$2/stamp"), this commit $3)"; return 1; }
  tar -C "$1" -xf "$2/toolchain.tar" || { echo "toolchain kept: no — the archive does not open"; return 1; }
  echo "toolchain kept: yes — of these files (stamp $3)"
}

# replayed_keep EXPORTDIR KEPT WHO — the replay's record beside the export kept at KEPT, the
# job that keeps it named on a last line; 1 and nothing kept when there is none
replayed_keep() {
  local rec=$1/init.ndjson.replayed
  [ -s "$rec" ] && [ "$(head -1 "$rec")" = "shard init replay 1" ] || { echo "the replay's record kept: no — none beside the export ($rec; v3/t0_full.sh writes it when the full replay passed)"; return 1; }
  mkdir -p "$(dirname "$2")" && { grep -v '^kept ' "$rec"; echo "kept $3"; } > "$2.part" && mv "$2.part" "$2"
}

# replayed_names REC EXPORTDIR — 0 when REC names the bytes of the export and of the oracle
# under EXPORTDIR: the count and the sha256 of each
replayed_names() {
  local e a
  [ -s "$2/init.ndjson" ] && [ -s "$2/init.axioms" ] || return 1
  e="export $(wc -c < "$2/init.ndjson") $(sha256sum < "$2/init.ndjson" | cut -d' ' -f1)"
  a="axioms $(wc -c < "$2/init.axioms") $(sha256sum < "$2/init.axioms" | cut -d' ' -f1)"
  grep -qxF "$e" "$1" && grep -qxF "$a" "$1"
}

# replayed_use KEPT EXPORTDIR — the record kept put beside the export where it names that
# export's bytes; 1, a line that says why, and nothing put otherwise
replayed_use() {
  local no="the replay's record: no —" then="every load of this job checks Init's proofs"
  [ -s "$1" ] || { echo "$no none is kept: $then"; return 1; }
  [ "$(head -1 "$1")" = "shard init replay 1" ] || { echo "$no what is kept is not one: $then"; return 1; }
  replayed_names "$1" "$2" || { echo "$no the one kept names other bytes than this job's export and oracle: $then"; return 1; }
  cp "$1" "$2/init.ndjson.replayed.part" && mv "$2/init.ndjson.replayed.part" "$2/init.ndjson.replayed" || { echo "$no it could not be put beside the export: $then"; return 1; }
  echo "the replay's record: yes — it names this job's export and oracle, and stands beside them: a load that checks takes Init's theorems by statement ($(grep -m 1 '^kept ' "$1" || grep -m 1 '^by ' "$1"))"
}

self_test() {
  local d fails=0 n=0 s0 s t0 t p0 p rec i names
  d=$(mktemp -d) || return 1
  g() { git -C "$d" -c user.name=ci -c user.email=ci@invalid -c commit.gpgsign=false "$@" > /dev/null 2>&1; }
  commit() { g add -A; g commit -q -m c; }
  st() { stamp "$d" "${1:-rustc 1 / cc 1}" toolchain; }
  ts() { stamp "$d" "${1:-rustc 1 / cc 1}" tree; }
  pv() { stamp "$d" "${1:-rustc 1 / cc 1}" prover; }
  expect() {   # WANT LABEL COMMAND… — WANT 0 (the command succeeds) or 1
    local want=$1 label=$2 got=0; shift 2
    n=$((n+1))
    "$@" > /dev/null 2>&1 || got=1
    [ "$got" = "$want" ] || { echo "ci_record self-test: FAIL: $label (want $want, got $got)"; fails=$((fails+1)); }
  }
  same() { [ -n "$1" ] && [ "$1" = "$2" ]; }
  differ() { [ -n "$1" ] && [ -n "$2" ] && [ "$1" != "$2" ]; }
  g init -q; mkdir -p "$d/docs" "$d/v3/compile/x86" "$d/v3/kernel/test" "$d/v3/bin/emit/t0" "$d/v3/bin/emit/load" "$d/v3/search"
  echo k > "$d/v3/kernel/k.shard"; echo w > "$d/v3/compile/walk.shard"; echo r > "$d/README.md"
  echo b > "$d/v3/build.sh"; echo n > "$d/docs/N.md"; echo bin > "$d/.gitignore"
  echo 'load v3/kernel/k.shard' > "$d/v3/kernel/test/native_tie_test.sh"; commit
  s0=$(st); t0=$(ts); p0=$(pv)
  expect 0 "a stamp of sixteen hex digits" grep -qxE '[0-9a-f]{16}' <<< "$s0"
  expect 0 "the two older stamps are what they were before there was a third" same "$s0 $t0" "a76112ddce8fbeaa e25fb7435d43425e"
  expect 0 "the prover's stamp is neither" differ "$p0" "$s0"
  expect 0 "nor the tree's" differ "$p0" "$t0"
  expect 0 "the same commit, the same stamp" same "$s0" "$(st)"
  expect 0 "the two stamps of one commit differ" differ "$s0" "$t0"
  expect 1 "a stamp of no class" stamp "$d" 'rustc 1 / cc 1' other
  echo r2 >> "$d/README.md"; echo n2 >> "$d/docs/N.md"; commit
  expect 0 "documents changed: the same toolchain stamp" same "$s0" "$(st)"
  expect 0 "documents changed: the same tree stamp" same "$t0" "$(ts)"
  expect 0 "documents changed: the same prover stamp" same "$p0" "$(pv)"
  mkdir -p "$d/v3/compile/examples/p" "$d/v3/compile/lib"
  echo c > "$d/v3/compile/examples/p/p_claim.shard"; echo b > "$d/v3/compile/examples/p/p_build.shard"; echo l > "$d/v3/compile/lib/rep.shard"; commit
  expect 0 "a claim, one program's kit and a library changed: the same prover stamp" same "$p0" "$(pv)"
  expect 1 "files of the prover's list are not in the commit: no record of a find" reads_prover "$d"
  for i in $PROVER; do [ -e "$d/v3/compile/$i" ] || echo x > "$d/v3/compile/$i"; done; commit; p=$(pv)
  expect 0 "the list's files added: another prover stamp" differ "$p0" "$p"
  expect 0 "every file of the prover's list is in the commit" reads_prover "$d"
  p0=$p; echo o2 >> "$d/v3/compile/lib/own_kit.shard"; commit; p=$(pv)
  expect 0 "a kit every program shares changed: another prover stamp" differ "$p0" "$p"
  p0=$p
  echo w2 >> "$d/v3/compile/walk.shard"; echo e > "$d/v3/compile/x86/e.shard"; commit
  expect 0 "the compile step changed: the same toolchain stamp" same "$s0" "$(st)"
  expect 0 "the compile step changed: another tree stamp" differ "$t0" "$(ts)"
  expect 0 "the walk changed: another prover stamp" differ "$p0" "$(pv)"
  p0=$(pv)
  expect 0 "another compiler: another stamp" differ "$s0" "$(st 'rustc 2 / cc 1')"
  expect 1 "no compiler: no stamp" stamp "$d" '' toolchain
  echo k2 >> "$d/v3/kernel/k.shard"; commit; s=$(st)
  expect 0 "a kernel file changed: another stamp" differ "$s0" "$s"
  expect 0 "a kernel file changed: another prover stamp" differ "$p0" "$(pv)"
  s0=$s; chmod +x "$d/v3/build.sh"; commit; s=$(st)
  expect 0 "a file's mode changed: another stamp" differ "$s0" "$s"
  s0=$s; echo t > "$d/v3/compiler.shard"; commit; s=$(st)
  expect 0 "a new file beside v3/compile/: another stamp" differ "$s0" "$s"
  s0=$s; g mv README.md README.txt; commit; s=$(st)
  expect 0 "a document renamed to another kind: another stamp" differ "$s0" "$s"
  s0=$s; g mv v3/compile/walk.shard v3/kernel/walk.shard; commit; s=$(st)
  expect 0 "a file moved out of the compile step: another stamp" differ "$s0" "$s"
  expect 1 "the walk moved out of the compile step: no record of a find" reads_prover "$d"
  expect 1 "no repository there: no stamp" stamp "$d/none" 'rustc 1 / cc 1' toolchain
  rec=$d/v3/.cache/ci/native.record
  expect 1 "no record" stands "$rec" toolchain "$s"
  expect 0 "a pass written" passed "$rec" toolchain "$s" "job=1"
  expect 0 "the pass on record" stands "$rec" toolchain "$s"
  expect 1 "another pass of the same stamp is not on record" stands "$rec" toolchain_check "$s"
  expect 1 "another stamp is not on record" stands "$rec" toolchain "$s0"
  expect 1 "a stamp that another begins with is not on record" stands "$rec" toolchain "${s:0:8}"
  expect 1 "a pass whose name another begins with is not on record" stands "$rec" tool "$s"
  expect 1 "no stamp is not on record" stands "$rec" toolchain ""
  for i in $(seq 1 40); do passed "$rec" toolchain "$(printf '%016d' "$i")" "job=$i"; done
  passed "$rec" claims "$s" "job=c"
  expect 0 "the record keeps the newest $KEEP lines of a pass" [ "$(grep -c '^toolchain ' "$rec")" = "$KEEP" ]
  expect 0 "the newest pass on record" stands "$rec" toolchain 0000000000000040
  expect 1 "a pass older than the record keeps" stands "$rec" toolchain "$s"
  expect 0 "another pass's line is kept beside them" stands "$rec" claims "$s"
  passed "$rec" toolchain 0000000000000020 "job=again"
  expect 0 "a stamp written again has one line, the last" [ "$(grep -c '^toolchain 0000000000000020 ' "$rec")$(tail -1 "$rec")" = "1toolchain 0000000000000020 job=again" ]
  expect 0 "each pass has its class and its record" [ "$(pass_of replay)$(pass_of toolchain)$(pass_of claims)$(pass_of suites)" = "toolchain replaytoolchain nativetree nativetree suite_tie" ]
  expect 0 "the find's pass has the prover's class and the native job's record" [ "$(pass_of finds)" = "prover native" ]
  expect 1 "a name that is no pass" pass_of build
  expect 1 "no list of the build's sources" reads_emit "$d" toolchain t0
  printf 'kernel.k kernel/k.shard 1\nkernel.walk kernel/walk.shard 2\n' > "$d/v3/bin/emit/t0/sources"
  expect 0 "the build read files of the stamp" reads_emit "$d" toolchain t0
  printf 'kernel.k kernel/k.shard 1\ncompile.x86.e compile/x86/e.shard 2\n' > "$d/v3/bin/emit/t0/sources"
  expect 1 "the build read a file the toolchain stamp leaves out" reads_emit "$d" toolchain t0
  expect 0 "the same file is in the tree stamp" reads_emit "$d" tree t0
  names=$'t0 v3/kernel/t0.shard\nload v3/tools/load.shard'
  printf 'kernel.k kernel/k.shard 1\n' > "$d/v3/bin/emit/t0/sources"
  expect 1 "a root of the inventory with no list" reads_roots "$d" toolchain "$names"
  printf 'kernel.k kernel/k.shard 1\n' > "$d/v3/bin/emit/load/sources"
  expect 0 "every root read files of the stamp" reads_roots "$d" toolchain "$names"
  expect 1 "no root named" reads_roots "$d" toolchain ""
  expect 0 "the byte-tie gate names nothing of the compile step" reads_tie "$d"
  echo '(import "../compile/x86/e.shard")' > "$d/v3/search/f.shard"; commit
  expect 0 "the search may import from the compile step" reads_tie "$d"
  echo '(import "../compile/x86/e.shard")' > "$d/v3/kernel/u.shard"; commit
  expect 1 "a source outside the two imports from the compile step" reads_tie "$d"
  g rm -q v3/kernel/u.shard; commit
  echo 'load v3/compile/x86/e.shard' >> "$d/v3/kernel/test/native_tie_test.sh"; commit
  expect 1 "the byte-tie gate's script names the compile step" reads_tie "$d"
  # the toolchain kept
  expect 1 "a binary of the inventory is missing: nothing kept" toolchain_keep "$d" "$d/v3/.cache/toolchain" "$s" "$names"
  for i in t0 load; do echo "bin $i" > "$d/v3/bin/$i"; chmod +x "$d/v3/bin/$i"; echo "st $i" > "$d/v3/bin/$i.stamp"; done
  mkdir -p "$d/v3/bin/kept/a"; echo rec > "$d/v3/bin/kept/a/r"; echo shim > "$d/v3/bin/eval"; echo big > "$d/v3/bin/emit/t0/main.c"
  expect 0 "the toolchain kept" toolchain_keep "$d" "$d/v3/.cache/toolchain" "$s" "$names"
  expect 0 "the archive leaves the C text out" [ -z "$(tar -tf "$d/v3/.cache/toolchain/toolchain.tar" | grep 'main\.c')" ]
  rm -rf "$d/v3/bin"
  expect 1 "a kept toolchain of other files is not used" toolchain_use "$d" "$d/v3/.cache/toolchain" "$s0"
  expect 1 "no stamp: not used" toolchain_use "$d" "$d/v3/.cache/toolchain" ""
  expect 1 "none kept: not used" toolchain_use "$d" "$d/none" "$s"
  expect 0 "the kept toolchain of these files is used" toolchain_use "$d" "$d/v3/.cache/toolchain" "$s"
  expect 0 "its binaries, stamps, lists and kept checks stand again" [ "$(cat "$d/v3/bin/t0" "$d/v3/bin/load.stamp" "$d/v3/bin/emit/t0/sources" "$d/v3/bin/kept/a/r" "$d/v3/bin/eval" 2>/dev/null | tr '\n' ' ')" = "bin t0 st load kernel.k kernel/k.shard 1 rec shim " ]
  expect 0 "a kept binary is executable" [ -x "$d/v3/bin/load" ]
  # the replay's record kept
  local x=$d/exp k=$d/v3/.cache/ci/init.replayed
  mkdir -p "$x" "$d/exp2"; echo export > "$x/init.ndjson"; echo oracle > "$x/init.axioms"
  expect 1 "no record beside the export: none kept" replayed_keep "$x" "$k" "job=1"
  expect 1 "none kept: none put" replayed_use "$k" "$x"
  r() { printf '%s\n' "$1" "export $(wc -c < "$x/init.ndjson") $(sha256sum < "$x/init.ndjson" | cut -d' ' -f1)" "axioms $(wc -c < "$x/init.axioms") $(sha256sum < "$x/init.axioms" | cut -d' ' -f1)" "by c d"; }
  r "shard init replay 2" > "$x/init.ndjson.replayed"
  expect 1 "a file with another first line is not kept" replayed_keep "$x" "$k" "job=1"
  r "shard init replay 1" > "$x/init.ndjson.replayed"
  expect 0 "the replay's record kept" replayed_keep "$x" "$k" "job=1"
  expect 0 "the kept record names the job that kept it, last" [ "$(tail -1 "$k")" = "kept job=1" ]
  mkdir -p "$k.dir"; cp "$k" "$k.dir/init.ndjson.replayed"
  expect 0 "a kept record kept again names the last job alone" [ "$(replayed_keep "$k.dir" "$k" "job=2"; grep -c '^kept ' "$k")$(tail -1 "$k")" = "1kept job=2" ]
  cp "$x/init.ndjson" "$x/init.axioms" "$d/exp2/"
  expect 0 "the kept record put beside another build of the same export" replayed_use "$k" "$d/exp2"
  expect 0 "what stands there is the kept record" cmp -s "$k" "$d/exp2/init.ndjson.replayed"
  rm -f "$d/exp2/init.ndjson.replayed"; echo Export > "$d/exp2/init.ndjson"
  expect 1 "an export of the same size and other bytes: none put" replayed_use "$k" "$d/exp2"
  expect 1 "and none stands there" [ -e "$d/exp2/init.ndjson.replayed" ]
  cp "$x/init.ndjson" "$d/exp2/init.ndjson"; echo oracle2 > "$d/exp2/init.axioms"
  expect 1 "another oracle: none put" replayed_use "$k" "$d/exp2"
  cp "$x/init.axioms" "$d/exp2/init.axioms"; sed -i '1s/1$/2/' "$k"
  expect 1 "what is kept has another first line: none put" replayed_use "$k" "$d/exp2"
  rm -f "$d/exp2/init.axioms"; sed -i '1s/2$/1/' "$k"
  expect 1 "no oracle beside the export: none put" replayed_use "$k" "$d/exp2"
  rm -rf "$d"
  echo "ci_record self-test: $n cases, $fails failed"
  return "$fails"
}

case ${1:-} in
  --self-test) self_test; exit $?;;
  --stamp|--stands|--passed|--toolchain|--replayed) ;;
  *) echo "bin/ci_record.sh --stands PASS… | --passed PASS… | --stamp CLASS | --toolchain use|keep | --replayed keep|use|stands | --self-test"; exit 2;;
esac
cd "$(dirname "$0")/.."
T=$(tools) || T=""
who() { echo "pipeline=${CI_PIPELINE_ID:-none} job=${CI_JOB_ID:-none} commit=$(git rev-parse --short=12 HEAD 2>/dev/null) at=$(date -u +%Y-%m-%dT%H:%MZ)"; }
push_pipeline() {
  [ "${CI_PIPELINE_SOURCE:-}" = push ] || { echo "$1: no — not a push pipeline (source: ${CI_PIPELINE_SOURCE:-none})"; return 1; }
}
case $1 in
  --stamp) S=$(stamp . "$T" "${2:-}") || exit 1; echo "$S";;
  --stands)
    shift; [ $# -gt 0 ] || { echo "bin/ci_record.sh --stands PASS…"; exit 1; }
    for p in "$@"; do
      cr=$(pass_of "$p") || { echo "bin/ci_record.sh: no pass \`$p\`"; exit 1; }
      push_pipeline "record of $p" || exit 1
      S=$(stamp . "$T" "${cr% *}") || S=""
      stands "v3/.cache/ci/${cr#* }.record" "$p" "$S" || exit 1
    done;;
  --passed)
    shift; bad=0
    [ -n "${CI_JOB_ID:-}" ] || { echo "record: nothing written — not a CI job"; exit 0; }
    for p in "$@"; do
      cr=$(pass_of "$p") || { echo "bin/ci_record.sh: no pass \`$p\`"; bad=$((bad+1)); continue; }
      reads . "$p" || { echo "record of $p: nothing written"; bad=$((bad+1)); continue; }
      S=$(stamp . "$T" "${cr% *}") || { echo "record of $p: nothing written — no stamp (git or a compiler did not answer)"; continue; }
      rec=v3/.cache/ci/${cr#* }.record
      if passed "$rec" "$p" "$S" "$(who)"; then echo "record of $p: written — $(grep -m 1 "^$p $S " "$rec")"
      else echo "record of $p: nothing written — $rec could not be written"; fi
    done
    exit "$bad";;
  --toolchain)
    S=$(stamp . "$T" toolchain) || S=""
    case ${2:-} in
      use)
        push_pipeline "toolchain kept" || exit 1
        stands v3/.cache/ci/native.record toolchain "$S" || exit 1
        toolchain_use . v3/.cache/toolchain "$S";;
      keep)
        [ -n "${CI_JOB_ID:-}" ] || { echo "toolchain kept: nothing written — not a CI job"; exit 0; }
        if toolchain_keep . v3/.cache/toolchain "$S" "$(v3/build.sh --list 2>/dev/null)"; then
          echo "toolchain kept: written — stamp $S, $(du -sh v3/.cache/toolchain/toolchain.tar 2>/dev/null | cut -f1)"
        else echo "toolchain kept: nothing written"; fi;;
      *) echo "bin/ci_record.sh --toolchain use|keep"; exit 2;;
    esac;;
  --replayed)
    X=${V3_EXPORT_DIR:-.shard-cache/v3-export}; KEPT=v3/.cache/ci/init.replayed
    case ${2:-} in
      keep)
        [ -n "${CI_JOB_ID:-}" ] || { echo "the replay's record kept: nothing written — not a CI job"; exit 0; }
        if replayed_keep "$X" "$KEPT" "$(who)"; then echo "the replay's record kept: written —"; sed 's/^/   /' "$KEPT"
        else echo "the replay's record kept: nothing written"; exit 1; fi;;
      use)
        if push_pipeline "the replay's record"; then replayed_use "$KEPT" "$X"
        else echo "the replay's record: every load of this run checks Init's proofs"; fi
        exit 0;;
      stands)
        if [ -s "$KEPT" ] && [ "$(head -1 "$KEPT")" = "shard init replay 1" ]; then echo "the replay's record kept: yes — $(grep -m 1 '^kept ' "$KEPT")"
        else echo "the replay's record kept: no — none here: the replay runs and writes one"; exit 1; fi;;
      *) echo "bin/ci_record.sh --replayed keep|use|stands"; exit 2;;
    esac;;
esac
