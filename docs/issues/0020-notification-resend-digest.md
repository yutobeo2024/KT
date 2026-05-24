# Slice 20 — NotificationDispatcher (I2) + Resend email + daily digest

**Type:** AFK · **Tier:** Full · **Prereq:** Domain `bvyduocsg.vn` registered + DNS (SPF/DKIM/DMARC for Resend) configured

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Replace all stub email/notification calls (slices 3-18) with real `NotificationDispatcher` (I2) using Resend. Channel routing per user preferences + severity rules from PRD § Notification taxonomy:
- `critical` → email immediately + in-app, no debounce
- `info` → in-app + email with 5min debounce
- `daily_digest` → 7am cron, batches pending approvals + yesterday's alerts for KTT/GĐ

In-app channel: web push subscription + badge counter on topbar bell icon. Notification preferences in user Profile (per type opt-in/out for email).

## Acceptance criteria

- [ ] `NotificationDispatcher.dispatch()` callable; routes by severity + user prefs
- [ ] Resend integration uses `webapp@bvyduocsg.vn` (env-configured sender)
- [ ] Critical events (STK change, override >5tr, PR split risk, duplicate detector hit, cash discrepancy, advance overdue) trigger immediate email
- [ ] Info events debounced 5min via queue; batch sent
- [ ] Daily digest cron at 7am for KTT + GĐ with pending approvals + yesterday's alerts
- [ ] In-app: notification badge on topbar shows unread count; clicking opens `/notifications` inbox
- [ ] Notification inbox UI (notif-item list with `.unread`/`.read` + dot indicator) + detail expand
- [ ] Profile § Notification preferences with per-event-type opt-in/out for email (critical always on)
- [ ] Retrofit: every prior `// TODO notify` is now real dispatch
- [ ] Integration test: critical bypasses debounce; info goes through queue; preferences honored

## Design references

**Components reused:** `.notif-item` (`.dot`, `.body.title`/`.desc`, `.time`), `.unread`/`.read`, `.filter-bar`, `.btn.ghost`, `.cards`
**Tokens used:** `--accent`, `--info-soft`, `--muted`, `--ink`, `--surface`
**New components/tokens:** none

## Blocked by

- Slice 6
