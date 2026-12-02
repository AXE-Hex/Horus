BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1350000-0000-4000-8000-000000000001','H13-ANCESTRY-A','Synthetic College A','Synthetic College A'),
 ('c1350000-0000-4000-8000-000000000002','H13-ANCESTRY-B','Synthetic College B','Synthetic College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('c1350000-0000-4000-8000-000000000011','c1350000-0000-4000-8000-000000000001','H13-ANCESTRY-DA','Synthetic Department A','Synthetic Department A'),
 ('c1350000-0000-4000-8000-000000000012','c1350000-0000-4000-8000-000000000002','H13-ANCESTRY-DB','Synthetic Department B','Synthetic Department B');
-- The same UUID in two resource types must not imply the same faculty scope.
INSERT INTO public.courses(id,department_id,code,name_en,name_ar) VALUES
 ('c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000012','H13-ANCESTRY-C','Synthetic Course B','Synthetic Course B');
INSERT INTO public.course_sections(id,course_id,name,semester) VALUES
 ('c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000001','I','H13-synthetic-term');
INSERT INTO public.course_sub_sections(id,section_id,name) VALUES
 ('c1350000-0000-4000-8000-000000000041','c1350000-0000-4000-8000-000000000031','I2');

SELECT extensions.is((SELECT college_id FROM academic_authz.resolve_academic_resource_ancestry('college','c1350000-0000-4000-8000-000000000001')),'c1350000-0000-4000-8000-000000000001'::uuid,'college scope resolves its actual identity');
SELECT extensions.is((SELECT college_id FROM academic_authz.resolve_academic_resource_ancestry('department','c1350000-0000-4000-8000-000000000012')),'c1350000-0000-4000-8000-000000000002'::uuid,'department resolves its FK-backed parent');
SELECT extensions.is((SELECT college_id FROM academic_authz.resolve_academic_resource_ancestry('course','c1350000-0000-4000-8000-000000000001')),'c1350000-0000-4000-8000-000000000002'::uuid,'course with the same UUID as another college resolves its own parent');
SELECT extensions.is((SELECT course_id FROM academic_authz.resolve_academic_resource_ancestry('course_section','c1350000-0000-4000-8000-000000000031')),'c1350000-0000-4000-8000-000000000001'::uuid,'section resolves its actual course');
SELECT extensions.is((SELECT college_id FROM academic_authz.resolve_academic_resource_ancestry('course_sub_section','c1350000-0000-4000-8000-000000000041')),'c1350000-0000-4000-8000-000000000002'::uuid,'subsection resolves the entire real parent chain');
SELECT extensions.is((SELECT course_section_id FROM academic_authz.resolve_academic_resource_ancestry('course_sub_section','c1350000-0000-4000-8000-000000000041')),'c1350000-0000-4000-8000-000000000031'::uuid,'I2 belongs to its parent section by FK, not a parsed name');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('course','c1350000-0000-4000-8000-000000000099')),0,'missing resource yields no scope');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('department','c1350000-0000-4000-8000-000000000001')),0,'a college or course UUID is not proof of a department');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('program','c1350000-0000-4000-8000-000000000001')),0,'unreconciled program contract is not fabricated');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('conversation','c1350000-0000-4000-8000-000000000001')),0,'academic scope never grants private conversation membership');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry(NULL,'c1350000-0000-4000-8000-000000000001')),0,'missing resource type cannot imply a faculty');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('college',NULL)),0,'missing resource identity yields no scope');
UPDATE public.courses SET is_active=false WHERE id='c1350000-0000-4000-8000-000000000001';
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('course_sub_section','c1350000-0000-4000-8000-000000000041')),0,'inactive course invalidates its descendant scope');
UPDATE public.courses SET is_active=true WHERE id='c1350000-0000-4000-8000-000000000001';
UPDATE public.departments SET is_active=false WHERE id='c1350000-0000-4000-8000-000000000012';
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('course_section','c1350000-0000-4000-8000-000000000031')),0,'inactive department invalidates descendant scope');
UPDATE public.departments SET is_active=true WHERE id='c1350000-0000-4000-8000-000000000012';
UPDATE public.colleges SET is_active=false WHERE id='c1350000-0000-4000-8000-000000000002';
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('course','c1350000-0000-4000-8000-000000000001')),0,'inactive college invalidates descendant scope');
UPDATE public.colleges SET is_active=true WHERE id='c1350000-0000-4000-8000-000000000002';
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.resolve_academic_resource_ancestry('course_sub_section','c1350000-0000-4000-8000-000000000041')),1,'independent reactivation restores only the actual chain');
SELECT extensions.ok(NOT (SELECT prosecdef FROM pg_proc WHERE oid='academic_authz.resolve_academic_resource_ancestry(text,uuid)'::regprocedure),'resolver cannot elevate through SECURITY DEFINER');
SELECT extensions.ok(NOT has_function_privilege('anon','academic_authz.resolve_academic_resource_ancestry(text,uuid)','EXECUTE'),'anonymous cannot invoke private scope resolver');
SELECT extensions.ok(NOT has_function_privilege('authenticated','academic_authz.resolve_academic_resource_ancestry(text,uuid)','EXECUTE'),'authenticated cannot use resolver as an existence oracle');
SELECT extensions.ok(NOT has_function_privilege('service_role','academic_authz.resolve_academic_resource_ancestry(text,uuid)','EXECUTE'),'service role has no implicit private resolver access');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($sql$SELECT * FROM academic_authz.resolve_academic_resource_ancestry('course','c1350000-0000-4000-8000-000000000001')$sql$,'42501',NULL,'direct client resolver access is denied');
RESET ROLE;

-- The same exact typed path is required at the protected write boundary.
SELECT extensions.ok(academic_authz.lock_permission_resource_scope('college',
  'c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000001'),
  'college locks its own active scope');
SELECT extensions.ok(academic_authz.lock_permission_resource_scope('department',
  'c1350000-0000-4000-8000-000000000012','c1350000-0000-4000-8000-000000000002'),
  'department locks its college ancestry');
SELECT extensions.ok(academic_authz.lock_permission_resource_scope('course',
  'c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000002'),
  'course resolves and locks its own typed ancestry');
SELECT extensions.ok(academic_authz.lock_permission_resource_scope('course_section',
  'c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000002'),
  'section retains the assigned course ancestry');
SELECT extensions.ok(academic_authz.lock_permission_resource_scope('course_sub_section',
  'c1350000-0000-4000-8000-000000000041','c1350000-0000-4000-8000-000000000002'),
  'subsection locks every active ancestor');
SELECT extensions.ok(NOT academic_authz.lock_permission_resource_scope('course',
  'c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000001'),
  'an identical college UUID does not replace the course college');
SELECT extensions.ok(NOT academic_authz.lock_permission_resource_scope('program',
  'c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000002'),
  'unsupported resource types deny');
UPDATE public.courses SET is_active=false WHERE id='c1350000-0000-4000-8000-000000000001';
SELECT extensions.ok(NOT academic_authz.lock_permission_resource_scope('course_sub_section',
  'c1350000-0000-4000-8000-000000000041','c1350000-0000-4000-8000-000000000002'),
  'an inactive course prevents writes for its descendants');
UPDATE public.courses SET is_active=true,department_id='c1350000-0000-4000-8000-000000000011'
WHERE id='c1350000-0000-4000-8000-000000000001';
SELECT extensions.ok(NOT academic_authz.lock_permission_resource_scope('course_sub_section',
  'c1350000-0000-4000-8000-000000000041','c1350000-0000-4000-8000-000000000002'),
  'a reassigned section no longer matches its former college');
SELECT extensions.is((
  SELECT count(*)::integer FROM pg_roles
  WHERE rolname IN ('anon','authenticated','service_role')
    AND has_function_privilege(oid,'academic_authz.lock_permission_resource_scope(text,uuid,uuid)','EXECUTE')
), 0, 'the locking helper has no client execution grant');

SELECT * FROM extensions.finish();
ROLLBACK;
