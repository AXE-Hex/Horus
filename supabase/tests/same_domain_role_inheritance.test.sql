BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(17);

SELECT extensions.ok(NOT has_table_privilege('authenticated', 'academic_authz.role_inheritance', 'INSERT')
  AND NOT has_table_privilege('authenticated', 'academic_authz.role_inheritance', 'DELETE'),
  'application clients cannot mutate the role graph directly');
SELECT extensions.ok(NOT has_function_privilege('anon', 'public.set_authorization_role_parent(uuid,uuid,boolean)', 'EXECUTE'),
  'anonymous callers cannot manage role ancestry');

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
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0350000-0000-4000-8000-000000000004","aal":"aal1"}', true);
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',true)$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','a nonowner cannot configure inheritance');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0350000-0000-4000-8000-000000000003","aal":"aal1"}', true);
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',true)$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','an owner needs recent MFA for inheritance');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0350000-0000-4000-8000-000000000003","aal":"aal2"}', true);
SELECT extensions.ok(public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',true),
  'an elevated owner can add a same-domain edge');
SELECT extensions.ok(NOT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',true),
  'repeated add returns no change');
SELECT extensions.ok(public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000007','a0350000-0000-4000-8000-000000000008',true),
  'a longer acyclic hierarchy can be defined');
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000008','a0350000-0000-4000-8000-000000000006',true)$$,
  'PT409','AUTHORIZATION_ROLE_INHERITANCE_CYCLE','a transitive cycle is rejected');
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000009',true)$$,
  '22023','AUTHORIZATION_ROLE_BOUNDARY','technical authority cannot enter an academic hierarchy');
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000010',current_setting('test.owner_role')::uuid,true)$$,
  '22023','AUTHORIZATION_ROLE_BOUNDARY','ownership cannot enter a role hierarchy');
SELECT extensions.throws_ok($$SELECT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000006',true)$$,
  '22023','AUTHORIZATION_ROLE_BOUNDARY','self inheritance is rejected');
SELECT extensions.ok(public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',false),
  'the distinct removal permission removes the configured relationship');
SELECT extensions.ok(NOT public.set_authorization_role_parent(
  'a0350000-0000-4000-8000-000000000006','a0350000-0000-4000-8000-000000000007',false),
  'repeated removal returns no change');
SELECT extensions.is((SELECT allowed FROM public.check_my_authorization(ARRAY['academic.grades.publish'])),
  false, 'hierarchy definition cannot activate a candidate academic operation');

RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM academic_authz.role_inheritance),1::bigint,
  'only the remaining valid edge is stored');
SELECT extensions.is((SELECT count(*) FROM academic_authz.role_definition_events
  WHERE operation_code IN ('platform.roles.inherit','platform.roles.remove_inheritance')),3::bigint,
  'each committed graph change has an audit event');
SELECT extensions.is((SELECT role_graph_revision FROM academic_authz.authority_domains WHERE code='academic'),
  3::bigint, 'rejected and repeated changes do not advance the graph revision');
SELECT * FROM extensions.finish();
ROLLBACK;
