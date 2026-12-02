# W04 course-upload draft ownership — 2026-11-10

The actual dialog retained private filenames and title drafts across account, college, same-frame account round-trip and course-resource changes. Private data also remained visible while Auth refreshed. A real picker/file/repository/HTTP control successfully uploaded one storage object and one metadata row; five context cases then failed against the original source. A separate immediate-double-tap case reproduced two uploads where one was expected.

The existing canonical UI-scope listener and a local resource/draft revision now clear obsolete form state and reject stale asynchronous picker/read/completion effects. Same-account Auth refresh hides private fields while preserving the draft. Course selector state restores a valid selection when its existing provider reloads. Upload arguments and the repository are captured before asynchronous file reading; readiness/ownership are checked before dispatch. The action enforces its existing busy flag, so rendering delay cannot dispatch a duplicate upload. Public widget constructor/stateful API, size/type/backend checks, storage/metadata contracts, routes and normal ready-state design are retained. A render helper keeps one existing busy PopScope around both ready and loading views.

## Verification

`flutter test --no-pub --reporter expanded test/features/academic/course_file_upload_draft_test.dart test/features/academic/course_file_repository_test.dart test/features/academic/course_workspace_screen_test.dart`: **36 passed**, exit 0 (`horus-v4-course-upload-all-2026-11-10.log`). Nine new UI variants cover valid upload, immediate double tap, active-upload Auth refresh, account change, college change, same-frame round trip, draft refresh, manual course-selector refresh and parent course-resource update. The compact refresh case uses 320px, Arabic RTL and 200% text; no overflow/exception is accepted. Successful controls use the actual SDK/repository with native picker and HTTP substitutions, real temporary-file I/O and real typed identity/records. They are not live Storage/RLS/Auth/API verification.

The new loading branch initially omitted the old Back guard. Review consolidated it before signoff. The first test incorrectly interpreted Navigator.maybePop's handled-result boolean; corrected it to observe actual dialog retention after starting and advancing the route transition. A controlled temporary UI-only missing-guard mutation then failed the corrected assertion, and original source was restored byte-for-byte in a guarded finally block before the passing run. An earlier incomplete-transition probe did not catch the mutation; it is not reported as valid red evidence. No authentication or RLS policy was weakened. Original temporary mutation backup and restoration hash remain in private evidence.

Initial fixture errors (shared field label placement/type and route-animation timing) were corrected without changing acceptance assertions; those setup failures were not functional evidence. The valid-upload control passed before the draft repair. Final analysis/custom lint report zero issues; centralized resource/localization checks pass. No new dependency or generated source changes were needed.

## Limits and remaining scope

The prior full **1001-pass** suite and Web/Android builds precede this additional repair; they are not promoted to it. Native chooser interaction, real hosted authorization, in-flight storage-to-metadata account switching, server orphan cleanup and broad Riverpod workflow ownership remain separately unverified. The presentation guards do not revoke a request already sent to the repository or establish backend idempotency. No database, hosted service, release version, commit or deployment changed.

Pre-edit source: private `v4-staged/course-upload-draft-before-2026-11-10.tar.gz`; detailed logs under `v4-staged/course-upload-2026-11-10/`. Diagnosing-bugs informed paired red/green controls and async/animation diagnosis; test-guard informed actual external effects and mutation validation; codebase-design/clean-code-guard informed the existing scope seam, immutable captured inputs and a single busy guard owner; code-security informed account-bound private draft handling while keeping backend authorization authoritative.

Every global technology, architecture and independent SOLID gate remains OPEN; this is a bounded verified correction, not a whole-file/module signoff.

## Fingerprints

- `lib/features/academic/presentation/widgets/course_file_upload_dialog.dart`: `53dce011e1d66ad31b4ebea9c97cf9b26308eb36584a482a10925b62f08a3fd6`

- `test/features/academic/course_file_upload_draft_test.dart`: `875bcd95601c026363e21aa8d7c2f8882ba561324580814057c5f838b9f35825`
