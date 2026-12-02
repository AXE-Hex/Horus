# V4 implementation checkpoint

Task-status authority: `planning/HORUS_TASKS_AND_37_PHASE_SCHEDULE.md`. This directory contains derived evidence only. No competing live CSV/checklist tracker was created.

## V4-P0-001 — Schedule Builder identity isolation

P0 ordering exception: reproduced cross-account data retention is prioritized under Master risk escalation. Outstanding W00–W03 applicability review is not considered complete.

Changed source: `lib/features/academic/presentation/screens/schedule_builder_screen.dart`. New test: `test/features/academic/schedule_builder_identity_test.dart`. The outer screen now watches Auth and scopes the existing editor to identity, college, department, roles and permission context. Existing repositories, RPC parameters, backend authorization and controls are retained. Unready identity does not start a new data load.

Before: actual widget/repository test retained `PRIVATE first` after changing Auth identity. After: focused identity + 360/768-pixel layout checks passed (3 tests); initial analysis clean. Full academic regression initially failed its loading-state Back test (152 pass/1 fail). Inspection showed the test needed an explicit loading Auth override after the new dependency; that boundary fixture was supplied without changing its Back assertion. The unready-identity surface retains the original Back action. Final academic module run: 153 passed, exit 0; analysis clean, exit 0. Initial fixture setup timeouts are retained in logs; complete group/conflict fixtures were supplied to reach loaded state. Auth/HTTP are controlled boundaries, not proof of hosted authorization.

Remaining: server-backed Schedule Builder fields still require full Riverpod ownership review. Delayed requests, logout and permission-loss tests remain open. No entire principle/module is signed off. All 29 architecture obligations remain independently unclosed.

Prior protection: all 3,762 protected archive hashes reverified in this run; current baseline recorded 3,729 nonignored regular files, which is not a semantic first-party denominator. V4 reconciles 227 starter tasks with 16 retained V3 module tasks; dependency validation found no cycles. Prior passing test totals were not promoted to V4 evidence.

Four V3 Master reference files are absent from the current Master directory. Existing V3 staging remains intact. The current docs tree initially contained Master and ai only; missing old audit content was not reconstructed or overwritten. Only this requested new evidence directory is created.

Automatic approval review rejected a separate live TASK_BACKLOG/PREAUTH_EXECUTION_TASKS pair due to competing authority risk. The safer existing canonical tracker update passed review. No bypass, package/version change, new product feature, academic authorization, backend change or publication occurred.

Final changed paths additionally include `test/features/academic/schedule_ui_experience_test.dart` (explicit loading Auth fixture only). Existing custom lint and architecture checks passed. Complete builds, full-project tests, backend and physical-device checks were not rerun for this V4 batch and are not claimed.

## Subsequent foundation and immutable-state batch

See W00_W03_EVIDENCE.md and RUN_STATE.json for current evidence. Three additional source integrity corrections protect course prerequisites, identity roles/tags and permission grants from external mutation. The controlled-HTTP inbox test synchronization defect was reproduced and corrected without removing assertions. Final full suite: 953 passed. Tool tests: 17 passed. Generation: 10 unchanged; formatting: 543 unchanged; analyzer/lint clean. W00 complete; W01-005 active. Every global technology/principle closure remains open. No new backend, migration, feature, authorization system, dependency, release or hosted change.
