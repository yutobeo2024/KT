# Slice 23 — Reports x6 + Excel export

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Build `ReportingService` (A8) generating 6 reports per PRD § 5.3:
1. **AP Aging** — outstanding payable × age bucket (0–30 / 31–60 / 61–90 / 90+)
2. **Spend Analysis** — by category × vendor × department × month
3. **Exception Override Log** — already partially in Slice 12; this slice adds Excel export
4. **Vendor Master Change Log** — STK changes prioritized
5. **Possible Duplicates Dashboard** — already in Slice 13; this slice adds Excel export
6. **Outstanding Advances** — already in Slice 18; this slice adds Excel export

Use a lightweight Excel library (e.g. `exceljs`). Reports are queries + presentation — no new business logic.

## Acceptance criteria

- [ ] Reports hub page (`/reports`) lists all 6 with descriptions + audience
- [ ] AP Aging report page with `as_of` date filter + bank filter + Excel download
- [ ] Spend Analysis with period + group-by selector + Excel download
- [ ] Each report has matching Excel export that opens cleanly in Excel + LibreOffice
- [ ] Money fields formatted as VND with thousand separator
- [ ] Performance: any report covering 1 year of data renders in < 3 seconds
- [ ] CFO can access all reports; KTT can access AP Aging + Override + Vendor Changes + Outstanding Advances; GĐ can access Spend Analysis
- [ ] Integration test: each report generates valid xlsx (parseable by `exceljs` reader)

## Design references

**Components reused:** `.panel`, `.filter-bar`, `table.data`, `.btn.ghost` (export), `.alert.alert-warn` (for AP Aging > 90d red flag)
**Tokens used:** `--primary`, `--accent`, `--soft`, `--warn`, `--danger`
**New components/tokens:** none

## Blocked by

- Slice 12
- Slice 13
- Slice 16
- Slice 18
