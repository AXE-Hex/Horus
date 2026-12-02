BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1330000-0000-4000-8000-000000000001','authenticated','authenticated','identity-author@example.invalid','{"full_name":"Synthetic Source Author"}');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1330000-0000-4000-8000-000000000010','H13-IDENTITY-A','Synthetic A','Synthetic A'),
 ('c1330000-0000-4000-8000-000000000011','H13-IDENTITY-B','Synthetic B','Synthetic B');
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1330000-0000-4000-8000-000000000020','synthetic-private-proof',repeat('a',64),'c1330000-0000-4000-8000-000000000001');
INSERT INTO academic_authz.authority_source_versions(id,source_id,revision,college_id,issuer_body,evidence_id,submitted_by,valid_from,valid_until) VALUES
 ('c1330000-0000-4000-8000-000000000030','c1330000-0000-4000-8000-000000000040',1,'c1330000-0000-4000-8000-000000000010','Synthetic body','c1330000-0000-4000-8000-000000000020','c1330000-0000-4000-8000-000000000001','2026-01-01Z','2027-01-01Z');
CREATE TEMP TABLE source_probe AS SELECT * FROM academic_authz.authority_source_versions;
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1330000-0000-4000-8000-000000000031","revision":2,"college_id":"c1330000-0000-4000-8000-000000000011"}'::jsonb)).* FROM source_probe p$sql$,'23503',NULL,'source revision cannot switch to another real college');
SELECT extensions.lives_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1330000-0000-4000-8000-000000000032","revision":3}'::jsonb)).* FROM source_probe p$sql$,'same college supports new immutable source revisions');
SELECT extensions.lives_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1330000-0000-4000-8000-000000000033","source_id":"c1330000-0000-4000-8000-000000000041","college_id":"c1330000-0000-4000-8000-000000000011"}'::jsonb)).* FROM source_probe p$sql$,'independent source can belong to a different college');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_source_identities),2,'rejected revision creates no extra source identity');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_source_versions),3,'valid revision history remains complete');
SELECT extensions.ok((SELECT bool_and(review_status='proposed') FROM academic_authz.authority_source_versions),'identity registration approves no source');
SELECT extensions.throws_ok('UPDATE academic_authz.authority_source_identities SET college_id=college_id','42501',NULL,'root identity cannot be rewritten');
SELECT extensions.throws_ok('DELETE FROM academic_authz.authority_source_identities','42501',NULL,'root identity evidence cannot be deleted');
SELECT extensions.ok((SELECT relrowsecurity AND relforcerowsecurity FROM pg_class WHERE oid='academic_authz.authority_source_identities'::regclass),'source roots force RLS');
SELECT extensions.ok(NOT (SELECT prosecdef FROM pg_proc WHERE oid='academic_authz.record_source_identity()'::regprocedure),'identity trigger respects caller privileges');
SET LOCAL ROLE anon;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_source_identities','42501',NULL,'anonymous cannot discover private source roots');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_source_identities','42501',NULL,'authenticated cannot inspect source roots');
SELECT extensions.throws_ok('SELECT academic_authz.record_source_identity()','42501',NULL,'authenticated cannot invoke private trigger');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_source_identities','42501',NULL,'service bypass does not override private root ACL');
RESET ROLE;
GRANT USAGE ON SCHEMA academic_authz TO authenticated;
GRANT SELECT,INSERT ON academic_authz.authority_source_identities TO authenticated;
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_source_identities),0,'RLS independently hides roots after accidental ACL widening');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_identities(source_id,college_id) VALUES ('c1330000-0000-4000-8000-000000000099','c1330000-0000-4000-8000-000000000010')$sql$,'42501',NULL,'RLS independently rejects root injection');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
