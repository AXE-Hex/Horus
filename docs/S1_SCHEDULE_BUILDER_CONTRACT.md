# S1 Schedule Builder Contract

## Scope

Schedules attach a course and semester to a registration Main Group and optional Section, day, start/end, activity type, assigned Professor, optional Teaching Assistant, and room/building. The student sees the matching published timetable after choosing a cohort and never chooses meeting times.

## Authorization

- Dean: course scope is limited to the Dean's college.
- Department Head: course scope is limited to the Department Head's department.
- Professor: course must be assigned to that professor.

These rules are checked in database RPCs, in addition to the Flutter route capability. Teaching assistant assignments are validated against the course and TA records. Direct student schedule writes are denied.

## Conflict definition

Two same-day meetings conflict when `new_start < existing_end AND new_end > existing_start`. End-to-start adjacency is allowed. The server checks:

1. mandatory course meetings for the same Main Group;
2. activity meetings for the same Section;
3. the same Professor;
4. the same TA;
5. the same room/location.

`preview_schedule_time_slots` returns candidate 30-minute starts and all detected conflict causes. The builder shows conflicted choices red and disabled. `save_schedule_slot` reruns the checks under the shared advisory lock; preview is never trusted as the integrity boundary.

## Concurrency and registration

Schedule writes/deletes and final student registration take the common `horus:s1:schedule-integrity` advisory lock. This prevents a schedule change from racing with the final conflict check and registration. A conflict in stored timetable data blocks registration with a safe schedule-data outcome; the server does not silently move a student to another cohort.

## Verification and limits

Local pgTAP covers the five conflict classes, overlap boundaries, permission scope, and candidate slot conflict output. SQL authorization tests include an assigned and unassigned professor and scoped leadership roles. No device-based visual check of red/disabled choices was possible; CPH2239 was disconnected.

## Runtime closure status — 2026-10-02

On CPH2239 with the isolated local app, Dean, Department Head and assigned Professor all reached the existing schedule builder. Live course options excluded out-of-scope sentinel courses: Dean saw college scope, Department Head saw their department, and Professor saw assigned courses only. The selected slot list displayed red disabled conflicts with cause text; a conflicting tap did not change the selected time, while an adjacent available interval remained selectable. The Dean view showed a temporary local multi-cause slot including professor, TA, room and section causes. The role-specific screenshots are in `docs/evidence/s1-runtime/`.

Local pgTAP covers group, section, professor, TA and room conflict rules, including the adjacent interval boundary. Visual runtime inspection did not separately stage and screenshot a group-only conflict; that visual detail remains covered by the database/widget contracts rather than claimed as individually observed.
