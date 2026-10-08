BEGIN;

CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

-- Auth trigger creates each account with guest; replace that assignment with
-- controlled canonical fixtures. Every fixture is rolled back at the end.
INSERT INTO auth.users (id, aud, role, email, raw_app_meta_data, raw_user_meta_data)
SELECT ('89000000-0000-4000-8000-' || lpad(n::text, 12, '0'))::uuid,
       'authenticated', 'authenticated',
       'p1project-' || n || '@example.invalid',
       '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb
FROM generate_series(1, 24) AS n;

INSERT INTO public.colleges (id, code, name_en, name_ar)
VALUES
  ('89100000-0000-4000-8000-000000000001', 'P1PA', 'Projects College A', 'كلية أ'),
  ('89100000-0000-4000-8000-000000000002', 'P1PB', 'Projects College B', 'كلية ب');
INSERT INTO public.departments (id, college_id, code, name_en, name_ar)
VALUES
  ('89200000-0000-4000-8000-000000000001', '89100000-0000-4000-8000-000000000001', 'P1PA1', 'Projects Department A1', 'قسم أ١'),
  ('89200000-0000-4000-8000-000000000002', '89100000-0000-4000-8000-000000000001', 'P1PA2', 'Projects Department A2', 'قسم أ٢'),
  ('89200000-0000-4000-8000-000000000003', '89100000-0000-4000-8000-000000000002', 'P1PB1', 'Projects Department B1', 'قسم ب١');

UPDATE public.profiles
SET college_id = '89100000-0000-4000-8000-000000000001',
    department_id = '89200000-0000-4000-8000-000000000001'
WHERE email LIKE 'p1project-%@example.invalid';
UPDATE public.profiles SET department_id = '89200000-0000-4000-8000-000000000002'
WHERE id = '89000000-0000-4000-8000-000000000008';
UPDATE public.profiles
SET college_id = '89100000-0000-4000-8000-000000000002',
    department_id = '89200000-0000-4000-8000-000000000003'
WHERE id = '89000000-0000-4000-8000-000000000009';
UPDATE public.profiles SET department_id = NULL
WHERE id = '89000000-0000-4000-8000-000000000020';

DELETE FROM public.user_roles
WHERE user_id IN (SELECT id FROM auth.users WHERE email LIKE 'p1project-%@example.invalid');
INSERT INTO public.user_roles (user_id, role_id)
SELECT ('89000000-0000-4000-8000-' || lpad(v.n::text, 12, '0'))::uuid, rd.id
FROM (VALUES
  (1, 'student'), (2, 'regular_student'), (3, 'freshman'),
  (4, 'class_representative'), (5, 'professor'), (6, 'lecturer'),
  (7, 'teaching_assistant'), (8, 'student'), (9, 'student'),
  (10, 'guest'), (11, 'parent'), (12, 'recruiter'), (13, 'alumni'),
  (15, 'student'), (16, 'student'), (17, 'student'), (18, 'student'),
  (19, 'student'), (20, 'student'), (21, 'parent'), (21, 'student'),
  (22, 'guest'), (22, 'alumni'), (23, 'dean'), (24, 'student')
) AS v(n, role_code)
JOIN public.role_definitions rd ON rd.code = v.role_code;
UPDATE public.user_roles
SET granted_at = now() - interval '2 days',
    expires_at = now() - interval '1 day'
WHERE user_id = '89000000-0000-4000-8000-000000000015';
UPDATE public.user_roles SET granted_at = now() + interval '1 day'
WHERE user_id = '89000000-0000-4000-8000-000000000016';
UPDATE public.profiles SET is_active = false
WHERE id = '89000000-0000-4000-8000-000000000017';
UPDATE public.profiles SET is_banned = true
WHERE id = '89000000-0000-4000-8000-000000000018';
UPDATE public.profiles SET deleted_at = now()
WHERE id = '89000000-0000-4000-8000-000000000019';

INSERT INTO public.department_projects (id, department_id, title_en, title_ar)
VALUES
  ('89300000-0000-4000-8000-000000000001', '89200000-0000-4000-8000-000000000001', 'A1 project', 'مشروع أ١'),
  ('89300000-0000-4000-8000-000000000002', '89200000-0000-4000-8000-000000000002', 'A2 project', 'مشروع أ٢'),
  ('89300000-0000-4000-8000-000000000003', '89200000-0000-4000-8000-000000000003', 'B1 project', 'مشروع ب١');
INSERT INTO public.notifications (user_id, title, message)
VALUES
  ('89000000-0000-4000-8000-000000000001', 'Own', 'Own notice'),
  ('89000000-0000-4000-8000-000000000009', 'Other', 'Other notice');

SELECT extensions.ok(has_table_privilege('authenticated', 'public.department_projects', 'SELECT'), 'authenticated keeps projects SELECT grant');
SELECT extensions.ok(NOT has_table_privilege('anon', 'public.department_projects', 'SELECT'), 'anon has no projects SELECT grant');
SELECT extensions.ok(NOT has_table_privilege('authenticated', 'public.department_projects', 'INSERT'), 'direct INSERT grant removed');
SELECT extensions.ok(NOT has_table_privilege('authenticated', 'public.department_projects', 'UPDATE'), 'direct UPDATE grant removed');
SELECT extensions.ok(NOT has_table_privilege('authenticated', 'public.department_projects', 'DELETE'), 'direct DELETE grant removed');
SELECT extensions.is((SELECT count(*)::integer FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'department_projects' AND cmd = 'ALL'
    AND permissive = 'PERMISSIVE'), 0, 'no permissive FOR ALL SELECT bypass remains');
SELECT extensions.ok(EXISTS (SELECT 1 FROM pg_policies
  WHERE schemaname = 'public' AND tablename = 'department_projects'
    AND policyname = 'department_projects_account_boundary' AND permissive = 'RESTRICTIVE'),
  'account boundary remains restrictive');

SET LOCAL ROLE authenticated;

-- All seven permitted roles read only the exact department row. The WHERE id
-- assertions also exercise direct-ID requests rather than UI filtering.
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000001', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'student reads own department');
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects WHERE id = '89300000-0000-4000-8000-000000000002'), 0, 'student cannot read same-college other department by ID');
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects WHERE id = '89300000-0000-4000-8000-000000000003'), 0, 'student cannot read cross-college project by ID');
SELECT extensions.is((SELECT count(*)::integer FROM public.notifications), 1, 'unrelated notifications RLS still allows own row');
SELECT extensions.is((SELECT count(*)::integer FROM public.notifications WHERE user_id = '89000000-0000-4000-8000-000000000009'), 0, 'unrelated notifications RLS still denies another row');

SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000002', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'regular student reads own department');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000003', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'freshman reads own department');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000004', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'class representative reads own department');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000005', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'professor reads own department');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000006', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'lecturer reads own department');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000007', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'teaching assistant reads own department');

SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000008', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'same-college student sees only assigned department');
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects WHERE id = '89300000-0000-4000-8000-000000000001'), 0, 'same-college direct-ID read denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000009', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'cross-college student sees own department');
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects WHERE id = '89300000-0000-4000-8000-000000000001'), 0, 'cross-college direct-ID read denied');

SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000010', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'guest denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000011', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'parent denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000012', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'recruiter denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000013', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'alumni denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000014', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'no canonical role denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000015', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'expired academic role denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000016', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'future-dated academic role denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000017', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'inactive profile denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000018', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'banned profile denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000019', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'deleted profile denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000020', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'missing department denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000021', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'parent plus valid student role allowed');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000022', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'guest plus alumni remains denied');
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000023', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'dean manager loses direct read');
SELECT extensions.throws_ok($$INSERT INTO public.department_projects(department_id,title_en,title_ar)
  VALUES ('89200000-0000-4000-8000-000000000001','Denied','مرفوض')$$,
  '42501', NULL, 'manager direct INSERT denied');
SELECT extensions.throws_ok($$UPDATE public.department_projects SET title_en='Denied'
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'manager direct UPDATE denied');
SELECT extensions.throws_ok($$DELETE FROM public.department_projects
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'manager direct DELETE denied');

SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000001', true);
SELECT extensions.throws_ok($$INSERT INTO public.department_projects(department_id,title_en,title_ar)
  VALUES ('89200000-0000-4000-8000-000000000001','Denied','مرفوض')$$,
  '42501', NULL, 'student direct INSERT denied');
SELECT extensions.throws_ok($$UPDATE public.department_projects SET title_en='Denied'
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'student direct UPDATE denied');
SELECT extensions.throws_ok($$DELETE FROM public.department_projects
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'student direct DELETE denied');

-- A manager with a separate valid student assignment may read only their
-- exact department; management scope never widens that academic read.
RESET ROLE;
INSERT INTO public.user_roles (user_id, role_id)
SELECT '89000000-0000-4000-8000-000000000023', id
FROM public.role_definitions WHERE code = 'student';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000023', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'manager plus academic role reads exact own department');
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects
  WHERE id = '89300000-0000-4000-8000-000000000002'), 0,
  'manager plus academic role cannot read managed same-college other department');
RESET ROLE;
UPDATE public.user_roles
SET granted_at = now() - interval '2 days', expires_at = now() - interval '1 day'
WHERE user_id = '89000000-0000-4000-8000-000000000023'
  AND role_id = (SELECT id FROM public.role_definitions WHERE code = 'student');
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0,
  'manager plus expired academic role denied');

RESET ROLE;
UPDATE public.user_roles
SET granted_at = now() - interval '2 days', expires_at = now() - interval '1 day'
WHERE user_id = '89000000-0000-4000-8000-000000000021'
  AND role_id = (SELECT id FROM public.role_definitions WHERE code = 'student');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000021', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0,
  'parent plus expired academic role denied');

-- Revoke and alter canonical assignments under fixture owner, then re-enter
-- the real authenticated database role for each assertion.
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000024', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 1, 'student readable before revocation');
RESET ROLE;
DELETE FROM public.user_roles WHERE user_id = '89000000-0000-4000-8000-000000000024';
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'revoked role denied immediately');

RESET ROLE;
UPDATE public.role_definitions SET is_active = false WHERE code = 'lecturer';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000006', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'inactive role definition denied');
RESET ROLE;
UPDATE public.role_definitions SET is_active = true WHERE code = 'lecturer';

DELETE FROM public.role_permissions rp USING public.role_definitions rd, public.permissions p
WHERE rp.role_id = rd.id AND rp.permission_id = p.id
  AND rd.code = 'freshman' AND p.code = 'profiles.read';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub', '89000000-0000-4000-8000-000000000003', true);
SELECT extensions.is((SELECT count(*)::integer FROM public.department_projects), 0, 'academic role without profiles.read denied');

RESET ROLE;
SET LOCAL ROLE anon;
SELECT extensions.throws_ok($$SELECT id FROM public.department_projects
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'anonymous direct-ID SELECT denied');
SELECT extensions.throws_ok($$INSERT INTO public.department_projects(department_id,title_en,title_ar)
  VALUES ('89200000-0000-4000-8000-000000000001','Denied','مرفوض')$$,
  '42501', NULL, 'anonymous direct INSERT denied');
SELECT extensions.throws_ok($$UPDATE public.department_projects SET title_en='Denied'
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'anonymous direct UPDATE denied');
SELECT extensions.throws_ok($$DELETE FROM public.department_projects
  WHERE id='89300000-0000-4000-8000-000000000001'$$,
  '42501', NULL, 'anonymous direct DELETE denied');

RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
