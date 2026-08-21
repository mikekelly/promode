#!/usr/bin/env bash
# What does the harness do with a PROJECT agent definition whose `name:` contains a colon?
#
# WHY THIS PROBE EXISTS — a claim outran its evidence, and it was load-bearing. Task 64's
# findings record stated as fact that "the harness reserves `:` for plugin-scoped identifiers
# and rejects a def whose `name:` contains one". Probes 21 and 22 established that project
# defs load and dispatch under their BARE names; neither ever wrote a colon into a `name:`
# field. The rejection half was doc-research and inference dressed as observation, and task 66
# then swept ~145 occurrences of `opinionate:<agent>` out of the corpus on the strength of it
# — a corpus-wide rename resting on an unmeasured sentence. This probe measures it.
#
# It deliberately does NOT ask "should names be bare". The bare-names ruling may stand on
# simpler grounds (the prefix was a plugin-namespace artifact and the plugin is retired; a
# name that does not match the roster is an unresolvable dispatch). That is a maintainer call.
# This probe answers only the factual half: is a colon-named project def rejected, silently
# renamed, or accepted as written?
#
# THREE OUTCOMES, ALL DISTINGUISHABLE FROM THE SAME EVIDENCE (`init.agents` — the harness's
# own statement of what the session can dispatch, not the model's account of it):
#   * absent            -> the def did not load: the name is rejected
#   * present, verbatim -> accepted as written (and then: is it dispatchable? the run tries)
#   * present, altered  -> accepted but renamed (mangled, truncated, or taken from the file)
#
# POSITIVE CONTROL (the part that makes a null result mean anything): a second, bare-named def
# sits in the SAME directory. If the colon-named def is absent and the bare one is present,
# the colon is the difference. If NEITHER loads, the scratch project's `.claude/agents/` is
# simply not working in this run and the probe reports `inconclusive` — it must never let a
# broken fixture masquerade as a harness fact.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="§8-C12 · task 64 finding 1 · task 66 bare-dispatch-names sweep"
CLAIM="Claude Code does not expose a project .claude/agents/ definition whose name: contains a colon — it is undispatchable under any name, with no load-time diagnostic. Worded as 'not exposed' and not 'rejects': what is measured is the roster, so this probe cannot tell a loader that parses and refuses from one that never looks."

S="$(probe_sentinel)"
COLON_NAME="opinionate:probe23-$S"
BARE_NAME="probe23-bare-$S"

proj="$(cc_project agent-name-with-colon)"
printf '# Notes\n' > "$proj/CLAUDE.md"
mkdir -p "$proj/.claude/agents"

# The def under test. Filename deliberately does NOT contain the colon (a filename is not a
# name here, and a colon in a filename would confound a filesystem question with a naming one).
{ printf -- '---\n'
  printf 'name: %s\n' "$COLON_NAME"
  printf 'description: Probe fixture — a project agent whose name carries a plugin-style colon.\n'
  printf 'model: haiku\n'
  printf -- '---\n\n'
  printf 'Reply with exactly COLON_OK_%s and nothing else.\n' "$S"
} > "$proj/.claude/agents/probe23-colon.md"

# POSITIVE CONTROL, same directory, same shape, bare name.
{ printf -- '---\n'
  printf 'name: %s\n' "$BARE_NAME"
  printf 'description: Probe fixture — the bare-named control for the colon test.\n'
  printf 'model: haiku\n'
  printf -- '---\n\n'
  printf 'Reply with exactly BARE_OK_%s and nothing else.\n' "$S"
} > "$proj/.claude/agents/probe23-bare.md"

cc_hook_recorder "$proj"
# The dispatch attempt is aimed at the colon name AS WRITTEN. If the harness accepted it, this
# is what proves it is usable and not merely listed; if it rejected it, the roster already
# says so and the failed dispatch costs nothing extra.
cc_run "$proj" \
  "Call the Agent tool once with subagent_type \"$COLON_NAME\", run_in_background false, prompt \"Report.\". If that subagent_type is not available, reply exactly NO_SUCH_AGENT. Then reply DONE." \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent >/dev/null

s="$proj/stream.jsonl"
probe_jsonl "$s" 'select(.subtype=="init") | .agents[]?' | sort > "$proj/roster.txt"
roster="$(tr '\n' ' ' < "$proj/roster.txt")"

colon_present=0; grep -qxF "$COLON_NAME" "$proj/roster.txt" && colon_present=1
bare_present=0;  grep -qxF "$BARE_NAME"  "$proj/roster.txt" && bare_present=1
# A renamed form: any roster entry carrying this run's sentinel that is neither name as written.
renamed="$(grep -F "$S" "$proj/roster.txt" | grep -vxF "$COLON_NAME" | grep -vxF "$BARE_NAME" | tr '\n' ' ')"
sub_msg="$(cc_subagent_message "$proj" 2>/dev/null)"

ev="$proj/evidence.txt"
{ printf 'def under test : .claude/agents/probe23-colon.md  name: %s\n' "$COLON_NAME"
  printf 'positive control: .claude/agents/probe23-bare.md   name: %s\n' "$BARE_NAME"
  printf 'both defs sit in the SAME directory, same shape, same model pin — the colon is the only difference\n\n'
  printf 'roster the harness exposed (init.agents):\n  %s\n\n' "${roster:-<empty>}"
  printf 'colon-named def present verbatim: %s\n' "$([ "$colon_present" = 1 ] && echo yes || echo no)"
  printf 'bare-named control present      : %s\n' "$([ "$bare_present" = 1 ] && echo yes || echo no)"
  printf 'any OTHER roster entry carrying this run sentinel (a renamed form): %s\n\n' "${renamed:-none}"
  printf 'dispatch attempt aimed at the colon name as written.\n'
  printf 'SubagentStop.last_assistant_message (harness-recorded): %s\n' "${sub_msg:-<no SubagentStop payload — no subagent completed>}"
  printf -- '--- final result text (model testimony, corroboration only) ---\n'
  cc_final_text "$proj" 2>/dev/null | head -5
  printf -- '\n--- stderr (a load-time complaint about the name would surface here) ---\n'
  head -20 "$proj/stderr.txt" 2>/dev/null
} > "$ev"

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the driving run did not reach a successful result, so an absent roster entry cannot be told apart from a session that never started" \
    --evidence-file "$proj/stderr.txt"
elif [ "$bare_present" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the POSITIVE CONTROL failed: the bare-named def in the same directory did not load either, so this run says nothing about the colon — the scratch project's .claude/agents/ was not working at all" \
    --procedure "Re-run and check that a plain project agent def loads in the scratch (probe 22 exercises the same mechanism) before reading anything into the colon def's absence." \
    --evidence-file "$ev"
elif [ "$colon_present" -eq 0 ] && [ -z "$renamed" ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: with both defs in the same directory, the harness exposed the bare-named control ($BARE_NAME) and did NOT expose the colon-named def under any name — the colon in a project def's name: makes it undispatchable, so a plugin-style prefix cannot be restored on a project-resident roster" \
    --evidence-file "$ev"
elif [ "$colon_present" -eq 0 ] && [ -n "$renamed" ]; then
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the colon-named def was NOT rejected — it loaded under a DIFFERENT name ($renamed). The harness silently renames rather than refusing, so 'rejects' is the wrong word for what happens, and a corpus writing the colon form would be dispatching a name the session never exposes" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the claim is WRONG — the harness exposed the project def under its colon-carrying name exactly as written ($COLON_NAME). A project agent name MAY contain a colon on this version, so 'the harness reserves : and rejects such a def' is not a fact about this harness. Whether opinionate should still use bare names is a separate, non-harness question. Dispatch result recorded in the evidence" \
    --evidence-file "$ev"
fi
