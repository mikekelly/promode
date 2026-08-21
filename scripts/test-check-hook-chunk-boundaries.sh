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
# <brief> <methodology-dir> — used by fixtures that also need a fixture-specific HOOK
# (the guard resolves the hook path off METHODOLOGY_DIR, mirroring check-hook-chunk-registration.sh).
run_guard_with_hook() { BRIEF_FILE="$1" METHODOLOGY_DIR="$2" "$CHECK" >"$OUT" 2>&1; }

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

# --- fixture C: the RAW FILE is correctly marked, but the DELIVERY HOOK diverges from it ------
# Round-1 REWORK (code-reviewer, `5e78c19`): the original check reimplemented the hook's
# split/strip pipeline inline, so it measured its OWN model of the split rather than what the
# hook actually delivers — a hook-side change (or bug) would pass here while silently breaking
# real delivery. This fixture is the direct regression proof: the brief's marker sits exactly
# on a boundary (## Some section / ## Next section), but the fixture hook answers chunk 2 with
# stray leading prose ahead of its heading, simulating exactly that kind of divergence. Only a
# check that runs the real hook (not one that re-derives its own split) can catch this.
FIXTURE_C_DIR="$tmproot/diverge-methodology"
mkdir -p "$FIXTURE_C_DIR/hooks"
FIXTURE_C_BRIEF="$FIXTURE_C_DIR/brief.md"
cat > "$FIXTURE_C_BRIEF" <<'MD'
<!--
  opinionate-source: unstamped
-->

## Some section

First paragraph of the section.

<!-- CHUNK -->

## Next section

Body text.
MD
cat > "$FIXTURE_C_DIR/hooks/opinionate-main-context.sh" <<'SH'
#!/usr/bin/env bash
input=$(cat)
if ! printf '%s' "$input" | grep -q '"hook_event_name"[[:space:]]*:[[:space:]]*"SessionStart"'; then exit 0; fi
if printf '%s' "$input" | grep -q '"agent_id"'; then exit 0; fi
chunk="${2:-}"
if [ "$chunk" = "2" ]; then
  printf '%s' 'stray leftover line from chunk 1 leaking into chunk 2

## Next section

Body text.' | jq -Rs '{hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
else
  printf '%s' 'Opinionate — source: unknown — orchestration brief:

## Some section

First paragraph of the section.' | jq -Rs --arg msg x '{systemMessage:$msg, hookSpecificOutput:{hookEventName:"SessionStart",additionalContext:.}}'
fi
exit 0
SH
chmod +x "$FIXTURE_C_DIR/hooks/opinionate-main-context.sh"

if run_guard_with_hook "$FIXTURE_C_BRIEF" "$FIXTURE_C_DIR"; then
  printf 'FAIL  expected breakage to be flagged: a raw file on-boundary but the delivery hook diverges\n'
  sed 's/^/        | /' "$OUT"; fail=1
elif ! grep -qF -- 'does not start with a "## " heading' "$OUT"; then
  printf 'FAIL  flagged, but not for the stated reason: a raw file on-boundary but the delivery hook diverges\n'
  sed 's/^/        | /' "$OUT"; fail=1
else
  printf 'ok    flagged: a raw file on-boundary but the delivery hook diverges from it (round-1 regression)\n'
fi

# --- fixture E: a fence CHARACTER that is not the one that opened the fence is CONTENT ---------
# CommonMark: a fenced code block opened with ``` can only be closed by ```; a ~~~ line inside it
# is ordinary content (and vice versa). The first version of this guard toggled a separate flag
# per fence character, so a lone ~~~ inside a backtick fence latched the tilde flag ON and never
# cleared it — every marker after that point in the file was reported as fence-internal, so the
# guard would fail a correctly-split brief as soon as one documented the other fence syntax above a
# marker. This fixture is that file: correctly placed marker, one unmatched ~~~ in a backtick fence.
FIXTURE_E="$tmproot/foreign-fence-char.md"
cat > "$FIXTURE_E" <<'MD'
<!--
  opinionate-source: unstamped
-->

## Some section

An example that documents the other fence syntax:

```markdown
~~~
this is CONTENT of the backtick fence, not a fence opener
```

<!-- CHUNK -->

## Next section

Body text.
MD

expect_pass "an unmatched ~~~ inside a backtick fence is content, not an open fence" "$FIXTURE_E"

# --- fixture D: a missing brief must FAIL, never pass vacuously --------------------------------
# It is this guard's ONLY input — a consumer whose brief file is gone has a broken install, not
# an empty one to skip past silently (round-2 REWORK, code-reviewer, blocking 2).
MISSING_BRIEF="$tmproot/does-not-exist.md"
expect_fail "a missing brief file" "$MISSING_BRIEF" "this guard's only input is missing"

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
echo "✓ check-hook-chunk-boundaries.sh catches a mid-section split, a fence-internal split and a"
echo "  hook that diverges from the raw file; does not mistake a foreign fence character inside an open"
echo "  fence for a fence of its own; and passes the real, correctly-split brief"
