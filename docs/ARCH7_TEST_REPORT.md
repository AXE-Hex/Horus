# ARCH-7 Test Report

## Focused migration coverage

The navigation suite now verifies the five-domain shell, University Operations visibility under route capabilities, navigation to registration review and advisor assignment, return to Operations, and canonical selection while workflows are open. Schedule Builder entry is exercised through the University root for Dean, Department Head, and Professor fixtures; a Professor with only courses.manage does not see the Schedule Builder service.

Legacy-route widget tests exercise /dashboard, /professor-dashboard, and /control redirects to University, Courses, and University. Existing route-guard tests continue to cover capability denial and auth-state changes. The /home route remains the Feed compatibility redirect.

The tests are widget/router and unit coverage. They are not runtime end-to-end tests and do not prove database authorization. Existing repository and S1 tests remain the evidence for their respective logic.

## Validation

Validation completed on the ARCH-7 worktree:

- Focused router/navigation suite: **52/52 passed**.
- Full Flutter suite: **203/203 passed** (ARCH-6 baseline: 196/196).
- `dart format --output=none --set-exit-if-changed .`: **PASS**, 289 Dart files checked, none needed formatting.
- `dart analyze`: **PASS**.
- `dart run custom_lint`: **PASS**.
- Android debug APK: **PASS**.
- Android release APK: **PASS**.
- Android App Bundle: **PASS**.
- Web build: **PASS**.
- Linux debug build: **PASS**.
- Linux release build: **PASS**.
- ARCH-7 JSON validator: **PASS**, reconciling 36 dashboard capabilities, 274 actions, 59 screens, four compatibility redirects, 21 roles, and zero unknown entries.
- `git diff --check`: **PASS**.

The first build/test attempts hit sandbox socket/IP restrictions. Retrying the
same commands with the permitted elevated execution completed successfully;
there were no code-related failures remaining.

`adb devices -l` found no attached device. Device visual/runtime verification is
therefore **BLOCKED**. Widget tests do not claim runtime end-to-end or
assistive-technology coverage. No production Supabase or database was accessed.
