---
adr: 0013
title: Anti-duplicate framework — 3-layer defense + VendorAdvance reconciliation
status: Accepted
date: 2026-05-24
deciders: jepsengod
---

# 0013 — Anti-duplicate 3-layer defense

## Context

Duplicate payment fraud là **vector loss lớn nhất trong AP toàn cầu** (ACFE Report to the Nations: ~5% revenue loss/năm trung bình). 3 loại trùng phải chặn:

- **D1 Invoice duplicate:** cùng 1 HĐ nhập 2 lần
- **D2 PaymentRequest duplicate:** cùng 1 HĐ tạo 2 PayReq
- **D3 Payment execution duplicate:** cùng 1 PayReq chi 2 lần

Đồng thời 6 edge case HỢP PHÁP không được trigger false positive: partial payment, VendorAdvance, NCC reset số HĐ theo năm, HĐ huỷ + tái phát, credit note, multi-contract cùng NCC.

## Decision

**3-layer defense in depth** — cả 3 lớp đều bắt buộc:

**Layer 1 — DB constraints (last line):**
- `UNIQUE (vendor_id, invoice_number, year)` + `UNIQUE (e_invoice_code WHERE NOT NULL)` cho VendorInvoice
- `UNIQUE (payment_request_id)` trên PaymentExecution — 1 PayReq tối đa 1 lần chi
- `UNIQUE (bank_account_id, bank_txn_ref)` — không re-dùng bank reference

**Layer 2 — App validation (UI pre-submit):**
- File SHA256 hash duplicate detection
- Levenshtein distance ≤ 2 trên invoice_number trong 60 ngày → warn
- Sum (PR-pay amounts) ≤ VendorInvoice.total → overpay BLOCK
- Optimistic lock trên "Mark đã chi" button — click double trong 5s → reject với message

**Layer 3 — Background detector (cron 5 phút):**
Scan toàn DB tìm pattern vượt qua 2 layer trên (race condition, manual SQL fix, restored backup). Phát hiện → email CFO ngay.

**Override policy:**
- KTT override invoice duplicate warning (Layer 2), bắt buộc note, log riêng "Override Log: Invoice"
- KTT + GĐ co-sign override overpay warning, log riêng
- **D3 KHÔNG có override** — 1 PayReq = 1 chi, vĩnh viễn

**VendorAdvance reconciliation:** entity riêng `VendorAdvance` (≠ Deposit), state machine có `outstanding` → `reconciled_full`/`partial`, alert nếu outstanding > 30 ngày sau deadline. Khi reconcile: tổng (VendorAdvance.amount + PaymentRequest.amount cho cùng invoice) ≤ VendorInvoice.total.

## Consequences

**Positive:** Fraud loss vector số 1 được chặn bằng 3 lớp độc lập. CFO có dashboard "Possible Duplicates" để monitor.

**Negative:** Schema phức tạp (nhiều unique constraints + partial indexes cho NULL). Layer 2 false positive (file hash trùng nhưng legit re-scan) cần override workflow → thêm UI complexity.

**Reversal cost:** Bỏ Layer 3 dễ. Bỏ Layer 1 (DB constraints) đau — phải drop indexes + có thể phát hiện duplicate cũ đã len lỏi.
