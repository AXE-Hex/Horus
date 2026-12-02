# Academic projects — integration contract (development)

Existing route: /specialization-projects. Existing public department_projects remains the single project identity; private academic_project_* tables extend it.

## Server API

- save_academic_project: accepts department, term, course (nullable), program (nullable), level, kind, bilingual title, description, team scope, min/max (1..50), requirements, deliverable array, rubric array, and UTC deadlines. Null project ID creates a draft, non-null updates a draft. Published configuration is locked.
- get_academic_project_creation_options(p_semester_id): authorized departments, courses, programs, study_levels. Use returned IDs, never guess or expose unrelated identities.
- set_academic_project_lifecycle(p_project_id,p_action): publish, close, cancel. No hard deletion.
- list_academic_projects(p_semester_id,p_limit,p_offset): server-scoped catalog; can_manage and my_team_id are actor-specific.
- create_academic_project_team(p_project_id,p_name): creates a team and accepted leader membership.
- invite_academic_project_student(p_team_id,p_student_number): exact student number, generic unavailable response, 20 attempts/hour, pending invitation expires in 48h or at team deadline. No directory enumeration. No automatic membership before acceptance.
- respond_academic_project_invitation(p_invitation_id,p_accept): accepted, declined, revoked, expired; revalidates scope and capacity atomically. Multiple pending invitations do not reserve seats.
- get_my_academic_project_invitations(): recipient-owned inbox.
- get_academic_project_teams(p_project_id,p_limit,p_offset): manager's teams or student's own team only.
- manage_academic_project_team(p_team_id,p_action,p_target_id): lock, leave, remove_member, transfer_leader, revoke_invite, disband.
- submit_academic_project(p_team_id,p_answers): versioned text/HTTPS-link answers; locked team, required deliverables, deadline, eligibility enforced.
- get_academic_project_submissions(p_team_id): authorized team members and managers only.
- review_academic_project_submission(p_submission_id,p_scores,p_feedback): scores keyed by rubric IDs; each score bounded by points. Returns earned and maximum; does not write official course grades.

Deliverables: [{id,title,kind: text|link|file,required: boolean}]. File kinds are reserved for later secure Storage integration; required file deliverables cannot currently be submitted. Rubric: [{id,title,points}].

Team scope wire values: same_section, same_group, same_specialization, same_college. Course projects require confirmed course registration/approved enrollment for the exact term. Specialization matching uses verified program memberships, not display labels. Year is authoritative student_academic_year_status. Group/section require confirmed student_registrations. The leader counts towards min/max.

Notifications insert into existing notifications table with project_id metadata, action_url /specialization-projects; clients must re-fetch the relevant scoped RPC after the notification. Do not treat notification data as authorization.

## UI acceptance

Student: eligible catalog, search/filter, project details, requirements, min/max and deadline, create a team, invite by exact student ID, inbox accept/decline, member management, lock, versioned submissions, grades/feedback.
Staff: authorized creation options, draft editor, publish/close/cancel, team roster, submissions and rubric grading.
Use Material 3, responsive layout, Slang ar/en/de/zh, Riverpod 3, scope-keyed provider state, no global spinner during ordinary refresh. Keep historical legacy rows intact. Secure attachment upload, delivery receipts, pagination UI, real-time manager roster updates, and native integration tests require further work.

## Verified hosted database
Rolled-back SQL tests passed draft isolation, publication, eligibility, invitation ownership, decline and accept, min/max, duplicate membership, team privacy, lock, required text delivery, versioned submission, close, disband/recreate, rubric bound, student review denial, and review visibility.
Actual student IDs and confirmed enrollment/group rows are currently missing; no real student IDs or payment records were fabricated. Group/section and multi-device tests remain pending.
