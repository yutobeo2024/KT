# Slice 17 — CashFund + cash payment ≤ 5tr + daily count

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`CashFund` entity (single instance Phase 1 — quỹ TM AP, ≠ quỹ thu của lễ tân). Thủ quỹ role manages it. Top-up modal: amount + source bank account + bank txn ref + screenshot. Cash payment for PayReq with method=cash: amount ≤ 5,000,000đ HARD enforce, requires 2 signatures (thủ quỹ + đại diện NCC or witness), generates cash voucher (phiếu chi). Daily count modal: actual balance + denomination breakdown (optional) + witness + signed minutes upload. Discrepancy escalates to CFO automatically.

## Acceptance criteria

- [ ] `CashFund` + `CashFundTransaction` + `CashCount` schemas applied
- [ ] Top-up modal creates inflow transaction; updates fund balance atomically
- [ ] Cash payment from PayReq.execute when method=cash; service rejects amount > 5,000,000đ
- [ ] Cash voucher generates PDF (placeholder template, KTT review later)
- [ ] Daily count modal: actual_balance input; if ≠ system_balance, status `discrepancy` → critical notification to CFO + GĐ (stub until Slice 20)
- [ ] Witness must be a different user from thủ quỹ
- [ ] Cash Fund history page lists all transactions + counts with `.diff` for discrepancies
- [ ] Audit log captures all cash actions
- [ ] Integration test: top-up; cash payment happy; > 5tr blocked; daily count match + mismatch flows

## Design references

**Components reused:** `.cards`, `.panel`, `table.data`, modal (m-cash-topup), modal (m-cash-count), `.badge.warn`/`.ok`
**Tokens used:** `--primary`, `--warn`, `--warn-soft`, `--ok`, `--danger`, `--info`
**New components/tokens:** none

## Blocked by

- Slice 14
