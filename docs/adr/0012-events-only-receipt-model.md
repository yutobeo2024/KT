---
adr: 0012
title: Receipt model — GoodsReceipt + ServiceConfirmation events only, không track inventory balances
status: Accepted
date: 2026-05-24
deciders: jepsengod
---

# 0012 — Events-only receipt model

## Context

Phòng khám có HIS quản tồn kho clinical (VTYT, hoá chất XN). Webapp Phase 1 cần "đóng PO loop" — biết khi nào hàng đã nhận để chạy 3-way match. Có 3 lựa chọn:

1. **Webapp track full inventory** (balances + reorder + valuation) — replicate HIS → dual entry nặng, vỡ clinical ops
2. **Webapp pull GR confirmation từ HIS** (HIS = SoT) — phụ thuộc HIS API/export, mà user chốt Phase 1 standalone
3. **Webapp ghi GR events, KHÔNG track balances** — thủ kho dual entry minimal (~30s/PO), HIS giữ inventory cho clinical

Đồng thời cần phân biệt **GR vật chất** vs **nghiệm thu dịch vụ** — khác signatory + khác fields + khác semantics.

## Decision

Phase 1 dùng **events-only model với 2 entities tách biệt**:

- `GoodsReceipt` ("Nhập kho", `GR-`) — sự kiện nhận hàng vật lý, signed bởi thủ kho. Fields: qty received, partial OK, ảnh hàng.
- `ServiceConfirmation` ("Nghiệm thu", `SC-`) — xác nhận dịch vụ đã được cung cấp, signed bởi người sử dụng (≠ kế toán). Fields: result (đạt / không đạt), mô tả công việc.

**KHÔNG track:** số tồn hiện tại, reorder point, FIFO/FEFO, định giá kho, kiểm kê. HIS giữ những thứ này cho clinical ops.

**KHÔNG dùng polymorphic single entity** (vd `ReceiptEvent` với `type: 'goods' | 'service'`) — discriminated union dẫn đến `if (type === 'goods') { ... } else { ... }` rải code, anti-pattern.

## Consequences

**Positive:** Scope Phase 1 giảm mạnh (không có WMS). Thủ kho không bị bắt thay đổi workflow chính (vẫn nhập HIS như cũ + 1 màn hình confirm trên webapp). Mental model rõ: thủ kho mở GR pending list, người sử dụng dịch vụ mở SC pending list.

**Negative:** Phase 4+ nếu muốn webapp làm full WMS → schema cần thêm balance tables + valuation logic. Sẽ cần ADR superseding.

**Reversal cost:** Thêm balance tracking về sau = schema thêm, không đau (events còn nguyên làm source). Tách 1 entity thành 2 trễ = đau hơn nhiều — nên tách ngay từ đầu là đúng.
