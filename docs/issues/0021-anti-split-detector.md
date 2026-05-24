# Slice 21 — Anti-split detector + alerts

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Mitigation for ADR-0011 risk (no-threshold approval chain → users may split PR to avoid scrutiny). Background detector: for each new PR, check if same (initiator, vendor, category) has ≥ 2 PRs in last 7 days. If yes → flag PR with badge "Split-risk" + send info alert to KTT + critical alert to CFO. Surface flag on PR list, PR detail, KTT dashboard.

## Acceptance criteria

- [ ] PR creation runs anti-split check (or batch nightly + on submit)
- [ ] Flag persisted on PR (`split_risk_flag` boolean + reason text)
- [ ] PR list shows `.badge-danger` "⚠ Split risk" when flagged
- [ ] PR detail shows alert banner explaining which sibling PRs triggered the flag
- [ ] KTT dashboard surfaces split-risk PRs separately
- [ ] CFO gets critical email on first flag per (initiator, vendor, category) window
- [ ] Integration test: 2nd PR in 7d for same initiator/vendor/category → flagged; different vendor → not flagged

## Design references

**Components reused:** `.badge.badge-danger`, `.alert.alert-warn` (with explanation text), `table.data`
**Tokens used:** `--danger`, `--danger-soft`, `--warn`, `--warn-soft`
**New components/tokens:** none

## Blocked by

- Slice 5
- Slice 20
