# Runbook: Cut a release / bump the version

What this is: how to ship a new version of opinionate. Read this when a change is ready to publish
and the version number needs to move.

What is being versioned is the **opinion corpus** — the register and the brief, defs and routed docs
that carry it. **T-9a (rev 7, §6.4) retired manifest-based versioning**: there is no plugin, so
there is no `plugin.json` to hold a `"version"` field any more. Versioning is now an **annotated
git tag** (`vX.Y.Z`) on the opinionate repo, with no manifest field anywhere. Consumers pin **by
SHA** in their alignment node (`upstream.sha`); a *copied* artifact's banner line reads
`source: <tag> (<short sha>, <date>)`, stamped by each harness's playbook at copy time (T-4b) —
SHA is the truth, the tag is the human label. A *derived* artifact carries no reference banner:
it is re-judged against the register delta on re-run rather than re-stamped (owner ruling 4,
2026-08-21, rev 8 §0.3). **Tags are never moved**: a moved tag silently
changes what a label means while every SHA pin stays honest.

## Where the version lives

Nowhere in the tree. It is purely a **git tag** on the commit being released — there is no file
to edit and nothing to keep in sync across files (the old `plugin.json`/`marketplace.json` pairing
this runbook used to describe no longer exists; `scripts/bump-version.sh` retired with it).

## How releases are actually cut here

There is no separate "release commit" and no build artifact. The substantive change lands as its
own commit (or commits), with checks green; once it's on the default branch, cutting the release
is tagging that commit.

## Steps

1. **Land the substantive change** (agent/command/doc/brief/script edits) in your working tree, with
   its tests/checks green — including `./scripts/check-hooks.sh` if you touched the brief or hooks.
2. **Pick the new semver.** Patch for fixes/wording, minor for new agents/commands/capabilities,
   major for a breaking change to the corpus's shape.
3. **Tag the commit** (annotated, never a lightweight tag — the message is the human-readable
   release note consumers see when they inspect the tag):

   ```
   git tag -a v<new-version> -m "<one-line summary of what shipped>"    # e.g. v3.3.0
   git push origin v<new-version>
   ```

   **Never move or force-push a tag once published** — a moved tag silently changes what every
   existing SHA pin's human label means, while the pins themselves stay honest about the SHA they
   actually point at. If a tag was cut in error, cut a new one; do not re-point the old one.
4. **Push** the default branch (if not already pushed) and the tag. That publishes it — a
   consumer's next reconcile (re-running the install) picks up the new corpus at the SHA it fetches
   and re-stamps the banner of every *copied* artifact; derived ones are re-judged against the
   register delta instead (owner ruling 4, 2026-08-21).

## See also

- Hub: [`RUNBOOKS.md`](../RUNBOOKS.md)
- Versioning doctrine: [`docs/design/2026-08-20-multiharness-architecture.md`](../docs/design/2026-08-20-multiharness-architecture.md) §6.4
