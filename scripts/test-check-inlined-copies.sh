#!/usr/bin/env bash
# Test harness for check-inlined-copies.sh — the guard's guard (§8-C11).
#
# WHY THIS EXISTS: check-inlined-copies.sh is the only thing standing between this repo's
# own inlined `.claude/` copy and silent drift from the `methodology/` templates it was
# copied from. A checker that silently compares nothing (an empty mapping, a strip regex
# that eats whole files) would report "aligned" forever while the two trees diverged —
# exactly the class of quiet decay the corpus's other guard's-guards exist to catch. So
# this feeds the checker synthetic source/copy trees and asserts it flags every drift mode
# and passes the aligned one.
#
# Self-contained: builds fixture trees in temp dirs and points the check at them via the
# METHODOLOGY_DIR / CLAUDE_DIR overrides. Ends by asserting the REAL repo is green.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-inlined-copies.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

run_check() {  # $1=case dir
  METHODOLOGY_DIR="$tmproot/$1/methodology" CLAUDE_DIR="$tmproot/$1/.claude" "$CHECK" >/dev/null 2>&1
}
expect_fail() {
  local label="$1" case="$2"
  if run_check "$case"; then printf 'FAIL  expected drift to be flagged: %s\n' "$label"; fail=1
  else printf 'ok    flagged: %s\n' "$label"; fi
}
expect_pass() {
  local label="$1" case="$2"
  if run_check "$case"; then printf 'ok    passed: %s\n' "$label"
  else printf 'FAIL  expected to pass: %s\n' "$label"; fail=1; fi
}

# make_case <name> — builds a minimal but STRUCTURALLY REAL pair of trees: one file per
# mapped destination, each with the placeholder banner upstream and a stamped banner in the
# copy, so a case only differs from "aligned" in the one way it is named for.
make_case() {
  local c="$1" m="$tmproot/$1/methodology" d="$tmproot/$1/.claude"
  mkdir -p "$m/hooks" "$m/docs" "$m/agents" "$m/commands" "$m/scripts" \
           "$d/opinionate/hooks" "$d/opinionate/docs" "$d/opinionate/scripts" \
           "$d/agents" "$d/commands/opinionate"
  # brief
  printf '<!--\n  brief header\n  opinionate-source: unstamped (template)\n-->\n\nBODY\n' > "$m/OPINIONATE_MAIN_AGENT.md"
  printf '<!--\n  brief header\n  opinionate-source: v0 (abc1234, 2026-08-21)\n-->\n\nBODY\n' > "$d/opinionate/OPINIONATE_MAIN_AGENT.md"
  # hook script
  printf '#!/usr/bin/env bash\n# opinionate-source: unstamped (template)\necho hi\n' > "$m/hooks/h.sh"
  printf '#!/usr/bin/env bash\n# opinionate-source: v0 (abc1234, 2026-08-21)\necho hi\n' > "$d/opinionate/hooks/h.sh"
  # settings fragment — deliberately NOT copied (it is merged into settings.json)
  printf '{"hooks":{}}\n' > "$m/hooks/settings.hooks.json"
  # routed doc
  printf '<!-- opinionate-source: unstamped (template) -->\n# Doc\n' > "$m/docs/d.md"
  printf '<!-- opinionate-source: v0 (abc1234, 2026-08-21) -->\n# Doc\n' > "$d/opinionate/docs/d.md"
  # inspector + its upstream-only fixture (fixture must NOT be inlined)
  printf '#!/usr/bin/env bash\n# opinionate-source: unstamped (template)\necho walk\n' > "$m/scripts/inspect-agent.sh"
  printf '#!/usr/bin/env bash\n# opinionate-source: v0 (abc1234, 2026-08-21)\necho walk\n' > "$d/opinionate/scripts/inspect-agent.sh"
  mkdir -p "$m/scripts/test-fixtures"; printf '{}\n' > "$m/scripts/test-fixtures/sample.jsonl"
  # agent def — banner sits AFTER the frontmatter (line 1 must stay `---`)
  printf -- '---\nname: a\n---\n<!-- opinionate-source: unstamped (template) -->\n\nDEF\n' > "$m/agents/a.md"
  printf -- '---\nname: a\n---\n<!-- opinionate-source: v0 (abc1234, 2026-08-21) -->\n\nDEF\n' > "$d/agents/a.md"
  # command
  printf -- '---\ndescription: c\n---\n<!-- opinionate-source: unstamped (template) -->\n\nCMD\n' > "$m/commands/c.md"
  printf -- '---\ndescription: c\n---\n<!-- opinionate-source: v0 (abc1234, 2026-08-21) -->\n\nCMD\n' > "$d/commands/opinionate/c.md"
}

# --- the aligned baseline: identical modulo the banner line ---
make_case aligned
expect_pass "aligned tree (differs only in the stamped banner line)" aligned

# --- THE core case: a copy edited by hand (C11's named hazard) ---
make_case bodydrift
printf '<!-- opinionate-source: v0 (abc1234, 2026-08-21) -->\n# Doc EDITED IN PLACE\n' > "$tmproot/bodydrift/.claude/opinionate/docs/d.md"
expect_fail "copy body edited (hand-edit drift)" bodydrift

# --- source moved on, copy left behind (the stale-consumer mode) ---
make_case srcdrift
printf '<!-- opinionate-source: unstamped (template) -->\n# Doc WITH A NEW RULE\n' > "$tmproot/srcdrift/methodology/docs/d.md"
expect_fail "template edited without re-inlining" srcdrift

# --- a template with no copy at all (a new def nobody inlined) ---
make_case missing
rm "$tmproot/missing/.claude/agents/a.md"
expect_fail "template present, inlined copy missing" missing

# --- an orphan copy whose template is gone (a retired def left behind) ---
make_case orphan
printf -- '---\nname: z\n---\n<!-- opinionate-source: v0 (abc1234, 2026-08-21) -->\n\nOLD\n' > "$tmproot/orphan/.claude/agents/z.md"
expect_fail "inlined copy with no template (retired upstream, left behind)" orphan

# --- an unstamped copy: byte-identical body, but no provenance (C8) ---
make_case unstamped
printf '<!-- opinionate-source: unstamped (template) -->\n# Doc\n' > "$tmproot/unstamped/.claude/opinionate/docs/d.md"
expect_fail "copy carries the template placeholder instead of a real stamp" unstamped

# --- a copy with NO banner line at all ---
make_case nobanner
printf '# Doc\n' > "$tmproot/nobanner/.claude/opinionate/docs/d.md"
expect_fail "copy carries no source banner at all" nobanner

# --- NEGATIVE CONTROL on the strip: two files differing ONLY outside the banner must fail
#     even when both banner lines are present. (A strip regex that ate the whole file would
#     make every case above pass vacuously; this pins that it strips one line, not more.) ---
make_case striptoowide
printf '#!/usr/bin/env bash\n# opinionate-source: v0 (abc1234, 2026-08-21)\necho DIFFERENT\n' > "$tmproot/striptoowide/.claude/opinionate/hooks/h.sh"
expect_fail "one-line-only strip: bodies differ below the banner" striptoowide

# --- the upstream-only test fixture must not be required in the copy ---
make_case fixture
if [ -e "$tmproot/fixture/.claude/opinionate/scripts/test-fixtures" ]; then
  printf 'FAIL  fixture dir should not be part of the inlined tree\n'; fail=1
fi
expect_pass "upstream-only test fixtures are not inlined" fixture

# --- and the settings fragment is merged, never copied ---
make_case fragment
mkdir -p "$tmproot/fragment/.claude/opinionate/hooks"
printf '{"hooks":{}}\n' > "$tmproot/fragment/.claude/opinionate/hooks/settings.hooks.json"
expect_fail "settings fragment copied into the tree (it is merged, not inlined)" fragment

echo
# --- finally: the real repo must be aligned ---
if "$CHECK" >/dev/null 2>&1; then
  echo "ok    the real repo's .claude/ is aligned with methodology/"
else
  echo "FAIL  the real repo's .claude/ is NOT aligned with methodology/ (run scripts/inline-methodology.sh)"
  fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ check-inlined-copies.sh does not catch every drift mode"
  exit 1
fi
echo "✓ check-inlined-copies.sh catches every drift mode and passes the aligned tree"
