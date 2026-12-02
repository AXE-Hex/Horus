BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1380000-0000-4000-8000-000000000001','authenticated','authenticated','policy-draft@example.invalid','{"full_name":"Synthetic editor"}');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('c1380000-0000-4000-8000-000000000011','c1380000-0000-4000-8000-000000000001',now()+interval '1 day');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1380000-0000-4000-8000-000000000021','H13-POLICY-A','Synthetic A','Synthetic A'),
 ('c1380000-0000-4000-8000-000000000022','H13-POLICY-B','Synthetic B','Synthetic B');
UPDATE public.profiles SET college_id='c1380000-0000-4000-8000-000000000021'
 WHERE id='c1380000-0000-4000-8000-000000000001';
SELECT set_config('request.jwt.claim.sub','c1380000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000001","session_id":"c1380000-0000-4000-8000-000000000011"}',true);

CREATE FUNCTION pg_temp.policy_proposal(p_revision integer,p_key uuid,p_notes text DEFAULT 'Fixture review notes')
RETURNS uuid LANGUAGE sql AS $$
 SELECT academic_authz.record_permission_definition_revision(
   'governance.policy.view','college','c1380000-0000-4000-8000-000000000021',
   p_revision,'restricted','P2',p_notes,p_key);
$$;
CREATE TEMP TABLE proposal_one AS SELECT pg_temp.policy_proposal(0,'c1380000-0000-4000-8000-000000000031') id;
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1380000-0000-4000-8000-000000000002','authenticated','authenticated','policy-applicant-b@example.invalid','{"full_name":"Synthetic applicant B"}');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('c1380000-0000-4000-8000-000000000012','c1380000-0000-4000-8000-000000000002',now()+interval '1 day');
UPDATE public.profiles SET college_id='c1380000-0000-4000-8000-000000000022'
 WHERE id='c1380000-0000-4000-8000-000000000002';
CREATE FUNCTION pg_temp.request_step(p_action text,p_revision integer,p_operation uuid,p_reason text DEFAULT NULL)
RETURNS integer LANGUAGE sql AS $$
 SELECT academic_authz.change_own_permission_request(
   'c1380000-0000-4000-8000-000000000041',(SELECT id FROM proposal_one),p_action,p_revision,p_operation,p_reason,
   CASE WHEN p_reason IS NOT NULL THEN now()+interval '1 hour' END,
   CASE WHEN p_reason IS NOT NULL THEN now()+interval '1 day' END);
$$;
SELECT extensions.is(pg_temp.request_step('create',0,'c1380000-0000-4000-8000-000000000051','Synthetic reason'),1,'applicant creates an owned draft');
SELECT extensions.is(pg_temp.request_step('create',0,'c1380000-0000-4000-8000-000000000051','Synthetic reason'),1,'create retry returns the original revision');
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step('create',0,'c1380000-0000-4000-8000-000000000051','Different reason')$test$,
 '23505','PERMISSION_REQUEST_RETRY_CONFLICT','same operation cannot change the request payload');
SELECT extensions.is(pg_temp.request_step('edit',1,'c1380000-0000-4000-8000-000000000052','Updated synthetic reason'),2,'owner can edit an unsent draft');
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step('submit',1,'c1380000-0000-4000-8000-000000000053')$test$,
 '40001','PERMISSION_REQUEST_VERSION_CONFLICT','submission requires the current draft revision');
SELECT extensions.is(pg_temp.request_step('submit',2,'c1380000-0000-4000-8000-000000000053'),3,'owner submits the latest revision');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_permission_request('c1380000-0000-4000-8000-000000000041')),'submitted','submission has no approval or grant state');
SELECT extensions.is((SELECT reason FROM academic_authz.get_own_permission_request('c1380000-0000-4000-8000-000000000041')),'Updated synthetic reason','submitted request retains the edited reason');
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step('edit',3,'c1380000-0000-4000-8000-000000000055','Changed after submit')$test$,
 '40001','PERMISSION_REQUEST_VERSION_CONFLICT','submitted payload is immutable');
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step('approve',3,'c1380000-0000-4000-8000-000000000055')$test$,
 '22023','PERMISSION_REQUEST_INVALID','applicant cannot approve their request');
SELECT set_config('request.jwt.claim.sub','c1380000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000002","session_id":"c1380000-0000-4000-8000-000000000012"}',true);
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.get_own_permission_request('c1380000-0000-4000-8000-000000000041')),0,'cross-account reads return no request');
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step('withdraw',3,'c1380000-0000-4000-8000-000000000054')$test$,
 '42501','PERMISSION_REQUEST_UNAVAILABLE','another account cannot withdraw the request');
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step('create',0,'c1380000-0000-4000-8000-000000000055','Wrong college')$test$,
 '42501','PERMISSION_REQUEST_UNAVAILABLE','another college cannot use the pinned definition');
SELECT set_config('request.jwt.claim.sub','c1380000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000001","session_id":"c1380000-0000-4000-8000-000000000011"}',true);
SELECT pg_temp.policy_proposal(1,'c1380000-0000-4000-8000-000000000032');
SELECT extensions.is(pg_temp.request_step('withdraw',3,'c1380000-0000-4000-8000-000000000054'),4,'owner can withdraw even after definition is superseded');
SELECT extensions.is(pg_temp.request_step('withdraw',3,'c1380000-0000-4000-8000-000000000054'),4,'withdrawal retry creates no additional receipt');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.permission_request_events),4,'there is one append-only receipt per transition');
SELECT extensions.throws_ok('DELETE FROM academic_authz.permission_request_events','42501',NULL,'request history cannot be erased');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_permission_request('c1380000-0000-4000-8000-000000000041')),'withdrawn','withdrawal is visible to the owner');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.permission_request_events','42501',NULL,'API client cannot directly read request history');
RESET ROLE;
SELECT extensions.throws_ok($test$SELECT pg_temp.request_step(
 'create',0,'c1380000-0000-4000-8000-000000000057','Superseded revision')$test$,
 '42501','PERMISSION_REQUEST_UNAVAILABLE','new request cannot use a superseded definition');
SELECT set_config('h13.current_definition',(SELECT id::text FROM academic_authz.permission_definition_revisions WHERE revision=2),true);
SELECT extensions.throws_ok($test$SELECT academic_authz.change_own_permission_request(
 'c1380000-0000-4000-8000-000000000042',current_setting('h13.current_definition')::uuid,'create',0,
 'c1380000-0000-4000-8000-000000000058','Invalid window',now(),now()-interval '1 day')$test$,
 '23514',NULL,'invalid window fails the request transaction');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.permission_requests
  WHERE id='c1380000-0000-4000-8000-000000000042'),0,'failed event rolls back the newly inserted request header');
SELECT academic_authz.change_own_permission_request(
 'c1380000-0000-4000-8000-000000000042',current_setting('h13.current_definition')::uuid,'create',0,
 'c1380000-0000-4000-8000-000000000058','Expired proposed window',now()-interval '2 days',now()-interval '1 day');
SELECT extensions.throws_ok($test$SELECT academic_authz.change_own_permission_request(
 'c1380000-0000-4000-8000-000000000042',current_setting('h13.current_definition')::uuid,'submit',1,
 'c1380000-0000-4000-8000-000000000059')$test$,
 '22023','PERMISSION_REQUEST_WINDOW_ENDED','elapsed proposed validity cannot be submitted');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_permission_request(
 'c1380000-0000-4000-8000-000000000042')),'draft','failed expiry check preserves the private draft');
SELECT extensions.ok(NOT has_function_privilege('anon',
 'public.h13_list_my_permission_requests(uuid,integer)','EXECUTE'),
 'anonymous users cannot visit the applicant history');
SET LOCAL ROLE authenticated;
SELECT extensions.results_eq(
 $$SELECT request_id::text, permission_key, revision, state
 FROM public.h13_list_my_permission_requests(NULL,1)$$,
 $$VALUES ('c1380000-0000-4000-8000-000000000042','governance.policy.view',1,'draft')$$,
 'the owner gets an ordered first page of safe request summaries');
SELECT extensions.results_eq(
 $$SELECT request_id::text, revision, state
 FROM public.h13_list_my_permission_requests('c1380000-0000-4000-8000-000000000042',1)$$,
 $$VALUES ('c1380000-0000-4000-8000-000000000041',4,'withdrawn')$$,
 'same-timestamp keyset paging reaches the earlier request without skipping');
SELECT extensions.is_empty(
 $$SELECT * FROM public.h13_list_my_permission_requests('c1380000-0000-4000-8000-000000000041',1)$$,
 'the final cursor returns an empty page');
SELECT extensions.throws_ok(
 $$SELECT * FROM public.h13_list_my_permission_requests(NULL,41)$$,
 '22023','PERMISSION_REQUEST_FILTER_INVALID','only bounded pages are accepted');
SELECT extensions.ok(NOT EXISTS (
  SELECT FROM jsonb_object_keys(to_jsonb((SELECT history FROM public.h13_list_my_permission_requests(NULL,1) history))) AS key
  WHERE key IN ('reason','requester_user_id','definition_revision_id','policy_notes')),
  'projection omits private reasons and internal policy or account identifiers');
SELECT set_config('request.jwt.claim.sub','c1380000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000002","session_id":"c1380000-0000-4000-8000-000000000012"}',true);
SELECT extensions.is_empty('SELECT * FROM public.h13_list_my_permission_requests()',
 'another applicant has no access to an owner’s request summary');
SELECT extensions.throws_ok(
 $$SELECT * FROM public.h13_list_my_permission_requests('c1380000-0000-4000-8000-000000000041')$$,
 '22023','PERMISSION_REQUEST_FILTER_INVALID','another account cannot use an owned request ID as a cursor');
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000002"}',true);
SELECT extensions.throws_ok(
 'SELECT * FROM public.h13_list_my_permission_requests()',
 '42501','AUTH_REQUEST_UNAVAILABLE','a live request session is required');
RESET ROLE;
SELECT extensions.ok(NOT has_function_privilege('anon',
 'public.h13_withdraw_my_permission_request(uuid,integer,uuid)','EXECUTE'),
 'only authenticated applicants can call withdrawal');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','c1380000-0000-4000-8000-000000000002',true);
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000002","session_id":"c1380000-0000-4000-8000-000000000012"}',true);
SELECT extensions.throws_ok(
 $$SELECT public.h13_withdraw_my_permission_request('c1380000-0000-4000-8000-000000000042',1,'c1380000-0000-4000-8000-000000000062')$$,
 '42501','PERMISSION_REQUEST_UNAVAILABLE','another account cannot withdraw an applicant request');
SELECT set_config('request.jwt.claim.sub','c1380000-0000-4000-8000-000000000001',true);
SELECT set_config('request.jwt.claims','{"sub":"c1380000-0000-4000-8000-000000000001","session_id":"c1380000-0000-4000-8000-000000000011"}',true);
SELECT extensions.is(
 public.h13_withdraw_my_permission_request('c1380000-0000-4000-8000-000000000042',1,'c1380000-0000-4000-8000-000000000062'),
 2,'the exact applicant can withdraw the draft');
SELECT extensions.is(
 public.h13_withdraw_my_permission_request('c1380000-0000-4000-8000-000000000042',1,'c1380000-0000-4000-8000-000000000062'),
 2,'an exact retry returns the original revision');
SELECT extensions.throws_ok(
 $$SELECT public.h13_withdraw_my_permission_request('c1380000-0000-4000-8000-000000000042',1,'c1380000-0000-4000-8000-000000000063')$$,
 'PT409','PERMISSION_REQUEST_VERSION_CONFLICT','a competing stale operation returns a conflict and adds no receipt');
SELECT extensions.is(
 (SELECT state FROM public.h13_list_my_permission_requests(NULL,1)),
 'withdrawn','the current summary reflects the committed withdrawal');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
