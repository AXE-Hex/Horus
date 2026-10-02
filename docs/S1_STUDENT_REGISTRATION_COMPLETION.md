# S1 Student Registration — Runtime Closure Record

**Status: COMPLETE.** The final mandatory CPH2239 losing-client test passed against isolated local Supabase: the phone's real registration RPC lost the same-section one-seat race, displayed the safe `SectionFull` message, and converged to the full `1/1` capacity over the existing Realtime subscription. Do not begin S2 without separate authorization.

## Source and safety

- Branch: `feat/s1-student-registration`.
- Starting HEAD for the final single-blocker closure: `23ddb9d12f2fe10080b5b98880a0db79e21df6b5`.
- Earlier runtime-closure baseline: `0099470d56d29f39763c1cc6cd7b9a09272194d`; its historical findings below remain recorded where relevant.
- Forward S1 migration: `supabase/migrations/20261001221538_s1_student_registration_and_schedule_builder.sql`; historical migrations unchanged.
- Tests and fixture operations used local Supabase at loopback; earlier fresh resets replayed the repository migrations and seed. No production DDL/DML or schema push was performed. An earlier recheck found CPH2239 disconnected; it was reconnected for this final closure run on 2026-10-02.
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
| Same-section one-seat race | Both students used Fall 2026, the same three 3-credit courses, the same group B, and exact section B1. Capacity was 0/1. A temporary local row-lock gate held requests until both the independent Student Two RPC and phone confirmation RPC were active, then released them. | PASS — independent local Student Two won; CPH2239 Student Three lost |
| SectionFull server response | CPH2239's RPC returned the `section_full` condition; the repository maps it to `RegistrationFailure.sectionFull` and the safe message shown below. | PASS |
| Losing-client UI error | CPH2239 displayed `This section has no remaining seats.` in the review screen; Confirm remained disabled, with no raw Postgres/RPC details, false success, crash, or stuck loading state. | PASS — [phone screenshot](evidence/s1-runtime/phone-losing-client-section-full.png) |
| Losing-client Realtime capacity | Without refresh or restart, the same phone review screen displayed `Capacity: 1/1 · 0 seats remaining`; the section was full and confirmation disabled. | PASS — [phone screenshot](evidence/s1-runtime/phone-losing-client-realtime-capacity.png) |
| Atomic race result | Student Two has one S1 registration and three selected-course rows; CPH2239 Student Three has zero S1 registration/course rows; final section capacity is 1/1. Student Three had one legacy `enrollments` row for DEV-CS201 dated before fixture setup; it remained unchanged and was not written by the failed RPC. | PASS — no writes from the losing attempt and no overbooking |
| Staff schedule scope | Dean, Department Head, assigned Professor used the actual builder; local visible course lists matched college/department/assignment fixtures | PASS |
| Conflict slots | actual builder displayed red disabled conflicting slots, reasons, and an adjacent valid interval; local pgTAP covers all five conflict classes | PASS for observed UI and server rules; not every conflict type staged alone visually |

The first attempt at manual last-seat UI contention targeted B1 from client B while the phone was viewing B3; it is expressly not counted. A later attempt also let Client B finish before the phone tap arrived; it was reset locally and is not counted. The final counted run used the same B1 selection on both clients and released a temporary local-only row lock after both real RPC requests were active. Student Two committed all three selected courses; CPH2239 received `SectionFull`. The temporary lock changed no row values. Screenshots and machine-readable evidence are in `docs/evidence/s1-runtime/`.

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
| `git diff --check` | PASS — final documentation/evidence changes |

Coverage: 3,405 / 16,188 lines (21.0%). All six platform builds were rerun from a source-matched isolated copy after the navigation capability fix. Machine-readable build durations and artifact paths are in `docs/evidence/s1-runtime/build-results.json`.

## Local runtime diagnostics and unrelated observation

No unhandled registration/RPC/Realtime exception was observed. The expected `SectionFull` rejection was mapped to the safe inline UI message. App diagnostics confirmed the local environment. Debug feed renders visible 19-pixel right-overflow markers on the development feed; this is an unrelated pre-existing feed issue and was not modified as part of S1. No production domain work or UI redesign was started.

## Commit and completion decision

Earlier S1 source changes let `schedules.manage` reach `/control`, from which the existing scoped schedule builder is available. Regression coverage asserts Dean, Department Head, and Professor can reach the shared destination when granted that capability. Code commits: `47a4149` (live capacity and canonical registration lock) and `8ef5c75` (schedule access and mobile layout). This final runtime evidence is documentation-only. No push was made; S2 was not started.

The remote-configured `.env` incident disclosure above is retained: no production DDL/DML or manual remote write was performed; an automatic saved Auth-session refresh could not be ruled out. All counted S1 verification, including this final same-section race, used isolated local runtime configuration only.

**S1 STATUS: COMPLETE.** This closes S1 only; S2 has not started, and nothing was pushed.
