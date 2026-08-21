#!/usr/bin/env bash
# Guardrail: THIS REPO IS ITS OWN FIRST CONSUMER, and its inlined `.claude/` copy must never
# drift from the `methodology/` templates it came from.
#
# WHY (rev 7 §6.4's "this-repo-is-aligned check", raised as challenge C11): the dogfood is a
# REAL COPY, never a symlink — a symlinked dogfood eats a different meal than it serves, so
# the framework would be running something no consumer runs. The price of that honesty is two
# copies of every reference implementation inside one repo, and a dev-loop step the plugin
# never had:
# edit the template, re-run `scripts/inline-methodology.sh`, THEN the change is live in your
# own next session. A maintainer who edits `.claude/` directly "to test quickly" creates drift
# — this check is where that bites, loudly and immediately, instead of silently becoming the
# state of the repo. It is the same manifest comparison a consumer that *copied* runs against
# its alignment node, run here in CI because the first consumer must never be the one that
# drifts. This repo copies because it IS the probed point (owner ruling 4, 2026-08-21; rev 8
# §0.5) — so this guard is THIS repo's crystallised check on its OWN realisation, never a
# requirement a consumer inherits: one that derived its realisation writes its own check, and
# a derived artifact is never a finding for being derived.
#
# WHAT IT ASSERTS, per mapped file (map: scripts/inline-map.sh):
#   1. the inlined copy exists;
#   2. copy == template BYTE-FOR-BYTE once the one provenance-banner line is removed from
#      each side (the banner is the ONE licensed difference — C8's `source:` stamp);
#   3. the copy's banner is a real stamp, not the template's `unstamped` placeholder;
#   4. exactly one banner line on each side (two stamps means an inliner that appends);
#   5. no orphans: nothing CARRYING THE OPINIONATE BANNER lives in the dirs the map writes into
#      without the map naming it (a template retired upstream must not leave its copy behind —
#      M6's stale-artifact rule applied to this repo). Ownership is the banner and never the
#      directory: `.claude/agents/` is shared with the project's own defs, and flagging those was
#      what the writer's directory-scoped sweep cost a real consumer (task 74's finding P-1; the
#      writer was fixed in task 75, this guard in task 77).
#
# AND ONE ARTIFACT THAT IS NOT A FILE COPY — the merged `.claude/settings.json`. It is the
# only inlined thing produced by MERGING rather than copying, so every byte comparison above
# walks straight past it, and its worst failure mode is silent: delete one chunk's
# registration and the brief's tail simply stops being delivered, while this guard prints
# "all N match" and check-hook-output-limits.sh still passes because every surviving chunk is
# individually under the cap. So, for each hook event the template fragment declares, the
# consumer's settings must carry that event's registrations EXACTLY — and `enabledPlugins`
# (the retired plugin form's leftover) must be gone (M6).
#
# The comparison is deliberately PER EVENT, not whole-file: a consumer's settings.json is its
# own file, carrying its own keys and possibly its own hook events. Demanding whole-file
# equality with the fragment would be unusable in any real consumer and would make this guard
# something no one could keep green. What opinionate owns is the events it declares; the rest
# of the file is the project's.
#
# WHICH LEAVES ONE DIRECTION, and it is the settings twin of the file orphan above (task 78 item 9;
# task 64's reviewer): an event opinionate does NOT declare, registering an opinionate SCRIPT. A
# per-event walk of the fragment's own key list cannot see it by construction — and neither can any
# other hook guard, because they all read their event list from the fragment too. It is a stale
# registration from a superseded fragment or a hand-edit, and its cost is worse than an
# unregistered chunk: the script fires on an event it was never written for, parsing a payload
# shaped differently from the one it expects, with nothing checking it. OWNERSHIP IS THE SCRIPT
# PATH, exactly as the file sweep's ownership is the banner — a project's own script on its own
# extra event is the project's business and is left alone. JSON carries no banner, so the
# `.claude/opinionate/` prefix (the one place an install writes hook scripts) is the honest
# equivalent.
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

# --- orphans: OPINIONATE copies the map does not name, inside the dirs it walks ---
# OWNERSHIP IS THE BANNER, NEVER THE DIRECTORY — the same rule the writer follows
# (scripts/inline-methodology.sh step 3, task 75). `.claude/agents/` is SHARED: the harness reads
# every def in it, opinionate's and the project's alike, so "unmapped file in an owned dir" was
# never a statement about who wrote the file. Task 74's first real-consumer run is what that cost
# (finding P-1) — the writer swept away a project's own `agents/argent-environment-inspector.md`.
# Task 75 fixed the writer and left this guard saying the opposite; a consumer that copied it
# would inherit the rule the writer had just dropped, and it would fail them on their own files.
# So the sweep here reports only what carries opinionate's own C8 stamp:
#   - no banner              -> the project's own file. Not ours, not a finding, not narrated.
#   - a banner, unmapped     -> an opinionate copy whose template retired upstream (M6), OR one a
#                               human placed or edited by hand. Both are REPORTED — reporting and
#                               deleting are different acts, and the writer is the one that must
#                               not delete a touched file (task 75); naming it is this guard's job.
for d in "${INLINE_OWNED_DIRS[@]}"; do
  [ -d "$CLAUDE_DIR/$d" ] || continue
  while IFS= read -r f; do
    rel="${f#$CLAUDE_DIR/}"
    grep -qxF -- "$rel" "$mapped" && continue
    # A symlink is never something this install wrote (the map's writer makes real copies only),
    # so it is the project's whatever it points at — and `grep` on a dangling one would error.
    [ -L "$f" ] && continue
    [ "$(count_banner "$f")" = "1" ] || {
      [ "$(count_banner "$f")" = "0" ] && continue
      printf 'FAIL  %-46s ORPHAN — carries opinionate banners the map does not name (hand-placed?)\n' "$rel"; fail=1
      continue
    }
    printf 'FAIL  %-46s ORPHAN — inlined copy with no template (retired upstream?)\n' "$rel"; fail=1
  done < <(find "$CLAUDE_DIR/$d" -type f -o -type l | sort)
done

# --- the map's two deliberate exclusions, which the banner sweep above cannot see ----------
# `scripts/inline-map.sh` names two things it must NEVER inline, and neither could ever carry a
# C8 banner: the settings fragment is JSON (no comment syntax) and the test fixtures are captured
# transcripts. The directory-scoped sweep used to catch a stray copy of either by accident; the
# banner rule cannot, so they are asserted by name rather than left to a side effect that just
# stopped happening. What each costs if it appears: a copy of the fragment is dead JSON the
# harness never reads and a second place for hook registrations to rot; a copy of the fixtures
# ships a consumer test data for a test they do not have.
for excluded in opinionate/hooks/settings.hooks.json opinionate/scripts/test-fixtures; do
  [ -e "$CLAUDE_DIR/$excluded" ] || continue
  printf 'FAIL  %-46s the inlining map excludes this deliberately — it must not be in the tree\n' "$excluded"; fail=1
done

# --- the merged settings.json (see the header note) -------------------------------------
FRAGMENT="$METHODOLOGY_DIR/hooks/settings.hooks.json"
SETTINGS="$CLAUDE_DIR/settings.json"
if [ ! -f "$FRAGMENT" ]; then
  printf 'FAIL  %-46s missing — nothing declares the hook registrations\n' "hooks/settings.hooks.json"; fail=1
elif [ ! -f "$SETTINGS" ]; then
  printf 'FAIL  %-46s missing — no hooks are registered, so the brief is never delivered\n' "settings.json"; fail=1
elif ! jq -e . "$SETTINGS" >/dev/null 2>&1; then
  printf 'FAIL  %-46s not valid JSON (Claude Code silently ignores a settings file that fails validation)\n' "settings.json"; fail=1
else
  if jq -e 'has("enabledPlugins")' "$SETTINGS" >/dev/null 2>&1; then
    printf 'FAIL  %-46s carries a retired plugin-form `enabledPlugins` entry (M6 stale artifact)\n' "settings.json"; fail=1
  fi
  while IFS= read -r evt; do
    [ -n "$evt" ] || continue
    if jq -e --arg e "$evt" --slurpfile f "$FRAGMENT" \
         '(.hooks[$e] // null) == $f[0].hooks[$e]' "$SETTINGS" >/dev/null 2>&1; then
      printf 'ok    %-46s hooks.%s matches the template fragment\n' "settings.json" "$evt"
    else
      printf 'FAIL  %-46s hooks.%s DIFFERS from the template fragment — a registration was\n' "settings.json" "$evt"
      printf '      changed or dropped; if it is a brief chunk, that part of the brief is silently undelivered\n'; fail=1
    fi
  done < <(jq -r '.hooks | keys[]?' "$FRAGMENT" 2>/dev/null)

  # ...and the other direction: an event the fragment does NOT declare, running one of our scripts.
  while IFS= read -r evt; do
    [ -n "$evt" ] || continue
    printf 'FAIL  %-46s hooks.%s is not an event opinionate declares, yet it registers a\n' "settings.json" "$evt"
    printf '      script from .claude/opinionate/ — a stale registration from a superseded fragment, or a\n'
    printf '      hand-edit. The script fires on a payload it was never written for, and no hook guard\n'
    printf '      looks at it: they all read their event list from the template fragment (M6).\n'
    fail=1
  done < <(jq -r --slurpfile f "$FRAGMENT" '
    (.hooks // {}) | to_entries[] as $e
    | select($f[0].hooks | has($e.key) | not)
    | $e.value[]? | .hooks[]?
    | select(.type == "command")
    | select(([.command] + (.args // []))
             | map(select(type == "string"))
             | any(index(".claude/opinionate/")))
    | $e.key
  ' "$SETTINGS" 2>/dev/null | sort -u)
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ this repo's .claude/ has drifted from methodology/ — it is no longer running the"
  echo "  methodology it ships. Re-inline with ./scripts/inline-methodology.sh (and make the"
  echo "  edit in methodology/, never in .claude/ — see §8-C11)."
  exit 1
fi
echo "✓ all ${checked} inlined file(s) match their methodology/ template (modulo the source banner),"
echo "  and settings.json carries the fragment's hook registrations verbatim"
