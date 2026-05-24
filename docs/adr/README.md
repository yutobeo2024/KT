# Architecture Decision Records

Append-only log of structural decisions. Each ADR captures **what was decided, why, what was considered, and what we accept as a consequence**.

## Rules

1. **Immutable.** Once merged, an ADR is never edited except to change its status (`Proposed → Accepted → Superseded`). To revise a decision, write a new ADR that supersedes the old one.
2. **Numbered sequentially.** `0001-*.md`, `0002-*.md`, … Reuse numbers only if the gap is from a renamed in-flight draft.
3. **Date format:** `YYYY-MM-DD` in the frontmatter. Use the date the ADR was *accepted*, not drafted.
4. **One decision per file.** If you find yourself writing "and also…", split it.
5. **No ADR → no structural change.** Adding a framework, splitting a module, changing a data model, switching deploy targets — all require an ADR first.

## When to write one

- Adding a major dependency (UI library, ORM, message broker)
- Choosing between architectural patterns (REST vs GraphQL, monolith vs services)
- Changing the persistence model (SQL → document store, sync → event-sourced)
- Establishing a new convention that affects ≥2 modules
- Documenting a "no, we will not do X" decision so it does not get re-litigated

## Format

Use [`template.md`](./template.md). Lean Michael-Nygard style — short is better than thorough.

## Index

| # | Date | Title | Status |
|---|---|---|---|
| [0001](./0001-adopt-karpathy-pocock-framework.md) | 2025-01-01 | Adopt the Karpathy × Matt Pocock framework | Accepted |
| [0002](./0002-design-canon-files.md) | 2025-01-01 | Two HTML files in `docs/design/` are the design canon | Accepted |
| [0003](./0003-elastic-process-weight.md) | 2026-05-23 | Elastic process weight — three change tiers | Accepted |
| [0004](./0004-enforcement-hardening.md) | 2026-05-23 | Enforcement hardening — make the gate real | Accepted |
| [0005](./0005-multi-harness-and-skill-provenance.md) | 2026-05-23 | Multi-harness support and honest skill provenance | Accepted |
| [0006](./0006-project-profiles.md) | 2026-05-23 | Project profiles — gate design-canon checks by project type | Accepted |
| [0007](./0007-dependency-scanning.md) | 2026-05-23 | Dependency and supply-chain scanning | Accepted |
| [0008](./0008-grill-me-vs-grill-with-docs.md) | 2026-05-23 | Keep grill-me and grill-with-docs as distinct skills | Accepted |
