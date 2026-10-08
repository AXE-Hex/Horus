# S1 Registration Contract

## Student flow

1. Read the active semester's real course catalog, course prerequisites, registration groups/sections, capacity, and scheduled meetings.
2. Keep a prerequisite-ineligible course visible, report the unsatisfied prerequisite, and prevent selection. This is presentation only; confirmation repeats the check.
3. Choose courses and a single semester-wide Main Group and Section. For every course, the server resolves the physical `course_sections` and `course_sub_sections` rows corresponding to that cohort.
4. Preview the resulting timetable; the student cannot select or edit meeting times.
5. Review the selected semester, server GPA/priority data, open/close times, credit limits, courses, one cohort, capacity, and schedule.
6. Confirm once. Success locks the registration for the semester. S1 provides no student add/drop or post-confirmation cohort change operation.

## Server authority

`confirm_student_registration(p_semester_id, p_group_id, p_section_id, p_course_ids)` accepts only identifiers and the requested course set. It uses `auth.uid()` for the student and obtains current server time, published cumulative-GPA snapshot, credit values, prerequisite status, registration window, course availability, cohort mapping, capacity, and schedule from the database. All course writes and the registration lock occur in one transaction. Any validation error rolls back all writes.

The client may preview capacity and eligibility, but neither is authoritative. It cannot pass GPA, tier, opening time, credit totals, capacity, another student ID, or a permission value.

## Credit and course rules

- Minimum: 9 selected credits for every student.
- GPA below 2.00: maximum 12 credits.
- GPA 2.00 or greater: maximum 18 credits.
- Prerequisite grades, course status, semester, and duplicate enrollment are rechecked in confirmation.
- Failed/retake courses receive no automatic priority and are not auto-selected.
- Course choice must yield a complete, conflict-free timetable for the chosen group/section.

## Cohort and capacity

The group and section IDs are relational identities; display names are not integrity keys. Every selected course must resolve under the same group/section IDs. Child section capacities are distributed evenly, with deterministic remainder assignment. Confirmation locks the common S1 schedule/capacity key before reading and writing seat occupancy. One seat cannot be claimed by two concurrent confirmations.

## Error outcomes

The repository converts known database outcomes to safe typed failures: registration closed, priority not open, prerequisite missing, below/above credits, section full, group/section mismatch, timetable conflict/data invalid, already registered, course unavailable, unauthorized, forbidden, and generic conflict. Raw database diagnostics are retained as causes for development diagnostics, not rendered to users.

## Data boundary

S1 adds `registration_groups`, `registration_sections`, configurable `registration_priority_bands`, priority publication and snapshot records, registration windows, and derived capacity events/views. It relates existing semester/course/section/registration/schedule records instead of duplicating those domains. The forward-only migration is documented in the completion report. Production has not been migrated.

## Runtime closure status — 2026-10-02

CPH2239 was exercised with an isolated app package compiled for `http://127.0.0.1:55321`; local startup diagnostics reported `Environment: LOCAL`. The student journey reached real seeded catalog data, a visible prerequisite lock, one global group/section, changing live timetable, review, confirmation, and the semester lock. An exact GPA 2.00 student showed Tier 4 and an 18-credit limit; confirmation remained disabled below 9 credits and opened automatically at the server-authorized time without restarting the app. A GPA 3.50 student (Tier 1) registered while the GPA 2.00 student's direct RPC was rejected as `priority_window_not_open`.

The actual phone observed section capacity change from 29/30 to 30/30 without a refresh or restart after another local client registered. A full B1 section rendered 30/30, zero seats, and a disabled review control. A separate eligible local API caller received the server's `section_full` response for that same full section; a repository test verifies conversion to the safe `This section has no remaining seats.` message without database details.

Dean, Department Head, and assigned Professor opened the real schedule builder on the phone. Their visible course scopes matched the local college/department/assignment fixtures. A conflicting slot was visibly red and not selectable, conflict reasons were displayed, and an adjacent valid slot remained selectable. The five conflict classes are also covered by local database tests.

**Still unverified:** a synchronized last-seat attempt through two live UI clients that displays the losing phone's SectionFull message. The deterministic local concurrency test is PASS (one winner, one SectionFull, final 1/1, atomic three-course writes), but the additional manual tap attempt used mismatched test section IDs and is not counted as a UI race result. The running UI intentionally disables confirmation when its realtime capacity snapshot says the section is full. The additional losing-client UI response remains unverified. The pre-merge local branch recorded S1 lifecycle status as **COMPLETE** in the historical `docs/CODEX_LOCAL_PHASE_REFERENCE_20261008.md` §57, with this runtime evidence limitation retained; completion does not certify that manual interaction.

Screenshots and safe machine-readable evidence are in `docs/evidence/s1-runtime/`. No production DDL/DML or production migration was performed. During the earlier device setup, a separate IDE launch briefly used the repository's remote-configured `.env`; no credentials were entered and no write action was issued. It may have restored an existing auth session, so an automatic auth refresh cannot be ruled out. All counted runtime testing used the isolated package whose active endpoint was verified as local. S2 was not started.
