BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1350000-0000-4000-8000-000000000001','authenticated','authenticated','reviewer-applicant-a@example.invalid','{"full_name":"Synthetic Applicant A"}'),
 ('c1350000-0000-4000-8000-000000000002','authenticated','authenticated','reviewer-applicant-b@example.invalid','{"full_name":"Synthetic Applicant B"}');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('c1350000-0000-4000-8000-000000000011','c1350000-0000-4000-8000-000000000001',now()+interval '1 day'),
 ('c1350000-0000-4000-8000-000000000012','c1350000-0000-4000-8000-000000000002',now()+interval '1 day'),
 ('c1350000-0000-4000-8000-000000000013','c1350000-0000-4000-8000-000000000001',now()-interval '1 day');
INSERT INTO public.colleges(id,code,name_en,name_ar,is_active) VALUES
 ('c1350000-0000-4000-8000-000000000021','H13-REQUEST-A','Synthetic A','Synthetic A',true),
 ('c1350000-0000-4000-8000-000000000022','H13-REQUEST-B','Synthetic B','Synthetic B',true),
 ('c1350000-0000-4000-8000-000000000023','H13-REQUEST-INACTIVE','Synthetic Inactive','Synthetic Inactive',false);
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1350000-0000-4000-8000-000000000031','synthetic-private-request-a',repeat('a',64),'c1350000-0000-4000-8000-000000000001'),
 ('c1350000-0000-4000-8000-000000000032','synthetic-private-request-b',repeat('b',64),'c1350000-0000-4000-8000-000000000002');
CREATE TEMP TABLE initial_roles AS SELECT user_id,role_id FROM public.user_roles WHERE user_id::text LIKE 'c1350000-%';
CREATE FUNCTION pg_temp.set_request_claims(p_actor uuid,p_session text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 PERFORM set_config('request.jwt.claim.sub',coalesce(p_actor::text,''),true);
 PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'session_id',p_session)::text,true);
END;
$$;
SELECT pg_temp.set_request_claims(NULL,NULL);
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'missing actor/session denied');
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000001','invalid-session');
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'malformed session denied without cast leakage');
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000013');
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'expired stored session denied');
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000012');
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'another accounts session cannot authenticate the actor');
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000011');
SELECT extensions.is(academic_authz.require_live_request_actor(),'c1350000-0000-4000-8000-000000000001'::uuid,'actor resolves from live server session rather than supplied role');
DELETE FROM auth.sessions WHERE id='c1350000-0000-4000-8000-000000000011';
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'revoked session cannot continue the request workflow');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES ('c1350000-0000-4000-8000-000000000011','c1350000-0000-4000-8000-000000000001',now()+interval '1 day');

UPDATE public.profiles SET is_active=false WHERE id='c1350000-0000-4000-8000-000000000001';
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'inactive profile denied');
UPDATE public.profiles SET is_active=true,is_banned=true WHERE id='c1350000-0000-4000-8000-000000000001';
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'banned profile denied');
UPDATE public.profiles SET is_banned=false WHERE id='c1350000-0000-4000-8000-000000000001';
UPDATE auth.users SET banned_until=now()+interval '1 day' WHERE id='c1350000-0000-4000-8000-000000000001';
SELECT extensions.throws_ok('SELECT academic_authz.require_live_request_actor()','42501',NULL,'current Auth ban independently denied');
UPDATE auth.users SET banned_until=NULL WHERE id='c1350000-0000-4000-8000-000000000001';
CREATE TEMP TABLE first_request AS SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-001','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000041') AS id;
SELECT extensions.is((SELECT requester_user_id FROM academic_authz.reviewer_designation_requests),'c1350000-0000-4000-8000-000000000001'::uuid,'application is bound to authenticated subject');
SELECT extensions.is((SELECT state FROM academic_authz.reviewer_designation_requests),'submitted','submission is pending, never a reviewer appointment');
SELECT extensions.throws_ok($s$UPDATE academic_authz.reviewer_designation_requests SET state='approved'$s$,'42501',NULL,'pending request cannot approve its own applicant');
SELECT extensions.throws_ok($s$UPDATE academic_authz.reviewer_designation_requests SET college_id='c1350000-0000-4000-8000-000000000022'$s$,'42501',NULL,'submitted resource scope cannot be rewritten');
SELECT extensions.throws_ok($s$UPDATE academic_authz.reviewer_designation_requests SET requester_user_id='c1350000-0000-4000-8000-000000000002'$s$,'42501',NULL,'submitted actor identity cannot be rebound');

SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events),1,'submission atomically records one audit event');
SELECT extensions.is(academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-001','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000041'),(SELECT id FROM first_request),'identical submission retry returns original request');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events),1,'identical retry adds no duplicate audit event');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000022','DEC-001','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000041')$s$,'23505',NULL,'same operation key cannot change the requested college');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-002','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000041')$s$,'23505',NULL,'same operation key cannot change the authority decision class');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000023','DEC-001','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000042')$s$,'42501',NULL,'inactive college cannot receive a new application');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-001','c1350000-0000-4000-8000-000000000032','c1350000-0000-4000-8000-000000000042')$s$,'23503',NULL,'another accounts evidence cannot support this application');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-999','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000042')$s$,'23503',NULL,'only registered decision classes are accepted');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-001','c1350000-0000-4000-8000-000000000031',NULL)$s$,'22023',NULL,'missing idempotency key denied');
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000002','c1350000-0000-4000-8000-000000000012');
SELECT extensions.throws_ok($s$SELECT academic_authz.withdraw_reviewer_designation_request((SELECT id FROM first_request),1,'c1350000-0000-4000-8000-000000000051')$s$,'42501',NULL,'another actor cannot withdraw the application');
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000011');
SELECT extensions.throws_ok($s$SELECT academic_authz.withdraw_reviewer_designation_request((SELECT id FROM first_request),5,'c1350000-0000-4000-8000-000000000051')$s$,'40001',NULL,'stale revision cannot mutate the application');
SELECT extensions.is(academic_authz.withdraw_reviewer_designation_request((SELECT id FROM first_request),1,'c1350000-0000-4000-8000-000000000051'),(SELECT id FROM first_request),'owner can withdraw a pending application');
SELECT extensions.is((SELECT revision FROM academic_authz.reviewer_designation_requests),2,'withdrawal advances the version exactly once');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events),2,'withdrawal adds one atomic audit event');
SELECT extensions.is(academic_authz.withdraw_reviewer_designation_request((SELECT id FROM first_request),1,'c1350000-0000-4000-8000-000000000051'),(SELECT id FROM first_request),'identical withdrawal retry returns original operation result');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events),2,'withdrawal retry creates no duplicate audit');
SELECT extensions.is(academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-001','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000041'),(SELECT id FROM first_request),'submission replay cannot reactivate a withdrawn request');
SELECT extensions.is((SELECT state FROM academic_authz.reviewer_designation_requests),'withdrawn','withdrawn state is preserved after submission retry');
SELECT extensions.throws_ok($s$UPDATE academic_authz.reviewer_designation_requests SET state='approved'$s$,'42501',NULL,'request cannot appoint its applicant as an approved reviewer');
SELECT extensions.throws_ok('DELETE FROM academic_authz.reviewer_designation_requests','42501',NULL,'request history cannot be deleted');
SELECT extensions.throws_ok('UPDATE academic_authz.reviewer_request_events SET event_kind=event_kind','42501',NULL,'audit history cannot be rewritten');
SELECT extensions.throws_ok('DELETE FROM academic_authz.reviewer_request_events','42501',NULL,'audit history cannot be erased');
SELECT extensions.is((SELECT count(*)::integer FROM ((SELECT user_id,role_id FROM public.user_roles WHERE user_id::text LIKE 'c1350000-%') EXCEPT (SELECT * FROM initial_roles)) x),0,'application workflow issues no legacy roles');
SELECT extensions.ok((SELECT bool_and(source_status='OPEN_REQUIRES_EXTERNAL_VERIFICATION') FROM academic_authz.authority_decision_requirements),'all institutional authority decisions remain unverified');
-- Inject failure into audit persistence, not into the request business logic.
CREATE FUNCTION pg_temp.fail_request_audit() RETURNS trigger LANGUAGE plpgsql AS $$ BEGIN RAISE EXCEPTION 'SYNTHETIC_AUDIT_FAILURE'; END; $$;
CREATE TRIGGER synthetic_request_audit_failure BEFORE INSERT ON academic_authz.reviewer_request_events FOR EACH ROW EXECUTE FUNCTION pg_temp.fail_request_audit();
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-002','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000043')$s$,'P0001','SYNTHETIC_AUDIT_FAILURE','audit write failure aborts request submission');
DROP TRIGGER synthetic_request_audit_failure ON academic_authz.reviewer_request_events;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_designation_requests),1,'failed audit leaves no new request row');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events),2,'failed operation leaves no partial audit');
SELECT extensions.ok(NOT EXISTS(SELECT 1 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='academic_authz' AND p.proname IN ('require_live_request_actor','guard_reviewer_request_change','audit_reviewer_request_change','submit_reviewer_designation_request','withdraw_reviewer_designation_request') AND p.prosecdef),'all request helpers preserve invoker security');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.reviewer_designation_requests','42501',NULL,'authenticated has no direct private application read');
SELECT extensions.throws_ok($s$SELECT academic_authz.submit_reviewer_designation_request('c1350000-0000-4000-8000-000000000021','DEC-001','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000044')$s$,'42501',NULL,'private submission cannot be called directly by a client');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.reviewer_request_events','42501',NULL,'service credentials imply no private audit access');
RESET ROLE;
-- Exercise the exposed RPCs as actual database roles. Private evidence and
-- submission remain inaccessible. A separate HTTP/JWT test is still required.
SELECT set_config('h13.api_request_a',academic_authz.submit_reviewer_designation_request(
 'c1350000-0000-4000-8000-000000000021','DEC-002','c1350000-0000-4000-8000-000000000031','c1350000-0000-4000-8000-000000000045')::text,true);
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000002','c1350000-0000-4000-8000-000000000012');
SELECT set_config('h13.api_request_b',academic_authz.submit_reviewer_designation_request(
 'c1350000-0000-4000-8000-000000000022','DEC-001','c1350000-0000-4000-8000-000000000032','c1350000-0000-4000-8000-000000000046')::text,true);
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT array_agg(id) FROM public.h13_list_my_reviewer_requests()),ARRAY[current_setting('h13.api_request_b')::uuid],'second account receives only its own request history');
SELECT extensions.throws_ok($sql$SELECT public.h13_withdraw_my_reviewer_request(current_setting('h13.api_request_a')::uuid,1,'c1350000-0000-4000-8000-000000000052')$sql$,'42501','AUTH_REQUEST_UNAVAILABLE','cross-account withdrawal is denied');
SELECT extensions.throws_ok($sql$SELECT public.h13_withdraw_my_reviewer_request('c1350000-0000-4000-8000-000000000099',1,'c1350000-0000-4000-8000-000000000052')$sql$,'42501','AUTH_REQUEST_UNAVAILABLE','missing request is indistinguishable from another account request');
SELECT extensions.throws_ok($sql$SELECT * FROM academic_authz.list_own_reviewer_requests(NULL,NULL,1)$sql$,'42501',NULL,'parsed RPC wrapper requires no private schema usage');
RESET ROLE;
SELECT pg_temp.set_request_claims('c1350000-0000-4000-8000-000000000001','c1350000-0000-4000-8000-000000000011');
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM public.h13_list_my_reviewer_requests()),2,'owner sees both own requests, excluding the other account');
SELECT extensions.is((SELECT id FROM public.h13_list_my_reviewer_requests(p_limit=>1)),current_setting('h13.api_request_a')::uuid,'bounded history starts with the newest record');
SELECT extensions.is((SELECT older.state
 FROM public.h13_list_my_reviewer_requests(p_limit=>1) newest
 CROSS JOIN LATERAL public.h13_list_my_reviewer_requests(newest.created_at,newest.id,1) older),'withdrawn','keyset pagination reaches the older own request without a duplicate');
SELECT extensions.is((SELECT array_agg(key ORDER BY key)
 FROM public.h13_list_my_reviewer_requests(p_limit=>1) r CROSS JOIN LATERAL jsonb_object_keys(to_jsonb(r)) key),
 ARRAY['college_id','created_at','decision_code','id','revision','state','updated_at']::text[],
 'history returns only the documented self-service fields');
SELECT extensions.throws_ok(query,'22023','AUTH_REQUEST_INVALID_CURSOR',label)
FROM (VALUES
 ($sql$SELECT * FROM public.h13_list_my_reviewer_requests(p_limit=>101)$sql$,'oversized history limit denied'),
 ($sql$SELECT * FROM public.h13_list_my_reviewer_requests(p_limit=>0)$sql$,'zero history limit denied'),
 ($sql$SELECT * FROM public.h13_list_my_reviewer_requests(p_before_id=>'c1350000-0000-4000-8000-000000000099')$sql$,'partial history cursor denied'),
 ($sql$SELECT * FROM public.h13_list_my_reviewer_requests('infinity','c1350000-0000-4000-8000-000000000099',1)$sql$,'nonfinite history cursor denied')
) cases(query,label);
SELECT extensions.throws_ok($sql$SELECT public.h13_withdraw_my_reviewer_request(current_setting('h13.api_request_a')::uuid,9,'c1350000-0000-4000-8000-000000000052')$sql$,'40001','AUTH_REQUEST_VERSION_CONFLICT','stale withdrawal cannot mutate the request');
SELECT extensions.is(public.h13_withdraw_my_reviewer_request(current_setting('h13.api_request_a')::uuid,1,'c1350000-0000-4000-8000-000000000052'),current_setting('h13.api_request_a')::uuid,'owner withdrawal reaches the existing protected state transition');
SELECT extensions.is(public.h13_withdraw_my_reviewer_request(current_setting('h13.api_request_a')::uuid,1,'c1350000-0000-4000-8000-000000000052'),current_setting('h13.api_request_a')::uuid,'retry reaches the same completed operation');
SELECT extensions.is((SELECT state||':'||revision FROM public.h13_list_my_reviewer_requests() WHERE id=current_setting('h13.api_request_a')::uuid),'withdrawn:2','history reflects exactly one state transition');
RESET ROLE;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events WHERE request_id=current_setting('h13.api_request_a')::uuid),2,'owner RPC and retry produce only one withdrawal audit event');
DELETE FROM auth.sessions WHERE id='c1350000-0000-4000-8000-000000000011';
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM public.h13_list_my_reviewer_requests()','42501','AUTH_REQUEST_UNAVAILABLE','revoked session cannot read previously visible history');
SELECT extensions.throws_ok($sql$SELECT public.h13_withdraw_my_reviewer_request(current_setting('h13.api_request_a')::uuid,1,'c1350000-0000-4000-8000-000000000052')$sql$,'42501','AUTH_REQUEST_UNAVAILABLE','revoked session cannot replay previously permitted withdrawal');
RESET ROLE;
SET LOCAL ROLE anon;
SELECT extensions.throws_ok('SELECT * FROM public.h13_list_my_reviewer_requests()','42501',NULL,'anonymous requests cannot read the public RPC');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok($sql$SELECT public.h13_withdraw_my_reviewer_request(current_setting('h13.api_request_a')::uuid,1,'c1350000-0000-4000-8000-000000000052')$sql$,'42501',NULL,'service key has no implicit applicant command access');
RESET ROLE;
GRANT USAGE ON SCHEMA academic_authz TO authenticated;
GRANT SELECT,INSERT ON academic_authz.reviewer_designation_requests,academic_authz.reviewer_request_events TO authenticated;
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_designation_requests),0,'RLS independently hides applications after accidental ACL widening');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.reviewer_request_events),0,'RLS independently hides request audit records');
SELECT extensions.throws_ok($s$INSERT INTO academic_authz.reviewer_request_events(request_id,actor_user_id,revision,event_kind) VALUES ('c1350000-0000-4000-8000-000000000099','c1350000-0000-4000-8000-000000000001',99,'submitted')$s$,'42501',NULL,'RLS independently rejects forged audit insertion');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
