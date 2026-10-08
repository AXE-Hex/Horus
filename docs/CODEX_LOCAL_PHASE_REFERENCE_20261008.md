# Codex local-branch reference captured during 2026-10-08 merge

> **Status: historical, unverified after merge.** These sections were preserved verbatim from the local
> `feat/s1-student-registration` branch's `AGENTS.md` before merging `origin/main`.
> They are not a new task list, do not authorize implementing S2/S3 or a repository split,
> and do not override `AGENTS.md`, `docs/PROJECT_GOALS.md`, relevant canonical S1/S2/S3
> specifications, migrations, or actually validated source code. Re-check implementation
> status on the merged branch before accepting any historical success claims.

The canonical engineering constitution remains `AGENTS.md` (60 durable sections).
This reference prevents branch-specific phase contracts, candidate file lists, and
engineering observations from disappearing during conflict resolution. Treat them as
source material for reconciliation into their appropriate current documents, not as
validated requirements. In particular, possible future package boundaries are an
**unapproved option**, not a migration instruction.

---

## Original local §49: CURRENT HIGH-PRIORITY LARGE FILES

The following existing files are known candidates for decomposition:

```text
feed_screen.dart
settings_screen.dart
digital_id_screen.dart
registration_screen.dart
profile_screen.dart
invoices_screen.dart
create_post_screen.dart
```

Exact current paths and sizes must be verified before modification.

Do not assume this list is exhaustive.

Search the repository for additional oversized source files.

---

## Original local §50: DATABASE CONTRACT AUDIT AREAS

The following are historical areas to verify when a task touches them, not a statement that defects currently exist or authorization to change the database:

1. canonical roles and permissions;
2. profile privacy and update restrictions;
3. missing RLS policies;
4. Flutter ↔ SQL schema mismatches;
5. course prerequisite schema;
6. feed schema mismatches;
7. support ticket schema;
8. registration workflow policies;
9. grade write permissions;
10. attendance policies;
11. notification policies;
12. storage buckets and storage RLS;
13. trusted financial workflows;
14. typed repository contracts;
15. database authorization tests.

Do not attempt to hide these problems with client-side workarounds.

---

## Original local §51: KNOWN CONTRACT RISKS

The repository has previously shown schema-contract inconsistencies.

Examples that must be verified before related work:

```text
courses.name vs courses.name_en/name_ar
courses.credits vs courses.credit_hours
course prerequisites
posts.department_id
post_comments.parent_id
shared_files.college_id
support_tickets
department/college name fields
```

Treat these as audit targets, not assumptions.

Check the current repository because they may have been corrected since this file was written.

---

## Original local §55: FUTURE PACKAGE BOUNDARIES

If a future, explicitly authorized architecture phase extracts packages, preserve the one-product, five-domain experience. A possible source organization is:

```text
horus/
├── packages/
│   ├── horus_core/
│   ├── horus_auth/
│   ├── horus_models/
│   ├── horus_api/
│   ├── horus_permissions/
│   ├── horus_design_system/
│   ├── horus_localization/
│   └── horus_utils/
│
├── supabase/
├── docs/
└── tooling/
```

This is a structural option only, not an approved migration plan. Do not split Horus into role-specific clients or migrate the repository to this structure casually. Any package extraction requires a dedicated, verified phase and must retain the five-domain product architecture.

---

## Original local §57: FROZEN S1 CONTRACT — COMPLETE

S1 is the completed registration and Schedule Builder phase. Preserve these business and security invariants in all later work:

- Registration has a minimum of 9 **credits**, not a minimum number of courses.
- Use server-authoritative cumulative GPA. GPA `< 2.00` allows at most 12 credits; GPA `>= 2.00` allows at most 18 credits. Exactly `2.00` therefore allows 18 credits.
- Registration priority uses configurable GPA tiers and a published, stable server snapshot. The client displays server-returned GPA/tier/window data and cannot choose or override those values.
- Recheck prerequisites, course status/availability, semester, duplicate enrollment, open window, cohort mapping, capacity, and schedule conflicts during server confirmation; client previews are not authoritative.
- Every selected course uses one logical semester-wide Main Group and Section. Do not mix cohorts, silently change cohorts, or auto-switch a student to another group/section.
- Capacity is reserved transactionally under the shared integrity lock. Confirmation writes the course registrations and semester lock atomically; any validation failure rolls back all writes.
- After confirmation, S1 has no student add/drop or Main Group/Section change operation. Do not add one as part of unrelated work.
- Timetable conflicts block confirmation. The overlap predicate is `new_start < existing_end AND new_end > existing_start`; end-to-start touching boundaries are allowed.
- Schedule Builder remains University → Operations → Scheduling. Dean scope is college-bound, Department Head scope department-bound, and Professor scope assigned-course-bound. The server RPC enforces scope, assignment, and conflict rules; clients cannot write student schedules.

Current project lifecycle status is `COMPLETE`. Preserve the evidence limitation in `docs/S1_REGISTRATION_CONTRACT.md`: deterministic local transaction/concurrency coverage passed, but the additional manual losing-client UI response for a synchronized last-seat race was not verified. Do not claim that specific runtime interaction was visually verified.

---

## Original local §58: S2 CONTRACT — PHASED IMPLEMENTATION

S2-1 database foundation and S2-2 Professor/TA structure and mark entry are implemented. S2-3 Dean review/publication, S2-4 student results/Transcript, S2-5 GPA/Academic Progress, and S2-6 Action Plan remain `NOT_STARTED`. Do not implement a later phase during unrelated work; require explicit phase authorization and resolve that phase's blocking decisions first. The canonical detailed contract is `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`; implementation evidence is in the phase reports under `docs/`.

- Exactly one explicitly designated Lead Professor owns the shared grading structure for each canonical Course + Academic Term and controls structure edits and Submit/Resubmit. Other assigned Professors may enter marks only when explicitly authorized. TAs may enter only the revocable component subset granted by the Lead Professor after a legitimate teaching assignment is verified.
- Grade workflow: `Draft → Submit → Dean Review → Dean Publish`. A Dean may return work before publication. There is no Department Head approval step.
- All sections/subsections of a course-term share that one grading structure; each student's marks/results remain tied to the approved enrollment/attempt. Preserve per-attempt historical course/credit/display values and the immutable grading-policy version used.
- Use the approved 4.0 numeric baseline and continuous bands in `docs/S2_GRADES_TRANSCRIPT_GPA_SPEC.md`. Configuration is a University-global baseline with active College override/fallback for grade bands, GPA points, and final-exam ratio. Store/configure as versioned server-side business data; do not hardcode policy as Flutter authority.
- The final-exam minimum ratio is configurable and starts from baseline `0.40`. A final-exam score below the configured minimum yields `FR` under the approved S2 rules. Preserve no Parent academic access until a trusted parent/student relationship is modeled and verified server-side.
- `F`, `FR`, and `ABS` contribute 0 GPA points.
- Preserve every attempt in the transcript. After a retake, the latest attempt is the one counted by the approved S2 GPA rule; do not erase historical attempts.
- S2 adds authoritative Academic Progress semantics and an Academic Action Plan triggered by cumulative GPA `< 2.00`.
- Dean review/Return/Publish, student final results/Transcript, GPA, Academic Progress, and Action Plan remain future S2 phases. Current legacy read surfaces are not authoritative substitutes. S2D-06/07/08/09/10 remain blocking for their affected later phases as listed in the canonical specification.

---

## Original local §59: FUTURE S3 CONTRACT — NOT STARTED

S3 is `NOT_STARTED`. Do not implement these rules during any unrelated task. Existing read-only attendance/exam surfaces do not authorize S3 mutation or scheduling workflows.

## Attendance

- The recorder is the instructor assigned to that session.
- Attendance status is `Present` or `Absent` only.
- Recording opens at session start and closes 15 minutes before session end; the server clock is authoritative.
- Cancelled sessions are excluded from the attendance denominator.
- The universal absence limit is 20%: exactly 20% is `At Limit`; greater than 20% is `Deprived` and results in `F` under S3.
- Continue to display the actual absence percentage. Do not hide it when the limit is crossed.

## Exams

- Types are Midterm, Final, Practical, and Oral.
- Professors prepare exam data collaboratively; department/dean scheduling is followed by Dean review and publish.
- An exam may use multiple rooms, but each student is assigned to one room.
- A room may be reused only by exams that do not overlap.
- Multiple exams on one day are allowed when they do not overlap.

Attendance timing, deprivation, exam planning, room allocation, publication, and conflict rules remain future S3 behavior until that phase is explicitly authorized.

---

## Original local §60: CURRENT POST-ARCH DEBT SNAPSHOT

Use the latest ARCH, POST-ARCH, and U-POLISH reports for debt status; this snapshot is not a claim that the listed capabilities work:

- University visual status is `MINOR_DEBT` after U-POLISH closure, not `MAJOR_DEBT`. Registration and Schedule Builder retain bounded presentation debt; their S1 rules remain unchanged.
- S2-1 and S2-2 are implemented. S2-3 through S2-6 remain `NOT_STARTED`; S3 remains `NOT_STARTED`. Student final results/Transcript, GPA/Progress/Action Plan remain future S2; attendance enforcement and exam operations remain future S3.
- Feed retains documented search/filter/share and non-author-action debt; no Feed content Realtime is claimed.
- Messages retains unsupported attachment, search, presence, receipt, and course-association capabilities; forums remain read-only pending product semantics.
- Courses retains assignment, file open/download, course-chat, roster/scope, and manager limitations recorded by ARCH-5.
- University retains invoice payment/export, rating, specialization-project detail, and exam-map/calendar control debt recorded by the latest University reports.
- Profile / More retains profile-editing presentation RPC calls, session-revocation limitations, and non-authoritative Digital ID attributes.
- The latest global debt report records 9 source-audited placeholder-value/action surfaces (not synthetic data sets); retain their classifications and do not turn them into fake authoritative data.
- Screen-reader/device accessibility and runtime visual checks are not certified. Performance runtime profiling is not certified; report source/widget evidence separately from device/browser measurements.
- Existing S1 runtime evidence limitation remains as stated in §57.

Before changing any category, re-read `docs/POST_ARCH_FINAL_DEBT.md`, `docs/ARCH7_POST_MIGRATION_DEBT.md`, `docs/U_POLISH_REMAINING_DEBT.md`, and the latest relevant domain report. Keep this snapshot current when a substantial task changes debt status.

---
