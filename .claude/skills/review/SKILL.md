---
name: review
description: Independent, adversarial code review of a diff or PR — run in a FRESH context by an agent that did not write the code. Checks correctness, edge cases, scope, test quality, security, and design. Distinct from /verify (the implementer's own mechanical pre-commit check). Use when a change is ready for review, before merge, or when the user says "review this", "code review", "second opinion".
---

# Review — Independent Code Review

`/verify` is the implementer checking their own work. `/review` is someone else
checking it. They are **different gates** — `/verify` catches mechanical slips,
`/review` catches the bugs the implementer's own mental model hides. A serious
change wants both.

## Run this independently — this is the whole point

The value of a review is its independence. The reviewer must NOT share the
implementer's assumptions, because those assumptions are exactly what conceal the bug.

- **Best:** run `/review` in a FRESH session with no implementation context — give
  it only the diff and the issue/PRD.
- **Acceptable:** delegate to a sub-agent with a clean context.
- **Weakest:** same session that wrote the code — still worth doing, but the
  reviewer inherits the implementer's blind spots. If you are in this case, say so
  explicitly in the verdict and lower your confidence.

Never let "I already verified it" stand in for a review. Self-verification and
independent review are not substitutes.

## Inputs to gather

- The diff: `git diff main...HEAD` (or the PR contents).
- The issue / PRD the change claims to satisfy — read its acceptance criteria.
- `CONTEXT.md` for domain vocabulary; any ADR in the touched area.

## Review checklist

Go through every item. For each finding, cite file:line and say why it matters.

**1. Correctness.** Does the code do what the issue asked? Trace the main path by
hand. Check the claims in the PR description against the actual diff.

**2. Edge cases.** Empty input, nulls, zero, very large input, concurrent calls,
partial failure, the second time it runs. Name the cases the diff does NOT handle.

**3. Scope.** Does the diff do exactly what the issue asked — nothing more? Flag
unrequested refactors, "while I'm here" changes, speculative abstractions
(Karpathy principles 2 & 3).

**4. Test quality — not just test presence.** `/verify` checks a test *exists*.
`/review` checks the test is *good*:
- Does it assert on observable behavior, or on the shape of data structures?
- Would it survive an internal refactor? Would it actually fail if the behavior broke?
- Are the meaningful edge cases tested, or only the happy path?
- A test that passes whether or not the code is correct is worse than no test.

**5. Security.** Hard-coded secrets, unvalidated input crossing a trust boundary,
injection (SQL/command/template), authz checks missing, sensitive data in logs,
secrets in error messages. (Content secret-scanning runs in CI, but a leaked
credential in logic is yours to catch.)

**6. Design.** Is the new module deep or shallow (see `improve-codebase-architecture`)?
Did the change make the surrounding code harder to understand? Is there a simpler
version? Does naming match `CONTEXT.md`?

**7. ADR / CONTEXT.md.** A structural change with no ADR, or a new domain term not
in `CONTEXT.md` → block on it.

## Verdict

End with one explicit verdict:

- **Approve** — ship it.
- **Approve with nits** — list the nits; trust the author to address them.
- **Request changes** — specific, actionable items; each must be fixed.
- **Block** — a correctness, security, or scope problem that must be resolved
  before this can merge.

State your review independence (fresh context / sub-agent / same session) and your
confidence. Be specific and direct; vague praise is not a review. It is fine — and
expected — to disagree with the implementer.

## What this skill does NOT do

- Does NOT edit code. It reports; the implementer fixes.
- Does NOT `git commit`, `git merge`, or change labels.
- Does NOT replace `/verify` — both run.
