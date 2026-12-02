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
SELECT extensions.is(academic_authz.permission_definition_review_state((SELECT id FROM proposal_one)),'draft','recording policy notes creates only a draft');
SELECT extensions.is(pg_temp.policy_proposal(0,'c1380000-0000-4000-8000-000000000031'),(SELECT id FROM proposal_one),'same operation returns the original draft');
SELECT extensions.throws_ok($test$SELECT pg_temp.policy_proposal(0,'c1380000-0000-4000-8000-000000000031','Changed proposal')$test$,
 '23505','PERMISSION_REVISION_RETRY_CONFLICT','same operation cannot change its payload');
SELECT extensions.throws_ok($test$SELECT pg_temp.policy_proposal(0,'c1380000-0000-4000-8000-000000000032')$test$,
 '40001','PERMISSION_REVISION_CONFLICT','competing revision is rejected');
SELECT extensions.throws_ok($test$SELECT pg_temp.policy_proposal(2,'c1380000-0000-4000-8000-000000000032')$test$,
 '23503',NULL,'revision cannot skip its exact predecessor');
SELECT pg_temp.policy_proposal(1,'c1380000-0000-4000-8000-000000000032');
SELECT extensions.is(academic_authz.permission_definition_review_state((SELECT id FROM proposal_one)),'superseded','a new revision supersedes the old draft for review');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.permission_definition_revisions),2,'both immutable revisions remain present');
SELECT extensions.throws_ok($test$UPDATE academic_authz.permission_definition_revisions SET activation='enabled'$test$,
 '42501',NULL,'activation cannot be written into history');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_permission_definition_revision(
 'governance.policy.view','college','c1380000-0000-4000-8000-000000000022',0,
 'restricted','P2','Fixture','c1380000-0000-4000-8000-000000000033')$test$,
 '42501','PERMISSION_REVISION_UNAVAILABLE','college context is derived server side');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_permission_definition_revision(
 'registration.review','college','c1380000-0000-4000-8000-000000000021',0,
 'restricted','P2','Fixture','c1380000-0000-4000-8000-000000000033')$test$,
 '42501','PERMISSION_REVISION_UNAVAILABLE','unresolved legacy alias cannot become a definition');
SELECT extensions.throws_ok($test$SELECT academic_authz.record_permission_definition_revision(
 'governance.policy.view','university','c1380000-0000-4000-8000-000000000021',0,
 'restricted','P2','Fixture','c1380000-0000-4000-8000-000000000033')$test$,
 '42501','PERMISSION_REVISION_UNAVAILABLE','unsupported resource type fails closed');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.permission_catalog WHERE default_decision='DENY'),443,'all 443 canonical defaults remain denied');
SELECT extensions.is((SELECT count(DISTINCT domain)::integer FROM academic_authz.permission_catalog),28,'all 28 domains remain represented');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_decision_requirements WHERE source_status='OPEN_REQUIRES_EXTERNAL_VERIFICATION'),21,'institutional decisions remain unresolved');
SELECT extensions.ok(NOT has_function_privilege('authenticated','academic_authz.record_permission_definition_revision(text,text,uuid,integer,text,text,text,uuid,uuid,text)','EXECUTE'),'client cannot record privileged drafts directly');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.permission_definition_revisions','42501',NULL,'private definitions cannot be read directly');
RESET ROLE;
DELETE FROM auth.sessions WHERE id='c1380000-0000-4000-8000-000000000011';
SELECT extensions.throws_ok($test$SELECT pg_temp.policy_proposal(0,'c1380000-0000-4000-8000-000000000031')$test$,
 '42501','AUTH_REQUEST_UNAVAILABLE','revoked session cannot replay a draft operation');

SELECT extensions.ok(NOT academic_authz.lock_current_permission_definition((SELECT id FROM proposal_one)),
  'the prior exact revision cannot back a new protected write');
SELECT extensions.ok(academic_authz.lock_current_permission_definition((
  SELECT id FROM academic_authz.permission_definition_revisions WHERE revision=2
)), 'the latest exact revision is lockable');
SELECT extensions.ok(NOT academic_authz.lock_current_permission_definition('c1380000-0000-4000-8000-000000000099'),
  'a missing definition never qualifies');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.permission_definition_heads),1,
  'identical retries and revision conflicts preserve a single scope head');
SELECT extensions.is((SELECT revision FROM academic_authz.permission_definition_heads),2,
  'a rejected or retried insert never advances the head');
SELECT extensions.is((
  SELECT count(*)::integer FROM pg_roles
  WHERE rolname IN ('anon','authenticated','service_role')
    AND (has_table_privilege(oid,'academic_authz.permission_definition_heads','SELECT')
      OR has_function_privilege(oid,'academic_authz.lock_current_permission_definition(uuid)','EXECUTE'))
),0,'client roles cannot read or invoke the revision fence');

SELECT * FROM extensions.finish();
ROLLBACK;
