# Observation: a SendMessage queued to a running agent is lost if its turn ends first

**Date:** 2026-08-20 · **Harness:** Claude Code 2.1.237 · **Kind:** in-session observation, manual-only (not a scripted probe — SendMessage is a main-agent tool; a headless reproduction needs a driver that can hold a live subagent and message it mid-turn).

## What was observed (twice, same session)

`cc-sendmessage-queued-loss` — observation id for register citation.

`SendMessage` to a background agent returns one of two results:
- `"Resuming agent <id>"` — the agent was idle; the message re-woke it. **Delivered reliably, every time.**
- `"Message queued for delivery to <id> at its next tool round."` — the agent was mid-turn. **Lost in both observed cases:** the agent finished its current turn without another tool round (its remaining work was the final report), the queued message was never seen, and no bounce or error was surfaced to the sender. Detected only because the agent's report lacked any reference to the message's content (second occurrence: the agent was asked to confirm receipt and its report did not).

## Consequence for orchestration

A queued message is fire-and-hope. Steering a *running* agent needs a delivery check: read its next report for receipt, and if absent, resend after it goes idle (the resume path). Cheapest protocol: ask for explicit receipt confirmation in any steer sent to a running agent.

## Settling it properly

Procedure for a future probe: spawn a subagent with a known multi-tool-call task; from the main agent, send a message immediately after its *last* tool call begins; observe whether the message is delivered (agent references it) or dropped; repeat with the message sent mid-task (before further tool calls) as the positive control. Record delivery vs loss per timing.

Provenance: `tasks/53-multiharness-cto-draft.md` (the CTO agent, rev 6 cycle — "no plugin" ruling message lost; resent via resume) and `tasks/59-readme-rewrite.md` (the README agent — owner-refinement message lost; agent explicitly reported never receiving it).
