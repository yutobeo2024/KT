---
adr: 0005
title: Multi-harness support and honest skill provenance
status: Accepted
date: 2026-05-23
deciders: cto-review-v2
---

# 0005 — Multi-harness support and honest skill provenance

## Context

Two related findings from the v1 CTO review:

**1. Single-harness lock-in.** The framework's constitution lived only in
`CLAUDE.md`, which Claude Code loads automatically. A team using Cursor,
Windsurf, Aider, or Copilot Workspace got none of it — the Karpathy principles,
the conventions, the skill index simply did not apply. The skill *content* is
plain prose and portable; only the slash-command binding is Claude-specific. The
lock-in was incidental, not necessary.

**2. Dishonest skill provenance.** `skills-lock.json` declared all 15 skills as
`sourceType: github` from `mattpocock/skills`. In reality at least `verify` had
been rewritten in Vietnamese (clearly localized, not upstream). Worse, when the
hashes were recomputed during the v2 review, **none of the 15 pinned hashes
matched the shipped files** — the lockfile was non-functional, so the drift check
failed for the entire set on a fresh clone. A hash-pin manifest that is wrong for
every entry provides no integrity guarantee and trains maintainers to ignore it.

## Decision

**Multi-harness.** `CLAUDE.md` remains the single canonical constitution.
`AGENTS.md` is added as a **generated mirror** of it, produced and verified by
`scripts/sync-agents-md.*`. `AGENTS.md` is what non-Claude-Code harnesses read.
CI (`verify.yml`) checks the two are in sync; the pre-commit and `/verify`
disciplines therefore reach any harness that honors `AGENTS.md`. Editing
`AGENTS.md` by hand is disallowed — edit `CLAUDE.md` and regenerate.

**Honest provenance.** `skills-lock.json` is restructured (version 2):

- `computedHash` is recomputed from the current files for **every** skill, so the
  manifest is internally consistent and the drift check passes on a clean clone.
- Each skill carries an honest `origin`: `mattpocock/skills` (adopted upstream,
  with a `skillPath`) or `template` (authored/localized in-repo, `skillPath:
  null`). `verify` is reclassified to `template`; the new `fast-track` and
  `review` skills are `template`.
- `scripts/sync-skills.*` is implemented (v1 only documented it) so an upstream
  skill can be re-fetched, diffed, and adopted deliberately.
- The lockfile's `notes` record this history honestly and instruct maintainers to
  audit the `mattpocock/skills` entries against upstream — `origin` there is a
  recorded claim, not a proof.

## Consequences

### Positive

- The framework is usable from any agent harness that reads `AGENTS.md`, with one
  source of truth and CI-enforced sync.
- The skill manifest tells the truth and actually functions as tamper-detection.
- `sync-skills` makes upstream adoption a reviewed, deliberate act.

### Negative

- `AGENTS.md` is a generated file committed to the repo — a small amount of
  redundancy. The sync check prevents it from drifting.
- `origin` for the upstream-claimed skills is asserted, not yet verified
  file-by-file against `mattpocock/skills`; that audit is left to maintainers
  (sync-skills makes it a one-command diff).

### Neutral / follow-up

- If a project standardizes on a non-Claude harness entirely, it may later
  promote `AGENTS.md` to canonical and generate `CLAUDE.md` instead — a one-line
  change to the sync script, recorded in a superseding ADR.

## Alternatives considered

| Option | Why rejected |
|---|---|
| Keep `CLAUDE.md` only | Silently excludes every non-Claude-Code harness from the constitution. |
| Maintain `AGENTS.md` and `CLAUDE.md` independently | Guarantees drift. A generated mirror with a sync check does not. |
| Make `AGENTS.md` a stub that points to `CLAUDE.md` | Many harnesses do not follow indirection; they need the content inline. |
| Drop the lockfile entirely | Loses supply-chain awareness over skill prompts — a genuine v1 strength worth keeping, once it actually works. |
| Leave provenance as-is | A manifest that misstates origin and mismatches every hash is worse than none — it erodes trust in the whole mechanism. |

## References

- [`AGENTS.md`](../../AGENTS.md) · [`scripts/sync-agents-md.sh`](../../scripts/sync-agents-md.sh)
- [`skills-lock.json`](../../skills-lock.json)
- [`scripts/sync-skills.sh`](../../scripts/sync-skills.sh) · [`scripts/check-skills-drift.sh`](../../scripts/check-skills-drift.sh)
