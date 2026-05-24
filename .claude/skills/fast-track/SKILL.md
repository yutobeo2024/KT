---
name: fast-track
description: The lightweight change lane for hotfixes and trivial fixes. Skips the PRD / issues / grill ceremony but keeps every non-negotiable — a test, the real verify gate, a conventional commit, and a logged follow-up. Use for production hotfixes, one-line fixes, typo or copy fixes, dependency bumps, reverts, or when the user says "hotfix", "quick fix", "fast-track this".
---

# Fast-Track — the lightweight change lane

The full lifecycle (`/grill-with-docs` → `/to-prd` → `/to-issues` → `/triage` → `/tdd`
→ `/verify`) is correct for features. It is too heavy for a one-line hotfix. Fast-track
is the lane for small, well-understood, low-risk changes.

**Fast-track skips _ceremony_, never _verification_.** The expensive disciplines —
a test, the real gate — stay. Only the planning paperwork is dropped.

## Step 1 — Confirm eligibility

Fast-track is allowed ONLY if ALL of these hold:

- The change is small and its scope is obvious (hotfix, typo/copy, config value,
  dependency bump, revert, doc fix).
- It introduces **no new domain concept** (nothing new for `CONTEXT.md`).
- It is **not structural** (no new dependency, pattern shift, schema/API change —
  nothing that would need an ADR).
- It needs **no new UI component or design token**.
- You can get a **test seam** for it (or it is non-code: docs/config).

If any one fails → STOP. This is not a fast-track change. Route it to the standard
lane (brief plan → `/tdd` → `/verify`) or the full lane (start at `/grill-with-docs`).
See `docs/playbook/06-trong-luong-quy-trinh.md`.

State your tier choice in one line before proceeding: _"Fast-track: <reason it qualifies>."_

## Step 2 — For a bug, build the feedback loop

If this is a bug fix, do NOT skip reproduction. Run `/diagnose` Phase 1 — get a
fast, deterministic pass/fail signal for the bug. A hotfix without a reproduction is
a guess. (You may skip the later `/diagnose` phases if the cause is already obvious
from the repro.)

## Step 3 — Make the minimal fix

On a feature branch (`fix/...` or `hotfix/...` — never on `main`). Smallest change
that solves the problem. No "while I'm here" cleanup (Karpathy principle 3).

## Step 4 — Write at least one test

The non-negotiable. Turn the reproduction into a regression test, or write one test
covering the changed behavior. If a correct test seam genuinely does not exist, say so
explicitly and record it as a finding — do not silently skip the test.

## Step 5 — Run the real gate

- Run `scripts/run-verify.*` (lint / typecheck / test / build from `verify.config`).
- Run a quick `/verify` pass over the staged diff.
- Frontend change → `scripts/check-design-conformance.*` must pass too.

## Step 6 — Commit + log the follow-up

- Commit with Conventional Commits, plus a trailer recording why ceremony was skipped:

  ```
  fix(auth): rotate session token on password change

  Fast-Track: production hotfix, single-file, no new domain term.
  Follow-Up: #214
  ```

- Create the follow-up issue (`Follow-Up:` above). It captures any debt the fast lane
  deferred — extra test coverage, a missing ADR, a docs update. This keeps fast-track
  debt **visible** instead of silent.

## Non-negotiables (never skipped, even here)

1. A reproduction for bugs.
2. At least one test (or an explicit, recorded reason none is possible).
3. The real verify gate (`scripts/run-verify.*`).
4. A Conventional Commit on a feature branch.
5. A recorded follow-up issue.

## When NOT to fast-track

Feature work; anything touching the data model, a public API, auth, or money;
anything needing a new domain term or an ADR; anything you cannot get a test seam for.
When in doubt, use the heavier lane — the cost of over-process on a small change is
minutes; the cost of under-process on a real change is the rework cycle the framework
exists to prevent.
