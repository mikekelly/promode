#!/usr/bin/env bash
# Guardrail: THIS REPO IS ITS OWN FIRST CONSUMER, and its inlined `.claude/` copy must never
# drift from the `methodology/` templates it came from.
#
# WHY (rev 7 §6.4's "this-repo-is-aligned check", raised as challenge C11): the dogfood is a
# REAL COPY, never a symlink — a symlinked dogfood eats a different meal than it serves, so
# the framework would be running something no consumer runs. The price of that honesty is two
# copies of every template inside one repo, and a new dev-loop step the plugin never had:
# edit the template, re-run `scripts/inline-methodology.sh`, THEN the change is live in your
# own next session. A maintainer who edits `.claude/` directly "to test quickly" creates drift
# — this check is where that bites, loudly and immediately, instead of silently becoming the
# state of the repo. It is the same manifest comparison a consumer's reconcile runs against
# its alignment node, run here in CI because the first consumer must never be the one that
# drifts.
#
# WHAT IT ASSERTS, per mapped file (map: scripts/inline-map.sh):
#   1. the inlined copy exists;
#   2. copy == template BYTE-FOR-BYTE once the one provenance-banner line is removed from
#      each side (the banner is the ONE licensed difference — C8's `source:` stamp);
#   3. the copy's banner is a real stamp, not the template's `unstamped` placeholder;
#   4. exactly one banner line on each side (two stamps means an inliner that appends);
#   5. no orphans: nothing lives in the map-owned `.claude/` dirs that the map doesn't name
#      (a template retired upstream must not leave its copy behind — M6's stale-artifact rule
#      applied to this repo).
#
# Overrides METHODOLOGY_DIR / CLAUDE_DIR exist for the test harness
# (scripts/test-check-inlined-copies.sh); defaults are the real tree. Exit 1 on violation.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
. "$DIR/inline-map.sh"

METHODOLOGY_DIR="${METHODOLOGY_DIR:-$REPO/methodology}"
CLAUDE_DIR="${CLAUDE_DIR:-$REPO/.claude}"
fail=0; checked=0

[ -d "$METHODOLOGY_DIR" ] || { echo "FAIL  no template tree at $METHODOLOGY_DIR"; exit 1; }

strip_banner() { grep -Ev -- "$INLINE_BANNER_RE" "$1"; }
count_banner() { grep -Ec -- "$INLINE_BANNER_RE" "$1" 2>/dev/null || true; }

mapped="$(mktemp)"; trap 'rm -f "$mapped"' EXIT

while IFS=$'\t' read -r src dst; do
  [ -n "${src:-}" ] || continue
  printf '%s\n' "$dst" >> "$mapped"
  checked=$((checked + 1))
  full="$CLAUDE_DIR/$dst"
  if [ ! -f "$full" ]; then
    printf 'FAIL  %-46s not inlined (template exists, copy missing)\n' "$dst"; fail=1; continue
  fi
  # A symlink is not a copy — it is the rejected alternative, and it would pass a byte
  # comparison while defeating the whole point of the dogfood.
  if [ -L "$full" ]; then
    printf 'FAIL  %-46s is a SYMLINK — the inlined tree must be real copies\n' "$dst"; fail=1; continue
  fi
  sb="$(count_banner "$src")"; db="$(count_banner "$full")"
  if [ "${sb:-0}" -ne 1 ]; then
    printf 'FAIL  %-46s template carries %s banner line(s), expected exactly 1\n' "$dst" "${sb:-0}"; fail=1; continue
  fi
  if [ "${db:-0}" -ne 1 ]; then
    printf 'FAIL  %-46s copy carries %s banner line(s), expected exactly 1\n' "$dst" "${db:-0}"; fail=1; continue
  fi
  if grep -E -- "$INLINE_BANNER_RE" "$full" | grep -q -- "$INLINE_PLACEHOLDER"; then
    printf 'FAIL  %-46s copy still carries the `%s` placeholder (unstamped)\n' "$dst" "$INLINE_PLACEHOLDER"; fail=1; continue
  fi
  if ! diff -q <(strip_banner "$src") <(strip_banner "$full") >/dev/null 2>&1; then
    printf 'FAIL  %-46s DRIFT — copy differs from the template below the banner\n' "$dst"; fail=1; continue
  fi
  printf 'ok    %-46s aligned\n' "$dst"
done < <(inline_map "$METHODOLOGY_DIR")

[ "$checked" -gt 0 ] || { echo "FAIL  the inlining map named no files — the guard would be checking nothing"; exit 1; }

# --- orphans: copies the map does not name, inside the dirs it owns ---
for d in "${INLINE_OWNED_DIRS[@]}"; do
  [ -d "$CLAUDE_DIR/$d" ] || continue
  while IFS= read -r f; do
    rel="${f#$CLAUDE_DIR/}"
    grep -qxF -- "$rel" "$mapped" && continue
    printf 'FAIL  %-46s ORPHAN — inlined copy with no template (retired upstream?)\n' "$rel"; fail=1
  done < <(find "$CLAUDE_DIR/$d" -type f -o -type l | sort)
done

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ this repo's .claude/ has drifted from methodology/ — it is no longer running the"
  echo "  methodology it ships. Re-inline with ./scripts/inline-methodology.sh (and make the"
  echo "  edit in methodology/, never in .claude/ — see §8-C11)."
  exit 1
fi
echo "✓ all ${checked} inlined file(s) match their methodology/ template (modulo the source banner)"
