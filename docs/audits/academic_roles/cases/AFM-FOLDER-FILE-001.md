# AFM-FOLDER-FILE-001 — Verified private draft images

**VERIFIED_DONE** for attaching PNG and JPEG files to selected private course draft folders.

In Course Materials, an assigned TA can open Draft folders, select an owned folder, open Draft files, and choose a PNG or JPEG up to 5 MiB. The same request ID is reused when retrying within the open dialog. The typed repository refreshes the selected folder only after the server confirms the attachment. The existing protected image viewer uses a 60-second signed URL and hides the preview when the account scope changes. The picker, validation, and loading states use the existing four Slang locales.

The Edge handler verifies the caller’s live session, course and college scope before accepting bytes. It uses the same bounded PNG/JPEG structural checks as chat. It reserves an immutable descriptor and SHA-256 digest, writes through trusted server credentials to the private `academic_drafts` bucket, and confirms Storage MIME and byte count. Only ready records can be listed or signed. Confirmation and the audit receipt share a transaction. A composite foreign key binds the visible attachment to the exact owner, course, and folder. Repeated confirmation produces one visible row and one receipt.

## Evidence

- Clean isolated replay applied 97 migrations. At this checkpoint `supabase test db` passed 45 suites and 1,640 assertions. The new suite covers 17 checks, including denied direct insertion, missing/wrong Storage metadata, publication to the selected folder, idempotent finalization, audit confidentiality, and access removal when an assignment ends. `supabase db lint --local --level error --fail-on error` passed.
- The real cached Edge runtime and isolated GoTrue, PostgREST, and Storage passed 19 scenarios, including malformed bytes, an unsupported format, excessive size, an anonymous caller, student and same-course professor denial, concurrent duplicate requests, byte-for-byte PNG/JPEG reads, signed link expiry and denied cross-owner signing. [Local API outcomes](../evidence/2026-11-26/draft_upload_auth_api.log)
- Chromium on Flutter Web used a synthetic TA session, a real browser file chooser, a PNG upload to the Edge entry, a scoped list refresh and a private preview request. [Tablet empty folder](../evidence/2026-11-26/draft_empty_768_en_dark.png) · [Phone attachment](../evidence/2026-11-26/draft_uploaded_390_en_dark.png) · [Phone preview](../evidence/2026-11-26/draft_preview_390_en_dark.png) · [Desktop preview](../evidence/2026-11-26/draft_preview_1440_en_dark.png)
- `flutter test --no-pub --reporter expanded test/features/academic` passed 242 tests, including Arabic at 320 px and 200% text. Flutter analysis, custom lint, design resources, and Web, Android debug, and Linux debug builds passed. The five existing chat content assertions also passed using a Node adapter for their test registration.
- Applied the Supabase and PostgreSQL skill instructions to the private Storage review, versioned migration, scoped grants, and local integration checks. Applied Flutter Widget Testing to the selected-folder and narrow RTL checks. Applied Clean Code Guard to reuse the byte validator, existing image viewer and typed repository without adding dependencies.

## Limits

The verified workflow handles one PNG or JPEG at a time. Structural inspection does not establish that an image passed malware scanning. A previously issued signed URL can remain usable until its short expiry. Interrupted uploads stay hidden and retry with the same descriptor while the dialog remains open. Cross-restart recovery and a cleanup policy for abandoned staged objects remain pending. Native build checks do not establish physical device picker operation. Publication and other content formats are tracked separately. Hosted data and institutional decisions were excluded from this batch.

[Upload migration](../../../../supabase/migrations/20261126051921_academic_verified_draft_uploads.sql) · [Upload SQL checks](../../../../supabase/tests/academic_verified_draft_uploads.test.sql) · [Edge handler](../../../../supabase/functions/academic-draft-upload/server.ts)
