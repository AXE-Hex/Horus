# W04 upload API continuation owner — 2026-11-10

Actual SDK/repository HTTP-boundary tests reproduced four client continuation defects: metadata dispatched after switching account, metadata dispatched after logout, an old-account result returned after switching, and SQL-rejection cleanup dispatched with a different current account. Nine baseline/control cases passed; four new scenarios failed. This does not establish a deployed RLS bypass: HTTP substitution deliberately tests client workflow behavior independently of backend permissions.

The existing upload method now owns one initiating-user predicate. It rechecks after storage and metadata awaits, rejecting obsolete results with the existing localized SecurityException contract. SQL-rejection compensation proceeds only while the initiating account remains current; otherwise the original backend error is retained and no foreign-account delete is attempted. Same-user token refresh remains valid. Existing argument validation, MIME/size checks, object names, RPC/table shapes, error-response compensation rules and public return type remain intact. No new service or database policy.

## Verification

`flutter test --no-pub --reporter expanded test/features/academic/course_file_repository_test.dart test/features/academic/course_file_upload_draft_test.dart test/features/academic/professor_repository_compatibility_test.dart test/features/academic/course_file_actions_scope_test.dart`: **31 passed**, exit 0. Five new scenarios cover same-owner refresh, account switch/logout after storage, and changed-owner success/denial after metadata dispatch. Tests assert no stale metadata/delete, preserved active account, preserved denied response and no old-account result. All original compensation, uncertain-transport, signed-file and ownership-denial assertions remain.

`flutter test --no-pub --reporter expanded`: **1015 passed**, zero failures, exit 0 on this upload UI/API source snapshot. Analysis/custom lint: zero issues. Formatting: 558 files unchanged. Builds from the preceding 1001-test snapshot are not promoted; current-source build verification remains separate. Private red/focused/full logs are retained under `v4-staged/upload-api-2026-11-10/`.

## Limits

An already completed storage upload may remain private and unreferenced when its owner changes before metadata. The client deliberately avoids compensating with another user's credentials; server orphan cleanup and retention readiness remain unverified W13 work. These checks do not cancel a request already dispatched, prove atomic backend idempotency, cover every possible credential race, or certify hosted Auth/RLS/Storage. Ambiguous metadata-error compensation remains a separate typed-error/integrity review; the owner checks alone do not prove it correct.

No schema, hosted Supabase, dependency, release metadata, commit, push or deployment changed. Pre-edit source/test preserved in private `v4-staged/course-upload-api-owner-before-2026-11-10.tar.gz`. Diagnosing-bugs informed controlled await-boundary red cases; test-guard informed actual SDK/session state and external HTTP effects; code-security and clean-code-guard informed initiating-user binding and one private predicate without a new state framework. Global T01–T11, A01–A24 and the five SOLID obligations remain OPEN.

## Fingerprints

- `lib/features/academic/data/repositories/professor_repository.dart`: `53e9ddf2411897dcd1231b0123a7f61622bc3fd0f4594320dabdfa9f33bbad2e`

- `test/features/academic/course_file_repository_test.dart`: `0e74fd83079e50df92a8a02cb5ea421172fd6bae33d665e04468be2478aed648`
