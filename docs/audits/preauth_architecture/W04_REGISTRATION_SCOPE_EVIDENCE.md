# W04 registration scope isolation — 2026-11-04

## Verified defect and correction

The real registration screen retained college A course records after the same authenticated student changed to college B. The original regression failed before production changes (`/tmp/horus-v4-w04-registration-scope-red.log`). Existing root routing keys the shell by user ID, so that routing did not invalidate this same-user scope change.

A feature-owned Riverpod scope revision now keys the existing registration editor by principal, college, department, ordered roles and sorted permission codes. Same-account identity loading hides and excludes the editor from focus without discarding the draft; readiness with the same context restores it. Different contexts, terminal identity failures and scope round trips invalidate the editor. This is presentation cache isolation, not a new authorization model. Existing RPC/RLS rules remain authoritative.

Sequential reads, capacity events, confirmation completion and error effects check the captured scope before continuing. Existing form, server-clock, confirmation, localization, visual layout and backend contracts remain in place. Server data still lives partly in widget fields: ARCH-MODULE-SCHEDULE-STATE-001 remains pending; this bounded correction does not certify Riverpod ownership globally.

## Verification

- Initial real screen/repository HTTP-boundary regression: FAIL before repair, PASS after repair.
- Stronger deterministic cases: same-scope refresh preserves selected course; loading hides private content; college change clears records/draft; same-frame scope round trip clears draft; delayed previous-scope course response cannot continue the read chain or overwrite current content.
- `flutter test --no-pub --reporter expanded test/features/enrollment test/features/academic/schedule_builder_identity_test.dart`: **29 passed**, exit 0 (`/tmp/horus-v4-w04-enrollment.log`).
- `flutter analyze --no-pub`: no issues, exit 0 (`/tmp/horus-v4-w04-analysis.log`).
- `dart run custom_lint`: no issues, exit 0 (`/tmp/horus-v4-w04-lint.log`).
- Changed Dart files formatted. No production/backend/database/device verification claimed. No migrations, dependencies, hosted writes, commits or publication.

## Preservation and skill use

Exact pre-edit dirty source and regression fixture archived in the existing private evidence directory as `v4-staged/registration-scope-before-2026-11-04.tar.gz`. No unrelated local changes discarded. Codebase-design informed the feature-owned scope seam; clean-code-guard reviewed scope-only responsibilities and existing dependency reuse; test-guard reviewed real state/repository use and HTTP-only substitution. No new skills installed.

## Source fingerprints

- `lib/features/enrollment/presentation/screens/registration_screen.dart`: `1a5120c73a7d3a32616b538f61c03cef304fe8828239e38b38b2cff0ec5fc50e`
- `lib/features/enrollment/presentation/providers/registration_scope_provider.dart`: `c4192425f6bf605313a1b6f6700c87e9bc180606e021232f0f225dd1d9955cb4`
- `test/features/enrollment/registration_identity_test.dart`: `e5ed884ce5d454ecf23e98db27874b0258d8e5e6f0d4f51fc9b3ff837b4540d1`

## Canonical scope-owner reconciliation

The feature-local scope provider was moved to `lib/core/auth/authenticated_ui_scope_provider.dart` after grade editing became a second verified consumer. The former path/fingerprint above records its earlier verified location. Registration regressions passed again with the canonical shared owner. See W04_GRADE_SCOPE_EVIDENCE.md.
