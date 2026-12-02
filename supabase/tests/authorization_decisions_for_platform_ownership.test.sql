BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(15);

SELECT extensions.ok(NOT has_function_privilege('anon', 'public.check_my_authorization(text[])', 'EXECUTE'),
  'anonymous callers cannot execute the decision API');
SELECT extensions.ok(NOT has_function_privilege('authenticated', 'academic_authz.evaluate_authorization(uuid,text)', 'EXECUTE'),
  'ordinary callers cannot choose the subject of an authorization evaluation');
SELECT extensions.ok(NOT has_table_privilege('authenticated', 'academic_authz.platform_permission_denials', 'INSERT'),
  'ordinary callers cannot supply explicit denials');

SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0310000-0000-4000-8000-000000000001');
INSERT INTO auth.sessions(id, user_id, created_at, updated_at) VALUES
 ('a0310000-0000-4000-8000-000000000002', 'd0000000-0000-4000-8000-000000000004', now(), now()),
 ('a0310000-0000-4000-8000-000000000003', 'd0000000-0000-4000-8000-000000000005', now(), now());

-- An operator record for an unimplemented action must not create a capability.
INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES ('platform.fixture.unsupported', 1, 'platform', true);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0310000-0000-4000-8000-000000000002"}', true);
SELECT extensions.results_eq(
  $$SELECT allowed, reason_code, scope_type, policy_version, expires_at
    FROM public.check_my_authorization(ARRAY['platform.ownership.read_self'])$$,
  $$VALUES (true, 'allowed'::text, 'platform'::text, 1, NULL::timestamptz)$$,
  'own platform designation uses the versioned policy');
SELECT extensions.results_eq(
  $$SELECT operation_code, allowed, scope_type, policy_version FROM public.check_my_authorization(
    ARRAY['academic.grades.publish', 'platform.ownership.read_self', 'platform.fixture.unsupported'])$$,
  $$VALUES ('academic.grades.publish'::text, false, NULL::text, NULL::integer),
    ('platform.ownership.read_self'::text, true, 'platform'::text, 1),
    ('platform.fixture.unsupported'::text, false, NULL::text, NULL::integer)$$,
  'batch preserves order and an unenforced action stays denied despite catalog presence');
SELECT extensions.is(
  (SELECT count(DISTINCT decision_id) FROM public.check_my_authorization(
    ARRAY['platform.ownership.read_self', 'platform.ownership.read_self'])),
  2::bigint, 'each evaluated operation has a distinct decision ID');
SELECT extensions.throws_ok($$SELECT * FROM public.check_my_authorization(
  array_fill('platform.ownership.read_self'::text, ARRAY[33]))$$,
  '22023', 'AUTHORIZATION_QUERY_INVALID', 'batch size is bounded');
SELECT extensions.throws_ok($$SELECT * FROM public.check_my_authorization(ARRAY[['platform.ownership.read_self']])$$,
  '22023', 'AUTHORIZATION_QUERY_INVALID', 'invalid request dimensions fail closed');
SELECT extensions.throws_ok($$SELECT * FROM public.check_my_authorization(ARRAY[NULL]::text[])$$,
  '22023', 'AUTHORIZATION_QUERY_INVALID', 'null operations fail closed');

RESET ROLE;
INSERT INTO academic_authz.platform_permission_denials(subject_id, operation_code, policy_revision, active_from, active_until)
VALUES ('d0000000-0000-4000-8000-000000000004', 'platform.ownership.read_self', 1,
  now() - interval '2 hours', now() - interval '1 hour');
SET LOCAL ROLE authenticated;
SELECT extensions.ok((SELECT allowed FROM public.check_my_authorization(ARRAY['platform.ownership.read_self'])),
  'an expired denial does not affect the current decision');

RESET ROLE;
INSERT INTO academic_authz.platform_permission_denials(subject_id, operation_code, policy_revision)
VALUES ('d0000000-0000-4000-8000-000000000004', 'platform.ownership.read_self', 1);
SET LOCAL ROLE authenticated;
SELECT extensions.is_empty('SELECT * FROM public.get_my_platform_ownership()',
  'explicit denial applies to the protected operation, not solely its decision API');
SELECT extensions.results_eq(
  $$SELECT allowed, reason_code, scope_type FROM public.check_my_authorization(ARRAY['platform.ownership.read_self'])$$,
  $$VALUES (false, 'access_unavailable'::text, NULL::text)$$,
  'same denial is reported without exposing policy internals');

RESET ROLE;
UPDATE academic_authz.platform_permission_denials SET revoked_at = now() WHERE revoked_at IS NULL;
INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES ('platform.ownership.read_self', 2, 'platform', false);
SET LOCAL ROLE authenticated;
SELECT extensions.is_empty('SELECT * FROM public.get_my_platform_ownership()',
  'disabled newest policy cannot fall back to the earlier approval');

RESET ROLE;
INSERT INTO academic_authz.authorization_policy_versions(operation_code, revision, domain_code, enabled)
VALUES ('platform.ownership.read_self', 3, 'platform', true);
SET LOCAL ROLE authenticated;
SELECT extensions.is(
  (SELECT policy_version FROM public.check_my_authorization(ARRAY['platform.ownership.read_self'])),
  3, 'a new allowed decision uses only the latest policy version');
SELECT set_config('request.jwt.claims', '{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0310000-0000-4000-8000-000000000003"}', true);
SELECT extensions.is((SELECT allowed FROM public.check_my_authorization(ARRAY['platform.ownership.read_self'])),
  false, 'an academic assignment provides no platform authority');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
