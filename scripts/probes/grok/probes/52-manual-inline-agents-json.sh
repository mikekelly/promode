#!/usr/bin/env bash
# `--agents <JSON>`: do inline subagent definitions passed on the command line take effect?
#
# It matters for the install route rather than for the methodology: an inline definition would
# let an opinionate-for-Grok playbook demonstrate an agent without writing files into the user's
# repo first, and it is the shape a CI or scripted invocation would use.
#
# WHAT IS ALREADY ESTABLISHED, at zero cost, by argument parsing alone (recorded here so the
# next reader starts from it): the flag exists and validates its payload — `--agents 'not
# json'` is rejected with "invalid JSON: expected ident at line 1 column 2", while an object
# of the Claude-Code shape (`{"<name>":{"description":…,"prompt":…}}`) is accepted and the
# session proceeds.
#
# WHY THE REST IS MANUAL: "accepted" is not "took effect". Proving the inline definition
# actually governs a child means spawning one BY THE INLINE NAME and reading that child's own
# persisted context for the inline prompt — and the key names inside the JSON are undocumented
# (probe 07 shows the file-based frontmatter is parsed in a spelling the vendor's own bundled
# definitions do not use, so guessing the inline schema is not safe). A probe that spawned a
# type the harness silently did not know would report a divergence about opinionate's guess, not
# about the harness.
set -uo pipefail
. "$PROBE_LIB"

probe_emit --verdict manual-only \
  --register 'install-route surface on Grok · survey §2 "Headless --agents <JSON> passes inline subagent definitions"' \
  --claim 'Inline --agents JSON defines a spawnable subagent type for that session.' \
  --observed 'partially established without a session: the flag exists and validates — garbage JSON is rejected ("--agents: invalid JSON"), a Claude-Code-shaped object is accepted and the run proceeds. NOT established: whether a child spawned by the inline name is actually governed by the inline definition, because the accepted key names are undocumented and an unknown-but-accepted key would be indistinguishable from a working one.' \
  --procedure 'Run `grok -p "spawn a subagent of type <name> …" --agents "{\"<name>\":{\"description\":\"…\",\"prompt\":\"<SENTINEL>\"}}"` with a random sentinel in the inline prompt, then read the CHILD session under $GROK_HOME/sessions/<encoded-cwd>/<child-id>/prompt_context.json: the sentinel must appear in `prompt_body`. If it does not, vary the key names (prompt / instructions / system_prompt, and both snake_case and camelCase) before concluding the flag is inert — probe 07 shows this binary parses a spelling its own bundled definitions do not use. Use a scratch GROK_HOME and HOME, as the rest of this suite does.'
