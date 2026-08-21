#!/usr/bin/env bash
# T-9a (rev 7, §6.4): retired IN THIS FORM — there is no plugin.json any more, so this can no
# longer check the banner against a manifest version. Narrowed to a TEMPLATE-side check: the
# main agent must be able to answer "what opinionate revision is running", so chunk 1's
# additionalContext (model-visible — unlike systemMessage, which only the user sees) must
# carry a "source:" banner placeholder. The real check — that an INLINED copy's stamped
# banner SHA equals the alignment node's upstream.sha — is a CC playbook verify-step (T-4b),
# not scriptable here: this template has no consumer copy yet to compare against.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
METHODOLOGY="$(cd "$DIR/../methodology" && pwd)"

# The payload must carry `hook_event_name` now: the delivery hook fails CLOSED off-harness
# (rev 7 §6.3 rule 3 — it is a shared surface once inlined into `.claude/settings.json`), so
# a bare `{"source":"startup"}` is silence by design, not a missing banner.
ctx=$(printf '{"hook_event_name":"SessionStart","source":"startup"}' \
  | bash "$METHODOLOGY/hooks/opinionate-main-context.sh" "$METHODOLOGY/OPINIONATE_MAIN_AGENT.md" 1 \
  | jq -r '.hookSpecificOutput.additionalContext // empty')

if printf '%s' "$ctx" | grep -qF "source:"; then
  echo "ok    chunk 1 additionalContext carries a \"source:\" banner placeholder"
  echo
  echo "✓ version/source banner is model-visible (template placeholder — real stamp is a T-4b playbook verify-step)"
else
  echo "✗ chunk 1 additionalContext carries no \"source:\" banner (model can't answer its opinionate revision)"
  exit 1
fi
