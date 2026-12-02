# W04 private grade modal scope — 2026-11-10

## Reproduction

All three existing dialogs (component edit, component deletion, TA component grants) retained their old payload after college-context changes and during same-owner Auth refresh. Existing editor/mutation guards protected later actions but did not own a root-Navigator modal's visible lifetime. Tests reproduced **3 current-scope controls passing and 9 changed/round-trip/refresh cases failing**. This is a presentation privacy defect, not evidence of a database authorization bypass.

## Implementation

A feature-local 47-line ConsumerWidget and typed dialog entry function own these three modal presentations. They reuse canonical Auth/UI scope and the existing Material dialog API. On a changed revision, content is immediately removed, then only that obsolete route is closed. If another route is above it, the obsolete dialog is removed without popping the newer route. During same-account loading, existing loading UI hides private controls; restored readiness reuses the original controllers/draft. Existing fields, validation, mutation signatures, Auth/RLS, repository calls, grading rules, selection state, errors, localized content and themes remain intact.

The protected-before diff of the existing source contains only one part declaration and the three calls with captured scope. The new private part is feature-owned, used by all three real call sites and introduces no backend service, global permission policy, framework or speculative abstraction. Prior controller-finally cleanup remains preserved.

## Focused verification

`flutter test --no-pub --reporter expanded test/features/academic/s2_grades_workspace_test.dart test/features/academic/course_workspace_screen_test.dart test/features/academic/course_workspace_identity_test.dart`: **49 passed**, exit 0. Twelve data-driven modal cases cover all three actions across current, changed college, same-frame round trip and same-owner refresh. The edit refresh case verifies typed draft restoration. One additional real-Navigator scenario verifies a newer route survives and returning from it cannot reveal the obsolete dialog. Existing Cancel/invalid-Save disposal, grade mutation continuation, role/UI denial, responsive, Arabic RTL/dark and attendance regressions remained green. Format: 559 files unchanged. Analysis/custom lint/architecture/resource guards passed. Full-suite and platform checks remain separately recorded in RUN_STATE.json.

Tests use actual dialogs, scopes and domain fixtures. They deliberately do not invoke backend mutation when checking modal lifetime; they do not claim server permission enforcement. Existing HTTP-backed mutation regression tests are retained, not replaced. Private red/focused logs: `v4-staged/grade-modal-verification-2026-11-10/`. Before snapshot: `v4-staged/grade-modal-scope-before-2026-11-10.tar.gz`.

## Independent architectural observations and limits

SRP: one presentation lifetime owner for three grade modals; grade business-state ownership remains scheduled. OCP: no status/product variant or backend branching introduced. LSP: typed dialog return/cancel contracts and original workflow checks retained; whole-module substitution remains open. ISP: no public consumer obligation or interface added. DIP: canonical injected state/dependencies retained; whole-module compile-time direction still open. Shared modal reuse provides bounded A17 evidence, not repository-wide closure. All global T01–T11, A01–A24 and five SOLID gates remain open.

No database, RLS, hosted service, dependency, version, app navigation topology, commit, push or deployment changed. No physical-device or live authorization verification is claimed. The 1031-test/build snapshot predates this guard; new current-source outcomes must be read from the checkpoint.

Skills applied: diagnosing-bugs (paired modal privacy reproduction), flutter-add-widget-test (real modal gestures and frame/route lifecycle), test-guard (data-driven variants, real state and navigation outcomes), clean-code-guard (three actual consumers, feature ownership and preserved business methods). Guard pass: clean.

## Source fingerprints

- `lib/features/academic/presentation/screens/course_grades_screen.dart`: `4f2a41725b8064317506fc5ad9f4137b3673bd298b9d4c5a0fb3638b8cdaf062`
- `lib/features/academic/presentation/screens/course_grades_scope_dialog.dart`: `e7ec6d28d512e15d5dc1cbf8d23ccf6ef1c8c38ed6081f0b9476104d5170d372`
- `test/features/academic/s2_grades_workspace_test.dart`: `0b35c3bd05b788de98ceaebe20a0b4b59d2baea4cdced0efcbd70499e713fedc`

## Completed source-snapshot checks

This modal guard snapshot passed **1044 full Flutter tests**, format (559 files unchanged), analysis/custom lint, architecture/resource guards, Web build (82.0 seconds) and Android debug build (30.8 seconds). Both builds used the validated existing loopback fixture. Eight successful command outcomes are retained in `v4-staged/grade-modal-verification-2026-11-10/results.json`. No installation, runtime/device verification or hosted modification is implied. Later message-report tests/changes belong to the next snapshot.
