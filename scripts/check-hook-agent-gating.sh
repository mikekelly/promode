#!/usr/bin/env bash
# Guardrail: the main-agent brief must reach the MAIN agent only, never a subagent.
# The delivery hook (methodology/hooks/opinionate-main-context.sh) exits silently when
# stdin carries an "agent_id" field, which Claude Code includes on a SUBAGENT hook call
# and omits for the main agent.
#
# WHAT ACTUALLY ISOLATES THE BRIEF (probed 2.1.237, 2026-08-20 — probe
# 04-sessionstart-subagent-gating in scripts/probes/claude-code/findings/): isolation is
# STRUCTURAL, not filtered. SessionStart never fires for a subagent's own session at all
# (measured across the four documented sources AND a ".*" wildcard matcher with a holding
# positive control, with the recorder proven reachable from inside the subagent session);
# the subagent-scoped event is SubagentStart, carrying agent_id/agent_type, and opinionate
# registers no hook on it. So the gate below describes a filter this version never
# exercises.
#
# The gate — and this check — stay anyway, deliberately: it is one grep, it guards a
# regression of UNDOCUMENTED behaviour (nothing promises SessionStart will keep skipping
# subagent sessions), and agent_id remains the documented main-vs-subagent discriminator
# elsewhere in the hook API. Read this check as a guard on the belt-and-braces layer, not
# as the proof of isolation. We assert both directions against the real hook:
#   - stdin WITH "agent_id"    -> empty output (brief withheld)
#   - stdin WITHOUT "agent_id" -> non-empty brief output
#
# SCOPE: only BRIEF-DELIVERY hooks (those whose args reference OPINIONATE_MAIN_AGENT.md),
# mirroring check-hook-chunk-registration.sh. Other command hooks (e.g. the Stop
# context-monitor) do not deliver the brief and are legitimately silent on a synthetic
# no-transcript main stdin — the brief-delivery contract does not apply to them. Their
# own main-only gating is structural (the context-monitor is Stop-only-registered; Stop
# fires for the main agent only, subagents fire SubagentStop). Requires jq. Exit 1 on
# violation.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# CONSUMER INTERFACE (task 74's findings P-2/P-3; contract + examples in scripts/README.md,
# held by scripts/test-guards-consumer-interface.sh). This guard is one of the six the Claude Code
# playbook names as the crystallised half of a goal's verification — and a consumer receives none
# of them (they are not in scripts/inline-map.sh), so the only way to run one against a project is
# to point it there from upstream. Two variables do that, and they are the same two on every hook
# guard: METHODOLOGY_DIR is the tree the registrations' `.claude/opinionate/...` args resolve
# against (a consumer's is `<project>/.claude/opinionate`), and HOOKS_FILE is the JSON that
# declares them (upstream: the settings fragment; a consumer: its own `.claude/settings.json`).
METHODOLOGY="${METHODOLOGY_DIR:-$REPO/methodology}"
HOOKS="${HOOKS_FILE:-$METHODOLOGY/hooks/settings.hooks.json}"
MAIN_STDIN='{"source":"startup","hook_event_name":"SessionStart"}'
SUB_STDIN='{"source":"startup","hook_event_name":"SessionStart","agent_id":"abc123"}'
fail=0; checked=0

[ -f "$HOOKS" ] || { echo "no settings.hooks.json — nothing to check ($HOOKS)"; exit 0; }

run_hook() {  # $1=stdin  rest=cmd+args ; echoes char count of stdout
  local stdin="$1"; shift
  printf '%s' "$stdin" | "$@" 2>/dev/null | wc -m | tr -d ' '
}

while IFS=$'\t' read -r event command argsjson; do
  # Template args carry the consumer-facing ".claude/opinionate/..." path (T-9a, §6.4 — no
  # more ${CLAUDE_PLUGIN_ROOT} rewrite). Swap that prefix for this tree's real methodology/
  # location so the check exercises the TEMPLATE — deliberately, even though an inlined copy
  # now exists (T-9b): the copy is held byte-identical by check-inlined-copies.sh, so
  # checking the source checks both, and a template regression cannot hide behind a stale
  # inline.
  cmd="${command}"
  args=()
  while IFS= read -r a; do args+=("${a/#.claude\/opinionate/$METHODOLOGY}"); done \
    < <(printf '%s' "$argsjson" | jq -r '.[]?')
  checked=$((checked + 1))
  label="$event ${args[*]:-}"

  sub_len="$(run_hook "$SUB_STDIN" "$cmd" "${args[@]}")"
  main_len="$(run_hook "$MAIN_STDIN" "$cmd" "${args[@]}")"

  if [ "${sub_len:-0}" -ne 0 ]; then
    printf 'FAIL  subagent  %-28s emitted %s chars (brief leaked to subagent)\n' "$label" "$sub_len"; fail=1
  else
    printf 'ok    subagent  %-28s withheld\n' "$label"
  fi
  if [ "${main_len:-0}" -le 0 ]; then
    printf 'FAIL  main      %-28s emitted nothing (brief not delivered)\n' "$label"; fail=1
  else
    printf 'ok    main      %-28s delivered %s chars\n' "$label" "$main_len"
  fi
done < <(jq -r '
  .hooks | to_entries[] as $e | $e.value[]? as $entry | $entry.hooks[]?
  | select(.type == "command")
  | select(any(.args[]?; type == "string" and contains("OPINIONATE_MAIN_AGENT.md")))
  | [$e.key, .command, ((.args // []) | @json)] | @tsv
' "$HOOKS" | sort -u)

# A registrations file declaring no BRIEF-DELIVERY hook must FAIL, never pass. "✓ all 0 hook(s):
# brief withheld from subagents" is a green line for a project where the brief is never delivered
# at all — and it is indistinguishable from a real one, which is the failure class this guard lives
# inside (task 78 item 11, red-first in scripts/test-check-hook-agent-gating.sh; the same floor
# check-hook-output-limits.sh gained in task 77).
if [ "$checked" -eq 0 ]; then
  echo "FAIL  $HOOKS declares no brief-delivery hook — this guard would be checking nothing, and"
  echo "      would report that as a pass"
  fail=1
fi

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ agent_id gate broken — the brief's belt-and-braces isolation layer no longer holds."
  exit 1
fi
echo "✓ all ${checked} hook(s): brief withheld from subagents, delivered to main agent"
