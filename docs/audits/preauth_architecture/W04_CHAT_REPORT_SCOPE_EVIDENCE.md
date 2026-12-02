# W04 report draft and completion scope — 2026-11-10

An SDK/widget regression reproduced five failures caused by comparing entire AuthState objects rather than semantic identity/scope: equivalent-state rebuild lost the draft, refresh permanently disabled reporting, valid completion/rejection after refresh was ignored, and a same-frame college round trip retained the old draft. Three current/changed-context controls passed. A separate continuation test then reproduced ignored successful completion during an active same-owner refresh (8 passed, 1 failed). The existing reason dropdown also overflowed by 1.1 pixels in the valid control before its width was constrained.

The report form reuses canonical UI scope for initial draft and pending-command ownership, preserves same-owner refresh, restores the selected reason, suppresses obsolete effects, and completes already-confirmed reports for a still-current owner even during refresh. Ready Auth plus existing messaging permission and original scope remain mandatory before dispatch. The existing operation UUID and report RPC payload are preserved, including a rejection/retry that reuses the same UUID. The dropdown expands within its existing constraints; branding and labels are unchanged. No moderation rules or report backend were added.

Ten report variants cover current, compact Arabic, equivalent state, same-owner loading/recovery, changed college, round trip, pending response under equivalent state/loading, rejected response/retry, and changed-context completion. The actual repository/SDK are exercised with substituted HTTP; no internal business method is mocked. This does not establish a server authorization bypass or actual moderation delivery.

Private pre-edit protection: `v4-staged/chat-report-scope-before-2026-11-10.tar.gz`. Red logs include layout failure, 3-pass/5-fail scope reproduction and 8-pass/1-fail pending-refresh reproduction.

## Batch verification and preservation

The combined focused command covered report scope, direct-message activation, college people picker and S2 grade/workspace regressions: **49 passed**. The report case includes 320-pixel Arabic RTL/dark layout at 200% text, using real scrolling to reach controls in the existing scrollable form. An initial fixture import collision was corrected before behavioral counts. The first compact test incorrectly tapped an off-screen control; actual scrolling fixed the harness while preserving scale, dimensions and overflow assertions. No production feature was replaced or tests weakened.

Final source snapshot: **1056 full Flutter tests passed**, zero failures; Flutter analysis, custom lint, architecture/resource guards and formatting (560 files unchanged) passed. Web and Android debug builds passed using the validated existing loopback client fixture. Nine command exit codes/logs: `v4-staged/messaging-lifecycle-verified-2026-11-10/results.json`. Earlier analysis correctly rejected an indirect mounted guard; the explicit context guard was added and the full pipeline rerun, with no lint suppressions. Initial failure evidence remains under `v4-staged/messaging-lifecycle-verification-2026-11-10/`.

The existing protected 84 Supabase SQL/TypeScript/TOML source files match their baseline hashes. No hosted service, database, authorization policy, backend RPC, dependency, version, commit, push or deployment changed. These client SDK/HTTP and widget tests do not certify actual hosted Auth/RLS, server idempotency, live role authorization or a physical device. The full repository program and global T01–T11, A01–A24, and five SOLID obligations remain OPEN.

Skills applied: diagnosing-bugs (paired real red/green tests), test-guard (real state/models/repositories with HTTP at the external boundary), clean-code-guard (minimal existing-owner corrections, unchanged contracts), flutter-add-widget-test (actual interactions/frame lifecycle), flutter-fix-layout-issues (bounded dropdown constraints), code-security (retain backend authorization and scoped private draft/effects). Clean-code-guard: clean.

## Independent bounded SOLID observations

SRP: input/effect lifetime remains presentation-owned; backend policy remains server-owned; mutation-state separation still requires W05/W06 review. OCP: no new product variant or dispatch framework. LSP: valid, denied, retried and switched-context behavior remains covered; full adapter substitution is unverified. ISP: existing public interfaces and caller obligations preserved. DIP: existing injected repository/SDK boundaries retained; runtime injection alone is not compile-time dependency inversion compliance. No whole-module/principle closure.

## Source fingerprints

- `lib/features/messaging/presentation/widgets/chat_report_dialog.dart`: `2f073c69f7a517f7707ce36ca3e3df059ed307afca51d4b0b48bdbc0bb15117e`
- `test/features/messaging/chat_report_scope_test.dart`: `38cad1fdf884bf48912574aa3c2a2ea4f194447b239b977458281f2a9e23fb39`
