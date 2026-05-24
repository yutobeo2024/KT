# 05 · FAQ

## Câu hỏi thường gặp về framework

### Tôi có thể bỏ qua một skill nào không?

Có, **nhưng cần ADR ghi rõ lý do**. Mặc định mọi skill là bắt buộc. Bỏ skill = thay đổi quy trình → cần document. Ví dụ ADR: "Drop /grill-with-docs for hotfix workflow because <lý do>."

### Skill mâu thuẫn với nguyên tắc Karpathy thì sao?

Karpathy **thắng**. CLAUDE.md là hiến pháp, skill là luật con. Nếu thấy skill đang yêu cầu làm gì mâu thuẫn (vd: skill yêu cầu thêm abstraction trong khi nguyên tắc 2 nói "đơn giản trước"), dừng và:

1. Báo người dùng phát hiện mâu thuẫn.
2. Đề xuất sửa skill (PR upstream `mattpocock/skills`) hoặc viết ADR ghi exception.

### Framework có chậm hơn "vibe coding" không?

**Có, ở 30 phút đầu.** Sau đó nhanh hơn vì:

- AI không invent thuật ngữ (đã có CONTEXT.md)
- Không phải refactor lại vì sai từ đầu (đã /grill)
- Không phải debug nhiều (đã /tdd)
- Không cần PR review dài (đã /verify)

Trade-off chuẩn: chậm 30 phút đầu, tiết kiệm vài giờ về sau.

### Tôi đang ở project cũ, áp dụng framework dở sang được không?

Được, theo thứ tự:

1. Copy `.claude/`, `CLAUDE.md`, `scripts/`, `.githooks/` sang.
2. Chạy `pwsh ./scripts/install-git-hooks.ps1`.
3. Chạy `/grill-with-docs` cho domain hiện tại → sinh `CONTEXT.md`.
4. Viết ADR-0001 "Adopt framework retroactively", liệt kê những phần đã có không tuân thủ (đánh dấu là tech debt).
5. Áp dụng `/tdd` + `/verify` cho mọi PR mới. Không bắt buộc refactor cũ.

### Mỗi project tạo lại CONTEXT.md từ đầu? Không share được sao?

Đúng — **CONTEXT.md là per-project, không share**. Hai project khác nhau có ubiquitous language khác nhau. Share là chống lại tinh thần ubiquitous.

Cái có thể share: **template** (file `CONTEXT.md.template`) và **convention** (CLAUDE.md). Cả hai đã có trong template này.

### Skill mới upstream — bắt buộc adopt không?

Không. `skills-lock.json` pin hash, bạn chọn thời điểm bump. Đọc diff trước khi adopt — như mọi dependency bump khác.

### Vì sao không có ESLint/Prettier config?

Stack-agnostic. Mỗi project tự chọn (Next.js có default riêng, Vite khác, vanilla khác). Khi bạn quyết định stack → viết ADR + commit config + thêm vào CI.

### Vì sao Vietnamese playbook nhưng CLAUDE.md tiếng Anh?

CLAUDE.md là **prompt** cho AI. Tiếng Anh có signal tốt hơn (AI train chủ yếu trên English) → ít hiểu sai. Playbook là cho **người Việt** đọc — tiếng Việt thân thiện hơn.

Nếu team bạn tiếng Anh tốt và muốn thống nhất, có thể dịch playbook sang English — không vấn đề gì.

### `/caveman` có làm AI ngu đi không?

Không. Chỉ cắt filler ("Sure!", "Let me…", "I think…"). Độ chính xác kỹ thuật giữ nguyên. Tiết kiệm ~75% token cho các task lặp.

Dùng khi: task lặp (vd: rename 50 file), session dài cần tiết kiệm context. Tắt khi: task mới cần thảo luận sâu.

### Có cần dùng GitHub Issues không? Tôi dùng Linear/Jira/...

Template default GitHub. Để chuyển:

1. Sửa `docs/agents/issue-tracker.md` mô tả tracker bạn dùng.
2. Sửa `.claude/skills/setup-matt-pocock-skills/` chọn template phù hợp (đã có `issue-tracker-gitlab.md`, `issue-tracker-local.md`).
3. Xoá `.github/labels.yml` + `scripts/setup-github-labels.*` nếu không dùng GitHub.
4. Viết ADR ghi quyết định.

### Pre-commit hook quá nghiêm, tôi bypass được không?

`git commit --no-verify`. **Nhưng:** mỗi lần bypass nên có lý do ghi trong commit message:

```
fix: emergency rollback

--no-verify because main outage; will fix lint in follow-up PR.
```

Nếu bypass >2 lần/tuần → hook quá chặt hoặc team kỷ luật lỏng. Review lại.

### Tôi muốn thêm skill custom?

Dùng `/write-a-skill`. Skill mới đặt trong `.claude/skills/<ten>/SKILL.md`, KHÔNG thêm vào `skills-lock.json` (lockfile chỉ cho skill upstream từ `mattpocock/skills`).

### Framework có dùng được cho mobile app không?

Có, nhưng các skill "webapp-specific" (vd: prototype/UI.md có gợi ý radix-ui) sẽ ít liên quan. Cân nhắc fork template thành `mobile-template` với skill tinh chỉnh.

### Tôi cần report bug của framework?

Issue trên repo template upstream. Nếu là bug skill của Matt Pocock → upstream `mattpocock/skills`. Nếu là bug template này (CI sai, script lỗi) → repo template.

### Hai file `docs/design/*.html` — bắt buộc hay đề xuất?

**Bắt buộc** (xem ADR-0002). Lý do:

- `/grill-with-docs` được chỉ thị trong `CLAUDE.md` đọc 2 file này trước. Thiếu → AI tự đặt thuật ngữ và component → vi phạm nguyên tắc Karpathy 1 (đoán mò).
- CI workflow `verify.yml` có step "Design canon present" → fail nếu thiếu.
- `scripts/check-design-conformance.*` extract palette từ `prototype.html` → không có file thì không enforce được.

Bạn có thể bắt đầu với 2 file rất thô (copy từ `*.example.html` + sửa tên + đổi vài màu), rồi tinh chỉnh dần.

### Tôi không có designer, làm sao tạo `prototype.html`?

Để AI giúp. Quy trình ngắn:

1. Tạo issue mô tả app: ai dùng, làm gì, có những màn hình nào.
2. Mở Claude Code, gõ: *"Đọc issue X và tạo `docs/design/prototype.html` — single file HTML, có :root{} với palette tối thiểu 8 token, có các component cho header/nav/panel/card/badge/button/table, có 2-3 màn hình chính demo navigable."*
3. AI sinh draft. Bạn mở browser xem, lặp lại đến khi ổn.
4. Tương tự với `design-doc.html`.

**Lưu ý:** AI không được tự sinh 2 file này nếu chúng đã tồn tại. Đây là input của bạn, không phải output của AI.

### Đổi màu trong code có sao không?

Có. Nếu hex không match palette trong `prototype.html` → `check-design-conformance` fail. Cách đúng:

1. Cập nhật `docs/design/prototype.html`, thêm token mới: `--newcolor:#abc123;`
2. Viết ADR (`docs/adr/00NN-add-color-X.md`) giải thích vì sao cần thêm.
3. Sửa code: dùng `var(--newcolor)` thay vì hex thô.
4. Chạy lại `check-design-conformance` — phải PASS.

Đây là kỷ luật cố ý: việc thêm màu phải có trace, không phải PR vô danh.

### Issue frontend phải có "Design references" — vì sao?

Vì rẻ hơn nhiều so với việc agent code xong rồi `/verify` fail.

**Chuỗi cũ (không có Design references):**
```
Issue tạo → agent pick → code (đoán palette từ CONTEXT.md) → /verify
   → check-design-conformance fail → debug → sửa → /verify lại
   = thường tốn 30-60 phút/issue × số issue
```

**Chuỗi mới (có Design references):**
```
Issue tạo CÓ Design references (`.panel`, `.kpi.warn`, `--primary`, ...)
   → agent pick → code đúng từ đầu → /verify pass lần đầu
   = 0 phút lãng phí
```

Pre-binding tại issue = agent biết components/tokens cần dùng TRƯỚC khi viết dòng code đầu tiên. Backend-only slices được phép bỏ trống section này.

### Section "Design references" nội dung như nào?

Cấu trúc 3 mục con (xem `.github/ISSUE_TEMPLATE/ready-for-agent.yml`):

```
Components reused (from docs/design/prototype.html):
  - .panel
  - .kpi.warn
  - .btn.ghost
  - .badge.b-r

Tokens used (from CONTEXT.md § Design System):
  - --primary, --danger, --muted, --line

New components/tokens needed: none
```

Nếu mục 3 không phải `none` → issue chưa `ready-for-agent`. Phải:
1. Cập nhật `docs/design/prototype.html` thêm component/token
2. Viết ADR cấp phép
3. Chạy `/grill-with-docs` để refresh `CONTEXT.md`
4. Sau đó mới label `ready-for-agent`

### Ai điền section Design references?

- **`/to-issues` skill** — khi chia PRD thành issue, AI tự điền dựa trên `CONTEXT.md` + PRD scope (theo chỉ thị trong `CLAUDE.md`).
- **Người dùng tạo issue thủ công** — form GitHub có textarea sẵn; checkbox ready-bar bắt buộc nếu UI task.
- **Triage (`/triage`)** — nếu phát hiện UI issue thiếu Design references → label `needs-info`, gắn comment yêu cầu bổ sung.

### Có check tự động không?

Có. Workflow `.github/workflows/check-issue.yml` chạy tự động khi issue được `opened`, `edited`, `labeled`, `reopened`. Nếu issue có label `ready-for-agent`:

- Workflow gọi `scripts/check-issue-completeness.sh --issue <NN>`
- Script parse body → fail nếu thiếu section hoặc thiếu sub-items
- Khi fail: bot tự comment trên issue giải thích cần sửa gì, và check status = ❌ (Maintainer thấy ngay trên issue list)

Bạn cũng có thể chạy local trước khi label `ready-for-agent`:

```powershell
pwsh ./scripts/check-issue-completeness.ps1 -Issue 42
pwsh ./scripts/check-issue-completeness.ps1                  # tất cả issue ready-for-agent đang open
```

### Có thể dùng Figma thay vì 2 file HTML không?

Hiện không. Framework yêu cầu HTML vì:
- AI agents đọc HTML từ repo trực tiếp, không cần Figma API.
- Tokens parse được bằng regex từ `:root{}`.
- Browser mở được không cần build step.

Nếu thực sự cần Figma làm source, viết ADR ghi rõ + duy trì script export Figma → `prototype.html` để framework hoạt động.
