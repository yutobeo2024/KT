# PRD-0001: P2P Webapp — Phase 1

**Project:** P2P Webapp — BVYDS (Công ty CP Bệnh viện Y Dược Sài Gòn)
**Tier:** Full ([Process weight](../playbook/06-trong-luong-quy-trinh.md))
**Date:** 2026-05-24
**Status:** Ready for issue slicing (`ready-for-agent` when published to GitHub Issues)
**References:** [CONTEXT.md](../../CONTEXT.md) · ADR-0009..0014 · [design-doc.html](../design/design-doc.html) · [prototype.html](../design/prototype.html)

---

## Problem Statement

Phòng khám đa khoa CP Bệnh viện Y Dược Sài Gòn (100 nhân sự, 4 kế toán, 1 KTT, 1 GĐ, 1 CFO) đang chạy quy trình thu mua + thanh toán **qua Zalo / email / Excel**. Hậu quả nhìn từ phía người dùng:

- **Trưởng khoa / bác sĩ:** không biết PR mình đề xuất đang ở cấp nào, có ai duyệt chưa, sắp được mua chưa.
- **Kế toán trưởng:** mỗi ngày phải đọc Zalo + email + file Excel để biết phải duyệt gì, không có view tập trung "chờ tôi duyệt". Không có cơ chế chống **trùng lặp invoice / trùng lặp đề nghị thanh toán / trùng lặp chi** — đã từng có rủi ro chi 2 lần cho cùng 1 hoá đơn.
- **Giám đốc:** không thấy được commitment chi đang chờ duyệt, không có alert khi có thay đổi nhạy cảm (vd NCC sửa số tài khoản nhận tiền — fraud vector kinh điển trong AP).
- **Kế toán thanh toán + thủ quỹ:** chi tiền dựa vào ghi chép tay, không có 3-way match (PO ↔ nhập kho ↔ hoá đơn), dễ chi sai số hoặc sai NCC.
- **CFO:** không có audit trail thật để review hàng tháng, không biết bao nhiêu tiền đang nằm ở "tạm ứng cho NCC" mà chưa reconcile với invoice.

Hệ thống MISA SME hiện tại làm tốt vai trò sổ cái pháp lý, BCTC, hoá đơn điện tử — **không phải vấn đề**. Hệ thống HIS quản bệnh nhân + viện phí + tồn kho clinical — **không phải vấn đề**. Vấn đề là **không có gì** ở giữa: workflow + control + visibility cho quy trình thu mua đến thanh toán.

## Solution

Một webapp **workflow + visibility layer** chạy song song MISA SME và HIS, **không thay thế** chúng. Phase 1 phủ trọn vòng tròn **Procurement-to-Pay (P2P)** cho 4 category: vật tư y tế tiêu hao, hoá chất / sinh phẩm xét nghiệm, văn phòng phẩm, dịch vụ outsource.

Từ góc nhìn người dùng, sau khi rollout:

- **Trưởng khoa** mở app thấy đúng những PR chờ mình duyệt + status từng PR đã đề xuất.
- **KTT** mở app có 1 view duy nhất với tất cả PR/PayReq chờ duyệt + exception cần override + cảnh báo critical.
- **GĐ** nhận email ngay khi có STK change / override > 5tr / PR chia nhỏ nghi vấn; còn lại duyệt batch trên dashboard.
- **Kế toán thanh toán** nhập hoá đơn NCC — app tự cảnh báo nếu file/số HĐ trùng; chạy 3-way match tự động; tạo đề nghị thanh toán; chi qua internet banking với QR scan để loại typo STK.
- **Thủ quỹ** quản quỹ tiền mặt AP (≤ 5tr/giao dịch) riêng biệt với quỹ thu của lễ tân; daily count với biên bản 2 chữ ký.
- **CFO** có read-only dashboard với Possible Duplicates, Exception Override Log, Vendor Master Change Log, AP Aging, Spend Analysis, Outstanding Advances; search audit log tự do.

Sau Phase 1, **mọi giao dịch P2P** chạy qua app — Zalo cấm dùng cho mua sắm (vẫn dùng cho chat thường). Bút toán chi NCC export weekly CSV cho KTT import vào MISA SME — MISA tiếp tục là sổ cái pháp lý.

---

## User Stories

### Initiator (trưởng khoa, hành chính, kỹ thuật)

1. As an Initiator, I want to create a **PurchaseRequisition** (PR) with multiple items, category, expected vendor, and required-by date, so that I can request procurement formally instead of through Zalo.
2. As an Initiator, I want to attach vendor quotations (PDF/ảnh) to my PR, so that approvers have evidence to evaluate.
3. As an Initiator, I want to save a PR as draft before submitting, so that I can complete it incrementally without losing work.
4. As an Initiator, I want to see all my PRs with their current approval stage, so that I know whether to follow up or wait.
5. As an Initiator, I want to receive notification when my PR is approved, rejected, or info-requested, so that I can act promptly.
6. As an Initiator, I want to supply additional information when an approver requests it, so that the PR can resume the approval chain without restarting.
7. As an Initiator, I want to request a new vendor be added to the master if my preferred one isn't there, so that I'm not blocked by vendor admin lag.

### Department Head (Trưởng khoa) — also Initiator capability

8. As a Department Head, I want a list view showing only PRs from my department waiting for my approval, sorted oldest-first, so that I can clear my queue efficiently.
9. As a Department Head, I want to approve, reject, or request more info on a PR with an optional comment, so that I can communicate my decision.
10. As a Department Head, I want to see my department's spend trend, so that I can flag unusual activity.

### Chief Accountant (KTT)

11. As a KTT, I want a single dashboard showing pending PR + PayReq + exceptions + recent vendor master changes, so that I have one daily landing place.
12. As a KTT, I want to approve/reject PR and PayReq at level 2 in the chain, so that I'm the budget control gate before GĐ.
13. As a KTT, I want to override a 3-way match mismatch with a required reason and evidence attachment, so that legitimate edge cases (price renegotiation, rounding, partial supply) don't block legitimate payments.
14. As a KTT, I want overrides > 5tr to require GĐ co-sign, so that high-value exceptions get extra scrutiny.
15. As a KTT, I want to create a new Vendor (as maker) and submit to GĐ for checker approval, so that vendor master has 2-eyes control.
16. As a KTT, I want to intake VendorInvoices and have the system auto-warn me about possible duplicates (file hash, similar invoice number, overpay sum), so that I catch errors before they become payments.
17. As a KTT, I want to generate weekly CSV exports for MISA (Vendor changes + Payment vouchers), so that I can import into MISA SME without manual re-keying.
18. As a KTT, I want a daily email digest at 7am with pending approvals and yesterday's alerts, so that I start the day with full context.

### General Director (GĐ)

19. As a GĐ, I want final approval on every PR and every PayReq, so that I have visibility into all commitments and outflows.
20. As a GĐ, I want a batch-approval UI so I can clear multiple items in one sitting, so that approval doesn't become a daily bottleneck.
21. As a GĐ, I want immediate email alerts (not digest) when a STK change, override > 5tr, or PR-split-risk happens, so that I can intervene before damage.
22. As a GĐ, I want to co-sign overrides > 5tr with my own note, so that there's a clear audit trail of dual authorization.
23. As a GĐ, I want to release a STK-change hold by co-signing with KTT, so that legitimate vendor account updates can flow through without permanent block.
24. As a GĐ, I want to approve vendor maker submissions (as checker) including STK changes, so that vendor master changes have 2-eyes control.
25. As a GĐ, I want to approve 2FA reset requests from sensitive-role users, so that account recovery isn't a backdoor for impersonation.

### Warehouse Keeper (Thủ kho — VTYT, hoá chất, VPP)

26. As a Warehouse Keeper, I want a list of POs awaiting goods receipt, so that I know what to expect from vendors.
27. As a Warehouse Keeper, I want to record a **GoodsReceipt** event with quantity received, signed delivery note attachment, and optional photo, so that the procurement loop closes.
28. As a Warehouse Keeper, I want to mark partial receipts when vendor delivers less than ordered, so that the remainder stays open for later receipt or cancellation.
29. As a Warehouse Keeper, I want the system to BLOCK any attempt to record qty received > qty ordered, so that I don't silently accept over-delivery that could mask fraud.
30. As a Warehouse Keeper, I want to reject a delivery (return to vendor) with reason and evidence, so that defective shipments don't enter the books.

### Service Confirmer (người sử dụng dịch vụ — trưởng khoa, hành chính, kỹ thuật)

31. As a Service Confirmer, I want to see services awaiting my confirmation (vd: vệ sinh tháng, XN gửi ngoài), so that I know what to verify.
32. As a Service Confirmer, I want to record a **ServiceConfirmation** with result (đạt / đạt có vấn đề nhỏ / không đạt / từ chối thanh toán), description, and optional evidence, so that payment authorization has the right authority.
33. As a Service Confirmer, I want the system to ensure I cannot be the same person as the Payment Accountant for this PR, so that SoD between service receipt and payment is enforced.

### Payment Accountant (Kế toán thanh toán — chỉ định 1 trong 4 KT)

34. As a Payment Accountant, I want to intake a VendorInvoice with vendor, invoice number, Tổng cục Thuế code, date, amount breakdown (subtotal/VAT/total), and PDF attachment, so that AP can flow.
35. As a Payment Accountant, I want the system to immediately warn me if the uploaded PDF has the same SHA256 hash as a previously-intaken invoice, so that I catch accidental re-scans.
36. As a Payment Accountant, I want the system to warn me if vendor + invoice number is similar (Levenshtein ≤ 2) to one in last 60 days, so that I catch fuzzy duplicates.
37. As a Payment Accountant, I want 3-way match (PO ↔ GR/SC ↔ Invoice) to run automatically once inputs are available, so that I don't manually compare line by line.
38. As a Payment Accountant, I want to create a PaymentRequest (PayReq) linking 1+ VendorInvoices, with method (VCB / Eximbank / cash), so that I can propose payment.
39. As a Payment Accountant, I want partial payments allowed (sum ≤ invoice total enforced), so that staged payments per contract are possible without overpay risk.
40. As a Payment Accountant, I want overpay attempts to be BLOCKED (override needs KTT + GĐ co-sign), so that I cannot mistakenly chi quá invoice total.
41. As a Payment Accountant, I want to see the Payment Queue sorted by due date with each item's method (bank/cash) and status (ready/STK-hold), so that I work through them in priority order.
42. As a Payment Accountant, I want a QR code on the payment slip encoding STK + amount, so that I scan it into my bank app instead of typing (no typo, no malicious tampering).
43. As a Payment Accountant, I want to mark a payment "đã chi" with bank transaction reference + screenshot upload (mandatory), so that there's evidence of execution.
44. As a Payment Accountant, I want the system to enforce that I cannot "đã chi" a PayReq that doesn't exist or is already paid (DB unique constraint), so that duplicate chi is impossible.
45. As a Payment Accountant, I want to create a **VendorAdvance** (tạm ứng NCC) when a vendor requires payment before invoice, with PO/contract reference + reason + expected reconcile date, so that I can record the advance separately from regular payment.
46. As a Payment Accountant, I want to reconcile a VendorAdvance against a later VendorInvoice (offset amount), so that the books show the advance was applied not double-paid.

### Cashier (Thủ quỹ — riêng người, ≠ Payment Accountant)

47. As a Cashier, I want to top up the Cash Fund (Quỹ TM AP) from a bank account with bank transaction reference + screenshot, so that cash on hand is auditable.
48. As a Cashier, I want to record cash payments to vendors ≤ 5,000,000đ/giao dịch with 2-signature voucher (mình + vendor representative), so that high-risk physical-cash flow has dual control.
49. As a Cashier, I want the system to BLOCK any attempt to chi cash > 5,000,000đ, so that fraud-vulnerable large cash payments are forced to bank transfer.
50. As a Cashier, I want to perform daily cash count with a witness (the Payment Accountant or another role), record the actual balance, and upload signed minutes, so that any shortage/excess is caught within 24h.
51. As a Cashier, I want a discrepancy in daily count to escalate to CFO automatically, so that anomalies are not silently absorbed.

### CFO (read-only audit)

52. As a CFO, I want a Possible Duplicates Dashboard showing live: file-hash matches, near-similar invoice numbers, blocked overpay attempts, recent overrides, so that I can spot anomalies in near real-time.
53. As a CFO, I want an Exception Override Log of every 3-way match override + duplicate-warning override with the reason text and evidence, so that my monthly review is concrete.
54. As a CFO, I want a Vendor Master Change Log focused on STK changes, so that I can review the highest-risk vendor mutations specifically.
55. As a CFO, I want an AP Aging report (0–30 / 31–60 / 61–90 / 90+ days) with Excel export, so that I track collection-side health.
56. As a CFO, I want a Spend Analysis report grouped by category × vendor × department × month, so that I detect unusual concentration or growth.
57. As a CFO, I want an Outstanding Advances report flagging advances > 30 days unreconciled, so that I chase down unresolved tạm ứng.
58. As a CFO, I want to search the audit log freely by user / action type / entity / date range with detail view (before/after diff, IP, user agent), so that I can investigate any specific incident.
59. As a CFO, I want all reports exportable to Excel (.xlsx), so that I can analyze further or share with auditors.

### System / All Users

60. As any User, I want to log in with email + password; if I am a sensitive role (KTT/GĐ/Payment Accountant/Vendor Admin) I must also enter a 2FA TOTP code, so that account takeover requires more than a stolen password.
61. As any User, I want my session to expire after 30 minutes idle and lock me out after 5 failed login attempts in 15 minutes, so that abandoned sessions and brute-force are mitigated.
62. As any User, I want to receive in-app + email notifications relevant to my role and pending actions, with reasonable debounce (5 min) to avoid spam, so that I'm informed without being overwhelmed.
63. As any User, I want to upload attachments (PDF / image) to entities I work with, with the file stored in versioned cloud storage (Cloudflare R2) so it can't be silently deleted, so that audit evidence is permanent.
64. As any User, I want list views with search + filter (by status / vendor / date range / category), so that I can find what I need.
65. As any User, I want every action I take to be logged immutably (who/what/when/IP/before-after) with 10-year retention, so that the legal accounting record is preserved per Luật Kế toán điều 41.

### Anti-fraud cross-cutting

66. As the System, I enforce that the same person cannot be both maker and checker on a Vendor record (or any entity with maker/checker), so that vendor master changes always have dual authority.
67. As the System, I enforce that the Payment Accountant ≠ the approver of a PayReq ≠ the Cashier executing cash payment, so that Segregation of Duties is structural not just policy.
68. As the System, I trigger a 30-day payment hold on every PayReq for a Vendor whose STK was changed in the last 30 days; release requires KTT + GĐ co-sign, so that STK-swap fraud has a guaranteed delay window for detection.
69. As the System, I run a background detector (cron 5min) scanning for duplicate patterns that may have escaped UI validation (race conditions, manual DB fixes, restored backups), and email CFO immediately on detection, so that no single defense layer is the only line.
70. As the System, I flag a PR as "anti-split-risk" when the same Initiator + Vendor + Category has ≥ 2 PR in 7 days, so that PR-splitting to bypass approval (a known consequence of no-threshold chain) is detected.
71. As the System, I block any PaymentExecution if its PayReq is already executed (DB unique constraint on payment_request_id), if its bank_txn_ref is reused (DB unique on (bank_account, bank_txn_ref)), or if optimistic lock detects a double-click within 5s, so that D3 duplicate execution is impossible.

### MISA SME export

72. As a KTT, I want to download a weekly Excel file containing all Vendor master changes (new + edited) since last export, formatted to MISA SME's "Nhập từ Excel" template, so that I can import in one click without manual re-entry.
73. As a KTT, I want a weekly Excel file containing all Payment Vouchers chi in that week with MISA cost-center codes (642x/627x) and vendor codes, so that AP entries flow into MISA correctly.
74. As a KTT, I want to mark an exported file "đã import vào MISA" so that subsequent exports start from the right cutoff, so that I don't accidentally re-export the same period.

---

## Implementation Decisions

### Architecture overview

Layered architecture với 3 lớp:

```
┌──────────────────────────────────────────────────────┐
│ Presentation (Next.js App Router pages + RSC + UI)   │ ← shallow, mostly binding
├──────────────────────────────────────────────────────┤
│ Application services (orchestrate domain + infra)    │ ← A1–A8
├──────────────────────────────────────────────────────┤
│ Domain modules (pure logic, deep, testable)          │ ← D1–D6
│ Infrastructure adapters (DB, R2, Resend, MISA fmt)   │ ← I1–I4
└──────────────────────────────────────────────────────┘
```

**Lý do tách application/domain rõ:** Anti-fraud rules (3-way match tolerance, anti-duplicate algorithms, STK hold logic, advance reconciliation) là **business correctness critical** — phải test bằng unit tests pure, không phụ thuộc DB/network. Khi audit kế toán hỏi "chứng minh tolerance 2% trong 3-way match đúng" → chỉ ra file unit test ThreeWayMatchEngine + đọc 50 dòng là đủ.

### Module catalog

#### Deep domain modules (D1–D6) — pure logic

**D1 ApprovalEngine**

Encapsulates approval state machine cho mọi approvable entity (`PurchaseRequisition`, `PaymentRequest`, `VendorAdvance`, `VendorChange`).

Interface (conceptual):

```
ApprovalEngine.transition({
  entityKind: 'pr' | 'payreq' | 'advance' | 'vendor_change',
  currentState: state,
  actorRole: role,
  action: 'approve' | 'reject' | 'request_info'
}) → {
  nextState: state,
  sideEffects: [
    { kind: 'notify', recipient: ..., event: ... },
    { kind: 'audit_log', payload: ... },
    { kind: 'trigger_workflow', name: 'generate_po' | 'mark_ready_to_pay' | ... }
  ]
}
```

State machine for PR (encoded as data, not code) — derived from CONTEXT.md § States:

```
draft           → submitted, cancelled
pending_dept_head → pending_ktt, rejected, info_requested
pending_ktt       → pending_gd, rejected, info_requested
pending_gd        → approved, rejected, info_requested
approved          → po_generated
info_requested    → (back to draft → re-enter chain at last approval level)
```

Same shape for PaymentRequest, VendorAdvance, VendorChange — only initial state + role-to-level mapping differs. Configuration-driven, not duplicated logic.

**Role-to-level guard:**

```
isAuthorizedFor(actorRole, currentState) :=
  (state === pending_dept_head && role === dept_head)
  ∨ (state === pending_ktt && role === chief_accountant)
  ∨ (state === pending_gd && role === general_director)
```

**D2 ThreeWayMatchEngine**

Pure function. Inputs: `PurchaseOrder`, `GoodsReceipt[]` OR `ServiceConfirmation`, `VendorInvoice`. Output: `MatchResult`.

Algorithm (from prototype design, ADR-0013, CONTEXT.md):

```
match(po, gr_or_sc, invoice):
  mismatches = []
  for each line:
    if invoice.qty != po.qty:       mismatches += {field: 'qty', diff}
    if invoice.unit_price != po.unit_price: mismatches += {field: 'unit_price', diff}
  amount_diff = abs(invoice.amount_total - po.amount_total)
  tolerance = max(po.amount_total * 0.02, 50000)  // VND
  if amount_diff > tolerance:       mismatches += {field: 'amount', diff}
  if invoice.vat != round(invoice.subtotal * vat_rate): mismatches += {field: 'vat'}
  for each gr in gr_list:
    if gr.qty_received > po.qty:    mismatches += {field: 'over_delivery', HARD_BLOCK}

  total_received = sum(gr.qty_received)
  if total_received < po.qty: status = 'partial' (allowed, not mismatch)

  if any HARD_BLOCK: result = blocked
  elif any mismatch: result = mismatched(mismatches, requires_override_level = ktt if amount_diff <= 5_000_000 else ktt_plus_gd)
  else: result = matched
```

For ServiceConfirmation (no qty): skip qty/unit_price checks, require SC.result ∈ {'đạt', 'đạt có vấn đề'} for matched. SC.result === 'không đạt' or 'từ chối thanh toán' → mismatch with requires_override_level = ktt.

**D3 AntiDuplicateDetector** — Layer 2 only (Layer 1 is DB constraints, Layer 3 is a separate cron job)

```
checkVendorInvoice(incoming):
  warnings = []
  // file hash check
  if VendorInvoice exists where file_hash === incoming.file_hash:
    warnings += {kind: 'file_hash_match', candidate}
  // fuzzy invoice number
  similar = VendorInvoice where vendor_id === incoming.vendor_id
    and levenshtein(invoice_number, incoming.invoice_number) <= 2
    and invoice_date within 60 days
  if similar exists:
    warnings += {kind: 'similar_number', candidates: similar}
  return: clean | soft_warn(warnings)
```

```
checkPaymentRequest(incoming):
  for each invoice_link in incoming.invoice_links:
    already_paid = sum(PaymentExecution.amount where payment_request.invoice_link contains invoice_id and status = paid)
    already_pending = sum(PaymentRequest.amount where invoice_link contains invoice_id and status in active_states)
    if already_paid + already_pending + incoming.amount_for_this_invoice > invoice.total:
      return: hard_block({kind: 'overpay', invoice_id, overpay_amount})
  return: clean
```

Layer 3 (background cron) is a separate scheduled job, not part of D3 interface. Runs every 5 min, scans for inconsistencies created by race conditions / restored backups, emits CFO alert.

**D4 AdvanceReconciler**

```
reconcile(advance, target_invoice, amount_to_apply):
  if amount_to_apply > advance.outstanding_amount:
    return: error(insufficient_advance)
  // overpay check via D3
  if D3.checkOverpay(target_invoice, amount_to_apply):
    return: error(would_overpay)
  return: {
    reconciliation_record: { advance_id, invoice_id, amount: amount_to_apply, reconciled_at },
    advance_new_state: outstanding_amount > amount → 'reconciled_partial' else 'reconciled_full',
    invoice_payment_delta: amount_to_apply
  }
```

**D5 STKHoldEvaluator**

```
evaluate(vendor, proposed_payment_date):
  last_stk_change = AuditLog query: action = STK_CHANGE for vendor, latest
  if last_stk_change is null:
    return: { is_held: false }
  hold_until = last_stk_change.timestamp + 30 days
  if proposed_payment_date < hold_until:
    return: { is_held: true, hold_until, requires_cosign: [ktt, gd] }
  return: { is_held: false }
```

**D6 MoneyVAT calculator**

Pure math primitives, all amounts as `bigint` (VND, integer — no floats):

```
lineTotal(qty, unit_price): bigint
vatAmount(subtotal, vat_rate): bigint   // rounded to nearest đồng
invoiceTotal(subtotal, vat_amount): bigint
withinTolerance(actual, expected, percent, absolute): boolean
  := abs(actual - expected) <= max(expected * percent, absolute)
sumValidationLE(parts: bigint[], cap: bigint): boolean
```

**Why bigint:** float arithmetic in money is well-known footgun (0.1 + 0.2 ≠ 0.3). VND is integer-denominated (no centavos). Use bigint everywhere, format to display at presentation layer only.

#### Infrastructure adapters (I1–I4)

**I1 AuditLogger**

```
log({
  actor: user_id,
  action: enum (CREATE_PR, APPROVE_PR, REJECT_PR, STK_CHANGE, OVERRIDE_MISMATCH, ...),
  entity_kind: 'vendor' | 'pr' | 'invoice' | ...,
  entity_id: id,
  before: jsonb | null,
  after: jsonb | null,
  ip: string,
  user_agent: string
})
```

Append-only table in dedicated `audit` schema. No UPDATE/DELETE permission granted. Indexed on (actor, action, entity_kind, entity_id, timestamp). Background job indexes JSONB for full-text search.

**I2 NotificationDispatcher**

```
dispatch({
  recipient: user_id,
  event_type: enum,
  payload: jsonb,
  severity: 'info' | 'critical'
})
```

Routes to channels per user preferences + severity:
- `critical` always emails immediately + in-app
- `info` debounced 5min, queued, sent as digest if email

In-app uses web push + badge. Email via Resend with sender `webapp@bvyduocsg.vn` (requires domain DNS setup — prerequisite task).

**I3 DocumentStorage**

```
upload(bytes, mime, owner_entity_kind, owner_entity_id): { handle, sha256, url }
signedUrl(handle, ttl_minutes): url
hash(handle): sha256
```

Cloudflare R2 with versioned bucket + immutable retention policy. Files keyed by `{entity_kind}/{entity_id}/{handle}`. SHA256 returned at upload time, stored on entity for duplicate detection by D3.

**I4 MISAExcelExporter**

```
exportVendorChanges(date_from, date_to): xlsx_bytes
exportPaymentVouchers(date_from, date_to): xlsx_bytes
```

Format matches MISA SME "Nhập từ Excel" templates (column order, header text exact match). KTT's discovery task confirms exact column spec.

After export, system marks records as `exported_in_batch: {batch_id, exported_at}` to support resume.

#### Application services (A1–A8) — orchestrators

**A1 PRWorkflowService** — `createPR`, `submitPR`, `approvePR`, `rejectPR`, `requestInfoPR`, `cancelPR`, `autoGeneratePOOnFinalApproval`. Delegates approval transitions to D1. On state `approved`, triggers `PurchaseOrderGenerator` (sends email via I2, stores PDF via I3).

**A2 InvoiceIntakeService** — `intakeVendorInvoice(payload, file)`. Pipeline: upload file via I3 → compute hash → run D3 layer-2 checks → if `soft_warn` show user → on confirm/override, persist. Once persisted + linked PO + GR/SC available → trigger D2 ThreeWayMatchEngine → set Invoice state to `matched` / `mismatched`. Override flow: only KTT/GĐ can call `overrideMismatch(invoice_id, reason, evidence)`.

**A3 PaymentWorkflowService** — `createPayReq`, with D3 overpay check; `approvePayReq` via D1; `executePayment` with D5 STKHold check; `markPaid(bank_txn_ref, screenshot)`. Optimistic lock on mark-paid (version field). UNIQUE constraint on `payment_request_id` in PaymentExecution table enforces D3 (no override).

**A4 VendorAdminService** — `createVendor` (maker), `confirmVendor` (checker, requires different user from maker), `updateVendor` (maker→checker if changing STK; less critical fields skip checker). On STK change, trigger I1 audit + I2 critical email + start 30-day hold tracked by D5.

**A5 AdvanceWorkflowService** — `createAdvance` via D1 approval; `executeAdvance` like payment; `reconcileAdvance(advance_id, invoice_id, amount)` via D4. Background job: query advances `outstanding > 30 days`, send digest to CFO.

**A6 CashFundService** — `topUp(amount, bank_account, txn_ref, screenshot)`, `cashPayment(payreq_id, amount, witness_signature)` — enforces ≤ 5,000,000đ. `dailyCount(actual_balance, witness, minutes_attachment)` — compares to system balance, escalates to CFO if discrepancy.

**A7 AuthService** — Login: email/password (Auth.js) → if user role ∈ sensitive_roles, prompt 2FA TOTP. Backup codes (10 single-use). RBAC middleware on every route. Session 30min idle timeout. Lockout 5 fails / 15 min. 2FA reset = GĐ approval workflow (uses D1).

**A8 ReportingService** — Generates 6 reports as `xlsx_bytes`. Each report is a SQL query + format + I3-style file output. Pure presentation of data already in DB.

#### Schema (key entities & critical constraints)

Conceptual schema — exact column names TBD during implementation. **Key constraints that enforce business rules:**

```
table vendor (
  id ulid pk,
  code text unique,             -- shared key with MISA
  legal_name text,
  tax_code text,
  status enum ('pending_checker', 'active', 'suspended'),
  ...
  unique (tax_code) where status = 'active',  -- prevent fake vendor with duplicate MST
)

table vendor_bank_account (
  vendor_id fk,
  stk text,
  bank_code text,
  account_holder_name text,
  effective_from timestamptz,
  ...
)

table vendor_stk_change (
  vendor_id fk,
  changed_at timestamptz,
  changed_by user fk,
  old_stk text, new_stk text,
  approved_by_checker user fk,  -- co-sign required
  evidence_file_handle text,
  ...
)
  -- index on vendor_id, changed_at desc for D5 STKHoldEvaluator

table vendor_invoice (
  id ulid pk,
  vendor_id fk,
  invoice_number text,
  e_invoice_code text,          -- Tổng cục Thuế mã CQT, when available
  invoice_date date,
  total bigint,                 -- VND integer
  vat bigint,
  file_handle text,
  file_sha256 text,
  status enum,
  unique (vendor_id, invoice_number, year),
  unique (e_invoice_code) where e_invoice_code is not null,
  index (file_sha256)           -- for D3 duplicate detection
)

table payment_request (
  id ulid pk,
  vendor_id fk,
  amount bigint,
  method enum ('vcb_transfer', 'eximbank_transfer', 'cash'),
  state enum,
  ...
)

table payment_request_invoice_link (   -- many-to-many: 1 PayReq → N invoices, 1 invoice → N PayReqs (partial)
  payment_request_id fk,
  vendor_invoice_id fk,
  amount_for_this_invoice bigint,
  primary key (payment_request_id, vendor_invoice_id)
)

table payment_execution (
  id ulid pk,
  payment_request_id fk unique,    -- enforces D3: 1 PayReq = 1 chi forever
  bank_txn_ref text,
  bank_account_id fk,
  amount bigint,
  executed_at timestamptz,
  executed_by user fk,
  screenshot_handle text not null,
  unique (bank_account_id, bank_txn_ref)  -- bank ref cannot be reused
)

table vendor_advance (
  id ulid pk,
  vendor_id fk,
  amount bigint,
  outstanding_amount bigint,
  reference_kind enum, reference_id text,
  state enum,
  expected_reconcile_by date,
  ...
)

table vendor_advance_reconciliation (
  vendor_advance_id fk,
  vendor_invoice_id fk,
  amount bigint,
  reconciled_at timestamptz,
  primary key (vendor_advance_id, vendor_invoice_id)
)

table audit_log (
  id ulid pk,
  actor user fk,
  action text,
  entity_kind text, entity_id text,
  before jsonb, after jsonb,
  ip text, user_agent text,
  created_at timestamptz default now()
)
  -- Append-only: revoke UPDATE, DELETE for app role
```

#### Notification taxonomy

| event_type | severity | recipient(s) | channel |
|---|---|---|---|
| PR_PENDING_APPROVAL | info | current chain approver | in-app + email (5min debounce) |
| PR_APPROVED | info | initiator | in-app + email |
| PR_REJECTED | info | initiator | in-app + email |
| OVERRIDE_OVER_5TR_NEEDS_COSIGN | critical | GĐ | email immediately |
| STK_CHANGE | critical | GĐ + CFO | email immediately + in-app |
| PR_SPLIT_RISK | critical | KTT + CFO | email immediately + in-app |
| DUPLICATE_DETECTED_BACKGROUND | critical | CFO | email immediately |
| CASH_DAILY_COUNT_DISCREPANCY | critical | CFO + GĐ | email immediately |
| ADVANCE_OVERDUE_30D | info | CFO | digest |
| DAILY_DIGEST | info | KTT + GĐ | email 7am daily |

#### Approval chain — wire format

State enum + transitions encoded as data table (`approval_state_machine` config table), not code. Lets us tweak chain without redeploy (and is the seam for Phase 5+ multi-tenant per-tenant chains, per ADR-0010).

#### Auth + 2FA

- Auth.js (NextAuth successor) with email/password adapter + Postgres
- TOTP via `otpauth` library, QR via `qrcode` library
- Sensitive roles list in DB (`user_roles.requires_2fa` boolean per role)
- Backup codes: 10 codes, hashed at rest, single-use, regenerable on demand
- 2FA reset = GĐ approval workflow (uses D1 with custom entity `tfa_reset_request`)

---

## Testing Decisions

### What makes a good test

- **Tests behavior at module boundary, not implementation.** A test for ThreeWayMatchEngine inputs (po, gr, invoice) and asserts the result enum + mismatch fields — NOT how it iterates lines internally.
- **Pure logic = pure unit tests.** D1–D6 are pure functions / pure logic → tests are fast (no DB, no network), can run thousands in seconds.
- **Application services = integration tests with real Postgres test instance.** Mock external boundaries (Resend, R2) but use the real ORM + real DB to catch schema mistakes early.
- **No UI E2E in Phase 1.** UI is shallow (mostly binding). Manual UAT during parallel run covers UI happy paths. Phase 2+ may add Playwright for golden paths if churn justifies.

### Coverage targets

| Module tier | Target | Effort |
|---|---|---|
| D1 ApprovalEngine | > 95% branches | ~3d |
| D2 ThreeWayMatchEngine | > 95% branches + edge cases (over-delivery, partial, VAT rounding) | ~3d |
| D3 AntiDuplicateDetector | > 95% branches (file hash, Levenshtein, overpay) | ~2d |
| D4 AdvanceReconciler | > 90% branches (partial, full, overpay block) | ~2d |
| D5 STKHoldEvaluator | > 90% | ~1d |
| D6 MoneyVAT calculator | 100% (it's literally a few functions) | ~1d |
| A1–A6 application services | Happy path + 2-3 critical sad paths each | ~10d total |
| A7 AuthService + 2FA | Happy path + lockout + 2FA wrong code + backup code | ~3d |
| I1 AuditLogger | Append-only enforcement + indexed search | ~2d |
| I2 NotificationDispatcher | Routing + debounce + severity escalation | DEFER to Phase 2 |
| I3 DocumentStorage | Manual smoke test against real R2 | DEFER |
| I4 MISAExcelExporter | Manual import test into MISA SME by KTT | DEFER |
| A8 ReportingService | Manual sanity check during UAT | DEFER |

Total test code effort: ~4–5 weeks (parallel with feature code in TDD style per `/tdd` skill).

### Prior art

**None** — greenfield project. This PRD establishes the test patterns. New project must set up:

- Jest or Vitest as test runner
- Test factories for entity setup (factory-bot pattern)
- Postgres test instance (in CI: docker-compose; locally: developer's choice)
- Sample data fixtures for 4 categories, 3-5 sample vendors, sample PR/PO/GR/Invoice records

Test patterns will be locked in as conventions in `CONTEXT.md` after first 2-3 modules are tested. After that, `/tdd` skill enforces consistency.

### Run-verify gate

Per `scripts/run-verify.*` (mandated by `/verify` skill), the build must pass:

- Lint
- Typecheck
- All tests (D + A + critical I tier)
- Build

Before any commit. `/verify` checklist also enforces `CONTEXT.md` sync (new domain terms documented) and `check-design-conformance` (frontend uses only palette tokens).

---

## Out of Scope (Phase 1)

Explicit deferrals — these will be tackled in later phases:

**Phase 2:**
- AR B2B (Accounts Receivable, hợp đồng khám sức khoẻ định kỳ cho khách doanh nghiệp)
- Cash visibility (ingest sao kê CSV Vietcombank + Eximbank, ingest daily revenue summary từ HIS)
- Zalo OA notification channel
- Batch payment file generation (VCB + Eximbank format)
- Bank CSV auto-match với PaymentExecution
- CustomerInvoice entity (HĐ điện tử phòng khám phát cho khách)
- Email digest tự động cho CFO/GĐ hàng tuần/tháng
- Outsource service "recurring" pattern (hợp đồng định kỳ tự sinh PR hàng tháng)

**Phase 3:**
- Cash flow forecast (4-12 tuần)
- Dược phẩm procurement (regulated by Bộ Y tế: GDP/GPP, số đăng ký, lô, hạn dùng)
- HIS integration for medical supply inventory (replace dual entry)
- Bank API integration (real-time, replacing CSV)

**Phase 4:**
- Budget management (kế hoạch vs thực chi)
- TTBYT capex procurement (trang thiết bị y tế giá trị cao)
- HĐQT approval level (if business adds one)
- Inventory balances tracking (full WMS for procurement-owned categories)

**Phase 5+:**
- Multi-tenant (SaaS-ify)
- Mobile native apps
- Open API for third-party integrations

**Out of scope indefinitely (architectural):**
- Hệ thống kế toán pháp lý (sổ cái, BCTC, hoá đơn điện tử phát hành, báo cáo thuế GTGT) — MISA SME giữ vĩnh viễn
- Quản bệnh nhân + viện phí + tồn kho clinical — HIS giữ vĩnh viễn
- `Deposit` entity (TK 244 — cầm cố, ký quỹ) — không có use case Phase 1, defer indefinitely cho đến khi business cần
- Patient-facing UI (B2C) — webapp này là internal staff tool only

---

## Further Notes

### Architectural decisions reference

| ADR | Topic |
|---|---|
| [ADR-0009](../adr/0009-webapp-as-workflow-layer.md) | Webapp as workflow layer, not GL |
| [ADR-0010](../adr/0010-single-tenant-phase-1.md) | Single-tenant Phase 1 |
| [ADR-0011](../adr/0011-no-threshold-single-chain-approval.md) | No-threshold single chain approval (with risk ack) |
| [ADR-0012](../adr/0012-events-only-receipt-model.md) | Events-only receipt model (GR + SC) |
| [ADR-0013](../adr/0013-anti-duplicate-three-layer-defense.md) | Anti-duplicate 3-layer defense |
| [ADR-0014](../adr/0014-domain-vocabulary-convention.md) | Domain vocabulary convention (incl VendorAdvance vs Deposit) |

### Prerequisite discovery tasks (KTT + GĐ owners)

These BLOCK production launch but do not block coding start. Must complete before week 12 of timeline.

1. **Register domain** `bvyduocsg.vn` + setup DNS (SPF/DKIM/DMARC) for Resend sender — 1 day (owner: GĐ delegate)
2. **Provision VPS VN** (FPT Cloud / Vinastar 2vCPU/4GB) + Postgres — 1 day (owner: technical contact)
3. **MISA chart of accounts audit** — list mã chi phí 642x/627x + mã cost center theo khoa cho 4 category Phase 1 — 2–3 days (owner: KTT) — **blocks MISA Export module (A8 + I4) and Payment workflow (A3)**
4. **Role inventory** — exact email + role assignment cho 4 KT (1 thanh toán, 1 thủ quỹ, 2 còn lại), tất cả trưởng khoa, GĐ, CFO — 1 day (owner: KTT)
5. **Sample data collection** — 5–10 HĐ NCC PDF/ảnh, 5 biên bản giao nhận, sao kê CSV mẫu VCB + Eximbank — 2–3 days (owner: KTT)
6. **Cloudflare R2 account** + versioned bucket setup — 30 minutes (owner: technical contact)
7. **Zalo OA survey** (defer Phase 2) — check liability/feasibility of getting verified OA — async

### Timeline

| Week | Milestone |
|---|---|
| 1–2 | Discovery (above 7 tasks) + scaffold (Next.js + Postgres + Auth.js + tooling) |
| 2–3 | Foundation: AuthService (A7) + AuditLogger (I1) + DocumentStorage (I3) + Vendor master (A4) |
| 3–5 | ApprovalEngine (D1) + PRWorkflowService (A1) + PO auto-generation |
| 5–7 | GoodsReceipt + ServiceConfirmation flows + ThreeWayMatchEngine (D2) + InvoiceIntakeService (A2) with AntiDuplicateDetector (D3) |
| 7–10 | PaymentWorkflowService (A3) + PaymentExecution + STKHoldEvaluator (D5) + CashFundService (A6) + AdvanceWorkflowService (A5) + AdvanceReconciler (D4) |
| 10–11 | Dashboards (per role) + Reports (A8) + MISA Export (I4) + Notifications (I2) |
| 12 | UAT prep + training KTT/GĐ/Kế toán |
| 13–15 | Parallel run + hypercare + bug fixes |
| 16–18 | Cutover + hypercare extension |

Total: **15–18 weeks (~4 months)** for solo dev + Claude Code AI.

### Acceptance criteria (recap)

- 100% real PRs in 2-week parallel run go through webapp (vs old Zalo/Excel)
- < 5% discrepancy in totals between webapp and old flow
- All 4 categories covered
- No critical bug treo > 24h
- 5 role-default views + 6 reports + Possible Duplicates Dashboard live
- MISA export CSV imported successfully into MISA SME by KTT
- Audit log searchable, 10y retention configured
- 2FA mandatory for KTT/GĐ/Payment Accountant/Vendor Admin
- Backup + restore tested ≥ 1 time

**Sign-off:** KTT + GĐ co-sign. CFO has veto.

### Open risks (acknowledged by user)

1. **No-threshold approval** → rubber-stamp risk at GĐ. Mitigation: anti-split flag + batch dashboard. Revisit if rubber-stamp evident after 3 months production.
2. **Webapp standalone Phase 1** (no HIS integration) → thủ kho dual entry (~30s/PO). Mitigation: events-only model.
3. **Solo dev + AI for 4 months** → ambitious. Mitigation: parallel run + hypercare. Requires ≥ 20h/week sustained from developer.
4. **OFF-system payment** → STK typo fraud window. Mitigation: QR encoding + screenshot mandatory + Phase 2 auto-match CSV.

### Next steps after this PRD is published

Per CLAUDE.md PART 3 (lane Full):
1. `/to-issues` — slice this PRD into vertical, independently-shippable tracer-bullet issues
2. `/triage` — label issues, set `ready-for-agent` on those fully spec'd
3. `/tdd` — implement each issue red-green-refactor
4. `/verify` (per commit) and `/review` (per PR) — gates

Frontend issues (any touching HTML/CSS/JSX/TSX) MUST include "Design references" section per CLAUDE.md PART 3 § Frontend issue convention — listing components reused (from `prototype.html`) + tokens used (from `CONTEXT.md § Design System`) + "new components/tokens needed" (usually `none`; if not, blocks `ready-for-agent` until `prototype.html` extended + ADR authorizing addition).
