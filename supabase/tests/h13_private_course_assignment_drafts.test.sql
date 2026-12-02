BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

CREATE FUNCTION pg_temp.fixture_id(integer) RETURNS uuid LANGUAGE sql IMMUTABLE AS $$
  SELECT ('c1380000-0000-4000-8000-'||lpad($1::text,12,'0'))::uuid;
$$;
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 (pg_temp.fixture_id(1),'authenticated','authenticated','draft-author@example.invalid','{"full_name":"Synthetic Draft Author"}'),
 (pg_temp.fixture_id(2),'authenticated','authenticated','draft-other@example.invalid','{"full_name":"Synthetic Other Instructor"}');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 (pg_temp.fixture_id(91),pg_temp.fixture_id(1),now()+interval '1 day'),
 (pg_temp.fixture_id(92),pg_temp.fixture_id(2),now()+interval '1 day');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 (pg_temp.fixture_id(11),'H13-DRAFT-A','Synthetic College A','Synthetic College A'),
 (pg_temp.fixture_id(12),'H13-DRAFT-B','Synthetic College B','Synthetic College B');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 (pg_temp.fixture_id(21),pg_temp.fixture_id(11),'H13-DRAFT-DEPT','Synthetic Department','Synthetic Department');
UPDATE public.profiles SET college_id=pg_temp.fixture_id(11),department_id=pg_temp.fixture_id(21)
WHERE id IN (pg_temp.fixture_id(1),pg_temp.fixture_id(2));
INSERT INTO public.professor_details(id,department_id) VALUES
 (pg_temp.fixture_id(1),pg_temp.fixture_id(21)),(pg_temp.fixture_id(2),pg_temp.fixture_id(21));
INSERT INTO public.semesters(id,code,name_en,name_ar,academic_year,is_active) VALUES
 (pg_temp.fixture_id(31),'H13-DRAFT-T1','Synthetic Term 1','Synthetic Term 1','2026-2027',true),
 (pg_temp.fixture_id(32),'H13-DRAFT-T2','Synthetic Term 2','Synthetic Term 2','2026-2027',true);
INSERT INTO public.courses(id,department_id,semester_id,professor_id,code,name_en,name_ar) VALUES
 (pg_temp.fixture_id(41),pg_temp.fixture_id(21),pg_temp.fixture_id(31),pg_temp.fixture_id(1),
   'H13-DRAFT-C1','Synthetic Course 1','Synthetic Course 1'),
 (pg_temp.fixture_id(42),pg_temp.fixture_id(21),pg_temp.fixture_id(31),pg_temp.fixture_id(2),
   'H13-DRAFT-C2','Synthetic Course 2','Synthetic Course 2');
INSERT INTO public.registration_groups(id,semester_id,college_id,name,capacity,created_by) VALUES
 (pg_temp.fixture_id(71),pg_temp.fixture_id(31),pg_temp.fixture_id(11),'I',25,pg_temp.fixture_id(1)),
 (pg_temp.fixture_id(72),pg_temp.fixture_id(31),pg_temp.fixture_id(11),'II',25,pg_temp.fixture_id(1));
INSERT INTO public.registration_sections(id,group_id,name,capacity) VALUES
 (pg_temp.fixture_id(81),pg_temp.fixture_id(71),'I2',10),
 (pg_temp.fixture_id(82),pg_temp.fixture_id(72),'II2',10);
INSERT INTO public.course_sections(id,course_id,name,semester,semester_id,registration_group_id) VALUES
 (pg_temp.fixture_id(51),pg_temp.fixture_id(41),'I','Synthetic 1',pg_temp.fixture_id(31),pg_temp.fixture_id(71));
INSERT INTO public.course_sub_sections(id,section_id,name,registration_section_id) VALUES
 (pg_temp.fixture_id(61),pg_temp.fixture_id(51),'I2',pg_temp.fixture_id(81));

CREATE FUNCTION pg_temp.assume_fixture(integer,integer) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM set_config('request.jwt.claim.sub',pg_temp.fixture_id($1)::text,true);
  PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',pg_temp.fixture_id($1),'session_id',pg_temp.fixture_id($2))::text,true);
END;
$$;
CREATE FUNCTION pg_temp.save_draft(p_expected integer,p_operation integer,p_title text,p_due timestamptz DEFAULT NULL)
RETURNS integer LANGUAGE sql AS $$
 SELECT academic_authz.record_course_assignment_draft(pg_temp.fixture_id(100),'course',pg_temp.fixture_id(41),
   pg_temp.fixture_id(31), p_expected,pg_temp.fixture_id(p_operation),'save',p_title,'Synthetic instructions',p_due);
$$;
SELECT pg_temp.assume_fixture(1,91);
SELECT extensions.is(pg_temp.save_draft(0,110,'  Prepare circuits  ','2026-12-01T10:00Z'),1,'assigned lead can stage an internal exact-term draft');
SELECT extensions.is(pg_temp.save_draft(0,110,'Prepare circuits','2026-12-01T12:00+02'),1,'normalized title and equivalent due time replay one operation');
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(0,110,'Different title','2026-12-01T10:00Z')$$,
 '23505','COURSE_ASSIGNMENT_DRAFT_RETRY_CONFLICT','reusing the receipt ID with different content is rejected');
SELECT extensions.is(pg_temp.save_draft(1,111,'Prepare circuit diagrams'),2,'a matching revision can update the draft');
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(1,112,'Stale title')$$,
 '40001','COURSE_ASSIGNMENT_DRAFT_STALE','a stale save cannot replace the current version');
SELECT extensions.is((SELECT title FROM academic_authz.get_course_assignment_draft(pg_temp.fixture_id(100))),
 'Prepare circuit diagrams','the lead receives the saved title');
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(2,113,'   ')$$,
 '22023','COURSE_ASSIGNMENT_DRAFT_INVALID','blank titles are rejected without writing receipts');
SELECT extensions.throws_ok($$SELECT academic_authz.record_course_assignment_draft(pg_temp.fixture_id(100),
 'course',pg_temp.fixture_id(41),pg_temp.fixture_id(31),2,pg_temp.fixture_id(113),'publish')$$,
 '22023','COURSE_ASSIGNMENT_DRAFT_INVALID','a draft cannot be published through a prepared operation');
SELECT extensions.throws_ok($$SELECT academic_authz.record_course_assignment_draft(pg_temp.fixture_id(101),
 'course',pg_temp.fixture_id(41),pg_temp.fixture_id(32),0,pg_temp.fixture_id(114),'save','Wrong term')$$,
 '42501','COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE','the course cannot be drafted against another term');
SELECT extensions.is(academic_authz.record_course_assignment_draft(pg_temp.fixture_id(101),
 'course_sub_section',pg_temp.fixture_id(61),pg_temp.fixture_id(31),0,pg_temp.fixture_id(114),'save','Subgroup draft'),1,
 'typed subsection can be staged against its own S1 roster identity');
UPDATE public.course_sections SET registration_group_id=pg_temp.fixture_id(72) WHERE id=pg_temp.fixture_id(51);
UPDATE public.course_sub_sections SET registration_section_id=pg_temp.fixture_id(82) WHERE id=pg_temp.fixture_id(61);
SELECT extensions.is((SELECT count(*) FROM academic_authz.get_course_assignment_draft(pg_temp.fixture_id(101))),0::bigint,
 'a canonical cohort change hides the earlier draft');
SELECT extensions.throws_ok($$SELECT academic_authz.record_course_assignment_draft(pg_temp.fixture_id(101),
 'course_sub_section',pg_temp.fixture_id(61),pg_temp.fixture_id(31),1,pg_temp.fixture_id(115),'save','Silently retarget')$$,
 '42501','COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE','a previous draft cannot be rebound to a different cohort');
SELECT extensions.ok(NOT EXISTS (SELECT 1 FROM academic_authz.course_assignment_draft_events
 WHERE draft_id=pg_temp.fixture_id(101) AND operation_id=pg_temp.fixture_id(115)),
 'a rejected scope change never writes a receipt');

SELECT pg_temp.assume_fixture(2,92);
SELECT extensions.is((SELECT count(*) FROM academic_authz.get_course_assignment_draft(pg_temp.fixture_id(100))),0::bigint,
 'another lead in the same college cannot read the draft');
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(2,116,'Another lead edit')$$,
 '42501','COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE','ownership of a different course cannot authorize writing');
UPDATE public.courses SET professor_id=pg_temp.fixture_id(2) WHERE id=pg_temp.fixture_id(41);
SELECT extensions.is((SELECT count(*) FROM academic_authz.get_course_assignment_draft(pg_temp.fixture_id(100))),0::bigint,
 'a successor does not inherit private draft content');
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(2,116,'Successor edit')$$,
 '42501','COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE','a successor does not inherit private draft write access');
SELECT pg_temp.assume_fixture(1,91);
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(2,116,'Stale assignment')$$,
 '42501','COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE','the author loses access after a lead handover');
UPDATE public.courses SET professor_id=pg_temp.fixture_id(1) WHERE id=pg_temp.fixture_id(41);
UPDATE public.profiles SET college_id=pg_temp.fixture_id(12),department_id=NULL WHERE id=pg_temp.fixture_id(1);
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(2,116,'Cross college')$$,
 '42501','COURSE_ASSIGNMENT_DRAFT_UNAVAILABLE','the old course linkage cannot survive a change in the author college');
UPDATE public.profiles SET college_id=pg_temp.fixture_id(11),department_id=pg_temp.fixture_id(21) WHERE id=pg_temp.fixture_id(1);
SELECT extensions.is(academic_authz.record_course_assignment_draft(pg_temp.fixture_id(100),
 'course',pg_temp.fixture_id(41),pg_temp.fixture_id(31),2,pg_temp.fixture_id(116),'discard'),3,
 'discard writes an immutable receipt');
SELECT extensions.ok(EXISTS (SELECT 1 FROM academic_authz.get_course_assignment_draft(pg_temp.fixture_id(100))
 WHERE state='discarded' AND title IS NULL AND instructions IS NULL AND due_at IS NULL),
 'discard removes the stored content and date');
SELECT extensions.throws_ok($$SELECT pg_temp.save_draft(3,117,'Restore')$$,
 '40001','COURSE_ASSIGNMENT_DRAFT_STALE','discarded drafts cannot be reopened');
SELECT extensions.results_eq($$SELECT revision, action FROM academic_authz.course_assignment_draft_events
 WHERE draft_id=pg_temp.fixture_id(100) ORDER BY revision$$,$$VALUES (1,'save'),(2,'save'),(3,'discard')$$,
 'successful mutations retain one receipt each');
SELECT extensions.throws_ok($$DELETE FROM academic_authz.course_assignment_draft_events WHERE draft_id=pg_temp.fixture_id(100)$$,
 '42501','Authority provenance is immutable; record a new decision.','receipts are immutable through standard database writes');
DELETE FROM auth.sessions WHERE id=pg_temp.fixture_id(91);
SELECT extensions.throws_ok($$SELECT * FROM academic_authz.get_course_assignment_draft(pg_temp.fixture_id(100))$$,
 '42501','AUTH_REQUEST_UNAVAILABLE','a revoked session cannot read a previously owned draft');
SELECT extensions.ok(NOT has_schema_privilege(role_name,'academic_authz','USAGE')
 AND NOT has_table_privilege(role_name,'academic_authz.course_assignment_drafts','SELECT,INSERT,UPDATE,DELETE')
 AND NOT has_table_privilege(role_name,'academic_authz.course_assignment_draft_events','SELECT,INSERT,UPDATE,DELETE')
 AND NOT has_function_privilege(role_name,'academic_authz.get_course_assignment_draft(uuid)','EXECUTE')
 AND NOT has_function_privilege(role_name,'academic_authz.record_course_assignment_draft(uuid,text,uuid,uuid,integer,uuid,text,text,text,timestamptz)','EXECUTE'),
 'no private assignment schema, row, or RPC access for '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
SELECT * FROM extensions.finish();
ROLLBACK;
