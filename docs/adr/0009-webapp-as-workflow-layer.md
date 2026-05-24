---
adr: 0009
title: Webapp is a workflow + visibility layer, not the accounting system of record
status: Accepted
date: 2026-05-24
deciders: jepsengod
---

# 0009 — Webapp is a workflow + visibility layer, not the accounting system of record

## Context

Phòng khám đã chạy **MISA SME** (desktop) cho GL/BCTC, **HIS** cho bệnh nhân + tồn kho clinical, **internet banking thủ công** cho giao dịch chuyển khoản. Pain points thật là workflow (PR qua Zalo, payment không audit trail, không biết tiền ở đâu), KHÔNG phải "thiếu phần mềm kế toán".

Có 2 hướng đi:
1. **System of record**: webapp thay MISA, tự làm GL + HĐ điện tử + BCTC + báo cáo thuế theo TT200/TT78
2. **Workflow layer**: webapp giải quyết workflow + visibility, MISA giữ vai trò pháp lý, HIS giữ vận hành lâm sàng

## Decision

Webapp là **workflow + visibility layer**. MISA SME giữ system of record kế toán pháp lý. HIS giữ vận hành lâm sàng. Webapp **không phát hành hoá đơn điện tử**, **không tạo bút toán GL**, **không track tồn kho clinical**.

Integration là **một chiều, batch, file-based**: webapp xuất CSV weekly (Vendor changes + Payment vouchers), KTT import vào MISA qua menu "Nhập từ Excel". KHÔNG có API sync 2 chiều với MISA hay HIS ở Phase 1.

## Consequences

**Positive:** Scope Phase 1 giảm 5–10× so với system of record. Tránh hoàn toàn compliance burden (TT78 e-invoice ký số, TT200 chart of accounts, báo cáo thuế GTGT). Anti-fraud control nằm ở workflow — đúng chỗ.

**Negative:** Drift risk giữa webapp vs MISA (kế toán có thể nhập MISA mà quên webapp, hoặc ngược lại). Dual entry cho thủ kho (HIS + webapp) vì chưa integrate HIS. Mitigation: events-only model (xem ADR-0012) giảm dual entry burden xuống ~30s/PO.

**Reversal cost:** Lên system of record sau này = redo entire schema + add compliance modules ≈ 6+ tháng work. Đi ngược lại workflow→GL khả thi nhưng đau.
