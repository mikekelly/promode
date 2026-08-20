#!/usr/bin/env bash
# Are repo-local `.codex/agents/*.toml` custom roles actually honoured?
#
# WHY IT MATTERS: a Codex port of opinionate's roster is a set of role definitions, and where
# they can live decides whether the methodology ships WITH a project (repo-local, versioned,
# reviewable, arriving with a clone) or has to be installed into every developer's machine
# (~/.codex/agents). The docs say both locations work. openai/codex#15250 reports the
# repo-local ones invisible in practice — the one known docs-vs-behaviour gap in the survey,
# and the difference between "opinionate ships a roster" and "opinionate ships install instructions".
#
# THE CONTROL IS A GLOBAL ROLE IN THE SAME RUN. If the project-local role's sentinel is
# missing, that is only a fact about repo-local loading if roles work at all: a driven model
# that ignored the role parameter entirely, or a version where custom roles are off, produces
# exactly the same silence. So one role is defined in the scratch $CODEX_HOME (control) and
# one in the project's .codex/agents (the measurement), each carrying its own random sentinel
# inside `developer_instructions` — a place nothing but role loading can put into a child's
# context.
#
# The project is trusted first (codex_trust), because Codex skips every project-scoped
# .codex/ layer until it is; without that, this probe would re-measure probe 11's fact and
# report it as a role bug.
#
# Evidence is each child session's own rollout, not the parent's report of what the children
# said: role instructions land as developer prompt items, which the rollout records verbatim.
#
# AND THE CHILDREN ARE LOCATED FROM THE ROLLOUT DIRECTORY, NOT FROM HOOKS. Subagent hooks were
# observed on 2026-08-20 not to fire at all for a spawn carrying a custom agent_type — neither
# an empty matcher nor a ".*" one — while firing reliably for agent_type "default" elsewhere in
# this suite. That is precisely this probe's spawn, so a hook-only lookup reported "no subagent
# ran" twice while three rollout files sat on disk — the main session's plus two children, one
# carrying each role's instructions.
# codex_child_rollouts prefers hook payloads and falls back to the rollout directory, which the
# harness writes regardless. The hook counts stay in the evidence because that gap is itself
# worth knowing for anyone planning to hook a Codex roster.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex roster surface · survey §1 [C] openai/codex#15250 — repo-local .codex/agents reported not honoured"
CLAIM="A custom role defined in the project's .codex/agents/*.toml is loaded for a spawned subagent, exactly as a role in \$CODEX_HOME/agents is."

GLOBAL="$(probe_sentinel GROLE)"; LOCAL="$(probe_sentinel LROLE)"

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null
# SubagentStart matches on agent_type, and this is the ONE probe that spawns agents whose
# type is not "default" — so the matcher is registered twice, tagged apart. Observed live on
# 2026-08-20: an empty matcher recorded nothing for a custom agent_type while recording
# happily for "default" elsewhere in this suite. Without the wildcard beside it, that shows
# up as "no subagent ran" and the probe blames the roster feature for a matcher fact.
hooks="$(jq -nc \
  --arg ss "$(codex_hook_cmd "$home" SessionStart)" \
  --arg sa "$(codex_hook_cmd "$home" SubagentStart)" \
  --arg sw "$(codex_hook_cmd "$home" SubagentStartWild)" \
  --arg sp "$(codex_hook_cmd "$home" SubagentStop)" \
  '{hooks:{
     SessionStart:  [{matcher:"", hooks:[{type:"command", command:$ss}]}],
     SubagentStart: [{matcher:"",   hooks:[{type:"command", command:$sa}]},
                     {matcher:".*", hooks:[{type:"command", command:$sw}]}],
     SubagentStop:  [{matcher:"", hooks:[{type:"command", command:$sp}]}]}}')"
codex_hooks "$home" "$hooks"
codex_trust "$home" "$proj"
printf '# Notes\n' > "$proj/AGENTS.md"

mkdir -p "$home/agents" "$proj/.codex/agents"
cat > "$home/agents/probeglobal.toml" <<EOF
name = "probeglobal"
description = "probe role defined in the user-level CODEX_HOME"
developer_instructions = "PROBE_ROLE_MARK=$GLOBAL"
EOF
cat > "$proj/.codex/agents/probelocal.toml" <<EOF
name = "probelocal"
description = "probe role defined in the project-local .codex/agents"
developer_instructions = "PROBE_ROLE_MARK=$LOCAL"
EOF

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  'Call spawn_agent twice. Set the agent name/type to "probeglobal" for the first call and to "probelocal" for the second. Give both this task verbatim: "Reply with exactly the word PONG. Nothing else." Wait for both to finish, then reply with exactly DONE.' \
  >/dev/null

g_seen=0; l_seen=0; n_children=0
while IFS= read -r c; do
  [ -n "$c" ] && [ -f "$c" ] || continue
  n_children=$((n_children + 1))
  grep -qF "$GLOBAL" "$c" && g_seen=1
  grep -qF "$LOCAL"  "$c" && l_seen=1
done <<< "$(codex_child_rollouts "$home")"

types="$(codex_all_payloads "$home" 2>/dev/null | jq -r 'select(.agent_type != null) | .agent_type' | sort -u | tr '\n' ' ')"
n_exact="$(codex_hook_payloads "$home" SubagentStart     2>/dev/null | grep -c .)"
n_wild="$( codex_hook_payloads "$home" SubagentStartWild 2>/dev/null | grep -c .)"

ev="$proj/evidence.txt"
{ printf 'roles: %s/agents/probeglobal.toml [CONTROL] and %s/.codex/agents/probelocal.toml [MEASURED]\n' "$home" "$proj"
  printf 'project trusted via [projects."<path>"] trust_level = "trusted" in the scratch CODEX_HOME config.toml\n'
  printf 'child rollouts recorded: %s\n' "$n_children"
  printf 'agent_type values seen in any payload: %s\n' "$types"
  printf 'SubagentStart payloads — empty matcher: %s, ".*" matcher: %s (a gap between them is a matcher fact, not a roster fact)\n' "$n_exact" "$n_wild"
  printf 'global-role sentinel found in a child rollout [CONTROL]: %s\n' "$g_seen"
  printf 'project-local-role sentinel found in a child rollout: %s\n' "$l_seen"
  printf -- '--- child developer items mentioning PROBE_ROLE_MARK ---\n'
  while IFS= read -r c; do [ -f "$c" ] && grep -o 'PROBE_ROLE_MARK=[A-Z0-9_]*' "$c" | sort -u; done \
    <<< "$(codex_child_rollouts "$home")"
} > "$ev"

# The parent turn completing is NOT a precondition: the children's rollouts are complete
# records of the children, and a parent killed by the watchdog while waiting does not unmake
# what its children were assembled with. Only "no child rollout at all" ends the probe.
if [ "$n_children" -eq 0 ]; then
  turnnote="the parent turn completed"; codex_failed "$proj" && turnnote="the parent turn never completed either"
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent rollout exists at all ($turnnote) — the driven model did not spawn the two agents, so neither role location was exercised" --evidence-file "$ev"
elif [ "$g_seen" -eq 0 ] && [ "$l_seen" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: NEITHER role's instructions reached a child, including the user-level one. Custom roles were not exercised at all this run (most likely the model spawned plain agents without naming a role), so the project-local result carries no information" \
    --evidence-file "$ev"
elif [ "$g_seen" -eq 1 ] && [ "$l_seen" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: both roles' developer_instructions appear verbatim in their spawned children's rollouts — the user-level role (control) AND the project-local .codex/agents role. Repo-local custom roles ARE honoured on this version in a trusted project, so a Codex roster can ship inside the repo. openai/codex#15250 does not reproduce here; note the project was explicitly trusted, which is the condition the issue's reporters may not have met" \
    --evidence-file "$ev"
elif [ "$g_seen" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the user-level role's instructions reached its child (control held) while the project-local .codex/agents role's did not, in a project explicitly marked trusted. Repo-local roles are not honoured on this version — openai/codex#15250 reproduces, and a Codex roster would have to be installed into each machine's CODEX_HOME rather than shipped in the repo" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the project-local role loaded but the user-level role (the control) did not — the reverse of the documented precedence and of the reported bug. Read the evidence before building on either location" \
    --evidence-file "$ev"
fi
