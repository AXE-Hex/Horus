BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.source_policy_proposals WHERE proposal_kind='template'),23,'all template versions are retained');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.source_policy_proposals WHERE proposal_kind='legacy_mapping'),30,'all legacy mappings are represented');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.source_policy_target_reconciliation WHERE proposal_kind='template'),86,'all template actions retain their exact key');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.source_policy_target_reconciliation WHERE proposal_kind='legacy_mapping'),43,'all legacy target proposals are retained');
SELECT extensions.is((SELECT array_agg(proposed_key ORDER BY proposed_key)
  FROM academic_authz.source_policy_target_reconciliation WHERE target_state='unresolved'),
  ARRAY['courses.materials.view','messages.conversation.view','registration.request','registration.review'],
  'unresolved legacy keys are explicitly blocked from canonical equivalence');
SELECT extensions.is((SELECT target_state FROM academic_authz.source_policy_target_reconciliation
  WHERE proposal_kind='template' AND proposal_key='course_group_manager_v1' AND proposed_key='groups.course.create'),
  'candidate_unapproved','candidate keys stay separate from baseline keys');
SELECT extensions.is((SELECT target_state FROM academic_authz.source_policy_target_reconciliation
  WHERE proposal_kind='template' AND proposal_key='student_self_service' AND proposed_key='students.profile.view_own'),
  'baseline_unapproved','a real baseline key still requires approval');
SELECT extensions.ok((SELECT bool_and(activation='disabled') FROM academic_authz.source_policy_proposals),'every proposal remains disabled');
SELECT extensions.throws_ok('UPDATE academic_authz.source_policy_proposals SET activation=activation','42501',NULL,'template and crosswalk history cannot be rewritten');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.source_policy_target_reconciliation','42501',NULL,'proposal reconciliation is private');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
