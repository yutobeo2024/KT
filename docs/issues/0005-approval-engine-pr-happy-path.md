# Slice 5 — ApprovalEngine (D1) + PurchaseRequisition happy path

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Build D1 `ApprovalEngine` (state machine encoded as config table, not code). First consumer is `PurchaseRequisition`. UI: Initiator creates PR with category, items, vendor, required-by date. Submit → walks through `pending_dept_head → pending_ktt → pending_gd → approved`. Approve / Reject / Request-info actions per role. PR Detail shows `.flow` approval chain.

State machine from CONTEXT.md § States — encode as config:

```
PR: draft → pending_dept_head → pending_ktt → pending_gd → approved (+ rejected/info_requested terminals)
Role-to-level: dept_head → state pending_dept_head, chief_accountant → pending_ktt, general_director → pending_gd
```

## Acceptance criteria

- [ ] `PurchaseRequisition` + `PurchaseRequisitionItem` schema applied
- [ ] `approval_state_machine` config table seeded for entity_kind `pr`
- [ ] D1 `ApprovalEngine.transition()` returns next_state + side_effects per CONTEXT.md
- [ ] D1 unit tests: each happy transition, each reject, each info_requested, unauthorized role rejected
- [ ] PR Create form with multi-item table, category select, vendor select (from Slice 3)
- [ ] PR List view with status badge + my-PRs filter for Initiator
- [ ] PR Detail with `.flow` showing current state + action buttons relevant to logged-in approver
- [ ] Approve / Reject / Request-info modals with optional/required comment
- [ ] Integration test: end-to-end create → submit → 3 approvals → approved state
- [ ] Audit log captures each transition (stub until Slice 7)

## Design references

**Components reused:** `.steps`, `.flow` (`.step.done`/`.current`), `.panel`, `table.data`, `.badge`, `.btn`, `.form-row`, modals (approve, reject)
**Tokens used:** `--primary`, `--accent`, `--ok`, `--warn`, `--info-soft`
**New components/tokens:** none

## Blocked by

- Slice 2
- Slice 3
