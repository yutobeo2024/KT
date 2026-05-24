# Webapp Template — Karpathy × Matt Pocock

Template webapp **không gắn stack cụ thể**, mã hoá luật cộng tác giữa người và AI agent. Kết hợp **4 nguyên tắc hành vi của Andrej Karpathy** với **bộ runbook kỹ năng của Matt Pocock** ([`mattpocock/skills`](https://github.com/mattpocock/skills)).

> Bản tiếng Anh: [README.md](./README.md) · Playbook vận hành: [`docs/playbook/`](./docs/playbook/)

## Có gì mới ở v2

v2 vá các lỗ hổng mà một đợt đánh giá CTO phát hiện ở v1 — xem [`CHANGELOG-v2.md`](./CHANGELOG-v2.md) và ADR-0003 đến ADR-0005.

- **Cổng verify trở thành thật.** CI chạy lint/test/build thật của dự án (`verify.config` + `scripts/run-verify.*`) thay cho placeholder v1 luôn pass.
- **Quét secret theo nội dung.** `scripts/scan-secrets.*` bắt key/token hardcode trong mã nguồn — ở pre-commit và CI — không chỉ tên file `.env`.
- **Trọng lượng quy trình co giãn.** Ba cấp độ (full / standard / fast-track) để hotfix không phải đi hết vòng đời tính năng. Thêm skill `/fast-track`.
- **Verify độc lập.** Thêm skill `/review` — review đối kháng ở context mới, tách khỏi `/verify` tự kiểm của người code.
- **Đa harness.** `AGENTS.md` (sinh từ `CLAUDE.md`) cho phép agent ngoài Claude Code đọc cùng một hiến pháp.
- **Lockfile skill trung thực + telemetry.** Toàn bộ hash skill được tính lại đúng; `scripts/framework-metrics.*` báo cáo mức tuân thủ quy trình.
- **Project profiles.** `profile` trong `verify.config` (webapp / api / cli / library) — dự án không phải webapp không còn fail CI vì thiếu file design-canon.
- **Quét dependency.** `scripts/scan-deps.*` + Dependabot — package có lỗ hổng bị bắt ngay ở CI.
- **Design conformance mạnh hơn.** Check màu giờ bắt thêm `rgb()` / `hsl()` và màu đặt tên, cảnh báo khi class Tailwind bỏ qua check. Sửa luôn 2 bug tiềm ẩn của v1 trong script đó (biến trùng tên hàm awk, và một vòng lặp vô hạn).

## Bạn nhận được gì

| Lớp | Nội dung |
|---|---|
| **Hướng dẫn AI** | `CLAUDE.md` + 17 skills trong `.claude/skills/` + slash commands. Nguyên tắc Karpathy nạp tự động mọi phiên. |
| **Design canon** | `docs/design/{design-doc,prototype}.html` — hợp đồng visual + narrative ràng buộc. AI tự đọc khi chạy `/grill-with-docs`; CI enforce palette qua `prototype.html`. Xem [ADR-0002](./docs/adr/0002-design-canon-files.md). |
| **Mỏ neo miền** | `CONTEXT.md.template` (từ vựng chung) + `docs/adr/` (quyết định kiến trúc). |
| **Rào chắn kỹ thuật** | Cổng test CI thật (`verify.config`), quét secret theo nội dung, pre-commit guardrails, kiểm tra conventional commits. |
| **Issue tracker** | Labels GitHub, issue templates, PR checklist gắn với `/verify`. |
| **Onboarding** | Playbook tiếng Việt, đầy đủ vòng đời ý tưởng → ship. |

## Khởi tạo nhanh

```powershell
# 1. Clone template
git clone <url-template> my-new-app
cd my-new-app

# 2. Khởi tạo (tương tác — đặt tên dự án, tạo CONTEXT.md, xoá lịch sử git template)
pwsh ./scripts/init-project.ps1
# Hoặc Linux/macOS: bash ./scripts/init-project.sh

# 3. Cài git guardrails
pwsh ./scripts/install-git-hooks.ps1

# 4. (Tuỳ chọn) Tạo labels GitHub — cần `gh` CLI đã đăng nhập
pwsh ./scripts/setup-github-labels.ps1

# 5. Mở Claude Code và chạy skill đầu tiên
#    /grill-with-docs   ← thẩm vấn mô hình miền, sinh CONTEXT.md + ADR-0002
```

## Vòng đời công việc (ý tưởng → ship)

```
/grill-with-docs   →  /to-prd       →  /to-issues   →  /triage
   (mài ý tưởng)      (viết PRD)        (chia việc)    (gắn nhãn)
                                                            │
                                                            ▼
                /verify  ←──  /diagnose (khi bug)  ←──  /tdd
             (trước commit)                          (red-green-refactor)
                                                            │
                                                            ▼
                                          /improve-codebase-architecture
                                                  (chạy định kỳ)
```

Mỗi skill là một **runbook nghiêm ngặt** — bạn gọi rõ ràng bằng `/<tên>`. Skill **không** tự gọi skill khác.

## Kiến trúc hai tầng

```
┌────────────────────────────────────────────────────────────┐
│  TẦNG HÀNH VI  —  CLAUDE.md (4 nguyên tắc Karpathy)         │
│  • Nghĩ trước khi code   • Đơn giản trước tiên              │
│  • Sửa đúng phẫu thuật   • Mục tiêu kiểm chứng được         │
└────────────────────────────────────────────────────────────┘
                              ▲
                              │ chi phối
                              │
┌────────────────────────────────────────────────────────────┐
│  TẦNG QUY TRÌNH  —  .claude/skills/  (Matt Pocock)          │
│  17 runbook: grill-me, to-prd, tdd, diagnose, fast-track, verify, review, …     │
└────────────────────────────────────────────────────────────┘
                              ▲
                              │ cắm rễ trong
                              │
┌────────────────────────────────────────────────────────────┐
│  TẦNG NGỮ CẢNH  —  CONTEXT.md + docs/adr/                   │
│  Từ vựng miền chung + Bản ghi quyết định kiến trúc          │
└────────────────────────────────────────────────────────────┘
```

## Bắt đầu từ đâu

Đọc theo thứ tự:

1. [`docs/playbook/01-khoi-tao-du-an.md`](./docs/playbook/01-khoi-tao-du-an.md) — Cách khởi tạo dự án mới
2. [`docs/playbook/02-vong-doi-cong-viec.md`](./docs/playbook/02-vong-doi-cong-viec.md) — Vòng đời từng bước
3. [`docs/playbook/03-cau-truc-thu-muc.md`](./docs/playbook/03-cau-truc-thu-muc.md) — Mỗi thư mục có gì
4. [`docs/playbook/04-xu-ly-su-co.md`](./docs/playbook/04-xu-ly-su-co.md) — Debug + handoff
5. [`docs/playbook/05-faq.md`](./docs/playbook/05-faq.md) — Câu hỏi thường gặp

## Bản quyền

- Skills lấy từ [`mattpocock/skills`](https://github.com/mattpocock/skills) — giấy phép MIT.
- Nguyên tắc Karpathy đúc kết từ tài liệu công khai của ông về lập trình cùng LLM.
- Template này là lớp tổng hợp; mọi nguồn gốc giữ giấy phép ban đầu.
