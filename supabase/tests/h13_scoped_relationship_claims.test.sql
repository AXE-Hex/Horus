BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.office_appointment_claims),0,'no office appointments are inferred from legacy roles');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.teaching_assignment_claims),0,'legacy instructors do not become verified H13 assignments');
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1360000-0000-4000-8000-000000000001','authenticated','authenticated','relationship-author@example.invalid','{"full_name":"Synthetic Relationship Author"}'),
 ('c1360000-0000-4000-8000-000000000002','authenticated','authenticated','relationship-subject@example.invalid','{"full_name":"Synthetic Relationship Subject"}');
CREATE TEMP TABLE role_baseline AS SELECT count(*) AS total FROM public.user_roles WHERE user_id='c1360000-0000-4000-8000-000000000002';
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1360000-0000-4000-8000-000000000011','H13-REL-A','Synthetic College A','Synthetic College A'),
 ('c1360000-0000-4000-8000-000000000012','H13-REL-B','Synthetic College B','Synthetic College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('c1360000-0000-4000-8000-000000000021','c1360000-0000-4000-8000-000000000011','H13-REL-DA','Synthetic Department A','Synthetic Department A'),
 ('c1360000-0000-4000-8000-000000000022','c1360000-0000-4000-8000-000000000012','H13-REL-DB','Synthetic Department B','Synthetic Department B');
INSERT INTO public.semesters(id,code,name_en,name_ar,academic_year) VALUES
 ('c1360000-0000-4000-8000-000000000031','H13-REL-TA','Synthetic Term A','Synthetic Term A','2026-2027'),
 ('c1360000-0000-4000-8000-000000000032','H13-REL-TB','Synthetic Term B','Synthetic Term B','2026-2027');
INSERT INTO public.courses(id,department_id,semester_id,code,name_en,name_ar) VALUES
 ('c1360000-0000-4000-8000-000000000041','c1360000-0000-4000-8000-000000000021','c1360000-0000-4000-8000-000000000031','H13-REL-CA','Synthetic Course A','Synthetic Course A'),
 ('c1360000-0000-4000-8000-000000000042','c1360000-0000-4000-8000-000000000022','c1360000-0000-4000-8000-000000000031','H13-REL-CB','Synthetic Course B','Synthetic Course B');
INSERT INTO public.course_sections(id,course_id,name,semester) VALUES
 ('c1360000-0000-4000-8000-000000000051','c1360000-0000-4000-8000-000000000041','I','Synthetic legacy term'),
 ('c1360000-0000-4000-8000-000000000052','c1360000-0000-4000-8000-000000000042','I','Synthetic legacy term');
INSERT INTO public.course_sub_sections(id,section_id,name) VALUES
 ('c1360000-0000-4000-8000-000000000061','c1360000-0000-4000-8000-000000000051','I2'),
 ('c1360000-0000-4000-8000-000000000062','c1360000-0000-4000-8000-000000000052','I2');
INSERT INTO public.registration_groups(id,semester_id,college_id,name,capacity,created_by) VALUES
 ('c1360000-0000-4000-8000-000000000101','c1360000-0000-4000-8000-000000000031','c1360000-0000-4000-8000-000000000011','I',25,'c1360000-0000-4000-8000-000000000001'),
 ('c1360000-0000-4000-8000-000000000102','c1360000-0000-4000-8000-000000000031','c1360000-0000-4000-8000-000000000012','I',25,'c1360000-0000-4000-8000-000000000001'),
 ('c1360000-0000-4000-8000-000000000103','c1360000-0000-4000-8000-000000000032','c1360000-0000-4000-8000-000000000011','I',25,'c1360000-0000-4000-8000-000000000001');
INSERT INTO public.registration_sections(id,group_id,name,capacity) VALUES
 ('c1360000-0000-4000-8000-000000000111','c1360000-0000-4000-8000-000000000101','I2',10),
 ('c1360000-0000-4000-8000-000000000112','c1360000-0000-4000-8000-000000000102','I2',10),
 ('c1360000-0000-4000-8000-000000000113','c1360000-0000-4000-8000-000000000103','I2',10);
UPDATE public.course_sections
SET semester_id='c1360000-0000-4000-8000-000000000031',registration_group_id='c1360000-0000-4000-8000-000000000101'
WHERE id='c1360000-0000-4000-8000-000000000051';
UPDATE public.course_sections
SET semester_id='c1360000-0000-4000-8000-000000000031',registration_group_id='c1360000-0000-4000-8000-000000000102'
WHERE id='c1360000-0000-4000-8000-000000000052';
UPDATE public.course_sub_sections SET registration_section_id='c1360000-0000-4000-8000-000000000111'
WHERE id='c1360000-0000-4000-8000-000000000061';
UPDATE public.course_sub_sections SET registration_section_id='c1360000-0000-4000-8000-000000000112'
WHERE id='c1360000-0000-4000-8000-000000000062';
INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES
 ('c1360000-0000-4000-8000-000000000071','synthetic-only-relationship-proof',repeat('c',64),'c1360000-0000-4000-8000-000000000001');
INSERT INTO academic_authz.authority_source_versions(id,source_id,revision,college_id,issuer_body,evidence_id,submitted_by,valid_from,valid_until) VALUES
 ('c1360000-0000-4000-8000-000000000081','c1360000-0000-4000-8000-000000000082',1,'c1360000-0000-4000-8000-000000000011','Synthetic unverified issuer','c1360000-0000-4000-8000-000000000071','c1360000-0000-4000-8000-000000000001','2026-01-01Z','2027-01-01Z');
INSERT INTO academic_authz.office_appointment_claims(id,subject_user_id,title_code,college_id,scope_type,scope_id,source_version_id,evidence_id,recorded_by,idempotency_key,claimed_from,claimed_until) VALUES
 ('c1360000-0000-4000-8000-000000000091','c1360000-0000-4000-8000-000000000002','LD06','c1360000-0000-4000-8000-000000000011','college','c1360000-0000-4000-8000-000000000011','c1360000-0000-4000-8000-000000000081','c1360000-0000-4000-8000-000000000071','c1360000-0000-4000-8000-000000000001','c1360000-0000-4000-8000-000000000092','2026-02-01Z','2026-12-01Z');
INSERT INTO academic_authz.teaching_assignment_claims(id,subject_user_id,title_code,college_id,course_id,semester_id,source_version_id,evidence_id,recorded_by,idempotency_key,claimed_from,claimed_until) VALUES
 ('c1360000-0000-4000-8000-000000000093','c1360000-0000-4000-8000-000000000002','AS04','c1360000-0000-4000-8000-000000000011','c1360000-0000-4000-8000-000000000041','c1360000-0000-4000-8000-000000000031','c1360000-0000-4000-8000-000000000081','c1360000-0000-4000-8000-000000000071','c1360000-0000-4000-8000-000000000001','c1360000-0000-4000-8000-000000000094','2026-02-01Z','2026-12-01Z');
CREATE TEMP TABLE office_probe AS SELECT * FROM academic_authz.office_appointment_claims;
CREATE TEMP TABLE teaching_probe AS SELECT * FROM academic_authz.teaching_assignment_claims;
-- Variants exercise actual database contracts, not a mocked evaluator.
CREATE FUNCTION pg_temp.insert_office(p_patch jsonb) RETURNS void LANGUAGE sql AS $$
 INSERT INTO academic_authz.office_appointment_claims
 SELECT (jsonb_populate_record(NULL::academic_authz.office_appointment_claims,
   to_jsonb(p)||jsonb_build_object('id',gen_random_uuid(),'idempotency_key',gen_random_uuid())||p_patch)).*
 FROM office_probe p;
$$;
CREATE FUNCTION pg_temp.insert_teaching(p_patch jsonb) RETURNS void LANGUAGE sql AS $$
 INSERT INTO academic_authz.teaching_assignment_claims
 SELECT (jsonb_populate_record(NULL::academic_authz.teaching_assignment_claims,
   to_jsonb(p)||jsonb_build_object('id',gen_random_uuid(),'idempotency_key',gen_random_uuid())||p_patch)).*
 FROM teaching_probe p;
$$;
SELECT extensions.lives_ok($sql$SELECT pg_temp.insert_office('{"title_code":"LD10","scope_type":"department","scope_id":"c1360000-0000-4000-8000-000000000021"}')$sql$,'a real department supports a separate unverified office claim');
SELECT extensions.lives_ok($sql$SELECT pg_temp.insert_teaching('{"title_code":"AS06","course_section_id":"c1360000-0000-4000-8000-000000000051","course_sub_section_id":"c1360000-0000-4000-8000-000000000061"}')$sql$,'section I and subsection I2 are connected through actual FKs');
SELECT extensions.is((SELECT count(*) FROM public.user_roles WHERE user_id='c1360000-0000-4000-8000-000000000002'),(SELECT total FROM role_baseline),'neither office nor teaching claims issue security roles');
SELECT extensions.ok((SELECT bool_and(verification_status='UNVERIFIED') FROM academic_authz.office_appointment_claims),'office claims are not institutional appointments');
SELECT extensions.ok((SELECT bool_and(verification_status='UNVERIFIED') FROM academic_authz.teaching_assignment_claims),'teaching claims do not authorize course access');
SELECT extensions.throws_ok(format('SELECT pg_temp.insert_office(%L::jsonb)',patch::text),code,NULL,label)
FROM (VALUES
 ('{"title_code":"AR01"}'::jsonb,'23514','professor rank cannot be promoted into a faculty office'),
 ('{"dimension_code":"academic_rank"}'::jsonb,'23514','office dimension cannot be rebound to a rank candidate'),
 ('{"title_code":"LD01"}'::jsonb,'23514','a university presidency cannot be represented as college authority'),
 ('{"title_code":"LD12"}'::jsonb,'23514','a program office requires its own reconciled model'),
 ('{"title_code":"LD10"}'::jsonb,'23514','a department office cannot broaden to its parent college'),
 ('{"title_code":"LD10","scope_type":"department","scope_id":"c1360000-0000-4000-8000-000000000022"}'::jsonb,'23514','wrong-college department is rejected'),
 ('{"scope_type":"department","scope_id":"c1360000-0000-4000-8000-000000000021"}'::jsonb,'23514','faculty office cannot be relabeled as department scope'),
 ('{"scope_id":"c1360000-0000-4000-8000-000000000099"}'::jsonb,'23514','missing scope cannot establish an office'),
 ('{"verification_status":"VERIFIED"}'::jsonb,'23514','office evidence cannot certify itself'),
 ('{"claimed_from":"2025-12-01Z"}'::jsonb,'23514','office cannot start before its referenced source'),
 ('{"claimed_until":"2027-02-01Z"}'::jsonb,'23514','office cannot outlast its referenced source'),
 ('{"claimed_from":"2026-12-01Z"}'::jsonb,'23514','zero-length office interval is rejected'),
 ('{"claimed_until":"infinity"}'::jsonb,'23514','nonfinite office interval is rejected'),
 ('{"subject_user_id":"c1360000-0000-4000-8000-000000000099"}'::jsonb,'23503','office evidence requires a real subject'),
 ('{"recorded_by":"c1360000-0000-4000-8000-000000000002"}'::jsonb,'23503','office proof cannot be rebound to another recorder'),
 ('{"idempotency_key":"c1360000-0000-4000-8000-000000000092"}'::jsonb,'23505','duplicate office operation cannot create a second claim')
) cases(patch,code,label);
SELECT extensions.throws_ok(format('SELECT pg_temp.insert_teaching(%L::jsonb)',patch::text),code,NULL,label)
FROM (VALUES
 ('{"title_code":"AS01"}'::jsonb,'23514','student advising cannot be substituted with course authority'),
 ('{"title_code":"AR03"}'::jsonb,'23514','lecturer rank is not a teaching assignment'),
 ('{"title_code":"AS05"}'::jsonb,'23514','section supervisor requires an actual section'),
 ('{"course_section_id":"c1360000-0000-4000-8000-000000000051"}'::jsonb,'23514','course assignment cannot silently change to a section assignment'),
 ('{"title_code":"AS06","course_section_id":"c1360000-0000-4000-8000-000000000052"}'::jsonb,'23514','section must belong to the exact course'),
 ('{"title_code":"AS06","course_section_id":"c1360000-0000-4000-8000-000000000051","course_sub_section_id":"c1360000-0000-4000-8000-000000000062"}'::jsonb,'23514','same I2 label in another course never establishes membership'),
 ('{"title_code":"AS06","course_sub_section_id":"c1360000-0000-4000-8000-000000000061"}'::jsonb,'23514','subsection cannot omit its exact parent section'),
 ('{"course_id":"c1360000-0000-4000-8000-000000000042"}'::jsonb,'23514','course in another college is rejected'),
 ('{"semester_id":"c1360000-0000-4000-8000-000000000032"}'::jsonb,'23514','explicit term must match the actual course FK'),
 ('{"source_version_id":"c1360000-0000-4000-8000-000000000099"}'::jsonb,'23514','missing authority source cannot support even an unverified claim'),
 ('{"verification_status":"VERIFIED"}'::jsonb,'23514','functional assignment evidence cannot activate itself'),
 ('{"claimed_until":"2027-02-01Z"}'::jsonb,'23514','functional interval cannot exceed source bounds'),
 ('{"claimed_until":"2026-02-01Z"}'::jsonb,'23514','zero-length teaching interval is rejected'),
 ('{"recorded_by":"c1360000-0000-4000-8000-000000000002"}'::jsonb,'23503','teaching proof ownership is independent from the proposed subject'),
 ('{"idempotency_key":"c1360000-0000-4000-8000-000000000094"}'::jsonb,'23505','duplicate teaching operation is rejected')
) cases(patch,code,label);
-- A course may be reused across terms. Section and subsection claims must
-- follow their own canonical registration group and semester, not text or
-- the course's unrelated default semester.
CREATE FUNCTION pg_temp.insert_subsection_claim(p_semester_id uuid) RETURNS void LANGUAGE sql AS $$
 SELECT pg_temp.insert_teaching(jsonb_build_object(
   'title_code','AS06','course_section_id','c1360000-0000-4000-8000-000000000051',
   'course_sub_section_id','c1360000-0000-4000-8000-000000000061',
   'semester_id',p_semester_id));
$$;
UPDATE public.course_sections SET semester_id='c1360000-0000-4000-8000-000000000032'
WHERE id='c1360000-0000-4000-8000-000000000051';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000031')$sql$,'23514',NULL,'same course semester cannot mask a conflicting section term');
UPDATE public.course_sections SET semester_id='c1360000-0000-4000-8000-000000000031',registration_group_id=NULL
WHERE id='c1360000-0000-4000-8000-000000000051';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000031')$sql$,'23514',NULL,'legacy group text cannot establish term scope');
UPDATE public.course_sections SET registration_group_id='c1360000-0000-4000-8000-000000000102'
WHERE id='c1360000-0000-4000-8000-000000000051';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000031')$sql$,'23514',NULL,'registration group in another college cannot support the claim');
UPDATE public.course_sections SET registration_group_id='c1360000-0000-4000-8000-000000000103'
WHERE id='c1360000-0000-4000-8000-000000000051';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000031')$sql$,'23514',NULL,'registration group and section must refer to the same semester');
UPDATE public.course_sections SET registration_group_id='c1360000-0000-4000-8000-000000000101'
WHERE id='c1360000-0000-4000-8000-000000000051';
UPDATE public.course_sub_sections SET registration_section_id='c1360000-0000-4000-8000-000000000112'
WHERE id='c1360000-0000-4000-8000-000000000061';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000031')$sql$,'23514',NULL,'subsection registration link cannot cross its parent group');
UPDATE public.course_sub_sections SET registration_section_id=NULL
WHERE id='c1360000-0000-4000-8000-000000000061';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000031')$sql$,'23514',NULL,'subsection name cannot replace its canonical registration FK');
UPDATE public.course_sections SET semester_id='c1360000-0000-4000-8000-000000000032',registration_group_id='c1360000-0000-4000-8000-000000000103'
WHERE id='c1360000-0000-4000-8000-000000000051';
UPDATE public.course_sub_sections SET registration_section_id='c1360000-0000-4000-8000-000000000113'
WHERE id='c1360000-0000-4000-8000-000000000061';
SELECT extensions.lives_ok($sql$SELECT pg_temp.insert_subsection_claim('c1360000-0000-4000-8000-000000000032')$sql$,'a valid S1 section can belong to another term of a reusable course');
UPDATE public.semesters SET is_active=false WHERE id='c1360000-0000-4000-8000-000000000031';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_teaching('{}')$sql$,'23514',NULL,'inactive semester cannot underwrite a teaching claim');
UPDATE public.semesters SET is_active=true WHERE id='c1360000-0000-4000-8000-000000000031';
UPDATE public.courses SET semester_id=NULL WHERE id='c1360000-0000-4000-8000-000000000041';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_teaching('{}')$sql$,'23514',NULL,'legacy semester text is not a substitute for canonical course term');
UPDATE public.courses SET semester_id='c1360000-0000-4000-8000-000000000031' WHERE id='c1360000-0000-4000-8000-000000000041';
UPDATE public.departments SET is_active=false WHERE id='c1360000-0000-4000-8000-000000000021';
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_teaching('{}')$sql$,'23514',NULL,'inactive academic ancestry invalidates new teaching evidence');
SELECT extensions.throws_ok($sql$SELECT pg_temp.insert_office('{"title_code":"LD10","scope_type":"department","scope_id":"c1360000-0000-4000-8000-000000000021"}')$sql$,'23514',NULL,'inactive department cannot support new office evidence');
SELECT extensions.throws_ok('UPDATE academic_authz.office_appointment_claims SET title_code=title_code','42501',NULL,'office evidence cannot be rewritten');
SELECT extensions.throws_ok('DELETE FROM academic_authz.teaching_assignment_claims','42501',NULL,'teaching evidence cannot be erased');
SELECT extensions.ok((SELECT bool_and(relrowsecurity AND relforcerowsecurity) FROM pg_class WHERE oid IN ('academic_authz.office_appointment_claims'::regclass,'academic_authz.teaching_assignment_claims'::regclass)),'both relationship evidence tables force RLS');
SELECT extensions.ok(NOT has_table_privilege(role_name,table_name,'SELECT,INSERT,UPDATE,DELETE'),'no implicit relationship privileges for '||role_name||' on '||table_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name)
CROSS JOIN (VALUES ('academic_authz.office_appointment_claims'),('academic_authz.teaching_assignment_claims')) relations(table_name);
SELECT extensions.ok(NOT has_function_privilege(role_name,'academic_authz.resolve_academic_term_scope(text,uuid,uuid)','EXECUTE'),'private term scope cannot be probed by '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($sql$SELECT * FROM academic_authz.resolve_academic_term_scope('course','c1360000-0000-4000-8000-000000000041','c1360000-0000-4000-8000-000000000031')$sql$,'42501',NULL,'direct client term ancestry probe is denied');
SELECT extensions.throws_ok('SELECT * FROM academic_authz.office_appointment_claims','42501',NULL,'direct client office evidence read is denied');
SELECT extensions.throws_ok('INSERT INTO academic_authz.teaching_assignment_claims DEFAULT VALUES','42501',NULL,'direct client teaching evidence injection is denied');
RESET ROLE;
GRANT USAGE ON SCHEMA academic_authz TO authenticated;
GRANT SELECT ON academic_authz.office_appointment_claims,academic_authz.teaching_assignment_claims TO authenticated;
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.office_appointment_claims),0,'RLS independently hides office evidence after accidental SELECT widening');
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.teaching_assignment_claims),0,'RLS independently hides functional evidence after accidental SELECT widening');
RESET ROLE;
SELECT extensions.is((SELECT count(*)::integer FROM academic_authz.authority_decision_requirements WHERE source_status='OPEN_REQUIRES_EXTERNAL_VERIFICATION'),21,'all external authority decisions remain unresolved');
SELECT * FROM extensions.finish();
ROLLBACK;
