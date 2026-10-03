# ARCH-5 Courses Test Report

## New targeted evidence

`test/features/academic/course_workspace_screen_test.dart` verifies source-backed course identity, truthful announcement empty state, explicit unavailable Assignments state, and Arabic course-name selection. `test/core/navigation/primary_shell_test.dart` now verifies nested Courses route capability inheritance and Courses domain mapping while continuing to cover primary shell construction, route selection, role-stable navigation, branch preservation, RTL, light/dark, and legacy dashboard compatibility.

Focused command: `flutter test test/features/academic/course_workspace_screen_test.dart test/core/navigation/primary_shell_test.dart` — **29 passed** after the final workspace test additions.

## Coverage limits

These tests use fixture data/provider overrides. They do not prove live RLS, upload/storage behavior, registration, attendance writes, course access for every local role, device layout, or backend end-to-end parity. ARCH-5 added no attendance or course-management mutation. S1 repository/business tests remain the authority for registration behavior.

## Final validation

- `dart format --output=none --set-exit-if-changed .`: PASS
- `dart analyze`: PASS
- `dart run custom_lint`: PASS
- `flutter test`: **188/188 PASS** (ARCH-4 baseline was 180/180)
- `git diff --check`: PASS
- JSON parse validation: PASS for ARCH-5 course/dashboard evidence and route-domain map.
- `flutter build apk --debug`: PASS
- `flutter build apk --release`: PASS
- `flutter build appbundle`: PASS
- `flutter build web`: PASS
- `flutter build linux --debug`: PASS
- `flutter build linux --release`: PASS
- `adb devices -l`: BLOCKED; local ADB daemon listener failed with `Operation not permitted`, so device runtime was not available.

No app was launched against local or production Supabase during this phase. Tests use repository/provider fakes where applicable; builds are compilation checks, not live authorization or runtime certification.
