---
adr: 0002
title: Two HTML files in docs/design/ are the design canon
status: Accepted
date: 2025-01-01
deciders: template-author
---

# 0002 — Two HTML files in docs/design/ are the design canon

## Context

Every webapp project this framework supports starts the same way: the team produces a **design document** and an **interactive prototype** before any production code is written. Historically these artefacts sit in random places — a Google Doc, a Figma file, a stray HTML at repo root, an email attachment. As a result:

- AI agents running `/grill-with-docs`, `/to-prd`, `/prototype` cannot reliably read the design — they re-invent terminology and visual decisions.
- Frontend code drifts from the prototype: ad-hoc hex colors, components that don't exist in the prototype, fonts that aren't in the system.
- Reviewers cannot tell whether a PR conforms to the design without manual comparison.

We need a **fixed location**, **fixed filenames**, and a **machine-readable contract** for the design tokens.

## Decision

Every project that uses this framework MUST place exactly two files in `docs/design/`:

1. `docs/design/design-doc.html` — narrative spec.
2. `docs/design/prototype.html` — interactive prototype. Must contain a single `:root{}` CSS block with all design tokens declared as `--name:#hex;` variables. This is the **machine-readable palette** that `scripts/check-design-conformance.*` enforces.

**Reading model (single-source pipeline):**

| Reader | What it reads | When |
|---|---|---|
| `/grill-with-docs` (the gate skill) | both HTML files directly | Once on first run; again only when files change materially |
| All other AI skills (`/to-prd`, `/to-issues`, `/tdd`, `/prototype`, etc.) | `CONTEXT.md` only | Always — never re-read raw HTML |
| `scripts/check-design-conformance.*` (CI + pre-commit) | `prototype.html` directly | Every commit / PR — machine enforcement, no AI involved |
| `scripts/check-issue-completeness.*` (CI on issue events) | issue body via GitHub API | Every `issues: opened/edited/labeled/reopened` — enforces that `ready-for-agent` UI issues bind to prototype components/tokens before any code is written |

Rationale for the asymmetry: AI agents work from distilled artifacts (`CONTEXT.md` is the distilled view); enforcement scripts work from the human-authored source (the prototype) because they need exact hex values, not interpretations.

These files are:
- **Required before `/grill-with-docs` runs** — without them, AI cannot ground the project's vocabulary or design system.
- **Committed to git** — not gitignored, not regenerated.
- **Mutable, but synced** — major changes require a new ADR (`docs/adr/00NN-design-pivot-*.md`) AND re-running `/grill-with-docs` to refresh `CONTEXT.md`.

The two filenames are strict. Versioned snapshots may live alongside (`design-doc-v2.html`, `prototype-mobile.html`), but the canonical names always point to the current contract.

Format is **HTML** (not Markdown, not PDF, not Figma export). Rationale: HTML carries the actual CSS tokens machine-readably; reviewers can open it directly; AI agents can read its full content without a parser; `/grill-with-docs` extracts narrative + tokens in a single pass.

## Consequences

### Positive

- `/grill-with-docs` produces consistent `CONTEXT.md` outputs because terminology is anchored.
- Frontend PRs are mechanically checked for token conformance — no more rogue hex colors.
- Onboarding is faster: a new contributor reads `docs/design/*.html` and the prototype runs in their browser, no build step.
- The prototype doubles as living documentation when the app is in production.

### Negative

- Teams must commit to authoring real HTML, not just Figma. Figma-only teams need an export step.
- The prototype file can grow large (hundreds of KB). This is acceptable — it lives in `docs/` not in the build output.
- Major design changes are slowed by the ADR requirement. This is intentional — design canon should not drift silently.

### Neutral / follow-up

- `scripts/init-project.*` warns (does not block) when these files are missing on first init.
- `.github/workflows/verify.yml` runs the conformance check on every PR.
- If a project later adopts a Figma source of truth, write a superseding ADR — do not remove this convention silently.

## Alternatives considered

| Option | Why rejected |
|---|---|
| Markdown design doc + Figma prototype | Figma is not readable by AI agents from the repo; introduces an external dependency for the source of truth. |
| Design tokens in `tokens.json` only | JSON tokens don't render — reviewers can't see the visual outcome. Forces teams to maintain two artifacts. |
| No fixed location, agents search the repo | Search heuristics fail; agents pick stale files. Determinism beats cleverness. |
| One combined file (`design.html`) | Mixes narrative (long, table-heavy) with prototype (interactive, JS-driven). Different reading modes; better separated. |

## References

- [`docs/design/README.md`](../design/README.md) — the convention as a how-to
- [`CLAUDE.md`](../../CLAUDE.md) — Part 2 § Design Canon
- [`scripts/check-design-conformance.ps1`](../../scripts/check-design-conformance.ps1)
- [`.github/workflows/verify.yml`](../../.github/workflows/verify.yml)
