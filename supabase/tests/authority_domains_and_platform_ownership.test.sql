BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(23);

SELECT extensions.results_eq(
  'SELECT code FROM academic_authz.authority_domains ORDER BY code',
  $$VALUES ('academic'::text), ('platform'::text), ('technical'::text)$$,
  'authority domains are explicit');
SELECT extensions.is_empty('SELECT * FROM academic_authz.platform_ownership',
  'migration does not designate an owner');
SELECT extensions.throws_ok(
  $$INSERT INTO academic_authz.role_definitions(domain_code, code, is_active) VALUES ('academic', 'system_owner', true)$$,
  '23514', NULL, 'academic governance cannot define the reserved owner code');
SELECT extensions.lives_ok(
  $$INSERT INTO academic_authz.role_definitions(domain_code, code) VALUES ('technical', 'fixture_new_role')$$,
  'new role identifiers need no enum migration');
SELECT extensions.ok(
  NOT has_function_privilege('anon', 'public.get_my_platform_ownership()', 'EXECUTE'),
  'anonymous sessions cannot inspect ownership');
SELECT extensions.ok(
  NOT has_function_privilege('service_role', 'academic_authz.initialize_platform_owner(uuid,uuid)', 'EXECUTE'),
  'the Data API service role cannot run provisioning');
SELECT extensions.ok(NOT has_schema_privilege('authenticated', 'academic_authz', 'USAGE'),
  'clients cannot use the private schema');
SELECT extensions.ok(
  NOT has_table_privilege('authenticated', 'academic_authz.platform_ownership_events', 'SELECT'),
  'ordinary clients cannot read provisioning history');
SELECT extensions.throws_ok(
  $$SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', NULL)$$,
  '22023', 'PLATFORM_OWNER_DESIGNATION_REQUIRED', 'the operator must record explicit approval');
UPDATE public.profiles SET is_active = false WHERE id = 'd0000000-0000-4000-8000-000000000005';
SELECT extensions.throws_ok(
  $$SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000005', 'a0300000-0000-4000-8000-000000000001')$$,
  '42501', 'PLATFORM_OWNER_DESIGNATION_UNAVAILABLE', 'inactive profiles are ineligible');
UPDATE public.profiles SET is_active = true WHERE id = 'd0000000-0000-4000-8000-000000000005';
SELECT extensions.is(
  academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0300000-0000-4000-8000-000000000001'),
  1::bigint, 'the operator explicitly designates the first owner');
SELECT extensions.is(
  academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0300000-0000-4000-8000-000000000001'),
  1::bigint, 'retry of the exact provisioning approval is idempotent');
SELECT extensions.throws_ok(
  $$SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0300000-0000-4000-8000-000000000002')$$,
  'PT409', 'PLATFORM_OWNER_ALREADY_DESIGNATED', 'a different approval cannot rewrite ownership provenance');
SELECT extensions.throws_ok(
  $$SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000005', 'a0300000-0000-4000-8000-000000000002')$$,
  'PT409', 'PLATFORM_OWNER_ALREADY_DESIGNATED', 'bootstrap cannot replace the owner');
SELECT extensions.is(
  (SELECT count(*) FROM academic_authz.platform_ownership_events), 1::bigint,
  'exactly one audit event records provisioning');
SELECT extensions.throws_ok('UPDATE academic_authz.platform_ownership_events SET recorded_at = now()',
  '42501', NULL, 'ownership history is immutable');
SELECT extensions.throws_ok('DELETE FROM academic_authz.platform_ownership',
  '42501', NULL, 'the last owner row cannot be removed');

INSERT INTO auth.sessions(id, user_id, created_at, updated_at, not_after) VALUES
 ('a0300000-0000-4000-8000-000000000003', 'd0000000-0000-4000-8000-000000000004', now(), now(), now() + interval '1 hour'),
 ('a0300000-0000-4000-8000-000000000004', 'd0000000-0000-4000-8000-000000000005', now(), now(), now() + interval '1 hour'),
 ('a0300000-0000-4000-8000-000000000005', 'd0000000-0000-4000-8000-000000000004', now(), now(), now() - interval '1 second');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0300000-0000-4000-8000-000000000004"}', true);
SELECT extensions.is_empty('SELECT * FROM public.get_my_platform_ownership()',
  'another eligible academic account cannot see the owner');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0300000-0000-4000-8000-000000000004","user_metadata":{"role":"system_owner"}}', true);
SELECT extensions.is_empty('SELECT * FROM public.get_my_platform_ownership()',
  'editable profile metadata cannot confer platform ownership');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0300000-0000-4000-8000-000000000003"}', true);
SELECT extensions.results_eq('SELECT * FROM public.get_my_platform_ownership()',
  $$VALUES ('system_owner'::text, 1::bigint)$$, 'the live owner receives only their own role code and revision');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0300000-0000-4000-8000-000000000004"}', true);
SELECT extensions.throws_ok('SELECT * FROM public.get_my_platform_ownership()', '42501', 'AUTH_REQUEST_UNAVAILABLE',
  'the caller session must belong to the subject');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0300000-0000-4000-8000-000000000005"}', true);
SELECT extensions.throws_ok('SELECT * FROM public.get_my_platform_ownership()', '42501', 'AUTH_REQUEST_UNAVAILABLE',
  'expired ownership sessions cannot read the designation');
RESET ROLE;
UPDATE public.profiles SET is_banned = true WHERE id = 'd0000000-0000-4000-8000-000000000004';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0300000-0000-4000-8000-000000000003"}', true);
SELECT extensions.throws_ok('SELECT * FROM public.get_my_platform_ownership()', '42501', 'AUTH_REQUEST_UNAVAILABLE',
  'a suspended owner cannot access the designation through a stale session');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
