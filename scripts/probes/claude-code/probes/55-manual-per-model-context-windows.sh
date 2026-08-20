#!/usr/bin/env bash
# O43(f): the per-model context windows and effort levels the advisory's occupancy bands are
# computed against. A window change silently rescales every band, so the advisory fires at the
# wrong occupancy with no error anywhere.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O43(f)' \
  --claim 'The pinned models'"'"' context windows and effort levels match what the advisory'"'"'s band arithmetic assumes.' \
  --observed 'not a harness behaviour a probe can drive: this is model-catalogue data, verified against documentation rather than by observation.' \
  --procedure 'Read the current model documentation for each pinned model, compare against the window figures in docs/decisions/2026-07-context-monitor.md, and re-run scripts/test-context-monitor.sh after any change.'
