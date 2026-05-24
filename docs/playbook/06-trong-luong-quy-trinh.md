# 06 · Trọng lượng quy trình co giãn

Framework v1 chỉ có **một tốc độ**: mọi thay đổi — từ tính năng lớn đến sửa một dòng chữ — đều phải đi đủ 8 pha. Với việc nhỏ, chi phí quy trình vượt lợi ích. v2 bổ sung **3 cấp độ (tier)**: bạn chọn trọng lượng quy trình tương xứng với kích thước và rủi ro của thay đổi.

Nguyên tắc lõi: **cắt nghi thức (ceremony), không cắt kiểm chứng (verification).** Cấp độ nhẹ bỏ bớt giấy tờ kế hoạch; nó **không** bao giờ bỏ test hay cổng `/verify` thật.

## Ba cấp độ

| Tier | Tên | Dùng cho | Các pha |
|---|---|---|---|
| 1 | **Full** | Tính năng mới, thay đổi cấu trúc, việc chạm data model / API / auth / tiền | `/grill-with-docs` → `/to-prd` → `/to-issues` → `/triage` → `/tdd` → `/verify` |
| 2 | **Standard** | Thay đổi gọn, đã rõ spec, không sinh khái niệm miền mới | Kế hoạch ngắn (1 đoạn) → `/tdd` → `/verify` |
| 3 | **Fast-track** | Hotfix, sửa một dòng, sửa typo/copy, bump dependency, revert | `/fast-track` (diagnose nếu là bug → fix + test → `/verify` → commit + follow-up) |

## Cây quyết định — chọn tier nào?

```
Thay đổi này...
├── Có sinh khái niệm miền mới? (cần thêm vào CONTEXT.md)
│      └── CÓ → Tier 1 (Full). Bắt buộc /grill-with-docs.
├── Có thay đổi cấu trúc? (thêm dependency, đổi pattern, đổi schema/API) — cần ADR?
│      └── CÓ → Tier 1 (Full).
├── Chạm data model / public API / auth / thanh toán?
│      └── CÓ → Tier 1 (Full). Không bao giờ fast-track vùng này.
├── Cần component / design token mới?
│      └── CÓ → Tier 1 (Full). Phải mở rộng prototype.html + ADR trước.
├── Spec đã rõ, phạm vi gọn, không thuộc các nhánh trên?
│      └── CÓ → Tier 2 (Standard).
└── Nhỏ, hiển nhiên, rủi ro thấp (hotfix/typo/config/bump/revert)?
       └── CÓ → Tier 3 (Fast-track).
```

Khi phân vân giữa hai tier → **chọn tier nặng hơn**. Chi phí thừa quy trình cho việc nhỏ là vài phút; chi phí thiếu quy trình cho việc thật là đúng vòng rework mà framework sinh ra để tránh.

## Tier 3 — Fast-track chi tiết

Gọi skill `/fast-track`. Skill ép một runbook rút gọn nhưng vẫn có răng:

1. **Xác nhận đủ điều kiện** — nếu bất kỳ nhánh "CÓ → Tier 1" nào đúng, fast-track bị từ chối.
2. **Bug → dựng feedback loop** — chạy `/diagnose` Pha 1, không đoán mò.
3. **Sửa tối thiểu** — trên branch `fix/...` hoặc `hotfix/...`, không dọn dẹp kèm.
4. **Viết ít nhất 1 test** — non-negotiable. Không có seam test → ghi nhận rõ, không lặng lẽ bỏ.
5. **Chạy cổng thật** — `scripts/run-verify.*` + một lượt `/verify`.
6. **Commit + log follow-up** — Conventional Commit, kèm trailer `Fast-Track:` (lý do bỏ nghi thức) và `Follow-Up: #NN` (issue ghi lại nợ đã hoãn).

**Năm điều không bao giờ bỏ, kể cả fast-track:** reproduction cho bug · ít nhất 1 test · cổng `/verify` thật · Conventional Commit trên feature branch · follow-up issue được ghi lại.

## Vì sao fast-track vẫn phải có follow-up issue

Để **nợ quy trình hiển thị**. Fast-track hợp pháp hoá việc hoãn một số việc (ví dụ: backfill thêm test, viết ADR còn thiếu, cập nhật docs). Nếu không ghi lại, "hoãn" trở thành "bỏ luôn" — và đó chính là cách kỷ luật xói mòn âm thầm. `Follow-Up: #NN` biến phần bị cắt thành một dòng việc tồn đọng mà maintainer thấy được.

## Quan hệ với telemetry

Script `scripts/framework-metrics.*` (xem chương sau) đếm tỉ lệ commit fast-track và số follow-up chưa đóng. Nếu fast-track chiếm phần lớn thay đổi, hoặc follow-up tồn đọng nhiều → tín hiệu rằng đội đang dùng làn nhẹ để né quy trình, cần xem lại.

## Anti-patterns

| Sai | Đúng |
|---|---|
| Fast-track một tính năng "vì đang gấp" | Gấp không đổi bản chất việc. Tính năng → Tier 1. |
| Fast-track rồi quên follow-up | `Follow-Up:` là non-negotiable — không có thì commit chưa xong. |
| Bỏ test "vì chỉ sửa một dòng" | Một dòng sai vẫn là một dòng sai. Test giữ nó không tái phát. |
| Dùng Tier 2 để né `/grill-with-docs` khi thực ra có khái niệm mới | Có thuật ngữ mới → luôn Tier 1, không có ngoại lệ. |
