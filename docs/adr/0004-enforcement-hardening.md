---
adr: 0004
title: Enforcement hardening — make the gate real
status: Accepted
date: 2026-05-23
deciders: cto-review-v2
---

# 0004 — Enforcement hardening: make the gate real

## Context

A CTO review of the v1 framework identified a structural weakness it called the
**enforcement inversion**: the things that are *cheap to violate* (commit message
format, stray files, off-palette hex colors) were hard-blocked by machine, while
the things that are *expensive to violate* (real tests, scope, an independent
sign-off) were only "softly requested" through skill instructions an agent may or
may not follow.

Concretely, in v1:

- `.github/workflows/verify.yml` had a `project-verify` job that was a
  **placeholder** — it printed a warning and always passed. "/verify is the only
  gate" was therefore a slogan with no teeth: a large feature with zero tests
  could merge green.
- The pre-commit hook blocked secret-shaped **filenames** (`.env`, `.pem`) but
  never scanned file **content** — a hard-coded `API_KEY = "sk-live-…"` inside a
  `.ts` file passed clean.
- `/verify` was run by the same agent that wrote the code — self-verification
  with no independent check.
- ADRs were declared immutable, but the hook only blocked **deletion**, not
  **modification** of an accepted ADR.
- The template shipped with its **own CI red**: the `framework-integrity` job
  required `CONTEXT.md` and the design-canon HTML files, which a bare (un-init)
  template does not have; and every one of the 15 pinned skill hashes mismatched
  the shipped files.
- `check-skills-drift` shipped only as PowerShell; the documented `sync-skills`
  script did not exist — breaking the stated dual-shell convention.
- There was no telemetry: nothing measured whether the workflow was followed.

## Decision

Harden the enforcement layer so the expensive disciplines are actually enforced.

1. **Real verify gate.** `verify.config` declares the project's `lint` /
   `typecheck` / `test` / `build` commands. `scripts/run-verify.*` runs them;
   `verify.yml`'s `project-verify` job runs `run-verify` in CI. A failing test
   fails the build. An empty `test` slot produces a loud, persistent warning.
2. **Content-level secret scanning.** `scripts/scan-secrets.*` is a
   zero-dependency regex scanner wired into the pre-commit hook (staged) and a CI
   `secret-scan` job (full tree). `.gitleaks.toml` is provided for teams that
   want gitleaks depth on top.
3. **Independent review.** A new `/review` skill performs adversarial review in a
   fresh context. The PR template requires it in addition to `/verify`.
4. **ADR immutability covers modification.** The pre-commit hook now blocks
   modify/rename/delete of any `docs/adr/NNNN-*.md` whose status is
   Accepted/Superseded.
5. **The template stops failing its own CI.** `verify.yml` detects whether the
   repo is a bare template (no `CONTEXT.md`) and skips project-specific checks
   until it is initialized.
6. **Dual-shell parity + working sync.** `check-skills-drift.sh` and
   `sync-skills.{sh,ps1}` are added; the skill lockfile is regenerated with
   correct hashes (see ADR-0005).
7. **Process telemetry.** `scripts/framework-metrics.*` reports adherence
   signals (Conventional Commits %, feat/fix-with-test %, fast-track ratio,
   debug leftovers) from git history.

## Consequences

### Positive

- "/verify is the gate" becomes true: CI exercises real code, not a placeholder.
- A whole class of secret leaks (keys hard-coded in source) is now caught.
- Self-verification is backed by an independent review step.
- The template is green on first clone — it no longer contradicts its own message.
- Adherence is measurable, so process drift is visible early.

### Negative

- Projects must populate `verify.config`; until they do, the gate warns rather
  than enforces. This is deliberate (it keeps the bare template usable) but means
  an unconfigured project still has a soft gate. Telemetry surfaces this.
- The regex secret scanner has false positives/negatives like any such tool; the
  `gitleaks:allow` marker and the optional gitleaks job mitigate both ends.
- More moving parts (scripts, jobs) to maintain.

### Neutral / follow-up

- `coverage` is enforced via the `test` command's own threshold flags, not a
  separate framework mechanism — kept simple on purpose.

## Alternatives considered

| Option | Why rejected |
|---|---|
| Keep the placeholder `project-verify` | The status quo; it is the exact gap this ADR exists to close. |
| Make CI fail when `verify.config` is empty | Would break the bare template and every day-one project; warning + telemetry is the proportionate choice. |
| Filename-only secret blocking (v1) | Demonstrably misses the most common leak: a key hard-coded in source. |
| Require a human reviewer always | Not always available for AFK agent work; `/review` in a fresh context is the automatable equivalent. |

## References

- [`verify.config`](../../verify.config) · [`scripts/run-verify.sh`](../../scripts/run-verify.sh)
- [`scripts/scan-secrets.sh`](../../scripts/scan-secrets.sh) · [`.gitleaks.toml`](../../.gitleaks.toml)
- [`scripts/framework-metrics.sh`](../../scripts/framework-metrics.sh)
- [`.claude/skills/review/SKILL.md`](../../.claude/skills/review/SKILL.md)
- [`.github/workflows/verify.yml`](../../.github/workflows/verify.yml)
