#!/usr/bin/env bash
# Test harness for check-consumer-resolvable-citations.sh — the guard's guard.
#
# WHY this test exists at all: the guard's job is set membership (does this cited path exist in
# the tree a CONSUMER ends up with?), and a membership test whose extractor quietly matches
# nothing reports every copy resolvable while checking none — the vacuous green that looks
# identical to a real one. So every RED case below plants a REAL citation taken from the field
# audit's own finding (docs/audits/2026-08-24-overlay-mono-first-field-audit.md, I-11: 3 hard
# broken relative links + 37 backtick citations to upstream-only nodes in the staged consumer
# tree), never a synthetic `docs/nope.md` — T2's subject-of-red clause: a red produced only by a
# made-up fixture shows the fixture is wrong, not that the checker can fail on the tree it will
# actually run against. The baseline-passes and real-tree cases catch the opposite failure, a
# guard that has started failing everything.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-consumer-resolvable-citations.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

# The upstream file list every fixture is judged against: the real one, so a "does this name an
# upstream node?" test is answered by the actual repo rather than by a list the fixture invented.
git -C "$REPO" ls-files > "$tmproot/upstream-files.txt"

run_check() {
  CLAUDE_DIR="$1" UPSTREAM_FILES="$tmproot/upstream-files.txt" "$CHECK" >/dev/null 2>&1
}
expect_fail() {
  local label="$1" root="$2"
  if run_check "$root"; then printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  else printf 'ok    flagged: %s\n' "$label"; fi
}
expect_pass() {
  local label="$1" root="$2"
  if run_check "$root"; then printf 'ok    passed: %s\n' "$label"
  else printf 'FAIL  expected to pass: %s\n' "$label"; fail=1; fi
}

# make_install <case> — a minimal but REAL-SHAPED consumer install: the map-owned dirs, one
# stamped doc, one stamped def, and the settings.json every install has. The stamp carries the
# upstream origin, which is what makes a bare repo-relative citation resolvable in a consumer.
STAMP_WITH_ORIGIN='v0 (abc1234, 2026-08-25) — upstream https://github.com/mikekelly/promode ; repo-relative paths cited below are upstream'"'"'s, not this project'"'"'s'
STAMP_NO_ORIGIN='v0 (abc1234, 2026-08-25)'
make_install() {
  local d="$tmproot/$1"; local stamp="${2:-$STAMP_WITH_ORIGIN}"
  mkdir -p "$d/opinionate/docs" "$d/opinionate/hooks" "$d/agents" "$d/commands/opinionate"
  printf '{}\n' > "$d/settings.json"
  printf '<!-- opinionate-source: %s -->\n# Doc\n\nSee the sibling [wiki](agent-knowledge-wiki.md).\n' \
    "$stamp" > "$d/opinionate/docs/main-agent-delivery.md"
  printf '<!-- opinionate-source: %s -->\n# Wiki\n' "$stamp" > "$d/opinionate/docs/agent-knowledge-wiki.md"
  printf -- '---\nname: a\n---\n<!-- opinionate-source: %s -->\n\nRead `.claude/opinionate/docs/agent-knowledge-wiki.md` first.\n' \
    "$stamp" > "$d/agents/a.md"
  printf '%s\n' "$d"
}

# --- RED 1: the real hard-broken relative link ------------------------------
# main-agent-delivery.md:54 in the staged consumer tree, verbatim. `../../../docs/...` climbs out
# of `.claude/opinionate/docs/` to a repo root that, in a consumer, has no `docs/decisions/`.
d="$(make_install brokenlink)"
printf 'A decision node: [`2026-07-activate-command-rejection.md`](../../../docs/decisions/2026-07-activate-command-rejection.md).\n' \
  >> "$d/opinionate/docs/main-agent-delivery.md"
expect_fail "a real ../../../docs/decisions link that leaves the consumer tree (audit I-11, main-agent-delivery.md:54)" "$d"

# --- RED 2: a real backtick citation, in a file whose banner names no upstream origin -------
# One of the audit's 37: `docs/decisions/2026-07-context-monitor.md`, cited as provenance in the
# staged consumer tree. The consumer has no `docs/decisions/`, and — this is the whole point —
# the stamp it was delivered with says only `v0 (abc1234, 2026-08-25)`, so nothing in the file
# tells the reader where that node actually lives. That is the tree the field audit found.
d="$(make_install barebanner "$STAMP_NO_ORIGIN")"
printf 'Full list + rejected alternatives in `docs/decisions/2026-07-context-monitor.md`.\n' \
  >> "$d/agents/a.md"
expect_fail "a real docs/decisions citation under a banner that names no upstream origin (audit I-11, one of the 37)" "$d"

# --- GREEN 2: the same citation, same file, once the banner carries the origin ---------------
# Nothing about the citation changed; the banner did. This is the pair that pins WHY the fix is
# the banner and not a rewrite of the citation.
d="$(make_install originbanner)"
printf 'Full list + rejected alternatives in `docs/decisions/2026-07-context-monitor.md`.\n' \
  >> "$d/agents/a.md"
expect_pass "the same real citation, resolvable because the banner names the upstream origin" "$d"

# --- RED 3: the BRIEF gets no rule-3 rescue, because its banner never reaches the reader -----
# Every other delivered file is read as a file, banner and all. The brief is not: the delivery
# hook strips HTML comments from the chunk it emits (`sed '/^<!--/,/-->/d'` in
# opinionate-main-context.sh) and re-emits the stamp as a short `source:` line, so the note that
# repo-relative paths are upstream's never travels with the brief's text. A citation there has to
# resolve on its own — rule 1 or rule 2 — and the guard must know that, or the one file whose
# reader cannot see the banner is the one file it waves through.
d="$(make_install briefcite)"
printf '<!-- opinionate-source: %s -->\n# Brief\n\nThe marketing lane shipped the wrong glyph — `tasks/44-marketing-lane-review.md` finding 1.\n' \
  "$STAMP_WITH_ORIGIN" > "$d/opinionate/OPINIONATE_MAIN_AGENT.md"
expect_fail "a real upstream citation in the BRIEF, whose banner is stripped before delivery" "$d"

# --- GREEN 3: a citation FIXED the prescribed way must actually pass -------------------------
# Rule 2's repair for the brief is `[`path`](https://…)` — the node's name kept as link text, the
# URL as the target. If the backtick scan runs over the raw line it still sees a bare `path` and
# reports the very citation that was just fixed, which would leave the guard with no repair a
# reader could apply. Held here because a checker that rejects its own remedy is worse than one
# that misses the defect: it teaches people to silence it.
d="$(make_install fixedbrief)"
printf '<!-- opinionate-source: %s -->\n# Brief\n\nThe wrong glyph — [`tasks/44-marketing-lane-review.md`](https://github.com/mikekelly/promode/blob/main/tasks/44-marketing-lane-review.md) finding 1.\n' \
  "$STAMP_WITH_ORIGIN" > "$d/opinionate/OPINIONATE_MAIN_AGENT.md"
expect_pass "a brief citation repaired the prescribed way: node name as link text, URL as target" "$d"

# --- baseline: the same install without the planted defect passes ------------
expect_pass "a well-formed install (sibling links resolve, delivered paths resolve)" "$(make_install clean)"

printf '\n'
if [ "$fail" -ne 0 ]; then echo "✗ check-consumer-resolvable-citations.sh does not behave as specified"; exit 1; fi
echo "✓ check-consumer-resolvable-citations.sh flags unresolvable citations and passes clean installs"
