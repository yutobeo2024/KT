# 01 · Khởi tạo dự án

Mục tiêu: biến template tươi thành một repo dự án có **CONTEXT.md** + **ADR per-project** + **labels GitHub** trong dưới 15 phút.

## Bước 0 — Chuẩn bị Design Canon (LÀM TRƯỚC KHI CLONE)

Mỗi dự án **bắt buộc** có 2 file design trước khi chạy `/grill-with-docs`:

- `docs/design/design-doc.html` — tài liệu thiết kế (narrative spec)
- `docs/design/prototype.html` — prototype HTML tương tác, chứa **design tokens** (`:root{}` với các CSS variables)

Đây là **quy ước cố định** (xem `docs/adr/0002-design-canon-files.md`). Lý do:
- `/grill-with-docs` đọc 2 file này tự động → từ vựng + UI được neo từ đầu.
- Mỗi PR frontend sẽ bị check bởi `check-design-conformance` — màu lạ ngoài palette sẽ fail CI.

Tham khảo `docs/design/README.md` và 2 file `*.example.html` để biết cấu trúc.

Bạn có thể chuẩn bị 2 file này trước khi clone template, hoặc clone xong rồi thêm vào ngay sau Bước 2.

## Bước 1 — Clone & rename

```powershell
git clone <url-template> ten-du-an-cua-ban
cd ten-du-an-cua-ban
```

Lưu ý: KHÔNG fork. Template được thiết kế để clone-and-rename, không cần upstream remote.

## Bước 2 — Chạy init-project

```powershell
pwsh ./scripts/init-project.ps1
# Linux/macOS: bash ./scripts/init-project.sh
```

Script sẽ:

1. Hỏi tên dự án + mô tả một dòng → thay thế placeholder trong `README.md`, `README.vi.md`, `CLAUDE.md`.
2. Tạo `CONTEXT.md` từ `CONTEXT.md.template` (file template được giữ lại để tham khảo).
3. Xoá `.git/` cũ và `git init` lại → bạn có lịch sử sạch.
4. Tạo commit khởi tạo: `chore: initialize <project> from karpathy-pocock template`.

Nếu cần chạy lại trên repo đã init (vd: đổi tên dự án), thêm cờ `-Force`.

## Bước 3 — Cài git guardrails

```powershell
pwsh ./scripts/install-git-hooks.ps1
```

Script trỏ `core.hooksPath` về `.githooks/`. Từ giờ mọi `git commit` sẽ bị chặn nếu:

- File >5MB
- Có `.env`, `.pem`, `.key` (trừ `.env.example`)
- Còn marker xung đột (`<<<<<<<`, `=======`, `>>>>>>>`)
- Commit thẳng vào `main` / `master`

Để bypass khẩn cấp: `git commit --no-verify` (chỉ dùng khi đã hiểu lý do và xác nhận với team).

## Bước 4 — (Tuỳ chọn) Setup GitHub

Nếu repo dùng GitHub Issues:

```powershell
# Tạo repo trên GitHub
gh repo create ten-du-an-cua-ban --private --source=. --push

# Sinh đầy đủ labels theo .github/labels.yml
pwsh ./scripts/setup-github-labels.ps1
```

Sau bước này, skill `/triage` sẵn sàng dùng ngay.

## Bước 5 — Mài mô hình miền bằng `/grill-with-docs`

Mở Claude Code trong thư mục dự án và gõ:

```
/grill-with-docs
```

AI sẽ phỏng vấn bạn liên tục về:

- Tên dự án thực sự **là gì** (không phải nó **làm gì**)
- Các thực thể (Tenant, User, Document, …) — định nghĩa từng cái
- Các trạng thái và chuyển trạng thái
- Các vai trò + quyền hạn
- Synonyms cần cấm (vd: dùng `Tenant`, không dùng `Org`/`Account`)
- Tích hợp ngoài (Stripe? Auth0? Postgres?) — và cách map thuật ngữ

Cuối phiên, AI tự cập nhật `CONTEXT.md` + đề xuất ADR-0002 (vd: "Adopt PostgreSQL as primary store", "Single-tenant model").

## Bước 6 — Kiểm tra

Mọi thứ sẵn sàng nếu:

- [ ] `docs/design/design-doc.html` + `docs/design/prototype.html` đã tồn tại (per ADR-0002)
- [ ] `prototype.html` có khối `:root{ --token:#hex; ... }` đầy đủ
- [ ] `pwsh ./scripts/check-design-conformance.ps1` trả về PASS (0 violation)
- [ ] `CONTEXT.md` có ít nhất phần "Core nouns" được điền
- [ ] `docs/adr/` có ADR cho các quyết định kiến trúc của dự án (thường bắt đầu từ 0003)
- [ ] `gh label list` (nếu dùng GitHub) trả về 5+ labels
- [ ] `git status` sạch trên branch `main`
- [ ] Commit thử nghiệm vào branch khác — pre-commit hook chạy

Sẵn sàng → đi tiếp [`02-vong-doi-cong-viec.md`](./02-vong-doi-cong-viec.md).
