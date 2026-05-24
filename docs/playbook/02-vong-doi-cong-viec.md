# 02 · Vòng đời công việc

Một tính năng đi từ ý tưởng đến ship qua 6 pha. Mỗi pha có một skill. **Không bỏ pha.** Không gộp pha.

> **v2 — Trọng lượng quy trình:** vòng đời đầy đủ dưới đây là **Tier 1 (Full)**, dùng cho tính năng. Việc nhỏ (hotfix, sửa typo, bump dependency) đi Tier 2/3 nhẹ hơn — xem [`06-trong-luong-quy-trinh.md`](./06-trong-luong-quy-trinh.md). Đừng ép một hotfix đi hết 8 pha.

```
[Ý tưởng] → /grill-with-docs → /to-prd → /to-issues → /triage → /tdd → /verify → [Ship]
                                                                    ▲
                                                            /diagnose (khi bug)
```

## Pha 1 — Mài ý tưởng: `/grill-with-docs`

**Tiền điều kiện (BẮT BUỘC):** `docs/design/design-doc.html` + `docs/design/prototype.html` đã tồn tại. **Đây là skill DUY NHẤT đọc 2 file HTML này** — các skill sau (`/to-prd`, `/to-issues`, `/tdd`...) sẽ chỉ đọc `CONTEXT.md` được sinh ra từ đây.

**Đầu vào:** một câu mô tả mơ hồ + 2 file design canon.

**Skill làm gì:** AI đọc design-doc.html + prototype.html → đóng vai kiến trúc sư khó tính, chất vấn giả định **trong khung từ vựng của design-doc**. Đồng thời lift vào `CONTEXT.md`:

- Domain vocabulary (entities, verbs, states, roles)
- **Design System** — bảng tokens (`--name` → hex → ý nghĩa)
- **UI Components** — inventory observed từ prototype.html

**Đầu ra:** `CONTEXT.md` đã đầy đủ — trở thành "single source" mà mọi skill phía sau đọc. 2 file HTML giữ nguyên là human-authored canon.

**Khi nào chạy lại `/grill-with-docs`:** chỉ khi bạn sửa material `prototype.html` hoặc `design-doc.html` (ví dụ: thêm component mới, thay palette). Sửa nhỏ về wording trong design-doc thường không cần re-grill.

**Khi nào ngừng grill:** khi bạn không còn câu trả lời nào bắt đầu bằng "ờm, chắc là…"

## Pha 2 — Viết PRD: `/to-prd`

**Đầu vào:** ngữ cảnh thảo luận từ Pha 1.

**Skill làm gì:** AI đọc lại toàn bộ thảo luận và xuất ra một PRD hoàn chỉnh — **không hỏi thêm câu nào**. Nếu thiếu thông tin, nó dùng giả định và ghi rõ "Assumption:" trong PRD.

**Đầu ra:** một issue trên GitHub (label `needs-triage` hoặc `ready-for-agent`) chứa:

- Problem statement
- Success criteria (verifiable!)
- Out of scope
- Open questions
- Acceptance tests đề xuất

## Pha 3 — Chia việc: `/to-issues`

**Đầu vào:** issue PRD từ Pha 2.

**Skill làm gì:** chia PRD thành các issue nhỏ theo **vertical slices** — mỗi issue mang giá trị end-to-end (vd: "user có thể đăng nhập"), KHÔNG cắt ngang ("tạo schema", "viết API", "viết form").

**Đầu ra:** chuỗi issue được link tới PRD parent. Mỗi issue đủ context để một agent AFK pick lên (label `ready-for-agent`).

**Frontend issue convention (BẮT BUỘC):** với mọi slice chạm UI (HTML/CSS/JSX/TSX/Vue/Svelte/Astro), issue PHẢI có section **Design references** với 3 mục con:

1. **Components reused** — list selectors/classes có sẵn trong `prototype.html` (vd: `.panel`, `.kpi.warn`, `.btn.ghost`).
2. **Tokens used** — list CSS variables từ `CONTEXT.md` § Design System (vd: `--primary`, `--danger`).
3. **New components/tokens needed** — thường là `none`. Nếu có → issue KHÔNG `ready-for-agent` cho đến khi `prototype.html` được mở rộng + ADR cấp phép đã merge.

Đây là **pre-binding tại issue** — agent biết chính xác components/tokens nào dùng trước khi viết dòng code đầu. Cắt vòng "code → /verify fail → quay lại" thường tốn 30-60 phút mỗi lần.

**Nguyên tắc tracer bullet:** issue đầu tiên là phiên bản chạy được "tới nóc" — tệ nhưng end-to-end. Issue sau lấp đầy.

## Pha 4 — Triage: `/triage`

**Đầu vào:** inbox issue không gắn nhãn.

**Skill làm gì:** chạy state machine để gắn 1 trong 5 labels (`needs-triage`/`needs-info`/`ready-for-agent`/`ready-for-human`/`wontfix`) dựa trên độ chín và độ thuộc-AI của issue.

**Đầu ra:** issue có label rõ ràng, có thể pick lên ngay.

## Pha 5 — Triển khai: `/tdd`

**Với mọi tác vụ frontend:** AI đọc `CONTEXT.md` (section "Design System" + "UI Components") để biết tokens/components nào có sẵn. **AI không đọc lại `prototype.html`** — CONTEXT.md là single source ở pha này.

Nếu cần màu/component mới → cập nhật `prototype.html` + viết ADR + chạy lại `/grill-with-docs` để refresh CONTEXT.md → rồi mới code. Script `check-design-conformance.*` enforce machine-level ở pre-commit/CI (đọc trực tiếp `prototype.html`, không qua AI).

**Đầu vào:** một issue `ready-for-agent` hoặc `ready-for-human`.

**Skill làm gì:** ép tuân thủ vòng lặp **Red → Green → Refactor**:

1. **RED** — viết một test thất bại với expectation rõ ràng. Chạy test, xác nhận thất bại với lý do đúng.
2. **GREEN** — viết mã **tối thiểu** để test pass. Không viết thêm. Commit.
3. **REFACTOR** — cải thiện cấu trúc, giữ test xanh. Commit riêng.

**Không được:** viết tất cả test trước, viết mã trước test, skip test thất bại với `.skip`/`xfail`, gộp Red+Green+Refactor vào một commit.

## Pha 5b — Khi bug: `/diagnose`

**Khi nào dùng:** sản phẩm chạy, có lỗi, nhưng nguyên nhân chưa rõ.

**6 pha khoa học:**

1. **Reproduce** — viết script/test tái hiện lỗi nhất quán.
2. **Confirm** — xác nhận lỗi xảy ra đúng như mô tả, không phải triệu chứng khác.
3. **Hypothesize** — liệt kê 3–5 giả thuyết **kiểm chứng được**, ƯU TIÊN trước khi sửa.
4. **Instrument** — thêm log/probe để kiểm tra giả thuyết. KHÔNG sửa code thật.
5. **Fix + regress** — khi giả thuyết được xác nhận, sửa, chạy test reproduce, viết regression test.
6. **Clean up** — xoá log debug, xoá script reproduce nếu không reusable.

## Pha 6 — Kiểm duyệt: `/verify`

**Đầu vào:** branch đã sẵn sàng commit/PR.

**Checklist (~30 giây):**

- [ ] Scope: diff khớp PRD/issue gốc, không thừa
- [ ] Không còn `TODO`/`FIXME`/`console.log`/`debugger` mới
- [ ] Mọi hàm mới có ít nhất 1 test
- [ ] `CONTEXT.md` cập nhật nếu có thuật ngữ mới
- [ ] ADR mới nếu thay đổi cấu trúc
- [ ] **Design conformance pass**: `scripts/check-design-conformance.*` báo 0 violation. Component mới đã được mở rộng vào `prototype.html` trước.
- [ ] Pre-commit hook pass
- [ ] CI `verify.yml` pass local nếu reproducible

**Nếu thiếu bất kỳ mục nào → KHÔNG commit, quay lại pha tương ứng.**

### Pha 6b — Review độc lập: `/review` (v2)

`/verify` là người viết code tự kiểm. `/review` là **người khác** kiểm — review đối kháng, **chạy ở context mới** (session khác hoặc sub-agent sạch context) để không thừa hưởng điểm mù của người code. Một thay đổi Tier 1 cần **cả hai**: `/verify` rồi `/review`. Không cái nào thay cái nào.

## Pha 7 — (Định kỳ) `/improve-codebase-architecture`

Chạy mỗi vài ngày hoặc sau khi merge 5–10 PR. Skill phân tích repo, tìm các module "nông" (giao diện phức tạp che giấu logic đơn giản — và ngược lại, giao diện đơn giản nhưng logic rò rỉ), đề xuất "deepening" — gom logic vào sau interface đơn giản hơn.

**Đầu ra:** báo cáo HTML có diagram Mermaid + đề xuất ADR.

## Pha 8 — Kết phiên: `/handoff` hoặc `/zoom-out`

Khi context window đầy hoặc bạn cần chuyển sang agent khác:

- `/handoff` — viết một handoff document để agent tiếp theo pick context cold.
- `/zoom-out` — tóm tắt session ở mức cao, dùng để cập nhật issue parent hoặc PRD.

## Anti-patterns cần tránh

| Sai | Đúng |
|---|---|
| Bắt đầu `/tdd` mà không có PRD | Luôn /to-prd trước, kể cả việc 30 phút |
| Skip `/grill-with-docs` cho việc "nhỏ" | Việc nhỏ vẫn cần thuật ngữ đúng — 5 phút grill > 5 giờ refactor sau |
| Gộp Red + Green commit | Tách. Commit RED riêng giúp ai cũng đọc được "test mới fail vì lý do gì" |
| `/diagnose` bỏ pha Hypothesize | Đoán mò trở lại — đây là pha quan trọng nhất |
| `/verify` "chắc ok rồi, skip" | Verify chính là phòng tuyến cuối, là lý do framework này tồn tại |
