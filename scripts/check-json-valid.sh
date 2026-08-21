#!/usr/bin/env bash
# Guardrail: every JSON template/fragment the corpus ships must be well-formed. A typo here
# silently breaks hook registration at inline time, and none of the other checks parse them
# as a whole — so a stray comma here is invisible until it bites at runtime. This is cheap
# regression insurance: `jq -e .` on each file. Requires jq. Exit 1 on violation.
#
# T-9a (rev 7, §6.4): NARROWED — no plugin.json, no marketplace.json any more (no packaging
# on any harness); the only JSON file left is the settings fragment that is the CC REFERENCE
# IMPLEMENTATION of hook registration — copied into a consumer's `.claude/settings.json` where
# that consumer's harness/model point matches, derived from the goal where it does not (owner
# ruling 4, 2026-08-21). This guard binds the reference itself, which is what this repo ships.
set -uo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0; checked=0

manifests=(
  "$REPO/methodology/hooks/settings.hooks.json"
)

for f in "${manifests[@]}"; do
  if [ ! -f "$f" ]; then
    printf 'FAIL  missing       %s\n' "$f"; fail=1; continue
  fi
  checked=$((checked + 1))
  if jq -e . "$f" >/dev/null 2>&1; then
    printf 'ok    valid JSON     %s\n' "$f"
  else
    printf 'FAIL  invalid JSON   %s\n' "$f"; fail=1
  fi
done

echo
if [ "$fail" -ne 0 ]; then
  echo "✗ one or more JSON templates are malformed or missing — hook registration will break at inline time."
  exit 1
fi
echo "✓ all ${checked} JSON template(s) are well-formed"
