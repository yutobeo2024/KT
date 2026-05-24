---
adr: 0007
title: Dependency and supply-chain scanning
status: Accepted
date: 2026-05-23
deciders: cto-review-v2
---

# 0007 — Dependency and supply-chain scanning

## Context

The v1 framework had **no dependency scanning of any kind**: no `npm audit` /
`pip-audit` in CI, no Dependabot, no SBOM. The CTO review flagged this as a real
gap (report § 5.3) — for a 2026 webapp template, and especially for an AI-agent
workflow where agents routinely add packages, an unscanned dependency tree is a
genuine supply-chain exposure. v2-round-1 added content-level *secret* scanning
(ADR-0004) but not *dependency* scanning; this ADR closes that.

## Decision

Add two layers of dependency hygiene.

**1. Scanning gate.** `scripts/scan-deps.*` detects the project's package
manager(s) from their manifests and runs the matching audit tool:

| Manifest | Tool | Notes |
|---|---|---|
| `package.json` + lockfile | `npm audit --audit-level=<level>` | Requires a lockfile (npm audit errors without one). |
| `requirements.txt` / `pyproject.toml` / `Pipfile` | `pip-audit` | |
| `Cargo.toml` + `Cargo.lock` | `cargo audit` | |
| `go.mod` | `govulncheck` | |

The fail threshold is `deps_fail_on` in `verify.config` (`critical` / `high` /
`moderate` / `low`; default `high`). A CI job `dependency-scan` runs the script.
When an ecosystem's audit tool is not installed, that ecosystem is **skipped
with a warning** rather than failing — the scan never produces a false failure
from missing tooling. When there is no manifest at all (the bare template), the
scan is a clean no-op.

**2. Update flow.** `.github/dependabot.yml` opens weekly update PRs for the
`npm`, `pip`, and `github-actions` ecosystems. Dependabot only acts on
ecosystems whose manifest exists, so the config is safe for a stack-agnostic
template.

## Consequences

### Positive

- Known-vulnerable dependencies are caught in CI instead of shipping silently.
- For an npm project the gate works with zero extra setup (npm is on the runner
  and a lockfile is present).
- Dependabot keeps dependencies — and the framework's own GitHub Actions —
  current without manual tracking.

### Negative

- For Python / Rust / Go, the audit tool must be installed in CI before the scan
  is a hard gate; until then that ecosystem is scanned on a best-effort basis.
  `verify.yml` documents the one-line install.
- `npm audit` can be noisy on large transitive trees. The `deps_fail_on`
  threshold (default `high`) keeps the gate focused on what matters; lowering it
  is a deliberate, recorded choice in `verify.config`.

### Neutral / follow-up

- A full SBOM (CycloneDX/SPDX) is intentionally out of scope for now — the audit
  gate is the higher-value, lower-friction first step. An SBOM can follow in a
  later ADR if a project needs one for compliance.

## Alternatives considered

| Option | Why rejected |
|---|---|
| No dependency scanning (v1) | The gap this ADR exists to close. |
| Dependabot only, no CI gate | Dependabot opens PRs but does not *block* a vulnerable dependency from merging; the scan gate does. |
| A single hard-coded `npm audit` step | Not stack-agnostic — the framework targets multiple stacks. |
| Fail CI when an audit tool is missing | Would break every project that has not yet installed the tool; warn-and-skip is the proportionate choice. |

## References

- [`scripts/scan-deps.sh`](../../scripts/scan-deps.sh)
- [`.github/dependabot.yml`](../../.github/dependabot.yml)
- [`verify.config`](../../verify.config) — the `deps_fail_on` threshold
- [ADR-0004](./0004-enforcement-hardening.md) — secret scanning, the sibling security gate
