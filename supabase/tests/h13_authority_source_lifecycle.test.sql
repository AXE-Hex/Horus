BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_source_restrictions),0,'migration does not invent source decisions');
SELECT extensions.ok((SELECT relrowsecurity AND relforcerowsecurity FROM pg_class WHERE oid='academic_authz.authority_source_restrictions'::regclass),'restrictions force RLS');
SELECT extensions.ok(NOT has_function_privilege('authenticated','academic_authz.authority_source_snapshot_in_window(uuid,timestamptz)','EXECUTE'),'snapshot helper is not an authenticated API');
SELECT extensions.ok(NOT has_function_privilege('anon','academic_authz.authority_source_snapshot_in_window(uuid,timestamptz)','EXECUTE'),'snapshot helper denies anonymous invocation');
SELECT extensions.ok(NOT has_function_privilege('service_role','academic_authz.authority_source_snapshot_in_window(uuid,timestamptz)','EXECUTE'),'service role has no implicit authority helper privilege');
SELECT extensions.ok(NOT (SELECT prosecdef FROM pg_proc WHERE oid='academic_authz.authority_source_snapshot_in_window(uuid,timestamptz)'::regprocedure),'helper does not bypass caller RLS');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1320000-0000-4000-8000-000000000001','authenticated','authenticated','lifecycle-author@example.invalid','{"full_name":"Synthetic Author"}'),
 ('c1320000-0000-4000-8000-000000000002','authenticated','authenticated','lifecycle-reviewer@example.invalid','{"full_name":"Synthetic Reviewer"}');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1320000-0000-4000-8000-000000000010','H13-LIFECYCLE','Synthetic Lifecycle','Synthetic Lifecycle');
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1320000-0000-4000-8000-000000000020','synthetic-private-proof',repeat('a',64),'c1320000-0000-4000-8000-000000000001');
INSERT INTO academic_authz.authority_source_versions(id,source_id,revision,college_id,issuer_body,evidence_id,submitted_by,review_status,reviewed_by,reviewed_at,decision_reference,valid_from,valid_until,recorded_at) VALUES
 ('c1320000-0000-4000-8000-000000000030','c1320000-0000-4000-8000-000000000040',1,'c1320000-0000-4000-8000-000000000010','Synthetic fixture','c1320000-0000-4000-8000-000000000020','c1320000-0000-4000-8000-000000000001','proposed',NULL,NULL,NULL,'2026-01-01Z','2027-01-01Z','2026-01-01Z'),
 ('c1320000-0000-4000-8000-000000000031','c1320000-0000-4000-8000-000000000040',2,'c1320000-0000-4000-8000-000000000010','Synthetic fixture','c1320000-0000-4000-8000-000000000020','c1320000-0000-4000-8000-000000000001','verified','c1320000-0000-4000-8000-000000000002','2026-01-02Z','synthetic-independent-review','2026-01-01Z','2027-01-01Z','2026-01-01Z');
SELECT extensions.is((SELECT array_agg(revision ORDER BY source_version_id)
  FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id IN ('c1320000-0000-4000-8000-000000000030','c1320000-0000-4000-8000-000000000031')),
  ARRAY[0,0]::bigint[],'new source versions get distinct zero revisions');
SELECT extensions.ok(NOT academic_authz.authority_source_available_for_write(NULL),
  'missing source cannot obtain a write fence');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000030','2026-06-01Z'),'unverified source cannot satisfy structural prerequisite');
SELECT extensions.ok(academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-06-01Z'),'reviewed snapshot can satisfy window check but grants no permission');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-01-01Z'),'future review cannot support an earlier request');
SELECT extensions.ok(academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-01-02Z'),'review boundary is inclusive');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2027-01-01Z'),'expiry boundary is exclusive');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000099','2026-06-01Z'),'unknown source fails closed');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window(NULL,'2026-06-01Z'),'missing source fails closed');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031',NULL),'missing time fails closed');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','infinity'),'unbounded time fails closed');
INSERT INTO academic_authz.authority_source_restrictions(id,source_version_id,restriction_kind,effective_at,expires_at,evidence_id,recorded_by,decision_reference) VALUES
 ('c1320000-0000-4000-8000-000000000050','c1320000-0000-4000-8000-000000000031','suspended','2026-02-01Z','2026-03-01Z','c1320000-0000-4000-8000-000000000020','c1320000-0000-4000-8000-000000000001','synthetic-suspension');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-02-01Z'),'suspension begins at exact effective boundary');
SELECT extensions.ok(academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-03-01Z'),'finite suspension ends at exclusive expiry');
CREATE TEMP TABLE restriction_probe AS SELECT * FROM academic_authz.authority_source_restrictions;
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","expires_at":null}'::jsonb)).* FROM restriction_probe p$sql$,'23514',NULL,'suspension cannot be unbounded');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","expires_at":"2026-02-01Z"}'::jsonb)).* FROM restriction_probe p$sql$,'23514',NULL,'zero-duration restriction rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","expires_at":"infinity"}'::jsonb)).* FROM restriction_probe p$sql$,'23514',NULL,'infinite suspension rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","restriction_kind":"revoked"}'::jsonb)).* FROM restriction_probe p$sql$,'23514',NULL,'revocation cannot silently expire');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","decision_reference":""}'::jsonb)).* FROM restriction_probe p$sql$,'23514',NULL,'decision provenance cannot be blank');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","recorded_by":"c1320000-0000-4000-8000-000000000002","decision_reference":"forged-owner"}'::jsonb)).* FROM restriction_probe p$sql$,'23503',NULL,'evidence ownership cannot be forged');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051","source_version_id":"c1320000-0000-4000-8000-000000000099"}'::jsonb)).* FROM restriction_probe p$sql$,'23503',NULL,'unknown source restriction rejected');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions SELECT (jsonb_populate_record(NULL::academic_authz.authority_source_restrictions,to_jsonb(p)||'{"id":"c1320000-0000-4000-8000-000000000051"}'::jsonb)).* FROM restriction_probe p$sql$,'23505',NULL,'same source decision cannot duplicate');
SELECT extensions.throws_ok('UPDATE academic_authz.authority_source_restrictions SET expires_at=NULL','42501',NULL,'restriction history cannot be rewritten');
SELECT extensions.throws_ok('DELETE FROM academic_authz.authority_source_restrictions','42501',NULL,'revocation evidence cannot be deleted');
SELECT extensions.is((SELECT revision FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id='c1320000-0000-4000-8000-000000000031'),1::bigint,
  'failed or duplicate restrictions cannot advance the revision');
INSERT INTO academic_authz.authority_source_restrictions(source_version_id,restriction_kind,effective_at,evidence_id,recorded_by,decision_reference) VALUES
 ('c1320000-0000-4000-8000-000000000031','revoked','2026-06-01Z','c1320000-0000-4000-8000-000000000020','c1320000-0000-4000-8000-000000000001','synthetic-revocation');
SELECT extensions.ok(academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-05-31Z'),'scheduled revocation does not rewrite earlier applicability');
SELECT extensions.ok(NOT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-06-01Z'),'revocation denies at exact effective boundary');
SELECT extensions.is((SELECT revision FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id='c1320000-0000-4000-8000-000000000031'),2::bigint,
  'successful revocation advances exactly one source version');
SELECT extensions.is((SELECT revision FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id='c1320000-0000-4000-8000-000000000030'),0::bigint,
  'restriction on another revision of the same source leaves its fence unchanged');
SAVEPOINT h13_rollback_fence;
INSERT INTO academic_authz.authority_source_restrictions(
  source_version_id,restriction_kind,effective_at,evidence_id,recorded_by,decision_reference)
VALUES ('c1320000-0000-4000-8000-000000000031','revoked','2026-07-01Z',
  'c1320000-0000-4000-8000-000000000020','c1320000-0000-4000-8000-000000000001','synthetic-rollback');
SELECT extensions.is((SELECT revision FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id='c1320000-0000-4000-8000-000000000031'),3::bigint,
  'restriction advances the fence in the same transaction');
ROLLBACK TO h13_rollback_fence;
SELECT extensions.is((SELECT revision FROM academic_authz.authority_source_restriction_revisions
  WHERE source_version_id='c1320000-0000-4000-8000-000000000031'),2::bigint,
  'rolling back the restriction rolls back the fence');
SELECT extensions.ok(NOT has_function_privilege('authenticated',
  'academic_authz.authority_source_available_for_write(uuid)','EXECUTE'),
  'write fence helper is unavailable to authenticated clients');
SELECT extensions.ok((SELECT relrowsecurity AND relforcerowsecurity FROM pg_class
  WHERE oid='academic_authz.authority_source_restriction_revisions'::regclass),
  'revision table forces RLS');
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_source_restrictions','42501',NULL,'authenticated cannot read private revocation evidence');
SELECT extensions.throws_ok('INSERT INTO academic_authz.authority_source_restrictions DEFAULT VALUES','42501',NULL,'authenticated cannot record fabricated restrictions');
SELECT extensions.throws_ok($sql$SELECT academic_authz.authority_source_snapshot_in_window('c1320000-0000-4000-8000-000000000031','2026-05-31Z')$sql$,'42501',NULL,'authenticated cannot directly invoke private structural check');
RESET ROLE;
SET LOCAL ROLE service_role;
SELECT extensions.throws_ok('SELECT * FROM academic_authz.authority_source_restrictions','42501',NULL,'BYPASSRLS does not imply private evidence ACL');
RESET ROLE;
GRANT USAGE ON SCHEMA academic_authz TO authenticated;
GRANT SELECT,INSERT ON academic_authz.authority_source_restrictions TO authenticated;
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_source_restrictions),0,'independent RLS hides evidence if ACLs are accidentally widened');
SELECT extensions.throws_ok($sql$INSERT INTO academic_authz.authority_source_restrictions(source_version_id,restriction_kind,effective_at,evidence_id,recorded_by,decision_reference) VALUES ('c1320000-0000-4000-8000-000000000031','revoked','2026-07-01Z','c1320000-0000-4000-8000-000000000020','c1320000-0000-4000-8000-000000000001','forged-client')$sql$,'42501',NULL,'RLS independently prevents client restriction injection');
RESET ROLE;
SELECT * FROM extensions.finish();
ROLLBACK;
