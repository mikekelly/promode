# Observation: a SendMessage queued to a running agent may not be acted on — one loss, one unacknowledged delivery

**Date:** 2026-08-20 · **Harness:** Claude Code 2.1.237 · **Kind:** in-session observation, manual-only (not a scripted probe — SendMessage is a main-agent tool; a headless reproduction needs a driver that can hold a live subagent and message it mid-turn).

## What was observed (twice, same session)

`cc-sendmessage-queued-loss` — observation id for register citation.

`SendMessage` to a background agent returns one of two results:
- `"Resuming agent <id>"` — the agent was idle; the message re-woke it. **Delivered reliably, every time.**
- `"Message queued for delivery to <id> at its next tool round."` — the agent was mid-turn. **Two observed cases, different outcomes:** (1) the README agent (task 59) explicitly reported it *never received* the queued message — its next input after finishing was the follow-up status check; (2) the CTO agent (task 53) later confirmed the queued copy *did arrive* alongside the resend, but its intervening report had ended without acknowledging or acting on it — delivery without action, indistinguishable from loss to the sender until the resend. In neither case was a bounce or error surfaced.

**CORRECTION (same day):** an earlier version of this note stated "lost in both observed cases". Case 2 was delivered-but-unacted, not lost. The mechanism is therefore NOT established as "dropped when the turn ends" — the honest statement is: a queued message to a mid-turn agent is not reliably acted on, and the sender cannot tell delivery from loss without receipt confirmation.

## Consequence for orchestration

A queued message is fire-and-hope. Steering a *running* agent needs a delivery check: read its next report for receipt, and if absent, resend after it goes idle (the resume path). Cheapest protocol: ask for explicit receipt confirmation in any steer sent to a running agent.

## Settling it properly

Procedure for a future probe: spawn a subagent with a known multi-tool-call task; from the main agent, send a message immediately after its *last* tool call begins; observe whether the message is delivered (agent references it) or dropped; repeat with the message sent mid-task (before further tool calls) as the positive control. Record delivery vs loss per timing.

Provenance: `tasks/53-multiharness-cto-draft.md` (the CTO agent, rev 6 cycle — "no plugin" ruling message lost; resent via resume) and `tasks/59-readme-rewrite.md` (the README agent — owner-refinement message lost; agent explicitly reported never receiving it).
