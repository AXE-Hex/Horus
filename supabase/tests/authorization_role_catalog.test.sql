BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(14);
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.list_authorization_role_catalog(text,text,integer)', 'EXECUTE'),
  'anonymous role cannot query the catalog');
SELECT extensions.ok(NOT has_function_privilege('service_role',
  'public.list_authorization_role_catalog(text,text,integer)', 'EXECUTE'),
  'service credentials do not inherit this user-facing capability');
SELECT extensions.ok(NOT has_table_privilege('authenticated', 'academic_authz.role_definitions', 'SELECT'),
  'end users cannot bypass the page and decision contract');
SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0350000-0000-4000-8000-000000000001');
INSERT INTO auth.mfa_factors(id, user_id, factor_type, status, created_at, updated_at) VALUES
 ('a0350000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000004', 'totp', 'verified', now(), now());
INSERT INTO auth.sessions(id, user_id, factor_id, aal, created_at, updated_at) VALUES
 ('a0350000-0000-4000-8000-000000000003', 'd0000000-0000-4000-8000-000000000004',
  'a0350000-0000-4000-8000-000000000002', 'aal2', now(), now()),
 ('a0350000-0000-4000-8000-000000000004', 'd0000000-0000-4000-8000-000000000005', NULL, 'aal1', now(), now());
INSERT INTO auth.mfa_amr_claims(id, session_id, authentication_method, created_at, updated_at) VALUES
 ('a0350000-0000-4000-8000-000000000005', 'a0350000-0000-4000-8000-000000000003', 'totp', now(), now());
INSERT INTO academic_authz.role_definitions(id,domain_code,code) VALUES
 ('a0350000-0000-4000-8000-000000000006','academic','fixture_child'),
 ('a0350000-0000-4000-8000-000000000007','academic','fixture_parent'),
 ('a0350000-0000-4000-8000-000000000008','academic','fixture_ancestor'),
 ('a0350000-0000-4000-8000-000000000009','technical','fixture_technical'),
 ('a0350000-0000-4000-8000-000000000010','platform','fixture_platform');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0350000-0000-4000-8000-000000000004","aal":"aal1"}', true);
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('academic')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','nonowners cannot read role definitions');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0350000-0000-4000-8000-000000000003","aal":"aal1"}', true);
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('academic')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','an owner needs recent MFA for role discovery');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0350000-0000-4000-8000-000000000003","aal":"aal2"}', true);
SELECT extensions.results_eq($$SELECT role_code,is_active FROM public.list_authorization_role_catalog('academic',NULL,2)$$,
  $$VALUES ('fixture_ancestor',false),('fixture_child',false)$$,'page contains only ordered definitions in the requested domain');
SELECT extensions.results_eq($$SELECT role_code FROM public.list_authorization_role_catalog('academic','fixture_child',2)$$,
  $$VALUES ('fixture_parent')$$,'keyset pagination resumes after the last role code');
SELECT extensions.results_eq($$SELECT role_code FROM public.list_authorization_role_catalog('platform')$$,
  $$VALUES ('fixture_platform')$$,'ownership is outside the ordinary role graph catalog');
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('not_a_domain')$$,
  '22023','AUTHORIZATION_ROLE_FILTER_INVALID','unknown domain is rejected');
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('academic',NULL,51)$$,
  '22023','AUTHORIZATION_ROLE_FILTER_INVALID','excessive page size is rejected');
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('academic','Invalid')$$,
  '22023','AUTHORIZATION_ROLE_FILTER_INVALID','a malformed cursor is rejected');
SELECT extensions.is((SELECT allowed FROM public.check_my_authorization(ARRAY['academic.grades.publish'])),false,
  'role discovery conveys no authority to publish grades');

RESET ROLE;
INSERT INTO academic_authz.platform_permission_denials(subject_id,operation_code,policy_revision)
  VALUES ('d0000000-0000-4000-8000-000000000004','platform.roles.read_catalog',1);
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('academic')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','explicit denial overrides ownership and MFA');
RESET ROLE;
UPDATE academic_authz.platform_permission_denials SET revoked_at=now()
  WHERE operation_code='platform.roles.read_catalog';
UPDATE auth.mfa_amr_claims SET updated_at=now()-interval '6 minutes'
  WHERE id='a0350000-0000-4000-8000-000000000005';
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_catalog('academic')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','stale MFA cannot reveal catalog entries');
SELECT * FROM extensions.finish();
ROLLBACK;
