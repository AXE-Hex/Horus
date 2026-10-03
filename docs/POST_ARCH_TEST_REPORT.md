# POST-ARCH Test and Validation Report

Validation was run against the post-cleanup working tree on branch `feat/s1-student-registration`, based on HEAD `56d54c57530f8f904f2a6aa077b9a0914f89cc7c`. The work was committed as `25d7b27` (source/tests) and `29f1ea7` (audit/evidence). No push was made.

## Automated checks

| Check | Result | Evidence |
|---|---|---|
| Dart format check | PASS | `dart format --output=none --set-exit-if-changed .` — 289 files, 0 changes |
| Static analysis | PASS | `dart analyze` — no issues found |
| Custom lint | PASS | `dart run custom_lint` — no issues found |
| Flutter tests | PASS | `flutter test` — 208/208 |
| Focused shell/navigation set | PASS | 56/56, including active shell breakpoints, domain navigation, route guards and redirects |
| POST-ARCH JSON/evidence validation | PASS | 5 JSON files; 7 domains; 64 route records; 59 screens; 274 actions; 0 empty callbacks; 0 unmapped |
| Whitespace/conflict check | PASS | `git diff --check` — no output |

The test suite includes source/widget coverage. It does not certify live backend flows, device accessibility, or runtime frame performance.

## Build matrix

| Target | Result |
|---|---|
| Android debug APK | PASS — `build/app/outputs/flutter-apk/app-debug.apk` |
| Android release APK | PASS — `build/app/outputs/flutter-apk/app-release.apk` |
| Android app bundle | PASS — `build/app/outputs/bundle/release/app-release.aab` |
| Web | PASS — `build/web` |
| Linux debug | PASS — `build/linux/x64/debug/bundle/horus` |
| Linux release | PASS — `build/linux/x64/release/bundle/horus` |

Gradle initially could not start in the restricted sandbox because its local file-lock service could not determine a usable wildcard IP. Retrying the local builds with the required sandbox network-interface access succeeded. These builds did not use production Supabase.

## Device runtime

`adb devices -l` found no attached devices. `DEVICE_RUNTIME = BLOCKED`; no runtime UX certification is claimed.

## Regression and scope

- Full Flutter suite remains above the 203-test baseline: 208 passing.
- The tests include primary shell, authorization/route, registration/Schedule Builder, Feed, Messages, Courses, University, Profile/More, localization/theme and reduced-motion coverage.
- Database/schema and production services were not modified or contacted.
- S2 and S3 were not started.
- The validated source tree is the tree recorded by commits `25d7b27` and `29f1ea7`.
- Unrelated logo files, user-admin forensic evidence and `flutter run.md` remain untouched and unstaged.
