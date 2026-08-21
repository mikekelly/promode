# Runbooks

This is the runbook hub for the opinionate repo — the single node, reachable in one hop from
[`CLAUDE.md`](CLAUDE.md), that links to every repeatable operational procedure. Each runbook
crystallises a recurring how-to that previously lived only in commit history or heads, so a future
agent reaches it from the knowledge-graph root instead of rediscovering it. Where a procedure can be
automated, the runbook defers to a script and links to it (per the agent-knowledge conventions in
`methodology/docs/agent-knowledge-wiki.md`).

Each runbook is a separate file under [`runbooks/`](runbooks/) — kept apart so each stays
cold-readable and states one idea in one home.

## Index

- [Cut a release / bump the version](runbooks/cut-a-release.md) — the opinion corpus is versioned
  by an annotated git tag (no manifest field — no plugin.json any more, T-9a); the tag → push flow.
- [Add a new subagent](runbooks/add-a-subagent.md) — the complete checklist of files to touch (the
  new `agents/<name>.md`, the brief's §delegation-map, the `CLAUDE.md` agents bullet list, the `README.md` table).
- [Sync a shared principle across its homes](runbooks/sync-a-shared-principle.md) — keeping the
  brief and the agent definitions consistent when a principle changes (they duplicate by design).
- [Verify hook delivery](runbooks/verify-hook-delivery.md) — the 10k cap, brief isolation,
  chunk registration, the off-harness fail-closed guard, and this repo's own `.claude/` alignment.
  Defers to [`scripts/check-hooks.sh`](scripts/check-hooks.sh) (CI-gated), and carries the
  live-render tier (probes 21 + 22) that is the only evidence Claude Code still runs the binding.
- **Re-inline this repo's own install** — this repo is the first consumer of its own methodology,
  by real copy (no plugin, architecture rev 7 §6.4). This repo *copies* because it sits at the
  point its references were probed at (rev 8 §0.5) — a consumer elsewhere derives instead. Edit `methodology/`, then run
  [`scripts/inline-methodology.sh`](scripts/inline-methodology.sh); never edit `.claude/` directly.
  The one-page why-and-where is [`.claude/README.md`](.claude/README.md); CI enforces it via
  [`scripts/check-inlined-copies.sh`](scripts/check-inlined-copies.sh). No separate runbook file:
  the procedure is one command, so the script + its README are the home (K4 — prefer the script).
  **One follow-on command:** the inlined copies are hashed in this repo's alignment node, so after
  re-inlining run `./scripts/check-alignment-node.sh --write-manifest` — otherwise the manifest
  claims hashes the tree no longer has, and CI says so.
- [Re-probe the harness after an upgrade](runbooks/re-probe-the-harness.md) — re-verifying the
  register's harness-pinned facts against the installed CLI, and what to do with a divergence.
  Defers to [`scripts/probes/claude-code/run.sh`](scripts/probes/claude-code/run.sh); the
  convention for all harness suites is [`scripts/probes/README.md`](scripts/probes/README.md).
