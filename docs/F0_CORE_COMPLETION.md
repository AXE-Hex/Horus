# F0 Core/Foundation Completion Record

## Scope and starting point

F0 is limited to shared authentication/session state, role and permission
resolution, guarded navigation, safe common errors and repository helpers,
and reusable validation infrastructure. It does not complete role/domain
screens or implement SEC1 session/device revocation. The four completion
census documents were committed before implementation.

- Starting branch: `feat/f0-core-foundation`
- Starting commit: `dbe1e62c0e2ee9550ef018b442941bcc18a7c75d`
- Parent baseline: `232211abd108e7acc252c5007f6d473f33de6eb1`
- Work branch created from the committed four-document audit state.
- The local development database was reset and validated; no production
  migration or remote database was modified.
- F0 implementation commits before the final report:
  - `047fc37 fix(core): normalize repository and application errors`
  - `3baa875 fix(auth): unify session and identity lifecycle`
  - `8bf7b4c fix(router): guard capabilities and recover missing arguments`
  - `98338a5 test(core): add role and route contract coverage`

## Changes made

- `AuthState.phase` is the canonical derived lifecycle (`initializing`,
  `signedOut`, `loadingIdentity`, `ready`, `noRole`, `inactive`, `banned`,
  `missingProfile`, `failed`). Permissions are cleared while changing
  identities and immediately on logout. Session restore, auth refresh and
  authorization reload use the same controller/provider.
- Auth lookups use the injectable `supabaseClientProvider`, preserve the
  Supabase Auth source of truth, validate profile identity, resolve active
  canonical role assignments, and load permission codes only after role
  assignments. No mock identity, service role client, or client-side role
  creation was added.
- Typed route capabilities map shared routes to canonical permission enum
  values. Public/protected routing fails closed on unmapped protected paths;
  role gates remain UX only. Missing required `state.extra` now produces a
  recoverable route state instead of an unchecked cast.
- `AppErrorMapper` normalizes Auth, PostgREST, Storage, timeout, socket,
  validation, authorization, conflict and unknown failures to safe semantic
  errors. Shared repository operations validate identifiers and pagination,
  retain authorization failures, and report zero-row writes instead of
  treating them as success.
- `AppAsyncState` standardizes loading, success, empty, recoverable-error and
  forbidden phases for later feature work.
- Added `integration_test/support/horus_harness.dart` as a reusable local-only
  integration harness and `verify_role_route_matrix.py` as the CI role/route
  contract check.
- Updated user-facing error handling at the shared auth/profile/feed/invoice
  boundaries touched by F0; this does not claim that every feature screen has
  adopted the async/error contract.

## Baseline before source edits

| Check | Result |
|---|---|
| Branch / HEAD | `restore-ui-pre-edit-safe` / `232211abd108e7acc252c5007f6d473f33de6eb1` |
| `flutter --version` / `dart --version` | Flutter 3.47.5 / Dart 3.13.4 |
| Online `flutter pub get` | Failed because pub.dev DNS/network was unavailable |
| Offline dependency resolution | Passed from local package cache |
| Dart format check | Passed, 259 files checked, no modifications |
| `dart analyze` | Passed, no issues |
| `dart run custom_lint` | Passed, no issues |
| Flutter tests | 91 passed |
| `git diff --check` | Passed |
| Fresh local Supabase reset and seed | Passed, all 23 repository migrations applied |
| pgTAP | 8 files, 280 assertions passed |
| Database lint | Passed with `--fail-on warning` |
| Storage/API checks | Passed, including cross-owner and guest restrictions |
| Development accounts | 12/12 authenticate and match canonical roles |

## Current verification

Update this section with final F0 results before merging or beginning another
package. Do not interpret these shared foundation checks as screen completion.

- Flutter tests: **105 passed** on the final `flutter test --no-pub --coverage`
  run (14 added over the historical 91 baseline). Coverage file:
  `coverage/lcov.info` (**2,874 / 15,300 lines; 18.8%** repository line
  coverage; no F0 threshold was configured).
- `dart format --output=none --set-exit-if-changed .`: passed, 266 files,
  unchanged.
- `dart analyze`: passed with no issues.
- `dart run custom_lint`: passed, no issues.
- Local role-route contract: **21 roles × 47 protected routes**, 30 permission
  codes, 10 public routes; all 58 declarations classified and the explicit
  guest/parent/recruiter/professor/lecturer/TA negative contracts passed.
- Development account check after fixture audit update: **12/12** passed for
  Auth, expected canonical role and database-resolved permission grants; guest
  has zero grants, and the seeded guest's rector metadata is rejected.
- Android debug: passed, `build/app/outputs/flutter-apk/app-debug.apk`.
- Android release: **failed** during `:image_picker_android:lintVitalAnalyzeRelease`,
  with a Lint `CommentDetector` `NoSuchMethodError` for
  `java.util.List.removeLast()` under the configured JDK 17. JDK 25 was tested
  as a Gradle runtime, but that installed runtime-only package lacks `javac`
  and Gradle rejected it as a Java compiler toolchain. Flutter's JDK setting
  was restored to Temurin 17.0.20.1. No lint checks were disabled and no
  Android build configuration was altered.
- Web release: passed, `build/web`.
- Linux debug and release: passed,
  `build/linux/x64/{debug,release}/bundle/horus`.
- CPH2239 runtime check: not run; `adb devices -l` returned no attached
  devices.
- Final local Supabase reset: passed; all **23** repository migrations replayed
  and seed applied.
- Final pgTAP: **8 files, 280/280 assertions passed**.
- Final database lint: passed with `--fail-on warning`; no schema errors.
- Final Storage/API checks: passed, including cross-owner upload/delete
  denial, guest REST restrictions, owner deletion, typed projection checks,
  student seeded reads, and anonymous RPC denial.
- Final development-account verification: **12/12** passed.
- Final role-route verifier: **21 × 47** role/protected-route combinations
  checked; 30 permissions and all 58 route declarations match.
- Final `git diff --check`: pending before commit.
- Migration drift: documented in `MIGRATION_DRIFT_ANALYSIS.md`; no migration
  was changed.
- Final source diff whitespace check: passed (`git diff --check` across the
  F0 branch changes).
- Live Horus app sign-in/logout/re-login was not run. Fixture authentication
  and database authorization passed, but the integration harness is a
  reusable foundation only and no Android device was attached for a live
  session test.

## Remaining verification limits

The existing 58 production screens were not individually converted to
`AppAsyncState` and were not end-to-end exercised as part of F0. Shared auth
and route behavior has focused contract tests, but a live sign-in/logout cycle
needs a local integration runner/device. The 12-account script checks Auth success,
expected canonical role, role permission presence, and adversarial guest
metadata; pgTAP remains the authoritative test for permission-resolution and
self-elevation rejection. No user-facing screen is marked complete by this
record.

## F0 status

**F0 is not complete.** The release build gate is failing in the
third-party Android lint analysis, and the requested CPH2239 runtime check
could not run because no device is attached. All other listed foundation,
Flutter test, local database, Web and Linux gates above passed. Do not begin
S1 until the Android release failure is resolved and the device smoke test is
performed when the device is available.
