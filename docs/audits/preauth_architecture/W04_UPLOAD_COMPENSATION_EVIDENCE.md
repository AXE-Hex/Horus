# W04 upload compensation integrity — 2026-11-10

## Reproduction and correction

The actual repository and locked Supabase SDK were exercised through substituted HTTP responses. The existing SDK-type check incorrectly treated every PostgrestException as proof that metadata was not stored. Six new cases reproduced unsafe storage DELETE after generic HTTP 500, connection failure 08006, statement-completion-unknown 40003, singular-response PGRST116, uniqueness conflict 23505 and an unknown code. Original valid/denied upload controls and five definite-rejection controls remained passing: **18 passed, 6 failed** before the repair.

The course-upload owner now compensates only explicit non-conflicting INSERT rejections: insufficient privilege (42501), not-null (23502), foreign-key (23503), check (23514), invalid input representation (22P02), and string truncation (22001). Unknown errors preserve the object and original exception. Same-account ownership checks remain mandatory for cleanup. Public method signatures, existing RLS denial handling, successful upload behavior, and no-compensation transport-failure behavior remain unchanged. No schema, RPC, storage policy or hosted service was changed.

The operation-specific rule remains within the existing feature repository rather than becoming a global error classification. No speculative layer or dependency was introduced. Test-guard review: only external HTTP is substituted; actual SDK/session/model objects and repository execution are used. These tests verify client compensation choices, not database rollback or actual persisted records. Clean-code-guard: clean.

## Verification

`flutter test --no-pub --reporter expanded test/features/academic/course_file_repository_test.dart test/features/academic/course_file_upload_draft_test.dart test/features/academic/professor_repository_compatibility_test.dart test/features/academic/course_file_actions_scope_test.dart`: **42 passed**, exit 0. Original tests retained. Eleven parameterized SDK-error variants cover six unsafe/unknown outcomes and five definite rejection controls; existing 42501 positive cleanup control remains. Formatting of both edited files: unchanged after formatter. Full current-source verification/build evidence is recorded separately in RUN_STATE.json, with durable logs under `v4-staged/compensation-verification-2026-11-10/`.

## References and limits

[Supabase error documentation](https://supabase.com/docs/guides/api/rest/postgrest-error-codes) distinguishes PostgreSQL errors from API errors. [PostgreSQL SQLSTATE documentation](https://www.postgresql.org/docs/current/errcodes-appendix.html) identifies connection and unknown-completion conditions separately from individual input and constraint rejections. [PostgREST error documentation](https://docs.postgrest.org/en/stable/references/errors.html) documents HTTP mappings and API response errors. Primary sources were checked through native Supabase documentation search and the web; installed SDK behavior was verified with the failing regression.

This conservative client repair can leave a private unreferenced object after an uncertain failure. Reference-aware backend cleanup, retention, transaction/idempotency guarantees and deployed authorization are not certified. No fabricated row-commit evidence, RLS verification or user-device execution is claimed. Existing protected work remains intact. No commit, push, deployment, hosted change, new dependency or release change.

Skills actually applied: diagnosing-bugs (paired real red/green reproduction), test-guard (external-effect assertions, real SDK/session values and data-driven variants), clean-code-guard (bounded feature ownership and original-error preservation), Supabase (current error/SDK contracts). Layout, localization-setup and integration-driver recommendations were excluded as irrelevant to this repository-only change.

## Current source fingerprints

- `lib/features/academic/data/repositories/professor_repository.dart`: `0506ecb51aa7415f2e37abc255ac3e8ef6ae4fe75dac2d8db0ff11820e8c1245`
- `test/features/academic/course_file_repository_test.dart`: `dd6eaa90ffd53f8b5a8bdba8c5a47778faa5c848e684e87a612534de2f8dbacc`

## Completed platform/regression checkpoint

Current compensation snapshot: **1026 full Flutter tests passed**, analysis/custom lint clean, 558 files formatted unchanged, architecture/resource checks passed. Web build passed (81.7 seconds); Android debug APK build passed (32.9 seconds). Both used the validated existing loopback client fixture. Durable nine-command exit codes/logs: `v4-staged/compensation-verification-2026-11-10/results.json`. These builds precede the later attendance selector correction; they are not a runtime, hosted or device verification claim.
