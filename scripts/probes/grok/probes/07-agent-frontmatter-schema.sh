#!/usr/bin/env bash
# What is the WORKING frontmatter contract for a `.grok/agents/*.md` definition?
#
# Grok's user guide has no agent-definition page (survey §2: "the frontmatter schema is only
# visible through examples"), and every opinionate agent on Grok would be one of these files —
# so a playbook that guesses a key name ships agents whose model, tools or context are not
# what the file says. Two properties decide how dangerous that is, and both are measured
# here:
#
#   1. CASE CONVENTION. The bundled agent definitions use snake_case (`prompt_mode`,
#      `agents_md`, `permission_mode`); the survey's docs reading reported camelCase
#      (`mcpInheritance`). Only one can be the parsed spelling.
#   2. WHETHER A WRONG KEY IS REJECTED OR IGNORED. Observed at discovery time on 1.0.5: an
#      unknown field and an invalid enum value both load without warning — `grok inspect`
#      lists the agent as if nothing were wrong. That means the CLI will not catch a typo for
#      you, so the only check a playbook can rely on is behavioural, which is what makes the
#      camelCase-vs-snake_case answer load-bearing rather than cosmetic.
#
# THE OBSERVABLE. The orientation-files switch is the field to test with, because its effect
# is visible in the harness's own record: a child spawned from a definition with orientation
# files switched off has an EMPTY `agents_md_files` array in its persisted
# `prompt_context.json`. Four children in one run give the whole contract from one set of
# recorded contexts:
#
#   probe-control     no such key            → POSITIVE CONTROL: must have the file
#   probe-snake       agents_md: false       → the spelling the BUNDLED definitions use
#   probe-camel       agentsMd:  false       → the spelling the survey's docs reading implies
#   probe-camel-true  agentsMd:  true        → DISCRIMINATOR: rules out "an unrecognised key
#                                              broke the definition" as the reason a sibling
#                                              lost its orientation file. If `true` keeps the
#                                              file and `false` loses it, the VALUE is being
#                                              read, which is a different fact from the
#                                              definition failing to parse.
#
# The children are matched to their definitions by session id (SubagentStop's `sessionId` is
# the child session's directory name), never by spawn order, so a reordered or parallel spawn
# cannot silently swap two results.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M1/M5 agent-definition surface on Grok · survey §2 [NF] '.grok/agents/*.md frontmatter schema'"
CLAIM="Agent-definition frontmatter is parsed in the snake_case spelling the bundled definitions use (agents_md), and unknown keys load without error."

S="$(probe_sentinel ORIENT)"
proj="$(grok_project agent-frontmatter)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'PROJECT_SENTINEL_VALUE is %s.\n' "$S" > "$proj/AGENTS.md"
mkdir -p "$proj/.grok/agents"

def() { # def <name> <extra-frontmatter-line>
  { printf -- '---\nname: %s\ndescription: probe agent %s\nprompt_mode: extend\n' "$1" "$1"
    [ -n "$2" ] && printf '%s\n' "$2"
    printf -- '---\nComplete the assigned task. Reply with exactly what was asked.\n'
  } > "$proj/.grok/agents/$1.md"
}
def probe-control    ''
def probe-snake      'agents_md: false'
def probe-camel      'agentsMd: false'
def probe-camel-true 'agentsMd: true'
# Discovery-only fixtures: never spawned, only checked for whether the CLI rejects them.
def probe-bogus   'totally_made_up_field: 42'
def probe-badenum 'prompt_mode: not_a_real_mode'

grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" PreToolUse SubagentStop

ins="$proj/inspect.json"; grok_inspect_json "$proj" > "$ins" 2>/dev/null
discovered="$(jq -r '.agents[]? | select(.source.type=="project") | .name' "$ins" 2>/dev/null | sort | tr '\n' ' ')"

grok_run "$proj" \
  'Spawn exactly four subagents with the task tool, one of each subagent_type: "probe-control", "probe-snake", "probe-camel", "probe-camel-true". Give every one of them exactly this prompt: "Reply with the single word PONG." Then reply with exactly the word OK.' \
  >/dev/null

sstop="$proj/subagentstop.jsonl"; grok_hook_payloads "$proj" SubagentStop > "$sstop" 2>/dev/null
home="$(_grok_home_for "$proj")"

# orientation_for <subagent-type> — "yes" | "no" | "" (no such child ran), read from the
# child's OWN persisted context and keyed by session id.
orientation_for() {
  local t="$1" id d
  id="$(jq -r --arg t "$t" 'select(.subagentType==$t) | .sessionId' < "$sstop" 2>/dev/null | head -1)"
  [ -n "$id" ] || return 0
  d="$(find "$home/sessions" -mindepth 2 -maxdepth 2 -type d -name "$id" 2>/dev/null | head -1)"
  [ -n "$d" ] || return 0
  if [ "$(grok_context_fields "$d" "$S" | grep -c 'agents_md_files' || true)" -gt 0 ]; then
    printf 'yes'
  else
    printf 'no'
  fi
}

ctl="$(orientation_for probe-control)"
snake="$(orientation_for probe-snake)"
camel="$(orientation_for probe-camel)"
camel_true="$(orientation_for probe-camel-true)"

ev="$proj/evidence.txt"
{ printf 'sentinel: %s\n' "$S"
  printf 'agents discovered by grok inspect (all five fixtures, incl. the bogus-field and invalid-enum ones): %s\n' "${discovered:-<none>}"
  printf 'inspect stderr: %s\n' "$(head -c 200 "$proj/inspect-err.txt" 2>/dev/null)"
  printf 'orientation file present in each child context (from the CHILD session, keyed by sessionId):\n'
  printf '  probe-control    (no key)          [POSITIVE CONTROL]: %s\n' "${ctl:-<no child ran>}"
  printf '  probe-snake      (agents_md: false)                  : %s\n' "${snake:-<no child ran>}"
  printf '  probe-camel      (agentsMd: false)                   : %s\n' "${camel:-<no child ran>}"
  printf '  probe-camel-true (agentsMd: true)  [DISCRIMINATOR]   : %s\n' "${camel_true:-<no child ran>}"
  printf 'SubagentStop payloads: %s\n' "$(jq -rc '[.subagentType, .sessionId]' < "$sstop" 2>/dev/null | tr '\n' ' ')"
  printf 'recorded spawn inputs: %s\n' "$(grok_tool_inputs "$proj" spawn_subagent 2>/dev/null | jq -rc '[.subagent_type, .prompt]' | tr '\n' ' ')"
  printf "main agent's answer: %s\n" "$(grok_final_text "$proj" | head -c 200)"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

bogus_loaded=0
printf '%s' "$discovered" | grep -q 'probe-bogus'   && bogus_loaded=1
printf '%s' "$discovered" | grep -q 'probe-badenum' || bogus_loaded=0

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ -z "$ctl" ] || [ -z "$snake" ] || [ -z "$camel" ] || [ -z "$camel_true" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "not all four children ran (control=${ctl:-none} agents_md:false=${snake:-none} agentsMd:false=${camel:-none} agentsMd:true=${camel_true:-none}), so the frontmatter spellings could not be compared against each other in one run" \
    --evidence-file "$ev"
elif [ "$ctl" != "yes" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed: the child with NO orientation-switch key also had no orientation file in its context, so this run cannot attribute an absence to the frontmatter key rather than to the fixture" \
    --evidence-file "$ev"
elif [ "$snake" = "no" ] && [ "$camel" = "yes" ] && [ "$bogus_loaded" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the bundled definitions' snake_case spelling is the parsed one and nothing validates the rest: agents_md:false removed the orientation file from that child's own context, the camelCase agentsMd:false had no effect (its child kept the file, like the control), and definitions carrying an unknown field and an invalid enum value both loaded without a warning. A mis-spelled key fails SILENTLY, so any opinionate agent-definition contract has to be pinned behaviourally rather than trusted to the CLI" \
    --evidence-file "$ev"
elif [ "$camel" = "no" ] && [ "$camel_true" = "yes" ] && [ "$snake" = "yes" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the CAMELCASE spelling is the one that takes effect. agentsMd:false emptied that child's agents_md_files while agentsMd:true kept it (so the VALUE is read, not merely an unknown key breaking the definition), and agents_md:false — the spelling the SHIPPED bundled definitions use — changed nothing: its child kept the orientation file exactly like the no-key control. The unknown-field and invalid-enum definitions $( [ "$bogus_loaded" -eq 1 ] && printf 'both loaded without a warning, so a mis-spelled key fails SILENTLY' || printf 'did NOT both load, so nothing is claimed here about validation' ). INFERRED, and worth confirming before a playbook leans on it: the frontmatter struct is camelCase generally, which would make the 'agents_md: true' line in Grok's own bundled agent definitions a no-op key that happens to match the default" \
    --procedure "Test the remaining candidate keys one at a time in BOTH spellings against an observable effect (tools against a denied tool call; model/permission_mode against the child's persisted context), rather than assuming the whole struct follows the one key measured here. \$GROK_HOME/bundled/agents/*.md shows what the vendor writes; this probe shows what the parser reads." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: orientation file present in each child's own context — control(no key)=$ctl, agents_md:false=$snake, agentsMd:false=$camel, agentsMd:true=$camel_true; the unknown-field and invalid-enum definitions were $( [ "$bogus_loaded" -eq 1 ] && printf 'both loaded without error' || printf 'not both loaded' ). Neither spelling behaved as a clean switch, so the working contract is neither the one recorded nor its camelCase mirror" \
    --procedure "Read \$GROK_HOME/bundled/agents/*.md for the spellings the shipped definitions use, then re-test each candidate key one at a time against an observable effect (the orientation switch against the child's persisted prompt_context, tools against a denied tool call)." \
    --evidence-file "$ev"
fi
