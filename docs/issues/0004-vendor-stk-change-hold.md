# Slice 4 — Vendor STK change with 30-day hold tracking (D5)

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Track Vendor bank account history (`VendorBankAccount` versioning). STK changes require maker + checker + evidence file. Each change records a timestamp that future `PaymentRequest` will check against (`STKHoldEvaluator`, D5). Build the D5 module + its unit tests now even though Payment uses it later (Slice 15). STK change triggers critical alert to GĐ + CFO.

## Acceptance criteria

- [ ] `VendorStkChange` log table with maker, checker, old/new STK, evidence file ref, timestamp
- [ ] STK change form requires evidence upload (placeholder until Slice 8) + reason text
- [ ] Maker submits → checker (different user, must be GĐ) co-signs to activate new STK
- [ ] Critical email + in-app notification to GĐ + CFO on STK change (placeholder dispatcher until Slice 20)
- [ ] `STKHoldEvaluator(vendor, proposed_date)` returns `is_held` / `hold_until` / `requires_cosign`
- [ ] D5 unit tests: no change → not held; change within 30d → held; change > 30d → not held
- [ ] Vendor detail UI shows STK history with `.diff` display (before/after)

## Design references

**Components reused:** `.panel`, `.alert.alert-danger`, `.diff` (`.del`/`.add`), `.btn.danger`, `.form-row`
**Tokens used:** `--danger`, `--danger-soft`, `--warn`, `--primary`
**New components/tokens:** none

## Blocked by

- Slice 3
