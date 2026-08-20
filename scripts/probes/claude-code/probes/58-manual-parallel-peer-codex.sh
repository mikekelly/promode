#!/usr/bin/env bash
# O14: high-stakes decisions task the deep tier and Codex in parallel, neither shown the
# other's answer, then synthesise — Codex is a peer, not a reviewer. Whether that peer CLI is
# present and drivable is an environment fact about another harness, not about Claude Code.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register O14 \
  --claim 'A peer CLI (Codex) is installed and drivable for unprimed parallel answers.' \
  --observed 'deliberately out of scope for this suite: the Codex surface belongs to its own probe suite (task 50), and probing it here would fork the convention across two homes.' \
  --procedure 'Covered by scripts/probes/codex/ once that suite exists; until then check `codex --version` by hand and confirm a non-interactive prompt path.'
