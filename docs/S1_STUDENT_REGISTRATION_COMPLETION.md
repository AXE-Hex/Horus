# S1 Student Registration Completion Record

**Status: INCOMPLETE — device/runtime and end-to-end verification remain.**

S1 adds an end-to-end database-backed registration path and staff timetable builder. This report records evidence gathered on 2026-10-02 against the local Supabase stack only. No production database was modified or used for tests. No S2 work was started.

## Source state

- Source commit: `5ac43a9c0521ae6fa3296a0e035857bc92fdd86b`
- Branch: `feat/s1-student-registration`
- Forward migration: `supabase/migrations/20261001221538_s1_student_registration_and_schedule_builder.sql`
- Historical migrations were not edited. No production migration was applied.
- Three existing untracked logo images and unrelated documentation changes were left untouched and unstaged.

## Implemented contracts

- Server-derived cumulative GPA snapshot per semester/college, with configurable college priority bands and published snapshot; one opening time per tier.
- Registration windows can be set at the college, department, or course scope by Dean, Department Head, or an assigned Professor respectively. Scope is checked in database functions.
- `confirm_student_registration` derives `auth.uid()`, GPA snapshot, credit totals, time, prerequisites, course state, group/section mappings, availability, timetable consistency, and capacity in one transaction. Client GPA, priority, credit totals, clock, and seat count are not accepted as authority.
- Registration has a 9-credit minimum. A GPA below 2.00 permits up to 12 credits; GPA 2.00 and above permits up to 18.
- Students select one logical group and section for the semester. The server resolves each course's physical section rows and locks the registration after success.
- Group capacity is split deterministically and as evenly as possible between its child sections. Capacity events are updated by the registration trigger and exposed to the existing Supabase Realtime stream.
- Schedule writes and registration confirmation serialize through the shared schedule-integrity advisory lock. Schedule checks include group, section, professor, TA, and room overlap with half-open interval semantics.
- The schedule builder now asks the server for 30-minute start slots with conflict causes. Conflicting choices render disabled and red; save is also revalidated server-side.
- Registration and builder UI retain the existing Horus glass/mobile components. Student meeting times are not editable.

## Verification record

| Check | Result |
|---|---|
| Dart format check | PASS — 266 files, no changes |
| `dart analyze` | PASS — no issues |
| `dart run custom_lint` | PASS — no issues |
| Flutter tests with coverage | PASS — 113/113 |
| Line coverage | 2,896 / 16,142 = 17.9% |
| Local fresh database reset | PASS — new migration replayed from zero |
| Local pgTAP | PASS — 339 tests across 9 files |
| Local database lint | PASS — no schema errors |
| Storage/Auth API suite | PASS — all existing checks |
| Development accounts | PASS — 12/12 |
| Role-route verifier | PASS — 21 roles × 48 protected routes; 30 permissions |
| Last-seat concurrency | PASS — one success, one `SectionFull`, final capacity 1/1; all three selected course rows committed atomically |
| Android Debug | PASS |
| Android Release APK | PASS — `build/app/outputs/flutter-apk/app-release.apk` |
| Android Release AAB | PASS — `build/app/outputs/bundle/release/app-release.aab` |
| Web Release | PASS |
| Linux Debug | PASS |
| Linux Release | PASS |
| `git diff --check` | PASS before report edits; rerun after final docs |

The pgTAP count includes S1 assertions for GPA tier ordering/snapshot behavior, credit boundaries, prerequisites, group/section consistency, atomic rollback/locking, route-scope enforcement, schedule conflicts, and server-returned candidate slots. The concurrency script creates and cleans isolated local fixtures.

## Not verified / blockers

- CPH2239 was not present in `adb devices -l`; only the Linux desktop appeared in `flutter devices`. No device launch, login, logout, re-login, or student registration smoke test was performed. Status: **BLOCKED — DEVICE NOT CONNECTED**.
- No end-to-end UI flow has exercised catalog → selection → review → confirmation against the running local backend. Flutter tests cover the credit/time rules and route policy, not the full registration widget journey.
- There is no two-client realtime subscription test proving that a second running client receives a capacity update. The app uses the Supabase Postgres change stream and the table is published, but live propagation remains **UNTESTED**.
- Staff role scopes and conflict enforcement were tested by local SQL contracts; red/disabled slot rendering was built and compiled, but not visually exercised on a device.
- Registration business rules and database atomicity passed local tests, but this does not establish that every final Definition of Done item has passed in the app.

Because these required verification gates remain, S1 is not declared complete. No production database was modified. S2 was not started.

## Final runtime closure attempt — 2026-10-02

- Git branch/HEAD verified: `feat/s1-student-registration` / `cee13575b276bc39ee142d8e6b5395267348dd9c`.
- `adb devices -l`: no Android device attached; no `unauthorized` device entry. `flutter devices` listed only the Linux desktop.
- Result: **S1 BLOCKED — CPH2239 NOT AVAILABLE**. Startup/login/logout/re-login and every on-device registration/schedule-builder visual step below are **NOT RUN**.
- Local Supabase service status is available. No local fixture mutation was made in this closure attempt; no production endpoint was queried.
- Registration journey, prerequisite-lock screen, UI credit/priority states, global selection propagation, UI timetable metadata, final confirmation/lock, full-section rejection presentation, two-client realtime capacity update, and staff conflict red/locked rendering remain **NOT VERIFIED AT RUNTIME**.
- No implementation defect was discovered because the requested runtime screens could not be exercised. Existing local DB/UI-unit/build results remain as listed above.
- Pre-existing unrelated working-tree items remain untouched and uncommitted. No new code or database change was made; no push; S2 not started.
