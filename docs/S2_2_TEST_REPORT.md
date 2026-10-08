# S2-2 Test Report

## Database

Validated on an isolated local Supabase project in `/tmp/horus-s2-2-project`; no production connection was made.

- Fresh reset and replay of all migrations through S2-2: PASS.
- `supabase db lint --local --fail-on warning`: PASS, no schema errors.
- Complete pgTAP suite: **479/479 assertions PASS** across 11 SQL files, including S1 registration, S2-1 foundation, and S2-2 grade entry/security.
- S2-2 SQL tests cover exact precision/bounds, threshold comparisons, completeness and component sum, Lead/other Professor/TA scope, TA grants/revocation, ABS distinction/mutual exclusion/audit, atomic Submit and post-submit locking, student/Parent/advisor/unrelated actor denial, and RLS.

## Flutter

- `dart format --output=none --set-exit-if-changed .`: PASS.
- `dart analyze`: PASS.
- `dart run custom_lint`: PASS.
- `flutter test`: **226/226 PASS** (216 baseline + 10 new S2-2 tests).
- Focused S2-2 + existing Course Workspace widget suite: PASS.
- `git diff --check`: PASS at report preparation; rerun after final documentation changes.

New test coverage includes decimal parsing, student FUTURE_S2 isolation, Lead controls and preview, TA capabilities, non-Lead Professor limits, SUBMITTED read-only state, compact student-selection layout, all seven requested width classes, Arabic RTL + Dark theme, and current-term assigned-Professor Courses entry. The exact RTL widget rendering and Flutter test runner require local loopback; the full suite passed with the necessary local permission.

## Builds

| Target | Result |
|---|---|
| Android Debug APK | PASS |
| Android Release APK | PASS |
| Android App Bundle | PASS |
| Web | PASS |
| Linux Debug | PASS |
| Linux Release | PASS |

## Runtime

No Android device was attached (`adb devices` returned an empty device list). Device-based S2-2 flow is BLOCKED. Database, widget, analyze, lint, and build checks do not represent device/runtime certification. Production DB/configuration was not accessed or changed.
