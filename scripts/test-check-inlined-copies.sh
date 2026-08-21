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
  # settings fragment — deliberately NOT copied beside the tree (it is MERGED into
  # settings.json), so every case carries both the fragment and the merged result. A fixture
  # whose fragment was an empty {"hooks":{}} could not tell a guard that compares the two from
  # a guard that compares nothing.
  cat > "$m/hooks/settings.hooks.json" <<'JSON'
{
  "hooks": {
    "SessionStart": [
      { "matcher": "startup", "hooks": [
        { "type": "command", "command": "bash", "args": [".claude/opinionate/hooks/h.sh", "1"] },
        { "type": "command", "command": "bash", "args": [".claude/opinionate/hooks/h.sh", "2"] }
      ] }
    ],
    "Stop": [
      { "matcher": "", "hooks": [ { "type": "command", "command": "bash", "args": [".claude/opinionate/hooks/ctx.sh"] } ] }
    ]
  }
}
JSON
  # the merged consumer settings: the fragment's hooks verbatim, plus this project's own keys
  jq '{worktree:{baseRef:"head"}, autoMemoryEnabled:true} + .' "$m/hooks/settings.hooks.json" > "$d/settings.json"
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

# --- an orphan copy whose template is gone (a retired def left behind). NEGATIVE CONTROL on the
#     banner rule above: narrowing the sweep to banner-carrying files must not defang it into a
#     no-op — a retired opinionate copy still has to be named (M6). ---
make_case orphan
printf -- '---\nname: z\n---\n<!-- opinionate-source: v0 (abc1234, 2026-08-21) -->\n\nOLD\n' > "$tmproot/orphan/.claude/agents/z.md"
expect_fail "inlined copy with no template (retired upstream, left behind)" orphan

# --- a project's OWN file in a shared dir: NOT an orphan (task 77, closing task 75's carried
#     flag). `.claude/agents/` is shared — the harness reads every def in it, opinionate's and
#     the project's alike — so "unmapped file in an owned dir" was never a statement about who
#     wrote the file. Task 75 taught the WRITER that ownership is the banner and never the
#     directory (its sweep deletes only what carries its own stamp); this guard was left behind
#     saying the opposite, and a consumer copying it would inherit the rule the writer dropped.
#     The names are the two files task 74's sandbox actually lost (finding P-1). ---
make_case projectowned
printf -- '---\nname: argent-environment-inspector\ndescription: The project\047s own def.\n---\n\nBody.\n' \
  > "$tmproot/projectowned/.claude/agents/argent-environment-inspector.md"
mkdir -p "$tmproot/projectowned/.claude/agents/references"
printf -- '# Quality control checklist\n\nThe project\047s own reference material.\n' \
  > "$tmproot/projectowned/.claude/agents/references/quality-control-checklist.md"
expect_pass "a project-owned file with no banner in a map-owned dir is not an orphan" projectowned

# --- an unstamped copy: byte-identical body, but no provenance (C8) ---
make_case unstamped
printf '<!-- opinionate-source: unstamped (template) -->\n# Doc\n' > "$tmproot/unstamped/.claude/opinionate/docs/d.md"
expect_fail "copy carries the template placeholder instead of a real stamp" unstamped

# --- a copy with NO banner line at all ---
make_case nobanner
printf '# Doc\n' > "$tmproot/nobanner/.claude/opinionate/docs/d.md"
expect_fail "copy carries no source banner at all" nobanner

# --- an unmapped copy carrying a HAND-PLACED banner (the `unstamped` placeholder): still a
#     finding here. The writer keeps such a file (task 75: a touched copy is the human's call,
#     and deleting one is unrecoverable); the guard's job is the opposite — name it. Reporting
#     and deleting are different acts, and only one of them is destructive. ---
make_case handplaced
printf -- '---\nname: z\n---\n<!-- opinionate-source: unstamped (template) -->\n\nOLD\n' > "$tmproot/handplaced/.claude/agents/z.md"
expect_fail "an unmapped copy carrying a hand-placed opinionate banner is reported" handplaced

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

# ...and if one IS copied in, it is a finding. Neither of the map's two deliberate exclusions can
# carry a C8 banner (JSON has no comments; the fixtures are captured transcripts), so the
# banner-scoped orphan sweep cannot see them — they are asserted by name.
make_case fixturecopied
mkdir -p "$tmproot/fixturecopied/.claude/opinionate/scripts/test-fixtures"
printf '{"type":"user"}\n' > "$tmproot/fixturecopied/.claude/opinionate/scripts/test-fixtures/t.jsonl"
expect_fail "upstream-only test fixtures copied into the inlined tree" fixturecopied

# --- and the settings fragment is merged, never copied ---
make_case fragment
mkdir -p "$tmproot/fragment/.claude/opinionate/hooks"
printf '{"hooks":{}}\n' > "$tmproot/fragment/.claude/opinionate/hooks/settings.hooks.json"
expect_fail "settings fragment copied into the tree (it is merged, not inlined)" fragment

# ===========================================================================
# The MERGED settings file — the one inlined artifact that is not a file copy.
# A hand-edit here is invisible to every byte comparison above, and its worst form is
# silent: drop chunk 6's registration and the brief's tail simply stops being delivered,
# while the copy guard prints "all 46 match" and the size guard still passes because each
# surviving chunk is individually under cap.
# ===========================================================================
make_case hooksdrift
jq 'del(.hooks.SessionStart[0].hooks[1])' "$tmproot/hooksdrift/.claude/settings.json" > "$tmproot/hooksdrift/.claude/settings.json.tmp"
mv "$tmproot/hooksdrift/.claude/settings.json.tmp" "$tmproot/hooksdrift/.claude/settings.json"
expect_fail "a registered chunk deleted from the merged settings.json" hooksdrift

make_case hookevtmissing
jq 'del(.hooks.Stop)' "$tmproot/hookevtmissing/.claude/settings.json" > "$tmproot/hookevtmissing/.claude/settings.json.tmp"
mv "$tmproot/hookevtmissing/.claude/settings.json.tmp" "$tmproot/hookevtmissing/.claude/settings.json"
expect_fail "a whole hook event dropped from the merged settings.json" hookevtmissing

make_case hookargdrift
jq '.hooks.SessionStart[0].hooks[0].args[0] = ".claude/opinionate/hooks/WRONG.sh"' "$tmproot/hookargdrift/.claude/settings.json" > "$tmproot/hookargdrift/.claude/settings.json.tmp"
mv "$tmproot/hookargdrift/.claude/settings.json.tmp" "$tmproot/hookargdrift/.claude/settings.json"
expect_fail "a hook arg edited in the merged settings.json" hookargdrift

make_case nosettings
rm "$tmproot/nosettings/.claude/settings.json"
expect_fail "no settings.json at all (nothing registers the hooks)" nosettings

make_case plugleftover
jq '. + {enabledPlugins:{"opinionate@opinionate":true}}' "$tmproot/plugleftover/.claude/settings.json" > "$tmproot/plugleftover/.claude/settings.json.tmp"
mv "$tmproot/plugleftover/.claude/settings.json.tmp" "$tmproot/plugleftover/.claude/settings.json"
expect_fail "a retired plugin-form enabledPlugins entry left in settings.json (M6 stale artifact)" plugleftover

# NEGATIVE CONTROL on the settings comparison: a project's OWN keys and its OWN extra hook
# events must NOT be flagged. A guard that demanded whole-file equality with the fragment
# would fail here — and would be unusable in any real consumer, which has settings of its own.
make_case ownkeys
jq '. + {permissions:{allow:["Bash(ls:*)"]}} | .hooks.PreToolUse = [{matcher:"Bash",hooks:[{type:"command",command:"bash",args:["./mine.sh"]}]}]'   "$tmproot/ownkeys/.claude/settings.json" > "$tmproot/ownkeys/.claude/settings.json.tmp"
mv "$tmproot/ownkeys/.claude/settings.json.tmp" "$tmproot/ownkeys/.claude/settings.json"
expect_pass "the project's own settings keys and own hook events are left alone" ownkeys

# --- ORPHAN HOOK *EVENTS*: the other direction of the per-event comparison (task 64's reviewer) ---
# The comparison above is per event the FRAGMENT declares, which is deliberate — a consumer's
# settings.json is its own file and demanding whole-file equality would be unusable. But it leaves
# one direction unwatched: an event opinionate does NOT declare, registering an opinionate SCRIPT.
# That is a stale registration from a superseded fragment, or a hand-edit, and it is worse than an
# unregistered chunk: the script runs on an event it was never written for, on a payload shaped
# differently from the one it parses, and NONE of the hook guards ever look at it — they all read
# the fragment's event list. `PreToolUse` is used here because it is a real event with a real
# payload, and because the case immediately above proves the check discriminates: a PROJECT's own
# script on the same undeclared event must still pass.
make_case orphanevent
jq '.hooks.PreToolUse = [{matcher:"Bash",hooks:[{type:"command",command:"bash",args:[".claude/opinionate/hooks/h.sh","1"]}]}]' \
  "$tmproot/orphanevent/.claude/settings.json" > "$tmproot/orphanevent/.claude/settings.json.tmp"
mv "$tmproot/orphanevent/.claude/settings.json.tmp" "$tmproot/orphanevent/.claude/settings.json"
expect_fail "an undeclared hook event registering an OPINIONATE script (orphan registration)" orphanevent

# --- symlinked copy: the branch existed but nothing exercised it, and a symlink passes a
#     byte comparison while defeating the entire point of the dogfood (§8-C11 rejected it) ---
make_case symlinked
rm "$tmproot/symlinked/.claude/opinionate/docs/d.md"
ln -s "$tmproot/symlinked/methodology/docs/d.md" "$tmproot/symlinked/.claude/opinionate/docs/d.md"
expect_fail "an inlined copy replaced by a symlink to its template" symlinked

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
