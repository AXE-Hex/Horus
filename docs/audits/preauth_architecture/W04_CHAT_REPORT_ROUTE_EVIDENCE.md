# W04 report completion route ownership — 2026-11-10

## Reproduction and implementation

The report form used Navigator.pop on its widget context after an asynchronous RPC. A still-mounted dialog can be covered by a newer route, so that pop removed the newer page instead of the report dialog. The real widget/Navigator/SDK regression reproduced this: **10 controls passed, 1 covered-success scenario failed** because the newer destination disappeared.

The existing action now captures its actual route and navigator before awaiting the same report RPC. Completion requires current owner scope, a mounted original navigator and an active owned route. It pops the owned route only when current; otherwise it removes that exact covered route, preserving the newer page. The existing success result remains true. Private draft/refresh behavior, rejection/retry UUID, dispatch readiness/permission checks, account isolation and errors remain intact. No router destination, backend contract or authorization policy changed. The installed Flutter NavigatorState.removeRoute API and typed optional result were verified before use.

## Verification

`flutter test --no-pub --reporter expanded test/features/messaging/chat_report_scope_test.dart test/features/messaging/college_direct_message_button_test.dart test/features/messaging/college_people_picker_test.dart test/features/academic/s2_grades_workspace_test.dart`: **50 passed**, exit 0. Eleven report variants now include real covering-route navigation: the new page survives delayed success, then Back returns to the original page without revealing the obsolete report dialog. Existing semantic scope/refresh, confirmed completion during loading, denial/retry, same-frame round trip, compact Arabic RTL/dark/200% and direct/picker concurrency controls remain green.

Final current source: **1057 full Flutter tests passed**, zero failures. Format: 560 files unchanged. Analysis/custom lint: zero issues. Architecture/resource guards and Web/Android debug builds passed. Eight successful commands and red/focused evidence: `v4-staged/report-route-verification-2026-11-10/`. Builds used the existing validated loopback client fixture; no install or deployment. Protected-before source/tests: `v4-staged/chat-report-route-before-2026-11-10.tar.gz`.

## Architectural scope and limits

SRP: the action owns its own completion route; academic/moderation policy remains elsewhere. OCP: no new product variant. LSP: existing return/cancel/denied behavior preserved through actual widget/API controls; complete adapter substitution remains open. ISP: public interfaces unchanged. DIP: existing injected repository and canonical state owner retained; this does not establish full compile-time dependency inversion. All global T01–T11/A01–A24/five-SOLID gates remain open.

No new dependency, database/RPC/service, permission, release version, commit, push or hosted change. Tests exercise real Flutter navigation and the actual client repository with an external HTTP fixture; they do not establish live RLS or moderation submission delivery. Skills applied: diagnosing-bugs (real wrong-route red case), flutter-add-widget-test (route/frame behavior), test-guard (real state and external-effects assertions), clean-code-guard (captured route ownership without new layers), code-security (preserved scope/backend boundaries). Guard pass: clean.

## Current source fingerprints

- `lib/features/messaging/presentation/widgets/chat_report_dialog.dart`: `239bbe5c0cb8c507c5c957d747745fbc963256334cb47eb3a7677a90fd63bcf2`
- `test/features/messaging/chat_report_scope_test.dart`: `157dce1e991aff37c9dc608f3c7e78beee2bb6e1606e8964fe1b8b34fcda4f92`
