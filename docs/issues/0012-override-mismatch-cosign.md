# Slice 12 — 3-way match override (KTT + > 5tr GĐ co-sign) + Exception Override Log

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

KTT can override a mismatched `VendorInvoice` with mandatory reason text + evidence file attachment. If absolute amount-diff > 5,000,000đ → require GĐ co-sign (creates a 2nd approval step). Every override creates an `OverrideLog` record. Override Log page for CFO monthly review. Invoice state transitions: `mismatched → override_requested → overridden` (or `→ rejected` if GĐ refuses co-sign).

## Acceptance criteria

- [ ] `OverrideLog` table (links to Invoice, KTT note, optional GĐ co-sign, evidence file refs)
- [ ] Override modal opens from Invoice Detail when state = `mismatched`; reason text + evidence required
- [ ] If diff > 5tr → submitting moves invoice to `override_requested`, notifies GĐ; only after GĐ co-sign with own note → `overridden`
- [ ] If diff ≤ 5tr → KTT-only, immediate `overridden`
- [ ] Override Log page shows entries with reason, evidence, both signatures (when applicable), filterable by date/KTT
- [ ] Audit log captures each override action + co-sign
- [ ] Integration test: < 5tr KTT-only happy; > 5tr requires co-sign; refusal by GĐ keeps invoice mismatched

## Design references

**Components reused:** modal (m-override-mismatch), modal (m-cosign-override), `table.data`, `.alert.alert-warn`/`.alert-info`, `.btn.danger`
**Tokens used:** `--warn`, `--danger`, `--info-soft`, `--accent`
**New components/tokens:** none

## Blocked by

- Slice 11
