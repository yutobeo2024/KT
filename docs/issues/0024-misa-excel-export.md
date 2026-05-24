# Slice 24 — MISA Excel Exporter (I4)

**Type:** AFK · **Tier:** Full · **Prereq:** KTT MISA chart of accounts audit complete (mã 642x/627x for 4 categories + cost-center per khoa)

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`MISAExcelExporter` (I4). Two weekly exports:
1. **Vendor Master changes** — new vendors + edited (esp STK) since last export, in MISA SME's "Nhập từ Excel" template column format
2. **Payment Vouchers** — every PaymentExecution chi this week, with MISA cost-center code (mapped from PR category × department) + vendor code

Export tracks `exported_in_batch` per record so subsequent exports start from the right cutoff. KTT can mark an export "đã import vào MISA" to finalize.

## Acceptance criteria

- [ ] MISA chart-of-accounts mapping table seeded (from KTT prereq audit)
- [ ] MISA Export page lists pending exports + history
- [ ] Vendor Master Changes export generates xlsx in confirmed MISA template format
- [ ] Payment Vouchers export generates xlsx with mã chi phí (642x/627x) + cost-center + vendor code correctly mapped
- [ ] Click "Generate" creates a batch record (timestamp, range, record IDs)
- [ ] Click "Tải file" downloads xlsx
- [ ] Click "Đã import vào MISA" marks batch as finalized; future exports exclude these records
- [ ] Integration test: vendor change → next export includes it; subsequent export excludes it after mark
- [ ] Integration test: payment execution → next export includes correctly mapped fields
- [ ] Manual UAT: KTT successfully imports a real generated file into MISA SME

## Design references

**Components reused:** `.cards`, `.panel`, `table.data`, `.btn`, `.alert.alert-info`, `.badge.ok/warn`
**Tokens used:** `--primary`, `--accent`, `--ok`, `--warn`, `--info-soft`
**New components/tokens:** none

## Blocked by

- Slice 3
- Slice 16
