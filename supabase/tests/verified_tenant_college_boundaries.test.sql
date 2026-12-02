BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(20);

SELECT set_config('test.college', (SELECT department.college_id::text
  FROM public.courses course JOIN public.departments department ON department.id=course.department_id
  WHERE course.id='c1000000-0000-4000-8000-000000000001'), true);
SELECT extensions.is_empty('SELECT * FROM academic_authz.tenants','migration assigns no tenants');
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000004','course','c1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000001')$q$,
  'valid academic ancestry without a verified tenant binding yields no trusted scope');
SELECT extensions.ok(NOT has_function_privilege('authenticated','academic_authz.resolve_trusted_academic_scope(uuid,text,uuid,uuid)','EXECUTE'),
  'clients cannot use the private resolver to search another subject');
SELECT extensions.ok(NOT has_function_privilege('service_role',
  'academic_authz.record_tenant_college_version(uuid,uuid,integer,uuid,boolean,timestamptz,timestamptz)','EXECUTE'),
  'the API service role cannot write an institutional binding');

INSERT INTO academic_authz.tenants(id,code,name,is_active) VALUES
 ('a0370000-0000-4000-8000-000000000001','fixture_tenant_a','Fixture tenant A',true),
 ('a0370000-0000-4000-8000-000000000002','fixture_tenant_b','Fixture tenant B',true);
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('a0370000-0000-4000-8000-000000000003','AUTHZ-TENANT-B','Fixture college B','Fixture college B');
SELECT extensions.is(academic_authz.record_tenant_college_version(current_setting('test.college')::uuid,
  'a0370000-0000-4000-8000-000000000001',0,'a0370000-0000-4000-8000-000000000004',true,now(),NULL),
  1,'operator records first verified binding version');
SELECT extensions.is(academic_authz.record_tenant_college_version(current_setting('test.college')::uuid,
  'a0370000-0000-4000-8000-000000000001',0,'a0370000-0000-4000-8000-000000000004',true,now(),NULL),
  1,'the exact approval and scope can be retried idempotently');
SELECT extensions.throws_ok($q$SELECT academic_authz.record_tenant_college_version(current_setting('test.college')::uuid,
  'a0370000-0000-4000-8000-000000000002',0,'a0370000-0000-4000-8000-000000000005',true,now(),NULL)$q$,
  'PT409','TENANT_BINDING_REVISION_CHANGED','stale approval cannot transfer a college to another tenant');
SELECT academic_authz.record_tenant_college_version('a0370000-0000-4000-8000-000000000003',
  'a0370000-0000-4000-8000-000000000002',0,'a0370000-0000-4000-8000-000000000006',true,now(),NULL);
SELECT extensions.results_eq($q$SELECT tenant_id, tenant_binding_revision, college_id::text, course_id, semester_id
  FROM academic_authz.resolve_trusted_academic_scope(
    'd0000000-0000-4000-8000-000000000004','course','c1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000001')$q$,
  $q$VALUES ('a0370000-0000-4000-8000-000000000001'::uuid,1,current_setting('test.college'),
    'c1000000-0000-4000-8000-000000000001'::uuid,'e1000000-0000-4000-8000-000000000001'::uuid)$q$,
  'scope resolves the existing course, term and operator-verified tenant by database ancestry');
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000004','course','c1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000002')$q$,
  'the same course cannot be reinterpreted in another term');
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000004','college','a0370000-0000-4000-8000-000000000003',NULL)$q$,
  'unrelated college is excluded even with a valid tenant binding');
UPDATE public.profiles SET college_id='a0370000-0000-4000-8000-000000000003', department_id=NULL
WHERE id='d0000000-0000-4000-8000-000000000005';
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000005','course','c1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000001')$q$,
  'cross-tenant movement immediately removes the prior course ancestry evidence');
SELECT extensions.is((SELECT tenant_id FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000005','college','a0370000-0000-4000-8000-000000000003',NULL)),
  'a0370000-0000-4000-8000-000000000002'::uuid,'current college evidence binds only the new tenant');
UPDATE academic_authz.tenants SET is_active=false WHERE id='a0370000-0000-4000-8000-000000000002';
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000005','college','a0370000-0000-4000-8000-000000000003',NULL)$q$,
  'an inactive tenant provides no current scope');

SELECT extensions.is(academic_authz.record_tenant_college_version(current_setting('test.college')::uuid,
  'a0370000-0000-4000-8000-000000000001',1,'a0370000-0000-4000-8000-000000000007',false,now(),NULL),
  2,'revocation advances the immutable binding revision');
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000004','course','c1000000-0000-4000-8000-000000000001','e1000000-0000-4000-8000-000000000001')$q$,
  'revoked latest binding cannot fall back to earlier approval');
SELECT extensions.throws_ok('UPDATE academic_authz.tenant_college_versions SET valid_from=now()',
  '42501',NULL,'binding provenance cannot be rewritten');
SELECT extensions.is((SELECT count(*) FROM academic_authz.tenant_college_versions WHERE college_id=current_setting('test.college')::uuid),
  2::bigint,'every binding version is preserved as evidence');
SELECT academic_authz.record_tenant_college_version(current_setting('test.college')::uuid,
  'a0370000-0000-4000-8000-000000000001',2,'a0370000-0000-4000-8000-000000000008',true,
  now()-interval '2 days',now()-interval '1 day');
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000004','college',current_setting('test.college')::uuid,NULL)$q$,
  'expired evidence cannot resolve current scope');
SELECT academic_authz.record_tenant_college_version(current_setting('test.college')::uuid,
  'a0370000-0000-4000-8000-000000000001',3,'a0370000-0000-4000-8000-000000000009',true,
  now()+interval '1 day',NULL);
SELECT extensions.is_empty($q$SELECT * FROM academic_authz.resolve_trusted_academic_scope(
  'd0000000-0000-4000-8000-000000000004','college',current_setting('test.college')::uuid,NULL)$q$,
  'future evidence does not become active before its effective time');
SELECT extensions.is((SELECT count(*) FROM academic_authz.tenant_college_versions WHERE college_id=current_setting('test.college')::uuid),
  4::bigint,'the complete binding history is retained');
SELECT * FROM extensions.finish();
ROLLBACK;
