#!/usr/bin/env bash
# Test harness for the two things inline-methodology.sh does that are not a file copy:
#   1. merging `methodology/hooks/settings.hooks.json` into a consumer's `.claude/settings.json`;
#   2. the ORPHAN SWEEP — the one part of the writer that DELETES, and so the one part whose
#      worst failure is unrecoverable (see its own section at the bottom of this file).
# Both drive the real script; neither is visible to check-inlined-copies.sh's byte comparison.
#
# WHY IT NEEDS ITS OWN TEST. Every other inlined artifact is a byte-for-byte copy, so
# check-inlined-copies.sh can verify it by comparison. The settings file is *merged*: the
# fragment's hook registrations have to land in a file that already exists and belongs to the
# project, without trampling what the project put there. Three ways that goes wrong, all
# silent:
#   - the merge clobbers the consumer's own keys (permissions, model pins, memory settings) —
#     the install quietly breaks a repo it was supposed to join;
#   - the merge clobbers the consumer's own HOOK EVENTS — same, but worse, because a hook
#     that stops firing announces nothing;
#   - the retired plugin form's `enabledPlugins` entry survives — M6's stale-artifact rule,
#     and on a repo that still had a plugin it would double-inject the brief.
# None of these is visible to a byte comparison, and none produces an error.
#
# It drives the REAL script through METHODOLOGY_DIR / CLAUDE_DIR rather than re-implementing
# the jq expression: a test that re-implemented the merge would agree with itself forever.
#
# NEGATIVE CONTROL at the end: the assertions are re-run against a deliberately WRONG merged
# file, and must fail. Without that, a test whose jq lookups all silently returned null would
# report every property satisfied while checking nothing — the same blind-pass failure this
# repo's other guard's-guards exist to catch.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Overridable so a RED replay can point the same assertions at a pre-fix build of the writer
# (`git show <sha>:scripts/inline-methodology.sh`) instead of retelling what it would have done.
INLINER="${INLINER:-$DIR/inline-methodology.sh}"

fail=0; pass=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

ok()  { pass=$((pass + 1)); printf 'ok    %s\n' "$1"; }
bad() { fail=1; printf 'FAIL  %s\n' "$1"; }
chk() { # <label> <expected> <actual>
  if [ "$2" = "$3" ]; then ok "$1"; else bad "$1 — expected [$2], got [$3]"; fi
}

# --- a minimal but structurally real template tree -------------------------
M="$tmproot/methodology"; C="$tmproot/.claude"
mkdir -p "$M/hooks" "$M/docs" "$M/agents" "$M/commands" "$M/scripts" "$C"
printf '<!--\n  opinionate-source: unstamped (template)\n-->\nBODY\n' > "$M/OPINIONATE_MAIN_AGENT.md"
printf '#!/usr/bin/env bash\n# opinionate-source: unstamped (template)\necho hi\n' > "$M/hooks/h.sh"
printf '<!-- opinionate-source: unstamped (template) -->\n# Doc\n' > "$M/docs/d.md"
printf '#!/usr/bin/env bash\n# opinionate-source: unstamped (template)\necho walk\n' > "$M/scripts/inspect-agent.sh"
printf -- '---\nname: a\n---\n<!-- opinionate-source: unstamped (template) -->\nDEF\n' > "$M/agents/a.md"
printf -- '---\ndescription: c\n---\n<!-- opinionate-source: unstamped (template) -->\nCMD\n' > "$M/commands/c.md"
cat > "$M/hooks/settings.hooks.json" <<'JSON'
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
  },
  "recommended": {
    "worktree": { "baseRef": "head" },
    "autoMemoryEnabled": true,
    "autoMemoryDirectory": "./.opinionate/memory"
  }
}
JSON

# --- a consumer settings.json that already has a life of its own -----------
# Including a hook event opinionate does NOT declare, and a retired plugin entry to remove.
cat > "$C/settings.json" <<'JSON'
{
  "enabledPlugins": { "opinionate@opinionate": true },
  "worktree": { "baseRef": "default", "keepMe": 1 },
  "permissions": { "allow": ["Bash(ls:*)"] },
  "hooks": {
    "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "bash", "args": ["./mine.sh"] } ] } ],
    "SessionStart": [ { "matcher": "startup", "hooks": [ { "type": "command", "command": "bash", "args": ["./stale.sh"] } ] } ]
  }
}
JSON

METHODOLOGY_DIR="$M" CLAUDE_DIR="$C" "$INLINER" >/dev/null 2>&1
rc=$?
chk "the inliner completes on a tree of mixed executable and non-executable templates" 0 "$rc"

S="$C/settings.json"; F="$M/hooks/settings.hooks.json"
jq -e . "$S" >/dev/null 2>&1 && ok "merged settings.json is valid JSON" || bad "merged settings.json is not valid JSON"

# 1. the fragment's events land verbatim (the stale SessionStart entry is REPLACED, not appended)
for evt in SessionStart Stop; do
  if jq -e --arg e "$evt" --slurpfile f "$F" '.hooks[$e] == $f[0].hooks[$e]' "$S" >/dev/null 2>&1; then
    ok "hooks.$evt equals the fragment verbatim"
  else
    bad "hooks.$evt does not equal the fragment"
  fi
done
chk "the consumer's stale SessionStart entry was replaced, not appended" \
  "1" "$(jq '.hooks.SessionStart | length' "$S")"
chk "both registered chunks survive the merge" \
  "2" "$(jq '.hooks.SessionStart[0].hooks | length' "$S")"

# 2. the consumer's own hook event is untouched
chk "the consumer's own PreToolUse hook survives" \
  "./mine.sh" "$(jq -r '.hooks.PreToolUse[0].hooks[0].args[0]' "$S")"

# 3. the consumer's own non-hook keys are untouched
chk "the consumer's own permissions key survives" "Bash(ls:*)" "$(jq -r '.permissions.allow[0]' "$S")"
chk "the consumer's own worktree.baseRef is NOT clobbered by the recommendation" \
  "default" "$(jq -r '.worktree.baseRef' "$S")"
chk "a sibling key inside the same object survives the leaf-path fill" \
  "1" "$(jq -r '.worktree.keepMe' "$S")"
chk "a recommended leaf the consumer never set IS filled in" \
  "./.opinionate/memory" "$(jq -r '.autoMemoryDirectory' "$S")"
chk "and so is the other one" "true" "$(jq -r '.autoMemoryEnabled' "$S")"

# 4. the retired plugin form's entry is dropped (M6)
chk "enabledPlugins is removed" "false" "$(jq 'has("enabledPlugins")' "$S")"

# 5. idempotence: running twice changes nothing (the install is desired-state, and re-running
#    it IS the audit — a merge that accumulated entries would grow the file every reconcile)
before="$(jq -S . "$S")"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$C" "$INLINER" >/dev/null 2>&1
chk "re-running the inliner leaves settings.json byte-identical" "$before" "$(jq -S . "$S")"

# --- the STAMP must name the UPSTREAM ORIGIN --------------------------------------------------
# The copy leaves the repo where `docs/decisions/…`, `goals/GOALS.md` and `scripts/check-*.sh`
# exist and lands in a tree that has none of them, so every repo-relative path the corpus cites
# arrives unresolvable (field audit 2026-08-24, finding I-11: 37 such citations plus 3 hard
# broken relative links, in a class hash-matching structurally cannot see — every copy was
# byte-perfect). The banner is where that is answered, because it is the one line the inliner
# writes into EVERY copy and the one line a reader of the copy has already loaded (K6: a link is
# not a load). So the stamp must carry the origin the paths resolve against, and say that they
# are not this project's — checked here on a real written copy, in each of the three banner
# forms (markdown comment, shell comment, def-after-frontmatter), because a rewrite that only
# worked for one of them would still ship two-thirds of the corpus bare.
stamped=0; unstamped_forms=""
for f in "$C/opinionate/docs/d.md" "$C/opinionate/hooks/h.sh" "$C/agents/a.md"; do
  line="$(grep -E -- '^[[:space:]]*(#|<!--)?[[:space:]]*opinionate-source:' "$f" | head -1)"
  if printf '%s' "$line" | grep -qE 'https?://' \
     && printf '%s' "$line" | grep -qi 'upstream'; then
    stamped=$((stamped + 1))
  else
    unstamped_forms="$unstamped_forms $f"
  fi
done
if [ "$stamped" -eq 3 ]; then
  ok "the stamp names the upstream origin in all three banner forms (md comment, sh comment, def)"
else
  bad "the stamp names no upstream origin in:$unstamped_forms — cited repo-relative paths are unresolvable in a consumer"
fi

# --- an OLD-FORMAT stamp on an UNCHANGED body is upgraded in place, provenance intact ---------
# These two rules collide, and the collision is the whole case. A copy whose body already matches
# its template is left alone, stamp included, because re-stamping it with today's SHA would claim
# it was refreshed from a revision it never saw. But the ORIGIN clause is not a fact about the
# revision — it is a fact about the format — so a copy carrying the old bare stamp would keep it
# forever, and on a real reconcile that is not an edge case: 43 of this repo's own 46 copies had
# unchanged bodies the day the clause was introduced. Upgrade the banner, keep the tag, SHA and
# date exactly as they were: the reader learns where the cited paths live without being told a
# lie about where the bytes came from.
u="$tmproot/upgrade"; mkdir -p "$u/.claude/opinionate/docs"
printf '<!-- opinionate-source: v0 (deadbee, 2026-01-01) -->\n# Doc\n' > "$u/.claude/opinionate/docs/d.md"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$u/.claude" "$INLINER" >/dev/null 2>&1
up_line="$(head -1 "$u/.claude/opinionate/docs/d.md")"
if printf '%s' "$up_line" | grep -qE 'https?://' && printf '%s' "$up_line" | grep -q 'v0 (deadbee, 2026-01-01)'; then
  ok "an old-format stamp on an unchanged body gains the origin and keeps its tag/SHA/date"
else
  bad "old-format stamp not upgraded in place (got: $up_line)"
fi

# --- the RECOMMENDED block, on a consumer that has expressed no preference ------------------
# `recommended` is the second thing in the fragment that is not a file copy, and its merge rule is
# the OPPOSITE of the hooks rule: hook events opinionate declares are written verbatim, because a
# half-registered brief is a broken install; recommended settings are filled in only where the
# project has said nothing, because a project that set `baseRef: "default"` on purpose made a
# choice and an install that silently flips it is the ownership violation the rev-6 conduct rule
# exists to forbid, pointed the other way. The case above covers disagreement; this one covers
# silence, and the two together are what make "fill, never clobber" a measured property rather
# than a claim.
C2="$tmproot/.claude2"; mkdir -p "$C2"
printf '{}\n' > "$C2/settings.json"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$C2" "$INLINER" >/dev/null 2>&1
S2="$C2/settings.json"
chk "an empty consumer receives worktree.baseRef" "head" "$(jq -r '.worktree.baseRef' "$S2")"
chk "an empty consumer receives autoMemoryEnabled" "true" "$(jq -r '.autoMemoryEnabled' "$S2")"
chk "an empty consumer receives autoMemoryDirectory" "./.opinionate/memory" "$(jq -r '.autoMemoryDirectory' "$S2")"
chk "the recommended block itself is NOT written into the consumer's settings" \
  "false" "$(jq 'has("recommended")' "$S2")"
# A consumer that turned a recommendation OFF on purpose: `false` is a decision, not an absence,
# and a fill rule keyed on truthiness rather than on presence would silently re-enable it.
C3="$tmproot/.claude3"; mkdir -p "$C3"
printf '{"autoMemoryEnabled": false}\n' > "$C3/settings.json"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$C3" "$INLINER" >/dev/null 2>&1
chk "a recommendation the consumer explicitly set to false stays false" \
  "false" "$(jq -r '.autoMemoryEnabled' "$C3/settings.json")"

# --- NEGATIVE CONTROL: the same assertions against a deliberately wrong file must FAIL ---
W="$tmproot/wrong.json"
jq 'del(.hooks.SessionStart[0].hooks[1]) | . + {enabledPlugins:{x:true}} | del(.permissions)' "$S" > "$W"
neg=0
jq -e --slurpfile f "$F" '.hooks.SessionStart == $f[0].hooks.SessionStart' "$W" >/dev/null 2>&1 || neg=$((neg + 1))
[ "$(jq 'has("enabledPlugins")' "$W")" = "true" ] && neg=$((neg + 1))
[ "$(jq -r '.permissions.allow[0]' "$W")" = "null" ] && neg=$((neg + 1))
if [ "$neg" -eq 3 ]; then
  ok "negative control: all three assertions detect a deliberately broken merge"
else
  bad "negative control: only $neg of 3 assertions reacted to a broken merge — they are not measuring what they claim"
fi

# --- A FAILED MERGE MUST BE FATAL (round 2, non-blocking (a)) --------------------------------
# `jq ... > "$tmp" && mv "$tmp" "$SETTINGS"` hides a failure twice over: `&&` short-circuits, and a
# non-final `&&` member does not trip `set -e` either — so a jq parse error left settings.json
# untouched while the script exited 0 and printed "merged hook registrations into …". That is the
# worst shape an install failure can take: the brief is never delivered, and the run says it was.
# Task 78's item 12a widened the surface that can trip it — the merge now reads a `recommended`
# block as well as `.hooks` — so both inputs get a fixture. Three assertions each, because
# "exited non-zero" alone would pass for a script that failed AFTER clobbering the file.
merge_fatal_case() { # <label> <settings-content> <fragment-content> [expect-substr] [forbid-substr]
  local label="$1" scontent="$2" fcontent="$3" expect="${4:-}" forbid="${5:-}"
  local root="$tmproot/fatal-$RANDOM" m="" c=""
  m="$root/methodology"; c="$root/.claude"
  mkdir -p "$m/hooks" "$c"
  printf '%s' "$fcontent" > "$m/hooks/settings.hooks.json"
  printf '%s' "$scontent" > "$c/settings.json"
  local before out rc
  before="$(cat "$c/settings.json")"
  out="$(METHODOLOGY_DIR="$m" CLAUDE_DIR="$c" "$INLINER" 2>&1)"; rc=$?
  if [ "$rc" -eq 0 ]; then
    bad "$label — the inliner exited 0 on a merge that could not happen"
  else
    ok "$label — the inliner exits non-zero"
  fi
  case "$out" in
    *"merged hook registrations"*) bad "$label — it still reported a successful merge" ;;
    *) ok "$label — it does not claim to have merged" ;;
  esac
  chk "$label — settings.json is left exactly as it was, never half-written" \
    "$before" "$(cat "$c/settings.json")"
  if [ -n "$expect" ]; then
    case "$out" in
      *"$expect"*) ok "$label — message names the reachable cause ('$expect')" ;;
      *) bad "$label — message does not contain '$expect' — got: $out" ;;
    esac
  fi
  if [ -n "$forbid" ]; then
    case "$out" in
      *"$forbid"*) bad "$label — message wrongly claims '$forbid'" ;;
      *) ok "$label — message does not misattribute the cause as '$forbid'" ;;
    esac
  fi
}
merge_fatal_case "a consumer settings.json that is not valid JSON" \
  '{ this is not json' \
  '{"hooks":{"Stop":[]},"recommended":{"a":1}}' \
  "settings.json is not valid JSON" "TYPE COLLISION"
merge_fatal_case "a settings FRAGMENT that is not valid JSON (12a widened what can trip this)" \
  '{"hooks":{}}' \
  '{"hooks":{"Stop":[]},"recommended":{"a":1}' \
  "settings.hooks.json is not valid JSON" "TYPE COLLISION"

# --- BOTH FILES VALID JSON, MERGE STILL FAILS: a TYPE COLLISION, not an invalid-JSON claim -------
# `fill_absent_leaves` walks the fragment's `recommended` leaves and `setpath`s through the
# consumer's matching path. Both files here are syntactically valid JSON — jq parses each on its
# own without complaint — but the consumer's `worktree` is a STRING where the fragment expects an
# object to fill `worktree.baseRef` into, which is a real, reachable jq runtime error ("Cannot
# index string with string ..."), never a parse failure. The old message ("one of them is not
# valid JSON") sent the reader to check syntax that was never broken, past the file that actually
# needs a decision. The fixed message names the collision first and hands back jq's own error.
merge_fatal_case "a consumer settings.json with a TYPE COLLISION on a recommended leaf (both files parse fine)" \
  '{"worktree":"not-an-object"}' \
  '{"hooks":{"Stop":[]},"recommended":{"worktree":{"baseRef":"head"}}}' \
  "both files are valid JSON" "is not valid JSON"

# --- the orphan sweep: OWNERSHIP IS THE BANNER, NEVER THE DIRECTORY --------------------
# The sweep used to delete every file in an owned dir the map does not name. The first
# real-consumer run (task 74, finding P-1) evidenced that deleting a project's own agent defs —
# `agents/argent-environment-inspector.md` and `agents/references/quality-control-checklist.md`
# vanished from a sandbox copy of a real repo. `.claude/agents/` is a SHARED directory: the
# harness reads every def in it, opinionate's and the project's alike, so "in an owned dir"
# says nothing about who wrote a file. The C8 provenance banner does — it is on every file the
# inliner wrote and on nothing else.
#
# One fixture per class, because the four outcomes are different and only ONE is a deletion:
#   - no banner            -> the project's own file: survive, byte-identical, untouched
#   - a clean single stamp -> an opinionate copy whose template retired: remove (M6)
#   - a banner that is not a clean stamp -> a human has been in this file: REPORT, never delete
#   - a symlink            -> not a copy this script wrote, whatever it points at: REPORT,
#                             never follow, never delete — and never replace with a real file
# The last two are where the asymmetry bites: a stale file left behind is noise a guard will
# name, a deleted one is lost work. So the sweep deletes only what it can prove it wrote, and
# judging a touched copy is the drift guard's job and the human's call, not the writer's.
#
# The symlink class is not hypothetical padding: `.claude/agents/shared-def.md -> ../shared-def.md`
# is the monorepo shape — one def authored once and linked into the harness's directory — and it
# is the shape of repo that produced P-1. Its fixture deliberately points at a target that DOES
# carry a clean stamp, so a writer that grepped through the link instead of testing `-L` first
# would delete a file living outside the swept directory entirely.
seed_sweep_fixtures() { # <claude-dir>
  local c="$1"
  mkdir -p "$c/agents/references" "$c/opinionate/docs"
  # (a) project-owned, no banner anywhere — the P-1 casualties, by name
  printf -- '---\nname: argent-environment-inspector\n---\nPROJECT DEF\n' \
    > "$c/agents/argent-environment-inspector.md"
  printf '# Quality control checklist\nPROJECT REFERENCE\n' \
    > "$c/agents/references/quality-control-checklist.md"
  # (b) opinionate copies whose templates are gone from the map — properly stamped, so the
  #     sweep can prove it wrote them. One per owned dir shape, to show the rule is not
  #     agents-only.
  printf -- '---\nname: retired\n---\n<!-- opinionate-source: v1 (abc1234, 2026-01-01) -->\nOLD DEF\n' \
    > "$c/agents/retired.md"
  printf '<!-- opinionate-source: v1 (abc1234, 2026-01-01) -->\n# Retired doc\n' \
    > "$c/opinionate/docs/retired.md"
  # (c) banner-carrying but hand-touched: an unstamped hand-placement, and a double-stamped
  #     file. Both say a human put this here by hand; neither is a copy this script wrote.
  printf -- '---\nname: hand-placed\n---\n<!-- opinionate-source: unstamped (reference implementation) -->\nHAND PLACED\n' \
    > "$c/agents/hand-placed.md"
  printf -- '---\nname: double\n---\n<!-- opinionate-source: v1 (abc1234, 2026-01-01) -->\n<!-- opinionate-source: v2 (def5678, 2026-02-02) -->\nEDITED\n' \
    > "$c/agents/double-stamped.md"
  # (d) the monorepo shape: a def authored elsewhere and LINKED into agents/. The target
  #     carries a clean stamp on purpose — it is the discriminator between a writer that
  #     tests `-L` first and one that greps through the link and deletes what it finds.
  printf -- '---\nname: shared-def\n---\n<!-- opinionate-source: v1 (abc1234, 2026-01-01) -->\nSHARED\n' \
    > "$c/shared-def.md"
  ln -sfn ../shared-def.md "$c/agents/shared-def.md"
}

seed_sweep_fixtures "$C"
own_a="$(shasum "$C/agents/argent-environment-inspector.md" | cut -d' ' -f1)"
own_b="$(shasum "$C/agents/references/quality-control-checklist.md" | cut -d' ' -f1)"
own_c="$(shasum "$C/agents/hand-placed.md" | cut -d' ' -f1)"
own_d="$(shasum "$C/agents/double-stamped.md" | cut -d' ' -f1)"
own_e="$(shasum "$C/shared-def.md" | cut -d' ' -f1)"

sweep_out="$tmproot/sweep.out"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$C" "$INLINER" > "$sweep_out" 2>&1

# (a) project-owned files survive, and survive UNCHANGED — existence alone would pass even if
#     the sweep had rewritten them
chk "a project-owned agent def with no banner survives the sweep" \
  "$own_a" "$(shasum "$C/agents/argent-environment-inspector.md" 2>/dev/null | cut -d' ' -f1)"
chk "a project-owned file nested under agents/ survives the sweep" \
  "$own_b" "$(shasum "$C/agents/references/quality-control-checklist.md" 2>/dev/null | cut -d' ' -f1)"

# (b) stale opinionate copies are still removed — the sweep must not be defanged into a no-op
chk "a stale opinionate copy (banner, no longer mapped) is removed from agents/" \
  "gone" "$([ -e "$C/agents/retired.md" ] && echo present || echo gone)"
chk "a stale opinionate copy is removed from an opinionate-owned dir too" \
  "gone" "$([ -e "$C/opinionate/docs/retired.md" ] && echo present || echo gone)"

# (c) hand-touched copies are reported, not deleted
chk "a banner-carrying but unstamped (hand-placed) file is not deleted" \
  "$own_c" "$(shasum "$C/agents/hand-placed.md" 2>/dev/null | cut -d' ' -f1)"
chk "a double-stamped (hand-edited) file is not deleted" \
  "$own_d" "$(shasum "$C/agents/double-stamped.md" 2>/dev/null | cut -d' ' -f1)"
# The report must be a report, not the removal line naming the same path — a bare
# "does the path appear in the output" grep is satisfied by `removing orphan: <path>`, i.e.
# by the exact behaviour these fixtures exist to forbid.
for f in hand-placed double-stamped; do
  if grep -F -- "agents/$f.md" "$sweep_out" | grep -qv '^removing orphan:'; then
    ok "the sweep REPORTS agents/$f.md on a line that is not a removal"
  else
    bad "the sweep did not report agents/$f.md except (at most) as a removal — a silent skip is not a report, and a removal is the bug"
  fi
done
# and a survivor the sweep had no business mentioning stays out of the output: a writer that
# "reported" everything it walked past would satisfy the two checks above while telling the
# reader nothing.
if grep -q "argent-environment-inspector" "$sweep_out"; then
  bad "the sweep named a plainly project-owned file — the report would drown in the project's own tree"
else
  ok "the sweep says nothing about a plainly project-owned file"
fi

# (d) a symlink survives AS A SYMLINK, its target is untouched, and it is reported. Three
#     separate questions: "still there" would pass if the writer replaced the link with a real
#     copy, and both would pass while the link's target had been deleted out from under it.
chk "a symlink in agents/ is still a symlink after the sweep (not deleted, not replaced by a copy)" \
  "symlink" "$([ -L "$C/agents/shared-def.md" ] && echo symlink || echo "not-a-symlink")"
chk "the symlink still points where it did" \
  "../shared-def.md" "$(readlink "$C/agents/shared-def.md" 2>/dev/null)"
chk "the symlink's target — stamped, and outside the swept dir — is untouched" \
  "$own_e" "$(shasum "$C/shared-def.md" 2>/dev/null | cut -d' ' -f1)"
if grep -F -- "agents/shared-def.md" "$sweep_out" | grep -qv '^removing orphan:'; then
  ok "the sweep REPORTS agents/shared-def.md on a line that is not a removal"
else
  bad "the sweep did not report agents/shared-def.md except (at most) as a removal"
fi

# (e) the sweep is still idempotent with the fixtures in place (the survivors must not start
#     churning on every reconcile)
sweep_out2="$tmproot/sweep2.out"
METHODOLOGY_DIR="$M" CLAUDE_DIR="$C" "$INLINER" > "$sweep_out2" 2>&1
chk "re-running with project-owned files present still leaves them untouched" \
  "$own_a" "$(shasum "$C/agents/argent-environment-inspector.md" 2>/dev/null | cut -d' ' -f1)"

# --- NEGATIVE CONTROL for the sweep: the three predicates must react to a wrong outcome ---
NEG="$tmproot/neg-claude"
mkdir -p "$NEG"
seed_sweep_fixtures "$NEG"
rm -f "$NEG/agents/argent-environment-inspector.md"   # the P-1 breach
rm -f "$NEG/agents/shared-def.md"                     # the link followed/clobbered
cp "$NEG/shared-def.md" "$NEG/agents/shared-def.md"   #   and replaced with a real copy,
rm -f "$NEG/shared-def.md"                            #   its target resolved away and deleted
                                                      # (retired.md deliberately left in place)
sneg=0
[ -e "$NEG/agents/argent-environment-inspector.md" ] || sneg=$((sneg + 1))
[ -e "$NEG/agents/retired.md" ] && sneg=$((sneg + 1))
[ -L "$NEG/agents/shared-def.md" ] || sneg=$((sneg + 1))
[ -e "$NEG/shared-def.md" ] || sneg=$((sneg + 1))
: > "$tmproot/empty.out"
grep -q "hand-placed" "$tmproot/empty.out" || sneg=$((sneg + 1))
if [ "$sneg" -eq 5 ]; then
  ok "negative control: the sweep assertions detect a deleted project file, a surviving stale copy, a symlink replaced by a copy, a resolved-and-deleted target, and a missing report"
else
  bad "negative control: only $sneg of 5 sweep assertions reacted — they are not measuring what they claim"
fi

# --- an unrecognised argument is rejected loud, not silently ignored (79's reviewer) -------------
# `inline-methodology.sh --write-manifest` used to run the whole inliner and report success while
# never touching the alignment-node manifest that flag actually belongs to
# (scripts/check-alignment-node.sh) — a plausible-looking command that quietly did the wrong
# thing. It must now refuse with usage and exit 2, and the usage must name the REAL two-command
# procedure (RUNBOOKS.md:33) so a reader who typed the wrong command sees the right one.
root="$tmproot/argcheck"; m="$root/methodology"; c="$root/.claude"
mkdir -p "$m/hooks" "$c"
printf '{"hooks":{"Stop":[]}}' > "$m/hooks/settings.hooks.json"
printf '{}' > "$c/settings.json"
before="$(cat "$c/settings.json")"
out="$(METHODOLOGY_DIR="$m" CLAUDE_DIR="$c" "$INLINER" --write-manifest 2>&1)"; rc=$?
chk "an unrecognised argument exits 2 (usage, not success/failure)" "2" "$rc"
# TIGHTENED (round-2 review, non-blocking note 2): the fallback arm used to accept any usage
# that merely mentioned check-alignment-node.sh, even one that never named this script at all.
# One assertion, requiring BOTH commands of the real procedure in order.
case "$out" in
  *"inline-methodology.sh"*"check-alignment-node.sh --write-manifest"*)     ok "usage names both commands of the real two-command procedure" ;;
  *) bad "usage does not name the two-command procedure (RUNBOOKS.md:33) — got: $out" ;;
esac
chk "settings.json is left untouched — an unknown argument must not run the inliner at all"   "$before" "$(cat "$c/settings.json")"

# --help is a DELIBERATE exit: usage, but exit 0 rather than 2 — it is a request for help, not a
# mistake, and treating it as an error is the kind of thing a reader notices and resents.
help_out="$(METHODOLOGY_DIR="$m" CLAUDE_DIR="$c" "$INLINER" --help 2>&1)"; help_rc=$?
chk "--help exits 0 (a request for help is not an error)" "0" "$help_rc"
case "$help_out" in
  *"inline-methodology.sh"*"check-alignment-node.sh --write-manifest"*)     ok "--help's usage also names both commands of the real two-command procedure" ;;
  *) bad "--help usage does not name the two-command procedure — got: $help_out" ;;
esac
chk "--help leaves settings.json untouched too" "$before" "$(cat "$c/settings.json")"

echo
if [ "$fail" -ne 0 ]; then echo "✗ inline-methodology.sh merge tests FAILED"; exit 1; fi
echo "✓ all $pass settings-merge tests pass"
