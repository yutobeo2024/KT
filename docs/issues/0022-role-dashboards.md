# Slice 22 — Role dashboards (KTT / GĐ / Initiator / CFO / Payment Accountant + Thủ quỹ)

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Per-role default landing dashboards per PRD § 5.2:
- **KTT:** Chờ KTT duyệt + Exception cần override + Vendor master changes 7d + Đã chi tháng
- **GĐ:** Chờ GĐ duyệt (batch) + Critical alerts (today) + Spend tháng + PR/PayReq lead time
- **Initiator:** "PR của tôi" by status + tạo PR CTA + history
- **CFO:** Possible Duplicates summary + STK changes 30d + Overrides 30d + Outstanding advances
- **Payment Accountant + Thủ quỹ:** Payment Queue + Cash fund balance + Outstanding Advances summary

Aggregations are read-only views, no new business logic — pure presentation layer over data from slices 5-21.

## Acceptance criteria

- [ ] On login, user lands on dashboard for their primary role
- [ ] 5 dashboard pages built; all "Quick action" buttons route to relevant slice
- [ ] KPI cards render real data (count + amount) from DB queries
- [ ] Tables show real data with relevant filters
- [ ] Role switcher (already in prototype topbar) navigates between dashboards for testing
- [ ] No dashboard query exceeds 500ms with seed data (add indexes if needed)
- [ ] Integration test: each dashboard renders correctly with realistic seed data

## Design references

**Components reused:** `.cards.ok/warn/danger/info`, `.panel`, `.panel-header`, `table.data`, `.flow`, `.alert.alert-danger`, `.btn`, `.badge`, `.two-col`
**Tokens used:** all semantic tokens (`--ok`, `--warn`, `--danger`, `--info`, `--primary`, `--accent`)
**New components/tokens:** none

## Blocked by

- Slice 4
- Slice 5
- Slice 7
- Slice 12
- Slice 13
- Slice 14
- Slice 16
- Slice 17
- Slice 18
