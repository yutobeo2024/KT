---
adr: 0001
title: Adopt the Karpathy × Matt Pocock framework
status: Accepted
date: 2025-01-01
deciders: template-author
---

# 0001 — Adopt the Karpathy × Matt Pocock framework

## Context

Working with AI coding agents on greenfield webapps consistently hits the same failure modes:

- **Vibe coding** — vague briefs lead to invented APIs, unrequested abstractions, silent assumptions.
- **Context loss** — each new session re-derives domain vocabulary, leading to drift.
- **Procedural drift** — TDD intentions degrade into "test after, if at all."
- **Tooling sprawl** — every project assembles its own ad-hoc set of agent conventions.

We want a single, opinionated baseline that every new webapp project starts from.

## Decision

We adopt the two-layer framework:

1. **Behavioral layer** — Andrej Karpathy's four principles (Think Before Coding, Simplicity First, Surgical Changes, Goal-Driven Execution), encoded in `CLAUDE.md`.
2. **Procedural layer** — Matt Pocock's [`mattpocock/skills`](https://github.com/mattpocock/skills) — 15 strict runbooks, hash-pinned in `skills-lock.json`, bound to slash commands.

Domain grounding lives in `CONTEXT.md` (ubiquitous language) and `docs/adr/` (this directory).

Skills do not chain themselves — the operator invokes each step explicitly. This preserves human control over the workflow boundary.

## Consequences

### Positive

- A new project is productive within minutes, not days — the agent already knows how to ground, plan, slice, implement, debug, verify.
- Cross-project consistency: anyone joining one of our webapps sees the same skills, the same CLAUDE.md, the same workflow.
- Skill updates are versioned via `skills-lock.json` hashes — upstream drift is a deliberate adoption, not an accident.

### Negative

- Onboarding overhead — new contributors must read the playbook before being productive.
- Skill rigor can feel heavy for one-off scripts. Mitigation: such scripts probably do not belong in a project that needs this framework.
- We are coupled to `mattpocock/skills` upstream; if it goes unmaintained, we fork.

### Neutral / follow-up

- Each project must initialize `CONTEXT.md` from `CONTEXT.md.template` on day one (enforced by `scripts/init-project.*`).
- The first real decision in any project becomes ADR-0002 (this is 0001 and lives in the template).

## Alternatives considered

| Option | Why rejected |
|---|---|
| Plain Karpathy `CLAUDE.md` only | Lacks procedural skills — leaves the *how* implicit, which is the part agents get wrong. |
| Plain Matt Pocock skills only | Skills assume a behavioral baseline; without Karpathy's principles, the agent still over-engineers. |
| Custom in-house skills | Higher maintenance cost; we would re-derive what mattpocock already battle-tested. |
| Cursor/Aider-specific rules | We use Claude Code as the primary harness; skills are first-class there. |

## References

- [`mattpocock/skills`](https://github.com/mattpocock/skills)
- [`CLAUDE.md`](../../CLAUDE.md)
- [`docs/playbook/02-vong-doi-cong-viec.md`](../playbook/02-vong-doi-cong-viec.md)
