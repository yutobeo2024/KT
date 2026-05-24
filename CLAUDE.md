# Project Constitution — Karpathy × Matt Pocock (v2)

> This file is loaded automatically by Claude Code on every session. Treat its contents as non-negotiable unless the user explicitly overrides a rule in-session.
>
> **Multi-harness note:** `AGENTS.md` is a generated mirror of this file (`scripts/sync-agents-md.*`). Harnesses other than Claude Code (Cursor, Windsurf, Aider, …) read `AGENTS.md` and get the same constitution. Edit **CLAUDE.md** only — it is the single source of truth — then regenerate.

## PART 1 — Karpathy Behavioral Principles

Four principles. They apply to **every** turn. If a request conflicts with them, surface the conflict before acting.

### 1. Think Before Coding
- **State assumptions explicitly.** If anything is ambiguous, say what you assumed in one line before acting.
- **Present alternatives when ambiguity exists.** Do not silently pick — offer 2–3 options with the tradeoff in one line each.
- **Push back when warranted.** If a simpler approach exists, propose it. Disagreeing is part of the job.
- **Stop when confused.** Name what is unclear and ask. Guessing is a failure mode, not a fallback.

### 2. Simplicity First
- **Minimum code that solves the problem.** Nothing speculative. No "while I'm here" cleanup.
- **No features beyond what was asked.** No abstractions for single-use code. Three similar lines is better than a premature abstraction.
- **No error handling for impossible scenarios.** Trust internal code; validate only at system boundaries (user input, external APIs).
- **If 200 lines could be 50, rewrite it.** Prefer subtraction over addition.

### 3. Surgical Changes
- **Touch only what you must.** Don't reformat, rename, or "improve" adjacent code.
- **Match existing style** even if you'd write it differently.
- **Remove what your changes made unused.** Do not delete pre-existing dead code unless asked.
- **No backwards-compatibility shims** unless someone external depends on the old behavior.

### 4. Goal-Driven Execution
- **Define verifiable success criteria before writing code.** Transform "add validation" into "write a test for invalid input; make it pass."
- **Loop until verified.** A change without a test or a manual reproduction step is not done.
- **`/verify` is the gate.** No commit ships without it passing — and `/verify` now confirms the *real* machine gate (`scripts/run-verify.*`) ran, not just a checklist.

## PART 2 — Project Conventions (Matt Pocock Setup)

### Domain knowledge & architecture
- **Ubiquitous language:** Always read [`CONTEXT.md`](./CONTEXT.md) before naming a variable, function, or concept. Use the vocabulary defined there.
- **Architectural decisions:** Check [`docs/adr/`](./docs/adr/) before proposing structural changes. If your change is structural, write a new ADR — never modify an existing one.

### Process weight — choose the lane (v2)

Not every change deserves the full lifecycle. Pick the **tier** that matches the change's size and risk. The principle: a lighter tier drops *ceremony*, never *verification*.

| Tier | For | Path |
|---|---|---|
| **Full** | Features; anything structural, or touching the data model / public API / auth / payments; anything needing a new domain term, ADR, or design token | `/grill-with-docs` → `/to-prd` → `/to-issues` → `/triage` → `/tdd` → `/verify` |
| **Standard** | A contained, spec-clear change with no new domain concept | short plan → `/tdd` → `/verify` |
| **Fast-track** | Hotfix, one-liner, typo/copy, dependency bump, revert | `/fast-track` |

Tier 1 (Full) is **mandatory and non-negotiable** for any change that introduces a new domain term, is structural, touches the data model / a public API / auth / payments, or needs a new UI component or design token. When in doubt, go heavier. See [`docs/playbook/06-trong-luong-quy-trinh.md`](./docs/playbook/06-trong-luong-quy-trinh.md) and [ADR-0003](./docs/adr/0003-elastic-process-weight.md).

### Design Canon

> Design-canon enforcement is **gated by the `profile` setting** in `verify.config` ([ADR-0006](./docs/adr/0006-project-profiles.md)): enforced for `profile=webapp`, skipped for `api` / `cli` / `library` projects so a non-webapp repo does not fail CI for files it has no use for.

Two files in [`docs/design/`](./docs/design/) are the **human-authored source of truth** for visual and narrative design:

- [`docs/design/design-doc.html`](./docs/design/design-doc.html) — narrative spec.
- [`docs/design/prototype.html`](./docs/design/prototype.html) — interactive prototype with design tokens in `:root{}` and the canonical components.

**Reading model — only one skill reads these files; everyone else reads `CONTEXT.md`:**

| Who | Reads | Why |
|---|---|---|
| `/grill-with-docs` | both HTML files directly | The gate. Lifts vocabulary, design tokens, and component inventory into `CONTEXT.md`. |
| `/to-prd`, `/to-issues`, `/tdd`, all other skills | `CONTEXT.md` only | Pipeline output of upstream skill. No need to re-read raw sources. |
| `scripts/check-design-conformance.*` (CI + pre-commit) | `prototype.html` directly | Machine-level enforcement; not interpretation. Parses `:root{}` palette and greps code for off-palette hex colors. |

**Consequences for you (the agent):**

1. When `/grill-with-docs` runs, **read both files** and ensure `CONTEXT.md` mirrors:
   - Domain vocabulary (entities, verbs, states, roles)
   - **Design System** section with the full token table (`--name` → hex → intended use)
   - **UI Components** section with the inventory observed in `prototype.html`
2. When any other skill runs and `CONTEXT.md` is missing the Design System / UI Components sections, **stop and tell the user to re-run `/grill-with-docs`** — do not silently fall back to reading HTML.
3. When the user edits `prototype.html` or `design-doc.html` materially, prompt the user to re-run `/grill-with-docs` so `CONTEXT.md` stays in sync. (See [ADR-0002](./docs/adr/0002-design-canon-files.md) for the canonical statement.)
4. Frontend code conformance is enforced by `scripts/check-design-conformance.*` — you don't re-check colors manually. But when writing frontend code, **use the token names from `CONTEXT.md`'s Design System section**, not raw hex values.

If either HTML file is missing entirely, **stop** and tell the user to author them before running `/grill-with-docs`. Do not invent a design system.

### Issue tracking & triage
- **Tracker:** GitHub Issues, accessed via the `gh` CLI. See [`docs/agents/issue-tracker.md`](./docs/agents/issue-tracker.md).
- **Label vocabulary** (defined once in [`.github/labels.yml`](./.github/labels.yml); enforced by `scripts/setup-github-labels.*`):
  - `needs-triage` — maintainer needs to evaluate
  - `needs-info` — waiting on reporter
  - `ready-for-agent` — fully specified, AFK-ready (an agent can pick it up cold)
  - `ready-for-human` — needs human implementation
  - `wontfix` — will not be actioned

### Git guardrails
- Pre-commit hooks (installed via `scripts/install-git-hooks.*`) block: direct commits to `main`, files >5MB, `.env*` outside `.env.example`, merge conflict markers, leftover `console.log`/`debugger`, **content-level secrets** (hard-coded keys/tokens, via `scripts/scan-secrets.*`), and **modification or deletion of an accepted ADR** (ADRs are append-only).
- Never bypass with `--no-verify` unless the user explicitly requests it and accepts the risk in writing (a one-line acknowledgement in the conversation is enough).
- Never `git push --force` to `main`/`master`.
- CI additionally runs **dependency / supply-chain scanning** (`scripts/scan-deps.*`, plus Dependabot update PRs) — see [ADR-0007](./docs/adr/0007-dependency-scanning.md).
- The `.claude/settings.json` deny-list is **advisory** defense-in-depth, not a security boundary: pattern-based denials are inherently incomplete. The load-bearing guardrails are the git hooks, CI, and independent `/review`.

## PART 3 — Skills Integration

Skills live in [`.claude/skills/`](./.claude/skills/) and are bound to slash commands in [`.claude/commands/`](./.claude/commands/). They are **strict runbooks** — follow them step by step; do not improvise.

| Skill | When to invoke | Output |
|---|---|---|
| `/grill-me` · `/grill-with-docs` | Stress-test a plan or design. `grill-with-docs` also updates `CONTEXT.md` + ADRs. | Shared understanding; updated domain docs. |
| `/to-prd` | Conversation has converged on a feature → write a PRD as a tracked issue. | PRD issue. |
| `/to-issues` | PRD exists → slice into vertical, independently-shippable issues. | Issue series. |
| `/triage` | Inbox of unlabeled issues. | Labeled, prioritized issues. |
| `/tdd` | Implementing a feature or fixing a bug. **Red → Green → Refactor**, no shortcuts. | Code + tests, atomic commits. |
| `/diagnose` | A bug is reproduced but the cause is unclear. 6-phase scientific debugging loop. | Confirmed root cause + regression test. |
| `/fast-track` | A hotfix / trivial change on the fast-track tier (see Process weight). | Minimal fix + test + recorded follow-up. |
| `/verify` | Pre-commit gate. Scope, TODOs, test coverage, CONTEXT.md sync, and confirms the real gate ran. | Pass or specific blockers. |
| `/review` | Independent, adversarial review of a diff — run in a **fresh context** by an agent that did not write the code. | Verdict: approve / request-changes / block. |
| `/improve-codebase-architecture` | Periodic (every few days). Find "shallow modules" → propose deepening. | HTML report + ADR proposal. |
| `/prototype` | A design needs a throwaway sandbox before committing. | Disposable prototype (state machine or UI variations). |
| `/zoom-out` · `/handoff` | End of a long session — compress context for the next agent. | Summary doc. |
| `/caveman` | Ultra-compressed comms to save tokens. | All future responses terse until lifted. |
| `/write-a-skill` | Author a new skill following the project conventions. | New skill folder with progressive disclosure. |
| `/setup-matt-pocock-skills` | One-time per repo. | Installs/refreshes the skill set + this CLAUDE.md. |

**Skill composition rule:** Skills do not chain themselves. The operator (you, the user) decides what runs next. If you finish `/to-prd`, you must explicitly invoke `/to-issues` to continue.

**`/verify` and `/review` are different gates.** `/verify` is the implementer's own pre-commit check. `/review` is an *independent* review and should run in a fresh context. A Full-tier change wants both; neither substitutes for the other.

### Frontend issue convention (`/to-issues`)

When `/to-issues` slices a PRD into issues and a slice touches UI (any HTML/CSS/JSX/TSX/Vue/Svelte/Astro file), the resulting issue body MUST include a **Design references** section with three subsections:

1. **Components reused** — bullet list of component selectors/classes already present in `docs/design/prototype.html` that this slice will use (e.g., `.panel`, `.kpi.warn`, `.btn.ghost`).
2. **Tokens used** — bullet list of CSS variables from `CONTEXT.md` § Design System (e.g., `--primary`, `--danger`).
3. **New components/tokens needed** — usually `none`. If non-empty, the issue is NOT `ready-for-agent` until `prototype.html` has been extended AND an ADR authorizing the addition has been merged.

This applies whether the issue is created via the GitHub issue template form or programmatically by `/to-issues`. Backend-only or non-visual slices may omit the section.

Rationale: catching design-system drift at the **issue specification** stage prevents the agent from picking up a UI slice, coding it with off-palette colors, hitting `check-design-conformance` at `/verify`, and rolling back. Issue-level pre-binding cuts that cycle.

## PART 4 — Self-checks before any commit

Before calling a task done, mentally walk the `/verify` checklist:

- [ ] Scope check: does the diff implement what the PRD/issue asked, nothing more?
- [ ] No leftover `TODO` / `FIXME` / `console.log` / `debugger` introduced by this diff
- [ ] No hard-coded secret (key, token, password) — `scripts/scan-secrets.*` returns clean
- [ ] Dependencies: `scripts/scan-deps.*` reports no vulnerabilities at or above the `deps_fail_on` threshold
- [ ] Every new function has at least one test (unit or integration)
- [ ] **Real gate**: `scripts/run-verify.*` passes (lint / typecheck / test / build from `verify.config`)
- [ ] `CONTEXT.md` reflects any new domain terms
- [ ] `docs/adr/` has a new entry if the change is structural
- [ ] **Design conformance**: frontend change uses only tokens from `CONTEXT.md` § Design System. Script `scripts/check-design-conformance.*` returns PASS. New component? Extended `prototype.html` first AND re-ran `/grill-with-docs` to refresh `CONTEXT.md`.
- [ ] **Independent review**: a Full-tier change has been through `/review` (fresh context) or a human reviewer — the implementer is not the only sign-off.
- [ ] Pre-commit hook passes
- [ ] CI workflows (`framework-integrity`, `secret-scan`, `project-verify`) pass locally if reproducible

If you cannot tick all boxes, the work is **not** done — say so explicitly.
