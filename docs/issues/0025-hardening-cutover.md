# Slice 25 — Hardening + cutover prep

**Type:** **HITL** (security review + cutover sign-off) · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Production-readiness pass:
- Account lockout (5 failed in 15 min → lock 30 min) — verify Slice 19 enforced site-wide
- Session idle timeout (30 min) — auto-logout + UI warning at 25 min
- Security headers (CSP, HSTS, X-Frame-Options, etc.) — `next.config` middleware
- Backup verification — nightly Postgres backup to R2 + monthly restore drill documented
- Production DNS cutover from staging
- Sample data cleanup script (remove dev users + test vendors)
- README "Production runbook" section
- 1× full restore drill executed + documented
- Final security review (human read of auth, payment execution, audit log paths)

## Acceptance criteria

- [ ] All hardening items above implemented + verified locally
- [ ] Backup cron + restore drill documented (with timing)
- [ ] Security headers validated via `securityheaders.com` (or local equivalent) — grade A
- [ ] OWASP ZAP baseline scan run against staging — no critical/high findings
- [ ] Sample data cleanup runs cleanly + idempotent
- [ ] Production runbook covers: deploy, backup/restore, on-call escalation, MISA export schedule
- [ ] 2-week parallel run plan documented (per PRD § Cutover strategy)
- [ ] Sign-off form: KTT + GĐ + CFO veto, attached to issue close

## Design references

**Components reused:** session timeout warning uses `.alert.alert-warn` modal; lockout message uses `.alert.alert-danger` on login
**Tokens used:** `--warn`, `--danger`
**New components/tokens:** none

## Blocked by

- Slice 2 (auth surface)
- Slice 7 (audit log retention)
- Slice 16 (payment execution — most sensitive flow)
- Slice 19 (2FA)
- Slice 20 (notifications wired)
- Slice 22, 23, 24 (full feature surface)

**Practical:** all prior slices.
