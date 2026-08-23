#!/usr/bin/env bash
# Guardrail: every `derives-from` citation made by a LIVE row in the opinion register resolves
# to a live row (retired rows are skipped as sources — a retired row's own citations are not
# checked; today every retired row carries `—`, so nothing is uncaught, but the residual is named).
#
# WHY: since task 81 (2026-08-21) every row of methodology/docs/opinion-register.md carries a
# `derives-from` field — "what you would have to reject first to reject this row" — so the
# register reads as one argument rather than ~150 rules that each justify themselves in isolation
# (the register's own "The derivation hierarchy" paragraph). That argument's CITATION layer rots
# exactly the way every other citation layer in this repo does, and just as silently: a row citing
# a slug that was renamed, a row citing one that has been retired, a row quietly added with no
# field at all. None of those is visible by eye once the table is this long, and each leaves a
# reader following the field upward at a dead end.
#
# What it enforces:
#   1. every opinion table header carries `derives-from` as its 4th column, and every opinion row
#      (a table row whose id cell carries a backticked slug) has the field;
#   2. no id is used twice — an id is a citation key, and a repeated one makes every citation to
#      it ambiguous, including the ones this guard resolves;
#   3. every target of a live row resolves: it is the id of a row in this file (`O13`, `F2`,
#      `mk-offer-is-the-thing` — the citation form used corpus-wide), is not the row itself, and
#      is not a retired (struck-through) row. A row whose field is `—` cites nothing and is
#      skipped; a retired row is outside the DAG and is skipped as a source.
#
# RETIRED 2026-08-23 — task 94, under F11 `conformance-is-judged` (owner ruling 14 of 2026-08-22
# and its guard-triage addendum of 2026-08-23: shown this guard's six rules split into the
# citation half and the convention half, "Follow all your recommendations"). Four rules are gone
# from this script. They are quoted here verbatim rather than deleted (M3), because the
# CONVENTIONS THEMSELVES STAND UNCHANGED — the register's Foundations intro still states the
# placement rule, and a violation of it is still a defect. What changed is who catches it: the
# audit and review, in context (`methodology/agents/auditor.md` dimension 3 carries the inverse
# finding — a check that gates conformance to an opinion is itself a finding). F11's test is
# whether a rule watches a mechanical fact with a SILENT failure mode; a forward reference, a
# misplaced foundation and an orphan foundation all break nothing at runtime and are readable by
# an agent reading the file, which is what puts them on review's side of the lint/review line:
#   2. "M0 is the first opinion row and the only live row whose field is `—`; a retired
#      (struck-through) row carries `—` too and is otherwise ignored";
#   4. "a non-foundation target must appear EARLIER in the file — a foundation (M0 / F<n>) may be
#      cited from anywhere";
#   5. "a foundation (`F<n>`) derives only from M0 or an earlier foundation, and every foundation
#      precedes every non-foundation row (the block is at the top, structurally)";
#   6. "every foundation, and M0, has ≥1 dependant — a foundation nothing derives from is not one."
# Named consequence, not overlooked: acyclicity used to follow from 4+5 by construction ("every
# edge points to a strictly earlier row, so the file order IS a topological order"). With the
# ordering rules gone, nothing here detects a cycle. A cycle is not a silent runtime failure
# either — it is a reader following the field in circles — so it goes to review with the rest,
# and the retirement does not smuggle a replacement check back in.
#
# Components rows (AG-/CMD-/DOC-) are instantiations that cite their rows in prose; they carry no
# slug and are outside the DAG by design. Consumer interface: OPINION_REGISTER overrides the file;
# `--report` prints the per-foundation fan-out (what each one grounds, live) after the checks — it
# reads the edge map the resolution pass already builds and asserts nothing, so it survives the
# retirement of rule 6 as the reading surface the Foundations intro points at.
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
  rows++; order[rows] = id; pos[id] = rows; slug[id] = sl; isretired[id] = retired
  if (n < 6) { fail(show(id) " (line " NR ") has no derives-from field"); field[id] = ""; nofield[id] = 1; next }
  field[id] = trim(c[5])
  gsub(/\001/, "\\|", field[id])
}

END {
  if (rows == 0) { fail("no opinion rows parsed from the register — the parser matched nothing"); exit 1 }

  for (i = 1; i <= rows; i++) {
    id = order[i]
    if (id in nofield) continue
    if (isretired[id]) continue                   # retired rows are outside the DAG
    f = field[id]
    if (f == "—" || f == "") continue             # cites nothing — M0, or a row placed at a root
    gsub(/[ \t]*,[ \t]*/, " ", f)
    m = split(f, t, /[ \t]+/)
    for (j = 1; j <= m; j++) {
      tgt = t[j]
      if (tgt == "") continue
      if (!(tgt in pos)) { fail(show(id) " derives-from `" tgt "` which is not the id of any row"); continue }
      if (tgt == id) { fail(show(id) " derives from itself"); continue }
      if (isretired[tgt]) { fail(show(id) " derives from retired row " show(tgt)); continue }
      edges++; indeg[tgt]++
      if (report) dep[tgt] = dep[tgt] " " id
    }
  }
  if (failed) exit 1
  printf "ok    %d opinion rows, %d derives-from edges — citations from live rows all resolve to live rows\n", rows, edges
  if (report) {
    for (i = 1; i <= rows; i++) {
      id = order[i]
      if (is_foundation(id)) printf "      %s <- %d direct:%s\n", show(id), indeg[id], dep[id]
    }
  }
}
' "$OPINION_REGISTER"
