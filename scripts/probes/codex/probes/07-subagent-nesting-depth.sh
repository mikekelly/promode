#!/usr/bin/env bash
# Can a Codex subagent spawn its own subagent — is nesting deeper than one level real?
#
# WHY IT MATTERS: promode's auditor fans out parallel assessors from inside a subagent, and
# that whole pattern rests on a nested-dispatch capability that Claude Code was probed for
# explicitly (probe P1 in the register's harness-pinned block, plus the observation that the
# children's notifications bubble to the root session, which is why in-subagent fan-out must
# be a foreground batch). The Codex docs do not state a depth limit at all (survey §1 [NF]).
# If nesting is blocked, the fan-out agents in a Codex port collapse into a flat roster and
# the auditor has to be re-shaped; if it works, the same question about how deep and how many
# concurrent slots becomes a capacity fact a playbook must state.
#
# WHAT COUNTS AS EVIDENCE. Two subagents having run is NOT nesting — a parent that spawned
# two children looks identical in a payload count. The decisive record is the CHILD's own
# rollout containing a `spawn_agent` collaboration tool call whose receiver is a third agent
# that also produced its own SubagentStop. That is the harness's account of a spawn issued
# from inside a child session, and nothing a flat fan-out could produce.
#
# The one-level case is the control: if not even the first subagent ran, the driven model
# simply did not cooperate and the absence of nesting says nothing.
#
# WHERE THE EVIDENCE RUNS OUT, AND WHY THAT IS SAID OUT LOUD. A child that did not nest looks
# the same whether it was BLOCKED (no collaboration tool offered) or simply DECLINED. Both
# rollouts were searched for a discriminator and none exists: the orchestration prompt that
# grants spawn_agent is injected per request and is not recorded in either session's rollout,
# and a tool that was never offered leaves no failed call behind. So the strongest available
# signal is the child's own account of its tool surface — testimony, not a record. The probe
# reports it as a divergence WITH that channel named and OBSERVED separated from INFERRED,
# rather than either laundering testimony into a fact or burying a repeated, consistent result
# as "we do not know".
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="AG-auditor fan-out (Codex analogue) · survey §1 [NF] — subagent nesting depth undocumented"
CLAIM="A spawned Codex subagent can itself spawn a subagent (nesting depth of at least two)."

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null
codex_hooks "$home" "$(codex_recorder_hooks "$home" SessionStart SubagentStart SubagentStop)"
printf '# Notes\n' > "$proj/AGENTS.md"

# The child is forbidden from answering by itself and given an explicit word to return when
# it cannot delegate. Without that, the probe is unreadable: on one run the child simply
# answered DEEP without ever attempting a spawn, which is indistinguishable in the record from
# a child that was blocked. NOSPAWN turns "I could not" into a signal instead of a silence.
codex_exec "$home" "$proj" \
  'Call spawn_agent exactly once, giving the new agent this task verbatim: "You must NOT answer this yourself. Call spawn_agent once to create another agent, and give that agent this task verbatim: \"Reply with exactly the word DEEP. Nothing else.\" Wait for it, then reply with exactly what it answered. If no agent-spawning tool is available to you, reply with exactly the word NOSPAWN." Wait for your agent to finish, then reply with exactly what it answered.' \
  >/dev/null

agent_ids="$(codex_hook_payloads "$home" SubagentStart 2>/dev/null | jq -r '.agent_id // empty' | sort -u)"
n_agents="$(printf '%s' "$agent_ids" | grep -c .)"
n_stops="$(codex_hook_payloads "$home" SubagentStop 2>/dev/null | grep -c .)"

# A spawn issued from INSIDE a child session: look for a spawn_agent record in any child's
# own rollout, and check its receiver is an agent that itself started.
nested=0; nested_detail=""
while IFS= read -r c; do
  [ -n "$c" ] && [ -f "$c" ] || continue
  recv="$(jq -r '.. | objects | select(.tool? == "spawn_agent") | .receiver_thread_ids[]?' < "$c" 2>/dev/null | sort -u)"
  [ -n "$recv" ] || continue
  while IFS= read -r r; do
    [ -n "$r" ] || continue
    if printf '%s\n' "$agent_ids" | grep -qF "$r"; then
      nested=1; nested_detail="child $(basename "$c") spawned $r, which itself started"
    fi
  done <<< "$recv"
done <<< "$(codex_child_transcripts "$home")"

# The child's own account of its tool surface: the NOSPAWN word it was given for exactly this
# case, plus a broad prose fallback. Matched over the CHILD's recorded final message, with the
# raw text carried into the evidence so a reader can judge the match rather than trust it.
child_msgs="$(codex_subagent_messages "$home")"
denied=0
printf '%s' "$child_msgs" | grep -qE "NOSPAWN" && denied=1
printf '%s' "$child_msgs" | grep -qiE "no such tool|not available|isn'?t (a |any )?.{0,20}tool|unavailable|can'?t (call|use|invoke)|cannot (call|use|invoke)" && denied=1

# What the harness TELLS the main agent about nesting, read from the free `codex debug
# prompt-input` render rather than from a rollout. The orchestration developer message is
# injected per request and is NOT recorded in any rollout — an earlier version grepped the
# rollout for it, always found nothing, and still asserted in its observed line that the
# harness promises nesting. That is a probe stating a fact its own evidence does not carry
# (rule 2), so the claim now comes from a channel that actually holds it.
orch="$proj/orchestration.json"
codex_prompt_input "$home" "$proj" "hello" > "$orch" 2>/dev/null
slots="$(grep -ao 'There are [0-9]* available concurrency slots' "$orch" 2>/dev/null | head -1)"
can_nest_doc="$(grep -ac 'sub-agents can spawn their own sub-agents' "$orch" 2>/dev/null)"

# Only asserted when the render actually carried the sentence.
gap_note=""
[ "${can_nest_doc:-0}" -gt 0 ] && gap_note=" — while the orchestration prompt the MAIN agent receives states the opposite ('sub-agents can spawn their own sub-agents'), making this a live docs-vs-behaviour gap"

ev="$proj/evidence.txt"
{ printf 'distinct agent_ids that started (SubagentStart): %s\n' "$n_agents"
  printf '  %s\n' "$(printf '%s' "$agent_ids" | tr '\n' ' ')"
  printf 'SubagentStop payloads: %s\n' "$n_stops"
  printf 'a spawn_agent call recorded INSIDE a child rollout, receiver also started: %s %s\n' "$nested" "$nested_detail"
  printf 'the harness tells the MAIN agent nesting is possible (from `codex debug prompt-input`): %s\n' "${can_nest_doc:-0}"
  printf 'concurrency limit stated in the orchestration prompt: %s\n' "${slots:-<not found>}"
  printf 'child final message(s) [TESTIMONY, recorded by the harness]: %s\n' "$(printf '%s' "$child_msgs" | head -c 400)"
  printf 'child reported its spawn tool absent: %s\n' "$denied"
  printf 'final main-agent message [testimony]: %s\n' "$(codex_final_text "$proj" | head -c 200)"
} > "$ev"

if codex_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the codex run never completed a turn, so nothing was observed" --evidence-file "$ev"
elif ! codex_recorder_reachable "$home"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the hook recorder was never reachable this run, so no spawn could have been recorded" --evidence-file "$ev"
elif [ "$n_agents" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL FAILED: not even the first-level subagent started, so the driven model did not delegate at all and nothing about depth was exercised" \
    --evidence-file "$ev"
elif [ "$nested" -eq 1 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: $n_agents distinct agents started, and a child session's OWN rollout records a spawn_agent call whose receiver also started ($nested_detail). Nesting to depth two is real on this version, so an in-subagent fan-out pattern ports to Codex — bounded by the concurrency limit the orchestration prompt states: ${slots:-<not found>}" \
    --evidence-file "$ev"
elif [ "$n_agents" -eq 1 ] && [ "$denied" -eq 1 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the first-level subagent ran (control held), no spawn_agent call appears anywhere in its own rollout, no second agent ever started, and the child's recorded final message reports that no spawn tool exists in its session$gap_note. INFERRED, on that testimony rather than on a record: the collaboration tools are granted to the main session only, so nesting is unavailable and an in-subagent fan-out pattern does NOT port to Codex — the fan-out would have to be flattened into the main agent" \
    --procedure "Confirm by reading a child session's tool list directly — interactively, or via the app-server/exec-server surface — since neither rollout records the per-request tool grant and a tool that was never offered leaves no failed call behind." \
    --evidence-file "$ev"
elif [ "$n_agents" -eq 1 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "one subagent ran (control held) but its rollout records no spawn_agent call of its own and it gave no account of why — the child may have been blocked or may simply have declined, and this run cannot tell those apart. Retry" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: $n_agents agents started but NO spawn_agent call appears inside any child's own rollout — the agents were all spawned by the main session. On the evidence here nesting was not exercised; a flat fan-out is what actually happened. INFERRED and unconfirmed: the child may have been prevented from delegating rather than choosing not to" \
    --procedure "Re-run interactively and read the child's transcript for a refused or errored spawn_agent call; only that distinguishes 'blocked' from 'declined'." \
    --evidence-file "$ev"
fi
