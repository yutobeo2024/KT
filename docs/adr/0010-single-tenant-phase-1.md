---
adr: 0010
title: Single-tenant Phase 1 — schema multi-tenant-ready nhưng không build SaaS infrastructure
status: Accepted
date: 2026-05-24
deciders: jepsengod
---

# 0010 — Single-tenant Phase 1

## Context

Pain points P2P phổ biến ở hàng nghìn DN VN — có market SaaS. Nhưng build SaaS từ ngày đầu = thêm 3–6 tháng infra (multi-tenant data isolation, billing, onboarding, support, marketing) trước khi giải quyết được pain point nào. Đồng thời anti-fraud workflow rất khó generalize vì mỗi DN có policy duyệt khác nhau.

## Decision

Phase 1 build **single-tenant** cho Công ty CP Bệnh viện Y Dược Sài Gòn cụ thể. Không build multi-tenant infrastructure (không có concept Tenant, không có tenant_id trên mọi entity).

Schema vẫn được thiết kế **multi-tenant-ready** ở mức kỷ luật: không hardcode constants riêng cho clinic này (ngưỡng, role names, account codes), tất cả config nằm trong DB hoặc env. Khi cần SaaS-ify Phase 5+, thêm `tenant_id` là refactor đau nhưng khả thi.

## Consequences

**Positive:** Build trong 4 tháng thay vì 8–10 tháng. Sharp cho 1 customer thật, hiểu workflow đến tận xương, không over-generalize sớm.

**Negative:** Migration sang multi-tenant về sau = effort. Hard rule khi viết code: tránh "global" state implicit cho phòng khám này, tránh hardcode policy.

**Reversal cost:** Single → multi-tenant = ~2-3 tháng refactor nếu kỷ luật, ~6 tháng nếu không. Multi → single = trivial.
