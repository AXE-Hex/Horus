# W04 institutional department query ownership — 2026-11-04

Two real screen/repository/HTTP tests reproduced duplicate department queries on presentation-catalog readiness and Retry recreating the whole institutional repository. Both expected one operation/owner and observed two.

One typed, ready-Auth-aware, auto-disposed college-keyed family now owns the read in the institutional feature. The directory consumes AsyncValue and invalidates only the selected college family. Existing composer name is a compatibility alias to the same provider; the historical college-key adapter resolves its existing real college ID and watches that family. Lists are immutable. Repository query/predicates, backend, roles, routes and academic data are unchanged. The entire sliver/card/navigation subtree matches protected source after normalizing whitespace and an optional call trailing comma introduced by Dart formatting.

## Verification

`flutter test --no-pub --reporter expanded test/features/onboarding/college_departments_state_test.dart test/features/feed/presentation/create_post_mentions_test.dart test/core/router/deep_link_resolution_test.dart`: **27 passed**, exit 0; `/tmp/horus-v4-w04-departments-owner-final.log`. Covers scoped predicates, localized Retry, catalog-driven rebuilds, retained rendering, logout clearing/no further fetch, delayed composer responses and existing deep links. The fixture disables automatic retry only to exercise manual retry deterministically; application retry configuration is unchanged. An ambiguous SDK AuthState import was corrected with explicit imports. Setup failures were not treated as functional evidence.

Analysis/custom lint: zero issues; formatting: 555 files unchanged. Full regression in progress. Web/Android debug builds passed before this provider consolidation; not promoted to current source. Real typed fixtures and actual repository/SDK with substituted HTTP test presentation/query lifecycle, not deployed JWT/RLS enforcement.

Private backup: `v4-staged/department-read-owner-before-2026-11-04.tar.gz`. Codebase-design informed one existing institutional owner rather than a pass-through use-case. Clean-code-guard informed removing duplicate ownership while retaining rendering. Test-guard informed actual controls, external HTTP substitution and original assertions. No dependency, version, migration, hosted change or publication. All global architecture/technology/SOLID gates remain open.

## Fingerprints

- `lib/features/onboarding/presentation/screens/college_departments_screen.dart`: `978f1a2f76cbad5bb245d4794bd29b6edd07aed14d419605a7b224fd46458328`

- `lib/features/institutional/presentation/providers/institutional_provider.dart`: `72e25d5fb5a17cb02ae2e4fccbf883254ae595deacc697ed6855b6bd1992673c`

- `lib/features/institutional/institutional.dart`: `de2dd0f85317acc776bc9be2d083ad9fc631a02fa692ecf51952bf6d8d018f17`

- `lib/features/feed/presentation/providers/post_mentions_provider.dart`: `73d9ba1bd4c3713c18e9ceb744688d59519523cf75317bc0d434e39b714c7b53`

- `lib/features/colleges/presentation/legacy_college_data.dart`: `834d74e56d0f5946f6fa184f85bcce3744aa2f81884c92c30b70d6f76df58c09`

- `test/features/onboarding/college_departments_state_test.dart`: `ea1c19dd13d887c4fcb8ab73c3081222fa89b9efd8de85e1fda125739584e715`
