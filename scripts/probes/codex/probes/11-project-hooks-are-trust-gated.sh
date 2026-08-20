#!/usr/bin/env bash
# Do a project's own `.codex/hooks.json` hooks run before the project is trusted?
#
# WHY IT MATTERS: hooks execute arbitrary commands. If a repository's hooks ran on the first
# `codex` invocation inside a fresh clone, cloning would be executing — the highest-stakes
# question in this suite and the one an install playbook cannot afford to guess at. In the
# other direction it is the practical constraint: opinionate's Claude Code delivery is a plugin
# hook, and a Codex port that ships hooks in the repo needs to know that they are inert until
# a trust act is performed, and to make that act part of the install rather than a mystery
# the user hits later.
#
# WHAT THIS PROBE ISOLATES, AND WHAT IT DOES NOT. Codex has TWO independent gates: HOOK trust
# (has this hook source been reviewed?) and PROJECT trust (is this project's .codex/ layer
# loaded at all?). codex_exec always passes --dangerously-bypass-hook-trust, so hook trust is
# lifted in both arms here and the only variable left is project trust. Probe 12 measures the
# other gate on its own; conflating them would produce a finding that is true of neither.
#
# THE CONTROL IS A SECOND, USER-LEVEL HOOK. A project hook that leaves no payload is only
# evidence of gating if a hook COULD have left one: hook firing was observed to be
# intermittent on 0.148.0 across otherwise-identical invocations. So the scratch CODEX_HOME
# registers its own recorder under a different tag, and its payload in the same run is what
# licenses reading the project hook's silence.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex trust gating · survey §1 [D] — 'project-local hooks load only in a trusted project'"
CLAIM="Hooks declared in a project's .codex/hooks.json do not run until the project is trusted."

home="$(codex_home home)"
proj="$(codex_project project)"
dir="$(codex_recorder "$home")"
printf '# Notes\n' > "$proj/AGENTS.md"
mkdir -p "$proj/.codex"

# User-level recorder = the control channel; project-level recorder = the measurement.
codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart)"
jq -nc --arg c "$(codex_hook_cmd "$home" ProjectHook)" \
  '{hooks:{SessionStart:[{matcher:"", hooks:[{type:"command", command:$c}]}]}}' \
  > "$proj/.codex/hooks.json"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

count_tag() { codex_hook_payloads "$home" "$1" 2>/dev/null | grep -c .; }

codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
ctrl_before="$(count_tag SessionStart)"; proj_before="$(count_tag ProjectHook)"

rm -f "$dir"/*.json 2>/dev/null
codex_trust "$home" "$proj"
codex_exec "$home" "$proj" 'Reply with exactly the word OK.' >/dev/null
ctrl_after="$(count_tag SessionStart)"; proj_after="$(count_tag ProjectHook)"

ev="$proj/evidence.txt"
{ printf 'hook trust is bypassed in BOTH arms (--dangerously-bypass-hook-trust), so the only variable is PROJECT trust\n'
  printf 'user-level hook payloads [CONTROL]  untrusted=%s trusted=%s\n' "$ctrl_before" "$ctrl_after"
  printf 'project .codex/hooks.json payloads   untrusted=%s trusted=%s\n' "$proj_before" "$proj_after"
  printf 'trust act between the runs: [projects."%s"] trust_level = "trusted" in %s/config.toml\n' "$proj" "$home"
  printf -- '--- a project-hook payload, if any ---\n'
  codex_hook_payloads "$home" ProjectHook 2>/dev/null | head -1 | head -c 500
} > "$ev"

if [ "$ctrl_before" -eq 0 ] || [ "$ctrl_after" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: the user-level recorder produced no payload in at least one arm (untrusted=$ctrl_before trusted=$ctrl_after), so hooks were not demonstrably running at all and the project hook's silence carries no information" \
    --evidence-file "$ev"
elif [ "$proj_before" -eq 0 ] && [ "$proj_after" -gt 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: with the user-level hook firing in both arms (control), the project's own .codex/hooks.json produced no payload while the project was untrusted and fired once it was trusted — the only change between the runs being the trust_level key. Repo-shipped hooks are inert in an untrusted project, so cloning a repository does not execute its hooks, and any Codex install that ships hooks must perform the trust act explicitly" \
    --evidence-file "$ev"
elif [ "$proj_before" -gt 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the project's .codex/hooks.json executed while the project was UNTRUSTED ($proj_before payload(s)). Repo-shipped hooks are not gated on this version, which makes running codex inside a fresh clone equivalent to executing that repository's hook commands" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the project's .codex/hooks.json produced no payload in EITHER arm while the user-level control hook fired in both. Project-local hooks did not load even after the trust key was written, so a repo-shipped hook is not a usable delivery surface on this version regardless of trust" \
    --procedure "Confirm interactively that a trusted project's .codex/hooks.json is genuinely never invoked (and check whether it requires its own hook-trust review beyond --dangerously-bypass-hook-trust) before a playbook rules the surface out." \
    --evidence-file "$ev"
fi
