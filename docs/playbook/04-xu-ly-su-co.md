# 04 · Xử lý sự cố

Sự cố là **không thể tránh**. Mục tiêu chương này là làm cho việc xử lý có kỷ luật, không đoán mò.

## Lưu đồ ra quyết định

```
Có lỗi → tái hiện được không?
        ├── Không → Pha 1 của /diagnose: dựng vòng lặp phản hồi
        └── Có  → Hiểu nguyên nhân chưa?
                  ├── Chưa → /diagnose (6 pha)
                  └── Rồi  → Có test bảo vệ không?
                            ├── Chưa → /tdd: viết regression test trước, rồi sửa
                            └── Rồi  → sửa trực tiếp, chạy test, commit
```

## Lỗi loại A — Reproducible bug

Có script/thao tác cố định gây lỗi → dùng `/diagnose`. Quy trình ép tuân thủ:

| Pha | Bạn KHÔNG được làm | Bạn PHẢI làm |
|---|---|---|
| 1. Reproduce | Sửa code "thử" | Viết 1 lệnh/test tái hiện |
| 2. Confirm | Giả định lỗi đúng như báo | Đọc stack trace, xác minh đúng dòng |
| 3. Hypothesize | Sửa ngay | Liệt kê 3–5 giả thuyết kiểm chứng được |
| 4. Instrument | Sửa logic | Thêm log/probe đọc state |
| 5. Fix | Sửa nhiều thứ một lúc | Sửa 1 thứ, chạy reproduce, viết regression test |
| 6. Clean up | Để log debug lại | Xoá hết log, giữ regression test |

**Quy tắc Karpathy 4 (Goal-Driven):** không sửa khi chưa có test reproduce. Có test = có tiêu chí thành công.

## Lỗi loại B — Heisenbug (lúc có lúc không)

Không tái hiện ổn định → KHÔNG sửa. Thay vào đó:

1. Thêm logging có cấu trúc (correlation id, timestamps).
2. Deploy log lên môi trường gặp lỗi.
3. Chờ bug xảy ra → đọc log → quay lại Loại A.

**Không bao giờ:** đẩy hotfix dựa trên giả thuyết chưa kiểm chứng. Karpathy 1: "Stop when confused."

## Lỗi loại C — Performance regression

```
/diagnose nhưng phase 1 = profile, không phải repro lỗi đúng/sai
```

- Pha 1: dựng benchmark có thể chạy local, đo trước/sau.
- Pha 2: confirm regression > noise (≥3 lần đo).
- Pha 3: hypothesize — N+1 query? mất index? bundle phình to? memory leak?
- Pha 4: instrument — query analyzer, flame graph, bundle analyzer.
- Pha 5: fix, đo lại, viết test giữ ngưỡng (`expect(ms).lessThan(200)`).
- Pha 6: dọn instrumentation, để lại 1 test ngưỡng.

## Khi session quá dài → `/handoff`

Context window có hạn. Trước khi cạn:

```
/handoff
```

Skill sẽ:

1. Tóm tắt vấn đề hiện tại (1 đoạn).
2. Liệt kê những gì đã thử (đã loại trừ giả thuyết nào).
3. Trạng thái hiện tại của code (file nào dirty, branch nào).
4. Câu hỏi mở (cần ai trả lời gì).
5. Bước tiếp theo đề xuất.

Output ghi vào `.scratch/handoff-YYYYMMDD-HHmm.md` (nằm trong `.gitignore`). Agent kế tiếp đọc file này = pick context cold.

## Khi mất phương hướng → `/zoom-out`

Đang sâu trong rabbit hole, không nhớ vì sao bắt đầu:

```
/zoom-out
```

AI lùi 1 bước: đọc lại issue/PRD gốc, so sánh với diff hiện tại, nói thẳng:

- "Bạn đang sửa X nhưng issue gốc yêu cầu Y."
- "Bạn đã thêm 3 file mới, không có file nào trong scope PRD."
- "Bạn lạc khỏi vertical slice — nên dừng, mở issue mới."

## Khi cần "đập đi làm lại" → /prototype

Một số bug có gốc là **thiết kế sai**. Không sửa nhiều band-aid; dùng `/prototype`:

- Branch "state/logic" → terminal app throwaway để thử lại data model.
- Branch "UI" → 3–5 variation togglable, để bạn cảm nhận trước khi commit.

Prototype output **không merge** vào main. Là nháp. Sau đó viết ADR phản ánh quyết định, rồi `/tdd` lại nghiêm chỉnh.

## Anti-patterns

| Sai | Hậu quả | Đúng |
|---|---|---|
| Sửa rồi mới viết test | Test viết để pass với code, không kiểm chứng spec | RED-first |
| Sửa nhiều file một lúc | Không biết fix nào thực sự giải quyết | 1 hypothesis, 1 fix, đo lại |
| Để lại `console.log` "tạm" | Production noise, leak info | Pha 6 của /diagnose: clean up bắt buộc |
| Merge khi /verify chưa pass | Mở cửa cho regression | /verify là gate, không phải gợi ý |
| Reopen issue cũ "tương tự" | Mất context | Issue mới, link tới cái cũ với `[[#NN]]` |
