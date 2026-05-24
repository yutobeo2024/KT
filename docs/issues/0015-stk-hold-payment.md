# Slice 15 — STK hold integration in PaymentRequest

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Wire D5 `STKHoldEvaluator` (built in Slice 4) into PaymentRequest. When a PayReq reaches `ready_to_pay`, if D5 returns `is_held` (vendor STK changed within 30 days), transition to `hold_stk_change` instead. Release requires KTT + GĐ co-sign (2-eyes). Payment Queue UI shows lock indicator with hold-until date. Co-sign release modal.

## Acceptance criteria

- [ ] PayReq state machine config extended with `hold_stk_change` state
- [ ] On `ready_to_pay` entry, evaluate D5; if held → transition to `hold_stk_change`
- [ ] Payment Queue UI shows held PayReqs with 🔒 indicator + hold_until date
- [ ] "Co-sign release" modal collects KTT confirmation + GĐ confirmation (different users)
- [ ] Release transitions back to `ready_to_pay`
- [ ] Background job auto-releases held PayReqs after hold_until expires (with audit entry "auto-released")
- [ ] Integration test: STK changed → next PayReq held → both signatures release → ready_to_pay
- [ ] Integration test: no STK change → PayReq direct to ready_to_pay

## Design references

**Components reused:** `.btn` (disabled state with 🔒), `.alert.alert-warn`, modal (co-sign release), `.badge`
**Tokens used:** `--warn`, `--warn-soft`, `--danger`, `--muted`
**New components/tokens:** none

## Blocked by

- Slice 4
- Slice 14
