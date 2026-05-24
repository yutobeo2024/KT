# Slice 16 — PaymentExecution (bank transfer) + QR + screenshot + DB constraints

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`PaymentExecution` entity. From Payment Queue, kế toán thanh toán opens a ready_to_pay PayReq → sees Payment Execution page with QR code encoding (STK + amount). They open internet banking externally, scan, transfer. Returns to webapp → enters bank txn ref + uploads bank confirmation screenshot (mandatory) → marks "đã chi". DB constraint `UNIQUE(payment_request_id)` and `UNIQUE(bank_account_id, bank_txn_ref)` enforce D3 layer 1. Optimistic lock prevents double-click duplicate within 5 seconds.

## Acceptance criteria

- [ ] `PaymentExecution` schema applied with UNIQUE constraints
- [ ] Payment Execution page renders QR encoding `{stk, bank, amount, vendor_name}` (use a QR library)
- [ ] Mark-paid form requires bank txn ref + screenshot upload (via I3)
- [ ] On submit: optimistic lock check (version field), insert PaymentExecution, update PayReq state to `paid`, update VendorInvoice payment status (paid_full or paid_partial based on amount)
- [ ] Double-click within 5s rejected with friendly message
- [ ] Attempt to create 2nd PaymentExecution for same PayReq via API rejected at DB
- [ ] Attempt to reuse bank_txn_ref for same bank_account rejected at DB
- [ ] Integration test: happy path full payment; happy partial; D3 double-execution rejected; bank ref reuse rejected

## Design references

**Components reused:** `.qr-card` (QR image + STK + amount + vendor name), `.alert.alert-info`, `.form-row`, `.btn.primary`
**Tokens used:** `--primary`, `--accent`, `--info-soft`, `--soft`, `--ink`
**New components/tokens:** none

## Blocked by

- Slice 14
