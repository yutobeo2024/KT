# Slice 1 — Project scaffold

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Initialize Next.js (App Router) + Postgres + Prisma + Auth.js + Tailwind monorepo. Project compiles, lints, types, tests, and builds locally. CI pipeline (GitHub Actions) runs `scripts/run-verify.*` and is green. Includes a placeholder home page rendering the topbar + "BVYDS P2P · v0.1" so the design canon is alive.

## Acceptance criteria

- [ ] `pnpm install` (or chosen package manager) succeeds, lockfile committed
- [ ] `pnpm dev` serves a Next.js home page at `http://localhost:3000`
- [ ] Home page uses `topbar` + brand + token `--primary` from `prototype.html` (passes `check-design-conformance`)
- [ ] Prisma client generates against a local Postgres (docker-compose for dev DB)
- [ ] `scripts/run-verify.*` passes (lint + typecheck + test + build)
- [ ] GitHub Actions workflow `verify` runs on PR + push to main, green
- [ ] README updated with "How to run locally" 5-line section
- [ ] `.env.example` enumerates `DATABASE_URL`, `AUTH_SECRET`, `RESEND_API_KEY`, `R2_*`

## Design references

**Components reused:** `.topbar`, `.brand`
**Tokens used:** `--primary`, `--bg`, `--surface`, `--ink`
**New components/tokens:** none

## Blocked by

None — can start immediately.
