# 03 · Cấu trúc thư mục

Mục đích: hiểu **mỗi thư mục dùng để làm gì**, và **đụng vào file nào thì cần ADR**.

## Tổng quan

```
.
├── CLAUDE.md                  ← Hiến pháp. Sửa = đổi luật chơi. Cần ADR.
├── AGENTS.md                  ← Bản sinh tự động từ CLAUDE.md (đa harness). KHÔNG sửa tay.
├── CONTEXT.md                 ← Từ vựng miền. Sửa thường xuyên qua /grill-with-docs.
├── CONTEXT.md.template        ← Template gốc, giữ để tham khảo.
├── verify.config              ← Khai báo lệnh lint/test/build cho cổng verify thật.
├── README.md                  ← Tiếng Anh — entry cho team quốc tế.
├── README.vi.md               ← Tiếng Việt — entry cho team Việt.
├── skills-lock.json           ← Lockfile cho skills. KHÔNG sửa tay; dùng script.
├── .gitignore / .gitattributes / .editorconfig
│
├── .claude/
│   ├── skills/                ← 17 runbook (15 upstream + fast-track/review template). KHÔNG sửa.
│   ├── commands/              ← Binding slash → skill. KHÔNG sửa.
│   └── settings.json          ← Permissions, env vars. Sửa được, ghi rõ lý do.
│
├── docs/
│   ├── adr/                   ← Append-only. KHÔNG sửa file cũ. Chỉ thêm mới.
│   ├── agents/                ← Tài liệu cách dùng issue tracker / triage / domain.
│   ├── design/                ← BẮT BUỘC: design-doc.html + prototype.html (xem ADR-0002).
│   ├── playbook/              ← Bạn đang đọc đây.
│   └── reports/               ← (Tự tạo) HTML output của /improve-codebase-architecture.
│
├── scripts/                   ← Init / setup / sync. PowerShell + bash song song.
│
├── .github/
│   ├── workflows/             ← CI: verify.yml, check-issue.yml
│   ├── ISSUE_TEMPLATE/        ← bug.yml, feature.yml, ready-for-agent.yml
│   ├── PULL_REQUEST_TEMPLATE.md
│   └── labels.yml             ← Nguồn duy nhất cho labels. Sửa = chạy lại setup script.
│
├── .githooks/                 ← pre-commit, commit-msg.
│
└── (mã ứng dụng của bạn — stack-specific)
    ├── src/                   ← Đề xuất, nhưng không bắt buộc
    ├── tests/
    └── (package.json | Cargo.toml | pom.xml | ...)
```

## Phân loại theo "đụng vào cần gì"

### KHÔNG bao giờ sửa tay

- `.claude/skills/**` — sửa = chệch khỏi upstream. Dùng `/write-a-skill` để tạo skill mới.
- `.claude/commands/**` — bindings tự động sinh.
- `skills-lock.json` — dùng `scripts/sync-skills.*` (sẽ có).

### Sửa được, không cần ADR

- `CONTEXT.md` — sửa qua `/grill-with-docs` hoặc trực tiếp.
- `docs/playbook/**` — cải thiện liên tục.
- `README*.md` — cập nhật khi tính năng dự án thay đổi.
- `docs/design/design-doc.html` — narrative spec, được phép cập nhật tự do (tinh chỉnh từ ngữ, thêm chi tiết).
- Mã ứng dụng trong `src/`, `tests/`, …

### Sửa cẩn trọng (cần đồng bộ)

- `docs/design/prototype.html` — thay đổi components/states OK; **thay đổi palette `:root{}` thì cần ADR** vì nó là contract đang được CI enforce. Mọi PR frontend phụ thuộc vào nó.

### Sửa cần ADR đi kèm

- `CLAUDE.md` — đổi luật cho AI. Phải có ADR giải thích vì sao.
- `.github/labels.yml` — đổi vocabulary. ADR mô tả vocabulary mới.
- `.githooks/**` — đổi guardrails. ADR liệt kê những gì giờ bị chặn.
- `scripts/init-project.*` — đổi onboarding flow. ADR mô tả flow mới.
- Bất kỳ thay đổi cấu trúc nào trong mã ứng dụng (thêm framework, thay ORM, đổi pattern).

### Chỉ thêm, không xoá

- `docs/adr/**` — ADR đã accepted thì immutable. Để "huỷ" → thêm ADR mới với `status: Supersedes by NNNN`.

## Mã ứng dụng đặt ở đâu?

Template **không** áp đặt structure cho src/. Stack-agnostic. Khi bạn quyết định stack (Next.js, Vite+React, Express, Rails, FastAPI, …), viết ADR-0002 chọn stack, rồi ADR-0003 mô tả structure cụ thể bạn chọn.

Gợi ý structure cho webapp điển hình (sửa theo thực tế):

```
src/
├── app/ hoặc pages/        ← Routing/UI
├── components/             ← UI tái sử dụng
├── lib/ hoặc services/     ← Logic không phụ thuộc UI
├── domain/                 ← Entities + value objects (khớp CONTEXT.md)
└── infrastructure/         ← Adapters đến DB, queue, external APIs

tests/
├── unit/
├── integration/
└── e2e/
```

## Quy tắc đặt tên

- File ADR: `NNNN-kebab-case-imperative.md` (`0002-adopt-postgresql.md`)
- File playbook: `NN-kebab-case-vietnamese.md`
- File script: `verb-noun.{ps1|sh}` cả hai song song
- File skill: nằm trong `<skill-name>/SKILL.md` + tài liệu phụ cùng folder

## Khi không chắc đặt file mới ở đâu

Hỏi: file này thuộc tầng nào?

| Tầng | Vị trí |
|---|---|
| Luật cho AI | `CLAUDE.md` (sửa) hoặc `.claude/skills/` (skill mới) |
| Từ vựng miền | `CONTEXT.md` |
| Quyết định cấu trúc | `docs/adr/NNNN-*.md` |
| Hướng dẫn người dùng/team | `docs/playbook/` |
| Tự động hoá | `scripts/` |
| Rào chắn | `.githooks/` hoặc `.github/workflows/` |
| Mã ứng dụng | `src/` |
