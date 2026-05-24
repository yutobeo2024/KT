---
adr: 0011
title: Single approval chain không phân ngưỡng cho mọi PR và PayReq
status: Accepted
date: 2026-05-24
deciders: jepsengod
---

# 0011 — Single approval chain không phân ngưỡng

## Context

Approval policy industry standard là **threshold-based**: PR/payment dưới X duyệt nhanh (2 cấp), trên Y cần thêm Giám đốc/HĐQT. Ngưỡng tồn tại để cân bằng giữa _rubber-stamp fatigue ở cấp cao_ vs _visibility cho cấp cao_.

User Bệnh viện Y Dược Sài Gòn yêu cầu mọi PR và PayReq đi qua **chuỗi cố định Initiator → Trưởng khoa → KTT → GĐ**, KHÔNG có ngưỡng phân branch. Lý do user nêu: ưu tiên tính nhất quán + visibility tối đa cho GĐ + đơn giản training cho 4 kế toán.

## Decision

Mọi `PurchaseRequisition` và mọi `PaymentRequest` đi qua **single chain Initiator → Trưởng khoa → KTT → GĐ**, KHÔNG có threshold-based branching. Không có HĐQT level.

**Risk acknowledgement (user đã ack):**
- **Rubber-stamp fatigue:** GĐ phải duyệt 1 hộp bút 50k cùng cách hợp đồng vệ sinh 80tr → khả năng GĐ ký mà không đọc → fraud control vỡ
- **PR splitting:** Người dùng có thể chia nhỏ PR để né cấp duyệt cao → nhưng chuỗi đơn nên không có "cấp cao để né" → risk này ít hơn standard

**Mitigation:**
- Alert flag khi cùng (Initiator + Vendor + Category) có ≥ 2 PR trong 7 ngày (chống split nghi vấn)
- Dashboard "PR chờ duyệt theo lô" cho GĐ → giảm cảm giác bị spam, tăng tốc duyệt batch

**Revisit trigger:** Sau 3 tháng production, nếu CFO/GĐ phát hiện rubber-stamp rõ rệt → ADR mới superseding cái này, thêm threshold.

## Consequences

**Positive:** Schema + UI đơn giản hơn (1 state machine thay vì N branches). Training đơn giản. Audit trail đồng nhất.

**Negative:** Fraud control yếu hơn industry standard. Phụ thuộc 100% vào discipline của GĐ.

**Reversal cost:** Thêm threshold sau = schema thêm field + UI branching + retraining. Trung bình, không đau.
