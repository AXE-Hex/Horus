BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(13);
SELECT extensions.ok(NOT has_function_privilege(
  'anon', 'public.get_my_platform_transfer_workspace()', 'EXECUTE'),
  'anonymous role cannot read transfer workspaces');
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
SELECT extensions.is(public.get_my_platform_transfer_workspace()->'request_step_up_required','true'::jsonb,
  'ordinary owner session must verify its authenticator before requesting a transfer');
SELECT extensions.is(public.get_my_platform_transfer_workspace()->'request_allowed','false'::jsonb,
  'ordinary owner session cannot request a transfer');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal2"}',true);
SELECT extensions.ok((public.get_my_platform_transfer_workspace()->>'request_allowed')::boolean
  AND (public.get_my_platform_transfer_workspace()->>'request_access_until')::timestamptz > now(),
  'verified owner receives a positive request decision with its current expiry');
SELECT set_config('test.workspace_transfer',public.request_platform_ownership_transfer('d0000000-0000-4000-8000-000000000005')::text,true);
SELECT extensions.ok((SELECT item->>'direction' = 'outgoing' AND (item->>'allowed')::boolean
  AND NOT (item ?| ARRAY['source_user_id','target_user_id'])
  FROM jsonb_array_elements(public.get_my_platform_transfer_workspace()->'transfers') AS item),
  'verified owner can cancel and receives no party identifiers');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"a0360000-0000-4000-8000-000000000006","aal":"aal1"}',true);
SELECT extensions.is(public.get_my_platform_transfer_workspace()->'transfers','[]'::jsonb,
  'unrelated user cannot discover the transfer');
SELECT extensions.is(public.get_my_platform_transfer_workspace()->'request_allowed','false'::jsonb,
  'unrelated user cannot initiate a transfer');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0360000-0000-4000-8000-000000000005","aal":"aal1"}',true);
SELECT extensions.ok((SELECT item->>'id'=current_setting('test.workspace_transfer')
  AND item->>'direction'='incoming' AND NOT (item->>'allowed')::boolean
  AND (item->>'step_up_required')::boolean
  FROM jsonb_array_elements(public.get_my_platform_transfer_workspace()->'transfers') AS item),
  'only the recipient gets the exact incoming request and step-up prompt');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"a0360000-0000-4000-8000-000000000005","aal":"aal2"}',true);
SELECT extensions.ok((SELECT (item->>'allowed')::boolean
  AND (item->>'access_until')::timestamptz > now()
  FROM jsonb_array_elements(public.get_my_platform_transfer_workspace()->'transfers') AS item),
  'recipient receives a positive decision for this exact transfer after verification');
RESET ROLE;
INSERT INTO academic_authz.platform_permission_denials(subject_id,operation_code,policy_revision)
VALUES ('d0000000-0000-4000-8000-000000000005','platform.ownership.accept_transfer',1);
SET LOCAL ROLE authenticated;
SELECT extensions.ok((SELECT NOT (item->>'allowed')::boolean AND NOT (item->>'step_up_required')::boolean
  FROM jsonb_array_elements(public.get_my_platform_transfer_workspace()->'transfers') AS item),
  'explicit refusal removes the action and its step-up prompt');
RESET ROLE;
UPDATE academic_authz.platform_ownership_transfers SET requested_at=now()-interval '2 days',expires_at=now()-interval '1 day'
  WHERE id=current_setting('test.workspace_transfer')::uuid;
SET LOCAL ROLE authenticated;
SELECT extensions.is(public.get_my_platform_transfer_workspace()->'transfers','[]'::jsonb,
  'expired incoming transfer no longer grants recipient visibility');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000004","session_id":"a0360000-0000-4000-8000-000000000004","aal":"aal2"}',true);
SELECT extensions.ok((SELECT item->>'state'='expired' AND NOT (item->>'allowed')::boolean
  AND NOT (item->>'step_up_required')::boolean
  FROM jsonb_array_elements(public.get_my_platform_transfer_workspace()->'transfers') AS item),
  'expired transfer renders terminal status without an action');
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","aal":"aal2"}',true);
SELECT extensions.throws_ok('SELECT public.get_my_platform_transfer_workspace()',
  '42501', 'AUTH_REQUEST_UNAVAILABLE', 'JWT without a live session cannot read transfers');
SELECT * FROM extensions.finish();
ROLLBACK;
