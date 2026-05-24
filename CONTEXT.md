# CONTEXT — Ubiquitous Language

Domain vocabulary, design tokens, và UI component inventory cho webapp P2P của Công ty CP Bệnh viện Y Dược Sài Gòn. AI agents đọc file này trước khi viết code để dùng đúng từ ngữ.

## Project

- **Name:** P2P Webapp — BVYDS
- **One-line purpose:** Workflow + visibility layer cho quy trình thu mua, đề nghị thanh toán, và kiểm soát dòng tiền ra của phòng khám đa khoa 100 nhân sự — chạy bên cạnh MISA SME (GL) và HIS (vận hành lâm sàng).
- **Out of scope (explicit):**
  - KHÔNG phải hệ thống kế toán pháp lý (MISA SME giữ GL, BCTC, HĐ điện tử)
  - KHÔNG quản tồn kho clinical (HIS giữ)
  - KHÔNG quản bệnh nhân, viện phí, doanh thu quầy B2C (HIS giữ)
  - Phase 1: KHÔNG cover dược phẩm (defer Phase 2) và TTBYT capex (defer Phase 3)
  - Phase 1: KHÔNG có cash flow forecast (defer Phase 3) hay budget management (defer Phase 4)

## Convention

- **Code (Prisma model, class, function names):** English, PascalCase (`PurchaseRequisition`, `VendorInvoice`)
- **UI labels:** Vietnamese ("Đề nghị mua", "Hoá đơn NCC")
- **Informal speech / internal chat:** Short names OK ("PR", "PayReq", "GR")
- **Identifiers / IDs:** Prefix English uppercase (`PR-2026-0142`)

## Core nouns (entities)

| Term | Code | UI label | Short | ID prefix | Definition |
|---|---|---|---|---|---|
| **Purchase Requisition** | `PurchaseRequisition` | "Đề nghị mua" | PR | `PR-` | Đề nghị mua hàng/dịch vụ do Initiator tạo, chờ approval chain duyệt. Dạng nháp ban đầu. |
| **Purchase Order** | `PurchaseOrder` | "Đơn mua" | PO | `PO-` | Đơn mua chính thức gửi NCC, sinh tự động sau khi PR duyệt cuối. Có hiệu lực commit chi tiêu. |
| **Goods Receipt** | `GoodsReceipt` | "Nhập kho" | GR | `GR-` | Sự kiện nhận hàng vật chất từ NCC. Events only — KHÔNG track số tồn (HIS giữ). |
| **Service Confirmation** | `ServiceConfirmation` | "Nghiệm thu" | SC | `SC-` | Xác nhận dịch vụ outsource đã được cung cấp. Người ký = người sử dụng dịch vụ (≠ kế toán). |
| **Vendor Invoice** | `VendorInvoice` | "HĐ NCC" / "Hoá đơn nhà cung cấp" | Invoice | `INV-` | Hoá đơn NCC phát cho phòng khám. Là input của 3-way match, KHÔNG phải HĐ điện tử ta phát hành. |
| **Payment Request** | `PaymentRequest` | "Đề nghị thanh toán" | PayReq | `PAY-` | Đề nghị chi tiền cho 1+ VendorInvoice. Do Kế toán thanh toán tạo, chờ approval chain. |
| **Payment Execution** | `PaymentExecution` | "Chi tiền" / "Phiếu chi" | — | — | Sự kiện đánh dấu PayReq đã được chi (bank txn ref hoặc số phiếu chi cash). 1 PayReq = max 1 PaymentExecution. |
| **Vendor Advance** | `VendorAdvance` | "Tạm ứng NCC" | Advance | `ADV-` | Chi trước cho NCC khi chưa có invoice. Hạch toán TK 331 (phải trả người bán — dư nợ). Reconcile với VendorInvoice cuối. **KHÔNG phải "đặt cọc"** (TK 244) — defer Deposit sang Phase 2+. |
| **Vendor** | `Vendor` | "Nhà cung cấp" / "NCC" | NCC | `NCC-` | NCC phòng khám mua hàng/dịch vụ từ đó. Master data: pháp lý, STK, MST. SoT trong webapp. |
| **Bank Account** | `BankAccount` | "Tài khoản ngân hàng" | — | — | TK chi NCC của phòng khám. Phase 1: 1× VCB + 1× Eximbank. Phase 2 sẽ thêm TK nhận thu. |
| **Cash Fund** | `CashFund` | "Quỹ tiền mặt AP" | — | — | Quỹ tiền mặt chi NCC. **Tách biệt** với quỹ thu B2C của lễ tân. ≤ 5,000,000đ/giao dịch. |
| **Cash Count** | `CashCount` | "Kiểm quỹ" | — | — | Sự kiện kiểm tra số dư quỹ tiền mặt thực tế vs hệ thống. Cuối ngày + on-demand. |
| **Audit Log Entry** | `AuditLogEntry` | "Audit log" | — | — | Bản ghi append-only mọi thay đổi: who, what, when, IP, before/after. Retention 10 năm. |
| **Override** | `Override` | "Override" / "Ghi đè" | — | — | Sự kiện KTT (hoặc KTT+GĐ co-sign) chấp nhận mismatch / duplicate / overpay với note bắt buộc. Log riêng. |

## Core verbs (commands / use cases)

| Term | UI label | Định nghĩa |
|---|---|---|
| **Create PR** | "Tạo PR" | Initiator tạo Purchase Requisition mới |
| **Approve / Reject PR** | "Duyệt PR" / "Từ chối PR" | Approver (Trưởng khoa / KTT / GĐ) duyệt hoặc từ chối, có thể yêu cầu bổ sung |
| **Auto-generate PO** | "Sinh PO tự động" | System tự sinh PO sau khi PR đi qua chuỗi duyệt cuối (GĐ) |
| **Send PO to vendor** | "Gửi PO cho NCC" | Email PDF cho NCC, log đã gửi |
| **Confirm GR** | "Xác nhận nhập kho" | Thủ kho ghi event nhận hàng (full / partial / từ chối) |
| **Confirm Service** | "Nghiệm thu dịch vụ" | Người sử dụng ký xác nhận đã nhận dịch vụ (đạt / không đạt) |
| **Intake Invoice** | "Nhập invoice NCC" | Kế toán nhập VendorInvoice; 3-layer anti-duplicate chạy tự động |
| **Run 3-way match** | "Chạy 3-way match" | System so sánh PO ↔ GR/SC ↔ Invoice (tự động sau khi có đủ 3 cái) |
| **Override mismatch** | "Override mismatch" | KTT chấp nhận lệch trong 3-way match với note + bằng chứng. > 5tr cần GĐ co-sign |
| **Create PayReq** | "Tạo đề nghị thanh toán" | Kế toán thanh toán tạo PaymentRequest link tới 1+ VendorInvoice |
| **Mark paid** | "Đánh dấu đã chi" | Kế toán thanh toán nhập bank txn ref + screenshot sau khi chi thật trên internet banking |
| **Reconcile advance** | "Reconcile tạm ứng" | Link VendorAdvance đã chi với VendorInvoice về sau, offset số tiền |
| **Top-up cash fund** | "Top-up quỹ TM" | Rút từ BankAccount, nạp vào CashFund. Có chứng từ bank. |
| **Cash count** | "Kiểm quỹ" | Thủ quỹ + 1 người làm chứng kiểm số dư thực tế, ký biên bản |
| **Create Vendor (maker)** | "Tạo NCC" | KTT (maker) tạo NCC mới, chờ GĐ (checker) duyệt |
| **Change Vendor STK** | "Sửa STK NCC" | Maker/Checker bắt buộc + log riêng + email GĐ + payment hold 30 ngày |
| **Export to MISA** | "Xuất CSV cho MISA" | Sinh file Excel weekly (vendor changes + payment vouchers) cho KTT import vào MISA SME |

## States & lifecycle

### PurchaseRequisition
| State | Định nghĩa | Allowed transitions |
|---|---|---|
| `draft` | Nháp do Initiator đang chỉnh sửa | → `submitted`, → `cancelled` |
| `pending_dept_head` | Chờ Trưởng khoa duyệt | → `pending_ktt`, → `rejected`, → `info_requested` |
| `pending_ktt` | Chờ KTT duyệt | → `pending_gd`, → `rejected`, → `info_requested` |
| `pending_gd` | Chờ GĐ duyệt | → `approved`, → `rejected`, → `info_requested` |
| `approved` | Đã duyệt — PO sinh tự động | → `po_generated` |
| `rejected` | Bị từ chối, không revive | (terminal) |
| `info_requested` | Approver yêu cầu bổ sung | → cấp pending tương ứng (sau khi Initiator sửa) |
| `cancelled` | Initiator tự huỷ trước khi submit | (terminal) |

### PurchaseOrder
| State | Định nghĩa |
|---|---|
| `sent_to_vendor` | Đã gửi email cho NCC |
| `partial_received` | GR/SC một phần |
| `fully_received` | GR/SC đủ |
| `completed` | Invoice đã match + paid xong |
| `cancelled` | Huỷ PO (cần lý do, log) |

### VendorInvoice
| State | Định nghĩa |
|---|---|
| `pending_match` | Vừa nhập, chờ 3-way match (chờ GR/SC) |
| `matched` | 3-way OK |
| `mismatched` | 3-way fail, chờ override hoặc reject |
| `overridden` | KTT đã override mismatch |
| `payreq_active` | Đã có PaymentRequest |
| `paid_full` | Đã chi đủ |
| `paid_partial` | Đã chi một phần (còn lại chờ PayReq tiếp) |
| `rejected` | Từ chối, yêu cầu NCC phát lại |

### PaymentRequest
| State | Định nghĩa |
|---|---|
| `draft` | Nháp |
| `pending_ktt` → `pending_gd` → `approved` | Chuỗi duyệt (giống PR) |
| `ready_to_pay` | Đã duyệt cuối, sẵn sàng chi |
| `paid` | Đã chi (PaymentExecution tạo) |
| `cancelled` / `rejected` | Terminal |
| `hold_stk_change` | STK NCC vừa sửa trong 30 ngày — giữ chờ 2-eyes release |

### VendorAdvance
| State | Định nghĩa |
|---|---|
| `pending_approval` → `approved` → `paid` | (giống PaymentRequest) |
| `outstanding` | Đã chi, chưa reconcile với invoice |
| `reconciled_full` / `reconciled_partial` | Đã link với VendorInvoice |
| `overdue` | Outstanding > 30 ngày sau deadline reconcile (alert CFO) |

## Roles & permissions

| Role | Code | Có thể | KHÔNG thể |
|---|---|---|---|
| **Initiator** | `initiator` | Tạo PR, xem PR của mình, yêu cầu thêm Vendor | Duyệt PR, sửa Vendor master, chi tiền |
| **Department Head** | `dept_head` | Duyệt PR trong khoa, kiêm Initiator | Duyệt PR khoa khác |
| **Chief Accountant (KTT)** | `chief_accountant` | Duyệt PR/PayReq cấp 2, override mismatch, Vendor maker, intake invoice | Co-sign override > 5tr (cần GĐ), chi tiền (cần Kế toán thanh toán) |
| **General Director (GĐ)** | `general_director` | Duyệt PR/PayReq cấp 3, Vendor checker, co-sign override > 5tr, release STK hold | (cấp cao nhất trong webapp) |
| **Warehouse Keeper** | `warehouse_keeper` | Confirm GR | Tạo PR, duyệt, chi |
| **Payment Accountant** | `payment_accountant` | Tạo PayReq, mark paid, intake invoice | Duyệt PR/PayReq, là cashier |
| **Cashier (Thủ quỹ)** | `cashier` | Chi tiền mặt, top-up + count cash fund, sign GR | Tạo PayReq, duyệt PayReq |
| **CFO** | `cfo` | Read-only mọi entity, search audit log, review override log monthly | Duyệt, sửa, chi |

**Hard rule (SoD enforced by system):**
- `payment_accountant` ≠ `chief_accountant` (đề nghị TT ≠ duyệt TT)
- `payment_accountant` ≠ `cashier` (đề nghị TT ≠ chi)
- `cashier` ≠ `chief_accountant`
- Vendor `maker` ≠ Vendor `checker` (KTT tạo, GĐ duyệt — hoặc ngược lại)

**2FA mandatory:** `chief_accountant`, `general_director`, `payment_accountant`, vendor admins.

## Synonyms / forbidden words

| Use this | Not this | Why |
|---|---|---|
| `PurchaseRequisition` / "Đề nghị mua" / "PR" | "Yêu cầu mua hàng", "Đơn xin mua" | Pick one canonical |
| `PaymentRequest` / "Đề nghị thanh toán" / "PayReq" | "PR-pay", "PR thanh toán", "Phiếu đề nghị TT" | "PR" alone reserved cho Purchase Requisition |
| `VendorInvoice` / "HĐ NCC" | "Invoice" alone | "Invoice" alone collision với CustomerInvoice Phase 2 |
| `GoodsReceipt` / "Nhập kho" / "GR" | "Phiếu nhập", "Biên bản giao nhận" | Webapp event ≠ chứng từ pháp lý |
| `ServiceConfirmation` / "Nghiệm thu" / "SC" | "Biên bản nghiệm thu", "Confirm dịch vụ" | Pick one |
| `VendorAdvance` / "Tạm ứng NCC" / "Advance" | **"Đặt cọc"** | "Đặt cọc" = TK 244 (deposit). "Tạm ứng" = TK 331. Khác accounting. |
| `Vendor` / "NCC" / "Nhà cung cấp" | "Supplier", "Vendor master", "Đối tác" | Pick one |
| `Override` / "Override" | "Bypass", "Skip", "Ghi đè rule" | Override là 1st-class concept, có entity riêng |
| `CashFund` / "Quỹ TM AP" | "Quỹ thủ quỹ", "Tiền mặt" alone | Phân biệt với quỹ thu B2C của lễ tân |

## External integrations

| System | What we use | Glossary mapping |
|---|---|---|
| **MISA SME** (desktop) | Hệ thống GL/BCTC pháp lý. Webapp export CSV weekly (Vendor changes + Payment vouchers) cho KTT import qua menu "Nhập từ Excel". Một chiều, không sync ngược. | MISA "TK 331" ↔ webapp `VendorAdvance` + `PaymentRequest` outstanding. MISA "Mã NCC" ↔ webapp `Vendor.code`. |
| **HIS (Hospital Information System)** | Quản bệnh nhân + dịch vụ + viện phí + tồn kho clinical. **Phase 1 KHÔNG integrate** — thủ kho dual entry. Phase 2 ingest daily revenue summary. | HIS "Kho" ≠ webapp (webapp không track balances). HIS "Doanh thu ngày" → Phase 2 webapp `CashInflow` (chưa có Phase 1). |
| **Vietcombank + Eximbank** | TK chi NCC. **Phase 1 OFF-system** — kế toán mở internet banking riêng, mark paid manually. Phase 2 ingest CSV sao kê. | Bank "Số GD" → webapp `PaymentExecution.bank_txn_ref` |
| **Resend** | Email service. Sender từ domain riêng `webapp@bvyduocsg.vn`. | — |
| **Cloudflare R2** | Object storage cho file đính kèm (HĐ, biên bản, screenshot). Versioned bucket, immutable retention. | — |
| **Tổng cục Thuế (qua HĐ điện tử của NCC)** | Mã CQT trên HĐ điện tử của NCC = globally unique. Dùng làm primary uniqueness key cho `VendorInvoice` khi có. | Mã CQT (vd `K22TBA-XXXXXX`) → webapp `VendorInvoice.e_invoice_code` |

## Anti-Fraud Framework (3 pillars + 1 control)

### Pillar 1 — Maker/Checker + Segregation of Duties
- Mỗi sự kiện sensitive cần 2 người riêng biệt
- Đặc biệt: Vendor master changes, STK changes
- Enforced bằng database constraints + role checks

### Pillar 2 — 3-Way Match Strict
- PO ↔ GR/SC ↔ VendorInvoice phải match
- Tolerance: số lượng 0%, đơn giá 0%, thành tiền ±2% hoặc ±50,000đ, VAT 0%
- Nhận thừa: BLOCK. Nhận thiếu: OK (partial).
- Mismatch → BLOCK payment → Override required (with note)

### Pillar 3 — Anti-Duplicate Defense (3-layer)
- **Layer 1 DB constraint:** UNIQUE `(vendor, invoice_number, year)` + UNIQUE `e_invoice_code` + UNIQUE `payment_request_id` (1 PayReq = 1 chi) + UNIQUE `(bank_account, bank_txn_ref)`
- **Layer 2 App validation:** UI warn pre-submit: file SHA256 hash duplicate, Levenshtein on invoice number, sum payments ≤ invoice total
- **Layer 3 Background detector:** cron 5' scan toàn DB tìm pattern vượt qua 2 layer trên → email CFO

### Control — STK Change Hold
- Mọi PaymentRequest cho 1 Vendor bị HOLD 30 ngày sau khi STK của Vendor đó thay đổi
- Release cần 2-eyes co-sign (KTT + GĐ)

## Design System (tokens canon)

Tokens định nghĩa trong `docs/design/prototype.html` `:root{}` block. `scripts/check-design-conformance.*` enforces — mọi hex trong code frontend phải khớp 1 token dưới đây.

| Token | Hex | Vai trò ngữ nghĩa |
|---|---|---|
| `--primary` | `#0c4a6e` | Brand chính (header, primary buttons, h1/h2, links nhấn) — deep medical blue |
| `--primary-hover` | `#075985` | Hover state của primary |
| `--accent` | `#0d9488` | Primary action button (Submit, Approve, Tạo mới) — medical teal |
| `--accent-hover` | `#0f766e` | Hover state của accent |
| `--link` | `#0284c7` | Text links + secondary action buttons |
| `--bg` | `#f8fafc` | Page background (calm clinical neutral) |
| `--surface` | `#ffffff` | Card, panel, modal background |
| `--ink` | `#1e293b` | Body text |
| `--muted` | `#64748b` | Secondary text, labels, help text |
| `--line` | `#e2e8f0` | Borders, dividers, table cell borders |
| `--soft` | `#f1f5f9` | Subtle background (table header, code inline, soft panel) |
| `--warn` | `#d97706` | Warning state (partial GR, pending approval, override) |
| `--warn-soft` | `#fef3c7` | Warning background |
| `--danger` | `#dc2626` | Error / critical / fraud alert / mismatch BLOCK / STK change |
| `--danger-soft` | `#fee2e2` | Danger background |
| `--ok` | `#16a34a` | Success / approved / paid / match OK |
| `--ok-soft` | `#dcfce7` | Success background |
| `--info` | `#0284c7` | Informational (same hue as link) |
| `--info-soft` | `#e0f2fe` | Info background |

**Typography:** `Segoe UI, Tahoma, Arial, sans-serif` (Windows-friendly, no web font dependency). Body 14px / 1.55 line-height.

**Border radius scale:** 6px (inputs, badges), 7-8px (buttons, alerts), 10-12px (cards, panels), 14px (modals), 20px (badges + user-chip pill).

## UI Components inventory

Components hiện có trong `prototype.html`. Khi build code thật, mỗi component là 1 React component reusable.

### Layout
- **`.topbar`** — Header full-width, brand + role switcher chip
- **`.shell`** — Layout shell (sidebar + main)
- **`.side`** — Sidebar navigation 248px, grouped nav items
- **`.nav-section`** — Sidebar group heading (uppercase muted)
- **`.nav-item`** — Sidebar link, có `.active` state, có optional `.count` badge số đỏ
- **`.main`** — Content area
- **`.page-header`** — h1 + subtitle
- **`.two-col`** — Grid 2 cột (2fr 1fr), responsive collapse

### Content blocks
- **`.panel`** — Card có border, `.panel-header` chứa h2 + actions
- **`.cards`** — Grid 4 cột KPI cards
- **`.card`** — KPI card với `.lbl` / `.val` / `.sub`, biến thể: `.ok`, `.warn`, `.danger`, `.info`
- **`.alert`** — Banner thông báo với icon, biến thể: `.alert-warn`, `.alert-danger`, `.alert-info`, `.alert-ok`

### Data
- **`table.data`** — Bảng dữ liệu, `td.num` right-align tabular numeric, hover row
- **`.filter-bar`** — Search + dropdown filters bar trên đầu list

### Interactive
- **`.btn`** — Button base (accent BG, fff text), biến thể: `.primary`, `.ghost`, `.danger`, `.sm`
- **Form fields:** `.form-row` + `.form-field` với label + input/select/textarea; `<span class="required">*</span>` đỏ
- **`.help`** — Help text muted dưới field
- **`.modal-backdrop` + `.modal`** — Modal overlay; `.modal.lg` (760px) / `.modal.sm` (420px); với `.modal-header` + `.modal-body` + `.modal-footer`

### Status / state
- **`.badge`** — Pill chip, biến thể: `.badge-ok`, `.warn`, `.danger`, `.info`, `.muted`
- **`.flow`** — Approval chain breadcrumb, `.step.done` / `.step.current` / `.arrow`
- **`.steps`** — Multi-step form indicator, `.step-item.done` / `.current` với `.num` circle

### Specialty
- **`.qr-card`** — Payment QR display: QR + STK + amount + vendor name
- **`.attach-list` + `.attach-item`** — File attachment list
- **`.diff`** — Audit log before/after display, `.del` + `.add`
- **`.notif-item`** — Notification inbox item, `.unread` / `.read` với `.dot` indicator
- **`.map-grid` + `.map-node`** — Module map nodes, biến thể group-1/2/3/4 border-top color
- **`.auth-shell` + `.auth-card`** — Login/2FA centered card layout

## Example dialogue

> **KTT (CV Thuý):** "Cô Linh ơi, đã có invoice của Bình Minh cho PO 0120 chưa?"
> **Kế toán thanh toán (CV Linh):** "Có rồi chị, nhập sáng nay. INV-BM-2026-099. Nhưng 3-way match báo mismatch — đơn giá lệch 45k/hộp test sinh hoá."
> **KTT:** "Override được không? Lệch dưới 5tr là chị tự override."
> **CV Linh:** "Em đã đính kèm email NCC confirm giảm theo lô rồi. Chị mở Invoice Detail là override được, log Exception Override Log."
> **KTT:** "OK. Sau override em tạo PayReq luôn chưa? Bình Minh có 2 invoice đang outstanding."
> **CV Linh:** "Vâng. Em tạo PayReq partial 7M cho 0099, chia làm 2 đợt theo thoả thuận. Chị duyệt là vào ready_to_pay queue."
> **KTT:** "STK Bình Minh ổn không? Tuần trước Tân Phú vừa sửa STK, đang hold."
> **CV Linh:** "Bình Minh không có STK change. Chỉ Tân Phú đang HOLD đến 23/06."

**Concepts demonstrated:** Vendor, PurchaseOrder, VendorInvoice, 3-way match, Override (KTT thẩm quyền < 5tr), Exception Override Log, PaymentRequest (partial), STK Change Hold (NCC khác không bị ảnh hưởng).
