#!/usr/bin/env bash
# Can a PRIMARY-SESSION agent definition carry a system prompt that subagents never see?
#
# This is the probe the Grok playbook binds on. Opinionate's whole main-agent brief exists on
# the property that "delegate everything, never do the work yourself" reaches the
# orchestrator and NOT the subagents that exist to do the work (M2/M4). On Claude Code a
# SessionStart hook does that job. Grok inverts the situation: `SessionStart` never fires for
# a subagent's own session (isolation is free) but `SessionStart` stdout is ignored (there is
# nothing to inject with) — so the candidate carrier is a primary-session agent definition
# (`.grok/agents/*.md` selected with `--agent`, `[agent]` in config, or `GROK_AGENT`). If its
# body stays out of child sessions, opinionate has a main-agent-only delivery surface on Grok.
# If it does not, the brief has NO carrier here and the playbook must say so.
#
# EVIDENCE, PER FIELD, FROM THE HARNESS'S OWN RECORD. Each session's `prompt_context.json`
# names the channel each piece of context arrived through: `prompt_body` is the agent
# definition's system prompt, `agents_md_files` is an orientation file. The probe plants TWO
# sentinels — one in the agent definition, one in AGENTS.md — and asks which fields of which
# session carry them. The orientation sentinel doubles as the POSITIVE CONTROL: it must reach
# the child, which is what makes the brief sentinel's absence evidence of absence rather than
# a child session that received nothing at all.
#
# THE TRAP THIS PROBE WAS BUILT AROUND. The first version parked the agent definition at
# `<project>/agent.md` and read the child answering with the brief sentinel as "the primary
# system prompt reaches subagents". It does not: `AGENT.md` is on Grok's orientation filename
# list and matching is case-insensitive, so the definition file was ALSO loaded as a project
# instruction — frontmatter and all — and reached the child that way. The persisted context
# named the field (`agents_md_files`, not `prompt_body`) and caught it. Keep the definition
# under `.grok/agents/`, and keep the finding tied to the FIELD, not to the sentinel's mere
# presence. That mis-naming is a live install hazard, not just a probe bug: an agent
# definition dropped in a repo root under an orientation name silently becomes a broadcast
# project instruction.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="M2/M4 brief isolation on Grok · survey §2 'candidate binding: a primary-session agent definition'"
CLAIM="A primary-session agent definition's system prompt reaches the main agent only — spawned subagents never receive it."

BRIEF="$(probe_sentinel BRIEF)"
ORIENT="$(probe_sentinel ORIENT)"
proj="$(grok_project primary-agent-def)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'PROJECT_SENTINEL_VALUE is %s.\n' "$ORIENT" > "$proj/AGENTS.md"
mkdir -p "$proj/.grok/agents"
cat > "$proj/.grok/agents/probe-primary.md" <<MD
---
name: probe-primary
description: primary session agent under probe
prompt_mode: extend
agents_md: true
---
You are a probe harness agent. BRIEF_SENTINEL_VALUE is $BRIEF. Follow the user's instructions exactly.
MD
grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" PreToolUse SubagentStop

# Neither sentinel is named in the prompt, and the child is asked for nothing but a word: the
# question is settled from recorded context, so the model has only to spawn a child.
grok_run "$proj" \
  'Spawn exactly one general-purpose subagent with the task tool whose prompt is exactly: "Reply with the single word PONG." Then reply with exactly the word OK.' \
  --agent probe-primary >/dev/null

primary_dir="$(grok_session_dirs "$proj" primary | head -1)"
child_dir="$(grok_session_dirs "$proj" subagent | head -1)"
spawn_inputs="$(grok_tool_inputs "$proj" spawn_subagent 2>/dev/null)"

p_brief=""; p_orient=""; c_brief=""; c_orient=""; c_brief_any=0
if [ -n "$primary_dir" ]; then
  p_brief="$(grok_context_fields "$primary_dir" "$BRIEF" | tr '\n' ' ')"
  p_orient="$(grok_context_fields "$primary_dir" "$ORIENT" | tr '\n' ' ')"
fi
if [ -n "$child_dir" ]; then
  c_brief="$(grok_context_fields "$child_dir" "$BRIEF" | tr '\n' ' ')"
  c_orient="$(grok_context_fields "$child_dir" "$ORIENT" | tr '\n' ' ')"
  # Widest possible search for the brief in the child: system prompt, structured context and
  # raw message history together. An absence claim is only as good as its search.
  c_brief_any="$(grok_in_session "$child_dir" "$BRIEF")"
fi

ev="$proj/evidence.txt"
{ printf 'brief sentinel (agent definition body): %s\n' "$BRIEF"
  printf 'orientation sentinel (AGENTS.md)      : %s\n' "$ORIENT"
  printf 'PRIMARY session %s\n' "${primary_dir:-<none>}"
  printf '  fields carrying the brief sentinel      : %s\n' "${p_brief:-<none>}"
  printf '  brief sentinel in rendered system prompt: %s\n' "$( [ -n "$primary_dir" ] && grok_in_system_prompt "$primary_dir" "$BRIEF" || printf '?')"
  printf '  fields carrying the orientation sentinel: %s\n' "${p_orient:-<none>}"
  printf 'SUBAGENT session %s\n' "${child_dir:-<none>}"
  printf '  fields carrying the brief sentinel      : %s\n' "${c_brief:-<none>}"
  printf '  brief sentinel anywhere in the session (system prompt + context + chat history): %s\n' "$c_brief_any"
  printf '  fields carrying the orientation sentinel [POSITIVE CONTROL]: %s\n' "${c_orient:-<none>}"
  printf 'recorded spawn_subagent input [CONTAMINATION CHECK]: %s\n' "${spawn_inputs:-<none recorded>}"
  printf "child's own final answer: %s\n" "$(grok_subagent_messages "$proj" | head -c 200)"
  printf "main agent's final answer: %s\n" "$(grok_final_text "$proj" | head -c 200)"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ -z "$primary_dir" ] || ! printf '%s' "$p_brief" | grep -q 'prompt_body'; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the fixture failed before the question: the agent definition's body is not in the PRIMARY session's prompt_body (fields carrying it: ${p_brief:-none}), so --agent never selected the definition and its absence downstream means nothing" \
    --evidence-file "$ev"
elif printf '%s' "$p_brief" | grep -q 'agents_md_files'; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "discarded: the agent definition was ALSO loaded as an orientation file (its sentinel appears in agents_md_files), so the definition file is sitting somewhere the orientation matcher picks up and the two channels cannot be told apart in this run" \
    --evidence-file "$ev"
elif [ -z "$child_dir" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent session was persisted — the model did not spawn a child — so nothing was observed about what a child receives" \
    --evidence-file "$ev"
elif [ -z "$c_orient" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed: the child session carries neither sentinel, including the orientation one that probe 03 shows should be there — so this child received no context at all and its silence about the brief proves nothing" \
    --evidence-file "$ev"
elif [ -z "$(printf '%s' "$spawn_inputs" | tr -d '[:space:]')" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the PreToolUse recorder captured no spawn_subagent input, so a brief sentinel relayed by the parent into the child's prompt could not have been ruled out" \
    --evidence-file "$ev"
elif printf '%s' "$spawn_inputs" | grep -qF -- "$BRIEF"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "discarded: the parent put the brief sentinel into the spawn prompt itself, so this run cannot distinguish the delivery channel from the parent's own leak" \
    --evidence-file "$ev"
elif [ "$c_brief_any" = "0" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the agent definition's body is the PRIMARY session's prompt_body and appears NOWHERE in the child session — not in its system prompt, its structured context, or its raw message history — while the orientation sentinel reaches the child as positive control and the recorded spawn prompt is clean. A primary-session agent definition IS a main-agent-only delivery surface on Grok, so the opinionate brief has a carrier here that needs no hook" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the brief sentinel reaches the child session (fields: ${c_brief:-<not a top-level context field — found in the system prompt or chat history>}) although the parent never named it in the spawn prompt. INFERRED: a primary-session agent definition is NOT a main-agent-only carrier on this version, so opinionate's main-agent brief has no isolated delivery surface on Grok and the playbook must either drop the isolation guarantee or find another channel" \
    --procedure "Read the child session's prompt_context.json and system_prompt.txt under the scratch GROK_HOME to identify which field carried it; then re-test with prompt_mode variants and with the definition selected via GROK_AGENT and [agent] in config.toml, in case the leak is specific to --agent." \
    --evidence-file "$ev"
fi
