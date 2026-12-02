BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(11);
SELECT extensions.ok(NOT has_function_privilege('anon',
  'public.list_authorization_role_parent_options(uuid,text,integer)','EXECUTE')
  AND NOT has_function_privilege('service_role',
  'public.list_authorization_role_parent_options(uuid,text,integer)','EXECUTE'),
  'only signed user requests can reach the projection');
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
SELECT set_config('test.owner_role', (SELECT id::text FROM academic_authz.role_definitions WHERE code='system_owner'), true);


SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0350000-0000-4000-8000-000000000004","aal":"aal1"}',true);
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','a nonowner cannot read another role graph');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0350000-0000-4000-8000-000000000003","aal":"aal1"}',true);
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','the current owner still needs MFA');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0350000-0000-4000-8000-000000000003","aal":"aal2"}',true);
SELECT extensions.results_eq(
  $$SELECT role_code,is_inherited,change_allowed FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006')$$,
  $$VALUES ('fixture_ancestor',false,true),('fixture_parent',false,true)$$,
  'choices exclude the child, other domains and ownership');
SELECT extensions.results_eq(
  $$SELECT role_code FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006','fixture_ancestor',1)$$,
  $$VALUES ('fixture_parent')$$,'choosing a parent uses the same stable keyset ordering');
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_parent_options(current_setting('test.owner_role')::uuid)$$,
  '22023','AUTHORIZATION_ROLE_BOUNDARY','ownership cannot be used as a child');
SELECT extensions.throws_ok($$SELECT * FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006',NULL,51)$$,
  '22023','AUTHORIZATION_ROLE_FILTER_INVALID','the projection cannot exceed its page bound');
SELECT extensions.ok(public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',true),
  'the existing writer stores the relationship');
SELECT extensions.results_eq(
  $$SELECT role_code,is_inherited,change_allowed FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006','fixture_ancestor',1)$$,
  $$VALUES ('fixture_parent',true,true)$$,'the next projection reflects a stored relationship');
RESET ROLE;
INSERT INTO academic_authz.platform_permission_denials(subject_id,operation_code,policy_revision)
VALUES ('d0000000-0000-4000-8000-000000000004','platform.roles.remove_inheritance',1);
SET LOCAL ROLE authenticated;
SELECT extensions.results_eq(
  $$SELECT role_code,is_inherited,change_allowed FROM public.list_authorization_role_parent_options('a0350000-0000-4000-8000-000000000006')$$,
  $$VALUES ('fixture_ancestor',false,true),('fixture_parent',true,false)$$,
  'explicit denial only removes the intended action');
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',false)$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','the writer independently rejects a denied action');
SELECT * FROM extensions.finish();
ROLLBACK;
