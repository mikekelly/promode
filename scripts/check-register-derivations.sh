#!/usr/bin/env bash
# Guardrail: the opinion register is an explicit derivation DAG — every row stacks on something
# earlier, and the Foundations block is what everything else stacks on.
#
# WHY: since task 81 (2026-08-22) every row of methodology/docs/opinion-register.md carries a
# `derives-from` field — "what you would have to reject first to reject this row" — so the
# register reads as one argument rather than ~150 rules that each justify themselves in isolation
# (the register's own "The derivation hierarchy" paragraph). An argument rots the same way a
# citation layer does: a row citing a slug that was renamed, a row citing one that appears later
# (the justification then points forward, and a reader going top-down meets the conclusion before
# the premise), a "foundation" nothing actually derives from, or a row quietly added with no field
# at all. None of those is visible by eye once the table is this long, and the prose rule alone is
# what has failed every time this repo turned a rule into a check.
#
# What it enforces (the placement rule in the register's Foundations intro, crystallised):
#   1. every opinion table header carries `derives-from` as its 4th column, and every opinion row
#      (a table row whose id cell carries a backticked slug) has the field;
#   2. M0 is the first opinion row and the only live row whose field is `—`; a retired
#      (struck-through) row carries `—` too and is otherwise ignored;
#   3. every other row lists ≥1 target; each target is the id of a row in this file
#      (`O13`, `F2`, `mk-offer-is-the-thing` — the citation form used corpus-wide), never itself;
#   4. a non-foundation target must appear EARLIER in the file — a foundation (M0 / F<n>) may be
#      cited from anywhere;
#   5. a foundation (`F<n>`) derives only from M0 or an earlier foundation, and every foundation
#      precedes every non-foundation row (the block is at the top, structurally);
#   6. every foundation, and M0, has ≥1 dependant — a foundation nothing derives from is not one.
# Acyclicity follows from 4+5 by construction: every edge points to a strictly earlier row, so the
# file order IS a topological order. No separate cycle search is needed (or possible to trip).
#
# Components rows (AG-/CMD-/DOC-) are instantiations that cite their rows in prose; they carry no
# slug and are outside the DAG by design. Consumer interface: OPINION_REGISTER overrides the file;
# `--report` prints the per-foundation fan-out (what each one grounds, live) after the checks.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${REPO_ROOT:-$(cd "$DIR/.." && pwd)}"
OPINION_REGISTER="${OPINION_REGISTER:-$REPO_ROOT/methodology/docs/opinion-register.md}"
REPORT=0
[ "${1:-}" = "--report" ] && REPORT=1

if [ ! -f "$OPINION_REGISTER" ]; then
  echo "FAIL  register not found: $OPINION_REGISTER"
  exit 1
fi

# One awk pass does the parsing and every check. Escaped pipes (`\|`, used inside a statement
# such as T26's `strict\|dev\|lenient`) are folded to a placeholder first so they don't split a
# cell — the only reason a table row here would ever have a field count other than six.
awk -v report="$REPORT" '
function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
function fail(msg) { print "FAIL  " msg; failed = 1 }
function is_foundation(id) { return (id == "M0" || id ~ /^F[0-9]+$/) }
function show(id) { return (id in slug) ? id " `" slug[id] "`" : id }

/^\|/ {
  line = $0
  gsub(/\\\|/, "\001", line)
  n = split(line, c, "|")
  idcell = trim(c[2])
  # header row of an opinion table: must carry the field as its 4th column
  if (idcell == "id") {
    in_opinion_table = (c[3] ~ /statement/)
    if (in_opinion_table && trim(c[5]) != "derives-from")
      fail("opinion table header at line " NR " has no 4th `derives-from` column")
    next
  }
  if (idcell ~ /^-*$/) next                       # separator row
  if (idcell !~ /`/) next                         # components / non-opinion row
  retired = (idcell ~ /^~~/)
  gsub(/~~/, "", idcell)
  id = idcell; sub(/[ \t].*$/, "", id); gsub(/`/, "", id)
  s = idcell; match(s, /`[^`]*`/); sl = substr(s, RSTART + 1, RLENGTH - 2)
  if (id in pos) { fail("duplicate id " id " at line " NR); next }
  rows++; order[rows] = id; pos[id] = rows; lineno[id] = NR; slug[id] = sl; isretired[id] = retired
  if (n < 6) { fail(show(id) " (line " NR ") has no derives-from field"); field[id] = ""; nofield[id] = 1; next }
  field[id] = trim(c[5])
  gsub(/\001/, "\\|", field[id])
}

END {
  if (rows == 0) { fail("no opinion rows parsed from the register — the parser matched nothing"); exit 1 }
  if (order[1] != "M0") fail("the first opinion row must be M0 (the root), found " show(order[1]))

  seen_nonfoundation = 0
  for (i = 1; i <= rows; i++) {
    id = order[i]
    if (id in nofield) continue
    f = field[id]
    if (isretired[id]) {
      if (f != "—") fail(show(id) " is retired and must carry `—` as its derives-from, found \"" f "\"")
      continue
    }
    if (id == "M0") {
      if (f != "—") fail("M0 is the root and must carry `—` as its derives-from, found \"" f "\"")
      continue
    }
    if (is_foundation(id)) {
      if (seen_nonfoundation) fail(show(id) " is a foundation placed after a non-foundation row — the Foundations block is at the top")
    } else {
      seen_nonfoundation = 1
    }
    if (f == "—" || f == "") { fail(show(id) " derives from nothing — a second root, a gap, or a cut candidate"); continue }
    gsub(/[ \t]*,[ \t]*/, " ", f)
    m = split(f, t, /[ \t]+/)
    for (j = 1; j <= m; j++) {
      tgt = t[j]
      if (tgt == "") continue
      if (!(tgt in pos)) { fail(show(id) " derives-from `" tgt "` which is not the id of any row"); continue }
      if (tgt == id) { fail(show(id) " derives from itself"); continue }
      if (isretired[tgt]) { fail(show(id) " derives from retired row " show(tgt)); continue }
      edges++; indeg[tgt]++
      if (is_foundation(id)) {
        if (!is_foundation(tgt)) { fail(show(id) " is a foundation but derives from non-foundation " show(tgt)); continue }
        if (pos[tgt] >= pos[id]) { fail(show(id) " is a foundation deriving from a later foundation " show(tgt)); continue }
      } else if (!is_foundation(tgt) && pos[tgt] >= pos[id]) {
        fail(show(id) " (line " lineno[id] ") derives from " show(tgt) " (line " lineno[tgt] ") which appears later — a forward reference")
      }
      if (report) dep[tgt] = dep[tgt] " " id
    }
  }
  for (i = 1; i <= rows; i++) {
    id = order[i]
    if (is_foundation(id) && !(id in indeg))
      fail(show(id) " is a foundation nothing derives from — not a foundation")
    if (is_foundation(id) && !isretired[id]) foundations++
  }
  if (failed) exit 1
  printf "ok    %d opinion rows, %d foundations (incl. M0), %d derives-from edges — a DAG in file order\n", rows, foundations, edges
  if (report) {
    for (i = 1; i <= rows; i++) {
      id = order[i]
      if (is_foundation(id)) printf "      %s <- %d direct:%s\n", show(id), indeg[id], dep[id]
    }
  }
}
' "$OPINION_REGISTER"
