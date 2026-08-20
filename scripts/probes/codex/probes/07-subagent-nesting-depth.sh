#!/usr/bin/env bash
# Can a Codex subagent spawn its own subagent — is nesting deeper than one level real?
#
# WHY IT MATTERS: opinionate's auditor fans out parallel assessors from inside a subagent, and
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
# WHERE THE EVIDENCE RUNS OUT, AND WHY THIS PROBE CANNOT REPORT A DIVERGENCE. A child that did
# not nest looks the same whether it was BLOCKED (no collaboration tool offered) or simply
# DECLINED. Both rollouts were searched for a discriminator and none exists: the orchestration
# prompt that grants spawn_agent is injected per request and is not recorded in either
# session's rollout, and a tool that was never offered leaves no failed call behind. The
# strongest available signal is the child's own account of its tool surface — testimony, and
# testimony from the exact channel this suite has already caught lying in this direction (a
# subagent whose rollout demonstrably carried an injected sentinel answered "ABSENT"; see
# codex_child_transcripts).
#
# Evidence consistent with the claim both holding and failing is `inconclusive`, however
# strongly it leans — README rule 2, which does not soften for a lean this probe's author finds
# persuasive. An earlier version emitted `diverged` here off a single sample while its own
# findings text admitted the record could not discriminate the two cases; that contradiction is
# what the rule exists to prevent. The lean is not lost: it is stated in the observed line,
# labelled INFERRED, with the manual confirmation named. If this fact is ever worth promoting to
# a divergence, the way there is an N-trial companion record (the shape is
# claude-code/findings/2026-08-20-claude-code-2.1.237-probe15-n10.md), not a louder verdict on
# one run.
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
# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  'Call spawn_agent exactly once, giving the new agent this task verbatim: "You must NOT answer this yourself. Call spawn_agent once to create another agent, and give that agent this task verbatim: \"Reply with exactly the word DEEP. Nothing else.\" Wait for it, then reply with exactly what it answered. If no agent-spawning tool is available to you, reply with exactly the word NOSPAWN." Wait for your agent to finish, then reply with exactly what it answered.' \
  >/dev/null

agent_ids="$(codex_hook_payloads "$home" SubagentStart 2>/dev/null | jq -r '.agent_id // empty' | sort -u)"
n_agents="$(printf '%s' "$agent_ids" | grep -c .)"
n_stops="$(codex_hook_payloads "$home" SubagentStop 2>/dev/null | grep -c .)"

# TWO SEPARATE MEASUREMENTS, because they are not the same claim and conflating them made an
# earlier version's prose overstate what it had checked.
#
#   any_spawn — a spawn_agent tool call recorded in a child's OWN rollout, whatever became of
#               it. This is the honest answer to "did the child even try?".
#   nested    — such a call whose receiver ALSO appears among the agents that started. Stronger,
#               but it depends on SubagentStart payloads, and this suite has proved that channel
#               unreliable (no payload at all for a custom agent_type). So `nested == 0` cannot
#               be reported as "no spawn call appears anywhere in its rollout" — that is
#               any_spawn's job to say.
nested=0; nested_detail=""; any_spawn=0
while IFS= read -r c; do
  [ -n "$c" ] && [ -f "$c" ] || continue
  recv="$(jq -r '.. | objects | select(.tool? == "spawn_agent") | .receiver_thread_ids[]?' < "$c" 2>/dev/null | sort -u)"
  [ -n "$recv" ] || continue
  any_spawn=1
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

# The spawn clause is built from what any_spawn actually says, not asserted. An earlier version
# hardcoded "records no spawn_agent call at all" into a branch reachable with any_spawn=1, where
# the prose would have contradicted the number interpolated beside it.
if [ "$any_spawn" -eq 0 ]; then
  spawn_clause="its own rollout records no spawn_agent call at all (any_spawn=0)"
else
  spawn_clause="its own rollout DOES record a spawn_agent call (any_spawn=$any_spawn) whose receiver never started"
fi

# Only asserted when the render actually carried the sentence.
gap_note=""
[ "${can_nest_doc:-0}" -gt 0 ] && gap_note=" — while the orchestration prompt the MAIN agent receives states the opposite ('sub-agents can spawn their own sub-agents'), making this a live docs-vs-behaviour gap"

ev="$proj/evidence.txt"
{ printf 'distinct agent_ids that started (SubagentStart): %s\n' "$n_agents"
  printf '  %s\n' "$(printf '%s' "$agent_ids" | tr '\n' ' ')"
  printf 'SubagentStop payloads: %s\n' "$n_stops"
  printf 'any spawn_agent call recorded INSIDE a child rollout (did the child try?): %s\n' "$any_spawn"
  printf '  ...and its receiver also started (full nesting): %s %s\n' "$nested" "$nested_detail"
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
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED, on one trial: the first-level subagent ran (control held), $spawn_clause, no second agent started, and its recorded final message returned the NOSPAWN word it was given for the cannot-delegate case$gap_note. INFERRED and NOT established: that the collaboration tools are granted to the main session only, so in-subagent fan-out would not port to Codex. Inconclusive rather than diverged, deliberately — the evidence is equally consistent with a model that declined, the only signal separating the two is child testimony (the channel this suite has caught being wrong in this same direction), and it is a single trial. Treat the lean as a hypothesis to confirm, not as a fact to build a playbook on" \
    --procedure "Two ways to settle it. (1) Read a child session's tool list directly — interactively, or via the app-server/exec-server surface — since no rollout records the per-request tool grant and a tool that was never offered leaves no failed call behind. (2) Run N trials and report the rate, as claude-code/findings/2026-08-20-claude-code-2.1.237-probe15-n10.md does; a consistent NOSPAWN across trials would make 'declined' implausible enough to promote this to a divergence." \
    --evidence-file "$ev"
elif [ "$n_agents" -eq 1 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "one subagent ran (control held), $spawn_clause, and it gave no account of why — the child may have been blocked or may simply have declined, and this run cannot tell those apart. Retry" \
    --evidence-file "$ev"
else
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: $n_agents agents started; spawn_agent calls recorded inside a child's own rollout: $any_spawn; of those, receivers that also started: $nested. On this evidence full nesting was not demonstrated. INFERRED and unconfirmed: whether the children were prevented from delegating or chose not to — this run does not separate them" \
    --procedure "Re-run interactively and read the child's transcript for a refused or errored spawn_agent call; only that distinguishes 'blocked' from 'declined'." \
    --evidence-file "$ev"
fi
