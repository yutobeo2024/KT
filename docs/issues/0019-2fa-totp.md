# Slice 19 — 2FA TOTP for sensitive roles + reset workflow

**Type:** AFK · **Tier:** Full

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

Enable 2FA TOTP enforcement for sensitive roles (KTT / GĐ / Payment Accountant / Vendor Admin per `requires_2fa` user_role flag from Slice 2). Setup flow: QR code (use `qrcode` lib) + secret + 10 single-use backup codes. Login flow: after password, if user requires 2FA → challenge page asking 6-digit code. Reset 2FA workflow: user requests reset → GĐ approves via D1 (entity_kind `tfa_reset_request`) → user gets time-limited setup link via email. Account lockout after 5 failed attempts in 15 min.

## Acceptance criteria

- [ ] `UserTotpSecret` + `UserBackupCode` (hashed) schemas applied
- [ ] Profile page section "2FA" with setup CTA when not enabled, status when enabled
- [ ] Setup modal renders QR + manual key + tests one TOTP code before activating
- [ ] Login flow: sensitive role → challenge page → verify 6 digits OR consume backup code
- [ ] Backup codes single-use; tracking + regenerate flow
- [ ] Reset 2FA modal collects reason; creates `tfa_reset_request` entity going through D1 (chain: user → GĐ)
- [ ] GĐ approval issues a time-limited (1h) setup link emailed to user
- [ ] Account lockout: 5 failed password OR 5 failed TOTP attempts in 15 min → lock account 30 min
- [ ] Integration test: setup → login with TOTP; setup → login with backup code; wrong code 5x → lockout; reset flow end-to-end

## Design references

**Components reused:** `.auth-shell`, `.auth-card`, `.panel`, `.form-row`, `.alert.alert-warn`, `.btn.primary`, modal (m-2fa-reset)
**Tokens used:** `--primary`, `--accent`, `--ok`, `--ok-soft`, `--danger`, `--warn`
**New components/tokens:** none

## Blocked by

- Slice 2
