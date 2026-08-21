#!/usr/bin/env bash
# Write (or re-write) this repo's own `.claude/` install from the `methodology/` templates —
# the dev-loop half of the dogfood (rev 7 §6.4 / §8-C11).
#
# THIS REPO IS ITS OWN FIRST CONSUMER. The install is a REAL COPY, never a symlink: a
# symlinked dogfood eats a different meal than it serves, so the framework would be running
# something no consumer runs. The price is the step this script exists to make cheap — edit
# the template under `methodology/`, run this, and the change is live in your NEXT session.
# Editing `.claude/` directly is the mistake: `scripts/check-inlined-copies.sh` fails loudly
# on it in CI, by design.
#
# NOT a substitute for the CC playbook (T-4b) — that teaches an agent to do this in any
# consumer repo, from a fetched upstream, recording the result in that repo's alignment node.
# This is the same desired-state written as a local script because THIS repo re-runs it every
# time a template changes (K4: a repeatable operational procedure prefers a script).
#
# What it does, desired-state and idempotent (running it twice is a no-op):
#   1. every mapped template -> its `.claude/` destination (scripts/inline-map.sh owns the map)
#   2. each copy stamped with the C8 provenance banner: `<tag> (<short sha>, <date>)`, taken
#      from the CURRENT checkout — SHA is the truth, the tag is the human label. A copy whose
#      body already matches its template is LEFT ALONE, banner included: its stamp names the
#      upstream state it was actually taken from, which is the only reading of the banner that
#      means anything. Re-stamping unchanged files with today's SHA would make every commit
#      produce a 46-file diff of nothing but banners, drowning the real change — and it would
#      be a lie besides, claiming a file was refreshed from a revision it never saw.
#   3. orphans removed from the map-owned dirs (a template retired upstream must not leave
#      its copy behind — M6)
#   4. `methodology/hooks/settings.hooks.json` MERGED into `.claude/settings.json` (per-event
#      replace, other events and all non-hook keys preserved), and the retired plugin form's
#      `enabledPlugins` entry dropped
#
# Verify with: ./scripts/check-inlined-copies.sh   (or the whole suite, ./scripts/check-hooks.sh)
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
. "$DIR/inline-map.sh"

# Overrides exist for the test harness (scripts/test-inline-methodology-merge.sh), which must
# be able to drive the real merge logic without writing into the real tree; defaults are the
# real tree. Testing a copy of the logic would test the copy.
M="${METHODOLOGY_DIR:-$REPO/methodology}"
C="${CLAUDE_DIR:-$REPO/.claude}"
FRAGMENT="$M/hooks/settings.hooks.json"
SETTINGS="$C/settings.json"

command -v jq >/dev/null || { echo "jq is required"; exit 2; }

# --- the stamp -------------------------------------------------------------
# SHA is the truth; the tag is the human label (§6.4). An untagged checkout says so rather
# than inventing a version — the same honesty rule the uninlined template's placeholder
# follows. `-dirty` matters: a copy taken from an uncommitted tree is not reproducible from
# its SHA, and the banner must not pretend otherwise.
sha="$(git -C "$REPO" rev-parse --short HEAD 2>/dev/null || echo 'no-git')"
git -C "$REPO" diff --quiet HEAD -- "$M" 2>/dev/null || sha="$sha-dirty"
tag="$(git -C "$REPO" describe --tags --abbrev=0 2>/dev/null || echo 'untagged')"
date="$(date +%Y-%m-%d)"
STAMP="$tag ($sha, $date)"
echo "stamping: opinionate-source: $STAMP"

# --- 1+2: copy and stamp ---------------------------------------------------
mapped="$(mktemp)"; trap 'rm -f "$mapped"' EXIT
n=0; kept=0
while IFS=$'\t' read -r src dst; do
  [ -n "${src:-}" ] || continue
  printf '%s\n' "$dst" >> "$mapped"
  out="$C/$dst"
  mkdir -p "$(dirname "$out")"
  # Unchanged body -> keep the existing copy and its existing stamp (see note 2 in the header).
  if [ -f "$out" ] && [ ! -L "$out" ] \
     && diff -q <(grep -Ev -- "$INLINE_BANNER_RE" "$src") <(grep -Ev -- "$INLINE_BANNER_RE" "$out") >/dev/null 2>&1 \
     && ! grep -E -- "$INLINE_BANNER_RE" "$out" | grep -q -- "$INLINE_PLACEHOLDER"; then
    n=$((n + 1)); kept=$((kept + 1)); continue
  fi
  rm -f "$out"
  # Replace the placeholder in place, wherever the template put it: the banner is an HTML
  # comment in markdown, a `#` comment in shell, and sits after the YAML frontmatter in a def
  # (line 1 must stay `---`), so a positional rewrite would corrupt one of the three forms.
  awk -v stamp="$STAMP" -v re="$INLINE_BANNER_RE" '
    !done && $0 ~ re {
      sub(/opinionate-source:.*$/, "opinionate-source: " stamp)
      # markdown banners are HTML comments — put the closer back if we ate it
      if ($0 ~ /^[[:space:]]*<!--/ && $0 !~ /-->[[:space:]]*$/) $0 = $0 " -->"
      done = 1
    }
    { print }
  ' "$src" > "$out"
  [ -x "$src" ] && chmod +x "$out"
  n=$((n + 1))
done < <(inline_map "$M")

# --- 3: orphans ------------------------------------------------------------
for d in "${INLINE_OWNED_DIRS[@]}"; do
  [ -d "$C/$d" ] || continue
  while IFS= read -r f; do
    rel="${f#$C/}"
    grep -qxF -- "$rel" "$mapped" && continue
    echo "removing orphan: $rel"
    rm -f "$f"
  done < <(find "$C/$d" -type f -o -type l)
  find "$C/$d" -type d -empty -delete 2>/dev/null || true
done

# --- 4: settings ------------------------------------------------------------
[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
tmp="$(mktemp)"
jq --slurpfile frag "$FRAGMENT" '
  .hooks = ((.hooks // {}) + $frag[0].hooks)
  | del(.enabledPlugins)
' "$SETTINGS" > "$tmp" && mv "$tmp" "$SETTINGS"

echo "inlined $n file(s) into ${C#$REPO/} ($((n - kept)) written/re-stamped, $kept already current) + merged hook registrations into ${SETTINGS#$REPO/}"
