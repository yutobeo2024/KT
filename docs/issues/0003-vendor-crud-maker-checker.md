# Slice 3 — Vendor CRUD with maker/checker

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`Vendor` master CRUD: KTT (maker) creates → GĐ (checker, ≠ maker) confirms → vendor becomes `active`. Includes vendor list, create form (legal fields, MST, primary STK with bank, contact, categories supplied, MISA cost-center code), edit form, detail view. Enforces `tax_code` unique among active vendors (anti vendor giả).

## Acceptance criteria

- [ ] `Vendor`, `VendorBankAccount` schema applied with constraints from PRD § Schema
- [ ] Vendor list page filters by status + bank + category
- [ ] Create form (maker) sets status `pending_checker`, sends in-app notification to GĐ
- [ ] Confirm action (checker) requires user ≠ maker (DB or service-level enforcement), transitions to `active`
- [ ] Attempt to create vendor with `tax_code` matching another `active` vendor → BLOCK with clear error
- [ ] Edit non-STK fields by KTT alone allowed; status stays `active`
- [ ] Detail view shows current state + creator + checker
- [ ] Integration test: maker→checker flow, SoD enforcement, MST duplicate block

## Design references

**Components reused:** `.panel`, `.panel-header`, `.btn`, `table.data`, `.badge` (status), `.form-row`, `.form-field`, `.filter-bar`
**Tokens used:** `--primary`, `--accent`, `--ok`, `--warn`, `--line`, `--soft`
**New components/tokens:** none

## Blocked by

- Slice 2
