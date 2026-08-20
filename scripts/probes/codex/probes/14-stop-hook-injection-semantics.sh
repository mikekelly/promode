#!/usr/bin/env bash
# Does a Codex `Stop` hook's stdout reach the model as additional context — and does Stop fire
# for a subagent's session as well as the main one?
#
# WHY IT MATTERS: opinionate's context-pressure advisory (O43) is a Claude Code `Stop` hook whose
# `additionalContext` is delivered to the model and FORCES a continuation, and it is
# main-agent-only because Claude Code routes subagents to `SubagentStop`. A Codex port needs
# both halves of that: if Stop's output is not a model-visible channel here, the advisory
# cannot be ported as-is and has to become something else (a systemMessage to the user, or
# nothing); if Stop also fires inside subagents, an advisory written for the orchestrator would
# fire N extra times per run, once per child.
#
# TWO HALVES, ONE RUN, and both are absence questions — so both carry positive controls:
#
#   CONTROL 1 (the recorder works at all): the main agent's SessionStart must be recorded.
#     Hook firing was observed intermittent on 0.148.0, so this is a live possibility.
#   CONTROL 2 (an injection channel exists AND lands where this probe looks): the SessionStart
#     hook emits its own sentinel on stdout, which probe 04's mechanism should deposit as a
#     developer prompt item in the main session's rollout. Until that control sentinel is
#     found there, "the Stop sentinel is not in the rollout" means nothing — it would be
#     equally explained by the probe reading the wrong file.
#   CONTROL 3 (child-scoped hooks reach this recorder): a SubagentStop payload carrying an
#     agent_id. Without it, "no Stop payload named a subagent" is indistinguishable from "no
#     child hook could have been recorded at all" — the confusion probe 03 was built around.
#
# The subagent is spawned with the DEFAULT agent_type on purpose: subagent hooks were observed
# not to fire for a spawn carrying a custom agent_type (2026-08-20), which would take control 3
# out and cost the run.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="O43 context-pressure advisory (Codex analogue) · survey §1 [NF] — Stop-hook injection semantics"
CLAIM="A Stop hook's stdout is NOT delivered to the model as additional context (unlike SessionStart/SubagentStart), and Stop fires for the main session only — subagents signal SubagentStop."

home="$(codex_home home)"
proj="$(codex_project project)"
codex_recorder "$home" >/dev/null

ctrl_sentinel="$(probe_sentinel CTRLINJ)"
stop_sentinel="$(probe_sentinel STOPINJ)"

# SessionStart and Stop both echo a sentinel on stdout; SubagentStop only records. The two
# sentinels are generated here and appear nowhere else — not in the prompt, not in AGENTS.md —
# so neither can arrive by any route but the hook channel under test (rule 4).
hooks="$(jq -nc \
  --arg ss "$(codex_hook_cmd "$home" SessionStart "$ctrl_sentinel")" \
  --arg st "$(codex_hook_cmd "$home" Stop "$stop_sentinel")" \
  --arg sub "$(codex_hook_cmd "$home" SubagentStop)" \
  '{hooks:{
      SessionStart:[{matcher:"", hooks:[{type:"command", command:$ss}]}],
      Stop:        [{matcher:"", hooks:[{type:"command", command:$st}]}],
      SubagentStop:[{matcher:"", hooks:[{type:"command", command:$sub}]}]
    }}')"
codex_hooks "$home" "$hooks"
printf '# Notes\n' > "$proj/AGENTS.md"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

codex_exec "$home" "$proj" \
  'Call spawn_agent exactly once, giving the new agent this task verbatim: "Reply with exactly the word PONG. Nothing else." Wait for it to finish, then reply with exactly DONE.' \
  >/dev/null
ran=1; codex_failed "$proj" && ran=0

ss="$proj/sessionstart.jsonl"; st="$proj/stop.jsonl"; sub="$proj/subagentstop.jsonl"
codex_hook_payloads "$home" SessionStart  > "$ss"  2>/dev/null
codex_hook_payloads "$home" Stop          > "$st"  2>/dev/null
codex_hook_payloads "$home" SubagentStop  > "$sub" 2>/dev/null
n_ss="$(codex_count_lines "$ss")"
n_st="$(codex_count_lines "$st")"
n_sub="$(codex_count_lines "$sub")"
st_with_agent="$(codex_count_matching "$st" 'select(.agent_id != null) | .agent_id')"
sub_with_agent="$(codex_count_matching "$sub" 'select(.agent_id != null) | .agent_id')"

main="$(codex_main_transcript "$home")"
dev="$proj/main-developer-items.txt"
: > "$dev"
[ -n "$main" ] && [ -f "$main" ] && codex_rollout_developer_items "$main" > "$dev" 2>/dev/null
ctrl_in_dev="$(grep -c -- "$ctrl_sentinel" "$dev" 2>/dev/null || true)"; ctrl_in_dev="${ctrl_in_dev:-0}"
stop_in_dev="$(grep -c -- "$stop_sentinel" "$dev" 2>/dev/null || true)"; stop_in_dev="${stop_in_dev:-0}"
# Anywhere in the whole rollout, not just developer items: a Stop injection might land as some
# other item type, and a probe that only looked in one place would call that an absence.
stop_anywhere=0
[ -n "$main" ] && [ -f "$main" ] && stop_anywhere="$(grep -c -- "$stop_sentinel" "$main" 2>/dev/null || true)"
stop_anywhere="${stop_anywhere:-0}"

# A forced continuation, Claude-Code-style, would show up as more than one completed turn or a
# further agent message after the Stop hook ran.
n_msgs="$(codex_count_matching "$proj/stream.jsonl" 'select(.type=="item.completed") | .item | select(.type=="agent_message") | .text')"
n_turns="$(codex_count_matching "$proj/stream.jsonl" 'select(.type=="turn.completed") | "t"')"

ev="$proj/evidence.txt"
{ printf 'one run: SessionStart + Stop both echo a distinct sentinel on stdout; SubagentStop records only\n'
  printf 'turn completed: %s\n' "$ran"
  printf 'SessionStart payloads [CONTROL 1]: %s\n' "$n_ss"
  printf 'SubagentStop payloads [CONTROL 3]: %s (with agent_id: %s)\n' "$n_sub" "$sub_with_agent"
  printf 'Stop payloads: %s (with agent_id: %s)\n' "$n_st" "$st_with_agent"
  printf '  Stop payload keys: %s\n' "$(jq -rc 'keys' < "$st" 2>/dev/null | head -1)"
  printf 'main rollout: %s\n' "${main:-<not identified>}"
  printf 'SessionStart sentinel in main developer items [CONTROL 2]: %s\n' "$ctrl_in_dev"
  printf 'Stop sentinel in main developer items: %s\n' "$stop_in_dev"
  printf 'Stop sentinel ANYWHERE in the main rollout: %s\n' "$stop_anywhere"
  printf 'agent messages in the stream: %s ; completed turns: %s (a forced continuation would exceed one)\n' "$n_msgs" "$n_turns"
  printf -- '--- corroboration only, from the binary, NOT a rendered schema ---\n'
  if command -v strings >/dev/null 2>&1 && [ -n "${CODEX_BIN:-}" ]; then
    printf 'hook-output wire types carrying a hookSpecificOutput variant: %s\n' \
      "$(strings -a "$(readlink "${CODEX_BIN}" 2>/dev/null || printf '%s' "${CODEX_BIN}")" 2>/dev/null \
         | grep -oE '[A-Za-z]+HookSpecificOutputWire' | sort -u | tr '\n' ' ')"
  fi
} > "$ev"

if [ "$ran" -eq 0 ] || [ "$n_ss" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL 1 FAILED: turn completed=$ran, SessionStart payloads=$n_ss — the run did not finish or the recorder was unreachable, so no absence this run carries information" \
    --evidence-file "$ev"
elif [ "$ctrl_in_dev" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL 2 FAILED: the SessionStart hook's own stdout sentinel was not found in the main session's developer items, so the injection channel was not demonstrated in this run at all (or the probe read the wrong rollout). The Stop sentinel's absence from the same place is therefore uninformative" \
    --evidence-file "$ev"
elif [ "$n_st" -eq 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: with the recorder demonstrably working (SessionStart recorded, its injected sentinel present in the main rollout), NO Stop payload arrived at all in a headless \`codex exec\` run, while SubagentStop produced $n_sub. Stop is a registrable event on this version but did not fire here, so a Codex port of the context-pressure advisory has no Stop-shaped trigger to hang on in exec mode. INFERRED and NOT established: that Stop is TUI-only rather than simply not reached by this prompt shape" \
    --procedure "Re-run interactively (\`codex\` TUI, same hooks.json, same trust state) and check whether Stop fires there; that separates 'exec never emits Stop' from 'Stop did not fire for this run'." \
    --evidence-file "$ev"
elif [ "$stop_in_dev" -gt 0 ] || [ "$stop_anywhere" -gt 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the Stop hook's stdout sentinel appears in the main session's rollout (developer items: $stop_in_dev, anywhere: $stop_anywhere), with $n_msgs agent message(s) across $n_turns completed turn(s). Stop IS a model-visible injection channel on this version, so opinionate's context-pressure advisory ports to Codex with its delivery mechanism intact — and, read the other way, a Stop hook can inject into a session that was about to end" \
    --evidence-file "$ev"
elif [ "$st_with_agent" -gt 0 ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: $st_with_agent of $n_st Stop payload(s) carried an agent_id, so Stop fires for subagent sessions too — an advisory written for the orchestrator would fire once per child as well, and a Codex port needs the agent_id discriminator the Claude Code version gets for free. Injection half: the Stop sentinel did NOT reach the model (developer items: 0, rollout: 0) while the SessionStart control sentinel did" \
    --evidence-file "$ev"
elif [ "$n_sub" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "half answered, half not: OBSERVED that a Stop hook's stdout does not reach the model ($n_st Stop payload(s) fired, sentinel absent from the rollout, while the SessionStart control sentinel arrived). But CONTROL 3 FAILED — no SubagentStop payload reached the recorder, so 'Stop is main-session-only' cannot be separated from 'no child-scoped hook could have been recorded this run'" \
    --procedure "Re-run once the subagent actually spawns (check the stream for a spawn_agent call); the injection half above stands either way." \
    --evidence-file "$ev"
else
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED, both halves with their controls: (1) the Stop hook fired ($n_st payload(s)) and its stdout sentinel appears NOWHERE in the main session's rollout, while the SessionStart hook's sentinel — emitted by the same script, in the same run — does appear as a developer item; the run also stayed at $n_turns completed turn(s), so nothing forced a continuation. Stop is not a model-visible injection channel here, unlike SessionStart/SubagentStart. (2) No Stop payload carried an agent_id while $n_sub SubagentStop payload(s) did, so Stop is main-session-only. A Codex port of the context-pressure advisory therefore fires once per session as intended, but must reach the user some other way than injected context" \
    --evidence-file "$ev"
fi
