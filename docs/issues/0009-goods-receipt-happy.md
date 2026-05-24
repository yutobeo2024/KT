# Slice 9 — GoodsReceipt happy path

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`GoodsReceipt` event schema (ADR-0012: events only, no balances). Thủ kho landing: pending GR list (POs awaiting receipt from VTYT / hoá chất / VPP categories). Create GR form: ngày nhận, người giao (NCC), người nhận (auto thủ kho), items with qty received per line, evidence files (biên bản giao nhận + ảnh hàng). BLOCK over-delivery hard. Allow partial receipt (mark PO `partial_received`). Reject (return to vendor) with reason.

## Acceptance criteria

- [ ] `GoodsReceipt` + `GoodsReceiptItem` schema applied
- [ ] GR pending list shows POs with state `sent_to_vendor` or `partial_received`
- [ ] Create form enforces qty_received ≤ remaining_qty (BLOCK over-delivery)
- [ ] Partial receipt updates PO state to `partial_received`; full receipt to `fully_received`
- [ ] Reject GR creates `GoodsReceipt` record with status `rejected` + reason; PO stays open
- [ ] Evidence file mandatory (biên bản giao nhận); ảnh optional
- [ ] Audit log captures every GR action
- [ ] Integration test: full receipt → PO `fully_received`; partial then complete → flows correctly; over-delivery rejected at API level

## Design references

**Components reused:** `.panel`, `.alert.alert-info`, `table.data`, `.form-row`, `.btn.primary`, `.btn.danger`, `.badge`
**Tokens used:** `--primary`, `--accent`, `--ok`, `--warn`, `--danger`, `--info-soft`
**New components/tokens:** none

## Blocked by

- Slice 6
