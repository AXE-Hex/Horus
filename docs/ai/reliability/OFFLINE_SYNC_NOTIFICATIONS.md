# HORUS — Offline State, Durable Writes and Notification Delivery

> Applies when changes touch messaging, notes, tasks, schedule, attachments, enrollment drafts or notifications. Do not assume all functionality is already implemented. Respect the latest verified receipt behavior and authoritative server contracts.

## Safe offline behavior and write ordering

Separate **drafts** from **explicitly user-initiated pending sends**; a text draft must never be automatically transmitted. For a feature supporting offline writes, define a durable per-account, per-conversation/task outbox with stable client-generated operation IDs, idempotency keys, retry classification, exponential backoff with jitter, bounded retry attempts, cancellation and conflict resolution. Do not let stale account jobs or cross-account caches submit on behalf of a different identity.

Handle duplicate/reordered Realtime events, reconnect fetch gaps, process recreation, clock skew, stale auth, role revocation, removed group membership and signed URL expiration. Persist only the minimum sensitive material, protected by actual supported platform storage; avoid plaintext message/academic records in shared preferences. Server transactions and constraints enforce true idempotency and academic invariants; Flutter optimistic updates are provisional.

Where writes have irreversible effects (enrollment, final grades, payment, account permissions) **do not queue automatically without a separately approved business protocol**. Display pending/failed states honestly. Keep recipient receipt semantics: INSERT is not delivery, read acknowledgement is explicit, and private per-recipient timestamps and no-history-reset behavior remain intact.

## Background work and push notifications

Define an OS-aware contract for Android, iOS, web and desktop rather than claiming one common background runtime. Identify which platform supports and permits local notifications, push permission prompts, background fetch, periodic tasks, real-time sockets and cold-start deep links.

For remote push, evaluate the **currently configured delivery stack** first. **FCM/APNs** may be needed on native platforms, but must not be installed merely because they are common. Keep private content out of lock-screen payloads by default; verify permission/consent, device-token registration and revocation, tenant-scoped fanout, deduplication, delivery windows, retry, timezone/DST adjustments, quiet hours where applicable, and user-visible navigation when notification is tapped.

Notification content for lectures/sections must come from a trusted source and include course/type/start time/location only when authorized and available; never fabricate a room or infer schedule dates. Synchronize edits/cancellations, avoid duplicates and verify behavior after sign-out/account switch.

## Attachment recovery

Use authorized media upload sessions, MIME/size validation, least-privilege Storage paths, bounded progress, resume/retry only where supported, cancellation, expiry handling, private previews, quarantine/scanning where the approved infrastructure supports it, and membership revocation. Do not treat signed URLs as permanent authorizations. Keep upload state separate from message delivery receipts.

## Verification scenarios

1. Network disconnect before send, while upload is active, and after the backend commits but before the client receives acknowledgement.
2. Repeated retry, duplicate client operation ID, network flapping and background/resume.
3. Full process restart and device reboot where supported; no unconsented sends.
4. Rapid account switching, role revocation, session expiry and removed group/course membership.
5. Offline message search/draft display vs verified server search; no false 'no matches' on RPC failure.
6. Reordered/duplicate Realtime events and reconnect backfill without history reset or unread corruption.
7. Push permission denied, token rotation, notification tapped from terminated state, scheduled time change, timezone change and duplicate event delivery.
8. Temporary backend missing-RPC or schema mismatch: typed error, safe compatibility behavior and no unauthorized hosted schema changes.

All status statements must separate client UI readiness, local test proof and hosted delivery verification.
