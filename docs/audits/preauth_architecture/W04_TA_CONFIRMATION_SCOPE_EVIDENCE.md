# W04 TA removal confirmation ownership — 2026-11-04

The real management screen could dispatch its existing removal mutation after the same user's college scope changed while confirmation was open. A real-repository/HTTP test reproduced an unexpected PATCH in the obsolete-scope case; the valid-scope control passed. The initial fixture attempt had not initialized Auth, and was corrected to observe Auth as the real shell does before interpreting the red result.

The existing screen now retains the canonical UI-scope revision and captures it before confirmation. Readiness, mounted context and matching revision are required before sending the removal, applying feedback or invalidating data. This does not assign roles, change academic authorization or modify backend policies. Existing TA addition and other workflows remain untouched and require their own review.

Verification: **19 focused tests passed**, exit 0 (`flutter test --no-pub --reporter expanded test/features/academic/manage_tas_scope_test.dart test/features/academic/professor_repository_compatibility_test.dart test/features/academic/course_workspace_screen_test.dart`; `/tmp/horus-v4-w04-ta-confirmation-green.log`). Valid confirmation sends one existing mutation and shows success; college change and same-frame round trip send none. Models are real typed fixtures; the command repository is real; HTTP is the external substitution. This is not live RLS/Auth/API evidence. Analysis/custom lint clean.

The prior full source snapshot passed **968 Flutter tests** before this additional confirmation guard. That full result is not promoted to the newer source snapshot. No hosted request, migration, backend change, new dependency, release change or publication occurred.

Exact original screen archived privately as `v4-staged/ta-confirmation-before-2026-11-04.tar.gz`. Codebase-design/clean-code-guard informed reuse of the scope seam and bounded command ownership. Test-guard and Flutter widget-test workflow informed actual confirmation controls and paired valid/denied HTTP-boundary behavior without mocking data models or the mutation repository.

Source fingerprints:

- `lib/features/academic/presentation/screens/manage_tas_screen.dart`: `12dcaa3fae01e3ff8fe29af9dfbb104d577a39c585dfdddfcd394eb01df7db7a`
- `test/features/academic/manage_tas_scope_test.dart`: `05776d71d0d622110d23095ea04ad951927eb6f79dd293f8f4286eeef87108ab`
