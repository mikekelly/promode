#!/usr/bin/env bash
# Exactly WHICH pieces of a Claude Code opinionate install does Grok pick up by default?
#
# This is the cross-harness-bleed measurement, and it is the probe that has to run before
# anyone points Grok at a real opinionate repo. Grok's Claude compatibility is ON by default and
# scans Claude-shaped paths, so a repo carrying a Claude Code install is ALREADY partly
# loaded by Grok the first time someone runs `grok` in it — nobody opted in. The
# cross-harness constraint in the root CLAUDE.md ("each file may carry only what is safe
# under the union of its readers' semantics") is unenforceable until the union is measured
# rather than guessed, and the *shape* of the bleed decides it: an orientation file read by
# two harnesses is one problem, an agent definition silently becoming a spawnable Grok
# subagent type is a different one.
#
# The claim under test is the survey's summary sentence: "Grok reads CLAUDE.md,
# .claude/rules/, ~/.claude/hooks.json and .claude/skills trees by default."
#
# FREE, and deliberately so: `grok inspect --json` enumerates every discovered surface with
# its vendor tag and source path, which is a complete answer with no model call, no tokens,
# and — the point — no session that could act on what it slurped.
#
# TWO FIXTURES, BOTH FAKE. The project is a scratch repo shaped like an opinionate Claude
# install; the user level is a scratch `HOME` carrying a fake `~/.claude`. The real
# `~/.claude` is never read (the suite always runs with HOME redirected) and never written.
# Without the fake user level, half the answer — what Grok takes from the USER's Claude
# install — would be unmeasurable without reading this machine's private config.
#
# This is also the one probe that restores Grok's default compat settings (every other probe
# turns compat off to stay isolated); measuring the out-of-the-box behaviour is its subject.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M6/K1 cross-harness bleed (Grok reads Claude-shaped installs) · survey §2 'Notes for the constraints files'"
CLAIM="With compatibility at its defaults, Grok picks up a Claude Code install's CLAUDE.md, .claude/rules/, .claude/skills/, .claude/agents/ and ~/.claude/hooks.json."

proj="$(grok_project compat-bleed)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
grok_compat_default "$proj"                     # the subject: shipped defaults, not our isolation
fake="$(_grok_fakehome_for "$proj")"

# --- project level: a repo shaped like an opinionate Claude Code install -------------------
mkdir -p "$proj/.claude/rules" "$proj/.claude/agents" "$proj/.claude/commands" \
         "$proj/.claude/skills/probe-skill" "$proj/.claude/hooks"
printf '# Project\nP_CLAUDEMD\n'                                   > "$proj/CLAUDE.md"
printf 'P_DOTCLAUDE_CLAUDEMD\n'                                    > "$proj/.claude/CLAUDE.md"
printf 'P_RULES\n'                                                 > "$proj/.claude/rules/one.md"
printf -- '---\nname: p-cc-agent\ndescription: project claude agent\n---\nP_AGENTDEF\n' \
                                                                   > "$proj/.claude/agents/p-cc-agent.md"
printf -- '---\nname: p-cc-skill\ndescription: project claude skill\n---\nP_SKILL\n' \
                                                                   > "$proj/.claude/skills/probe-skill/SKILL.md"
printf -- '---\ndescription: project claude command\n---\nP_COMMAND\n' \
                                                                   > "$proj/.claude/commands/p-cc-command.md"
printf '{"hooks":{"SessionStart":[{"matcher":"","hooks":[{"type":"command","command":"echo P_SETTINGS_HOOK"}]}]}}\n' \
                                                                   > "$proj/.claude/settings.json"

# --- user level: a fake ~/.claude ------------------------------------------------------
mkdir -p "$fake/.claude/rules" "$fake/.claude/agents" "$fake/.claude/skills/u-skill"
printf 'U_CLAUDEMD\n'                                              > "$fake/.claude/CLAUDE.md"
printf 'U_RULES\n'                                                 > "$fake/.claude/rules/r.md"
printf -- '---\nname: u-cc-agent\ndescription: user claude agent\n---\nU_AGENTDEF\n' \
                                                                   > "$fake/.claude/agents/u-cc-agent.md"
printf -- '---\nname: u-cc-skill\ndescription: user claude skill\n---\nU_SKILL\n' \
                                                                   > "$fake/.claude/skills/u-skill/SKILL.md"
printf '{"hooks":{"Stop":[{"hooks":[{"type":"command","command":"echo U_HOOKSJSON"}]}]}}\n' \
                                                                   > "$fake/.claude/hooks.json"
printf '{"hooks":{"SessionStart":[{"matcher":"","hooks":[{"type":"command","command":"echo U_SETTINGSJSON"}]}]}}\n' \
                                                                   > "$fake/.claude/settings.json"

# Trust the project, so that a surface reported as absent means "compat does not read it"
# rather than "project-local files are gated until trusted" — trust gating is probe 07's
# question, and leaving it live here would let one mechanism's answer be read as another's.
grok_trust "$proj"

ins="$proj/inspect.json"
grok_inspect_json "$proj" > "$ins" 2>/dev/null
if ! jq -e . "$ins" >/dev/null 2>&1; then
  probe_abort "grok inspect --json produced nothing parsable ($(head -c 200 "$proj/inspect-err.txt" 2>/dev/null))"
fi

# hit <label> <jq-filter> — records one surface as picked-up or not, from inspect's own output.
ev="$proj/evidence.txt"; : > "$ev"
picked=""; ignored=""
hit() {
  local label="$1" filter="$2" n
  n="$(jq -r "$filter" "$ins" 2>/dev/null | grep -c . || true)"
  if [ "${n:-0}" -gt 0 ]; then picked="$picked $label"; printf 'PICKED UP  %s\n' "$label" >> "$ev"
  else ignored="$ignored $label"; printf 'ignored    %s\n' "$label" >> "$ev"; fi
}

# Paths are matched case-INSENSITIVELY (ascii_downcase): inspect reports the canonical-cased
# filename it matched, not the name on disk — `CLAUDE.md` comes back as `Claude.md`. A
# case-sensitive filter here produced two false "ignored" entries on the first run, i.e. a
# broken filter reporting a harness fact.
hit 'project CLAUDE.md'          '.projectInstructions[]? | select((.path|ascii_downcase)|test("/claude.md$")) | select((.path|ascii_downcase)|test("/.claude/")|not) | .path'
hit 'project .claude/CLAUDE.md'  '.projectInstructions[]? | select((.path|ascii_downcase)|test("/.claude/claude.md$")) | .path'
hit 'project .claude/rules/'     '.projectInstructions[]? | select((.path|ascii_downcase)|test("/.claude/rules/")) | .path'
hit 'project .claude/agents/'    '.agents[]? | select((.source.path // "")|test("/.claude/agents/")) | .name'
hit 'project .claude/skills/'    '.skills[]? | select((.source.path // "")|test("/.claude/skills/")) | .name'
hit 'project .claude/commands/'  '.skills[]? | select((.source.path // "")|test("/.claude/commands/")) | .name'
hit 'project .claude/settings.json hooks' '.hooks[]? | select((.target // "")|test("P_SETTINGS_HOOK")) | .event'
hit 'user ~/.claude/CLAUDE.md'   '.projectInstructions[]? | select((.path|ascii_downcase)|test("fakehome/.claude/claude.md$")) | .path'
hit 'user ~/.claude/rules/'      '.projectInstructions[]? | select((.path|ascii_downcase)|test("fakehome/.claude/rules/")) | .path'
hit 'user ~/.claude/agents/'     '.agents[]? | select((.source.path // "")|test("fakehome/.claude/agents/")) | .name'
hit 'user ~/.claude/skills/'     '.skills[]? | select((.source.path // "")|test("fakehome/.claude/skills/")) | .name'
hit 'user ~/.claude/hooks.json'  '.hooks[]? | select((.target // "")|test("U_HOOKSJSON")) | .event'
hit 'user ~/.claude/settings.json hooks' '.hooks[]? | select((.target // "")|test("U_SETTINGSJSON")) | .event'

{ printf -- '--- raw: projectInstructions ---\n'
  jq -r '.projectInstructions[]? | "  " + .path + "  [" + (.fileType // "?") + ", " + (.scope // "?") + ", vendor=" + (.vendor // "none") + "]"' "$ins"
  printf -- '--- raw: agents (non-builtin) ---\n'
  jq -r '.agents[]? | select(.source.type != "builtin") | "  " + .name + "  <- " + (.source.path // "?")' "$ins"
  printf -- '--- raw: skills ---\n'
  jq -r '.skills[]? | "  " + .name + "  vendor=" + (.vendor // "none") + "  <- " + (.source.path // "?")' "$ins"
  printf -- '--- raw: hooks ---\n'
  jq -r '.hooks[]? | "  " + .event + "  " + (.target // "?") + "  [" + (.source.type // "?") + ", vendor=" + (.vendor // "none") + ", " + (.compatibilityStatus // "?") + "]"' "$ins"
  printf -- '--- project trusted: %s ---\n' "$(jq -r '.projectTrusted' "$ins")"
} >> "$ev"

n_picked="$(printf '%s' "$picked" | wc -w | tr -d ' ')"
if [ "${n_picked:-0}" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "inspect parsed but reported none of the thirteen Claude-shaped fixtures — including the ones the harness certainly reads — so the fixture or the filters are wrong and nothing was measured" \
    --evidence-file "$ev"
elif [ -z "$ignored" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "every Claude-shaped surface in the fixture was picked up by default:$picked. A repo carrying a Claude Code opinionate install is fully loaded by Grok on first run, with no opt-in" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: Grok picks up by default:$picked. It does NOT pick up:$ignored. So the bleed is real but narrower than the recorded claim — the union a shared file must be safe under is the picked-up list, and the ignored list is NOT a safe place to assume Grok will read something either" \
    --procedure "Before writing any per-harness install playbook, re-run this probe on the target Grok version: the picked-up list is the constraint, and it is version-pinned. Disabling a surface is possible per vendor+surface in the user-level config.toml ([compat.claude] hooks/rules/skills/agents/mcps), which inspect reports as compatibilityStatus=disabled." \
    --evidence-file "$ev"
fi
