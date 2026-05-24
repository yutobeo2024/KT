---
adr: 0006
title: Project profiles — gate design-canon checks by project type
status: Accepted
date: 2026-05-23
deciders: cto-review-v2
---

# 0006 — Project profiles: gate design-canon checks by project type

## Context

ADR-0002 makes two HTML design-canon files (`design-doc.html`, `prototype.html`)
**mandatory for every project**, and CI fails without them. That is correct for
a frontend webapp — the framework's named target. It is wrong for everything
else.

A team that clones this template for an API service, a CLI tool, or a library
has no frontend, no palette, and no prototype. Under v1/v2-round-1 they
immediately fight their own CI: the `framework-integrity` job fails on "Design
canon file missing" forever, or they delete the check and lose the rest of the
job with it. The CTO review flagged this as real, unnecessary adoption friction
(report § 5.4) — the design-canon machinery is heavyweight and assumes a
frontend-first project.

The design-canon checks should be **proportional to project type**, without
weakening them for the projects that genuinely need them.

## Decision

Introduce a **project profile**, declared as `profile=` in `verify.config`:

| Profile | Meaning | Design-canon checks |
|---|---|---|
| `webapp` | Frontend web application (the default) | Enforced — `design-doc.html` + `prototype.html` required, color conformance checked |
| `api` | Backend / API service | Skipped |
| `cli` | Command-line tool | Skipped |
| `library` | Library / package | Skipped |

`.github/workflows/verify.yml` reads `profile` in its "Detect project state"
step and gates the "Design canon present" and "Design conformance" steps on
`profile == webapp`. All other checks (framework integrity, ADR format, skill
drift, secret scan, the real verify gate) run for **every** profile — profiles
only scope the *design-canon* checks, nothing else.

`profile` defaults to `webapp` when unset, so existing webapp projects are
unaffected and the framework's named use case keeps its full enforcement.

## Consequences

### Positive

- An API / CLI / library project clones the template and has green CI without
  authoring design files it has no use for.
- The design-canon enforcement stays fully intact for `webapp` projects.
- `profile` is one line in an existing config file — no new file, no new tool.

### Negative

- A project on a non-webapp profile that *does* grow a frontend must remember to
  switch `profile` to `webapp`. Mitigated: the profile is documented in
  `verify.config` next to the value, and the playbook covers it.
- One more thing to set at init time. `verify.config` ships with a sensible
  default (`webapp`), so this is opt-out, not opt-in.

### Neutral / follow-up

- This does not weaken ADR-0002; it scopes *when* ADR-0002's enforcement
  applies. For `webapp` projects ADR-0002 is unchanged.
- `scripts/init-project.*` may later prompt for the profile; until then it is a
  manual one-line edit.

## Alternatives considered

| Option | Why rejected |
|---|---|
| Keep design-canon mandatory for all | The status quo; demonstrably breaks every non-webapp project's CI. |
| Detect project type heuristically | Fragile — a repo can be ambiguous; an explicit declared profile is deterministic. |
| Separate templates per project type | Multiplies maintenance; one template with a profile switch is far cheaper. |
| Make design-canon checks opt-in for all | Would weaken enforcement for webapps, which are the case that needs it most. |

## References

- [`verify.config`](../../verify.config) — the `profile` setting
- [`.github/workflows/verify.yml`](../../.github/workflows/verify.yml)
- [ADR-0002](./0002-design-canon-files.md) — the design-canon convention this scopes
