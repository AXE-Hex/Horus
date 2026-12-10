BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(9);

INSERT INTO auth.sessions(id,user_id,created_at,updated_at)
VALUES ('dc110000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000004',now(),now()),
       ('dc110000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000005',now(),now()),
       ('dc110000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000008',now(),now());
SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);

SELECT extensions.ok(NOT has_function_privilege('anon','public.get_course_workspace_enrollment_count(uuid)','EXECUTE')
  AND NOT has_function_privilege('service_role','public.get_course_workspace_enrollment_count(uuid)','EXECUTE'),
  'The course count RPC is reserved for authenticated academic actors');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"dc110000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is(public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid),3::bigint,
  'Course owner sees the complete eligible enrollment total');
SELECT extensions.is(public.get_course_workspace_enrollment_count('dc110000-0000-4000-8000-000000000004'),NULL::bigint,
  'An unknown course reveals no aggregate');

RESET ROLE;
UPDATE public.enrollments SET status='cancelled' WHERE id='e2000000-0000-4000-8000-000000000004';
SET LOCAL ROLE authenticated;
SELECT extensions.is(public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid),2::bigint,
  'Cancelled enrollments are excluded without changing the course scope');

RESET ROLE;
INSERT INTO public.enrollments(student_id,course_id,semester,semester_id,status)
SELECT student_id,course_id,'Fixture duplicate term alias',semester_id,'approved'
FROM public.enrollments WHERE id='e2000000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT extensions.is(public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid),1::bigint,
  'Conflicting same-term enrollment rows fail closed and cannot inflate the count');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"dc110000-0000-4000-8000-000000000002"}',true);
SELECT extensions.is(public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid),NULL::bigint,
  'The teaching assistant assignment does not grant a course-wide aggregate');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"dc110000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is(public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid),NULL::bigint,
  'An enrolled student does not see a course-wide aggregate');

RESET ROLE;
INSERT INTO public.colleges(id,code,name_en,name_ar)
VALUES ('dc110000-0000-4000-8000-000000000005','CW-OTHER','Other College','كلية أخرى');
UPDATE public.profiles SET college_id='dc110000-0000-4000-8000-000000000005',department_id=NULL
WHERE id='d0000000-0000-4000-8000-000000000004';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"dc110000-0000-4000-8000-000000000001"}',true);
SELECT extensions.is(public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid),NULL::bigint,
  'Changing college ends access even if the old faculty assignment is still present');

RESET ROLE;
DELETE FROM auth.sessions WHERE id='dc110000-0000-4000-8000-000000000001';
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok(
  $$SELECT public.get_course_workspace_enrollment_count(current_setting('test.course')::uuid)$$,
  '42501','AUTH_REQUEST_UNAVAILABLE','The RPC requires a live academic session');

SELECT * FROM extensions.finish();
ROLLBACK;
