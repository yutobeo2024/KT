# Slice 11 — VendorInvoice intake + ThreeWayMatchEngine (D2)

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`VendorInvoice` schema with uniqueness keys per ADR-0013 (vendor + invoice_number + year; e_invoice_code globally unique when present). Intake form: NCC select, link PO(s), số HĐ, mã CQT (HĐ điện tử), ngày, amount breakdown (subtotal + VAT + total), file upload via I3. Build D2 `ThreeWayMatchEngine` (pure function). On intake, if PO + GR/SC available → auto-run match. Display result panel with comparison table. **No override yet** (Slice 12) and **no anti-duplicate yet** (Slice 13).

D2 algorithm (from PRD Implementation Decisions § D2):

```
match(po, gr_or_sc, invoice):
  qty: 0% tolerance · BLOCK if over-delivery
  unit_price: 0% tolerance
  amount: ±2% OR ±50,000 VND (max of the two)
  vat: exact match (== round(subtotal * rate))
  partial gr allowed (status = matched_partial)
  return: matched | mismatched(fields, requires_override_level)
```

## Acceptance criteria

- [ ] `VendorInvoice` schema applied with PRD-spec unique constraints
- [ ] Intake form persists invoice; uploads file via I3; computes & stores SHA256
- [ ] D2 unit tests: matched happy, mismatch qty / unit_price / amount / vat, partial GR, over-delivery rejected
- [ ] When PO + GR (or SC) + Invoice all present, D2 auto-runs; result persisted on invoice (`matched` / `mismatched`)
- [ ] Invoice Detail page shows 3-way comparison table (PO ↔ GR/SC ↔ Invoice columns + ✓/✗ per field)
- [ ] Money math uses bigint VND (no floats) per D6 conventions
- [ ] Audit log captures invoice intake + match result
- [ ] Integration test: intake → match runs → state set correctly for matched and for each mismatch type

## Design references

**Components reused:** `.panel`, `.form-row`, `table.data` (3-way compare table), `.badge.ok`/`.danger`, `.alert.alert-danger`
**Tokens used:** `--primary`, `--accent`, `--ok`, `--danger`, `--danger-soft`, `--soft`
**New components/tokens:** none

## Blocked by

- Slice 8
- Slice 9
- Slice 10
