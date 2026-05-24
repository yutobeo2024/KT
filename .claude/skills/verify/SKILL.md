---
name: verify
description: Pre-commit verification checklist. Reviews staged changes before commit — scope vs PRD, leftover TODO/FIXME, test coverage for new functions, CONTEXT.md sync — and confirms the real verify gate (scripts/run-verify) passed. Use when user says "verify", "pre-commit check", "ready to commit?", or invokes /verify.
---

# Verify — Pre-commit Verification

The gate before a commit. Do NOT implement anything new — only review what is staged or in the working tree.

`/verify` has two halves. This skill is the **judgment half**: scope, leftovers, test
intent, vocabulary. The **mechanical half** is `scripts/run-verify.*`, which runs the
real lint/typecheck/test/build commands declared in `verify.config` and is wired into
CI. A thorough `/verify` confirms both halves passed. Neither half alone is the gate.

If a check fails, STOP and report to the user instead of auto-fixing.

## Process

### 1. Gather context

Run in parallel:

- `git status --short` — what is staged / modified / untracked
- `git diff --cached --stat` — magnitude of staged changes
- `git log --oneline -5` — recent commit context
- Find the related PRD (an open issue from `/to-prd`?). Ask the user if the ticket is unclear.

If nothing is staged, ask whether to check the working tree instead, or skip.

### 2. Five mandatory checks

**Check A — Scope vs PRD.** Does the staged code do exactly what the PRD/issue asked?

- Read the ticket's "Done" / "Acceptance Criteria".
- Map each staged file to a criterion. A file mapping to nothing → flag scope creep.
- Refactor/cleanup outside scope → flag, suggest a separate commit.

**Check B — Leftover TODO / FIXME.**

```bash
git diff --cached -U0 | grep -E '^\+.*\b(TODO|FIXME|XXX|HACK)\b'
```

List every hit; ask the user to clean or keep. Do NOT auto-remove (a TODO may be deliberate).

**Check C — Test coverage for new functions/features.**

- List new functions/components/routes in the staged diff.
- For each, find a matching test (`.test.` / `_test.` / `.spec.`).
- A new function with no test → flag. Suggest a follow-up issue or `/tdd` to write the test first.
- Exception: pure config/markdown/style.

**Check D — `CONTEXT.md` updated.**

- Does the staged diff introduce a new domain term/concept?
- If yes, ensure it is in `CONTEXT.md` (or the right context per `CONTEXT-MAP.md`).
- If not → flag, suggest `/grill-with-docs` to settle vocabulary before committing.

**Check E — The real gate ran and passed.**

- Confirm `scripts/run-verify.*` was run and exited 0. It runs the `verify.config`
  commands (lint, typecheck, test, build). This is the half that actually exercises code.
- If `verify.config` has an empty `test` slot, that itself is a finding: the gate has
  no teeth until it is filled in (see ADR-0004). Report it; do not silently pass.
- For frontend changes, also confirm `scripts/check-design-conformance.*` passes.

### 3. Report

Short format:

```
[ok]   Scope         — matches PRD #42 (3/3 acceptance criteria touched)
[warn] TODO/FIXME    — 1 new TODO at src/foo.ts:88 ("TODO: handle null"). Clean or keep?
[ok]   Test coverage — 2 new functions, both tested
[fail] CONTEXT.md    — term "RetryBudget" appears in code but is not in CONTEXT.md
[ok]   Real gate     — scripts/run-verify.sh passed (lint, test, build)
```

### 4. Decision

- **All pass** → "OK to commit." Green light.
- **Any warn** → user decides: bypass or address each.
- **Any fail** → STOP. Require the user to fix (or explicitly override) before committing.

## Do NOT

- Do NOT `git commit` yourself — this is a pre-flight check only.
- Do NOT `git add` files beyond the current staged set.
- Do NOT fix code to make a check pass — only flag.
- Do NOT skip a check because it "looks fine" — run all five.

## When to skip this skill

- Commit touches only `docs/`, `CHANGELOG.md`, or dev-only config → may skip Check C.
- Explicit WIP commit (message starts `wip:` or `[WIP]`) → may skip, but warn the user.
- Hotfix on the fast-track lane → `/fast-track` embeds its own minimal verify; do not double-gate.
