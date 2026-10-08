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

Do not interpret these shared foundation checks as screen completion.

- Final verification branch: `feat/f0-core-foundation`.
- This Android-release/device closure started at
  `cd6e4d7647e51a40a8003cdbeb375822453ea5af` with a clean working tree.
- Focused repair commit: `717a55a` (`fix(android): update AGP for JDK 17
  release lint`). The final verification record is committed separately after
  this repair.
- Android build plugin: AGP **9.3.1 → 9.3.2** in
  `android/settings.gradle.kts`; Gradle **9.5.0**, Kotlin plugin **2.4.20**,
  and JDK **17.0.20.1 Temurin** remain unchanged. Flutter and the release lint
  task were verified using the Flutter-configured Temurin JDK 17. The host's
  default `java` command is a separate JDK 25 runtime and has no `javac`; it
  was not used for the Android build.
- `:image_picker_android:lintVitalAnalyzeRelease --stacktrace`: passed on
  AGP 9.3.2 with JDK 17; the prior `List.removeLast()` / `CommentDetector`
  failure did not recur. No lint check was disabled or suppressed. AGP 9.3.2
  includes the upstream fix for issue 522845800 in the [Android Gradle Plugin
  9.3 release notes](https://developer.android.com/build/releases/agp-9-3-0-release-notes?hl=id).
- `flutter pub get`: passed; no dependency versions were intentionally
  upgraded. The earlier unprivileged DNS attempt failed inside the sandbox;
  this final run completed with network access.
- `dart format --output=none --set-exit-if-changed .`: passed, **267 files**,
  unchanged.
- `dart analyze`: passed with no issues.
- `dart run custom_lint`: passed with no issues. A first concurrent invocation
  collided with Flutter's cache stamp update; the standalone rerun passed.
- `flutter test --coverage`: **105/105 passed**. Coverage is **2,874 / 15,300
  lines (18.8%)** in `coverage/lcov.info`.
- `git diff --check`: passed before the focused Android commit; final check and
  clean status are recorded in the closing commit/report.
- Local role-route contract: **21 roles × 47 protected routes** checked;
  **30 permissions**, **10 public routes**, and all **58 GoRouter declarations**
  accounted for. The guest, parent, recruiter, professor, lecturer, and TA
  negative contracts passed.
- Local development accounts: **12/12** passed Auth, canonical role,
  permission, and metadata checks. Guest has **0 grants**; adversarial guest
  role metadata remains rejected.
- Fresh local Supabase reset: passed; all **23 migrations** replayed and the
  local seed applied. No remote/production database or migration was changed.
- pgTAP: **8 files, 280/280 assertions passed**.
- Database lint: passed with `--fail-on warning`; no schema errors.
- Storage/API checks: passed, including disallowed and oversized avatar upload
  rejection, cross-owner access denial, guest REST restrictions, typed row
  projections, seeded student reads, and anonymous RPC denial.
- Android Debug: passed; APK at `build/app/outputs/flutter-apk/app-debug.apk`
  and installed/run on CPH2239 (`6HAU5PW8U8NVVCR4`).
- Android Release APK: passed with release lint enabled;
  `build/app/outputs/flutter-apk/app-release.apk` (90.8 MB).
- Android App Bundle: passed;
  `build/app/outputs/bundle/release/app-release.aab` (87.7 MB). The existing
  local signing configuration was used; no credentials were added.
- CPH2239 debug runtime: **startup and splash/welcome passed; login passed**
  against the local development fixture; authenticated Home loaded the
  **Regular Student** role; **logout passed** and returned to Login with the
  prior input cleared; **re-login passed** and restored the authenticated Home
  destination and role. The protected page did not remain visible after
  logout. No Flutter exception, auth failure, missing asset/font, or process
  crash was found in the checked device logs. The device emitted vendor frame
  delay/`ANR_LOG` warnings during first startup but recovered and accepted
  interaction. The debug Feed screenshot showed existing small RenderFlex
  overflow indicators (up to 3.9 px) in post cards; this unrelated feature UI
  defect is recorded for later domain work and was not changed in F0.
- CPH2239 release runtime: not executed; the required debug authentication
  cycle passed, and release APK/AAB build checks passed.
- Web release: passed, `build/web` (verified before this Android-only change).
- Linux Debug and Release: passed,
  `build/linux/x64/{debug,release}/bundle/horus` (verified before this
  Android-only change).
- `flutter doctor -v` with device access: Flutter 3.47.5 / Dart 3.13.4,
  Temurin JDK 17 selected by Flutter, CPH2239 visible. Chrome is not installed
  and network-resource/ADB doctor probes fail only in the unprivileged
  sandbox; builds/device verification were run with the required access.
- Migration drift remains documented in `MIGRATION_DRIFT_ANALYSIS.md`; no
  migration or production migration history was altered.

## Remaining verification limits

The existing 58 production screens were not individually converted to
`AppAsyncState` and were not end-to-end exercised as part of F0. Shared auth
and route behavior has focused contract tests and the required live CPH2239
sign-in/logout/re-login cycle. The 12-account script checks Auth success,
expected canonical role, role permission presence, and adversarial guest
metadata; pgTAP remains the authoritative test for permission-resolution and
self-elevation rejection. The visible Feed overflow is outside the shared F0
foundation scope and remains for its later feature package. No domain screen
is marked complete by this record.

## F0 status

**F0 COMPLETE.** The JDK 17 Android Release APK, Flutter tests, local database
security checks, development accounts, role-route matrix, and required live
CPH2239 startup/login/logout/re-login flow passed. The separate pre-existing
Feed overflow is retained as a domain UI follow-up. Do not begin S1 until this
F0 closure is reviewed and separately authorized.
