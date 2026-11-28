BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

SELECT extensions.ok(NOT has_schema_privilege('anon','academic_authz','USAGE'), 'anonymous cannot access private provenance');
SELECT extensions.ok(NOT has_schema_privilege('authenticated','academic_authz','USAGE'), 'authenticated titles confer no private schema access');
SELECT extensions.ok(NOT has_schema_privilege('service_role','academic_authz','USAGE'), 'service credentials do not implicitly access academic provenance');
SELECT extensions.ok(NOT has_function_privilege('anon','academic_authz.reject_provenance_mutation()','EXECUTE'), 'private trigger helper not executable by anonymous');
SELECT extensions.ok(NOT has_function_privilege('authenticated','academic_authz.reject_provenance_mutation()','EXECUTE'), 'private helper not executable by authenticated');
SELECT extensions.ok(NOT has_function_privilege('service_role','academic_authz.reject_provenance_mutation()','EXECUTE'), 'private helper not exposed to service role');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_evidence),0,'migration invents no institutional evidence');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_source_versions),0,'migration activates no authority source');
SELECT extensions.ok((SELECT bool_and(relrowsecurity AND relforcerowsecurity) FROM pg_class WHERE oid IN ('academic_authz.authority_evidence'::regclass,'academic_authz.authority_source_versions'::regclass)), 'both provenance relations force RLS');

INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1300000-0000-4000-8000-000000000001','authenticated','authenticated','source-author@example.invalid','{"full_name":"Synthetic Source Author"}'),
 ('c1300000-0000-4000-8000-000000000002','authenticated','authenticated','source-reviewer@example.invalid','{"full_name":"Synthetic Source Reviewer"}');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1300000-0000-4000-8000-000000000010','H13-PROVENANCE','Synthetic Provenance College','Synthetic Provenance College');
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1300000-0000-4000-8000-000000000020','synthetic-protected-record',repeat('a',64),'c1300000-0000-4000-8000-000000000001');
INSERT INTO academic_authz.authority_source_versions(id,source_id,revision,college_id,issuer_body,evidence_id,submitted_by,valid_from,valid_until) VALUES
 ('c1300000-0000-4000-8000-000000000030','c1300000-0000-4000-8000-000000000040',1,'c1300000-0000-4000-8000-000000000010','Synthetic unverified body','c1300000-0000-4000-8000-000000000020','c1300000-0000-4000-8000-000000000001','2026-01-01Z','2027-01-01Z');
SELECT extensions.is((SELECT review_status FROM academic_authz.authority_source_versions),'proposed','unverified evidence remains a proposal');
SELECT extensions.throws_ok($sql$UPDATE academic_authz.authority_evidence SET document_sha256=repeat('b',64)$sql$,'42501',NULL,'evidence hashes cannot be rewritten');
SELECT extensions.throws_ok($sql$DELETE FROM academic_authz.authority_evidence$sql$,'42501',NULL,'evidence is preserved');
SELECT extensions.throws_ok($sql$UPDATE academic_authz.authority_source_versions SET review_status='verified'$sql$,'42501',NULL,'existing proposals cannot be rewritten into approvals');
SELECT extensions.throws_ok($sql$DELETE FROM academic_authz.authority_source_versions$sql$,'42501',NULL,'historical source revisions cannot be removed');

-- Exercise constraints through actual inserts, not just catalog inspection.
CREATE TEMP TABLE source_probe (LIKE academic_authz.authority_source_versions INCLUDING DEFAULTS);
INSERT INTO source_probe SELECT * FROM academic_authz.authority_source_versions;
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"revision":2,"valid_until":"2026-01-01Z"}'::jsonb)).* FROM source_probe p$sql$,'23514',NULL,'zero-length authority windows are rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1300000-0000-4000-8000-000000000031","revision":2,"valid_until":"infinity"}'::jsonb)).* FROM source_probe p$sql$,'23514',NULL,'unbounded authority windows are rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1300000-0000-4000-8000-000000000031","revision":2,"review_status":"verified"}'::jsonb)).* FROM source_probe p$sql$,'23514',NULL,'verified state requires independent review proof');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1300000-0000-4000-8000-000000000031","revision":2,"review_status":"verified","reviewed_by":"c1300000-0000-4000-8000-000000000001","reviewed_at":"2026-01-01Z","decision_reference":"synthetic"}'::jsonb)).* FROM source_probe p$sql$,'23514',NULL,'submitter cannot certify their own source');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1300000-0000-4000-8000-000000000031","revision":2,"college_id":"c1300000-0000-4000-8000-000000000099"}'::jsonb)).* FROM source_probe p$sql$,'23503',NULL,'scope must reference a real college');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1300000-0000-4000-8000-000000000031","revision":2,"submitted_by":"c1300000-0000-4000-8000-000000000002"}'::jsonb)).* FROM source_probe p$sql$,'23503',NULL,'evidence ownership cannot be rebound to another actor');
SELECT extensions.lives_ok($sql$INSERT INTO academic_authz.authority_source_versions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_versions,to_jsonb(p)||'{"id":"c1300000-0000-4000-8000-000000000031","revision":2,"review_status":"verified","reviewed_by":"c1300000-0000-4000-8000-000000000002","reviewed_at":"2026-01-01Z","decision_reference":"synthetic-independent-fixture"}'::jsonb)).* FROM source_probe p$sql$,'independent review snapshot can be recorded by privileged fixture owner, not an API client');

SET LOCAL ROLE anon;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_evidence','42501',NULL,'anonymous direct evidence read denied');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','c1300000-0000-4000-8000-000000000001',true);
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_evidence','42501',NULL,'evidence submitter gains no direct read privilege');
SELECT extensions.throws_ok('INSERT INTO academic_authz.authority_evidence DEFAULT VALUES','42501',NULL,'authenticated cannot create authority evidence directly');
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_source_versions','42501',NULL,'authenticated cannot inspect review snapshots');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_evidence','42501',NULL,'BYPASSRLS alone does not override missing schema/table grants');
RESET ROLE;

-- Deliberately weaken ACLs inside this rolled-back test to verify the independent
-- RLS boundary still denies reads and writes for an ordinary authenticated actor.
GRANT USAGE ON SCHEMA academic_authz TO authenticated;
GRANT SELECT,INSERT ON academic_authz.authority_evidence TO authenticated;
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_evidence),0,'RLS hides evidence even if ACLs are accidentally widened');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_evidence(evidence_reference,document_sha256,submitted_by) VALUES ('forged',repeat('a',64),'c1300000-0000-4000-8000-000000000001')$sql$,'42501',NULL,'RLS rejects evidence injection independently of ACLs');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
