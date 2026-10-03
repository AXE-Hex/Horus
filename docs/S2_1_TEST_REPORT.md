# S2-1 Test Report

Validation ran against the isolated local Supabase project at `/tmp/horus-s2-1-validation`; it was not linked to a hosted project. The repository's existing local database was inspected read-only and not reset.

| Check | Result |
|---|---|
| Fresh isolated DB reset and full migration replay, including S1 and S2-1 | PASS |
| Post-replay `supabase db diff --local --schema public` | PASS — no schema changes beyond migration history |
| Local seed | PASS |
| Full pgTAP suite | PASS — 10 files, 387 assertions |
| S2-1 pgTAP | PASS — 48 assertions |
| `supabase db lint --local --fail-on warning` | PASS — no schema errors |
| Dart format check | PASS — 291 files, none changed |
| `dart analyze` | PASS |
| `dart run custom_lint` | PASS |
| `flutter test` | PASS — 216 tests |
| Android debug APK | PASS |
| Android release APK | PASS |
| Android app bundle | PASS |
| Web build | PASS |
| Linux debug | PASS |
| Linux release | PASS |
| `git diff --check` | PASS at final review |

Android Gradle initially failed in the restricted network namespace while determining a wildcard IP. Re-running the same authorized local builds in the broader build environment passed; no production service was used. No device runtime was required for this backend foundation. Schema security coverage includes student, Parent, Advisor, wrong-College Dean, unassigned Professor, unassigned TA, authorized Lead, and direct table-write denial. No claim is made that S2-2 grade entry, S2-3 publication, GPA, Action Plan, or S3 workflows work.
