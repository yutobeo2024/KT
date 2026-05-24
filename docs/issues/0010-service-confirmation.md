# Slice 10 — ServiceConfirmation happy path

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`ServiceConfirmation` for dịch vụ outsource (no physical goods). Signed by the **service user** (typically the PR Initiator or designated Confirmer) — NOT the Payment Accountant (SoD enforcement). Result enum: đạt / đạt có vấn đề / không đạt / từ chối thanh toán. Optional evidence files. Auto-fill confirmer from PR Initiator but allow override to dept head.

## Acceptance criteria

- [ ] `ServiceConfirmation` schema applied with result enum
- [ ] SC pending list shows service POs awaiting confirmation
- [ ] Form auto-fills confirmer; if changed, must be a role ∈ {initiator, dept_head} for the dept
- [ ] Service-level enforcement: confirmer.user_id ≠ Payment Accountant's user_id for this PR
- [ ] "Không đạt — từ chối thanh toán" terminates the PO loop (PO state → `cancelled` with reason)
- [ ] Audit log captures confirmation event
- [ ] Integration test: SoD violation rejected; happy path "đạt" transitions PO to `fully_received`

## Design references

**Components reused:** `.panel`, `.alert.alert-warn`, `.form-row`, `.btn.primary`, `.btn.danger`
**Tokens used:** `--warn`, `--ok`, `--danger`, `--accent`, `--soft`
**New components/tokens:** none

## Blocked by

- Slice 6
