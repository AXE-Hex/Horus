BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(10);

-- Reproduce the established hosted constraint name in this rolled-back fixture.
ALTER TABLE public.teaching_assistants
  RENAME CONSTRAINT teaching_assistants_profile_professor_course_key
  TO teaching_assistants_course_assignment_unique;

INSERT INTO auth.sessions (id, user_id, created_at, updated_at) VALUES
  ('75a00000-0000-4000-8000-000000000001', 'd0000000-0000-4000-8000-000000000004', now(), now()),
  ('75a00000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000008', now(), now());

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"75a00000-0000-4000-8000-000000000001"}', true);
SELECT set_config('test.second_assignment', public.ensure_course_teaching_assistant(
  'c1000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000005')::text, true);
RESET ROLE;
UPDATE public.teaching_assistants SET ta_role = 'Synthetic laboratory support'
  WHERE id = current_setting('test.second_assignment')::uuid;
SET LOCAL ROLE authenticated;
SELECT extensions.is(public.ensure_course_teaching_assistant(
  'c1000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000005'),
  current_setting('test.second_assignment')::uuid, 'retry returns the original assignment ID');
SELECT extensions.is((SELECT ta_role FROM public.teaching_assistants
  WHERE id = current_setting('test.second_assignment')::uuid),
  'Synthetic laboratory support','retry keeps the existing responsibility label');
SELECT extensions.is((SELECT count(*) FROM public.teaching_assistants
  WHERE profile_id = 'd0000000-0000-4000-8000-000000000005'
    AND professor_id = 'd0000000-0000-4000-8000-000000000004' AND is_active),
  2::bigint, 'the first and second assignments both remain active');
SELECT extensions.throws_ok($q$SELECT public.ensure_course_teaching_assistant(
  'c1000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000008')$q$,
  '42501', 'TA_ASSIGNMENT_UNAVAILABLE', 'a student is not an eligible candidate');

RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM public.audit_logs
  WHERE table_name = 'teaching_assistants' AND record_id = current_setting('test.second_assignment')::uuid),
  1::bigint, 'a retry generates no duplicate audit event');
UPDATE public.teaching_assistants SET is_active = false
  WHERE id = current_setting('test.second_assignment')::uuid;
SET LOCAL ROLE authenticated;
SELECT extensions.is(public.ensure_course_teaching_assistant(
  'c1000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000005'),
  current_setting('test.second_assignment')::uuid, 'reassignment restores the same identity');
SELECT extensions.is((SELECT ta_role FROM public.teaching_assistants
  WHERE id = current_setting('test.second_assignment')::uuid),
  'Synthetic laboratory support','reactivation keeps the existing responsibility label');

SELECT set_config('request.jwt.claims',
  '{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"75a00000-0000-4000-8000-000000000002"}', true);
SELECT extensions.throws_ok($q$SELECT public.ensure_course_teaching_assistant(
  'c1000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000005')$q$,
  '42501', 'TA_ASSIGNMENT_UNAVAILABLE', 'an enrolled student cannot assign staff');
RESET ROLE;

INSERT INTO public.colleges(id, code, name_en, name_ar)
VALUES ('75a00000-0000-4000-8000-000000000003','TA-OTHER','Other test faculty','Other test faculty');
UPDATE public.profiles SET college_id='75a00000-0000-4000-8000-000000000003', department_id=NULL
  WHERE id='d0000000-0000-4000-8000-000000000005';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims',
  '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"75a00000-0000-4000-8000-000000000001"}', true);
SELECT extensions.throws_ok($q$SELECT public.ensure_course_teaching_assistant(
  'c1000000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000005')$q$,
  '42501', 'TA_ASSIGNMENT_UNAVAILABLE', 'an out-of-faculty assistant cannot be scoped to a course');
RESET ROLE;
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.ensure_course_teaching_assistant(uuid,uuid)', 'EXECUTE'), 'anonymous execution is denied');
SELECT * FROM extensions.finish();
ROLLBACK;
