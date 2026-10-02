# S1 Student Registration — Runtime Closure Record

**Status: INCOMPLETE.** All demonstrated local functional and build gates pass, but the synchronized live UI losing-client response to `SectionFull` was not verified. Do not begin S2.

## Source and safety

- Branch: `feat/s1-student-registration`.
- Starting HEAD for this closure: `0099470d56d29f39763c1cc6cd7b9a09272194d`.
- Forward S1 migration: `supabase/migrations/20261001221538_s1_student_registration_and_schedule_builder.sql`; historical migrations unchanged.
- Tests and fixture operations used local Supabase at loopback; fresh resets replayed the repository migrations and seed. No production DDL/DML or schema push was performed. The final device recheck found CPH2239 disconnected; no later on-device step was run.
- One separate IDE launch during initial phone setup briefly ran the normal package with its remote-configured `.env`. No credentials were entered and no write action was performed; because an existing session may be restored automatically, a production Auth session refresh cannot be ruled out. All counted phone validation used the isolated `com.example.horus.s1closure` APK; device startup logged `Environment: LOCAL` and the active URL was loopback. This limitation is recorded rather than claiming no possible remote Auth traffic.
- Pre-existing `DESIGN_SYSTEM.md` deletion/change, `flutter run.md`, and three logo files were left untouched and unstaged.

## Runtime findings

| Flow | Evidence | Result |
|---|---|---|
| CPH2239 startup / splash | isolated local APK, startup log; cold start around 34 seconds on tested launch | PASS, no startup crash |
| Student login, role and home | local Student Three login; visible profile/dashboard | PASS |
| Logout and re-login | actual phone controls and login form | PASS |
| Protected content after logout | prior local phone walkthrough | PASS |
| Catalog and prerequisite | real local courses; CS301 stayed visible, disabled, and named missing CS201 | PASS |
| GPA priority | GPA 2.00 shown as Tier 4; countdown/open/close shown; pre-open button locked | PASS |
| Higher-tier order | local GPA 3.50 Tier 1 confirmation succeeded before GPA 2.00 opened; lower-tier direct RPC received `priority_window_not_open` | PASS |
| Priority auto-unlock | same phone screen crossed the configured server opening time without app restart; nine-credit review unlocked | PASS |
| Credit UI | below-nine review disabled; GPA 2.00 displayed max 18; earlier <2.00 phone scenario displayed max 12 | PASS for exercised values |
| Global group and section | one B/B1 selection applied across all courses; changing global section to B2 changed the complete preview; confirmed B2 registration contained one group and three course rows | PASS |
| Timetable | preview updated on course/cohort edits and displayed professor, TA where assigned, day/time, building and room | PASS |
| Confirm and lock | local phone completed review and confirmation; registered state displayed the lock; local SQL showed all three course registrations in the chosen cohort | PASS |
| Full capacity rendering | phone showed 30/30, zero available seats, and disabled review | PASS |
| Realtime | phone's B1 display changed from 29/30 to 30/30 after a second authenticated local client registered; no refresh/restart | PASS |
| SectionFull server response | eligible local RPC attempt against the same full B1 returned `section_full`; repository unit test verifies safe typed message | PASS at API/mapping levels |
| Losing-client UI error | the manual competing tap targeted different sections, so no valid UI rejection was observed | **NOT VERIFIED** |
| Staff schedule scope | Dean, Department Head, assigned Professor used the actual builder; local visible course lists matched college/department/assignment fixtures | PASS |
| Conflict slots | actual builder displayed red disabled conflicting slots, reasons, and an adjacent valid interval; local pgTAP covers all five conflict classes | PASS for observed UI and server rules; not every conflict type staged alone visually |

The first attempt at manual last-seat UI contention targeted B1 from client B while the phone was viewing B3. It is expressly not counted as a race result. The current full-section control becomes disabled when Realtime delivers the full event. The local deterministic integration race remains authoritative for transaction safety, but the requested synchronized losing-client UI message is a mandatory closure item and remains open.

## Verification

| Check | Result |
|---|---|
| `dart format --output=none --set-exit-if-changed .` | PASS — 271 files, no changes |
| `dart analyze` | PASS — no issues |
| `dart run custom_lint` | PASS — no issues |
| Full Flutter suite with coverage | PASS — 126/126 |
| Local fresh reset | PASS — 24 migrations applied from zero and seed succeeded |
| pgTAP | PASS — 339 assertions in 9 files |
| `supabase db lint --local` | PASS — no schema errors |
| Storage/Auth API suite | PASS — all script checks |
| Development accounts | PASS — 12/12 |
| Role-route verifier | PASS — 21 roles × 48 protected routes; 30 permission codes |
| Automated last-seat concurrency | PASS — one success, one `SectionFull`, final 1/1; all three writes atomic |
| Android Debug | PASS — isolated source-matched build |
| Android Release APK | PASS — isolated source-matched build |
| Android AAB | PASS — isolated source-matched build |
| Web Release | PASS — isolated source-matched build |
| Linux Debug | PASS — isolated source-matched build |
| Linux Release | PASS — isolated source-matched build |
| `git diff --check` | Pending final documentation edit |

Coverage: 3,405 / 16,188 lines (21.0%). All six platform builds were rerun from a source-matched isolated copy after the navigation capability fix. Machine-readable build durations and artifact paths are in `docs/evidence/s1-runtime/build-results.json`.

## Local runtime diagnostics and unrelated observation

No registration/RPC/realtime exception was observed during the counted registration journey. App diagnostics confirmed the local environment. Debug feed renders visible 19-pixel right-overflow markers on the development feed; this is an unrelated pre-existing feed issue and was not modified as part of S1. No production domain work or UI redesign was started.

## Commit and completion decision

The source change in this closure lets `schedules.manage` reach `/control`, from which the existing scoped schedule builder is available. Regression coverage asserts Dean, Department Head, and Professor can reach the shared destination when granted that capability. Code commits: `47a4149` (live capacity and canonical registration lock) and `8ef5c75` (schedule access and mobile layout). Documentation and runtime evidence are committed separately. No push was made; S2 was not started.

**S1 remains INCOMPLETE until a valid local two-client last-seat UI race confirms the losing client receives the safe `SectionFull` message.**
