-- Generated inactive H13 mapping and template proposals.
SET LOCAL standard_conforming_strings=on;
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM academic_authz.catalog_imports
    WHERE source_path='docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv' AND sha256='36c4aab6bd73e8db03e33876fcf67989549b8e610cc4a3a932f91dfbd524a33e') THEN
    RAISE EXCEPTION 'Policy proposals do not match the imported source revision';
  END IF;
END;
$$;
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM academic_authz.catalog_imports
    WHERE source_path='docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv' AND sha256='e60dba22875130ef2f2a162e1ce6b2b26c936c756f271dc59d40bb3304b1d6e8') THEN
    RAISE EXCEPTION 'Policy proposals do not match the imported source revision';
  END IF;
END;
$$;
CREATE TABLE academic_authz.source_policy_proposals (
  proposal_kind text NOT NULL CHECK (proposal_kind IN ('template','legacy_mapping')),
  proposal_key text NOT NULL CHECK (length(btrim(proposal_key))>0),
  revision integer NOT NULL CHECK (revision>0),
  scope_or_classification text NOT NULL,
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path),
  activation text NOT NULL DEFAULT 'disabled' CHECK (activation='disabled'),
  PRIMARY KEY (proposal_kind,proposal_key,revision),
  CHECK (
    (proposal_kind='template' AND source_path='docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv')
    OR (proposal_kind='legacy_mapping' AND revision=1 AND source_path='docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv')
  )
);
CREATE INDEX source_policy_proposal_source_idx ON academic_authz.source_policy_proposals(source_path);
CREATE TABLE academic_authz.source_policy_proposal_actions (
  proposal_kind text NOT NULL,
  proposal_key text NOT NULL,
  revision integer NOT NULL,
  proposed_key text NOT NULL CHECK (length(btrim(proposed_key))>0),
  PRIMARY KEY (proposal_kind,proposal_key,revision,proposed_key),
  FOREIGN KEY (proposal_kind,proposal_key,revision)
    REFERENCES academic_authz.source_policy_proposals(proposal_kind,proposal_key,revision) ON DELETE RESTRICT
);

-- An unresolved label must remain visible for reconciliation without becoming a
-- canonical action. Even existing targets remain proposed and unapproved.
CREATE VIEW academic_authz.source_policy_target_reconciliation
WITH (security_invoker=true) AS
  SELECT a.proposal_kind,a.proposal_key,a.revision,a.proposed_key,
    CASE WHEN baseline.permission_key IS NOT NULL THEN 'baseline_unapproved'
         WHEN candidate.permission_key IS NOT NULL THEN 'candidate_unapproved'
         ELSE 'unresolved' END AS target_state
  FROM academic_authz.source_policy_proposal_actions a
  LEFT JOIN academic_authz.permission_catalog baseline ON baseline.permission_key=a.proposed_key
  LEFT JOIN academic_authz.permission_key_candidates candidate ON candidate.permission_key=a.proposed_key;
REVOKE ALL ON TABLE academic_authz.source_policy_target_reconciliation
  FROM PUBLIC, anon, authenticated, service_role;
INSERT INTO academic_authz.source_policy_proposals (proposal_kind, proposal_key, revision, scope_or_classification, source_path) VALUES
  ('template', 'student_self_service', '1', 'Self/own enrollment, governed by ownership policy; no administrative grant', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'course_lecturer', '1', 'Assigned course offering(s), active term', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'section_assistant', '1', 'Assigned section(s) only', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'course_coordinator', '1', 'Assigned course offering, explicit delegation for staffing', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'academic_advisor', '1', 'Assigned advisees only', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'department_operator', '1', 'One department', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'faculty_operator', '1', 'One faculty, no reserved decisions', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'exam_officer', '1', 'Named examination session/cycle', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'exam_controller', '1', 'Named exam/committee scope, not arbitrary publication', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'registrar_operator', '1', 'Assigned applicants and approved enrollment processes', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'results_publisher', '1', 'Approved result batches only, independent approver proof', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'research_supervisor', '1', 'Assigned research and postgraduate students', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'quality_officer', '1', 'Approved QA unit/program', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'project_supervisor', '1', 'Assigned projects', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'faculty_announcement_publisher', '1', 'One faculty; approved audience/content', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'department_permission_delegate', '1', 'ONLY the explicit allowlisted grantable keys within a department', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'committee_participant', '1', 'Named active committee and individual agenda items', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'campus_services_operator', '1', 'Particular service/unit; split templates in implementation', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'financial_case_operator', '1', 'Assigned cases; exclude own/related finances', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'clinical_supervisor', '1', 'Named placements/trainees, not patient records', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'faculty_social_post_publisher_v1', '1', 'One verified faculty and approved social audience', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'course_group_manager_v1', '1', 'Named assigned offering', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('template', 'study_group_owner_v1', '1', 'Own permitted study group', 'docs/registers/PERMISSION_TEMPLATE_PROPOSALS.csv'),
  ('legacy_mapping', 'announcements.create', '1', 'KEEP_SEPARATE_FROM_PUBLISH', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'attendance.manage', '1', 'SPLIT_AND_SCOPE', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'attendance.read', '1', 'SPLIT_OWNER_VS_ASSIGNED', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'colleges.manage', '1', 'SPLIT_VERIFY_LEGAL_AUTHORITY', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'courses.enroll', '1', 'SPLIT_VERIFY_ENROLLMENT', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'courses.manage', '1', 'SPLIT_HIGH_RISK', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'departments.manage', '1', 'SPLIT_DEPARTMENT_SCOPE', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'forums.access', '1', 'MUST_NOT_IMPLY_UNRELATED_CONVERSATIONS', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'finance.read', '1', 'SPLIT_OWN_VS_FINANCE_CASE', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'grades.manage', '1', 'CRITICAL_SPLIT_NO_UNILATERAL_APPROVAL', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'grades.read', '1', 'SPLIT_SELF_AND_ACADEMIC', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'groups.manage', '1', 'LEGACY_SPLIT_CANDIDATES', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'jobs.read', '1', 'UNMAPPED_DEFER_DISABLED', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'library.manage', '1', 'VERIFY_DOMAIN_AND_CURRENT_SCHEMA', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'materials.read', '1', 'REQUIRE_ENROLLMENT_OR_ASSIGNMENT', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'materials.upload', '1', 'SPLIT_SUBMISSION_VS_PUBLISH', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'notifications.read', '1', 'SELF_OWNERSHIP_POLICY', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'posts.create', '1', 'REUSE_LEGACY_KEY_SCOPED_NOT_FACULTY_ALL', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'profiles.read', '1', 'FIELD_LEVEL_PROFILE_PROJECTION', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'profiles.self_edit', '1', 'ALLOWLISTED_OWN_PROFILE_FIELDS', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'ratings.submit', '1', 'VERIFY_REAL_BACKEND', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'registration.manage', '1', 'SPLIT_AND_APPROVE', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'registration.review', '1', 'REVIEW_IS_NOT_APPROVAL', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'schedule.read', '1', 'SCOPE_OWN_OR_ASSIGNED', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'schedules.manage', '1', 'SPLIT_AND_APPROVE', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'students.advise', '1', 'NAMED_ADVISEE_ONLY', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'students.assign_advisor', '1', 'VERIFY_ASSIGNMENT_AUTHORITY', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'students.progress.read', '1', 'OWN_OR_ASSIGNED', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'support.submit', '1', 'SUPPORT_SCREEN_CURRENTLY_INFO_ONLY', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv'),
  ('legacy_mapping', 'teaching_assistants.manage', '1', 'SPLIT_VERIFY_COMPETENCE', 'docs/registers/LEGACY_PERMISSION_CROSSWALK_30.csv');
INSERT INTO academic_authz.source_policy_proposal_actions (proposal_kind, proposal_key, revision, proposed_key) VALUES
  ('template', 'student_self_service', '1', 'students.profile.view_own'),
  ('template', 'student_self_service', '1', 'grades.view_own'),
  ('template', 'student_self_service', '1', 'attendance.view_own'),
  ('template', 'student_self_service', '1', 'assignments.submission.submit'),
  ('template', 'student_self_service', '1', 'quizzes.attempt'),
  ('template', 'student_self_service', '1', 'complaints.submit'),
  ('template', 'student_self_service', '1', 'appeals.submit'),
  ('template', 'student_self_service', '1', 'certificates.request'),
  ('template', 'course_lecturer', '1', 'courses.materials.create'),
  ('template', 'course_lecturer', '1', 'courses.materials.update'),
  ('template', 'course_lecturer', '1', 'courses.materials.publish'),
  ('template', 'course_lecturer', '1', 'courses.lectures.create'),
  ('template', 'course_lecturer', '1', 'assignments.create'),
  ('template', 'course_lecturer', '1', 'assignments.publish'),
  ('template', 'course_lecturer', '1', 'grades.enter'),
  ('template', 'course_lecturer', '1', 'grades.submit'),
  ('template', 'section_assistant', '1', 'courses.sections.manage'),
  ('template', 'section_assistant', '1', 'attendance.mark'),
  ('template', 'section_assistant', '1', 'assignments.view_submissions'),
  ('template', 'section_assistant', '1', 'assignments.grade'),
  ('template', 'section_assistant', '1', 'assignments.feedback.write'),
  ('template', 'course_coordinator', '1', 'courses.dashboard.manage'),
  ('template', 'course_coordinator', '1', 'courses.materials.publish'),
  ('template', 'course_coordinator', '1', 'courses.staff.assign'),
  ('template', 'course_coordinator', '1', 'schedule.draft.update'),
  ('template', 'course_coordinator', '1', 'assignments.publish'),
  ('template', 'academic_advisor', '1', 'advising.students.view'),
  ('template', 'academic_advisor', '1', 'advising.notes.create'),
  ('template', 'academic_advisor', '1', 'advising.recommendation.submit'),
  ('template', 'academic_advisor', '1', 'advising.academic_plan.propose'),
  ('template', 'department_operator', '1', 'department.staff.view'),
  ('template', 'department_operator', '1', 'department.courses.coordinate'),
  ('template', 'department_operator', '1', 'department.workload.propose'),
  ('template', 'department_operator', '1', 'department.plan.create'),
  ('template', 'department_operator', '1', 'department.reports.view'),
  ('template', 'faculty_operator', '1', 'faculty.members.view'),
  ('template', 'faculty_operator', '1', 'faculty.plan.create'),
  ('template', 'faculty_operator', '1', 'faculty.statistics.view'),
  ('template', 'faculty_operator', '1', 'faculty.reports.export'),
  ('template', 'exam_officer', '1', 'exams.plan.create'),
  ('template', 'exam_officer', '1', 'exams.plan.review'),
  ('template', 'exam_officer', '1', 'exams.invigilation.assign'),
  ('template', 'exam_officer', '1', 'schedule.review'),
  ('template', 'exam_controller', '1', 'grades.review'),
  ('template', 'exam_controller', '1', 'grades.verify'),
  ('template', 'exam_controller', '1', 'exams.absence.record'),
  ('template', 'exam_controller', '1', 'grades.correction.review'),
  ('template', 'registrar_operator', '1', 'admissions.applications.review'),
  ('template', 'registrar_operator', '1', 'admissions.documents.verify'),
  ('template', 'registrar_operator', '1', 'registration.enroll'),
  ('template', 'registrar_operator', '1', 'registration.drop'),
  ('template', 'registrar_operator', '1', 'students.records.update'),
  ('template', 'results_publisher', '1', 'grades.publish'),
  ('template', 'research_supervisor', '1', 'research.progress.review'),
  ('template', 'research_supervisor', '1', 'research.project.manage'),
  ('template', 'research_supervisor', '1', 'postgraduate.thesis.review'),
  ('template', 'quality_officer', '1', 'quality.evidence.submit'),
  ('template', 'quality_officer', '1', 'quality.indicators.record'),
  ('template', 'quality_officer', '1', 'assessment.report.generate'),
  ('template', 'project_supervisor', '1', 'projects.deliverables.review'),
  ('template', 'project_supervisor', '1', 'projects.feedback.write'),
  ('template', 'project_supervisor', '1', 'projects.tasks.assign'),
  ('template', 'faculty_announcement_publisher', '1', 'announcements.review'),
  ('template', 'faculty_announcement_publisher', '1', 'announcements.publish'),
  ('template', 'faculty_announcement_publisher', '1', 'announcements.pin'),
  ('template', 'department_permission_delegate', '1', 'access.grants.view'),
  ('template', 'department_permission_delegate', '1', 'access.grants.grant'),
  ('template', 'department_permission_delegate', '1', 'access.grants.revoke'),
  ('template', 'committee_participant', '1', 'councils.agenda.submit'),
  ('template', 'committee_participant', '1', 'councils.vote.cast'),
  ('template', 'committee_participant', '1', 'committees.recommendation.submit'),
  ('template', 'campus_services_operator', '1', 'housing.application.review'),
  ('template', 'campus_services_operator', '1', 'library.loans.manage'),
  ('template', 'campus_services_operator', '1', 'activities.participants.manage'),
  ('template', 'financial_case_operator', '1', 'finance.fees.view_assigned'),
  ('template', 'financial_case_operator', '1', 'finance.payment.verify'),
  ('template', 'financial_case_operator', '1', 'scholarships.review'),
  ('template', 'clinical_supervisor', '1', 'clinical.logbook.review'),
  ('template', 'clinical_supervisor', '1', 'clinical.evaluation.enter'),
  ('template', 'clinical_supervisor', '1', 'clinical.attendance.record'),
  ('template', 'faculty_social_post_publisher_v1', '1', 'posts.create'),
  ('template', 'course_group_manager_v1', '1', 'groups.course.create'),
  ('template', 'course_group_manager_v1', '1', 'groups.course.manage_members'),
  ('template', 'course_group_manager_v1', '1', 'groups.course.archive'),
  ('template', 'study_group_owner_v1', '1', 'groups.study.create'),
  ('template', 'study_group_owner_v1', '1', 'groups.study.manage_members'),
  ('legacy_mapping', 'announcements.create', '1', 'announcements.create'),
  ('legacy_mapping', 'attendance.manage', '1', 'attendance.mark'),
  ('legacy_mapping', 'attendance.manage', '1', 'attendance.correct'),
  ('legacy_mapping', 'attendance.manage', '1', 'attendance.finalize'),
  ('legacy_mapping', 'attendance.read', '1', 'attendance.view_own'),
  ('legacy_mapping', 'attendance.read', '1', 'attendance.view_assigned'),
  ('legacy_mapping', 'colleges.manage', '1', 'faculty.profile.edit'),
  ('legacy_mapping', 'colleges.manage', '1', 'faculty.members.assign'),
  ('legacy_mapping', 'courses.enroll', '1', 'registration.enroll'),
  ('legacy_mapping', 'courses.enroll', '1', 'registration.request'),
  ('legacy_mapping', 'courses.manage', '1', 'courses.catalog.update'),
  ('legacy_mapping', 'courses.manage', '1', 'courses.offering.create'),
  ('legacy_mapping', 'courses.manage', '1', 'courses.offering.update'),
  ('legacy_mapping', 'courses.manage', '1', 'courses.staff.assign'),
  ('legacy_mapping', 'courses.manage', '1', 'courses.materials.publish'),
  ('legacy_mapping', 'departments.manage', '1', 'department.profile.update'),
  ('legacy_mapping', 'departments.manage', '1', 'department.staff.assign'),
  ('legacy_mapping', 'forums.access', '1', 'messages.conversation.view'),
  ('legacy_mapping', 'forums.access', '1', 'messages.send'),
  ('legacy_mapping', 'finance.read', '1', 'finance.fees.view_assigned'),
  ('legacy_mapping', 'grades.manage', '1', 'grades.enter'),
  ('legacy_mapping', 'grades.manage', '1', 'grades.submit'),
  ('legacy_mapping', 'grades.manage', '1', 'grades.review'),
  ('legacy_mapping', 'grades.manage', '1', 'grades.approve'),
  ('legacy_mapping', 'grades.manage', '1', 'grades.publish'),
  ('legacy_mapping', 'grades.read', '1', 'grades.view_own'),
  ('legacy_mapping', 'grades.read', '1', 'grades.review'),
  ('legacy_mapping', 'groups.manage', '1', 'groups.study.create'),
  ('legacy_mapping', 'groups.manage', '1', 'groups.course.create'),
  ('legacy_mapping', 'groups.manage', '1', 'groups.course.manage_members'),
  ('legacy_mapping', 'materials.read', '1', 'courses.materials.view'),
  ('legacy_mapping', 'materials.upload', '1', 'courses.materials.create'),
  ('legacy_mapping', 'materials.upload', '1', 'courses.materials.update'),
  ('legacy_mapping', 'posts.create', '1', 'posts.create'),
  ('legacy_mapping', 'registration.manage', '1', 'registration.enroll'),
  ('legacy_mapping', 'registration.manage', '1', 'registration.drop'),
  ('legacy_mapping', 'registration.review', '1', 'registration.review'),
  ('legacy_mapping', 'schedules.manage', '1', 'schedule.draft.update'),
  ('legacy_mapping', 'schedules.manage', '1', 'schedule.publish'),
  ('legacy_mapping', 'students.advise', '1', 'advising.students.view'),
  ('legacy_mapping', 'students.advise', '1', 'advising.notes.create'),
  ('legacy_mapping', 'teaching_assistants.manage', '1', 'courses.staff.assign'),
  ('legacy_mapping', 'teaching_assistants.manage', '1', 'courses.staff.remove');
ALTER TABLE academic_authz.source_policy_proposals ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.source_policy_proposals FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.source_policy_proposals FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER source_policy_proposals_immutable BEFORE UPDATE OR DELETE ON academic_authz.source_policy_proposals
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
ALTER TABLE academic_authz.source_policy_proposal_actions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.source_policy_proposal_actions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.source_policy_proposal_actions FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER source_policy_proposal_actions_immutable BEFORE UPDATE OR DELETE ON academic_authz.source_policy_proposal_actions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
