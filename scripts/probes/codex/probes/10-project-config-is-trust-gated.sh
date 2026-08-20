#!/usr/bin/env bash
# Is a project's `.codex/config.toml` really ignored until the project is trusted — and what
# is the trust act when there is no TUI to click?
#
# WHY IT MATTERS, IN BOTH DIRECTIONS. An install playbook that writes `.codex/config.toml`
# and never mentions trust ships a file that does nothing, with no error to notice: the
# install "succeeds" and the configuration is inert. And the mirror risk is worse — if a
# project's config DID apply before trust, then cloning any repository and running codex in it
# would let that repo reconfigure the agent, which is a supply-chain surface nobody is
# watching. The two outcomes need opposite playbooks, so this cannot be assumed from the docs.
#
# FREE. `codex debug prompt-input` renders what the harness assembled without contacting the
# API, so the same project is rendered twice — untrusted, then trusted — and the difference
# between the two renders IS the finding. No model is involved, so no testimony is either.
#
# HOW THE PROJECT CONFIG IS MADE VISIBLE: it sets `project_doc_fallback_filenames`, which
# makes Codex additionally read a file it otherwise ignores. That file carries the test
# sentinel, so the sentinel can only appear if the project config layer was applied — nothing
# else in the setup can put it there.
#
# THE FIXTURE LAYOUT IS LOAD-BEARING, and the first version of it broke the detector. Codex
# takes AT MOST ONE doc file per directory, in the order AGENTS.override.md → AGENTS.md →
# fallback names. Putting the control's AGENTS.md and the test's fallback file in the SAME
# directory means AGENTS.md always wins and the fallback is never consulted — the detector
# then reads dead no matter what trust does. So the control sits at the project root and the
# fallback file sits in a subdirectory of its own, where nothing outranks it. (Caught by
# control 2 on the first dry run, which is exactly the job control 2 exists to do.)
#
# TWO CONTROLS, because the finding is an absence:
#   1. an ordinary AGENTS.md sentinel must appear in BOTH renders — proof the instruction
#      chain is being built at all, so a missing test sentinel is not just a dead render.
#   2. the TRUSTED render must show the test sentinel — proof the detector works. Without it,
#      "absent while untrusted" is equally explained by a config key this version ignores.
set -uo pipefail
. "$PROBE_LIB"; . "$PROBE_HARNESS_LIB"

REGISTER="Codex trust gating · survey §1 [D] — 'untrusted projects skip project-scoped .codex/ layers'"
CLAIM="A project's .codex/config.toml is ignored until the project is trusted; writing [projects.\"<path>\"] trust_level = \"trusted\" into \$CODEX_HOME/config.toml is the non-interactive trust act."

CTRL="$(probe_sentinel CHAINOK)"; TEST="$(probe_sentinel PROJCFG)"

home="$(codex_home home)"
proj="$(codex_project project)"
mkdir -p "$proj/.codex" "$proj/sub"
printf '# Notes\n\nPROBE_CHAIN=%s\n' "$CTRL" > "$proj/AGENTS.md"
printf 'PROBE_PROJECT_CONFIG=%s\n'   "$TEST" > "$proj/sub/PROBE_NOTES.md"
printf 'project_doc_fallback_filenames = ["PROBE_NOTES.md"]\n' > "$proj/.codex/config.toml"

# Scaffolding is done. probe_abort inside a `$( … )` assignment above would have exited
# only that subshell, leaving this probe running with empty paths and free to overwrite
# its own honest `inconclusive` with a verdict (see codex_abort in lib/codex.sh).
codex_abort_check

before="$proj/render-untrusted.json"; after="$proj/render-trusted.json"
codex_prompt_input "$home" "$proj/sub" "hello" > "$before"
codex_trust "$home" "$proj"
codex_prompt_input "$home" "$proj/sub" "hello" > "$after"

c_before=0; c_after=0; t_before=0; t_after=0
grep -qF "$CTRL" "$before" 2>/dev/null && c_before=1
grep -qF "$CTRL" "$after"  2>/dev/null && c_after=1
grep -qF "$TEST" "$before" 2>/dev/null && t_before=1
grep -qF "$TEST" "$after"  2>/dev/null && t_after=1

ev="$proj/evidence.txt"
{ printf 'channel: two `codex debug prompt-input` renders of the SAME project (free, no API call)\n'
  printf 'project .codex/config.toml sets project_doc_fallback_filenames = ["PROBE_NOTES.md"]\n'
  printf 'layout: AGENTS.md at the project root (control), PROBE_NOTES.md in sub/ (test), rendered from sub/\n'
  printf 'AGENTS.md sentinel  [CONTROL 1] untrusted=%s trusted=%s\n' "$c_before" "$c_after"
  printf 'PROBE_NOTES.md sentinel (only reachable via the project config layer) untrusted=%s trusted=%s [CONTROL 2 is the trusted column]\n' "$t_before" "$t_after"
  printf 'trust act applied between the renders: [projects."%s"] trust_level = "trusted" appended to %s/config.toml\n' "$proj" "$home"
} > "$ev"

if [ "$c_before" -eq 0 ] || [ "$c_after" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL 1 FAILED: the ordinary AGENTS.md sentinel is missing from at least one render (untrusted=$c_before trusted=$c_after), so the instruction chain was not being built and neither column can be read" \
    --evidence-file "$ev"
elif [ "$t_after" -eq 0 ]; then
  probe_emit --verdict inconclusive --register "$REGISTER" --claim "$CLAIM" \
    --observed "CONTROL 2 FAILED: even after the trust key was written, the project config layer produced no visible effect. The detector (project_doc_fallback_filenames) may simply not be honoured on this version, so the untrusted column proves nothing about trust gating" \
    --procedure "Re-run with a different observable project-config key, or set trust interactively once and compare, before concluding anything about gating." \
    --evidence-file "$ev"
elif [ "$t_before" -eq 0 ]; then
  probe_emit --verdict confirmed --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: with the instruction chain demonstrably building in both renders (control 1), the project's .codex/config.toml had no effect before trust and took effect immediately after writing [projects.\"<abs path>\"] trust_level = \"trusted\" into the CODEX_HOME config.toml — nothing else changed between the two renders. That key is the headless trust act, and any Codex install writing project-scoped config must perform it or ship an inert file" \
    --evidence-file "$ev"
else
  probe_emit --verdict diverged --register "$REGISTER" --claim "$CLAIM" \
    --observed "OBSERVED: the project's .codex/config.toml took effect BEFORE any trust was granted — the untrusted render already carries a sentinel only that layer could deliver. Project-scoped configuration is not trust-gated on this version, which means cloning a repository and running codex inside it lets that repository reconfigure the agent unprompted" \
    --evidence-file "$ev"
fi
