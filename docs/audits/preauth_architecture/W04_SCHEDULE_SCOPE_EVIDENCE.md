# W04 Schedule Builder scope revision — 2026-11-04

The earlier account-switch repair remains intact. A new regression extended that same real widget/repository scenario with an account round trip before the next frame. The old key compared only the final principal/context values and retained its previous cache; the newly returned course data was not loaded. The extended regression failed at the new assertion (`/tmp/horus-v4-w04-schedule-roundtrip-red.log`).

The public wrapper now watches the existing canonical authenticated UI-scope revision and keys the editor with it, removing duplicated role/permission key construction. The entire existing private Schedule Builder editor, from its class declaration through the end of the file, is byte-identical to the protected pre-edit snapshot. Original loading and Back behavior remain intact. No schedule data, repository, conflict logic, academic policy, navigation structure, backend or UI design changed.

Verification: complete academic/enrollment run **190 passed**, exit 0 (`/tmp/horus-v4-w04-academic-reconciled.log`). The first broad run identified two older file-action test fixtures containing a user but no profile. They were updated with real valid ProfileModel/permission fixtures; every original loading, error-redaction, logout and recovery assertion remains unchanged. New HTTP/native-boundary cases additionally verify loading identity and signed-out denial. The older fake-repository widget tests remain UI-only evidence, not backend integration proof.

Fresh complete Flutter suite: **968 passed**, exit 0 (`/tmp/horus-v4-w04-current-full.log`). Analysis/custom lint clean. Formatting: **552 files unchanged**. Riverpod/Slang regeneration: **10 generated files unchanged**, with current dirty generated sources archived before verification.

Android debug and Web builds passed on the preceding course-file-scope source snapshot; those build results are not promoted to the later Schedule Builder key-only change. No device installation, deployment, hosted writes, dependencies, version changes or publication occurred.

Pre-edit files preserved privately as `v4-staged/schedule-scope-roundtrip-before-2026-11-04.tar.gz`; older fixture preserved in `v4-staged/course-file-legacy-fixture-before-2026-11-04.tar.gz`. Codebase-design and clean-code-guard informed reuse of the proven single scope owner and whole-editor preservation. Test-guard and Flutter widget-test workflow informed extension of the genuine regression and valid-state fixture correction without relaxing assertions.

Source fingerprints:

- `lib/features/academic/presentation/screens/schedule_builder_screen.dart`: `125b31150d7d0b6ba7e47f40ec62937ed46d143e2c974c8564de5bdeb52203cf`
- `test/features/academic/schedule_builder_identity_test.dart`: `c035bcca7304480b6d7d3d2d9c889cc7a11d7e8b1930aebf840ec7b63105fc18`
