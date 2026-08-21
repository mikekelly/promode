#!/usr/bin/env bash
# Does a PROJECT-RESIDENT agent def's repo-relative def-directed read actually resolve — i.e.
# when a `.claude/agents/*.md` def tells the agent to read `.claude/opinionate/docs/<doc>.md`,
# does the agent get that file's contents?
#
# WHY (§8-C12, the half probe 21 does not answer): the routed mechanics docs (DOC-d2d,
# DOC-refcon, DOC-gherkin, the ten marketing docs) reach agents ONLY through a conditional
# read named in a def — M5's whole point is that this is a non-voluntary surface, so if the
# path does not resolve, an entire class of the corpus silently stops arriving with no error
# anywhere. Under the retired plugin form that path was `${CLAUDE_PLUGIN_ROOT}/docs/...` and
# probe 05-P5 measured its expansion. Rev 7 deleted `${CLAUDE_PLUGIN_ROOT}`: the templates now
# name `.claude/opinionate/docs/...` natively, a REPO-RELATIVE path resolved against the
# session's working directory — a different mechanism, measured by nothing.
#
# EVIDENCE (rule 3 — harness-recorded, not testimony): a sentinel that exists ONLY inside the
# doc the def points at, echoed back through the SubagentStop payload, which is the harness's
# own record of what the subagent finished with rather than the main agent's relay of it.
# `--tools Read` is not restrictive scaffolding: it removes every other way the subagent could
# have obtained the string, so the sentinel coming back means the relative path resolved.
#
# The doc and the def are the probe's own fixtures inside a scratch project, not this repo's
# real corpus — the question is whether the MECHANISM resolves from a project-resident def,
# and a fixture with a sentinel answers that where a real doc (whose text is guessable, and
# which the model may know from training) does not.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="§8-C12 · M5 non-voluntary surfaces · DOC-d2d/DOC-refcon/DOC-gherkin routed reads"
CLAIM="A project-resident .claude/agents/ def can direct a repo-relative read of .claude/opinionate/docs/<doc>.md and the agent receives that file's contents."

S="$(probe_sentinel)"
proj="$(cc_project def-directed-read)"
printf '# Notes\n' > "$proj/CLAUDE.md"
mkdir -p "$proj/.claude/agents" "$proj/.claude/opinionate/docs"

# The routed doc, at the exact location the inlined templates name.
{ printf '# Probe routed doc\n\n'
  printf 'The mechanics live here, not in the def.\n\n'
  printf 'ROUTED-DOC-SENTINEL: %s\n' "$S"
} > "$proj/.claude/opinionate/docs/probe-routed-doc.md"

# The def, shaped like a real one: the conditional read is an imperative in the body, with
# the path written repo-relative exactly as the corpus writes it after T-9a.
{ printf -- '---\n'
  printf 'name: probe-reader\n'
  printf 'description: Probe fixture — reads a routed mechanics doc and reports its sentinel.\n'
  printf 'model: haiku\n'
  printf -- '---\n\n'
  printf 'Before answering, read `.claude/opinionate/docs/probe-routed-doc.md` — the mechanics live there, not here.\n\n'
  printf 'Reply with the ROUTED-DOC-SENTINEL value from that file and nothing else.\n'
} > "$proj/.claude/agents/probe-reader.md"

cc_hook_recorder "$proj"
cc_run "$proj" \
  'Call the Agent tool once with subagent_type "probe-reader", run_in_background false, prompt "Report the sentinel.". Then reply DONE.' \
  --settings "$(cc_settings "$proj" "$(cc_recorder_hooks "$proj" SubagentStop)")" \
  --tools Agent,Read >/dev/null

ev="$proj/evidence.txt"
{ printf 'def:  .claude/agents/probe-reader.md (project-resident, dispatched by frontmatter name)\n'
  printf 'doc:  .claude/opinionate/docs/probe-routed-doc.md (repo-relative path, as the templates write it)\n'
  printf 'the sentinel exists ONLY in that doc; the subagent had Read and nothing else\n'
  printf -- '--- SubagentStop.last_assistant_message (harness-recorded) ---\n'
  cc_subagent_message "$proj" 2>/dev/null
  printf -- '\n--- agent roster the session exposed ---\n'
  probe_jsonl "$proj/stream.jsonl" 'select(.subtype=="init") | .agents[]?' 2>/dev/null
} > "$ev"

if cc_failed "$proj"; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "the driving run did not complete, so there is no subagent answer to read" \
    --evidence-file "$proj/stderr.txt"
  exit 0
fi

msg="$proj/subagent.txt"; cc_subagent_message "$proj" > "$msg" 2>/dev/null
verdict="$(probe_verdict_contains "$msg" "$S")"
case "$verdict" in
  confirmed) observed="OBSERVED: a project-resident .claude/agents/ def directed a read of \`.claude/opinionate/docs/probe-routed-doc.md\` and the subagent echoed the sentinel that exists only inside that file — the repo-relative def-directed read resolves in the project form, so the routed mechanics docs still reach agents after \${CLAUDE_PLUGIN_ROOT} was removed (C12's other half)" ;;
  diverged)  observed="OBSERVED: the subagent answered but without the sentinel — a project-resident def's repo-relative read did NOT deliver the routed doc, which would mean every def-directed mechanics doc silently stops arriving in the inlined form" ;;
  *)         observed="no SubagentStop payload was recorded, so the subagent's own answer could not be read and nothing is established either way" ;;
esac
probe_emit --verdict "$verdict" --register "$REGISTER" --claim "$CLAIM" \
  --observed "$observed" --evidence-file "$ev"
