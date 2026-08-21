#!/usr/bin/env bash
# Test harness for check-hook-chunk-boundaries.sh — the guard's guard for M4's "split only at
# section boundaries" half (task 89; task 88's reviewer caught a misplaced marker by hand,
# manual review is what this guard replaces).
#
# WHY THIS EXISTS. A mid-section split and a fence-internal split are both invisible to the
# two guards that already exist: check-hook-output-limits.sh only measures size (a mid-section
# chunk is still under cap), and check-hook-chunk-registration.sh only counts markers against
# registrations (a misplaced marker is still one marker, still fully registered). Neither
# would ever flag it. Because Claude Code merges chunk parts in PARALLEL, UNSPECIFIED order,
# a mid-section split can silently reassemble with its two halves swapped — no error anywhere.
#
# Self-contained: builds fixture briefs and points the guard at them through its documented
# consumer interface (METHODOLOGY_DIR / BRIEF_FILE — see scripts/README.md). Ends by asserting
# the SHIPPED brief is green.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CHECK="$DIR/check-hook-chunk-boundaries.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT
OUT="$tmproot/out"

run_guard() { BRIEF_FILE="$1" "$CHECK" >"$OUT" 2>&1; }

expect_pass() {  # <label> <brief-file>
  local label="$1"
  if run_guard "$2"; then printf 'ok    passed: %s\n' "$label"
  else printf 'FAIL  expected to pass: %s\n' "$label"; sed 's/^/        | /' "$OUT"; fail=1; fi
}
expect_fail() {  # <label> <brief-file> <expected-diagnostic-substring>
  local label="$1" want="$3"
  if run_guard "$2"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; sed 's/^/        | /' "$OUT"; fail=1
  elif ! grep -qF -- "$want" "$OUT"; then
    printf 'FAIL  flagged, but not for the stated reason (no "%s"): %s\n' "$want" "$label"
    sed 's/^/        | /' "$OUT"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

# --- fixture A: a marker mid-section — not immediately before a `## ` heading -------------------
# The marker sits between two paragraphs of the SAME section (no heading right after it), so the
# second half of the extracted chunk does not open on a `## ` line.
FIXTURE_A="$tmproot/mid-section.md"
cat > "$FIXTURE_A" <<'MD'
<!--
  opinionate-source: unstamped
-->

## Some section

First paragraph of the section.
<!-- CHUNK -->
Second paragraph of the SAME section — the split landed mid-section, not at a heading.

## Next section

Body text.
MD

# --- fixture B: a marker inside a fenced code block ------------------------------------------------
FIXTURE_B="$tmproot/in-fence.md"
cat > "$FIXTURE_B" <<'MD'
<!--
  opinionate-source: unstamped
-->

## Some section

```markdown
example fence content
<!-- CHUNK -->
more fence content
```

## Next section

Body text.
MD

expect_fail "a marker placed mid-section (not immediately before a heading)" \
  "$FIXTURE_A" "does not start with a \"## \" heading"
expect_fail "a marker placed inside a fenced code block" \
  "$FIXTURE_B" "marker sits inside a fenced code block"

# --- the shipped brief (regression guard — every marker in the real brief is on a boundary today) -
REAL_BRIEF="$DIR/../methodology/OPINIONATE_MAIN_AGENT.md"
if [ -f "$REAL_BRIEF" ]; then
  expect_pass "the shipped brief — every marker is on a section boundary" "$REAL_BRIEF"
else
  printf 'FAIL  shipped brief not found at %s\n' "$REAL_BRIEF"; fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-hook-chunk-boundaries.sh does not assert what it claims to assert"
  exit 1
fi
echo "✓ check-hook-chunk-boundaries.sh catches a mid-section split and a fence-internal split,"
echo "  and passes the real, correctly-split brief"
