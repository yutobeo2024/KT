# Slice 8 — DocumentStorage (I3) + attachments for PR + Vendor

**Type:** AFK · **Tier:** Full · **Prereq:** Cloudflare R2 account + versioned bucket exists

## Parent

PRD-0001 (`docs/prd/0001-p2p-phase-1.md`)

## What to build

`DocumentStorage` adapter wrapping Cloudflare R2 (S3-compatible). API: `upload(bytes, mime, owner_kind, owner_id) → {handle, sha256}`, `signedUrl(handle, ttl) → url`. SHA256 stored on entity for future duplicate detection (D3). Retrofit Slice 3 (Vendor evidence files) + Slice 5 (PR vendor quotation) + Slice 4 (STK change evidence) to use real storage instead of placeholder.

## Acceptance criteria

- [ ] R2 credentials in `.env`; env validation at startup
- [ ] Bucket configured with versioning + immutable retention (manual prereq — document in README)
- [ ] `upload()` returns handle + sha256; file stored at `{owner_kind}/{owner_id}/{handle}`
- [ ] `signedUrl()` issues time-limited URL (default 15 min)
- [ ] Vendor STK change evidence upload works end-to-end
- [ ] PR quotation attachment works end-to-end
- [ ] Attachment list UI component (`.attach-list`, `.attach-item`) rendered on entity detail pages
- [ ] Removing an attachment from a draft entity is allowed; on submitted entity it is NOT (append-only intent — audit trail)
- [ ] Integration test: upload → store → retrieve via signed URL; same file uploaded twice returns same SHA256

## Design references

**Components reused:** `.attach-list`, `.attach-item`, `.btn.ghost`
**Tokens used:** `--soft`, `--ink`, `--muted`, `--danger`
**New components/tokens:** none

## Blocked by

- Slice 5
