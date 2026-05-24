# Slice 13 — AntiDuplicateDetector (D3) full 3 layers + Possible Duplicates Dashboard

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Implement the 3-layer anti-duplicate defense per ADR-0013:
- **Layer 1 (DB constraints):** UNIQUE constraints on VendorInvoice / PaymentExecution / bank refs (verify enforced; add what's missing)
- **Layer 2 (App validation):** D3 module with `checkVendorInvoice()` (file SHA256 hash match + Levenshtein ≤ 2 on invoice_number within 60 days) and `checkOverpay()` (sum of payments ≤ invoice total)
- **Layer 3 (Background detector):** cron job (every 5 min) scanning for inconsistencies that slipped through; on detect → critical email to CFO
- **CFO dashboard:** Possible Duplicates view listing file-hash matches, near-similar invoice numbers, blocked overpay attempts, recent overrides

Invoice intake (Slice 11) wires Layer 2 — show warning modal on soft_warn; allow KTT override with reason → `OverrideLog` (kind = `invoice_duplicate`).

## Acceptance criteria

- [ ] DB unique constraints from PRD § Schema present + verified (add migration if missing)
- [ ] D3 `checkVendorInvoice(incoming)` returns `clean | soft_warn(candidates)`; unit tests cover file hash + Levenshtein + edge cases
- [ ] D3 `checkOverpay(invoice, amount)` returns `clean | hard_block(overpay_amount)`; unit tests cover partial + full + over
- [ ] Invoice intake (Slice 11) shows duplicate warning modal on soft_warn; allow override with reason
- [ ] Background cron job runs every 5 min; on detect, emits critical notification (stub until Slice 20)
- [ ] Possible Duplicates Dashboard (CFO) shows live: file hash matches, similar invoice numbers, blocked overpay, recent overrides
- [ ] Integration test: re-upload same file → soft_warn; very different file → clean; near-similar invoice number → soft_warn
- [ ] Integration test: PayReq exceeding invoice total via partial chain → hard_block

## Design references

**Components reused:** modal (m-dup-warn), `.cards.danger`/`.warn`/`.info`, `.panel`, `table.data`, `.alert.alert-warn`
**Tokens used:** `--warn`, `--danger`, `--info-soft`, `--soft`
**New components/tokens:** none

## Blocked by

- Slice 11
