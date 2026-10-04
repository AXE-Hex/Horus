BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

-- R1 targets HA-01/02/04 through authenticated public RPCs, using local synthetic fixtures.
UPDATE public.schedules SET professor_id='d0000000-0000-4000-8000-000000000004',
  teaching_assistant_id='d0000000-0000-4000-8000-000000000005'
WHERE id='e5000000-0000-4000-8000-000000000001';
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
VALUES ('f9000000-0000-4000-8000-000000000001','authenticated','authenticated','r1-professor@example.invalid','{}');
UPDATE public.profiles SET college_id='d1000000-0000-4000-8000-000000000001',
  department_id='d2000000-0000-4000-8000-000000000001'
WHERE id='f9000000-0000-4000-8000-000000000001';
DELETE FROM public.user_roles WHERE user_id='f9000000-0000-4000-8000-000000000001';
INSERT INTO public.user_roles(user_id,role_id)
SELECT 'f9000000-0000-4000-8000-000000000001',id FROM public.role_definitions WHERE code='professor';
UPDATE public.schedules SET professor_id='f9000000-0000-4000-8000-000000000001',
  teaching_assistant_id='d0000000-0000-4000-8000-000000000005'
WHERE id IN ('e5000000-0000-4000-8000-000000000002','e5000000-0000-4000-8000-000000000003');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT set_config('r1.context',public.create_s2_grading_context(
  'c1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000004')::text,true);
SELECT set_config('r1.other_context',public.create_s2_grading_context(
  'c1000000-0000-4000-8000-000000000002','e1000000-0000-4000-8000-000000000001',
  'f9000000-0000-4000-8000-000000000001')::text,true);
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.lives_ok($$SELECT public.create_s2_grade_component(
  current_setting('r1.context')::uuid,'coursework','Coursework','أعمال الفصل','STANDARD',100,1)$$,
  'HA-01 recognized assigned Lead can create a component');
SELECT set_config('r1.component',(SELECT id::text FROM public.s2_grade_components
  WHERE context_id=current_setting('r1.context')::uuid AND component_key='coursework'),true);
SELECT set_config('request.jwt.claim.sub','f9000000-0000-4000-8000-000000000001',true);
SELECT set_config('r1.other_component',public.create_s2_grade_component(
  current_setting('r1.other_context')::uuid,'coursework','Coursework','أعمال الفصل','STANDARD',100,1)::text,true);
RESET ROLE;


UPDATE public.role_definitions SET code='r1_unknown_professor' WHERE code='professor';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.is(public.get_my_role()::text,NULL::text,'HA-01 unknown role has no canonical role');
SELECT extensions.is(public.has_permission('grades.manage'),false,'HA-01 unknown role has no canonical grade permission');
SELECT extensions.throws_ok($$SELECT public.create_s2_grade_component(
  current_setting('r1.context')::uuid,'unknown','Unknown','غير معروف','STANDARD',1,2)$$,
  '42501',NULL,'HA-01 unknown role cannot create a grade component');
SELECT extensions.throws_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '42501',NULL,'HA-01 unknown role cannot use retained grant RPC');
RESET ROLE;
UPDATE public.role_definitions SET code='professor' WHERE code='r1_unknown_professor';
DELETE FROM public.s2_ta_component_grants WHERE context_id=current_setting('r1.context')::uuid;


UPDATE public.user_roles SET role_id=(SELECT id FROM public.role_definitions WHERE code='regular_student')
WHERE user_id='d0000000-0000-4000-8000-000000000004';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok($$SELECT public.create_s2_grade_component(
  current_setting('r1.context')::uuid,'no_permission','No permission','بدون صلاحية','STANDARD',1,2)$$,
  '42501',NULL,'HA-01 recognized role without grades.manage cannot create a component');
RESET ROLE;
UPDATE public.user_roles SET role_id=(SELECT id FROM public.role_definitions WHERE code='professor')
WHERE user_id='d0000000-0000-4000-8000-000000000004';

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok($$SELECT public.create_s2_grade_component(
  current_setting('r1.other_context')::uuid,'wrong_scope','Wrong scope','نطاق خاطئ','STANDARD',1,2)$$,
  '42501',NULL,'HA-01 valid grade permission does not grant wrong academic context');
SELECT extensions.lives_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  'HA-02 current assigned Lead can use retained grant RPC');
SELECT set_config('r1.grant',(SELECT id::text FROM public.s2_ta_component_grants
  WHERE context_id=current_setting('r1.context')::uuid AND revoked_at IS NULL),true);
RESET ROLE;


UPDATE public.schedules SET professor_id=NULL WHERE course_id='c1000000-0000-4000-8000-000000000001'
  AND semester_id='e1000000-0000-4000-8000-000000000001' AND professor_id='d0000000-0000-4000-8000-000000000004';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
-- A revoked prior grant makes this a fresh request, not a uniqueness failure.
RESET ROLE;
UPDATE public.s2_ta_component_grants SET revoked_at=now(),revoked_by='d0000000-0000-4000-8000-000000000004'
WHERE id=current_setting('r1.grant')::uuid;
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '42501',NULL,'HA-02 removed teaching assignment denies retained grant');
SELECT extensions.throws_ok($$SELECT public.set_s2_grade_component_ta_grants(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,ARRAY['d0000000-0000-4000-8000-000000000005']::uuid[])$$,
  '42501',NULL,'HA-02 removed teaching assignment denies canonical set-grants');
SELECT extensions.throws_ok($$SELECT public.revoke_s2_ta_component(current_setting('r1.grant')::uuid)$$,
  '42501',NULL,'HA-04 removed teaching assignment denies retained revoke even for already revoked grant');
RESET ROLE;
UPDATE public.schedules SET professor_id='d0000000-0000-4000-8000-000000000004' WHERE id='e5000000-0000-4000-8000-000000000001';
DELETE FROM public.s2_ta_component_grants WHERE context_id=current_setting('r1.context')::uuid AND id<>current_setting('r1.grant')::uuid;
UPDATE public.s2_ta_component_grants SET revoked_at=NULL,revoked_by=NULL WHERE id=current_setting('r1.grant')::uuid;


SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT public.reassign_s2_grading_context_lead(current_setting('r1.context')::uuid,'f9000000-0000-4000-8000-000000000001');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '42501',NULL,'HA-02 previous Lead denied after explicit reassignment');
SELECT extensions.throws_ok($$SELECT public.revoke_s2_ta_component(current_setting('r1.grant')::uuid)$$,
  '42501',NULL,'HA-04 previous Lead cannot revoke after reassignment');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT public.reassign_s2_grading_context_lead(current_setting('r1.context')::uuid,'d0000000-0000-4000-8000-000000000004');
RESET ROLE;

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.other_context')::uuid,
  current_setting('r1.other_component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '42501',NULL,'HA-02 Lead of another context cannot grant');
SELECT set_config('request.jwt.claim.sub','f9000000-0000-4000-8000-000000000001',true);
SELECT extensions.throws_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '42501',NULL,'HA-02 assigned non-Lead Professor cannot grant');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT extensions.throws_ok($$SELECT public.grant_s2_ta_component(current_setting('r1.context')::uuid,
  current_setting('r1.component')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '42501',NULL,'HA-02 assigned TA cannot grant');
RESET ROLE;

-- Locked-state fixtures do not invoke the deferred Dean workflow or mutate mark/result history.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT extensions.throws_ok(
  $$SELECT public.revoke_s2_ta_component(current_setting('r1.grant')::uuid)$$,
  '42501',NULL,'HA-04 TA cannot revoke another authority grant');
RESET ROLE;

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.is(public.revoke_s2_ta_component(current_setting('r1.grant')::uuid),true,
  'HA-04 current assigned Lead can revoke in DRAFT');
SELECT extensions.is(public.revoke_s2_ta_component(current_setting('r1.grant')::uuid),false,
  'HA-04 authorized repeat revoke is idempotent while editable');
RESET ROLE;
UPDATE public.s2_ta_component_grants SET revoked_at=NULL,revoked_by=NULL WHERE id=current_setting('r1.grant')::uuid;


UPDATE public.s2_grading_contexts SET workflow_state='RETURNED' WHERE id=current_setting('r1.context')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.is(public.revoke_s2_ta_component(current_setting('r1.grant')::uuid),true,
  'HA-04 current assigned Lead can revoke in RETURNED');
RESET ROLE;
UPDATE public.s2_ta_component_grants SET revoked_at=NULL,revoked_by=NULL WHERE id=current_setting('r1.grant')::uuid;


UPDATE public.s2_grading_contexts SET workflow_state='SUBMITTED' WHERE id=current_setting('r1.context')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok($$SELECT public.revoke_s2_ta_component(current_setting('r1.grant')::uuid)$$,
  '55000',NULL,'HA-04 SUBMITTED context denies retained revoke');
RESET ROLE;
UPDATE public.s2_ta_component_grants SET revoked_at=NULL,revoked_by=NULL WHERE id=current_setting('r1.grant')::uuid;


UPDATE public.s2_grading_contexts SET workflow_state='PUBLISHED' WHERE id=current_setting('r1.context')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok($$SELECT public.revoke_s2_ta_component(current_setting('r1.grant')::uuid)$$,
  '55000',NULL,'HA-04 PUBLISHED context denies retained revoke');
RESET ROLE;

SELECT * FROM extensions.finish();
ROLLBACK;
