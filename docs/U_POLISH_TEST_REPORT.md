# U-POLISH Test Report

- `flutter test`: PASS, **216/216**. Baseline was 212/212; four widget tests were added across Action Plan, Transcript, and the two directory width/theme/direction cases.
- `dart analyze`: PASS.
- `dart run custom_lint`: PASS.
- `dart format --output=none --set-exit-if-changed .`: PASS, 291 files, no changes required.
- `git diff --check`: PASS.
- Evidence JSON (`findings.json`, `style_debt.json`, `remaining_debt.json`): parses successfully.
- Directory list and college detail widget checks: 320, 390, 600, 768, 1024, 1440, and 1920 px; Light/Dark; RTL/LTR. The test caught and verifies the compact staff-heading constraint fix.
- Transcript widget test: existing per-semester/cumulative summaries and grade rows render, with no fabricated standing/progress data.
- Action Plan widget test: the existing backend-record status-count summary remains unchanged and renders through the DS1 presentation.
- Existing Schedule Builder conflict/layout, registration-rule/eligibility, Academic Progress/Grades, auth/RBAC/route, and five-domain tests remain passing in the full suite.
- Android debug: PASS.
- Android release: PASS.
- Android App Bundle: PASS.
- Web: PASS.
- Linux debug: PASS.
- Linux release: PASS.
- Device runtime: BLOCKED. ADB could not start its local server (`Operation not permitted`); no device visual certification is claimed.
- No production Supabase, database, or schema access/change occurred.
