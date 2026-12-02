# HORUS — Private Storage, Media, and Realtime

## Storage access rules

- Treat object storage paths/URLs as possible sensitive metadata. Private-by-default for personal academic, message, project, staff and financial files.
- Validate type, maximum size, object count, content disposition, ownership and authorized target scope **before** accepting a file. Do not trust a filename or client MIME claim alone.
- Generate short-lived signed URLs only for an authorized viewer and purpose. Verify expiry, membership revocation and sharing access when scope changes.
- Never persist permanent public URLs for private objects as a workaround to simpler UI rendering.
- Keep preview/download/share flows permission-aware; avoid accidentally making storage public through thumbnail, CDN, cache or image-picker paths.
- Handle upload progress, cancellation, retries, partial failure and cleanup of orphaned objects; avoid duplicate attachments on retried requests.
- Use Flutter web-safe upload primitives on web; do not assume `dart:io File` exists on every target.

## Scoped and protected attachments

- Validate resource membership and viewer permissions for both metadata and underlying object access.
- Check uploads and downloads separately; a user allowed to read a message is not necessarily allowed to modify or redistribute a file.
- Reevaluate access after a user leaves a group, switches university, loses assignment or is removed from a project.
- File previews should not leak hidden identifiers, private file names or signed access tokens into logs, URLs, analytics or external trackers.

## Realtime subscription security

- Subscribe to **the smallest authorized scope**. Do not open a whole-user-population/whole-database feed merely to simplify client refresh.
- Confirm the actual Realtime channel/server authorization model; RLS semantics may differ across tables and broadcasts.
- Handle subscribe/unsubscribe/dispose and reconnect, backoff, missed events, ordering, deduplication and session refresh.
- Stop or invalidate subscriptions on logout, account change, role revocation, membership removal and tenant switch.
- Never assume that Realtime delivery equals durable delivery/read status. A read receipt is a separately authorized state transition.
- Avoid echo loops and double notifications when source records arrive by both API refresh and Realtime.

## Notification implications

- Create notifications only from source-backed events; use a stable event/recipient identity to prevent duplicates.
- Do not send confidential grades, message bodies or sensitive records into public push payloads where device previews could expose them; apply privacy-aware payload policies.
- Honor opted-in reminder windows, course/room/start-time labels and correct target deep links. Do not fabricate a location when data is absent.

## Tests

1. Valid scoped member can upload/view permitted object.
2. Same role but wrong institution/course/group cannot enumerate, sign or fetch it.
3. URL expiry, revocation and identity switch prevent stale private display.
4. Malformed/oversized/disallowed files are rejected.
5. Cancel, retry, partial upload and orphan cleanup behave safely.
6. Realtime subscribe/reconnect/revocation avoids stale or duplicate private events.
7. Verify web/mobile/desktop file paths where functionality exists.

If access cannot be proved in an isolated test environment, mark the behavior UNVERIFIED; do not report it production safe.

## Platform and account boundaries

Use correct platform-compatible upload/preview paths across Flutter mobile/web/desktop; a `dart:io` dependency cannot be assumed on web. Signed URLs are sensitive and expiring; account changes must invalidate cached URLs and in-flight previews. Realtime channels must unsubscribe/dispose on logout, role revocation and owner/scope changes; test reconnect and duplicate delivery.

## Media and event consistency

- Validate file signatures/types and sizes at trusted boundaries; sanitize filenames and metadata, enforce scoped object paths, revoke stale access and clean orphaned uploads safely.
- Ensure upload cancellation/failure cannot leave a misleading committed UI state. Handle web-safe bytes/streams instead of assuming `dart:io` is available.
- Authorize subscribe, replay, reconnect and read-back paths; deduplicate events and handle ordering, offline/resume, revoked memberships and background lifecycle.
- Treat Realtime events as change signals when authoritative state is uncertain; re-fetch protected records through authorized contracts rather than trusting arbitrary event payloads.

## Reliable media and Realtime delivery contracts

- Validate file type, content sniffing as appropriate, size and destination at the backend boundary; do not trust extensions or client-provided MIME alone.
- Keep private objects private by default; use scoped short-lived access, revocable membership and bounded previews/downloads. A previously issued signed URL may remain valid until expiry—design access duration accordingly.
- Storage workflows need explicit upload progress, cancellation, retries, interrupted uploads, orphan cleanup, metadata revisions and multi-device race handling where relevant.
- Realtime consumers should subscribe to **small authorized scopes** and gracefully handle reconnect, backfill, missed events, duplicate events, ordering and role revocation. Do not assume delivery is exactly once.
- Prevent duplicate notifications/read receipts/side effects using server-issued event IDs or operation keys where supported. Avoid logging media bodies or private message payloads.
- Test web/mobile/desktop upload implementations separately where used: no blanket `dart:io File` assumptions on web.

## Background notification and offline attachment reliability

Apply `../reliability/OFFLINE_SYNC_NOTIFICATIONS.md` to private upload/retry, signed URL expiration, safe per-account outbox, receipt versus delivery semantics, event deduplication, and OS-specific push/background behavior. FCM/APNs are candidate integrations **only when approved and required**; do not infer installed push infrastructure or promise guaranteed OS delivery. Use `../security/SECURE_DEVELOPMENT.md` for private-media data classification, retention, credential boundaries and abuse controls.
