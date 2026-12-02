# W04 password-recovery continuation ownership — 2026-11-10

A reset started while account A was active could complete after login to B and then sign out B. The real recovery widget/repository, real Auth controller and isolated HTTP/native-picker boundaries reproduced one unexpected logout (expected zero). The same-account control passed. This is a client session-integrity defect; no database/RLS privilege escalation or private-data exposure is claimed.

Capture the initiating user ID before the reset. After successful backend completion, require a mounted screen before reading its ref, and perform the existing logout only if that same non-null user remains active. Signed-out recovery still finishes; the initiating active account still logs out normally. Existing recovery tickets, validation, reset API, backend token handling and success presentation are unchanged. Comparison with the protected pre-edit source confirms every byte outside this replacement is preserved.

## Verification

- `flutter test --no-pub --reporter expanded test/features/auth/password_recovery_identity_test.dart test/features/auth/password_recovery_screen_test.dart test/core/auth test/core/router`: **103 passed**, exit 0.
- `flutter analyze --no-pub`: zero issues; `dart run custom_lint`: zero issues.
- Three actual UI workflows verify same-account logout, newly selected account preservation and signed-out recovery. The recording/image picker is not under test here: only the native picker boundary supplies an existing valid local PNG. Models, SDK, controller and recovery repository are real. HTTP substitution supplies fictional recovery responses and records actual logout requests. This is not live OTP, JWT, hosted Edge Function or RLS verification.
- Initial fixture attempts were not functional evidence: invalid image data, native/file timing and SDK JSON-isolate cleanup under fake time blocked execution. The final fixture creates the client on the real event loop, retains the Auth listener as the app shell does, uses a valid bundled asset and bounds async waits. Temporary stage/path diagnostics were removed. No application change was made until the paired red reproduction reached the real logout boundary.

The earlier 992-pass full-suite snapshot predates this repair; no current full-suite or build claim is inferred. No new dependency, schema, hosted change, release metadata, commit or deployment.

Private backup: `v4-staged/recovery-verified-red-before-2026-11-10.tar.gz`. Durable verification logs: `v4-staged/recovery-2026-11-10/` under the protected workspace evidence directory; filenames `horus-v4-recovery-{real-red,green,regression,analysis,lint}-2026-11-10.log`.

Diagnosing-bugs informed the paired red loop and isolate-cleanup diagnosis. Test-guard informed real state/controller/repository usage and observable external effects. Clean-code-guard informed the bounded replacement rather than new services. Code-security informed identity-bound client effects while leaving server verification authoritative. W04, all 11 technologies, all 24 architecture contracts and all five SOLID children remain open globally.

## Fingerprints

- `lib/features/auth/presentation/screens/forgot_password_screen.dart`: `a470d3125f76846da8cd1ebaa807f96012d9dd36b2f642972eaf7e14c2684cde`

- `test/features/auth/password_recovery_identity_test.dart`: `7a6c3b49f55f4289a8ee8552834561468b18ccb54b1d6ec09c838516ebbca291`
