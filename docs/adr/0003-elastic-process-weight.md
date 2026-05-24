---
adr: 0003
title: Elastic process weight — three change tiers
status: Accepted
date: 2026-05-23
deciders: cto-review-v2
---

# 0003 — Elastic process weight: three change tiers

## Context

Framework v1 had a single workflow speed. Every change — a new feature or a
one-line copy fix — was expected to traverse the full lifecycle:
`/grill-with-docs → /to-prd → /to-issues → /triage → /tdd → /verify`. The
playbook stated this explicitly ("even a 30-minute task needs `/to-prd` first").

A CTO review flagged this as a real adoption-cost problem:

- For small, well-understood, low-risk changes (hotfixes, typos, config values,
  dependency bumps, reverts), the process overhead exceeds its benefit.
- Teams under time pressure respond to over-heavy process by **abandoning the
  framework entirely** for "quick" changes — which is worse than a lighter lane,
  because the abandoned path has no verification at all.
- v1 offered an escape hatch ("write an ADR to skip a skill") but that is itself
  ceremony, so in practice it was unused.

The framework needs a way to make process weight proportional to change size
**without** creating an unverified back door.

## Decision

Introduce **three change tiers**. The operator selects the tier; the framework
provides a decision tree (`docs/playbook/06-trong-luong-quy-trinh.md`).

| Tier | Name | For | Phases |
|---|---|---|---|
| 1 | Full | Features, structural change, data model / API / auth / money | full lifecycle |
| 2 | Standard | Contained, spec-clear change, no new domain concept | short plan → `/tdd` → `/verify` |
| 3 | Fast-track | Hotfix, one-liner, typo, dependency bump, revert | `/fast-track` skill |

Governing principle: **a tier may drop ceremony, never verification.** The
non-negotiables hold at every tier — a reproduction for bugs, at least one test,
the real `/verify` gate (`scripts/run-verify.*`), a Conventional Commit, and, for
fast-track, a recorded follow-up issue so deferred work stays visible.

Tier 1 is mandatory and non-negotiable for any change that: introduces a new
domain term, is structural (needs an ADR), touches the data model / a public API /
auth / payments, or needs a new UI component or design token.

A new skill `/fast-track` encodes the Tier 3 runbook. Fast-track commits carry a
`Fast-Track:` trailer (why ceremony was skipped) and a `Follow-Up: #NN` trailer
(the issue tracking deferred debt).

## Consequences

### Positive

- Process weight is proportional to change risk — small changes stop paying
  feature-sized overhead.
- The lighter lanes are *inside* the framework and keep the verification core, so
  choosing them is no longer a reason to abandon discipline.
- `Fast-Track:` / `Follow-Up:` trailers make use of the fast lane auditable;
  `scripts/framework-metrics.*` can report fast-track ratio and open follow-ups.

### Negative

- Tier selection is a judgment call and can be gamed (fast-tracking a real
  feature). Mitigated by: an explicit decision tree, the `/fast-track` skill
  refusing ineligible changes, and telemetry surfacing abuse.
- Three lanes are more to learn than one. Mitigated by the decision tree and the
  "when in doubt, go heavier" rule.

### Neutral / follow-up

- `framework-metrics` should treat a high fast-track ratio or a growing backlog
  of open `Follow-Up` issues as a process-health warning.

## Alternatives considered

| Option | Why rejected |
|---|---|
| Keep a single full lane | The status quo; demonstrably drives teams to bypass the framework for small work. |
| Per-change ADR to skip phases | ADR-writing is itself ceremony; in v1 this hatch went unused. |
| Let the agent auto-pick the tier | Tier choice depends on risk appetite and context the operator owns; auto-picking hides the decision. |
| Two tiers only (full + fast) | Leaves a gap: contained changes that are clearly specced but not trivial. The Standard tier fills it. |

## References

- [`docs/playbook/06-trong-luong-quy-trinh.md`](../playbook/06-trong-luong-quy-trinh.md)
- [`.claude/skills/fast-track/SKILL.md`](../../.claude/skills/fast-track/SKILL.md)
- [`CLAUDE.md`](../../CLAUDE.md) — Part 2 § Process weight
