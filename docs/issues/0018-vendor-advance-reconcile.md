# Slice 18 — VendorAdvance + AdvanceReconciler (D4) + Outstanding Advances tracking

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`VendorAdvance` entity (TK 331 — tạm ứng NCC, per ADR-0014 — **NOT đặt cọc/TK 244**). Kế toán thanh toán creates Advance with: vendor, base PO/contract, amount, method, expected reconcile date, reason text, supporting docs. Approval chain reuses D1. Execute = payment via Slice 16 mechanics. State `outstanding` until reconciled. D4 `AdvanceReconciler` links advance to VendorInvoice when invoice arrives; overpay check via D3. Background job alerts CFO on advances > 30 days outstanding past expected date.

## Acceptance criteria

- [ ] `VendorAdvance` + `VendorAdvanceReconciliation` schemas applied
- [ ] Advance Create form with all required fields; uses I3 for evidence upload
- [ ] D1 approval chain config seeded for entity_kind `advance`
- [ ] Execute action reuses PaymentExecution mechanics (UNIQUE constraint per advance)
- [ ] D4 `reconcile(advance, invoice, amount)` unit tests: full reconcile, partial reconcile, overpay rejected
- [ ] Reconcile modal on Advance detail; updates advance state (`reconciled_full` / `reconciled_partial`)
- [ ] Outstanding Advances list with > 30d red flag
- [ ] Background job: query `outstanding` > 30d past `expected_reconcile_by` → critical CFO email (stub)
- [ ] Audit log captures every advance action + reconcile
- [ ] Integration test: end-to-end create → approve → execute → reconcile partial → reconcile remainder → reconciled_full

## Design references

**Components reused:** `.cards`, `.panel`, `table.data`, `.alert.alert-warn`, modal (m-reconcile-advance), `.badge.danger`/`.warn`/`.ok`
**Tokens used:** `--warn`, `--warn-soft`, `--danger`, `--accent`, `--info-soft`
**New components/tokens:** none

## Blocked by

- Slice 14
