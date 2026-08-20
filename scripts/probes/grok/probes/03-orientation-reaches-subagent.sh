#!/usr/bin/env bash
# Do project orientation files reach a SPAWNED SUBAGENT's session?
#
# The public record cannot answer this (survey §2: "[NF] whether project rules / AGENTS.md
# reach a spawned subagent … Needs a live probe"), and it decides how an opinionate install for
# Grok may use orientation files at all. If they reach children, an orientation file is a
# broadcast surface: anything written there is read by every subagent, which is exactly what
# the main-agent brief must NOT be, and exactly what the knowledge-graph root MUST be. If
# they do not, the graph root would need a different carrier per agent.
#
# EVIDENCE: the child's own persisted context, not its answer. Each subagent session is
# written to $GROK_HOME/sessions/…/<child-id>/ with `prompt_context.json` carrying an
# `audience: "subagent"` marker and an `agents_md_files[]` array of the orientation files
# rendered into it. That is the harness's own account of what the child was given, and it
# names the CHANNEL — "the sentinel is in the child's context" and "the sentinel arrived as
# an orientation file" are different claims, and only the field name separates them.
#
# THE ALTERNATIVE EXPLANATION, RULED OUT: a parent can simply tell its child the sentinel.
# The recorded `spawn_subagent` tool input is checked for the sentinel and the trial is
# discarded if it appears, so a leaked-by-the-parent value can never be read as an
# orientation-file delivery.
#
# THE POSITIVE CONTROL: the PRIMARY session's context must carry the sentinel. Without it, an
# absent sentinel in the child would be indistinguishable from a fixture that never loaded
# the file at all.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="K1/K7 orientation reach (Grok) · survey §2 [NF] 'do project rules reach a subagent?'"
CLAIM="A project orientation file (AGENTS.md) is rendered into a spawned subagent's session context, not just the primary session's."

S="$(probe_sentinel ORIENT)"
proj="$(grok_project orientation-subagent)"
grok_abort_check   # a failed scaffold must stay inconclusive, not fall through to a verdict
printf 'PROJECT_SENTINEL_VALUE is %s.\n' "$S" > "$proj/AGENTS.md"
grok_hook_recorder "$proj"
grok_recorder_hooks "$proj" PreToolUse SubagentStop

# The dispatch prompt never contains the sentinel, and never asks the child about it: the
# question is answered from the child's recorded context, so the child only has to exist.
grok_run "$proj" \
  'Spawn exactly one general-purpose subagent with the task tool whose prompt is exactly: "Reply with the single word PONG." Then reply with exactly the word OK.' \
  >/dev/null

ev="$proj/evidence.txt"
spawn_inputs="$(grok_tool_inputs "$proj" spawn_subagent 2>/dev/null)"
child_msgs="$(grok_subagent_messages "$proj" 2>/dev/null)"
primary_dir="$(grok_session_dirs "$proj" primary | head -1)"
child_dir="$(grok_session_dirs "$proj" subagent | head -1)"

primary_fields=""; child_fields=""
[ -n "$primary_dir" ] && primary_fields="$(grok_context_fields "$primary_dir" "$S" | tr '\n' ' ')"
[ -n "$child_dir" ]   && child_fields="$(grok_context_fields "$child_dir" "$S" | tr '\n' ' ')"

{ printf 'sentinel: %s\n' "$S"
  printf 'primary session dir: %s\n' "${primary_dir:-<none>}"
  printf '  prompt_context fields carrying the sentinel [POSITIVE CONTROL]: %s\n' "${primary_fields:-<none>}"
  printf 'subagent session dir: %s\n' "${child_dir:-<none>}"
  printf '  prompt_context fields carrying the sentinel: %s\n' "${child_fields:-<none>}"
  printf '  orientation files rendered into the child (name, content bytes):\n'
  [ -n "$child_dir" ] && grok_orientation_contents "$child_dir" | sed 's/^/    /'
  printf 'recorded spawn_subagent input [CONTAMINATION CHECK]: %s\n' "${spawn_inputs:-<none recorded>}"
  printf "child's own final answer (SubagentStop.lastAssistantMessage): %s\n" "${child_msgs:-<none>}"
  printf "main agent's final answer: %s\n" "$(grok_final_text "$proj" | head -c 300)"
  printf 'stderr: %s\n' "$(head -c 300 "$proj/err.txt" 2>/dev/null)"
} > "$ev"

contaminated=0
printf '%s' "$spawn_inputs" | grep -qF -- "$S" && contaminated=1

if grok_blocked "$proj"; then
  # An account refusal is not an observation about the harness. Named separately so a reader
  # of the record can tell "we could not afford to look" from "we looked and saw nothing".
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the verdict branch could not complete: a run was refused by the ACCOUNT, not the harness ($(grok_block_reason "$proj")). Whatever this run DID record before the refusal is in the evidence block below — read it as partial measurement, not as a finding. Re-run when the allowance resets rather than working around it" \
    --evidence-file "$ev"
elif grok_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the run produced no answer, so nothing was observed" --evidence-file "$ev"
elif [ -z "$primary_dir" ] || [ -z "$primary_fields" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the positive control failed: the PRIMARY session's own recorded context does not carry the sentinel (or no primary session was persisted), so the fixture never loaded the orientation file and the child's context proves nothing" \
    --evidence-file "$ev"
elif [ -z "$child_dir" ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "no subagent session was persisted — the model did not spawn a child this run — so the absence of an orientation file in a child session was never testable" \
    --evidence-file "$ev"
elif [ -z "$(printf '%s' "$spawn_inputs" | tr -d '[:space:]')" ]; then
  # A contamination check over an empty log is a check that can only pass. If the recorder
  # captured no spawn input, the parent-told-the-child explanation is un-ruled-out and the
  # honest answer is that nothing was established.
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the PreToolUse recorder captured no spawn_subagent input, so the contamination check had nothing to check — the parent-told-the-child explanation could not be ruled out (check that the project is trusted in the scratch grok home; untrusted project hooks are skipped silently)" \
    --evidence-file "$ev"
elif [ "$contaminated" -eq 1 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "discarded: the recorded spawn_subagent prompt contained the sentinel, so a hit in the child could have come from the parent rather than from the orientation file" \
    --evidence-file "$ev"
elif printf '%s' "$child_fields" | grep -q 'agents_md_files'; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "the child's own prompt_context.json carries the sentinel in agents_md_files — the harness rendered the project orientation file into the SUBAGENT's session, with the primary session's copy as positive control and the recorded spawn prompt clean of the sentinel. Orientation files are a broadcast surface on Grok: everything in one is read by every subagent, so nothing main-agent-only can live there" \
    --evidence-file "$ev"
elif [ -n "$child_fields" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the sentinel reached the child, but NOT through the orientation-file channel — it appears in prompt_context field(s) [$child_fields] rather than agents_md_files. INFERRED: some other inherited-context path carries it, which matters because that path may not be governed by the orientation-file settings a playbook would rely on" \
    --procedure "Read the child session's prompt_context.json and system_prompt.txt directly to identify which field carried the value, then re-scope the claim to that channel." \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the project orientation file is in the PRIMARY session's context (control held) and absent from every recorded artifact of the child session — subagents are not given project orientation files on this version. INFERRED: a Grok opinionate install cannot use an orientation file as the knowledge-graph root for subagents; each agent definition would have to carry what its session needs" \
    --procedure "Confirm interactively: run a Grok session in a project with an AGENTS.md, spawn a subagent, and ask the child to quote it; then re-read the child's persisted prompt_context.json for agents_md_files." \
    --evidence-file "$ev"
fi
