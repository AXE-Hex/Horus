# W04 grade component editor resource ownership — 2026-11-10

## Defect and bounded implementation

The component editor created five TextEditingControllers. Cancellation and backend completion disposed them, but invalid required values returned before either cleanup path. Real dialog tests reproduced the lifetime difference: cancellation passed, invalid Save failed because controllers still accepted listeners after the dialog had closed (**1 passed, 1 failed**).

One outer try/finally now owns all five controllers from dialog presentation through validation and the existing mutation. Cancellation, rejected local input, errors, obsolete scope and successful completion all reach exactly one cleanup block. Two duplicated cleanup blocks were removed. Existing field configuration, numeric validation, scope guards, repository calls, errors, invalidation and busy-state cleanup remain intact. No academic/grading policy or backend logic changed.

## Verification

`flutter test --no-pub --reporter expanded test/features/academic/s2_grades_workspace_test.dart test/features/academic/course_workspace_screen_test.dart test/features/academic/course_workspace_identity_test.dart`: **36 passed**, exit 0. The regression obtains real controllers from the actual rendered dialog, closes it through real Cancel/Save actions, and observes disposed lifetime after route animations settle. No controller or internal repository mock. Existing save-to-submit isolation, grade-role visibility, attendance selector/completion and Arabic RTL/dark grade rendering tests remained passing. Format: 558 files unchanged. Analysis and custom lint: zero issues. Full-suite and platform builds are recorded separately in RUN_STATE.json with exact source scope; they are not assumed passing.

Private protection: `v4-staged/grade-editor-disposal-before-2026-11-10.tar.gz`. Durable red/focused logs and current verification: `v4-staged/grade-lifecycle-verification-2026-11-10/`. No commit, push, deployment, hosted change, migration, dependency or version change.

## Architecture and limits

SRP: controller lifetime has one local owner; existing grade business orchestration still requires W05/W06 review. OCP: no new form variant or framework introduced. LSP: existing valid/denied workflow tests retained; complete adapter substitutability remains open. ISP: no new interface or caller obligations. DIP: existing injected repository unchanged; this local lifetime correction does not prove global dependency inversion. All five SOLID children, A01–A24 and T01–T11 remain open globally.

This is presentation resource verification, not a real database submission/authorization test. No claim of deployed RLS, grade transaction behavior or physical-device execution. Other modal-lifetime and application-state responsibilities remain subject to systematic inspection.

Skills applied: diagnosing-bugs guided the paired cancellation/invalid-save reproduction; test-guard guided actual widget/controller lifecycle assertions rather than mocked method calls; clean-code-guard guided one finally owner without speculative layers. Guard pass: clean.

## Source fingerprints

- `lib/features/academic/presentation/screens/course_grades_screen.dart`: `2e97bb6c57a75d9533d28f04fdb1a4ba1af04756298056212599c31970ff4c68`
- `test/features/academic/s2_grades_workspace_test.dart`: `8055f576022db49349daeb17075d91c08d87ebdb497300edaca30c3b41210b30`

## Completed snapshot verification

The attendance/controller-lifetime snapshot passed **1031 complete Flutter tests**, all analysis/lint/format/architecture/resource checks, Web build (84.2 seconds) and Android debug build (30.7 seconds), using the existing validated loopback client fixture. Nine successful exit codes and logs are retained in `v4-staged/grade-lifecycle-verification-2026-11-10/results.json`. This snapshot precedes the later grade modal guard and its additional tests. No installation, hosted modification or runtime delivery verification is claimed.
