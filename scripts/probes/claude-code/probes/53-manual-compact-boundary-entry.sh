#!/usr/bin/env bash
# O43(d): the compact_boundary system entry is written for both auto and manual compaction, in
# the same transcript file. The context-pressure advisory resets its band state on that entry,
# so a change would make the advisory either re-fire immediately or go silent after a
# compaction.
#
# Recorded as manual-only so the harness-pinned inventory stays COMPLETE. A fact that cannot
# be scripted is still a fact that must be re-checked on every harness upgrade; dropping it
# from the suite would quietly shrink the inventory to whatever happened to be easy.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O43(d)' \
  --claim 'A compact_boundary system entry is written for both auto and manual compaction, in the same transcript file.' \
  --observed 'not scriptable cheaply: reaching a genuine auto-compaction means filling a real context window, which no cheap probe can do.' \
  --procedure 'In an interactive session run /compact and confirm a compact_boundary entry appears in the session JSONL; for the auto path, set --autocompact to its smallest window, drive a long turn, and confirm the same entry with the auto trigger.'
