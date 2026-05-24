# Slice 6 — PurchaseOrder auto-generation + send vendor email

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

On `PurchaseRequisition.approved` final transition (from Slice 5 D1 side-effect), auto-create `PurchaseOrder` referencing the PR, copy items, set state `sent_to_vendor`, generate PDF, dispatch email to vendor contact (Resend dispatcher in Slice 20 — for now use console/stub adapter that logs intent). PO list + detail views available to KTT + Payment Accountant. "Send again" action available on PO detail.

## Acceptance criteria

- [ ] `PurchaseOrder` schema applied; state enum from CONTEXT.md
- [ ] D1 side-effect `trigger_workflow: generate_po` wired to PO generator service
- [ ] PO record created within same DB transaction as PR.approved transition
- [ ] PO PDF generation produces a file (placeholder template — exact format TBD with KTT)
- [ ] Stub notification dispatcher logs "would send email to <vendor email>"
- [ ] PO List + Detail UI matching prototype
- [ ] "Send again" modal collects email + cc + note, re-triggers dispatcher
- [ ] Cancel PO action requires reason, writes audit log (stub)
- [ ] Integration test: PR.approved → PO exists in DB with correct items + status

## Design references

**Components reused:** `.cards`, `.panel`, `table.data`, `.badge`, `.btn`, modal (m-send-po)
**Tokens used:** `--primary`, `--accent`, `--info`, `--ok`, `--warn`
**New components/tokens:** none

## Blocked by

- Slice 5
