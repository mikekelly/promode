#!/usr/bin/env bash
# One command for all repo validation checks (hook-delivery invariants + JSON-manifest
# validity + the inspect-agent transcript walker). Each sibling check owns one invariant
# and exits non-zero on violation; this runner fails if any of them do. Wired into CI as a
# single job (see .github/workflows/hook-output-limits.yml). Requires jq.
#
# `test-check-shared-principle-checksums.sh` is a TEST of a check, not a check — it runs here
# because the checksum guard's own extraction logic is the fragile part: a silently-broken
# extractor reports "byte-identical" on every family while comparing nothing (empty strings all
# compare equal). Running it by hand only, as it was until 2026-07-29, meant the guard's guard
# never ran in CI. `probes/test-probe-lib.sh` is here for exactly the same reason: it is the
# guard's guard for the harness probe suites, where a lib that quietly reported `confirmed`
# on an empty evidence file would launder assumption as evidence in every findings record.
# It makes no API calls and costs nothing to run. `probes/claude-code/test-cc-lib.sh` is its
# per-harness twin: the harness-specific lib is where this suite's two worst bugs actually
# lived (a racing hook recorder, a silently-ignored settings file), and each sibling harness
# suite is expected to add its own test-*-lib.sh here. `test-check-register-integrity.sh` is
# the same guard's-guard pattern applied to the harness/model analysis registers (§2a of
# docs/design/2026-08-20-multiharness-architecture.md): a silently-broken citation resolver
# would report every citation resolved while checking nothing, which is exactly the class of
# quiet decay the registers exist to catch (§8-C6). `test-check-goal-citations.sh` is the same
# pattern one layer down the traceability spine: the goals layer (goals/GOALS.md, §2) is all
# citations, and a resolver that silently matched nothing would report every goal traceable
# while a renamed register slug or a superseded probe id sat unnoticed in a binding cell.
# `test-inline-methodology-merge.sh` covers the one inlined artifact that is NOT a byte copy —
# the merged `.claude/settings.json` — where the failure modes (clobbering a consumer's own
# keys or hook events, leaving the retired `enabledPlugins` entry behind) are all silent and
# invisible to a file comparison. `test-check-inlined-copies.sh` is the same
# pattern for the this-repo-is-aligned guard (§8-C11): that guard is the only thing standing
# between this repo's inlined `.claude/` copy and silent drift from its `methodology/` source,
# and a checker whose mapping or strip regex quietly matched nothing would report "aligned"
# forever while the two trees diverged. `test-check-alignment-node.sh` closes the same loop on
# the alignment node (§3): that node is the only record of which upstream SHA this repo was
# reconciled against and what the install wrote, so a guard whose fence extractor or manifest
# comparison silently matched nothing would report every claim sound while checking none.
# `test-check-hook-output-limits.sh` is the guard's guard for the cap check itself: its
# correctness rests on the UNIT it counts in (characters, not bytes — probe 25) and on both of its
# counting branches, and neither is visible from a green line. The fixtures straddle the cap in
# each unit and run in both a UTF-8 locale and `LC_ALL=C`, because the plain-stdout branch's old
# `wc -m` silently counted bytes under one of them.
# `test-check-hook-agent-gating.sh` and `test-check-hook-chunk-registration.sh` complete that set
# across the three hook guards (task 78 item 11). Both watch failures nothing else can see: an
# unregistered chunk drops the brief's tail with every other guard staying green (the cap check
# passes because each surviving chunk is under-cap, the gating check passes because the chunks that
# do fire are gated correctly, the copies check passes because the files match), and the brief
# reaching a subagent produces no error, no warning and no output — it just quietly makes the
# roster worse. The gating guard also watches a filter the CURRENT version never exercises
# (isolation is structural on 2.1.237, probe 04), which is precisely why it needs a test: a check
# nothing routinely trips can rot for a whole version, and the day the undocumented behaviour
# changes is the day it has to work.
# `check-hook-chunk-boundaries.sh` (task 89) closes the other half of M4 the registration guard
# doesn't touch: a split MUST land at a section boundary, never mid-section — a mid-section split
# is invisible to both the cap check (still under-cap) and the registration check (still one
# marker, fully registered), and Claude Code's unordered SessionStart merge can reassemble it with
# the two halves swapped, silently garbling the brief. Its own test replays the hook's exact
# extraction/strip logic against a mid-section-split fixture and a fence-internal-marker fixture,
# and regression-guards the real brief.
# `test-guards-consumer-interface.sh` is a different question about the same guards: not "does
# this check catch its defect" but "can a consumer's project be checked at all". The playbook
# names six guards as the crystallised half of its verification steps, a consumer receives none of
# them, and until task 77 most could not be pointed at a project either — so those steps read as
# covered while nothing could run (task 74's findings P-2/P-3). The harness breaks a synthetic
# consumer per guard, because a guard that silently ignored the overrides and checked THIS tree
# would otherwise print a green line for a project it never opened.
# `test-check-register-derivations.sh` is the same pattern at the TOP of the spine: since task 81
# every opinion-register row carries a `derives-from` field pointing at the rows it stacks on, and
# its guard is pure set logic over a parsed table — a parser that matched no rows would pronounce
# every citation resolved while checking nothing, so the test feeds it an unresolvable target, a
# self-reference, a citation to a retired row, a duplicate id and an empty file, and requires the
# real register to pass. Since task 94 (2026-08-23, F11) the guard resolves citations and nothing
# else: the placement convention it used to enforce — ordering, foundation precedence, fan-out, the
# sole root — is review's, and the fixtures that used to prove those rules now assert the opposite,
# so a silent re-introduction turns one of them red.
# `check-consumer-resolvable-citations.sh` sits beside the inlined-copies guard because it
# catches the class that guard structurally cannot: a copy can be byte-perfect against its
# template and still cite `docs/decisions/…` or `goals/GOALS.md`, which exist here and nowhere in
# a consumer — hash-matching compares the bytes, never the destination tree (field audit
# 2026-08-24, finding I-11). `test-check-consumer-resolvable-citations.sh` is its guard's guard,
# and plants REAL citations out of that audit rather than invented ones, so a red proves the
# checker can fail on the tree it will actually run against and not merely on a fixture.
# `test-check-playbook-citations.sh` is the same pattern at the LAST link of the spine: a
# playbook is the only layer a consumer actually reads, and its guard is pure set membership over
# three parsed sets (goals, register slugs, record shorthands) — so a parser that quietly matched
# nothing would pronounce every playbook traceable while a renumbered goal, a renamed row, or a
# `manual-only` fact presented as measured sat unnoticed in the document an installer is executing
# from.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fail=0
for check in \
  check-json-valid.sh \
  check-component-frontmatter.sh \
  check-hook-output-limits.sh \
  test-check-hook-output-limits.sh \
  check-hook-agent-gating.sh \
  test-check-hook-agent-gating.sh \
  check-hook-chunk-registration.sh \
  test-check-hook-chunk-registration.sh \
  check-hook-chunk-boundaries.sh \
  test-check-hook-chunk-boundaries.sh \
  check-hook-on-harness-guard.sh \
  check-version-in-context.sh \
  check-claude-md-imports.sh \
  check-shared-principle-checksums.sh \
  test-check-shared-principle-checksums.sh \
  check-register-integrity.sh \
  test-check-register-integrity.sh \
  check-goal-citations.sh \
  test-check-goal-citations.sh \
  check-register-derivations.sh \
  test-check-register-derivations.sh \
  check-playbook-citations.sh \
  test-check-playbook-citations.sh \
  check-inlined-copies.sh \
  test-check-inlined-copies.sh \
  check-consumer-resolvable-citations.sh \
  test-check-consumer-resolvable-citations.sh \
  check-alignment-node.sh \
  test-check-alignment-node.sh \
  test-inline-methodology-merge.sh \
  test-guards-consumer-interface.sh \
  check-no-plugin-prefixed-agent-names.sh \
  test-check-no-plugin-prefixed-agent-names.sh \
  probes/test-probe-lib.sh \
  probes/claude-code/test-cc-lib.sh \
  probes/codex/test-codex-lib.sh \
  probes/grok/test-grok-lib.sh \
  check-inspect-agent.sh
do
  echo "==> $check"
  "$DIR/$check" || fail=1
  echo
done
if [ "$fail" -ne 0 ]; then
  echo "✗ one or more hook-delivery invariants failed"
  exit 1
fi
echo "✓ all hook-delivery invariants pass"
