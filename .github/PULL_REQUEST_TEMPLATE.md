## What this PR does

<!-- One paragraph. Link the issue: "Closes #123" -->

## /verify checklist

Mirrors the gate enforced by [`.claude/skills/verify/`](../.claude/skills/verify/SKILL.md). All boxes must be checked before merge.

- [ ] **Scope** — diff implements the linked issue/PRD, nothing extra
- [ ] **No leftovers** — no new `TODO` / `FIXME` / `console.log` / `debugger` / `dbg!`
- [ ] **Tests** — every new function has at least one test (unit or integration)
- [ ] **CONTEXT.md** — updated if any new domain term appears, or N/A
- [ ] **ADR** — added if the change is structural (new dep, pattern shift, data model change), or N/A
- [ ] **Design conformance** — `scripts/check-design-conformance.*` passes (per ADR-0002). Frontend code reuses the components/tokens listed in the issue's **Design references** section. New components/colors extended `docs/design/prototype.html` first AND `/grill-with-docs` was re-run to refresh `CONTEXT.md`.
- [ ] **Real gate** — `scripts/run-verify.*` passes (lint / typecheck / test / build from `verify.config`)
- [ ] **CI green** — `framework-integrity`, `secret-scan`, and `project-verify` jobs pass

## Independent review

`/verify` above is the **author's own** check. Per [ADR-0004](../docs/adr/0004-enforcement-hardening.md), merge also requires an **independent** review — the implementer should not be the only one who signs off.

- [ ] **Reviewed independently** — `/review` was run by an agent in a fresh context (or a sub-agent with clean context), or a human reviewed this PR
- [ ] **Verdict** — Approve / Approve-with-nits (nits addressed before merge)

## Change tier (per ADR-0003)

<!-- Which lane did this change take? full / standard / fast-track. If fast-track,
     link the Follow-Up issue capturing any deferred work. -->

## Architectural changes

<!-- If "ADR added" was checked, link the ADR. If "N/A", state why this is not structural. -->

## How I verified locally

<!-- Commands you ran, expected output. e.g.
- `bash scripts/run-verify.sh` — lint/test/build all pass
- Manual: created tenant via /onboard, confirmed redirect to /dashboard
-->

## Notes for reviewers

<!-- Anything non-obvious: trade-offs, follow-ups, deferred work tracked in issue #NNN. -->
