# Slice 7 — AuditLogger (I1) + viewer for CFO

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Replace placeholder audit calls in slices 2-6 with real `AuditLogger` (I1). Append-only `audit_log` table in dedicated `audit` schema, with DB grant denying UPDATE/DELETE for app role. Middleware captures every mutating action (POST/PUT/PATCH/DELETE) with before/after JSONB diff, actor, IP, user-agent. CFO viewer page with search by user, action, entity, date range; detail modal showing diff.

## Acceptance criteria

- [ ] `audit_log` table in `audit` schema with append-only constraint (DB-level GRANT denying UPDATE/DELETE for app role)
- [ ] `AuditLogger.log()` callable from any service
- [ ] Middleware (or service decorator) auto-logs every mutating action
- [ ] Existing slices retrofitted: Vendor create/edit/STK change, PR transitions, PO actions all logged
- [ ] CFO-only `/audit-log` page with filter bar (user / action / entity / date) and table
- [ ] Detail modal shows full entry including before/after `.diff` rendering
- [ ] Index on `(actor, action, entity_kind, entity_id, timestamp)` for fast search
- [ ] Retention policy documented (10 years) — actual deletion job deferred Phase 4+
- [ ] Integration test: attempted UPDATE on `audit_log` row fails; SELECT works
- [ ] Test: Vendor STK change creates audit entry with correct before/after STK

## Design references

**Components reused:** `.filter-bar`, `table.data`, `.badge`, modal (m-audit-detail), `.diff`
**Tokens used:** `--primary`, `--muted`, `--soft`, `--danger`, `--ok`
**New components/tokens:** none

## Blocked by

- Slice 5
