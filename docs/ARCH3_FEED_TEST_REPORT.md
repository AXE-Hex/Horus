# ARCH-3 Feed Test Report

## Results

- Full Flutter suite: **172/172 PASS** (baseline 166; six new pagination/screen migration test cases).
- Feed presentation tests: **9/9 PASS**.
- `dart analyze`: PASS.
- `dart run custom_lint`: PASS.
- `dart format --output=none --set-exit-if-changed .`: PASS, 297 files checked, zero changes.
- `git diff --check`: recorded after documentation generation.

New coverage includes bounded paging and overlap deduplication, incremental failure/retry retaining content, refresh offset reset, offset adjustment after a created post, readable constrained post layout, unavailable no-op control labels, creation permission visibility, and Arabic RTL/dark rendering. Existing ARCH-1, ARCH-2, auth, and S1 suite tests ran in the full suite. These are unit/widget/repository tests, not runtime E2E.

## Build and device results

- Android debug APK: PASS.
- Web: PASS.
- Android release APK: PASS.
- Android App Bundle: PASS.
- Linux debug: PASS.
- Linux release: PASS.
- Device runtime: BLOCKED. `adb devices -l` could not start the local ADB daemon because binding its local socket was denied by the environment. The sandboxed Android build first failed at Gradle wildcard binding; rerunning through the permitted elevated build path succeeded.

The Android debug/release/AAB and Web/Linux targets were built locally. No production service or Supabase environment was used.
