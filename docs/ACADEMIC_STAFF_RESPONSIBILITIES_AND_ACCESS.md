# HORUS — Academic staff responsibilities and access boundary

**Scope:** academic leadership and teaching-staff roles in Flutter and the
checked-in Supabase schema. This is a security/product design contract, not an
additional task-status tracker. The canonical task register remains the sole
task-status source.

## Decision rules

1. **Fair distribution means role-appropriate responsibility, not equal grants.**
   Separate policy, administration, course operations, assessment and support.
2. **Least privilege:** authenticated, active identity + current role assignment
   + grant on that role + trusted university/college/department/course scope +
   current semester/teaching assignment + resource state.
3. **Write vs approve vs publish are different permissions.** Do not infer
   publication from `grades.manage` or college oversight.
4. **Multiple roles:** union of individually valid role-and-scope pairs, not
   combining a role from one appointment with a permission from another.
5. **UI does not authorize data.** Every table, RPC, Storage and Realtime
   endpoint must independently check scope, even for deep links.
6. **No policy changes without institutional agreement:** grade publication,
   grade appeals, late attendance changes, TA grading limits, university-wide
   rector access, delegation to assistant/coordinator, private student exports.

## Responsibility matrix

A mark means an intended responsibility **only where the checked-in implementation
and scoped backend contract already support it**. The last section lists
decisions and features that remain unimplemented.

| Role | Primary responsibility | Operational access currently represented |
| --- | --- | --- |
| Rector | Institutional policy and oversight | College/department/course administration grants, university announcements, registration review and advisor assignment; not a blanket override of every private record |
| Dean | Faculty accountability | Scoped departments/courses, registration priorities and groups in faculty, schedules, advisor assignment and registration review |
| Department head | Department operations | Department courses, assigned department schedules, registration review, TA administration grants; no grade publication |
| Assistant head | Delegated departmental support | Course/schedule grants and TA administration catalog; schedule-builder write RPC is **not** yet authorized for this title and requires a distinct delegation policy |
| Academic coordinator | Academic calendar coordination | Course/schedule grants and announcements; **not** autonomous student-registration-window management |
| Professor | Lead teaching and assessment | Assigned course attendance, materials, evaluation components/marks, submission, teaching schedule, scoped TA grading delegation |
| Lecturer | Assigned teaching and evaluation | Attendance, materials, academic assessments for assigned courses; no automatic TA-management or course-catalog administration |
| Teaching assistant | Practicals and sections | Assigned-course attendance and materials; per-component grade entry only after an explicit active professor delegation; no final grading publication |
| Academic advisor | Student support | Assigned advisee progress and registration review within current advisor relationship |
| Registrar officer | Formal registration | Authorized registration and review workflows, not grading or teaching |
| Librarian | Library operations | Library management only; no course-file teaching privilege by default |

### Learner and staff experiences

- Home/feed, institution directory, account, notifications and support appear
  only when their own grants or authenticated routes allow them.
- Course list must show only assigned teaching courses or genuinely managed
  departments/colleges. An active database course-management grant is not
  permission to view all students' private records.
- Course workspace provides overview, announcements, materials, schedule,
  exams and permitted attendance/grading/people tools; remove duplicate
  navigation and hide unimplemented assignment operations.
- Staff attendance uses an approved enrolled roster and enforces active
  teaching assignment on database reads and writes.
- The schedule builder is exposed only for dean, department head or assigned
  professor until separate role-specific schedule and registration scope RPCs
  exist. Other schedule grants still allow scoped schedule *viewing*.
- Teaching assistant grade editing remains *component-grant specific*. A
  visible grades tab must never imply permission to change every mark.
- Student transcript/GPA and financial operations must not appear for staff
  absent explicit independent grants and backend policies.

## Alignment changes proposed in the companion code

- Keep existing grants unchanged and repair multiple-role S1 scope checks
  by matching a current role with its *own* permission and resource scope.
- Preserve the existing schedule-manager roles at the server boundary rather
  than unintentionally opening registration-window controls to coordinators.
- Filter course navigation by available functionality, remove the duplicate
  Groups destination, suppress the unfinished group-management shortcut, and
  keep unsupported assignment deep links read-only.
- Require the selected course ID for TA assignment; generic professor-profile
  management remains read-only for new assignments until course context exists.
  No existing assignments are migrated and existing uniqueness rules remain.
- Provide staff-scoped attendance roster editing and prevent attendance
  creation or updates for pending enrollments.
- Do not create or alter production accounts, roles or hosted data.

## Decisions requiring owner/institutional approval

1. **Grade approval:** department examination committee vs head vs dean,
   review separation, return-for-correction, final publication and appeals.
   Current S2 evaluation supports assessment entry and submission, not this
   entire approval lifecycle.
2. **Coordinator and assistant-head delegation:** which schedule changes
   can be saved, approved, published and for which departments/terms?
   Reuse schedule operations but keep registration windows separately gated.
3. **TA authority:** may a TA send section-only announcements, mark practical
   assessments after delegation, and edit attendance after the session date?
   Define duration, approver, expiration and audit.
4. **TA assignments:** existing professor-profile-wide management and database
   course-scoped RLS differ. Choose whether to migrate legacy unscoped
   assignments into per-course/term assignments, with uniqueness and rollback
   verification.
5. **Course tasks:** define owner, submission, due date, late policy,
   moderation, feedback and visibility before enabling the unimplemented
   course Assignments tab.
6. **Institutional analytics:** faculty/department performance read scope,
   aggregate suppression for small student cohorts and export permissions
   require privacy review before granting any new student-progress reads.

## Security evidence required before merge/release

- Replay all migrations in an isolated local Supabase stack; run the full
  pgTAP suite including the new staff scope and approved-enrollment tests.
- Flutter formatter/analyzer, focused route/course widget tests, broader
  regression tests, Android and web builds if runners are provisioned.
- Verify denied URL, direct PostgREST, RPC and storage calls for wrong course,
  department and college; expired/multiple roles; unapproved enrollment;
  revoked TA grade component; inactive account and account switch.
- Review changes to existing enrollment records and unscoped TA assignments
  separately; no destructive migration, remote deployment or grading-policy
  approval is implied here.
