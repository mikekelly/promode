#!/usr/bin/env bash
# Personas: are they injected into a subagent's conversation as a `<system-reminder>`?
#
# Documented as a subagent-only behavioural overlay, and interesting to opinionate because it
# would be a per-child instruction channel separate from both the orientation files (which
# probe 03 shows reach every child) and the primary agent definition (which probe 04 shows
# reaches none). Two facts make it hard to drive: the docs say the main agent does NOT pass a
# persona name at spawn ("personas apply through resolution and roles"), and a
# requested-but-unresolvable persona fails the spawn closed.
#
# WHY MANUAL RATHER THAN A VERDICT. Two fixtures were built and driven while writing this
# suite, and neither produced anything to measure:
#   - `.grok/personas/<name>.toml` + `.grok/roles/<name>.toml` in the project: the role name
#     was not offered as a spawnable subagent type, no child session was created, and the
#     primary session's `prompt_context.json` carried `persona_summaries: []`.
#   - the same two objects declared as `[subagents.personas.<name>]` and
#     `[subagents.roles.<name>]` in the grok home config.toml: same result, and the model
#     reported no spawn tool would take the type.
# Both outcomes are equally consistent with "personas are not wired on this build" and with
# "the fixture named the wrong attachment path" — and an inference is not an observation, so
# neither `confirmed` nor `diverged` is available. Recording the attempt keeps the next
# reader from repeating it blind.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'per-child instruction channel on Grok · survey §2 "Personas — injected into the subagent'"'"'s conversation as a <system-reminder>"' \
  --claim 'A persona attached through role/config resolution is injected into a subagent as a <system-reminder>.' \
  --observed 'not driven to a verdict: two fixtures (project .grok/personas + .grok/roles files, and [subagents.personas.*] + [subagents.roles.*] in config.toml) each produced no spawnable role type, no child session, and an empty persona_summaries in the primary session context — equally consistent with personas being unwired on this build and with the fixture using the wrong attachment path, so no verdict is honest. The context field to watch (`persona_summaries`) and the injection channel to search (the child session'"'"'s chat_history.jsonl) are both identified.' \
  --procedure 'Interactively, in a session where a persona is known to be in use: (1) confirm the persona is discovered at all — the primary session'"'"'s $GROK_HOME/sessions/<encoded-cwd>/<id>/prompt_context.json has a `persona_summaries` array, empty when none resolved; (2) spawn a child through whatever route the current build documents for attaching one; (3) grep that CHILD session'"'"'s chat_history.jsonl for the persona text and for a <system-reminder> wrapper. If persona_summaries stays empty with a persona configured, the feature is not wired on that build and THAT is the finding — record it rather than treating the silence as the probe'"'"'s fault.'
