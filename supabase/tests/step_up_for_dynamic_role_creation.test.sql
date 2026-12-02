BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(16);

SELECT extensions.ok(NOT has_function_privilege('anon', 'public.create_authorization_role(text,text)', 'EXECUTE'),
  'anonymous role cannot use role creation');
SELECT extensions.ok(NOT has_table_privilege('authenticated', 'academic_authz.role_definitions', 'INSERT'),
  'client table writes remain unavailable');

SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0340000-0000-4000-8000-000000000001');
INSERT INTO auth.mfa_factors(id, user_id, factor_type, status, created_at, updated_at) VALUES
 ('a0340000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000004', 'totp', 'verified', now(), now()),
 ('a0340000-0000-4000-8000-000000000008', 'd0000000-0000-4000-8000-000000000005', 'totp', 'verified', now(), now());
INSERT INTO auth.sessions(id, user_id, factor_id, aal, created_at, updated_at, not_after) VALUES
 ('a0340000-0000-4000-8000-000000000003', 'd0000000-0000-4000-8000-000000000004',
  'a0340000-0000-4000-8000-000000000002', 'aal2', now(), now(), now() + interval '1 hour'),
 ('a0340000-0000-4000-8000-000000000004', 'd0000000-0000-4000-8000-000000000005',
  'a0340000-0000-4000-8000-000000000008', 'aal2', now(), now(), now() + interval '1 hour');
INSERT INTO auth.mfa_amr_claims(id, session_id, authentication_method, created_at, updated_at) VALUES
 ('a0340000-0000-4000-8000-000000000005', 'a0340000-0000-4000-8000-000000000003', 'totp', now(), now()),
 ('a0340000-0000-4000-8000-000000000009', 'a0340000-0000-4000-8000-000000000004', 'totp', now(), now());

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0340000-0000-4000-8000-000000000003","aal":"aal1"}', true);
SELECT extensions.is((SELECT reason_code FROM public.check_my_authorization(ARRAY['platform.roles.create'])),
  'step_up_required', 'ordinary owner session receives the safe step-up reason');
SELECT extensions.throws_ok(
  $$SELECT public.create_authorization_role('technical','fixture_operator')$$,
  '42501', 'AUTHORIZATION_ROLE_UNAVAILABLE', 'the RPC rechecks elevated assurance');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0340000-0000-4000-8000-000000000004","aal":"aal2"}', true);
SELECT extensions.throws_ok(
  $$SELECT public.create_authorization_role('technical','fixture_operator')$$,
  '42501', 'AUTHORIZATION_ROLE_UNAVAILABLE', 'a nonowner with fresh MFA cannot manage roles');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0340000-0000-4000-8000-000000000003","aal":"aal2"}', true);
SELECT extensions.ok((SELECT allowed AND expires_at > now() AND expires_at <= now() + interval '5 minutes'
  FROM public.check_my_authorization(ARRAY['platform.roles.create'])), 'the active factor yields a bounded decision');
SELECT extensions.throws_ok(
  $$SELECT public.create_authorization_role('academic','system_owner')$$,
  '22023', 'AUTHORIZATION_ROLE_INVALID', 'the reserved owner code cannot be copied into another domain');
SELECT extensions.throws_ok(
  $$SELECT public.create_authorization_role('unregistered','fixture_operator')$$,
  '22023', 'AUTHORIZATION_ROLE_INVALID', 'a new role must belong to a registered domain');
SELECT set_config('test.role', public.create_authorization_role('technical','fixture_operator')::text, true);
SELECT extensions.is(public.create_authorization_role('technical','fixture_operator')::text,
  current_setting('test.role'), 'repeated creation is idempotent');
SELECT extensions.is((SELECT allowed FROM public.check_my_authorization(ARRAY['academic.grades.publish'])),
  false, 'platform role administration cannot authorize academic work');

RESET ROLE;
SELECT extensions.is((SELECT is_active FROM academic_authz.role_definitions WHERE id=current_setting('test.role')::uuid),
  false, 'a new role definition starts inactive');
SELECT extensions.is((SELECT count(*) FROM academic_authz.role_definition_events WHERE role_id=current_setting('test.role')::uuid),
  1::bigint, 'one immutable audit event covers a retried creation');
SELECT extensions.throws_ok('DELETE FROM academic_authz.role_definition_events', '42501', NULL,
  'role events cannot be deleted');

UPDATE auth.mfa_amr_claims SET updated_at = now() - interval '6 minutes'
WHERE session_id = 'a0340000-0000-4000-8000-000000000003';
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT reason_code FROM public.check_my_authorization(ARRAY['platform.roles.create'])),
  'step_up_required', 'a stale factor claim does not elevate a live session');

RESET ROLE;
UPDATE auth.mfa_amr_claims SET updated_at = now()
WHERE session_id = 'a0340000-0000-4000-8000-000000000003';
INSERT INTO academic_authz.platform_permission_denials(subject_id, operation_code, policy_revision)
VALUES ('d0000000-0000-4000-8000-000000000004', 'platform.roles.create', 1);
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok(
  $$SELECT public.create_authorization_role('technical','fixture_second')$$,
  '42501', 'AUTHORIZATION_ROLE_UNAVAILABLE', 'explicit denial overrides both ownership and recent MFA');

RESET ROLE;
UPDATE academic_authz.platform_permission_denials SET revoked_at=now();
UPDATE auth.mfa_factors SET status='unverified' WHERE id='a0340000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT allowed FROM public.check_my_authorization(ARRAY['platform.roles.create'])),
  false, 'the signed AAL2 claim cannot outlive current factor verification');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
