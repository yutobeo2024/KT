# Slice 2 — Auth: login + session + RBAC + seed users (no 2FA yet)

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Email + password login via Auth.js, server-side sessions, RBAC middleware that gates routes by role. Seed 8 test users (one per role from `CONTEXT.md` § Roles). 2FA is OUT of this slice — added in Slice 19. Login lands on a placeholder role-aware dashboard ("Welcome <name>, role <X>").

## Acceptance criteria

- [ ] `User` + `Role` schema applied (8 roles from CONTEXT.md, fields incl `requires_2fa boolean`)
- [ ] Login page at `/login` matches `auth-card` component from prototype
- [ ] Failed login shows generic error; success creates session cookie (httpOnly, secure)
- [ ] Middleware blocks unauthenticated access; redirects to `/login`
- [ ] Middleware enforces role on protected routes (test: `cashier` cannot reach `/vendor`)
- [ ] Seed script creates 8 users with known passwords for local dev
- [ ] Logout clears session
- [ ] Integration test: full login → session → logout cycle
- [ ] Integration test: role denied returns 403

## Design references

**Components reused:** `.auth-shell`, `.auth-card`, `.btn.primary`, `.form-row`, `.form-field`
**Tokens used:** `--primary`, `--accent`, `--surface`, `--danger` (for error), `--muted`
**New components/tokens:** none

## Blocked by

- Slice 1
