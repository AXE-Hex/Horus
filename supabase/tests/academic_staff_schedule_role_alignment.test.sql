BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

-- Test identities and resources are intentionally synthetic and rolled back.
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
  ('b9000000-0000-4000-8000-000000000001','authenticated','authenticated','multi-role@example.invalid','{"full_name":"Dual Assignment"}'),
  ('b9000000-0000-4000-8000-000000000002','authenticated','authenticated','head@example.invalid','{"full_name":"Department Head"}'),
  ('b9000000-0000-4000-8000-000000000003','authenticated','authenticated','assistant@example.invalid','{"full_name":"Assistant Head"}'),
  ('b9000000-0000-4000-8000-000000000004','authenticated','authenticated','coordinator@example.invalid','{"full_name":"Coordinator"}');

INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
  ('b9100000-0000-4000-8000-000000000001','STAFF-1','Staff College 1','كلية الموظفين ١'),
  ('b9100000-0000-4000-8000-000000000002','STAFF-2','Staff College 2','كلية الموظفين ٢');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
  ('b9200000-0000-4000-8000-000000000001','b9100000-0000-4000-8000-000000000001','STAFF-D1','Staff Department 1','القسم ١'),
  ('b9200000-0000-4000-8000-000000000002','b9100000-0000-4000-8000-000000000002','STAFF-D2','Staff Department 2','القسم ٢');

UPDATE public.profiles
SET college_id='b9100000-0000-4000-8000-000000000001',
    department_id='b9200000-0000-4000-8000-000000000001'
WHERE id IN (
  'b9000000-0000-4000-8000-000000000001',
  'b9000000-0000-4000-8000-000000000002',
  'b9000000-0000-4000-8000-000000000003',
  'b9000000-0000-4000-8000-000000000004'
);

INSERT INTO public.user_roles(user_id,role_id)
SELECT v.actor_id,rd.id FROM (VALUES
  ('b9000000-0000-4000-8000-000000000001'::uuid,'dean'),
  ('b9000000-0000-4000-8000-000000000001'::uuid,'professor'),
  ('b9000000-0000-4000-8000-000000000002'::uuid,'department_head'),
  ('b9000000-0000-4000-8000-000000000003'::uuid,'assistant_hod'),
  ('b9000000-0000-4000-8000-000000000004'::uuid,'academic_coordinator')
) AS v(actor_id,role_code)
JOIN public.role_definitions rd ON rd.code=v.role_code;

INSERT INTO public.courses(id,department_id,code,name_en,name_ar,professor_id)
VALUES
  ('b9300000-0000-4000-8000-000000000001','b9200000-0000-4000-8000-000000000002',
    'STAFF-COURSE-1','Cross College Teaching Assignment','تكليف تدريس خارج الكلية',
    'b9000000-0000-4000-8000-000000000001'),
  ('b9300000-0000-4000-8000-000000000002','b9200000-0000-4000-8000-000000000001',
    'STAFF-COURSE-2','Non Assigned Course','مقرر غير مكلف',
    NULL);

INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
  ('b9000000-0000-4000-8000-000000000005','authenticated','authenticated','approved-student@example.invalid','{"full_name":"Approved Student"}'),
  ('b9000000-0000-4000-8000-000000000006','authenticated','authenticated','pending-student@example.invalid','{"full_name":"Pending Student"}');
INSERT INTO public.enrollments(student_id,course_id,semester,status) VALUES
  ('b9000000-0000-4000-8000-000000000005',
    'b9300000-0000-4000-8000-000000000001','staff-test','approved'),
  ('b9000000-0000-4000-8000-000000000006',
    'b9300000-0000-4000-8000-000000000001','staff-test','pending');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000001',true);
SELECT extensions.ok(public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000001'), 'dean manages their own college');
SELECT extensions.ok(NOT public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000002'),
  'dean role cannot manage another college without assignment');
SELECT extensions.ok(public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000002',
  'b9200000-0000-4000-8000-000000000002',
  'b9300000-0000-4000-8000-000000000001'),
  'professor assignment remains valid even when dean role has higher priority');
SELECT extensions.ok(NOT public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000002',
  'b9200000-0000-4000-8000-000000000002',
  'b9300000-0000-4000-8000-000000000002'),
  'professor assignment cannot authorize an unrelated course');

SELECT extensions.lives_ok(
  $sql$INSERT INTO public.attendance(student_id,course_id,date,status,recorded_by)
    VALUES ('b9000000-0000-4000-8000-000000000005',
      'b9300000-0000-4000-8000-000000000001','2026-10-29','present',
      'b9000000-0000-4000-8000-000000000001')$sql$,
  'assigned professor may mark an approved student''s attendance');
SELECT extensions.throws_ok(
  $sql$INSERT INTO public.attendance(student_id,course_id,date,status,recorded_by)
    VALUES ('b9000000-0000-4000-8000-000000000006',
      'b9300000-0000-4000-8000-000000000001','2026-10-29','present',
      'b9000000-0000-4000-8000-000000000001')$sql$,
  '42501', NULL, 'teacher cannot mark pending enrollment as attended');

SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000002',true);
SELECT extensions.ok(public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000001',
  'b9200000-0000-4000-8000-000000000001'), 'head manages assigned department');
SELECT extensions.ok(NOT public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000002',
  'b9200000-0000-4000-8000-000000000002'),
  'head cannot manage another department');

SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000003',true);
SELECT extensions.ok(NOT public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000001',
  'b9200000-0000-4000-8000-000000000001'),
  'assistant HOD is not silently granted schedule RPC rights');

SELECT set_config('request.jwt.claim.sub','b9000000-0000-4000-8000-000000000004',true);
SELECT extensions.ok(NOT public.s1_can_manage_academic_scope(
  'b9100000-0000-4000-8000-000000000001',
  'b9200000-0000-4000-8000-000000000001'),
  'coordinator does not inherit privileged registration RPC rights');

RESET ROLE;
SELECT extensions.finish();
ROLLBACK;
