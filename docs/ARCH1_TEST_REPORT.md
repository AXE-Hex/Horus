# ARCH-1 Test Report

Test outcomes and build results are recorded after the final validation pass. The navigation-specific widget tests cover:

- five stable compact destinations and unique labels;
- navigation rail at medium width;
- persistent sidebar at expanded width;
- URI-to-domain selection for Feed, Messages, Courses, Registration/University, Digital ID and Settings/More;
- route-map coverage for all 59 A0C routes;
- active-role-only default Feed admission and resolver fallback behavior;
- preservation of the Feed branch's local state when switching to Messages and back;
- identical primary destination count for student, professor and dean fixtures;
- Arabic RTL direction and localized navigation labels;
- Light and Dark theme construction;
- retained legacy dashboard route rendering;
- real GoRouter route-tree construction, including the retained professor dashboard path.

Existing route-guard and route-argument recovery tests cover unauthorized route denial and missing required payload behavior. The S1 registration and schedule-builder tests remain part of the full suite. Widget tests are not runtime E2E evidence.

| Check | Result |
|---|---|
| `dart format --output=none --set-exit-if-changed .` | PASS — 294 Dart files checked |
| `dart analyze` | PASS |
| `dart run custom_lint` | PASS |
| Targeted ARCH-1/auth/S1 tests | PASS — 49/49 |
| Full `flutter test` | PASS — 159/159; DS1 baseline was 138/138 |
| Android debug APK | PASS |
| Android release APK | PASS |
| Android App Bundle | PASS |
| Web build | PASS |
| Linux debug build | PASS |
| Linux release build | PASS |
| `git diff --check` | PASS — final check after documentation generation |

Runtime phone/desktop checks are not represented by these source/widget tests. `flutter devices --machine` could not start the ADB daemon (`Operation not permitted` while binding its local listener), so attached-device runtime verification was unavailable; all requested artifact builds passed.
