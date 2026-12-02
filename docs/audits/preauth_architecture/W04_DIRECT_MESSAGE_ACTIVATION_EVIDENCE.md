# W04 direct-message immediate activation — 2026-11-10

Two real taps before the next frame dispatched two open-conversation RPCs from the directory button. Four existing valid/denied/retry/account-switch controls passed. The same defect was independently reproduced in CollegePeoplePicker: duplicate recipient activation issued two requests; its seven existing role, responsive, discovery-error and account-switch controls passed.

Both existing action methods now reject entry while their own in-flight flag is set, before any await or UI rebuild. Each production delta is one guard line. Existing role eligibility, server-authorized recipient discovery, RPC parameters, identity/result guards, error/retry states, UI and navigation remain unchanged. The tests verify one actual repository request, one successful navigation/result, and correct Back/parent-page behavior. No new conversation service or server deduplication rule was introduced.

Private pre-edit protections: `v4-staged/direct-message-activation-before-2026-11-10.tar.gz` and `v4-staged/people-picker-activation-before-2026-11-10.tar.gz`. Directory red: 4 passed/1 failed (expected 1 request, actual 2); picker red: 7 passed/1 failed (expected 1 request, actual 2). These are client concurrency regressions, not actual database duplicate-record evidence.

## Batch verification and preservation

The combined focused command covered report scope, direct-message activation, college people picker and S2 grade/workspace regressions: **49 passed**. The report case includes 320-pixel Arabic RTL/dark layout at 200% text, using real scrolling to reach controls in the existing scrollable form. An initial fixture import collision was corrected before behavioral counts. The first compact test incorrectly tapped an off-screen control; actual scrolling fixed the harness while preserving scale, dimensions and overflow assertions. No production feature was replaced or tests weakened.

Final source snapshot: **1056 full Flutter tests passed**, zero failures; Flutter analysis, custom lint, architecture/resource guards and formatting (560 files unchanged) passed. Web and Android debug builds passed using the validated existing loopback client fixture. Nine command exit codes/logs: `v4-staged/messaging-lifecycle-verified-2026-11-10/results.json`. Earlier analysis correctly rejected an indirect mounted guard; the explicit context guard was added and the full pipeline rerun, with no lint suppressions. Initial failure evidence remains under `v4-staged/messaging-lifecycle-verification-2026-11-10/`.

The existing protected 84 Supabase SQL/TypeScript/TOML source files match their baseline hashes. No hosted service, database, authorization policy, backend RPC, dependency, version, commit, push or deployment changed. These client SDK/HTTP and widget tests do not certify actual hosted Auth/RLS, server idempotency, live role authorization or a physical device. The full repository program and global T01–T11, A01–A24, and five SOLID obligations remain OPEN.

Skills applied: diagnosing-bugs (paired real red/green tests), test-guard (real state/models/repositories with HTTP at the external boundary), clean-code-guard (minimal existing-owner corrections, unchanged contracts), flutter-add-widget-test (actual interactions/frame lifecycle), flutter-fix-layout-issues (bounded dropdown constraints), code-security (retain backend authorization and scoped private draft/effects). Clean-code-guard: clean.

## Independent bounded SOLID observations

SRP: input/effect lifetime remains presentation-owned; backend policy remains server-owned; mutation-state separation still requires W05/W06 review. OCP: no new product variant or dispatch framework. LSP: valid, denied, retried and switched-context behavior remains covered; full adapter substitution is unverified. ISP: existing public interfaces and caller obligations preserved. DIP: existing injected repository/SDK boundaries retained; runtime injection alone is not compile-time dependency inversion compliance. No whole-module/principle closure.

## Source fingerprints

- `lib/features/messaging/presentation/widgets/college_direct_message_button.dart`: `72b615556d7d4ea6708ca3e8da5348a0a5d24528381bf59fd7693998d1d5b5b6`
- `test/features/messaging/college_direct_message_button_test.dart`: `8ba932c4c07bfb88ee640e71bb2c03c7cdba0fad1f1dba16f9ef62665e3f187b`
- `lib/features/messaging/presentation/screens/college_people_picker.dart`: `4d5126498a2f893fabf0cbcfa5c7785460ca33e03c79039a111cf53cf56c8fff`
- `test/features/messaging/college_people_picker_test.dart`: `2a38965ceedca70b4a4b5b42db622bb4fc11d2b63351a721e4ee0b014308a465`
