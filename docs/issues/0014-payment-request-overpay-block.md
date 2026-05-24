# Slice 14 — PaymentRequest happy path + overpay BLOCK

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`PaymentRequest` (PayReq) entity. Kế toán thanh toán creates PayReq linking 1+ VendorInvoices with per-invoice amount (partial allowed). Method enum: VCB / Eximbank / cash. Approval chain reuses D1 ApprovalEngine. D3 overpay check on submit (BLOCK if sum > invoice total). Final state `ready_to_pay` lands the PayReq in Payment Queue. No execution yet (Slice 16).

## Acceptance criteria

- [ ] `PaymentRequest` + `PaymentRequestInvoiceLink` (m2m with amount per link) schema applied
- [ ] D1 approval chain config seeded for entity_kind `payreq`; reuses ApprovalEngine
- [ ] Create form: select vendor, multi-select invoices, per-invoice "chi lần này" amount, method, due date
- [ ] STK auto-fills from Vendor master (read-only — change goes through Vendor admin, not PayReq form)
- [ ] D3 overpay check blocks submit if sum > invoice total; clear error message
- [ ] Approval chain runs: kế toán TT đề nghị → KTT duyệt → GĐ duyệt → ready_to_pay
- [ ] SoD: proposer (kế toán TT) cannot self-approve
- [ ] PayReq list + detail UI; Payment Queue list (ready_to_pay) view
- [ ] Audit log captures each transition
- [ ] Integration test: happy path; overpay blocked; SoD violation rejected

## Design references

**Components reused:** `.panel`, `table.data`, `.form-row`, `.flow`, `.alert.alert-info`, `.badge.warn`/`.ok`
**Tokens used:** `--primary`, `--accent`, `--ok`, `--warn`, `--info-soft`
**New components/tokens:** none

## Blocked by

- Slice 11
- Slice 13
