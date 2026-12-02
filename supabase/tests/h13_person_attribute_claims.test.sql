BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.person_rank_claims),0,'legacy titles are not backfilled into rank claims');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.person_employment_claims),0,'employment state is not inferred from legacy roles');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1340000-0000-4000-8000-000000000001','authenticated','authenticated','rank-claim-author@example.invalid','{"full_name":"Synthetic Claim Author"}'),
 ('c1340000-0000-4000-8000-000000000002','authenticated','authenticated','rank-claim-other@example.invalid','{"full_name":"Synthetic Other"}');
CREATE TEMP TABLE role_baseline AS SELECT count(*) AS total FROM public.user_roles WHERE user_id='c1340000-0000-4000-8000-000000000001';
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1340000-0000-4000-8000-000000000020','synthetic-attribute-proof',repeat('a',64),'c1340000-0000-4000-8000-000000000001');
INSERT INTO academic_authz.person_rank_claims(id,subject_user_id,rank_code,evidence_id,recorded_by) VALUES
 ('c1340000-0000-4000-8000-000000000030','c1340000-0000-4000-8000-000000000001','professor','c1340000-0000-4000-8000-000000000020','c1340000-0000-4000-8000-000000000001');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.person_employment_claims),0,'claiming professor does not infer active employment');
INSERT INTO academic_authz.person_employment_claims(id,subject_user_id,employment_code,evidence_id,recorded_by) VALUES
 ('c1340000-0000-4000-8000-000000000040','c1340000-0000-4000-8000-000000000001','visiting','c1340000-0000-4000-8000-000000000020','c1340000-0000-4000-8000-000000000001'),
 ('c1340000-0000-4000-8000-000000000041','c1340000-0000-4000-8000-000000000001','emeritus','c1340000-0000-4000-8000-000000000020','c1340000-0000-4000-8000-000000000001');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.person_rank_claims),1,'employment descriptions do not create additional ranks');
SELECT extensions.ok((SELECT bool_and(verification_status='UNVERIFIED') FROM academic_authz.person_rank_claims),'reported rank is not verified HR truth');
SELECT extensions.ok((SELECT bool_and(verification_status='UNVERIFIED') FROM academic_authz.person_employment_claims),'employment submissions remain independent unverified evidence');
SELECT extensions.is((SELECT count(*) FROM public.user_roles WHERE user_id='c1340000-0000-4000-8000-000000000001'),(SELECT total FROM role_baseline),'personal claims issue no legacy security roles');
SELECT extensions.ok((SELECT bool_and(relrowsecurity AND relforcerowsecurity) FROM pg_class WHERE oid IN ('academic_authz.person_rank_claims'::regclass,'academic_authz.person_employment_claims'::regclass)),'both evidence relations force RLS');
CREATE TEMP TABLE rank_probe AS SELECT * FROM academic_authz.person_rank_claims;
CREATE TEMP TABLE employment_probe AS SELECT * FROM academic_authz.person_employment_claims WHERE employment_code='visiting';
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","rank_code":"dean"}'::jsonb)).* FROM rank_probe p$sql$,'23503',NULL,'office labels cannot become academic ranks');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","subject_user_id":"c1340000-0000-4000-8000-000000000099"}'::jsonb)).* FROM rank_probe p$sql$,'23503',NULL,'rank evidence requires a real canonical Auth identity');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","recorded_by":"c1340000-0000-4000-8000-000000000002"}'::jsonb)).* FROM rank_probe p$sql$,'23503',NULL,'rank evidence cannot claim another recorder owns its proof');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","verification_status":"VERIFIED"}'::jsonb)).* FROM rank_probe p$sql$,'23514',NULL,'a rank claim cannot self-certify');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","claimed_from":"2026-06-01Z","claimed_until":"2026-01-01Z"}'::jsonb)).* FROM rank_probe p$sql$,'23514',NULL,'reversed claimed intervals are rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","claimed_until":"2026-06-01Z"}'::jsonb)).* FROM rank_probe p$sql$,'23514',NULL,'claim end without a start is rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_rank_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000031","claimed_from":"infinity"}'::jsonb)).* FROM rank_probe p$sql$,'23514',NULL,'nonfinite claimed start is rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_employment_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_employment_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000042","employment_code":"department_head"}'::jsonb)).* FROM employment_probe p$sql$,'23514',NULL,'office assignment is not an employment descriptor');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_employment_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_employment_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000042","verification_status":"VERIFIED"}'::jsonb)).* FROM employment_probe p$sql$,'23514',NULL,'employment claim cannot activate formal HR state');
SELECT extensions.throws_ok('UPDATE academic_authz.person_rank_claims SET rank_code=rank_code','42501',NULL,'rank evidence cannot be rewritten');
SELECT extensions.throws_ok('DELETE FROM academic_authz.person_employment_claims','42501',NULL,'employment evidence cannot be erased');
SELECT extensions.lives_ok($sql$INSERT INTO academic_authz.person_rank_claims(subject_user_id,rank_code,evidence_id,recorded_by,claimed_from,claimed_until) VALUES ('c1340000-0000-4000-8000-000000000001','demonstrator','c1340000-0000-4000-8000-000000000020','c1340000-0000-4000-8000-000000000001','2026-01-01Z','2026-12-01Z')$sql$,'valid bounded rank evidence remains recordable without granting rights');
SELECT extensions.lives_ok($sql$INSERT INTO academic_authz.person_employment_claims(subject_user_id,employment_code,evidence_id,recorded_by,claimed_from,claimed_until) VALUES ('c1340000-0000-4000-8000-000000000001','seconded','c1340000-0000-4000-8000-000000000020','c1340000-0000-4000-8000-000000000001','2026-01-01Z','2026-12-01Z')$sql$,'valid bounded employment evidence remains recordable independently');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_employment_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_employment_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000042","claimed_from":"2026-06-01Z","claimed_until":"2026-06-01Z"}'::jsonb)).* FROM employment_probe p$sql$,'23514',NULL,'employment claim independently rejects a zero-length interval');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_employment_claims SELECT (jsonb_populate_record(NULL::academic_authz.person_employment_claims,to_jsonb(p)||'{"id":"c1340000-0000-4000-8000-000000000042","recorded_by":"c1340000-0000-4000-8000-000000000002"}'::jsonb)).* FROM employment_probe p$sql$,'23503',NULL,'employment proof ownership is enforced independently');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','c1340000-0000-4000-8000-000000000001',true);
SELECT extensions.throws_ok('SELECT * FROM academic_authz.person_rank_claims','42501',NULL,'subject identity alone confers no private evidence read');
SELECT extensions.throws_ok('INSERT INTO academic_authz.person_rank_claims DEFAULT VALUES','42501',NULL,'authenticated cannot inject rank claims directly');
SELECT extensions.throws_ok('SELECT * FROM academic_authz.person_employment_claims','42501',NULL,'employment evidence requires a future vetted access contract');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.person_rank_claims','42501',NULL,'service credentials gain no implicit rank evidence access');
RESET ROLE;
GRANT USAGE ON SCHEMA academic_authz TO authenticated;
GRANT SELECT,INSERT ON academic_authz.person_rank_claims,academic_authz.person_employment_claims TO authenticated;
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.person_rank_claims),0,'RLS independently hides rank claims after accidental ACL widening');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.person_employment_claims),0,'RLS independently hides employment claims');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.person_rank_claims(subject_user_id,rank_code,evidence_id,recorded_by) VALUES ('c1340000-0000-4000-8000-000000000001','professor','c1340000-0000-4000-8000-000000000020','c1340000-0000-4000-8000-000000000001')$sql$,'42501',NULL,'RLS independently blocks rank evidence injection');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
