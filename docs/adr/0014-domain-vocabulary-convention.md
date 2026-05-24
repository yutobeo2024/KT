---
adr: 0014
title: Domain vocabulary convention — English code, Vietnamese UI, accounting-correct terms
status: Accepted
date: 2026-05-24
deciders: jepsengod
---

# 0014 — Domain vocabulary convention

## Context

Webapp là Vietnam-specific domain (TT200, kế toán VN, dùng cho phòng khám VN). Có 3 layer cần thuật ngữ:

1. **Code** (Prisma model, class, function names) — dev đọc/viết
2. **UI labels** — kế toán/GĐ đọc
3. **Informal speech** — internal chat, daily standup

Đồng thời nhiều thuật ngữ kế toán VN dễ bị dùng sai (đặc biệt "đặt cọc" vs "tạm ứng" → hạch toán sai MISA), và nhiều term có nguy cơ collision (vd "PR" cho cả Purchase Requisition và Payment Request).

## Decision

**3-layer convention:**

| Layer | Convention |
|---|---|
| Code | English PascalCase: `PurchaseRequisition`, `VendorInvoice`, `VendorAdvance` |
| UI labels | Vietnamese: "Đề nghị mua", "Hoá đơn NCC", "Tạm ứng NCC" |
| Informal | Short OK: "PR", "PayReq", "GR", "SC" |

**Lock-in resolutions cho ambiguity quan trọng:**

| Concept | Canonical | Forbidden / risky |
|---|---|---|
| Đề nghị mua | `PurchaseRequisition` / "PR" / `PR-` | "PR-buy", "Yêu cầu mua hàng" |
| Đề nghị thanh toán | `PaymentRequest` / "PayReq" / `PAY-` | "PR-pay" (collision với PR), "PR thanh toán" |
| Nhập kho | `GoodsReceipt` / "GR" / `GR-` | "Phiếu nhập" (chứng từ pháp lý ≠ event) |
| Nghiệm thu | `ServiceConfirmation` / "SC" / `SC-` | "Biên bản nghiệm thu" (chứng từ ≠ event) |
| Hoá đơn NCC | `VendorInvoice` / "HĐ NCC" / `INV-` | "Invoice" alone (collision với Phase 2 CustomerInvoice) |
| Tạm ứng cho NCC | `VendorAdvance` / "Tạm ứng NCC" / `ADV-` | **"Đặt cọc"** (= TK 244 deposit, khác hoàn toàn semantics) |

**Critical accounting distinction:** `VendorAdvance` hạch toán **TK 331** (Phải trả người bán — dư nợ). `Deposit` (TK 244 — cầm cố, ký quỹ) là entity riêng, **defer Phase 2+** vì Phase 1 không có use case.

## Consequences

**Positive:** Tránh được hạch toán sai MISA do dùng "đặt cọc" cho thực ra là tạm ứng. Tránh collision "PR" trong họp. Code review nhất quán.

**Negative:** Vietnamese developers quen viết code Vietnamese no-accent (vd `DeNghiMua`) sẽ phải chuyển ngữ. Forbidden words list cần enforce trong code review (không có script tự động).

**Reversal cost:** Rename `VendorAdvance` ↔ `Deposit` sau khi đã có data = manual migration + reconcile TK 331 vs TK 244 trong MISA. Cao. Thà chốt đúng từ đầu.
