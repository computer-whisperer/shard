# v3/compile/test/held.sh — for the compile step's library tests, which source it (not an
# entrypoint). `held NAME FILE`: a theorem of a library, by a load's records in FILE — it is
# accepted, and beyond Lean's three axioms it rests on THE KERNEL'S VIEW ALONE (v3/os/world:
# the names os.world.…, as axioms and as parameters), and on the laws of a library's view
# where VIEW_LAWS names them. What the kernel's view is worth is its directory's check
# against the model (v3/kernel/test/x86_write_test.sh); that a program's theorems are left on
# no parameter is the link's, held where a program's build runs (claim_build.sh).
held() {
  local t=$1 f=$2 l names other a
  local allowed=(-e propext -e Quot.sound -e Classical.choice)
  for a in ${VIEW_LAWS:-}; do allowed+=(-e "$a"); done
  l=$(grep "^ACCEPT $t " "$f")
  checks=$((checks+1)); [ -n "$l" ] || { bad "$t is not accepted"; return; }
  names=$(echo "$l" | sed -E 's/.* axioms=([^ ]*) params=([^ ]*).*/\1,\2/')
  other=$(echo "$names" | tr ',' '\n' | grep -v '^os\.world\.' | grep -v -x "${allowed[@]}" | tr '\n' ' ')
  checks=$((checks+1)); [ -z "${other// /}" ] || bad "$t rests on $other"
}
