---
adr: 0008
title: Keep grill-me and grill-with-docs as distinct skills
status: Accepted
date: 2026-05-23
deciders: cto-review-v2
---

# 0008 — Keep grill-me and grill-with-docs as distinct skills

## Context

The CTO review noted that `grill-me` (a ~10-line skill) looks like a near-subset
of `grill-with-docs` and flagged the pair as possible redundancy (report § 5.10),
recommending they be consolidated.

On closer inspection the two are **not** redundant — they serve different moments
in the workflow:

- **`grill-me`** is a pure interview. It interrogates a plan and writes
  **nothing**. It is the tool for *early, fuzzy exploration*, where the idea is
  still soft and committing anything to `CONTEXT.md` or an ADR would be premature.
- **`grill-with-docs`** is the same interview **plus side effects**: it is
  domain-aware, challenges terminology against `CONTEXT.md`, and persists
  decisions into `CONTEXT.md` and `docs/adr/` as they crystallize. It is the tool
  for *converging and recording*.

Merging them would force one behavior onto both moments: either brainstorming
starts mutating domain docs (premature), or the documenting pass loses its
persistence (defeats its purpose).

This ADR exists so a future architecture review does not re-flag the pair as
accidental overlap — the overlap is real but the separation is deliberate.

## Decision

Keep `grill-me` and `grill-with-docs` as **two distinct skills** with a sharp,
documented boundary:

| | `grill-me` | `grill-with-docs` |
|---|---|---|
| Interview | yes | yes |
| Reads `CONTEXT.md` / ADRs | no | yes |
| Writes `CONTEXT.md` / ADRs | **never** | yes, inline as decisions settle |
| Use when | the idea is still fuzzy; you want to think, not commit | the idea is converging; decisions should be recorded |

The one-line distinction already stated in `CLAUDE.md` Part 3 ("`grill-with-docs`
also updates `CONTEXT.md` + ADRs") is the canonical phrasing. No skill files
change as a result of this ADR — it records a decision, not a refactor.

`caveman` was also reviewed (the report questioned shipping a token-compression
skill in a precision-focused framework). Decision: keep it — it is opt-in,
explicitly off until invoked, and its own SKILL.md already carves out an
"auto-clarity exception" for safety-critical output. No change.

## Consequences

### Positive

- The redundancy concern is resolved as a recorded, deliberate decision rather
  than left to be re-litigated each review.
- Both workflow moments keep a fit-for-purpose tool.
- Zero code/skill churn — the lockfile and skill hashes are untouched.

### Negative

- Two similar-sounding skills remain in the index; a new user may not
  immediately know which to pick. Mitigated by the `CLAUDE.md` Part 3 one-liner
  and the table above.

### Neutral / follow-up

- If usage data later shows `grill-me` is effectively never chosen over
  `grill-with-docs`, revisit with a superseding ADR. Until then, keep both.

## Alternatives considered

| Option | Why rejected |
|---|---|
| Merge `grill-me` into `grill-with-docs` | Forces doc-writing onto early brainstorming, or strips persistence from the documenting pass — the two moments genuinely differ. |
| Delete `grill-me` | Removes the only no-side-effect interview tool; brainstorming would have no safe option. |
| Make `grill-me` a flag/mode of `grill-with-docs` | A mode flag on a skill is a worse interface than two clearly-named skills; the slash-command vocabulary is the discoverability surface. |

## References

- [`.claude/skills/grill-me/SKILL.md`](../../.claude/skills/grill-me/SKILL.md)
- [`.claude/skills/grill-with-docs/SKILL.md`](../../.claude/skills/grill-with-docs/SKILL.md)
- [`CLAUDE.md`](../../CLAUDE.md) — Part 3 § Skills Integration
