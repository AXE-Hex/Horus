BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(23);
SELECT extensions.ok(NOT has_function_privilege('anon','public.accept_platform_ownership_transfer(uuid)','EXECUTE'),
  'anonymous users cannot accept platform ownership');
SELECT extensions.ok(NOT has_table_privilege('authenticated','academic_authz.platform_ownership_transfers','UPDATE'),
  'application clients cannot directly change transfer state');
SELECT academic_authz.initialize_platform_owner('d0000000-0000-4000-8000-000000000004', 'a0360000-0000-4000-8000-000000000001');

INSERT INTO auth.mfa_factors(id, user_id, factor_type, status, created_at, updated_at) VALUES
 ('a0360000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000004','totp','verified',now(),now()),
 ('a0360000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000005','totp','verified',now(),now());
INSERT INTO auth.sessions(id, user_id, factor_id, aal, created_at, updated_at) VALUES
 ('a0360000-0000-4000-8000-000000000004','d0000000-0000-4000-8000-000000000004','a0360000-0000-4000-8000-000000000002','aal2',now(),now()),
 ('a0360000-0000-4000-8000-000000000005','d0000000-0000-4000-8000-000000000005','a0360000-0000-4000-8000-000000000003','aal2',now(),now()),
 ('a0360000-0000-4000-8000-000000000006','d0000000-0000-4000-8000-000000000008',NULL,'aal1',now(),now());
INSERT INTO auth.mfa_amr_claims(id, session_id, authentication_method, created_at, updated_at) VALUES
 ('a0360000-0000-4000-8000-000000000007','a0360000-0000-4000-8000-000000000004','totp',now(),now()),
 ('a0360000-0000-4000-8000-000000000008','a0360000-0000-4000-8000-000000000005','totp',now(),now());

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal1"}',true);
SELECT extensions.throws_ok($$SELECT public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000005')$$,
  '42501','AUTHORIZATION_ROLE_UNAVAILABLE','an ordinary owner session cannot initiate transfer');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal2"}',true);
SELECT extensions.throws_ok($$SELECT public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000004')$$,
  '22023','PLATFORM_TRANSFER_TARGET_INVALID','owner cannot request a transfer to themselves');
SELECT set_config('test.request_one',public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000005')::text,true);
SELECT extensions.is((SELECT direction FROM public.list_my_platform_ownership_transfers()), 'outgoing',
  'verified owner can see the outgoing request');
SELECT extensions.is(public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000005')::text,
  current_setting('test.request_one'),'same pending request is idempotent');
SELECT extensions.throws_ok($$SELECT public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000008')$$,
  'PT409','PLATFORM_TRANSFER_ALREADY_PENDING','a competing target cannot replace the current request');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"a0360000-0000-4000-8000-000000000006","aal":"aal1"}',true);
SELECT extensions.is_empty('SELECT * FROM public.list_my_platform_ownership_transfers()','unrelated subject sees no transfer metadata');
SELECT extensions.throws_ok($$SELECT public.accept_platform_ownership_transfer(current_setting('test.request_one')::uuid)$$,
  '42501','PLATFORM_TRANSFER_UNAVAILABLE','unrelated account cannot accept');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0360000-0000-4000-8000-000000000005","aal":"aal1"}',true);
SELECT extensions.results_eq(
  'SELECT id::text, direction, state FROM public.list_my_platform_ownership_transfers()',
  $$SELECT current_setting('test.request_one'), 'incoming'::text, 'requested'::text$$,
  'recipient can read their own exact incoming transfer');
SELECT extensions.throws_ok($$SELECT public.accept_platform_ownership_transfer(current_setting('test.request_one')::uuid)$$,
  '42501','PLATFORM_TRANSFER_UNAVAILABLE','recipient also needs recent MFA');

RESET ROLE;
INSERT INTO academic_authz.platform_permission_denials(subject_id,operation_code,policy_revision)
VALUES ('d0000000-0000-4000-8000-000000000005','platform.ownership.accept_transfer',1);
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0360000-0000-4000-8000-000000000005","aal":"aal2"}',true);
SELECT extensions.throws_ok($$SELECT public.accept_platform_ownership_transfer(current_setting('test.request_one')::uuid)$$,
  '42501','PLATFORM_TRANSFER_UNAVAILABLE','explicit denial overrides both transfer membership and MFA');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal2"}',true);
SELECT extensions.ok(public.cancel_platform_ownership_transfer(current_setting('test.request_one')::uuid),
  'current owner can cancel the exact pending transfer');
SELECT extensions.ok(NOT public.cancel_platform_ownership_transfer(current_setting('test.request_one')::uuid),
  'cancel retries do not create another event');
SELECT set_config('test.request_two',public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000005')::text,true);
RESET ROLE;
UPDATE academic_authz.platform_permission_denials SET revoked_at=now();
UPDATE academic_authz.platform_ownership_transfers SET requested_at=now()-interval '2 days',expires_at=now()-interval '1 day'
WHERE id=current_setting('test.request_two')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0360000-0000-4000-8000-000000000005","aal":"aal2"}',true);
SELECT extensions.throws_ok($$SELECT public.accept_platform_ownership_transfer(current_setting('test.request_one')::uuid)$$,
  '42501','PLATFORM_TRANSFER_UNAVAILABLE','a cancelled request cannot be revived');
SELECT extensions.throws_ok($$SELECT public.accept_platform_ownership_transfer(current_setting('test.request_two')::uuid)$$,
  '42501','PLATFORM_TRANSFER_UNAVAILABLE','an expired transfer cannot be accepted');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal2"}',true);
SELECT set_config('test.request_three',public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000005')::text,true);
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0360000-0000-4000-8000-000000000005","aal":"aal2"}',true);
SELECT extensions.is(public.accept_platform_ownership_transfer(current_setting('test.request_three')::uuid),
  2::bigint,'eligible recipient explicitly accepts and advances the current owner revision');
SELECT extensions.is(public.accept_platform_ownership_transfer(current_setting('test.request_three')::uuid),
  2::bigint,'an exact successful retry does not advance the owner twice');
SELECT extensions.results_eq('SELECT * FROM public.get_my_platform_ownership()',
  $$VALUES ('system_owner'::text, 2::bigint)$$,'new owner sees their own designation');
SELECT extensions.is((SELECT allowed FROM public.check_my_authorization(ARRAY['academic.grades.publish'])),false,
  'platform ownership transfer does not activate academic authorizations');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal2"}',true);
SELECT extensions.is_empty('SELECT * FROM public.get_my_platform_ownership()','previous owner loses designation immediately');

RESET ROLE;
SELECT extensions.is((SELECT count(*) FROM academic_authz.platform_ownership WHERE singleton),1::bigint,
  'transfer preserves exactly one designated owner');
SELECT extensions.is((SELECT count(*) FROM academic_authz.platform_ownership_transfer_events),6::bigint,
  'request, cancellation, expiry, and acceptance are independently audited without duplicate events');
SELECT * FROM extensions.finish();
ROLLBACK;
