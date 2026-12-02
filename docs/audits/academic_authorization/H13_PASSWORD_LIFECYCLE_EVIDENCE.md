# H13-16 password draft and continuation repair — 2026-11-10

## Actual defects and correction

Production source: lib/features/settings/presentation/screens/change_password_screen.dart. Auth update logic and server rules remain unchanged.

The initial real-screen/controller/SDK widget regression had one valid same-owner control pass and five failures: credentials survived account switch, account round-trip or logout, and same-frame repeated taps sent two Auth requests. After private draft cleanup and synchronous busy guarding, four cases still failed: delayed success popped the switched user's screen and delayed denial displayed an old error. An additional route test reproduced a delayed success popping a newer route for the same account. These are client confidentiality/navigation defects, not proof of a server authorization bypass.

The screen now observes Auth user identity only, increments a local ownership revision, clears both credential fields and resets masking/busy state on actual identity changes, and preserves same-user refresh. Commands reject repeated activation before a new frame. Success, error and finally effects require the initiating user and revision; presentation effects also require the original route to remain current. Explicit mounted and subscription/controller disposal checks remain. No academic profile, faculty role, title or proposed grant is required to change one's own authenticated credential.

## Verification

- New password widget tests: 13 passed, covering same-owner success/denial, switch, A-B-A without a frame, logout, duplicate activation, newer-route protection, missing academic profile, old completion during new-owner pending request and mobile/tablet/desktop with 200% text and RTL/LTR/themes.
- Combined focused password, Auth-controller/SDK, recovery and AST-discovery: 25 passed.
- Full Flutter suite: 1079 passed. Analysis, custom lint, format, architecture and centralized resources passed.
- Python repository policy-tool tests: 37 passed, including 13 new catalog ingestion/render checks.
- Android debug and Web builds passed using loopback-only client configuration. Exact commands/timings: CURRENT_BATCH_VERIFICATION.json.
- Real local Auth/API contract passed: tool/verification/auth_sdk_session_contract_test.dart uses actual Supabase Auth at verified loopback port 57321 (HorusRegression, GoTrue v2.197.0). It creates two synthetic confirmed accounts without invitations or staff grants, uses production AuthController/SDK, holds a genuine successful server response for A, switches to B, then verifies B's SDK/controller identity and JWT-backed getUser, A's new/old-password results and B's unchanged credential. Only its own returned fixture UUIDs are cleaned up. All requests are restricted to the fixed local host/port with redirects disabled; token comparisons cannot print tokens on failure. Private keys never enter source or public evidence.
- The live Auth contract is added to the existing isolated sequential CI command. Workflow YAML parses and existing token permissions remain contents:read. No remote CI run, commit or deployment occurred. actionlint is unavailable locally and was not installed.

The first 320px/200% fixture assumed both lazy ListView text fields were instantiated. The corrected fixture scrolls to each actual localized field before editing; no layout assertion or production UI was weakened. No visual redesign, color or user-visible text was introduced; existing Slang strings/themes remain.

## H13 database and scope limits

All three additive H13 migrations together passed 27 full SQL suites / 981 assertions in rolled-back local transactions, including 73 new H13 assertions. No migration history or source database schema was changed persistently. This is compatibility on the existing 51-migration local baseline, not a fresh empty Supabase replay, hosted rollout, new authorization engine or all-role policy acceptance.

The new rank decomposition keeps five proposed base ranks, separates three emeritus qualifiers, resolves Teaching Assistant to the Demonstrator candidate and leaves ordinary employment unspecified. No user, appointment or privilege is assigned. Other title dimensions and all institutional source approvals remain unfinished.

UI_SCREEN_ACTION_COVERAGE.csv now marks only the bounded password-command review verified; 953 other source candidates and whole-screen acceptance remain unverified. Actual browser/physical-device, assistive-technology and full H13 policy workflows are not certified by these tests.

Skills applied: diagnosing-bugs (two-stage red/green reproduction), flutter-add-widget-test (real gestures/scrolling/navigation), test-guard (real state/HTTP boundary; positive and negative controls), code-security (credential ownership and redacted local Auth testing), clean-code-guard (bounded transient owner state; no duplicate capability authority), Supabase/Postgres skills (real local API and private schema tests). clean-code-guard: clean for this bounded production diff. Global SOLID/technology/architecture closure remains open.
