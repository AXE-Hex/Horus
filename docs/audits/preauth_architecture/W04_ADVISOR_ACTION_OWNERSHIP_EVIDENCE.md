# W04 advisor-assignment action ownership — 2026-11-10

Six controlled screen/repository/HTTP scenarios reproduced stale menu submissions, stale completion effects, invalidation of unrelated college rosters, and an uncaught denied mutation with no user feedback. These are client lifecycle/reliability findings; no claim that RLS permits an unauthorized assignment is made.

The existing canonical UI-scope revision now owns each student selector. Changed context disposes the obsolete dropdown/menu, including same-frame round trips. Mutations require a current ready owner, and completion feedback/invalidation require that same revision and a mounted context. Successful writes invalidate only their captured college roster. Current errors display the existing localized generic error; stale errors remain silent. Existing assign/remove RPC names, payloads, role rules, routes, search/filter/card content and backend enforcement are preserved.

## Verification

`flutter test --no-pub --reporter expanded test/features/enrollment/advisor_assignment_lifecycle_test.dart test/features/enrollment/advisor_identity_test.dart test/features/enrollment/registration_identity_test.dart`: **13 passed**, exit 0. Six new UI cases cover current success/denial, menu scope change, same-frame menu round trip, and delayed success/denial after a context change. The unrelated college read model remains subscribed to prove targeted invalidation. Obsolete selectors close and send no mutation; current success refreshes exactly its own roster and retains feedback; errors do not expose private fixture diagnostics.

Real typed actors/records and the actual AdvisorRepository/SDK are used; HTTP and read-model providers are controlled fixtures. This verifies UI command ownership and invalidation, not live Auth/RLS/database authorization. A first post-repair harness used `.last` before checking whether the correctly closed menu was empty; corrected the finder and added explicit absent-menu assertions without removing mutation or invalidation checks.

Final analysis/custom lint: zero issues. Formatting: 557 files unchanged. Current full regression is running separately. The previous 992-pass full snapshot and Android/Web builds predate this repair and are not promoted to it. No schema, dependency, release metadata, hosted operation, commit or publication.

Private pre-edit backup: `v4-staged/advisor-assignment-before-2026-11-10.tar.gz`. Verification logs are preserved under `v4-staged/advisor-2026-11-10/`. Diagnosing-bugs informed paired red/green UI scenarios; codebase-design and clean-code-guard informed reuse of the canonical scope and targeted existing read family; test-guard informed real models/repository and externally observed effects. Full Riverpod mutation-state/concurrency/rollback ownership remains a separate dependent W06 review, not completed by this repair.

All repository-wide architecture, technology and independent SOLID gates remain open.

## Fingerprints

- `lib/features/enrollment/presentation/screens/dean_advisor_assignment_screen.dart`: `55292a40c82a99ee524bc9359290c781573db0bf44e1866bb9b4921191a73a57`

- `test/features/enrollment/advisor_assignment_lifecycle_test.dart`: `42b1e8d2b8916f5ce40b50b97abbf4c1187189d98f17e152e2c0e0516f06fe47`
