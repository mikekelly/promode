#!/usr/bin/env bash
# Test harness for check-playbook-citations.sh — the guard's guard. Self-contained: builds fixture
# repos in temp dirs (a two-goal GOALS.md with its record-shorthand map, a two-row harness
# register, a one-row model register, a findings record, and a conforming playbook), points the
# check at them via the REPO_ROOT / PLAYBOOKS_DIR / GOALS_FILE / *_REGISTER overrides, and asserts
# it FAILS on every way a playbook's citations rot — and PASSES on well-formed input, including
# this repo's real playbooks/.
#
# WHY this test exists at all: the guard's whole job is set membership over three parsed sets
# (goals, register slugs, record shorthands), and a parser that quietly matches nothing makes
# every membership test vacuous — the check then reports every playbook sound while checking none.
# That is the same failure class test-check-goal-citations.sh and test-check-register-integrity.sh
# guard one and two layers up the spine (§8-C6), and it is the failure a human reviewer cannot
# see, because a vacuous green and a real green print the same line. The baseline-passes case
# catches a checker that has started failing everything; the real-shipped-playbooks case catches
# one that has started passing everything.
set -uo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$DIR/.." && pwd)"
CHECK="$DIR/check-playbook-citations.sh"

fail=0
tmproot="$(mktemp -d)"
trap 'rm -rf "$tmproot"' EXIT

run_check() {
  local root="$1"
  REPO_ROOT="$root" \
  PLAYBOOKS_DIR="$root/playbooks" \
  GOALS_FILE="$root/goals/GOALS.md" \
  HARNESS_REGISTER="$root/methodology/docs/harness-register.md" \
  MODEL_REGISTER="$root/methodology/docs/model-register.md" \
  OPINION_REGISTER="$root/methodology/docs/opinion-register.md" \
  "$CHECK" >/dev/null 2>&1
}

expect_fail() {
  local label="$1" root="$2"
  if run_check "$root"; then
    printf 'FAIL  expected breakage to be flagged: %s\n' "$label"; fail=1
  else
    printf 'ok    flagged: %s\n' "$label"
  fi
}

expect_pass() {
  local label="$1" root="$2"
  if run_check "$root"; then
    printf 'ok    passed: %s\n' "$label"
  else
    printf 'FAIL  expected to pass: %s\n' "$label"; fail=1
  fi
}

# make_fixture_repo <case-name> — a minimal valid repo: two goals, three register rows (one below
# record grade, so the honesty rule has something real to bite on), a findings record with one
# confirmed and one manual-only probe, and a playbook whose two blocks both conform. G1 cites by
# slug; G2 cites by raw record id, which is the lane a harness whose facts are not minted yet has
# to use — both must count.
make_fixture_repo() {
  local name="$1"
  local root="$tmproot/$name"
  mkdir -p "$root/methodology/docs" "$root/goals" "$root/playbooks" "$root/rec"

  cat > "$root/goals/GOALS.md" <<'GOALS'
# Goals

<!-- RECORD-SHORTHANDS:START -->
| key | record |
|---|---|
| dm | `rec/demo-findings.md` |
<!-- RECORD-SHORTHANDS:END -->

### G1 `first-objective` — the first objective

### G2 `second-objective` — the second objective
GOALS

  cat > "$root/rec/demo-findings.md" <<'REC'
# Demo findings
### 01-solid-probe
- **verdict:** confirmed
### 50-manual-probe
- **verdict:** manual-only
### 51-flaky-probe
- **verdict:** inconclusive
REC

  cat > "$root/methodology/docs/harness-register.md" <<'HR'
# Harness register
<!-- REGISTER-ROWS:START -->
| slug | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|
| demo-solid-fact | A measured thing. | `rec/demo-findings.md#01-solid-probe` | demo 1.0.0 | confirmed |
| demo-soft-fact-manual | A thing nobody drove headlessly. | `rec/demo-findings.md#50-manual-probe` | demo 1.0.0 | manual-only |
| demo-flaky-inconclusive | A thing the evidence does not settle. | `rec/demo-findings.md#51-flaky-probe` | demo 1.0.0 | inconclusive |
| demo-second-soft-manual | Another thing nobody drove headlessly. | `rec/demo-findings.md#50-manual-probe` | demo 1.0.0 | manual-only |
| codex-real-fact | A fact in a namespace that is ordinary English elsewhere. | `rec/demo-findings.md#01-solid-probe` | demo 1.0.0 | confirmed |
<!-- REGISTER-ROWS:END -->
HR

  cat > "$root/methodology/docs/model-register.md" <<'MR'
# Model register
<!-- REGISTER-ROWS:START -->
| slug | class | claim | citation | verified-as-of | verdict |
|---|---|---|---|---|---|
| demo-model-fact | mechanism | A model-pinned thing. | `rec/demo-findings.md#01-solid-probe` | demo-model-1 | confirmed |
| per-demo-window-manual | mechanism | A per-model thing nobody drove headlessly. | `rec/demo-findings.md#50-manual-probe` | demo-model-1 | manual-only |
<!-- REGISTER-ROWS:END -->
MR

  cat > "$root/methodology/docs/opinion-register.md" <<'OR'
# Opinion register (fixture)

| id | statement | homes |
|---|---|---|
| M9 `demo-opinion-root` | A fixture opinion. | CM |
| T99 `per-demo-pattern` | An opinion slug whose first token collides with the `per-` namespace. | doc |
OR

  cat > "$root/playbooks/demo.md" <<'PB'
# Demo playbook

## The goals

### G1 `first-objective` — how the first objective is realised here

**Known hazards.**
- `demo-solid-fact` — the installer loses the tail without noticing.
- `codex-real-fact` — a row whose namespace prefix is also ordinary English in this corpus.
- `demo-soft-fact-manual` (manual-only) — nobody has driven this headlessly.
- `demo-second-soft-manual` and `demo-soft-fact-manual` share one disclosure in this bullet, which
  is legitimate: `manual-only` on both, one sentence, one act of disclosure.

**How to verify by external evidence.** A harness-recorded payload carrying a sentinel.

**Reference implementation(s).** Graded verified at `demo-model-fact`, with
`demo-flaky-inconclusive` (inconclusive) beside it. See also `openai/demo#4321`.

**Realisation rule.** Copy where the point matches; derive otherwise; record `realised:`.

### G2 `second-objective` — how the second objective is realised here

**Known hazards.**
- `dm#01-solid-probe` — a fact with no register row of its own yet.

**How to verify by external evidence.** A recorded stream event.

**Reference implementation(s).** None; the goal is unbound here.

**Realisation rule.** Derive.
PB

  printf '%s' "$root"
}

# --- baseline ---------------------------------------------------------------------------------
root="$(make_fixture_repo baseline)"
expect_pass "a conforming two-block playbook (one slug-cited, one raw-id-cited)" "$root"

# Non-vacuity: the passing run must actually have asserted things. A guard that parses nothing
# passes this fixture too, which is the whole reason this file exists.
out="$(REPO_ROOT="$root" PLAYBOOKS_DIR="$root/playbooks" GOALS_FILE="$root/goals/GOALS.md" \
  HARNESS_REGISTER="$root/methodology/docs/harness-register.md" \
  MODEL_REGISTER="$root/methodology/docs/model-register.md" \
  OPINION_REGISTER="$root/methodology/docs/opinion-register.md" "$CHECK" 2>&1)"
n_blocks="$(printf '%s' "$out" | grep -oE '[0-9]+ block' | grep -oE '[0-9]+' | head -1)"
n_assert="$(printf '%s' "$out" | grep -oE '[0-9]+ assertion' | grep -oE '[0-9]+' | head -1)"
if [ "${n_blocks:-0}" -ge 2 ] && [ "${n_assert:-0}" -ge 8 ]; then
  printf 'ok    non-vacuous: %s block(s), %s assertion(s)\n' "$n_blocks" "$n_assert"
else
  printf 'FAIL  the passing run asserted almost nothing (%s block(s), %s assertion(s)) — a vacuous green\n' "${n_blocks:-0}" "${n_assert:-0}"; fail=1
fi

# --- the ways a playbook rots -------------------------------------------------------------------
root="$(make_fixture_repo missing-block)"
awk '/^### G2 /{exit} {print}' "$root/playbooks/demo.md" > "$root/playbooks/demo.tmp" \
  && mv "$root/playbooks/demo.tmp" "$root/playbooks/demo.md"
expect_fail "a goal with no block at all (silence where a named gap belongs)" "$root"

root="$(make_fixture_repo unknown-goal)"
sed -i.bak 's/^### G2 `second-objective`/### G9 `ninth-objective`/' "$root/playbooks/demo.md"
expect_fail "a block naming a goal id GOALS.md does not carry" "$root"

root="$(make_fixture_repo wrong-slug)"
sed -i.bak 's/^### G2 `second-objective`/### G2 `renamed-objective`/' "$root/playbooks/demo.md"
expect_fail "a block whose slug disagrees with GOALS.md's slug for that id" "$root"

root="$(make_fixture_repo no-slug-in-heading)"
sed -i.bak 's/^### G2 `second-objective` —/### G2 —/' "$root/playbooks/demo.md"
expect_fail "a block heading with no backticked slug beside the id" "$root"

root="$(make_fixture_repo duplicate-block)"
printf '\n### G1 `first-objective` — a second answer\n\n**Known hazards.** `demo-solid-fact` — x.\n\n**Realisation rule.** copy.\n' >> "$root/playbooks/demo.md"
expect_fail "two blocks for one goal" "$root"

root="$(make_fixture_repo renamed-away-slug)"
sed -i.bak -e 's/`demo-[a-z-]*`/`demo-renamed-fact`/g' -e 's/`codex-[a-z-]*`/`demo-renamed-fact`/g' "$root/playbooks/demo.md"
expect_fail "a block whose every register citation was renamed out from under it" "$root"

root="$(make_fixture_repo unmarked-below-record-slug)"
sed -i.bak 's/`demo-soft-fact-manual` (manual-only)/`demo-soft-fact-manual`/' "$root/playbooks/demo.md"
expect_fail "a below-record register slug cited with its verdict nowhere in the block" "$root"

root="$(make_fixture_repo wrapped-bullet-fold)"
sed -i.bak 's/`demo-soft-fact-manual` (manual-only) — nobody has driven this headlessly./`demo-soft-fact-manual` — nobody has driven\n  this headlessly, so it is manual-only./' "$root/playbooks/demo.md"
expect_pass "a marker separated from its citation by the 100-column hard wrap, inside one bullet" "$root"

root="$(make_fixture_repo bad-probe-id)"
sed -i.bak 's/`dm#01-solid-probe`/`dm#99-no-such-probe`/' "$root/playbooks/demo.md"
expect_fail "a raw record citation whose probe id is not in the record" "$root"

root="$(make_fixture_repo unmarked-below-record-raw)"
sed -i.bak 's/`dm#01-solid-probe`/`dm#50-manual-probe`/' "$root/playbooks/demo.md"
expect_fail "a raw record citation the record grades manual-only, unmarked in the block" "$root"

# NOW PERMITTED (task 94, 2026-08-23, F11): the cites>0 rule is retired, so a block left with no
# provenance at all passes. What this fixture still asserts is the other half of the same
# classification — a GitHub-style ref must not be mistaken for a BROKEN record citation and flagged.
# The counting half is no longer observable through the exit code; that loss is named in the
# script's header rather than papered over.
root="$(make_fixture_repo issue-ref-is-not-a-citation)"
sed -i.bak 's/`dm#01-solid-probe`/`openai\/demo#4321`/' "$root/playbooks/demo.md"
expect_pass "a GitHub-style ref is not read as a broken record citation (and no longer fails the block for citing nothing)" "$root"

root="$(make_fixture_repo namespace-slug-resolves-to-nothing)"
sed -i.bak 's/`demo-solid-fact` — the installer/`cx-agent-nesting-unavailable` — the installer/' "$root/playbooks/demo.md"
expect_fail "a slug-shaped span in a register namespace that resolves to no row, beside valid citations" "$root"

root="$(make_fixture_repo family-glob-as-citation)"
# The glob must sit in one of THIS fixture's own namespaces: the namespace set is derived from the
# rows the registers carry (never a hardcoded `cc-`/`cx-`/`gk-` list), so a glob over a prefix no
# row uses is prose here, exactly as it would be in a real repo that had no such rows.
sed -i.bak 's/`demo-model-fact`/`demo-flaky-*` rows/' "$root/playbooks/demo.md"
expect_fail "a family glob offered as provenance (it carries no verdict and no currency stamp)" "$root"

root="$(make_fixture_repo self-satisfying-verdict-word)"
sed -i.bak 's/`demo-flaky-inconclusive` (inconclusive) beside it/`demo-flaky-inconclusive` beside it/' "$root/playbooks/demo.md"
expect_fail "a below-record row whose own slug contains its verdict word, otherwise undisclosed" "$root"

root="$(make_fixture_repo marker-in-a-different-unit)"
sed -i.bak 's/`demo-soft-fact-manual` (manual-only) — nobody/`demo-soft-fact-manual` — nobody/' "$root/playbooks/demo.md"
expect_fail "a below-record citation relying on a marker that lives in another bullet/paragraph" "$root"

root="$(make_fixture_repo bare-caveat-word)"
sed -i.bak 's/`demo-soft-fact-manual` (manual-only) — nobody/`demo-soft-fact-manual` as its caveat — nobody/' "$root/playbooks/demo.md"
expect_fail "the bare word 'caveat' in prose standing in for the ratified adjacent marker" "$root"

root="$(make_fixture_repo ratified-caveat-adjacency)"
sed -i.bak 's/`demo-soft-fact-manual` (manual-only) — nobody/`demo-soft-fact-manual` (caveat) — nobody/' "$root/playbooks/demo.md"
expect_pass "goals/GOALS.md's ratified \`cite\` (caveat) marker, in its exact adjacent shape" "$root"

root="$(make_fixture_repo blockless-playbook)"
printf '# Demo playbook\n\nProse only, no blocks.\n' > "$root/playbooks/demo.md"
expect_fail "a playbook file with no per-goal blocks (a stub that would otherwise pass)" "$root"

root="$(make_fixture_repo empty-goals)"
printf '# Goals\n\nNo goals yet.\n' > "$root/goals/GOALS.md"
expect_fail "an empty goal set (every block would resolve vacuously)" "$root"

root="$(make_fixture_repo empty-registers)"
printf '# Harness register\n' > "$root/methodology/docs/harness-register.md"
printf '# Model register\n' > "$root/methodology/docs/model-register.md"
expect_fail "empty registers (every citation would resolve vacuously)" "$root"

# --- a citation hard-wrapped inside its own backticks ---------------------------------------------
# This corpus hard-wraps at 100 columns, and a long slug can land across the wrap INSIDE the
# backticks (playbooks/codex.md:101-102 already carries a span in exactly that shape). The unit
# folder joins continuation lines with a space, so the span arrived as `demo-soft-fact- manual` —
# matching no row and no namespace pattern, and falling through to "ordinary inline code". Both
# consequences were wrong: a broken citation stopped being caught, and a below-record one stopped
# needing its disclosure. Both directions are asserted, because normalising whitespace must make
# the wrapped span a CITATION, not merely make it disappear differently.
root="$(make_fixture_repo wrapped-below-record-unmarked)"
sed -i.bak 's/^- `demo-soft-fact-manual` (manual-only) — nobody has driven this headlessly\./- `demo-soft-\n  fact-manual` — nobody has driven this headlessly./' "$root/playbooks/demo.md"
expect_fail "a below-record citation hard-wrapped inside its backticks, with its marker dropped" "$root"

root="$(make_fixture_repo wrapped-below-record-marked)"
sed -i.bak 's/^- `demo-soft-fact-manual` (manual-only) — nobody has driven this headlessly\./- `demo-soft-\n  fact-manual` (manual-only) — nobody has driven this headlessly./' "$root/playbooks/demo.md"
expect_pass "the same wrapped citation, disclosed — the wrap must not cost a good block its pass" "$root"

root="$(make_fixture_repo wrapped-citation-typod)"
sed -i.bak 's/^- `demo-solid-fact` — the installer loses the tail without noticing\./- `demo-solid-\n  fakt` — the installer loses the tail without noticing./' "$root/playbooks/demo.md"
expect_fail "a MISTYPED citation hard-wrapped inside its backticks (the wrap must not hide it)" "$root"

# --- a wrap landing BEFORE the hyphen instead of after it ----------------------------------------
# THE DIRECTION IS THE DISCRIMINATOR (above) assumes a hard wrap always breaks AFTER a hyphen —
# `demo-solid- fact` — and treats a space immediately followed by a hyphen as a FLAG
# (`--version`), never a wrap, so it is deliberately left untouched rather than normalised. Nothing
# guarantees the wrap always lands on that side: a break landing one character earlier produces
# `demo-solid -fact` — indistinguishable BY SHAPE from a flag — and the guard used to read it as
# prose. On a block that carries other real citations beside it (every fixture below does), the
# cites>0 rule was satisfied by the others and the broken one was never resolved, never flagged,
# and never mentioned: a silent pass, the mirror image of the codex-cli residual pinned below (that
# one flags loudly on plain prose; this one says nothing about a real citation).
#
# CLOSED for the case that matters most: a VALID slug broken this way. `normalise_span` now tries
# the fully-collapsed (whitespace-stripped) form against the KNOWN ROW SET first, and only falls
# back to the flag-preserving heuristic when that resolution fails. A real row is unambiguous, so
# recognising one never reopens the `codex --version` false positive from THE DIRECTION IS THE
# DISCRIMINATOR — an ordinary flag does not collapse onto a real slug.
root="$(make_fixture_repo wrapped-before-hyphen-valid-resolves)"
sed -i.bak 's/^- `dm#01-solid-probe` — a fact with no register row of its own yet\./- `demo-solid\n  -fact` — the tail landed just past the wrap point./' "$root/playbooks/demo.md"
expect_pass "a valid slug hard-wrapped BEFORE its hyphen (space-then-hyphen) now resolves as the block's citation, not as an unresolved flag-shaped span" "$root"

# NOT closed for a MISTYPED citation wrapped the same way: `demo-solid -fakt` collapses to
# `demo-solid-fakt`, which resolves to no row — so the fix above does not fire — and because it
# still carries the internal space it is not slug-shaped enough to hit the
# "namespace-shaped-but-unresolved" branch either (that branch requires no whitespace). It is
# prose to the guard, exactly as before the fix. Closing this corner would mean dropping the
# space-then-hyphen guard entirely, which is precisely the `codex --version` regression THE
# DIRECTION IS THE DISCRIMINATOR exists to prevent — so it stays an ACCEPTED RESIDUAL, pinned here
# so it reads as a decision and not an oversight: it is beside `demo-solid-fact` (already valid, so
# the fixture proves this specific block still passes for OTHER reasons), never the block's only
# provenance, which is what makes it silent rather than a `cites no register slug` failure.
root="$(make_fixture_repo wrapped-before-hyphen-typo-residual)"
sed -i.bak 's/^- `demo-solid-fact` — the installer loses the tail without noticing\./- `demo-solid\n  -fakt` — the installer loses the tail without noticing./' "$root/playbooks/demo.md"
expect_pass "ACCEPTED RESIDUAL: a MISTYPED slug hard-wrapped BEFORE its hyphen sits beside other valid citations and is never resolved, checked, or flagged — a silent miss" "$root"

# --- THE MISSING NEGATIVE CONTROL: a backticked shell invocation is not a citation ---------------
# Round 1 normalised away ALL internal whitespace, so `codex --version` collapsed to
# `codex--version` — slug-shaped in a derived namespace, resolving to no row, FAIL. Neither change
# alone did it: normalisation manufactured the shape and the widened namespace set recognised it.
# The discriminator is direction: a hard WRAP breaks after a hyphen (`demo-solid- fact`), while a
# FLAG is a hyphen after a space (`--version`), so a span containing whitespace-then-hyphen is
# never a wrapped slug and must not be normalised. Playbooks are full of shell invocations, and a
# guard that fails on writing gets switched off — which is the reason task 72 declined the widening
# in the first place, and the reason this control has to exist beside it.
root="$(make_fixture_repo shell-invocation-is-not-a-citation)"
sed -i.bak 's|^\*\*How to verify by external evidence.\*\* A harness-recorded|Check the version with `demo-cli --version` first, and `demo-cli --trust --print` after.\n\n**How to verify by external evidence.** A harness-recorded|' "$root/playbooks/demo.md"
grep -q 'demo-cli --version' "$root/playbooks/demo.md" || { printf 'FAIL  the shell-invocation fixture did not insert its span\n'; fail=1; }
expect_pass "backticked shell invocations (single and double flags) inside a goal block" "$root"

# ...and the same span at the ONE place it could still hide: a block whose only backticked span is
# a shell invocation. Until task 94 the cites>0 rule made the miscount visible; with that rule
# retired (F11) the assertion is that the invocation is not flagged as a broken slug either.
root="$(make_fixture_repo shell-invocation-not-counted-as-provenance)"
sed -i.bak 's|^- `dm#01-solid-probe` — a fact with no register row of its own yet\.|- `demo-cli --version` — a command, not a fact.|' "$root/playbooks/demo.md"
expect_pass "a shell invocation as a block's only backticked span (no longer fails the block, and is not read as a broken slug)" "$root"

# --- the third register: an OPINION slug is a name a playbook legitimately cites ------------------
# `per-area-mirror` (T25) is a real opinion-register slug whose first token collides with the
# `per-` namespace the model register mints via `per-model-context-windows-manual`. Deciding this
# explicitly rather than leaving it to luck: the guard RESOLVES against the opinion register too,
# and a span that resolves there is prose — a name that exists, cited correctly. It does NOT count
# toward the cites>0 rule, because an opinion is not a hazard fact and a block resting on one still
# rests on no recorded measurement.
root="$(make_fixture_repo opinion-slug-in-a-colliding-namespace)"
sed -i.bak 's|^- `demo-solid-fact` — the installer loses the tail without noticing\.|- `demo-solid-fact` — the installer loses the tail without noticing, per `per-demo-pattern`.|' "$root/playbooks/demo.md"
expect_pass "an opinion-register slug whose first token collides with a derived namespace" "$root"

root="$(make_fixture_repo opinion-slug-exemption-is-not-a-hole)"
sed -i.bak 's|^- `demo-solid-fact` — the installer loses the tail without noticing\.|- `demo-solid-fact` — the installer loses the tail, per `per-demo-patern`.|' "$root/playbooks/demo.md"
expect_fail "a MISTYPED slug in that same namespace (the opinion exemption must not become a hole)" "$root"

# Same shape, same 2026-08-23 retirement: an opinion slug is still resolved as a name that exists
# (not flagged as a broken hazard slug), but a block resting on one and nothing else no longer
# fails here — whether a block rests on a measurement is the audit's judgement now.
root="$(make_fixture_repo opinion-slug-is-not-provenance)"
sed -i.bak 's|^- `dm#01-solid-probe` — a fact with no register row of its own yet\.|- `per-demo-pattern` — an opinion, not a measurement.|' "$root/playbooks/demo.md"
expect_pass "an opinion slug as a block's only backticked span (resolved as prose, no longer failed for citing no measurement)" "$root"

# --- the accepted residual, pinned so it is a decision and not an accident ------------------------
# A span with NO whitespace whose first token is a namespace and which resolves to nothing still
# FAILS, even when it is plainly prose — `codex-cli` is the live example. That is deliberate: it is
# indistinguishable by shape from a renamed row, and the author's fix is one keystroke (drop the
# backticks, or write "Codex CLI"). Pinned here so a future reader knows it was decided rather than
# overlooked, and so nobody "fixes" it by widening the exemption until typo detection is gone.
root="$(make_fixture_repo bare-namespaced-prose-still-flags)"
sed -i.bak 's|^- `demo-solid-fact` — the installer|- `demo-cli` — the installer|' "$root/playbooks/demo.md"
expect_fail "a two-token namespaced span that resolves to nothing (accepted residual: it flags)" "$root"

# --- the namespace set is derived from the rows, not hardcoded ------------------------------------
# Round 1 pattern-matched `cc-`/`cx-`/`gk-` only, so a mistyped `codex-` slug — and both real
# `codex-*` rows ARE cited, in playbooks/codex.md — was skipped as prose and caught only when it
# happened to be a block's last citation. Deriving the namespaces from the register rows makes a
# renamed row in any namespace fail loudly, and needs no edit here when a harness is added.
root="$(make_fixture_repo typod-codex-slug)"
sed -i.bak 's/`codex-real-fact`/`codex-reel-fact`/' "$root/playbooks/demo.md"
expect_fail "a mistyped slug in the codex- namespace, beside valid citations" "$root"

root="$(make_fixture_repo typod-model-register-slug)"
sed -i.bak 's/`demo-model-fact`/`demo-modle-fact`/' "$root/playbooks/demo.md"
expect_fail "a mistyped model-register slug, beside valid citations" "$root"

# --- no playbooks yet is a pass, and says so ------------------------------------------------------
root="$(make_fixture_repo no-playbooks)"
rm -f "$root/playbooks"/*.md
expect_pass "a repo with no playbooks yet" "$root"

# --- the real shipped playbooks -------------------------------------------------------------------
real_out="$("$CHECK" 2>&1)"
real_rc=$?
real_blocks="$(printf '%s' "$real_out" | grep -oE '[0-9]+ block' | grep -oE '[0-9]+' | head -1)"
if [ "$real_rc" -eq 0 ] && [ "${real_blocks:-0}" -ge 13 ]; then
  printf "ok    passed: this repo's real playbooks/ (%s blocks)\n" "$real_blocks"
elif [ "$real_rc" -ne 0 ]; then
  printf '%s\n' "$real_out"
  printf '%s\n' "FAIL  the real playbooks/ do not pass their own guard"; fail=1
else
  printf 'FAIL  the real playbooks/ passed on only %s block(s) — fewer than one playbook of goals, so the pass is near-vacuous\n' "${real_blocks:-0}"; fail=1
fi

if [ "$fail" -ne 0 ]; then
  echo "✗ check-playbook-citations.sh does not behave as specified"
  exit 1
fi
echo "✓ check-playbook-citations.sh behaves as specified"
