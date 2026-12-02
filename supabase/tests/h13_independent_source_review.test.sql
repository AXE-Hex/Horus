BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1370000-0000-4000-8000-000000000001','authenticated','authenticated','h13-review-1@example.invalid','{"full_name":"Synthetic H13 reviewer fixture"}'),
 ('c1370000-0000-4000-8000-000000000002','authenticated','authenticated','h13-review-2@example.invalid','{"full_name":"Synthetic H13 reviewer fixture"}'),
 ('c1370000-0000-4000-8000-000000000003','authenticated','authenticated','h13-review-3@example.invalid','{"full_name":"Synthetic H13 reviewer fixture"}'),
 ('c1370000-0000-4000-8000-000000000004','authenticated','authenticated','h13-review-4@example.invalid','{"full_name":"Synthetic H13 reviewer fixture"}');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('c1370000-0000-4000-8000-000000000011','c1370000-0000-4000-8000-000000000001',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000012','c1370000-0000-4000-8000-000000000002',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000013','c1370000-0000-4000-8000-000000000003',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000014','c1370000-0000-4000-8000-000000000004',now()+interval '1 day');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1370000-0000-4000-8000-000000000021','H13-VERIFY-21','Synthetic college 21','Synthetic college 21'),
 ('c1370000-0000-4000-8000-000000000022','H13-VERIFY-22','Synthetic college 22','Synthetic college 22');
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1370000-0000-4000-8000-000000000031','synthetic-review-31','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','c1370000-0000-4000-8000-000000000001'),
 ('c1370000-0000-4000-8000-000000000032','synthetic-review-32','bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb','c1370000-0000-4000-8000-000000000002'),
 ('c1370000-0000-4000-8000-000000000033','synthetic-review-33','cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc','c1370000-0000-4000-8000-000000000003'),
 ('c1370000-0000-4000-8000-000000000034','synthetic-review-34','dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd','c1370000-0000-4000-8000-000000000002'),
 ('c1370000-0000-4000-8000-000000000035','synthetic-review-35','bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb','c1370000-0000-4000-8000-000000000003'),
 ('c1370000-0000-4000-8000-000000000036','synthetic-review-36','eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee','c1370000-0000-4000-8000-000000000004'),
 ('c1370000-0000-4000-8000-000000000037','synthetic-review-37','ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff','c1370000-0000-4000-8000-000000000004');
INSERT INTO academic_authz.authority_source_versions(id,source_id,revision,college_id,issuer_body,evidence_id,submitted_by,valid_from,valid_until) VALUES
 ('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000051',1,'c1370000-0000-4000-8000-000000000021','Synthetic issuer','c1370000-0000-4000-8000-000000000031','c1370000-0000-4000-8000-000000000001',now()-interval '1 day',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000042','c1370000-0000-4000-8000-000000000052',1,'c1370000-0000-4000-8000-000000000022','Synthetic issuer','c1370000-0000-4000-8000-000000000031','c1370000-0000-4000-8000-000000000001',now()-interval '1 day',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000043','c1370000-0000-4000-8000-000000000053',1,'c1370000-0000-4000-8000-000000000021','Synthetic issuer','c1370000-0000-4000-8000-000000000032','c1370000-0000-4000-8000-000000000002',now()-interval '1 day',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000044','c1370000-0000-4000-8000-000000000054',1,'c1370000-0000-4000-8000-000000000021','Synthetic issuer','c1370000-0000-4000-8000-000000000033','c1370000-0000-4000-8000-000000000003',now()-interval '1 day',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000045','c1370000-0000-4000-8000-000000000055',1,'c1370000-0000-4000-8000-000000000021','Synthetic issuer','c1370000-0000-4000-8000-000000000031','c1370000-0000-4000-8000-000000000001',now()-interval '1 day',now()+interval '1 day'),
 ('c1370000-0000-4000-8000-000000000046','c1370000-0000-4000-8000-000000000056',1,'c1370000-0000-4000-8000-000000000021','Synthetic issuer','c1370000-0000-4000-8000-000000000031','c1370000-0000-4000-8000-000000000001',now()-interval '1 day',now()+interval '1 day');
CREATE FUNCTION pg_temp.h13_review_actor(p_actor uuid,p_session uuid) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 PERFORM set_config('request.jwt.claim.sub',p_actor::text,true);
 PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'session_id',p_session)::text,true);
END;
$$;
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
SELECT set_config('h13.review_request',academic_authz.submit_reviewer_designation_request('c1370000-0000-4000-8000-000000000021','DEC-001','c1370000-0000-4000-8000-000000000032','c1370000-0000-4000-8000-000000000060')::text,true);
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'application alone cannot review a source');
SELECT extensions.throws_ok($test$INSERT INTO academic_authz.source_reviewer_designations(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000071',current_setting('h13.review_request')::uuid,'c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000034','c1370000-0000-4000-8000-000000000002',now()-interval '2 days',now()+interval '1 day')$test$,'23514',NULL,'reviewer cannot record their own designation');
SELECT extensions.throws_ok($test$INSERT INTO academic_authz.source_reviewer_designations(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000071',current_setting('h13.review_request')::uuid,'c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000035','c1370000-0000-4000-8000-000000000003',now()-interval '2 days',now()+interval '1 day')$test$,'42501',NULL,'same application document hash cannot establish independent designation');
SELECT extensions.throws_ok($test$INSERT INTO academic_authz.source_reviewer_designations(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000071',current_setting('h13.review_request')::uuid,'c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000033','c1370000-0000-4000-8000-000000000003',now()-interval '2 days',now()+interval '1 day')$test$,'42501',NULL,'designation cannot rebind an application to another user');
INSERT INTO academic_authz.source_reviewer_designations(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000071',current_setting('h13.review_request')::uuid,'c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000033','c1370000-0000-4000-8000-000000000003',now()-interval '2 days',now()+interval '1 day');
INSERT INTO academic_authz.source_reviewer_designations(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000072',current_setting('h13.review_request')::uuid,'c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000033','c1370000-0000-4000-8000-000000000003',now()-interval '2 days',now()-interval '1 day');
-- START REVIEW ASSERTIONS
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000042','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'designation cannot review a different college');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000043','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'source submitter cannot review their own document');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000044','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'designation recorder cannot route own source through their designee');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'review must bind the exact immutable document digest');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000037','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'review evidence must belong to the live reviewer');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000072','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'expired designation cannot review');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'another session cannot use this designation');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
-- An offline designation and a still-valid session do not replace current college scope.
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000021'
WHERE id='c1370000-0000-4000-8000-000000000002';
SAVEPOINT h13_source_reviewer_moved;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022'
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review(
 'c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071',
 'c1370000-0000-4000-8000-000000000034',repeat('a',64),'confirmed','c1370000-0000-4000-8000-000000000081')
$test$,'42501','SOURCE_REVIEW_UNAVAILABLE','a moved reviewer cannot record new independent source evidence');
ROLLBACK TO h13_source_reviewer_moved;
CREATE TEMP TABLE h13_review_receipt AS SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081') AS id;
SELECT extensions.is((SELECT decision_code FROM academic_authz.independent_source_reviews),'DEC-001','exact designated decision is recorded');
SELECT extensions.is((SELECT source_version_id FROM academic_authz.independent_source_reviews),'c1370000-0000-4000-8000-000000000041'::uuid,'review binds exact source version');
SELECT extensions.is(academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081'),(SELECT id FROM h13_review_receipt),'identical retry returns original audit receipt');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','rejected','c1370000-0000-4000-8000-000000000081')$test$,'23505',NULL,'changed outcome cannot replace immutable decision');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000045','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'23505',NULL,'operation key cannot move to another source');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.independent_source_reviews),1,'failed requests and retry leave one decision');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_decision_requirements WHERE source_status='OPEN_REQUIRES_EXTERNAL_VERIFICATION'),21,'all institutional decisions remain unresolved');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1370000-0000-4000-8000-000000000041',now()),'review receipt does not turn a proposed source into live authority');
SELECT extensions.throws_ok($test$UPDATE academic_authz.independent_source_reviews SET outcome='rejected'$test$,'42501',NULL,'review receipt is append-only');
SELECT extensions.throws_ok($test$DELETE FROM academic_authz.source_reviewer_designations$test$,'42501',NULL,'designation evidence cannot be erased');
SAVEPOINT h13_review_rollback;
SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000046','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','rejected','c1370000-0000-4000-8000-000000000082');
ROLLBACK TO h13_review_rollback;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.independent_source_reviews),1,'rollback removes uncommitted decision and its audit receipt');
SELECT extensions.throws_ok($test$INSERT INTO academic_authz.source_reviewer_revocations
 (designation_id,evidence_id,recorded_by)
 VALUES ('c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000033','c1370000-0000-4000-8000-000000000003')$test$,
 '42501',NULL,'appointment document cannot be reused as revocation evidence');
SAVEPOINT h13_revocation_check;
INSERT INTO academic_authz.source_reviewer_revocations(designation_id,evidence_id,recorded_by)
 VALUES ('c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000036','c1370000-0000-4000-8000-000000000004');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000046','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000082')$test$,'42501','SOURCE_REVIEW_UNAVAILABLE','revocation blocks a later review');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.independent_source_reviews),1,'revocation preserves review history');
SELECT extensions.throws_ok('DELETE FROM academic_authz.source_reviewer_revocations','42501',NULL,'revocation cannot be erased');
ROLLBACK TO h13_revocation_check;
SELECT academic_authz.withdraw_reviewer_designation_request(current_setting('h13.review_request')::uuid,1,'c1370000-0000-4000-8000-000000000083');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000046','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000082')$test$,'42501',NULL,'withdrawn application cannot support a later review');
-- Use a second active designation for a different pending application.
SELECT set_config('h13.second_request',academic_authz.submit_reviewer_designation_request('c1370000-0000-4000-8000-000000000021','DEC-001','c1370000-0000-4000-8000-000000000032','c1370000-0000-4000-8000-000000000092')::text,true);
INSERT INTO academic_authz.source_reviewer_designations(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000073',current_setting('h13.second_request')::uuid,'c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000033','c1370000-0000-4000-8000-000000000003',now()-interval '1 day',now()+interval '1 day');
INSERT INTO academic_authz.authority_source_versions(
 id,source_id,revision,college_id,issuer_body,evidence_id,submitted_by,
 review_status,reviewed_by,reviewed_at,decision_reference,valid_from,valid_until)
 VALUES ('c1370000-0000-4000-8000-000000000047','c1370000-0000-4000-8000-000000000057',1,'c1370000-0000-4000-8000-000000000021','Synthetic issuer','c1370000-0000-4000-8000-000000000031','c1370000-0000-4000-8000-000000000001',
 'verified','c1370000-0000-4000-8000-000000000002',now(),'synthetic-stamp',now()-interval '1 day',now()+interval '1 day');
SELECT extensions.ok(NOT academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000021'),'legacy verified stamp alone fails independent prerequisite');
SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000047','c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034',repeat('a',64),'confirmed','c1370000-0000-4000-8000-000000000093');
SELECT extensions.ok(academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000021'),'matching synthetic proof satisfies exact provenance prerequisite');
SAVEPOINT h13_source_review_provenance_scope;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022'
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.ok(NOT academic_authz.has_current_source_review(
 'c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000021'),
 'an earlier confirmation cannot be current after reviewer college transfer');
SELECT extensions.ok(NOT academic_authz.authority_source_available_for_write(
 'c1370000-0000-4000-8000-000000000047'),
 'a moved source reviewer cannot support dependent permission writes');
ROLLBACK TO h13_source_review_provenance_scope;
SAVEPOINT h13_source_review_account_ban;
UPDATE auth.users SET banned_until=clock_timestamp()+interval '1 day'
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.ok(NOT academic_authz.has_current_source_review(
 'c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000021'),
 'a banned source reviewer cannot supply current provenance');
SELECT extensions.is((SELECT count(*) FROM academic_authz.independent_source_reviews
 WHERE source_version_id='c1370000-0000-4000-8000-000000000047'),1::bigint,
 'disqualification preserves the previously recorded confirmation');
ROLLBACK TO h13_source_review_account_ban;
SAVEPOINT h13_source_review_withdrawal_fence;
SELECT academic_authz.withdraw_reviewer_designation_request(current_setting('h13.second_request')::uuid,1,
 'c1370000-0000-4000-8000-000000000160');
SELECT extensions.ok((SELECT request_withdrawn AND NOT revoked
 FROM academic_authz.source_reviewer_status WHERE designation_id='c1370000-0000-4000-8000-000000000073'),
 'withdrawal fences the designation without creating an institutional revocation');
SELECT extensions.ok(NOT academic_authz.authority_source_available_for_write(
 'c1370000-0000-4000-8000-000000000047'),'dependent writes reject the withdrawn source designation');
SELECT extensions.is((SELECT count(*) FROM academic_authz.independent_source_reviews
 WHERE source_version_id='c1370000-0000-4000-8000-000000000047'),1::bigint,
 'withdrawal preserves the original independent confirmation');
ROLLBACK TO h13_source_review_withdrawal_fence;
SELECT extensions.ok(academic_authz.authority_source_available_for_write(
 'c1370000-0000-4000-8000-000000000047'),'rolled back withdrawal restores the unchanged current source');
SELECT extensions.ok(NOT EXISTS (
 SELECT 1 FROM (VALUES ('anon'),('authenticated'),('service_role')) role(name)
 WHERE has_function_privilege(name,'academic_authz.fence_source_review_request_withdrawal()','EXECUTE')
    OR has_function_privilege(name,'academic_authz.source_review_valid_at(uuid,text,uuid,timestamptz)','EXECUTE')
),'source designation fence functions grant no client execution');
SELECT extensions.ok(NOT EXISTS (
 SELECT 1 FROM (VALUES ('anon'),('authenticated'),('service_role')) role(name)
 WHERE has_function_privilege(name,'academic_authz.check_independent_source_reviewer_at_write()','EXECUTE')
    OR has_function_privilege(name,'academic_authz.source_reviewer_account_in_scope(uuid,uuid,timestamptz)','EXECUTE')
),'private source scope functions grant no client execution');
SELECT extensions.ok(NOT academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000047','DEC-002','c1370000-0000-4000-8000-000000000021'),'independent confirmation cannot cross decision code');
SELECT extensions.ok(NOT academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000022'),'independent confirmation cannot cross college');
SELECT extensions.ok(NOT academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000041','DEC-001','c1370000-0000-4000-8000-000000000021'),'proposed source confirmation remains ineligible');
-- H13 independent permission-request assessment fixture.
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000021' WHERE id IN ('c1370000-0000-4000-8000-000000000001','c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000004');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000001','c1370000-0000-4000-8000-000000000011');
SELECT set_config('h13.assessed_definition',academic_authz.record_permission_definition_revision(
 'governance.policy.view','college','c1370000-0000-4000-8000-000000000021',0,'restricted','P2','Synthetic policy review notes',
 'c1370000-0000-4000-8000-000000000094','c1370000-0000-4000-8000-000000000047','DEC-001')::text,true);
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');
SELECT academic_authz.change_own_permission_request(
 'c1370000-0000-4000-8000-000000000095',current_setting('h13.assessed_definition')::uuid,'create',0,'c1370000-0000-4000-8000-000000000096',
 'Synthetic request',now(),now()+interval '1 day');
SELECT academic_authz.change_own_permission_request(
 'c1370000-0000-4000-8000-000000000095',current_setting('h13.assessed_definition')::uuid,'submit',1,'c1370000-0000-4000-8000-000000000097');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'42501','GRANT_PROPOSAL_UNAVAILABLE','submission alone cannot create a proposal');

SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
SELECT academic_authz.change_own_permission_request(
 'c1370000-0000-4000-8000-000000000105',current_setting('h13.assessed_definition')::uuid,'create',0,'c1370000-0000-4000-8000-000000000106',
 'Synthetic self review attempt',now(),now()+interval '1 day');
SELECT academic_authz.change_own_permission_request(
 'c1370000-0000-4000-8000-000000000105',current_setting('h13.assessed_definition')::uuid,'submit',1,'c1370000-0000-4000-8000-000000000107');
-- START PERMISSION ASSESSMENT ASSERTIONS
SELECT extensions.throws_ok($test$SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000105',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098')$test$,'42501',NULL,'reviewer cannot assess their own submitted request');
SELECT extensions.throws_ok($test$SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',1,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098')$test$,'40001',NULL,'review must pin the current submitted revision');
SELECT extensions.throws_ok($test$SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000036','recommend','c1370000-0000-4000-8000-000000000098')$test$,'42501',NULL,'reviewer cannot attach another account evidence');
SELECT extensions.throws_ok($test$SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','approve','c1370000-0000-4000-8000-000000000098')$test$,'22023',NULL,'recommendation API cannot record institutional approval');
CREATE TEMP TABLE h13_assessment_receipt AS SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098') AS id;
SELECT extensions.is(academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098'),(SELECT id FROM h13_assessment_receipt),'assessment retry returns the original receipt');
SELECT extensions.is((SELECT outcome FROM academic_authz.permission_request_assessments),'recommend','independent evidence records only a recommendation');
SELECT extensions.throws_ok($test$SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','reject','c1370000-0000-4000-8000-000000000099')$test$,'23505',NULL,'conflicting assessment cannot replace original receipt');
SELECT extensions.throws_ok('DELETE FROM academic_authz.permission_request_assessments','42501',NULL,'assessment history is immutable');
SAVEPOINT h13_moved_assessor;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022'
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.throws_ok($test$
  SELECT academic_authz.assess_permission_request(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073',
    'c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098')
$test$,'42501','PERMISSION_ASSESSMENT_UNAVAILABLE','transferred reviewer cannot replay a former college assessment');
SELECT extensions.is(
  (SELECT id FROM academic_authz.permission_request_assessments
   WHERE request_id='c1370000-0000-4000-8000-000000000095'),
  (SELECT id FROM h13_assessment_receipt),'scope denial preserves the historical receipt');
ROLLBACK TO h13_moved_assessor;
SELECT extensions.is(
  academic_authz.assess_permission_request(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073',
    'c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098'),
  (SELECT id FROM h13_assessment_receipt),'current reviewer scope permits an identical retry');
SELECT extensions.ok(NOT EXISTS (
  SELECT 1 FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(name)
  WHERE has_function_privilege(name,'academic_authz.check_permission_assessment_reviewer_scope()','EXECUTE')
),'assessment scope trigger grants no direct client execution');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_permission_request('c1370000-0000-4000-8000-000000000095')),'submitted','recommendation does not approve or issue the request');
-- START GRANT PROPOSAL ASSERTIONS
SAVEPOINT h13_grant_assessor_moved;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022',department_id=NULL
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.is(academic_authz.permission_grant_proposal_prerequisite(
  'c1370000-0000-4000-8000-000000000095',2),'unavailable',
  'a historical assessment cannot remain eligible after assessor college transfer');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'42501','GRANT_PROPOSAL_UNAVAILABLE','a moved assessor cannot support a new grant proposal');
ROLLBACK TO h13_grant_assessor_moved;
SAVEPOINT h13_grant_assessor_banned;
UPDATE auth.users SET banned_until=now()+interval '1 day'
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.is(academic_authz.permission_grant_proposal_prerequisite(
  'c1370000-0000-4000-8000-000000000095',2),'unavailable',
  'an Auth-level ban invalidates the recorded recommendation');
ROLLBACK TO h13_grant_assessor_banned;
CREATE TEMP TABLE h13_proposal_receipt AS
SELECT academic_authz.record_own_permission_grant_proposal(
  'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140') AS id;
SELECT extensions.is(academic_authz.record_own_permission_grant_proposal(
  'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140'),
  (SELECT id FROM h13_proposal_receipt),'identical proposal retry returns the original receipt');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000141')
$test$,'23505','GRANT_PROPOSAL_RETRY_CONFLICT','new operation cannot create a second proposal for the same submission');
SELECT extensions.is(academic_authz.permission_grant_proposal_prerequisite(
  'c1370000-0000-4000-8000-000000000095',2),'awaiting_institutional_approval',
  'current exact recommendation satisfies only the technical preparation gate');
SELECT extensions.ok((
  SELECT request.requester_user_id = 'c1370000-0000-4000-8000-000000000004'
    AND definition.id = current_setting('h13.assessed_definition')::uuid
    AND definition.resource_type = 'college'
    AND definition.resource_id = 'c1370000-0000-4000-8000-000000000021'
    AND event.requested_from = now() AND event.requested_until = now()+interval '1 day'
    AND assessment.id = (SELECT id FROM h13_assessment_receipt)
  FROM academic_authz.permission_grant_proposals proposal
  JOIN academic_authz.permission_requests request ON request.id=proposal.request_id
  JOIN academic_authz.permission_definition_revisions definition ON definition.id=request.definition_revision_id
  JOIN academic_authz.permission_request_events event
    ON event.request_id=proposal.request_id AND event.revision=proposal.request_revision
  JOIN academic_authz.permission_request_assessments assessment
    ON assessment.request_id=event.request_id AND assessment.request_revision=event.revision
  WHERE proposal.id=(SELECT id FROM h13_proposal_receipt)
), 'proposal binds exact subject, permission definition, resource, window and independent recommendation');
SELECT extensions.throws_ok('DELETE FROM academic_authz.permission_grant_proposals',
  '42501',NULL,'proposal provenance is immutable');
SELECT extensions.is((SELECT activation FROM academic_authz.permission_definition_revisions
  WHERE id=current_setting('h13.assessed_definition')::uuid),'disabled','proposal cannot activate a definition');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'42501','GRANT_PROPOSAL_UNAVAILABLE','even the assessor cannot propose in the applicant account');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');
SAVEPOINT h13_proposal_scope;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022'
  WHERE id='c1370000-0000-4000-8000-000000000004';
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'42501','GRANT_PROPOSAL_UNAVAILABLE','a changed college invalidates the proposal prerequisite');
ROLLBACK TO h13_proposal_scope;
SAVEPOINT h13_proposal_source;
INSERT INTO academic_authz.authority_source_restrictions(
  source_version_id,restriction_kind,effective_at,evidence_id,recorded_by,decision_reference)
VALUES ('c1370000-0000-4000-8000-000000000047','revoked',now(),
  'c1370000-0000-4000-8000-000000000036','c1370000-0000-4000-8000-000000000004','synthetic-proposal-restriction');
SELECT extensions.is(academic_authz.permission_grant_proposal_prerequisite(
  'c1370000-0000-4000-8000-000000000095',2),'unavailable','source revocation invalidates pending proposal prerequisites');
ROLLBACK TO h13_proposal_source;
SAVEPOINT h13_proposal_session;
DELETE FROM auth.sessions WHERE id='c1370000-0000-4000-8000-000000000014';
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'42501','AUTH_REQUEST_UNAVAILABLE','proposal replay requires a live applicant session');
ROLLBACK TO h13_proposal_session;
SAVEPOINT h13_proposal_supersession;
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000001','c1370000-0000-4000-8000-000000000011');
SELECT academic_authz.record_permission_definition_revision(
 'governance.policy.view','college','c1370000-0000-4000-8000-000000000021',1,'restricted','P2','Synthetic revised policy notes',
 'c1370000-0000-4000-8000-000000000142','c1370000-0000-4000-8000-000000000047','DEC-001');
SELECT extensions.is(academic_authz.permission_grant_proposal_prerequisite(
  'c1370000-0000-4000-8000-000000000095',2),'unavailable','superseding the definition invalidates the pinned proposal prerequisite');
ROLLBACK TO h13_proposal_supersession;

CREATE FUNCTION pg_temp.h13_prepare_proposal(p_request_id uuid, p_outcome text, p_window interval)
RETURNS void LANGUAGE plpgsql AS $$
DECLARE definition_id uuid := current_setting('h13.assessed_definition')::uuid;
BEGIN
  PERFORM pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');
  PERFORM academic_authz.change_own_permission_request(
    p_request_id,definition_id,'create',0,gen_random_uuid(),'Synthetic preparation',now(),now()+p_window);
  PERFORM academic_authz.change_own_permission_request(p_request_id,definition_id,'submit',1,gen_random_uuid());
  PERFORM pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
  PERFORM academic_authz.assess_permission_request(p_request_id,2,'c1370000-0000-4000-8000-000000000073',
    'c1370000-0000-4000-8000-000000000034',p_outcome,gen_random_uuid());
  PERFORM pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');
END;
$$;

SAVEPOINT h13_proposal_bounds;
SELECT pg_temp.h13_prepare_proposal('c1370000-0000-4000-8000-000000000143','reject',interval '1 hour');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000143',2,'c1370000-0000-4000-8000-000000000144')
$test$,'42501','GRANT_PROPOSAL_UNAVAILABLE','an independent rejection never prepares a grant proposal');
SELECT pg_temp.h13_prepare_proposal('c1370000-0000-4000-8000-000000000145','recommend',interval '2 days');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_own_permission_grant_proposal(
    'c1370000-0000-4000-8000-000000000145',2,'c1370000-0000-4000-8000-000000000146')
$test$,'42501','GRANT_PROPOSAL_UNAVAILABLE','requested window cannot outlast its supporting source');
ROLLBACK TO h13_proposal_bounds;
-- END GRANT PROPOSAL ASSERTIONS

-- Synthetic documentary intake remains separate from institutional approval.
-- START GRANT DECISION INTAKE FIXTURES
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data)
VALUES ('c1370000-0000-4000-8000-000000000005','authenticated','authenticated',
  'h13-intake-5@example.invalid','{"full_name":"Synthetic intake verifier fixture"}');
INSERT INTO auth.sessions(id,user_id,not_after)
VALUES ('c1370000-0000-4000-8000-000000000015','c1370000-0000-4000-8000-000000000005',now()+interval '1 day');
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000021'
WHERE id IN ('c1370000-0000-4000-8000-000000000003','c1370000-0000-4000-8000-000000000005');
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1370000-0000-4000-8000-000000000147','synthetic-intake-147',repeat('1',64),'c1370000-0000-4000-8000-000000000003'),
 ('c1370000-0000-4000-8000-000000000148','synthetic-intake-148',repeat('2',64),'c1370000-0000-4000-8000-000000000003'),
 ('c1370000-0000-4000-8000-000000000149','synthetic-intake-reused-source',repeat('a',64),'c1370000-0000-4000-8000-000000000003'),
 ('c1370000-0000-4000-8000-000000000150','synthetic-intake-150',repeat('3',64),'c1370000-0000-4000-8000-000000000005');
-- END GRANT DECISION INTAKE FIXTURES
SELECT set_config('h13.intake_proposal',(SELECT id FROM h13_proposal_receipt)::text,true);
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000036','approve')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','applicant cannot record an outcome for their own proposal');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000034','reject')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','the assessor cannot also collect decision evidence');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000003','c1370000-0000-4000-8000-000000000013');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000150','approve')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','recorder cannot attach another account evidence');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000149','approve')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','the same authority document hash cannot serve as separate outcome evidence');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000033','approve')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','reviewer appointment evidence cannot be reused as outcome evidence');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','approve','c1370000-0000-4000-8000-000000000147','approve')
$test$,'22023','GRANT_DECISION_INTAKE_INVALID','intake has no approval action');
SAVEPOINT h13_intake_assessor_moved;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022',department_id=NULL
WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000147','approve')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','a moved assessor cannot support fresh outcome evidence');
ROLLBACK TO h13_intake_assessor_moved;
SELECT extensions.is(academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
  'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000147','approve'),
  1,'independent recorder can attach new documentary evidence to the exact proposal');
SELECT extensions.is(academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
  'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000147','approve'),
  1,'identical operation returns the existing intake revision');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_grant_decision_intake(current_setting('h13.intake_proposal')::uuid)),
  'unverified','reported approval remains unverified in the recorder projection');
SAVEPOINT h13_intake_assessor_disabled;
UPDATE public.profiles SET is_active=false WHERE id='c1370000-0000-4000-8000-000000000002';
SELECT extensions.is((SELECT state FROM academic_authz.get_own_grant_decision_intake(current_setting('h13.intake_proposal')::uuid)),
  'proposal_unavailable','a disabled assessor invalidates the current documentary projection');
SELECT extensions.is(academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,1,
  'c1370000-0000-4000-8000-000000000159','withdraw'),2,
  'the recorder may withdraw previously filed evidence after the assessor is disabled');
SELECT extensions.is((SELECT count(*) FROM academic_authz.grant_decision_intake_events
  WHERE proposal_id=current_setting('h13.intake_proposal')::uuid),2::bigint,
  'withdrawing preserves the original evidence receipt');
ROLLBACK TO h13_intake_assessor_disabled;
SELECT extensions.ok(NOT EXISTS (
  SELECT 1 FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(name)
  WHERE has_function_privilege(name,'academic_authz.check_grant_assessor_current_scope()','EXECUTE')
),'the new write fence has no direct client execution grants');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,0,
    'c1370000-0000-4000-8000-000000000151','attach','c1370000-0000-4000-8000-000000000148','reject')
$test$,'23505','GRANT_DECISION_INTAKE_RETRY_CONFLICT','operation key cannot change the original evidence or reported outcome');
SELECT extensions.is(academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,1,
  'c1370000-0000-4000-8000-000000000152','attach','c1370000-0000-4000-8000-000000000148','reject'),
  2,'correction appends a revision and retains the prior evidence');
SELECT extensions.is((SELECT string_agg(reported_outcome,',' ORDER BY revision)
  FROM academic_authz.grant_decision_intake_events WHERE proposal_id=current_setting('h13.intake_proposal')::uuid),
  'approve,reject','original and corrected reported outcomes are attributable and immutable');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,1,
    'c1370000-0000-4000-8000-000000000153','withdraw')
$test$,'40001','GRANT_DECISION_INTAKE_STALE','an older revision cannot withdraw the correction');
SELECT extensions.throws_ok('UPDATE academic_authz.grant_decision_intake_events SET verification_state = ''verified''',
  '42501',NULL,'a recorded event cannot be rewritten as verified');
SELECT extensions.throws_ok($test$
  INSERT INTO academic_authz.grant_decision_intake_events (
    proposal_id,revision,recorded_by,operation_id,action,reported_outcome,evidence_id,verification_state)
  VALUES (current_setting('h13.intake_proposal')::uuid,3,'c1370000-0000-4000-8000-000000000003',
    'c1370000-0000-4000-8000-000000000153','attach','approve','c1370000-0000-4000-8000-000000000147','verified')
$test$,'23514',NULL,'schema cannot represent a formally verified decision');
SELECT extensions.throws_ok($test$
  INSERT INTO academic_authz.grant_decision_intake_events (
    proposal_id,revision,recorded_by,operation_id,action,reported_outcome,evidence_id)
  VALUES (current_setting('h13.intake_proposal')::uuid,3,'c1370000-0000-4000-8000-000000000005',
    'c1370000-0000-4000-8000-000000000153','attach','approve','c1370000-0000-4000-8000-000000000150')
$test$,'23503',NULL,'revision ancestry structurally requires the original recorder');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000005','c1370000-0000-4000-8000-000000000015');
SELECT extensions.is((SELECT count(*)::int FROM academic_authz.get_own_grant_decision_intake(current_setting('h13.intake_proposal')::uuid)),
  0,'another same-college recorder cannot inspect this intake');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,2,
    'c1370000-0000-4000-8000-000000000153','attach','c1370000-0000-4000-8000-000000000150','approve')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','another same-college recorder cannot replace an existing intake');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000003','c1370000-0000-4000-8000-000000000013');
SAVEPOINT h13_intake_cross_college;
UPDATE public.profiles SET college_id='c1370000-0000-4000-8000-000000000022'
WHERE id='c1370000-0000-4000-8000-000000000003';
SELECT extensions.is((SELECT count(*)::int FROM academic_authz.get_own_grant_decision_intake(current_setting('h13.intake_proposal')::uuid)),
  0,'the previous recorder cannot read intake after losing same-college scope');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,2,
    'c1370000-0000-4000-8000-000000000153','withdraw')
$test$,'42501','GRANT_DECISION_INTAKE_UNAVAILABLE','the previous recorder cannot mutate intake after losing same-college scope');
ROLLBACK TO h13_intake_cross_college;
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000004','c1370000-0000-4000-8000-000000000014');


SELECT academic_authz.change_own_permission_request(
 'c1370000-0000-4000-8000-000000000095',current_setting('h13.assessed_definition')::uuid,'withdraw',2,'c1370000-0000-4000-8000-000000000109');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_own_permission_grant_proposal(
  'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'40001','GRANT_PROPOSAL_STALE','withdrawal stops a stale proposal retry');
SELECT extensions.is((SELECT count(*)::int FROM academic_authz.permission_grant_proposals),
  1,'withdrawal preserves exactly one proposal receipt');
SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000003','c1370000-0000-4000-8000-000000000013');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_grant_decision_intake(current_setting('h13.intake_proposal')::uuid)),
  'proposal_unavailable','withdrawing the underlying request makes the intake unavailable for consideration');
SELECT extensions.throws_ok($test$
  SELECT academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,2,
    'c1370000-0000-4000-8000-000000000153','attach','c1370000-0000-4000-8000-000000000147','approve')
$test$,'40001','GRANT_DECISION_INTAKE_STALE','withdrawn proposal cannot acquire new reported evidence');
SELECT extensions.is(academic_authz.record_grant_decision_intake(current_setting('h13.intake_proposal')::uuid,2,
  'c1370000-0000-4000-8000-000000000153','withdraw'),3,
  'recorder can withdraw their own evidence after the proposal becomes stale');
SELECT extensions.is((SELECT state FROM academic_authz.get_own_grant_decision_intake(current_setting('h13.intake_proposal')::uuid)),
  'withdrawn','withdrawal is an append-only recorded state');
SELECT extensions.is((SELECT count(*)::int FROM academic_authz.grant_decision_intake_events
  WHERE proposal_id=current_setting('h13.intake_proposal')::uuid),3,'withdrawal preserves both earlier evidence revisions');


SELECT pg_temp.h13_review_actor('c1370000-0000-4000-8000-000000000002','c1370000-0000-4000-8000-000000000012');
SELECT extensions.throws_ok($test$SELECT academic_authz.assess_permission_request('c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000034','recommend','c1370000-0000-4000-8000-000000000098')$test$,'40001',NULL,'withdrawal invalidates a later retry without erasing the receipt');
SAVEPOINT h13_source_prereq_restriction;
INSERT INTO academic_authz.authority_source_restrictions(source_version_id,restriction_kind,effective_at,evidence_id,recorded_by,decision_reference)
 VALUES ('c1370000-0000-4000-8000-000000000047','revoked',now(),'c1370000-0000-4000-8000-000000000036','c1370000-0000-4000-8000-000000000004','synthetic-source-revocation');
SELECT extensions.ok(NOT academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000021'),'source restriction invalidates otherwise matching provenance');
ROLLBACK TO h13_source_prereq_restriction;
INSERT INTO academic_authz.source_reviewer_revocations(designation_id,evidence_id,recorded_by)
 VALUES ('c1370000-0000-4000-8000-000000000073','c1370000-0000-4000-8000-000000000036','c1370000-0000-4000-8000-000000000004');
SELECT extensions.ok(NOT academic_authz.has_current_source_review('c1370000-0000-4000-8000-000000000047','DEC-001','c1370000-0000-4000-8000-000000000021'),'designation revocation invalidates prerequisite but preserves the receipt');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.independent_source_reviews WHERE source_version_id='c1370000-0000-4000-8000-000000000047'),1,'historical receipt survives prerequisite loss');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_decision_requirements WHERE source_status='OPEN_REQUIRES_EXTERNAL_VERIFICATION'),21,'even a passing fixture prerequisite changes no institutional decision');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'client cannot directly invoke private review');
SELECT extensions.throws_ok($test$SELECT * FROM academic_authz.independent_source_reviews$test$,'42501',NULL,'client cannot read private review evidence');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok($test$SELECT academic_authz.record_independent_source_review('c1370000-0000-4000-8000-000000000041','c1370000-0000-4000-8000-000000000071','c1370000-0000-4000-8000-000000000034','aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa','confirmed','c1370000-0000-4000-8000-000000000081')$test$,'42501',NULL,'service role cannot invoke private review');
SELECT extensions.throws_ok($test$SELECT * FROM academic_authz.permission_grant_proposals$test$,
  '42501',NULL,'service role cannot inspect grant proposals');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($test$SELECT academic_authz.record_own_permission_grant_proposal(
  'c1370000-0000-4000-8000-000000000095',2,'c1370000-0000-4000-8000-000000000140')
$test$,'42501',NULL,'application clients cannot invoke private proposal creation');

SELECT extensions.throws_ok($test$SELECT * FROM academic_authz.grant_decision_intake_events$test$,
  '42501',NULL,'authenticated clients cannot read decision intake');
RESET ROLE;
SET LOCAL ROLE anon;
SELECT extensions.throws_ok($test$SELECT * FROM academic_authz.grant_decision_intake_events$test$,
  '42501',NULL,'anonymous clients cannot read decision intake');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok($test$SELECT academic_authz.record_grant_decision_intake(
  current_setting('h13.intake_proposal')::uuid,3,'c1370000-0000-4000-8000-000000000154','withdraw')$test$,
  '42501',NULL,'service role has no decision intake execution privilege');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
