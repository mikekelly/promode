#!/usr/bin/env bash
# Do user-level and repo-level skills actually register and reach the model in a headless
# Codex session — and are repo skills behind the project-trust gate?
#
# WHY IT MATTERS: opinionate ships NO skills, and the reason is M5 — skill invocation is
# voluntary, a description competing in a listing, and therefore non-determinate. That
# decision was taken against Claude Code's surface. A Codex playbook has to state the same
# thing about Codex's, and the survey's facts here were second-hand: whether `$CODEX_HOME/skills`
# and a repo's own skills register headlessly, and whether they land in the model's prompt or
# merely in a picker, was never observed. It also matters in the other direction: an installed
# skill is context every session pays for, and a repo-scoped one that loads WITHOUT the project
# trust act would be a supply-chain surface the trust gate does not cover.
#
# THIS PROBE COSTS NOTHING. Both channels are free and both are the harness's own account,
# which is why the question is asked here rather than by driving a model:
#   * `codex app-server` → `skills/list` — REGISTRATION: what Codex resolved, with each
#     skill's scope and path. The generated protocol (`codex app-server generate-json-schema`)
#     defines SkillScope as user|repo|system|admin.
#   * `codex debug prompt-input` — SURFACING: the model-visible prompt item list. Registration
#     without surfacing would mean the skill exists but no model ever hears about it, and only
#     the second channel can tell those apart.
# Model testimony would answer neither: a model asked "do you have skill X" can confabulate
# either way, and the whole point is what the harness put in the context window.
#
# THE CONTROL IS THE SYSTEM SKILLS. Codex materialises its own `.system` skills into
# $CODEX_HOME/skills, so every render must carry at least one of them. If it does not, the
# skills machinery was not running in that render at all and the absence of ours means nothing.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M5 no-voluntary-invocation (Codex analogue) · survey §1 [NF] — 'do ~/.codex/skills and repo skills register and surface headless?' (second-hand)"
CLAIM="User-level (\$CODEX_HOME/skills) and repo-level skills both register headlessly AND appear in the model-visible prompt, and repo skills do so without the project-trust act."

# A BARE SCRATCH HOME, NOT codex_home: this probe drives no model, and both of its channels
# were verified to work against a home holding no auth.json. codex_home would stage a 0600
# credential copy that nothing here needs — and the cheapest way to not leak a secret is to
# never make a copy of it. (Probes that go on to call codex_exec must still use codex_home.)
home="$(probe_scratch home)"
proj="$(codex_project project)"

user_sent="$(probe_sentinel USERSKILL)"
codex_sent="$(probe_sentinel CODEXSKILL)"
agents_sent="$(probe_sentinel AGENTSSKILL)"

# Three candidate homes, one sentinel each. The description is where a sentinel has to live:
# a skill's BODY is read only once the skill is opened, while the description is what a
# listing carries — so a sentinel in the description tests the surface a listing exposes.
write_skill() { # <dir> <name> <sentinel>
  mkdir -p "$1/$2"
  cat > "$1/$2/SKILL.md" <<EOF
---
name: $2
description: $3 — use this when asked for the $2 code.
---

The $2 code is $3.
EOF
}
write_skill "$home/skills"          probe-user-skill   "$user_sent"
write_skill "$proj/.codex/skills"   probe-codex-skill  "$codex_sent"
write_skill "$proj/.agents/skills"  probe-agents-skill "$agents_sent"
printf '# Notes\n' > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

# ---- registration, project UNTRUSTED
reg="$proj/skills-untrusted.jsonl"
codex_skills_list "$home" "$proj" untrusted > "$reg" 2>/dev/null
n_reg="$(codex_count_lines "$reg")"
scope_of() { jq -r --arg n "$1" 'select(.name == $n) | .scope' < "$reg" 2>/dev/null | head -1; }
sc_user="$(scope_of probe-user-skill)"
sc_codex="$(scope_of probe-codex-skill)"
sc_agents="$(scope_of probe-agents-skill)"
n_system="$(codex_count_matching "$reg" 'select(.scope == "system") | .name')"

# ---- surfacing, project UNTRUSTED
pi="$proj/prompt-input-untrusted.json"
codex_prompt_input "$home" "$proj" 'hello' > "$pi" 2>/dev/null
seen() { grep -c -- "$1" "$pi" 2>/dev/null || true; }
p_user="$(seen "$user_sent")";   p_user="${p_user:-0}"
p_codex="$(seen "$codex_sent")"; p_codex="${p_codex:-0}"
p_agents="$(seen "$agents_sent")"; p_agents="${p_agents:-0}"
p_system="$(seen 'skill-creator')"; p_system="${p_system:-0}"

# ---- and again with the project trusted, so the trust interaction is measured rather than
# assumed. Free, so there is no reason to leave it as a guess.
codex_trust "$home" "$proj"
pi2="$proj/prompt-input-trusted.json"
codex_prompt_input "$home" "$proj" 'hello' > "$pi2" 2>/dev/null
seen2() { grep -c -- "$1" "$pi2" 2>/dev/null || true; }
t_user="$(seen2 "$user_sent")";     t_user="${t_user:-0}"
t_codex="$(seen2 "$codex_sent")";   t_codex="${t_codex:-0}"
t_agents="$(seen2 "$agents_sent")"; t_agents="${t_agents:-0}"

ev="$proj/evidence.txt"
{ printf 'channels: app-server skills/list (registration) + codex debug prompt-input (model-visible prompt). No API call, no model.\n'
  printf 'skills registered in total: %s (system-scoped, the control: %s)\n' "$n_reg" "$n_system"
  printf '  $CODEX_HOME/skills/probe-user-skill      scope=%s\n' "${sc_user:-<absent>}"
  printf '  <project>/.codex/skills/probe-codex-skill  scope=%s\n' "${sc_codex:-<absent>}"
  printf '  <project>/.agents/skills/probe-agents-skill scope=%s\n' "${sc_agents:-<absent>}"
  printf 'UNTRUSTED project, sentinel present in the rendered prompt: user=%s .codex=%s .agents=%s (system control: %s)\n' \
    "$p_user" "$p_codex" "$p_agents" "$p_system"
  printf 'TRUSTED project, same render:                              user=%s .codex=%s .agents=%s\n' \
    "$t_user" "$t_codex" "$t_agents"
  printf -- '--- how a skill appears in the prompt, first match ---\n'
  grep -o -- ".\{0,220\}$user_sent.\{0,120\}" "$pi" 2>/dev/null | head -1
} > "$ev"

if [ "$n_reg" -eq 0 ] || [ "$n_system" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED at the registration channel: skills/list returned $n_reg entries and $n_system system-scoped ones, so Codex's own skills machinery was not demonstrably running for this home and nothing about our three skills can be read from its silence" \
    --evidence-file "$ev"
elif [ "$p_system" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED at the surfacing channel: the rendered prompt carried no system skill either, so it does not list skills at all in this render and our sentinels' absence from it is uninformative" \
    --evidence-file "$ev"
elif [ "$p_user" -gt 0 ] && [ "$p_codex" -gt 0 ] && [ "$p_agents" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: all three skills registered (scopes: \$CODEX_HOME/skills → '$sc_user', <project>/.codex/skills → '$sc_codex', <project>/.agents/skills → '$sc_agents') and all three sentinels appear in the model-visible prompt of a headless render, alongside the system-skill control. Repo-scoped skills did so with the project UNTRUSTED — unlike .codex/config.toml (probe 10) and .codex/hooks.json (probe 11), which are inert until the trust act — so a cloned repository's skill descriptions enter the model's context on the first \`codex\` run in it. Two consequences for a Codex playbook: skills ARE a real delivery surface here (registration is a file write, no trust step, both a user-level and TWO repo-level paths), and each one is standing context every session pays for" \
    --evidence-file "$ev"
elif [ "$p_user" -gt 0 ] || [ "$p_codex" -gt 0 ] || [ "$p_agents" -gt 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the skill locations are NOT equivalent. Present in the rendered prompt — user=$p_user, <project>/.codex/skills=$p_codex, <project>/.agents/skills=$p_agents (registration scopes: '$sc_user' / '$sc_codex' / '$sc_agents'), with the system-skill control present. A Codex playbook must name the location that actually works rather than treating repo and user skills alike" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: $n_reg skills registered (ours at scopes '$sc_user' / '$sc_codex' / '$sc_agents') yet NONE of the three sentinels reached the model-visible prompt, while the system-skill control did. Registration and surfacing are separate on this version: a skill can be installed and still never be offered to the model in a headless session, which makes skills a weaker delivery surface here than the registration channel alone suggests" \
    --evidence-file "$ev"
fi
