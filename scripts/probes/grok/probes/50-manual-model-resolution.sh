#!/usr/bin/env bash
# The MODEL half of the resolution ladder: spawn override → role default → persona default →
# parent session.
#
# Opinionate's roster is a model+effort ladder (O13), so a Grok port needs to know which rung of
# that ladder can actually pin a model. Probe 08 measures the EFFORT half from each session's
# recorded summary.json; the same file records `current_model_id`, so the machinery is not
# what is missing.
#
# WHAT IS MISSING IS A SECOND MODEL. The account this suite runs on is entitled to exactly
# one (`grok models` → "Available models: * grok-4.6 (default)"), and with one model every
# rung of the ladder produces the same answer. A probe run under that entitlement would
# report "confirmed" for whatever it was asked, on evidence that cannot distinguish an
# override from a default — the textbook tautology. Recorded as manual-only rather than run,
# so the inventory keeps the fact instead of shedding it for being inconvenient.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'O13 analogue on Grok · survey §2 "Resolution of model/effort: spawn override → role default → persona default → parent"' \
  --claim 'A subagent model resolves spawn-override → role → persona → parent session.' \
  --observed 'not measurable on this account: `grok models` lists a single available model (grok-4.6), so an override and a default produce identical evidence and any verdict would be a tautology. The effort half of the same ladder IS measured, by probe 08.' \
  --procedure 'On an account entitled to two or more models: set [subagents.models].<type> in the grok home config.toml, a `model` key in the agent definition, and a role default, one at a time; spawn a child of that type and read `current_model_id` from the CHILD session summary.json under $GROK_HOME/sessions/<encoded-cwd>/<child-id>/. The parent runs on a deliberately different model so inheritance is distinguishable from a default. Re-check `grok models` first — a one-model account makes the whole procedure vacuous.'
