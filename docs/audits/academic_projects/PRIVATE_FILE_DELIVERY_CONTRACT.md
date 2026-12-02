# Academic project private-file delivery — implementation boundary

Status: IMPLEMENTED_UNVERIFIED (client metadata only). No migration or live bucket has been created.

The current public.submit_academic_project(uuid,jsonb) rejects required file deliverables and accepts only text/link answers. Preserve that guard until a trusted file contract is implemented.

## Remaining private storage contract

- Independently validate file_constraints (allowed_extensions, max_bytes) when saving projects; legacy absence does not authorize arbitrary files. Fixture limits of 15 and 50 MiB are proposals only.
- Bind an opaque server-issued upload reservation to the authenticated leader, current eligible team, project, deliverable and deadline. Recheck scope and lifecycle at finalization.
- Use a dedicated private bucket. Separately authorize uploads and committed reads. Deny overwrites and cross-team enumeration. Recheck current membership or manager scope before issuing signed URLs.
- Verify actual size, content type and file bytes on a trusted boundary. Do not treat arbitrary paths, links, extensions or client MIME as proof of upload.
- Atomically bind finalized attachments to submission revisions under the existing project lock. Preserve text/link RPC compatibility. Reconcile abandoned uploads without deleting referenced files.
- Enable the Flutter picker and upload only after backend authorization and capability are verified. Reuse file_selector and existing scoped provider patterns, not course-material paths.

## Verification

Clean replay and allow/deny pgTAP cases: anonymous, wrong team/college/deliverable, revoked member, nonleader, expired deadline, invalid size/format, cancellation, arbitrary path, overwrite, revision retry, manager read, eligible teammate read and former teammate denial. Verify web/mobile/desktop and account switching.

Supabase CLI, PostgreSQL, Flutter and Dart were unavailable in this session. No migration has been generated or executed. Client metadata is not a verified server policy.
