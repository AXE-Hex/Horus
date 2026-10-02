# ARCH-2 Profile / More Test Report

## Focused widget coverage

- `test/features/settings/profile_more_workspace_shell_test.dart`: medium context pane and identity, compact full-width behavior, permission-filtered entries, Arabic RTL direction.
- `test/features/settings/settings_responsive_layout_test.dart`: Settings screen at 390, 768, and 1440 px, including no framework layout exceptions and bounded content width.
- Existing `test/core/router/route_guard_test.dart` covers route capability denial and auth-state refresh semantics.
- Existing `test/core/router/back_navigation_test.dart` covers direct-link fallback behavior. ARCH-2 preserves paths and existing route objects.
- Existing `test/core/navigation/primary_shell_test.dart` verifies all audited routes are in the domain map and that the router constructs the stateful shell. These checks also pass with the Profile / More shell nested.

## Validation results

- Full Flutter test suite: **166/166 passed**.
- Focused Profile / More and Settings responsive tests: **10/10 passed**.
- `dart analyze`: **passed**.
- `dart run custom_lint`: **passed**.
- `dart format --output=none --set-exit-if-changed .`: **passed**, 295 Dart files checked, none changed.
- `git diff --check`: **passed**.
- Android debug APK: **passed** (`build/app/outputs/flutter-apk/app-debug.apk`).
- Web build: **passed** (`build/web`).
- Android release APK: **passed** (`build/app/outputs/flutter-apk/app-release.apk`).
- Android App Bundle: **passed** (`build/app/outputs/bundle/release/app-release.aab`).
- Linux debug and release: **passed**.
- ADB: **blocked**; daemon startup was denied when binding its local listener (`Operation not permitted`), so device runtime was not available.

Widget tests are not device or full end-to-end tests. ADB availability is checked separately.
