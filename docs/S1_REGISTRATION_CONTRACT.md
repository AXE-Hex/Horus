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

The phone was not connected, so the registration screen was not driven through catalog, selection, review, confirmation, or lock using a real client. Local pgTAP and concurrency evidence does not replace that UI journey. The contract is implemented but its complete client journey is not runtime-verified.
