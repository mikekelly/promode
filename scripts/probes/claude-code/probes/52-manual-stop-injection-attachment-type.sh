#!/usr/bin/env bash
# O43(c): a Stop-hook injection persists in the transcript as type:"attachment" with
# attachment.type:"hook_additional_context" — undocumented, and shared with the SessionStart
# brief hook. The context-monitor replay tooling (scripts/replay-context-monitor.sh) reads
# transcripts on that shape, so a change there breaks replay silently.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O43(c)' \
  --claim 'Stop-hook injections persist in the transcript as type:attachment / attachment.type:hook_additional_context.' \
  --observed 'not covered headless by this suite: the probes run with --no-session-persistence, so no transcript survives to inspect. Probe 06 covers the injection'"'"'s behaviour, not its persisted shape.' \
  --procedure 'Re-run probe 06'"'"'s fixture WITHOUT --no-session-persistence, then grep the session JSONL under ~/.claude/projects/<slug>/ for hook_additional_context and confirm the attachment shape; remove the scratch project'"'"'s transcript directory afterwards.'
