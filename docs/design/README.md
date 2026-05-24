# Design Canon

This directory is the **single source of truth for visual & narrative design** of the project.

Every project starts with exactly two files here:

| File | Purpose | Format |
|---|---|---|
| `design-doc.html` | Narrative spec — what the app is, who uses it, the workflows, the data shapes, the screens. Reads like a brainstorm/design memo. | HTML |
| `prototype.html` | Interactive prototype — the actual UI, navigable, with the real design tokens, components, and states. Acts as the visual contract. | HTML (single-file recommended; standalone, no build step) |

These files are **inputs**, created by you (often before code). They are read by AI agents on every `/grill-with-docs` and consulted by `scripts/check-design-conformance.*` on every PR.

## Why two files

- **`design-doc.html`** captures the *why* and *what*. Long-form, table-heavy, dense with terminology. This is where the ubiquitous language is born — `/grill-with-docs` will lift terms from here into `CONTEXT.md`.
- **`prototype.html`** captures the *how it looks*. It contains the **design tokens** (CSS variables in `:root{}`), the components, the states. This is the binding visual contract — any color used in implementation must come from the tokens defined here.

You may iterate on both files during the project, but treat changes the way you'd treat a database migration: deliberate, with an ADR (`docs/adr/00NN-design-pivot-*.md`).

## Required structure inside `prototype.html`

For `scripts/check-design-conformance.*` to work, `prototype.html` must define design tokens as CSS variables in a single `:root{}` block:

```css
:root{
  --primary:#0f3d5c;
  --accent:#0f8a7e;
  --bg:#eef2f6;
  /* ...all colors used anywhere in the app... */
}
```

The script extracts every `--name:#hex;` pair from this block. Any hex color found in the project's frontend code that does NOT match one of these values triggers a violation.

You may name your tokens anything (`--primary`, `--brand-500`, `--surface-elevated`, etc.). The framework does not impose a naming scheme; it just enforces that *colors come from this palette*.

## File naming — strict

These exact filenames are expected by:
- `CLAUDE.md` → tells AI agents to read them automatically
- `scripts/check-design-conformance.*` → parses `prototype.html`
- `.github/workflows/verify.yml` → invokes the check on every PR
- `scripts/init-project.*` → checks they exist on first run

| Required | Optional |
|---|---|
| `docs/design/design-doc.html` | versioned snapshots (`design-doc-v2.html`), screenshots, mobile variants, etc. |
| `docs/design/prototype.html` | |

Versioned snapshots are welcome (helpful for ADR-driven design pivots) — keep the canonical names always pointing to the current version.

## Workflow

```
[Project kickoff]
    │
    ▼
1.  Author docs/design/design-doc.html   (narrative, sections of your choice)
2.  Author docs/design/prototype.html    (single-file HTML, tokens in :root{})
    │
    ▼
3.  pwsh ./scripts/init-project.ps1      (verifies both files present)
    │
    ▼
4.  /grill-with-docs                     (AI reads both files, grills you, generates CONTEXT.md)
    │
    ▼
5.  /to-prd → /to-issues → /tdd → /verify
    │
    ▼
6.  Every PR triggers check-design-conformance
    │       └── any color outside the palette → CI fails
    │
    ▼
7.  Need to change the palette?
    │       └── write ADR-00NN-design-pivot-*.md
    │       └── update prototype.html
    │       └── re-run check (passes with new tokens)
    │
    ▼
[Ship]
```

## What goes in `design-doc.html`

Loose template (no enforcement). Typical sections — adapt to your domain:

1. **Context & problem** — what pain are we solving, for whom
2. **Goals & design principles** — design tenets
3. **Users & roles** — actors, permissions, data visibility
4. **Business / domain model** — main workflows, state machines, conventions
5. **Core data model** — entity sketches (will be sharpened in `/grill-with-docs`)
6. **Modules & main screens** — list of modules + the key screens
7. **Automation & notifications** — rules, events, integrations
8. **Reporting & KPIs** — what gets measured
9. **Security & audit** — access control, audit logging
10. **Rollout plan** — phases / milestones (no specific dates required)

## What goes in `prototype.html`

A single-file, self-contained HTML page that:

- Defines all design tokens in `:root{}`
- Imports any chart/icon libraries from a CDN if needed
- Renders the main screens of the app, navigable via JS-driven routing inside the file (so reviewers can click around without a build step)
- Includes role-based view variations where relevant
- Includes the canonical components — at minimum: header/nav, panels, cards, badges, buttons, tables, forms, modals
- Is **honest about empty states, error states, edge cases**

## Hand-off rules

- **Don't delete** these files mid-project. They are the contract.
- **Don't fork them silently.** Major redesign → ADR first.
- **Don't put implementation code here.** This is design canon, not production code.
- **Don't gitignore them.** They MUST be committed.
