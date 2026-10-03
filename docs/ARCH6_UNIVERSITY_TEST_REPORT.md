# ARCH-6 University Test Report

## Targeted test

`flutter test test/core/navigation/primary_shell_test.dart` — **30/30 passed**
after the University root migration. Coverage verifies the root in the shell,
University selection, phone-width grouped content, permission-hidden
operations for a student fixture, capability-visible operations for a dean
fixture, route navigation into Registration while retaining University
selection, compact/medium/expanded layouts, all five primary destinations,
Arabic RTL, and Light / Dark shell construction.

The first targeted run exposed the shared section header overflowing at phone
width. `HorusSectionHeader` now constrains title layout with `Flexible`; the
test was rerun successfully.

## Validation results

- focused registration repository/rule/capacity and Schedule Builder tests
- complete Flutter suite (ARCH-5 baseline: 188 tests)
- `dart analyze`
- `dart run custom_lint`
- Android debug build and Web build
- any practical release/AAB/Linux builds
- `git diff --check` and JSON parsing

ARCH-5’s 188-test baseline was preserved, with the additional ARCH-6 tests.
Final aggregate results are recorded below after the full run:

| Check | Result |
|---|---|
| Full Flutter suite | 196/196 PASS |
| `dart format --output=none --set-exit-if-changed .` | PASS |
| `dart analyze` | PASS |
| `dart run custom_lint` | PASS |
| Android debug | PASS |
| Android release | PASS |
| Android App Bundle | PASS |
| Web | PASS |
| Linux debug | PASS |
| Linux release | PASS |
| `adb devices -l` | BLOCKED — ADB daemon starts outside sandbox; no device is attached |
| Device runtime | BLOCKED |

No local or production Supabase instance was queried by the migration.

Widget, unit, and repository tests are not labeled runtime E2E. No device
runtime claim is made unless an attached device is available. Device access is
checked separately with `adb devices -l` after source validation.
