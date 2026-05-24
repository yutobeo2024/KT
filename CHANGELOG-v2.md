# CHANGELOG — Nâng cấp v1 → v2

Bản này ghi lại toàn bộ thay đổi từ `webapp-template` v1 sang v2. v2 triển khai các cải tiến trong báo cáo đánh giá CTO: 4 hạng mục P0, dọn 8 lỗi tín hiệu, cơ chế "trọng lượng quy trình co giãn", và 3 hạng mục trung hạn (verify độc lập, telemetry, đa harness).

Triết lý và kiến trúc hai tầng của v1 được **giữ nguyên**. v2 chỉ vá tầng thực thi (enforcement) và sửa các lỗi vệ sinh.

---

## 1. P0 — bốn hạng mục ưu tiên cao nhất

### P0-1 · Cổng CI verify thành cổng thật

v1: job `project-verify` trong `verify.yml` chỉ là placeholder in cảnh báo rồi luôn pass.

v2:

- Thêm `verify.config` — nơi dự án khai báo lệnh `lint` / `typecheck` / `test` / `build` thật.
- Thêm `scripts/run-verify.sh` + `.ps1` — chạy các lệnh đó, fail nếu bất kỳ bước nào fail.
- `verify.yml` job `project-verify` giờ chạy `run-verify`. Test đỏ → build đỏ.
- Cổng test trống (`verify.config` chưa cấu hình) → cảnh báo to, không fail (để template trần vẫn dùng được). `framework-metrics` theo dõi nợ này.

### P0-2 · Quét secret theo nội dung

v1: pre-commit chỉ chặn secret theo *tên file* (`.env`, `.pem`). Key hardcode trong `.ts` lọt sạch.

v2:

- Thêm `scripts/scan-secrets.sh` + `.ps1` — scanner regex không phụ thuộc, quét nội dung file (private key, AWS/GitHub/Slack/Google token, JWT, gán credential hardcode).
- Cắm vào pre-commit (bước 7) và job CI `secret-scan`.
- Thêm `.gitleaks.toml` cho đội nào muốn dùng thêm gitleaks chuyên sâu.
- Có marker `gitleaks:allow` để miễn trừ false positive có chủ đích.

### P0-3 · Dọn 8 lỗi tín hiệu (xem Mục 4)

### P0-4 · Làm rõ provenance skill

v1: `skills-lock.json` khai mọi skill từ `mattpocock/skills`, nhưng **không hash nào khớp file thật** — drift check fail toàn bộ.

v2:

- `skills-lock.json` version 2: tính lại đúng hash cho cả 17 skill, thêm trường `origin` trung thực (`mattpocock/skills` hoặc `template`).
- `verify` được phân loại lại thành `template` (đã bị localize). `fast-track`, `review` là `template`.
- Thêm `scripts/sync-skills.sh` + `.ps1` — fetch + diff + adopt skill upstream có kiểm soát.
- `notes` trong lockfile ghi trung thực lịch sử lỗi v1.

---

## 2. Trọng lượng quy trình co giãn

v1 chỉ có một tốc độ: mọi thay đổi đi đủ 8 pha. v2 thêm 3 cấp độ.

- **Tier 1 — Full**: tính năng, thay đổi cấu trúc → vòng đời đầy đủ.
- **Tier 2 — Standard**: thay đổi gọn, đã rõ spec → kế hoạch ngắn → `/tdd` → `/verify`.
- **Tier 3 — Fast-track**: hotfix, một dòng, typo, bump dep → skill `/fast-track`.

Nguyên tắc: cấp nhẹ cắt *nghi thức*, không cắt *kiểm chứng*. Năm điều không bao giờ bỏ: reproduction cho bug, ít nhất 1 test, cổng `/verify` thật, Conventional Commit, follow-up issue.

Thành phần: skill `/fast-track`, chương playbook `06-trong-luong-quy-trinh.md`, `ADR-0003`.

---

## 3. Ba hạng mục trung hạn

### Verify độc lập

- Skill `/review` mới — review đối kháng, chạy ở **context mới** (người review không phải người viết code).
- PR template thêm mục "Independent review".

### Telemetry tuân thủ

- `scripts/framework-metrics.sh` + `.ps1` — quét git history, báo cáo: % Conventional Commits, % commit feat/fix có test, tỉ lệ fast-track, debug leftover, số ADR. Cảnh báo khi có dấu hiệu trôi quy trình.

### Hỗ trợ đa harness

- `AGENTS.md` — bản sinh tự động từ `CLAUDE.md`, để Cursor / Windsurf / Aider… đọc cùng hiến pháp.
- `scripts/sync-agents-md.sh` + `.ps1` — sinh và kiểm tra đồng bộ. CI enforce đồng bộ.

---

## 4. Trạng thái 8 lỗi tín hiệu (Mục 8 báo cáo)

| # | Lỗi v1 | Trạng thái v2 |
|---|---|---|
| 1 | Skill `verify` drift hash — và thực ra **cả 15 skill** đều sai hash | Đã sửa — `skills-lock.json` tính lại toàn bộ; drift check pass |
| 2 | `CONTEXT.md` thiếu → CI tự fail | Đã sửa — `verify.yml` phát hiện template trần, bỏ qua check project-specific |
| 3 | `adr-check.yml` được nhắc nhưng không tồn tại | Đã sửa — README + playbook 03 trỏ đúng `check-issue.yml` |
| 4 | `check-skills-drift.sh` thiếu (chỉ có `.ps1`) | Đã sửa — thêm bản `.sh` |
| 5 | `sync-skills` thiếu dù được tài liệu hoá | Đã sửa — thêm `sync-skills.sh` + `.ps1` |
| 6 | `verify` skill viết tiếng Việt, lệch 14 skill kia | Đã sửa — dịch sang tiếng Anh |
| 7 | Lỗi markdown `*isn't_` trong `CONTEXT.md.template` | Đã sửa |
| 8 | ADR "bất biến" nhưng hook chỉ chặn xoá, không chặn sửa | Đã sửa — pre-commit chặn cả sửa/đổi tên ADR đã Accepted |

> Lưu ý: lỗi #1 ở báo cáo bị **nói nhẹ hơn thực tế**. Khi tính lại hash trong lúc nâng cấp, phát hiện *không phải 1* mà *cả 15* skill v1 đều sai hash — lockfile v1 hoàn toàn không hoạt động.

---

## 5. File mới trong v2

```
AGENTS.md                              Hiến pháp mirror cho đa harness
CHANGELOG-v2.md                        File này
verify.config                          Khai báo lệnh cổng verify
.gitleaks.toml                         Cấu hình quét secret chuyên sâu
.claude/skills/fast-track/SKILL.md      Skill làn nhẹ
.claude/skills/review/SKILL.md          Skill review độc lập
.claude/commands/fast-track.md          Binding /fast-track
.claude/commands/review.md              Binding /review
scripts/run-verify.sh / .ps1            Chạy cổng verify thật
scripts/scan-secrets.sh / .ps1          Quét secret theo nội dung
scripts/check-skills-drift.sh           Bản bash của drift checker
scripts/sync-skills.sh / .ps1           Bump skill từ upstream
scripts/sync-agents-md.sh / .ps1        Sinh/kiểm AGENTS.md
scripts/framework-metrics.sh / .ps1     Telemetry tuân thủ
docs/playbook/06-trong-luong-quy-trinh.md   Chương trọng lượng quy trình
docs/adr/0003-elastic-process-weight.md
docs/adr/0004-enforcement-hardening.md
docs/adr/0005-multi-harness-and-skill-provenance.md
```

## 6. File sửa đổi

`CLAUDE.md` (mục Process weight, bảng skill 17, self-check v2) · `.githooks/pre-commit` (bước 6 ADR + bước 7 secret) · `.github/workflows/verify.yml` (3 job thật) · `.github/PULL_REQUEST_TEMPLATE.md` (review độc lập + change tier) · `skills-lock.json` (v2) · `.claude/skills/verify/SKILL.md` (dịch Anh + check thứ 5) · `.claude/settings.json` (v2 + quyền script) · `README.md` / `README.vi.md` · `docs/playbook/02,03` · `docs/adr/README.md` · `CONTEXT.md.template`.

## 7. Kiểm chứng cục bộ

```bash
bash scripts/check-skills-drift.sh        # 17 skill khớp lockfile
bash scripts/scan-secrets.sh --all        # không có secret
bash scripts/run-verify.sh                # cổng verify (template: cảnh báo, pass)
bash scripts/sync-agents-md.sh --check    # AGENTS.md đồng bộ CLAUDE.md
bash scripts/framework-metrics.sh         # báo cáo tuân thủ (cần git history)
```

## 8. Phạm vi ban đầu vs đợt 2

> Cập nhật: các hạng mục P1/P2 dưới đây ban đầu để lại, nay **đã hoàn tất ở đợt 2** — xem Mục 9.

Đợt 1 tập trung 4 nhóm yêu cầu (P0, 8 lỗi, trọng lượng quy trình, 3 hạng mục trung hạn) và để lại 4 hạng mục P1/P2: project profile, mở rộng `check-design-conformance` (`rgb()`/Tailwind), ranh giới `grill-me`/`grill-with-docs`, và dependency scanning. **Đợt 2 đã hoàn tất cả 4** — chi tiết ở Mục 9.

---

## 9. Đợt 2 — hoàn tất P1/P2

Đợt 2 triển khai nốt các hạng mục P1/P2 còn lại trong báo cáo đánh giá.

### Project profiles (ADR-0006)

`verify.config` thêm `profile=` (webapp / api / cli / library). `verify.yml` chỉ enforce cổng design-canon khi `profile=webapp`. Dự án API / CLI / library clone template về **không còn fail CI** vì thiếu `design-doc.html` / `prototype.html`. Mọi check khác vẫn chạy cho mọi profile.

### Dependency / supply-chain scanning (ADR-0007)

- `scripts/scan-deps.sh` + `.ps1` — phát hiện package manager (npm / pip / cargo / go) và chạy audit tương ứng; ngưỡng fail đọc từ `deps_fail_on` trong `verify.config`.
- `.github/dependabot.yml` — PR cập nhật dependency hằng tuần (npm / pip / github-actions).
- `verify.yml` thêm job `dependency-scan`.
- npm/cargo audit chỉ chạy khi có lockfile (tránh báo nhầm khi thiếu lockfile).

### Mở rộng check-design-conformance

- Bắt thêm hàm màu mờ `rgb()/hsl()/hwb()/lab()/lch()/oklch()` (mặc định là violation).
- `--strict` thêm: `rgba()/hsla()` và màu đặt tên CSS (red, blue, …).
- Phát hiện Tailwind → cảnh báo rõ "KNOWN BLIND SPOT" (class tiện ích bỏ qua check màu).
- **Sửa 2 bug tiềm ẩn của v1** trong chính script này — phát hiện khi kiểm chứng đợt 2:
  1. Biến awk tên `close` (trùng tên hàm reserved của awk) → script lỗi cú pháp trên gawk/mawk, không parse được palette.
  2. Vòng quét hex lặp **vô hạn**: `${tmp/${raw}/_}` với `raw` bắt đầu bằng `#` bị bash hiểu `#` là neo đầu chuỗi → thay thế không xảy ra → treo.
  Nghĩa là: cổng design-conformance của v1 thực chất **chưa từng chạy được**. v2 sửa triệt để.

### grill-me vs grill-with-docs (ADR-0008)

Quyết định **giữ riêng** hai skill (không gộp): `grill-me` = phỏng vấn thuần, không ghi file; `grill-with-docs` = phỏng vấn + ghi `CONTEXT.md`/ADR. ADR ghi lại ranh giới để review sau không gắn cờ "trùng lặp" lần nữa. Không skill nào bị sửa → lockfile không đổi.

### Siết deny-list

`.claude/settings.json` thêm 9 mục deny (sudo, `git push --force-with-lease/--mirror`, `chmod -R 777`, `dd`, `mkfs`, …). `CLAUDE.md` ghi rõ deny-list là **phòng thủ chiều sâu mang tính tư vấn**, không phải ranh giới bảo mật — rào chắn thật là git hook + CI + `/review`.

### File mới đợt 2

```
.github/dependabot.yml
scripts/scan-deps.sh / .ps1
docs/adr/0006-project-profiles.md
docs/adr/0007-dependency-scanning.md
docs/adr/0008-grill-me-vs-grill-with-docs.md
```

File sửa: `verify.config` (profile + deps_fail_on) · `.github/workflows/verify.yml` (profile gating + dependency-scan job) · `scripts/check-design-conformance.sh` + `.ps1` · `.claude/settings.json` · `CLAUDE.md` / `AGENTS.md` · `README*.md` · `docs/adr/README.md`.
