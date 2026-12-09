#!/usr/bin/env bash
# bin/ci_replay_record.sh — has the Init replay passed on these very files before?
#
# The replay (.gitlab-ci.yml, `replay`: v3/t0_full.sh) is one process of three quarters of an
# hour on the runner, and most pushes change nothing it reads. So a replay that passes leaves
# a record — the stamp of what it read, and the job that ran it — and a later `replay` job
# whose files have the same stamp steps aside and names that job.
#
#   bin/ci_replay_record.sh --stands      exit 0: the record holds a pass for the stamp of this
#                                         commit — its line is printed and the job steps aside;
#                                         exit 1: anything else, and every doubt
#   bin/ci_replay_record.sh --passed      the job's last line, reached only when the replay
#                                         passed: the stamp written into the record; exit 1,
#                                         and nothing written, when the build of K read a file
#                                         the stamp leaves out (THE STAMP, below)
#   bin/ci_replay_record.sh --stamp       the stamp, printed
#   bin/ci_replay_record.sh --self-test   the cases at the foot of this file on a scratch
#                                         repository (the host job runs it); exit = the cases
#                                         that failed
#
# THE STAMP. sha256 over every file of the commit as git names it — mode, content hash, path
# (`git ls-tree -r HEAD`) — and over the image's compilers (`rustc --version`, the first line
# of `cc --version`: the image is `rust:latest` and moves). A file is in the stamp unless
# `left_out` names it, and it names two kinds:
#   *.md          no gate reads one (bin/ci_docs_only.sh)
#   v3/compile/   the compile step, a client of the toolchain: nothing the replay runs — the
#                 Rust evaluator, the loader, K, the export's scripts — imports from it
# So a new file, and a new directory, is read as something the replay may read until it is
# named here. What makes the second line sound is checked where it can be: `--passed` reads
# the list of sources the loader gave for K's binary (v3/bin/emit/t0/sources, v3/build.sh) and
# refuses when one of them is left out of the stamp, or when there is no list to read. What is
# not in the repository is pinned from inside it: Lean's toolchain and the exporter by
# v3/export.sh, the verdict by v3/t0_expected.txt.
#
# THE RECORD. v3/.cache/replay.record, a line a stamp — `STAMP pipeline=… job=… commit=… at=…`,
# the newest last, the last 32 kept — carried from job to job by the runner's cache under a
# key of its own (.gitlab-ci.yml). A record that is lost costs one replay: two `replay` jobs
# that end side by side each write the file they started with and their own line, and the one
# that ends first loses its line.
#
# The answer of --stands is "no" whenever it cannot be had: not a push pipeline (a manual, API
# or scheduled run — `glab ci run -b main` is how a replay is forced); no stamp (git or a
# compiler does not answer); no record, or none with this stamp. And the caller's line is
#   if bin/ci_replay_record.sh --stands; then …; exit 0; fi
# so a script that is missing or broken is a "no" as well: nothing here can stop the replay
# from running, only let it step aside.
set -u
KEEP=32

# left_out PATH — 0 when the stamp leaves the file out (THE STAMP)
left_out() {
  case $1 in
    *.md) return 0;;
    v3/compile/*) return 0;;
  esac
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

# stamp REPO TOOLS — the stamp of REPO's head commit under the compilers TOOLS; 1 and nothing
# printed when it cannot be had
stamp() {
  local repo=$1 tools=$2 list e
  [ -n "$tools" ] || return 1
  list=$(mktemp) || return 1
  git -C "$repo" ls-tree -r -z HEAD > "$list" 2>/dev/null && [ -s "$list" ] || { rm -f "$list"; return 1; }
  {
    while IFS= read -r -d '' e; do   # MODE TYPE HASH<tab>PATH
      left_out "${e#*$'\t'}" || printf '%s\n' "$e"
    done < "$list"
    printf '%s\n' "$tools"
  } | sha256sum | cut -c1-16
  rm -f "$list"
}

# stands RECORD STAMP — 0 and the record's line when RECORD holds a pass for STAMP
stands() {
  local line
  [ -n "$2" ] || { echo "replay record: no — no stamp (git or a compiler did not answer)"; return 1; }
  [ -s "$1" ] || { echo "replay record: no — no record here (stamp $2)"; return 1; }
  line=$(grep -m 1 "^$2 " "$1") || { echo "replay record: no — no replay of these files on record (stamp $2)"; return 1; }
  echo "replay record: yes — the replay passed on these files: $line"
}

# reads_ok REPO NAME — 0 when the sources of NAME's emit are all in the stamp; 1 when one is
# left out or the list is not there
reads_ok() {
  local repo=$1 dir=$1/v3/bin/emit/$2 root m f bad=0 n=0
  [ -s "$dir/sources" ] || { echo "replay record: no list of the sources of $2 ($dir/sources): what the build read cannot be checked"; return 1; }
  root=$(cat "$dir/root" 2>/dev/null || echo v3)
  while read -r m f _; do
    n=$((n+1))
    if left_out "$root/$f"; then echo "replay record: the build of $2 read $root/$f, which the stamp leaves out (bin/ci_replay_record.sh, left_out)"; bad=1; fi
  done < "$dir/sources"
  [ "$bad" = 0 ] && [ "$n" -gt 0 ]
}

# passed RECORD STAMP WHO — STAMP's line written last, the newest KEEP lines kept
passed() {
  local tmp
  mkdir -p "$(dirname "$1")" && tmp=$(mktemp "$1.XXXXXX") || return 1
  { grep -v "^$2 " "$1" 2>/dev/null | tail -n $((KEEP-1)); echo "$2 $3"; } > "$tmp" && mv "$tmp" "$1"
}

self_test() {
  local d fails=0 n=0 s0 s rec i
  d=$(mktemp -d) || return 1
  g() { git -C "$d" -c user.name=ci -c user.email=ci@invalid -c commit.gpgsign=false "$@" > /dev/null 2>&1; }
  commit() { g add -A; g commit -q -m c; }
  st() { stamp "$d" "${1:-rustc 1 / cc 1}"; }
  expect() {   # WANT LABEL COMMAND… — WANT 0 (the command succeeds) or 1
    local want=$1 label=$2 got=0; shift 2
    n=$((n+1))
    "$@" > /dev/null 2>&1 || got=1
    [ "$got" = "$want" ] || { echo "ci_replay_record self-test: FAIL: $label (want $want, got $got)"; fails=$((fails+1)); }
  }
  same() { [ -n "$1" ] && [ "$1" = "$2" ]; }
  differ() { [ -n "$1" ] && [ -n "$2" ] && [ "$1" != "$2" ]; }
  g init -q; mkdir -p "$d/docs" "$d/v3/compile/x86" "$d/v3/kernel" "$d/v3/bin/emit/t0"
  echo k > "$d/v3/kernel/k.shard"; echo w > "$d/v3/compile/walk.shard"; echo r > "$d/README.md"
  echo b > "$d/v3/build.sh"; echo n > "$d/docs/N.md"; echo bin > "$d/.gitignore"; commit
  s0=$(st)
  expect 0 "a stamp of sixteen hex digits" grep -qxE '[0-9a-f]{16}' <<< "$s0"
  expect 0 "the same commit, the same stamp" same "$s0" "$(st)"
  echo r2 >> "$d/README.md"; echo n2 >> "$d/docs/N.md"; commit
  expect 0 "documents changed: the same stamp" same "$s0" "$(st)"
  echo w2 >> "$d/v3/compile/walk.shard"; echo e > "$d/v3/compile/x86/e.shard"; commit
  expect 0 "the compile step changed: the same stamp" same "$s0" "$(st)"
  expect 0 "another compiler: another stamp" differ "$s0" "$(st 'rustc 2 / cc 1')"
  expect 1 "no compiler: no stamp" stamp "$d" ''
  echo k2 >> "$d/v3/kernel/k.shard"; commit; s=$(st)
  expect 0 "a kernel file changed: another stamp" differ "$s0" "$s"
  s0=$s; chmod +x "$d/v3/build.sh"; commit; s=$(st)
  expect 0 "a file's mode changed: another stamp" differ "$s0" "$s"
  s0=$s; echo t > "$d/v3/compiler.shard"; commit; s=$(st)
  expect 0 "a new file beside v3/compile/: another stamp" differ "$s0" "$s"
  s0=$s; g mv README.md README.txt; commit; s=$(st)
  expect 0 "a document renamed to another kind: another stamp" differ "$s0" "$s"
  s0=$s; g mv v3/compile/walk.shard v3/kernel/walk.shard; commit; s=$(st)
  expect 0 "a file moved out of the compile step: another stamp" differ "$s0" "$s"
  expect 1 "no repository there: no stamp" stamp "$d/none" 'rustc 1 / cc 1'
  rec=$d/v3/.cache/replay.record
  expect 1 "no record" stands "$rec" "$s"
  expect 0 "a pass written" passed "$rec" "$s" "job=1"
  expect 0 "the pass on record" stands "$rec" "$s"
  expect 1 "another stamp is not on record" stands "$rec" "$s0"
  expect 1 "a stamp that another begins with is not on record" stands "$rec" "${s:0:8}"
  expect 1 "no stamp is not on record" stands "$rec" ""
  for i in $(seq 1 40); do passed "$rec" "$(printf '%016d' "$i")" "job=$i"; done
  expect 0 "the record keeps its newest $KEEP lines" [ "$(wc -l < "$rec")" = "$KEEP" ]
  expect 0 "the newest pass on record" stands "$rec" 0000000000000040
  expect 1 "a pass older than the record keeps" stands "$rec" "$s"
  passed "$rec" 0000000000000020 "job=again"
  expect 0 "a stamp written again has one line, the last" [ "$(grep -c '^0000000000000020 ' "$rec")$(tail -1 "$rec")" = "10000000000000020 job=again" ]
  expect 1 "no list of the build's sources" reads_ok "$d" t0
  printf 'kernel.k kernel/k.shard 1\nkernel.walk kernel/walk.shard 2\n' > "$d/v3/bin/emit/t0/sources"
  expect 0 "the build read files of the stamp" reads_ok "$d" t0
  printf 'kernel.k kernel/k.shard 1\ncompile.x86.e compile/x86/e.shard 2\n' > "$d/v3/bin/emit/t0/sources"
  expect 1 "the build read a file the stamp leaves out" reads_ok "$d" t0
  rm -rf "$d"
  echo "ci_replay_record self-test: $n cases, $fails failed"
  return "$fails"
}

case ${1:-} in
  --self-test) self_test; exit $?;;
  --stamp|--stands|--passed) ;;
  *) echo "bin/ci_replay_record.sh --stands | --passed | --stamp | --self-test"; exit 2;;
esac
cd "$(dirname "$0")/.."
REC=v3/.cache/replay.record
S=$(stamp . "$(tools)") || S=""
case $1 in
  --stamp) [ -n "$S" ] || exit 1; echo "$S";;
  --stands)
    [ "${CI_PIPELINE_SOURCE:-}" = push ] \
      || { echo "replay record: no — not a push pipeline (source: ${CI_PIPELINE_SOURCE:-none})"; exit 1; }
    stands "$REC" "$S";;
  --passed)
    reads_ok . t0 || { echo "replay record: nothing written"; exit 1; }
    [ -n "$S" ] || { echo "replay record: nothing written — no stamp (git or a compiler did not answer)"; exit 0; }
    if passed "$REC" "$S" "pipeline=${CI_PIPELINE_ID:-none} job=${CI_JOB_ID:-none} commit=$(git rev-parse --short=12 HEAD 2>/dev/null) at=$(date -u +%Y-%m-%dT%H:%MZ)"; then
      echo "replay record: written — $(tail -1 "$REC")"
    else
      echo "replay record: nothing written — $REC could not be written"
    fi;;
esac
