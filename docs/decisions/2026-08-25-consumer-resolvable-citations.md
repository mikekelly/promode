# Copied files cite upstream by banner, not by rewriting every citation to a URL

**Decided 2026-08-25** (task 95), from the first real consumer audit —
`docs/audits/2026-08-24-overlay-mono-first-field-audit.md`, finding I-11.

## The defect

Opinionate's `methodology/` text is written for the repo it lives in, where `docs/decisions/…`,
`goals/GOALS.md`, `runbooks/…` and `scripts/check-*.sh` all exist. The install copies that text
into a project that has none of them, so every repo-relative path arrives unresolvable.

Measured in the staged consumer tree (pinned at `0a8a6736`): **37 backtick citations to 12
upstream-only `docs/decisions|design/…` nodes**, plus **3 hard-broken relative links** in
`.claude/opinionate/docs/main-agent-delivery.md:5,7,54`. Re-derived at upstream HEAD over the full
delivered set and the whole upstream file list (not just `docs/decisions|design`):
**104 unresolvable citations across 11 of the 46 delivered files**, 71 of them in the copied
opinion register alone — 56 of class 1 below, then 12 / 23 / 10 / 3.

*(Corrected 2026-08-25, review blocker B1. The commit that landed this work, and this node as first
written, both said **106 across 12**. That number came from an ad-hoc classifier written while the
class was still being scoped — it counted seven `.claude/settings.json` hits as upstream-only, and
the file count inherited a twelfth file whose only hits were those false positives — and the total
was then reached by arithmetic (110 − 7 + 3) instead of being re-measured with the finished guard.
Re-measured here with the shipped guard against the pre-fix tree (`8fb8897^`), under both the
pre-fix and the HEAD upstream file lists: 104 / 11 either way. The commit message carries the old
number and is immutable, which is why the correction lives here. Recording the shape as well as the
number, because it is the exact failure `P1` clause (i) names — a claim an artifact makes about
itself, carried across from an earlier draft rather than re-measured when the instrument that could
settle it existed — and it survived a commit whose entire purpose was to close that class.)*

**Hash-matching structurally cannot see this class.** Every copy was byte-perfect against its
template; it is the destination tree that changed. That is why it needed a check of its own
rather than a widening of `check-inlined-copies.sh`.

## Decided

1. **The provenance banner carries the upstream origin.** `scripts/inline-methodology.sh` derives
   it from the checkout's own `origin` remote and appends it to the C8 stamp, so every copy's
   line 1 reads `opinionate-source: <tag> (<sha>, <date>) — upstream <url> ; repo-relative paths
   cited here are upstream's, not this project's`. A bare `docs/decisions/x.md` then resolves as
   `<origin>/blob/<sha>/docs/decisions/x.md`.
2. **An old-format stamp on an unchanged body is upgraded in place**, keeping its tag/SHA/date.
   The origin clause is a fact about the banner's *format*, not about which revision the bytes
   came from — and without this it would only ever reach copies whose bodies happened to change
   (3 of 46 on the reconcile that introduced it).
3. **The three hard-broken links become backticked node names**, covered by (1).
4. **The brief gets no banner rescue** and its one upstream citation became an absolute URL: the
   delivery hook strips HTML comments from the chunk it emits, so the brief is the one delivered
   file whose banner never reaches its reader.
5. **`scripts/check-consumer-resolvable-citations.sh`** crystallises the rule, and is
   **framework-dev-only** (like `check-inlined-copies.sh`): it stops *upstream* shipping
   unresolvable copies. A consumer install taken from a fixed upstream is right by construction,
   and pointing the guard at a project would also judge that project's *derived* files, which are
   not opinionate's to judge (owner ruling 4).

## Rejected: rewrite all 106 citations to inline upstream URLs

This was the field audit's own suggested disposition, and it is the obvious reading of "make the
copy resolvable". Rejected on three counts:

- **Cost against benefit (F9, M8).** ~7KB of URL boilerplate threaded through the corpus's densest
  prose — 71 insertions into the opinion register alone — to repair a finding the audit graded
  *Low*. One machine-written line per file does the same work.
- **Fork-incorrectness (M0).** A baked-in `github.com/mikekelly/promode` URL points a fork's copies
  at the *origin* repo, not at the fork where its edited opinions actually live. The banner's
  remote-derived origin follows the fork; a hardcoded address cannot. **Narrower than it first
  reads (review N2, verified in a scratch clone with `origin` repointed):** the upgrade-in-place
  path adds the clause only where it is *absent* and never rewrites one already there, so on a
  fork's first reconcile only the copies whose **bodies** change take the fork's origin — the rest
  keep the origin they were stamped with until something touches them. The claim holds for changed
  files, and the decision stands on grounds 1 and 3 regardless. Rewriting an existing clause on
  every run was not chosen here because it would re-open exactly the churn the keep-the-stamp rule
  exists to prevent; if a fork ever needs a bulk re-point, that is a deliberate one-off, not
  something a routine reconcile should do silently.
- **A standing authoring tax.** Every future citation would have to be written as a URL or fail the
  guard, forever, in prose whose readers are agents already paying for it in context (F1).

The rejected option survives as **rule 2** of the guard: an absolute URL is always accepted, and
it is the prescribed repair where the banner cannot help (the brief).

**Named, not hidden (review N3): rule 2 carries the same fork-incorrectness, at 1/104 the scale.**
The brief's one repaired citation is a literal
`https://github.com/mikekelly/promode/blob/main/…`, and the guard standingly prescribes an absolute
URL for any *future* markdown link to an upstream node — both point a fork's readers at the origin
repo, which is precisely what ground 2 above rejects. It is accepted as a trade rather than
resolved: one citation and a rare authoring case, against 104 and a permanent tax. A fork that
cares should repoint that URL when it forks; the guard will not notice either way, because "is
this URL the right repo" is a judgement, not a fact it can read.

**The resolution recipe, honestly (review N5).** `<origin>/blob/<sha>/<path>` is exact only where
the stamped sha is clean. Most copies here carry a `…-dirty` sha, because the dev loop re-inlines
from a working tree — a truthful record that the bytes came from an uncommitted state, and not one
git can resolve. A reader must strip the suffix (landing on the commit the tree was dirty *from*,
which is close but not identical) or browse the default branch. Pre-existing `-dirty` behaviour,
recorded here so the recipe does not overstate what it can do.

## Rejected: annotate once in a delivered note doc

A single `upstream-citations.md` explaining the resolution rule is cheaper still, but it is a
*link*, and a link is not a load (K6) — an agent meeting a dead citation has no reason to know the
note exists. The banner is line 1 of the file it is already reading.

## Why a deterministic check is admissible here (F11)

Stated because the ruling demands it and this is the repo's 20th `check-*.sh`, landing days after
task 94 retired judged rules from `check-register-derivations.sh` (review N4). `F11` admits a
deterministic check only for **a mechanical fact with a silent failure mode an agent cannot
observe**, and this qualifies on both halves:

- **Silent.** Every affected copy was byte-perfect against its template and passed
  `check-inlined-copies.sh` and the alignment node's hashes. There is no error, no output, no
  symptom — the defect is entirely in a *destination tree*, and it took a downstream field audit,
  after shipping, to see it.
- **Unobservable upstream.** No agent working in this repo can observe the class, because the tree
  it fails in **does not exist here**: `docs/decisions/` and `goals/GOALS.md` are present, so every
  citation resolves for every reader upstream. The guard's whole content is a set membership over
  two lists — is this path in the delivered set, is it in `git ls-files` — which is a fact, not a
  reading of an opinion.

**Two rules inside it are judgements, and are marked as such** so a reader does not mistake them
for mechanism: *a markdown link earns no banner rescue* (a rendered link promises to go somewhere;
a name does not) and *the brief gets none either* (its banner is stripped before delivery). Both are
calls this decision made, not facts the guard measured; a fork that disagrees changes them here and
the guard follows. Everything else the guard does is membership.

What is deliberately **not** gated: whether the banner's wording is good, whether a given node was
worth citing, whether a fork's origin is the right one to point at. Those are the audit's (`F11`).
