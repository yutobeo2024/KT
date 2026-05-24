# Webapp Template — Karpathy × Matt Pocock

Stack-agnostic webapp template that codifies AI-agent collaboration rules. Combines [Andrej Karpathy's four behavioral principles](./CLAUDE.md#part-1--karpathy-behavioral-principles) with [Matt Pocock's skill runbooks](https://github.com/mattpocock/skills).

> Vietnamese version: [README.vi.md](./README.vi.md) · Operating playbook: [`docs/playbook/`](./docs/playbook/)

## What's new in v2

v2 closes the gaps a CTO review found in v1 — see [`CHANGELOG-v2.md`](./CHANGELOG-v2.md) for the full list, and ADR-0003 through ADR-0005 for the decisions.

- **The verify gate is real.** CI runs your actual lint/test/build (`verify.config` + `scripts/run-verify.*`) instead of a v1 placeholder that always passed.
- **Content-level secret scanning.** `scripts/scan-secrets.*` catches hard-coded keys/tokens in source — pre-commit and CI — not just `.env` filenames.
- **Elastic process weight.** Three change tiers (full / standard / fast-track) so a hotfix is not forced through the full feature lifecycle. New `/fast-track` skill.
- **Independent review.** New `/review` skill — adversarial review in a fresh context, distinct from the implementer's own `/verify`.
- **Multi-harness.** `AGENTS.md` (generated from `CLAUDE.md`) lets non-Claude-Code agents read the same constitution.
- **Honest, working skill lockfile + telemetry.** All skill hashes recomputed and correct; `scripts/framework-metrics.*` reports process adherence from git history.
- **Project profiles.** `profile` in `verify.config` (webapp / api / cli / library) — a non-webapp project no longer fails CI for missing design-canon files.
- **Dependency scanning.** `scripts/scan-deps.*` + Dependabot — vulnerable packages are caught in CI, not after release.
- **Stronger design conformance.** The color check now also catches `rgb()` / `hsl()` and named colors, and warns when Tailwind utility classes bypass it. Two latent v1 bugs in that script (an awk reserved word, an infinite loop) were fixed along the way.

## What you get

| Layer | What it gives you |
|---|---|
| **AI guidance** | `CLAUDE.md` + 17 skills in `.claude/skills/` + slash commands. Karpathy principles loaded on every session. |
| **Design canon** | `docs/design/{design-doc,prototype}.html` — the binding visual & narrative contract. AI reads these on every `/grill-with-docs`; CI enforces color conformance against the prototype's palette. See [ADR-0002](./docs/adr/0002-design-canon-files.md). |
| **Domain grounding** | `CONTEXT.md.template` (ubiquitous language) + `docs/adr/` (architecture decisions). |
| **Engineering rails** | Real CI test gate (`verify.config`), content-level secret scanning, pre-commit guardrails, conventional commit checks. |
| **Issue tracker** | GitHub labels, issue templates, PR checklist tied to `/verify`. |
| **Onboarding** | Vietnamese playbook covering the full idea → ship lifecycle. |

## Quick start

```powershell
# 1. Clone this template
git clone <this-template-url> my-new-app
cd my-new-app

# 2. Initialize (interactive — sets project name, creates CONTEXT.md, removes template git history)
pwsh ./scripts/init-project.ps1
# or on Linux/macOS: bash ./scripts/init-project.sh

# 3. Install git guardrails
pwsh ./scripts/install-git-hooks.ps1

# 4. (Optional) Bootstrap GitHub labels — needs `gh` CLI authenticated
pwsh ./scripts/setup-github-labels.ps1

# 5. Open in Claude Code and run the first skill
#    /grill-with-docs   ← stress-test your domain model, generate CONTEXT.md + ADR-0002
```

## Workflow (idea → ship)

```
/grill-with-docs   →  /to-prd       →  /to-issues   →  /triage
   (refine idea)      (write PRD)      (slice work)    (label issues)
                                                            │
                                                            ▼
                /verify  ←──  /diagnose (on bugs)  ←──  /tdd
              (pre-commit)                          (red-green-refactor)
                                                            │
                                                            ▼
                                          /improve-codebase-architecture
                                                  (periodic)
```

Each skill is a strict runbook — you call it explicitly with `/<name>`. Skills do not invoke other skills silently.

## Architecture (two-layer)

```
┌────────────────────────────────────────────────────────────┐
│  BEHAVIORAL LAYER  —  CLAUDE.md (Karpathy 4 principles)    │
│  • Think before coding   • Simplicity first                │
│  • Surgical changes      • Goal-driven execution           │
└────────────────────────────────────────────────────────────┘
                              ▲
                              │ governs
                              │
┌────────────────────────────────────────────────────────────┐
│  PROCEDURAL LAYER  —  .claude/skills/  (Matt Pocock)       │
│  15 runbooks: grill-me, to-prd, tdd, diagnose, verify, …   │
└────────────────────────────────────────────────────────────┘
                              ▲
                              │ grounded in
                              │
┌────────────────────────────────────────────────────────────┐
│  CONTEXT LAYER     —  CONTEXT.md + docs/adr/               │
│  Ubiquitous language + architecture decision records       │
└────────────────────────────────────────────────────────────┘
```

## Repository layout

```
.
├── CLAUDE.md                    Karpathy principles + project conventions (always loaded)
├── CONTEXT.md                   ← created on init from template; your domain dictionary
├── README.md / README.vi.md     This file (en/vi)
├── .claude/
│   ├── skills/                  17 skills — 15 upstream + fast-track + review (pinned in skills-lock.json)
│   ├── commands/                Slash-command bindings
│   └── settings.json            Permissions, hooks for the Claude Code harness
├── docs/
│   ├── adr/                     Architecture decision records (immutable, dated)
│   ├── agents/                  How issue tracker + triage + domain docs work
│   ├── design/                  Design canon — design-doc.html + prototype.html (per ADR-0002)
│   └── playbook/                Vietnamese operating playbook (5 chapters)
├── scripts/                     init-project, setup-github-labels, install-git-hooks
├── .github/
│   ├── workflows/               verify.yml (real CI gate), check-issue.yml
│   ├── ISSUE_TEMPLATE/          bug, feature, ready-for-agent
│   ├── PULL_REQUEST_TEMPLATE.md PR checklist (mirrors /verify)
│   └── labels.yml               Source-of-truth label vocabulary
├── .githooks/                   pre-commit, commit-msg
└── skills-lock.json             Hash-pinned skill versions from mattpocock/skills
```

## Updating skills from upstream

Skill content is hash-pinned in `skills-lock.json`. To refresh:

```powershell
# Inspect current pin vs upstream
pwsh ./scripts/check-skills-drift.ps1
```

Then update the corresponding entry's `computedHash` and re-fetch the file from `https://raw.githubusercontent.com/mattpocock/skills/main/<skillPath>`. Treat every upstream skill change like a dependency bump — read the diff before adopting.

## Design tenets

1. **Skills don't chain themselves.** The user (or operator) decides which skill runs next. AI never silently moves from `/to-prd` to `/to-issues`.
2. **No skill writes without first reading `CONTEXT.md`.** Domain language is load-bearing.
3. **Every architectural change → an ADR.** No exceptions; ADRs are append-only.
4. **`verify` is the only gate before commit.** It's stricter than any reviewer.
5. **Guardrails fail loud, not silently.** Git hooks block; CI fails; nothing is auto-rescued.

## Origins & credits

- Karpathy principles distilled from his public guidelines on LLM-assisted coding.
- Skills derived from [`mattpocock/skills`](https://github.com/mattpocock/skills) — MIT licensed.
- This template is the synthesis layer; both upstream sources retain their licenses.
