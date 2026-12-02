BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES
 ('c1400000-0000-4000-8000-000000000001','authenticated','authenticated','preflight-lead@example.invalid','{"role":"rector"}'),
 ('c1400000-0000-4000-8000-000000000002','authenticated','authenticated','preflight-outsider@example.invalid','{"authority_verified":true}');
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('c1400000-0000-4000-8000-000000000011','c1400000-0000-4000-8000-000000000001',now()+interval '1 day'),
 ('c1400000-0000-4000-8000-000000000012','c1400000-0000-4000-8000-000000000002',now()+interval '1 day');
INSERT INTO public.colleges(id,code,name_en,name_ar) VALUES
 ('c1400000-0000-4000-8000-000000000021','H13-PREFLIGHT-C1','Synthetic College A','Synthetic College A'),
 ('c1400000-0000-4000-8000-000000000022','H13-PREFLIGHT-C2','Synthetic College B','Synthetic College B');
UPDATE public.profiles SET college_id='c1400000-0000-4000-8000-000000000021'
 WHERE id='c1400000-0000-4000-8000-000000000001';
UPDATE public.profiles SET college_id='c1400000-0000-4000-8000-000000000022'
 WHERE id='c1400000-0000-4000-8000-000000000002';
INSERT INTO public.user_roles(user_id,role_id)
 SELECT 'c1400000-0000-4000-8000-000000000001',id FROM public.role_definitions WHERE code='professor'
 ON CONFLICT DO NOTHING;
INSERT INTO public.departments(id,college_id,code,name_en,name_ar) VALUES
 ('c1400000-0000-4000-8000-000000000031','c1400000-0000-4000-8000-000000000021','H13-PREFLIGHT-D1',
 'Synthetic Department','Synthetic Department');
INSERT INTO public.professor_details(id,department_id) VALUES
 ('c1400000-0000-4000-8000-000000000001','c1400000-0000-4000-8000-000000000031');
INSERT INTO public.semesters(id,code,name_en,name_ar,academic_year,is_active) VALUES
 ('c1400000-0000-4000-8000-000000000041','H13-PREFLIGHT-T1','Synthetic Term 1','Synthetic Term 1','2026-2027',true),
 ('c1400000-0000-4000-8000-000000000042','H13-PREFLIGHT-T2','Synthetic Term 2','Synthetic Term 2','2026-2027',true);
INSERT INTO public.courses(id,department_id,semester_id,professor_id,code,name_en,name_ar) VALUES
 ('c1400000-0000-4000-8000-000000000051','c1400000-0000-4000-8000-000000000031',
 'c1400000-0000-4000-8000-000000000041','c1400000-0000-4000-8000-000000000001','H13-PREFLIGHT-COURSE',
 'Synthetic Course','Synthetic Course');
INSERT INTO public.course_sections(id,course_id,name,semester,semester_id) VALUES
 ('c1400000-0000-4000-8000-000000000061','c1400000-0000-4000-8000-000000000051','I','Legacy Section',
 'c1400000-0000-4000-8000-000000000041');
CREATE FUNCTION pg_temp.preflight_actor(p_actor text,p_session text) RETURNS void LANGUAGE plpgsql AS $$
BEGIN
  PERFORM set_config('request.jwt.claim.sub',p_actor,true);
  PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',p_actor,'session_id',p_session,
    'user_metadata',jsonb_build_object('role','rector','authority_verified',true))::text,true);
END;
$$;
CREATE FUNCTION pg_temp.course_preflight(p_key text DEFAULT 'assignments.create',
  p_term uuid DEFAULT 'c1400000-0000-4000-8000-000000000041') RETURNS text LANGUAGE sql AS $$
  SELECT reason_code FROM academic_authz.preflight_candidate_academic_access(p_key,'course',
    'c1400000-0000-4000-8000-000000000051',p_term);
$$;
SELECT pg_temp.preflight_actor('','');
SELECT extensions.is(pg_temp.course_preflight(),'DENY_UNAUTHENTICATED','anonymous requests cannot resolve scope');
SELECT pg_temp.preflight_actor('c1400000-0000-4000-8000-000000000001','c1400000-0000-4000-8000-000000000011');
SELECT extensions.ok(public.can_teach_course('c1400000-0000-4000-8000-000000000051'),
  'the local fixture has a real existing course lead capability');
SELECT extensions.is(pg_temp.course_preflight(),'DENY_RESOURCE_SCOPE',
  'even a verified course lead needs an explicit current tenant binding');
INSERT INTO academic_authz.tenants(id,code,name,is_active) VALUES
 ('c1400000-0000-4000-8000-000000000101','preflight_tenant','Synthetic Preflight Tenant',true),
 ('c1400000-0000-4000-8000-000000000102','preflight_other_tenant','Synthetic Other Tenant',true);
SELECT academic_authz.record_tenant_college_version(
 'c1400000-0000-4000-8000-000000000021','c1400000-0000-4000-8000-000000000101',0,
 'c1400000-0000-4000-8000-000000000111',true,now()-interval '1 hour',now()+interval '1 hour');
SELECT academic_authz.record_tenant_college_version(
 'c1400000-0000-4000-8000-000000000022','c1400000-0000-4000-8000-000000000102',0,
 'c1400000-0000-4000-8000-000000000112',true,now()-interval '1 hour',now()+interval '1 hour');
SELECT extensions.results_eq($$SELECT * FROM academic_authz.preflight_candidate_academic_access(
 'assignments.create','course','c1400000-0000-4000-8000-000000000051','c1400000-0000-4000-8000-000000000041')$$,
 $$VALUES (false,'DENY_POLICY_INACTIVE')$$,'legacy teaching access and editable metadata cannot activate the H13 assignment policy');
SELECT extensions.is(pg_temp.course_preflight('not-a-known-permission'),'DENY_UNKNOWN_ACTION','unrecognized actions are denied');
SELECT extensions.is(pg_temp.course_preflight('assignments.create',NULL),'DENY_RESOURCE_SCOPE','a course requires explicit term scope');
SELECT extensions.is(pg_temp.course_preflight('assignments.create','c1400000-0000-4000-8000-000000000042'),
 'DENY_RESOURCE_SCOPE','a different active term cannot resolve the same course');
SELECT extensions.is((SELECT reason_code FROM academic_authz.preflight_candidate_academic_access('assignments.create',
 'course_section','c1400000-0000-4000-8000-000000000061','c1400000-0000-4000-8000-000000000041')),
 'DENY_RESOURCE_SCOPE','a legacy section label cannot replace a canonical registration group');
INSERT INTO public.registration_groups(id,semester_id,college_id,name,capacity,created_by) VALUES
 ('c1400000-0000-4000-8000-000000000071','c1400000-0000-4000-8000-000000000041',
  'c1400000-0000-4000-8000-000000000021','I',25,'c1400000-0000-4000-8000-000000000001');
INSERT INTO public.registration_sections(id,group_id,name,capacity) VALUES
 ('c1400000-0000-4000-8000-000000000081','c1400000-0000-4000-8000-000000000071','I2',10);
UPDATE public.course_sections SET registration_group_id='c1400000-0000-4000-8000-000000000071'
WHERE id='c1400000-0000-4000-8000-000000000061';
INSERT INTO public.course_sub_sections(id,section_id,name,registration_section_id) VALUES
 ('c1400000-0000-4000-8000-000000000091','c1400000-0000-4000-8000-000000000061','I2',
 'c1400000-0000-4000-8000-000000000081');
SELECT extensions.is((SELECT reason_code FROM academic_authz.preflight_candidate_academic_access('assignments.create',
 'course_section','c1400000-0000-4000-8000-000000000061','c1400000-0000-4000-8000-000000000041')),
 'DENY_POLICY_INACTIVE','canonical section reaches the inactive-policy check');
SELECT extensions.is((SELECT reason_code FROM academic_authz.preflight_candidate_academic_access('assignments.create',
 'course_sub_section','c1400000-0000-4000-8000-000000000091','c1400000-0000-4000-8000-000000000041')),
 'DENY_POLICY_INACTIVE','canonical subsection reaches the inactive-policy check');
UPDATE public.course_sub_sections SET registration_section_id=NULL
WHERE id='c1400000-0000-4000-8000-000000000091';
SELECT extensions.is((SELECT reason_code FROM academic_authz.preflight_candidate_academic_access('assignments.create',
 'course_sub_section','c1400000-0000-4000-8000-000000000091','c1400000-0000-4000-8000-000000000041')),
 'DENY_RESOURCE_SCOPE','a removed subgroup relationship fails before policy evaluation');
SELECT extensions.is((SELECT reason_code FROM academic_authz.preflight_candidate_academic_access('governance.policy.view',
 'college','c1400000-0000-4000-8000-000000000021')),'DENY_POLICY_INACTIVE',
 'a correct college still cannot activate an unverified governance policy');
SELECT extensions.is((SELECT reason_code FROM academic_authz.preflight_candidate_academic_access('governance.policy.view',
 'program','c1400000-0000-4000-8000-000000000021')),'DENY_RESOURCE_SCOPE',
 'unsupported resource types cannot inherit a college scope');
SELECT extensions.is((SELECT count(*) FROM academic_authz.permission_catalog policy
 CROSS JOIN LATERAL academic_authz.preflight_candidate_academic_access(policy.permission_key,'course',
   'c1400000-0000-4000-8000-000000000051','c1400000-0000-4000-8000-000000000041') decision
 WHERE NOT decision.allowed AND decision.reason_code='DENY_POLICY_INACTIVE'),443::bigint,
 'every imported H13 action remains denied');

SELECT pg_temp.preflight_actor('c1400000-0000-4000-8000-000000000002','c1400000-0000-4000-8000-000000000012');
SELECT extensions.is(pg_temp.course_preflight(),'DENY_RESOURCE_SCOPE','another college cannot evaluate the internal course policy');
SELECT extensions.is(pg_temp.course_preflight('not-a-known-permission'),'DENY_RESOURCE_SCOPE',
 'foreign context cannot reveal whether a permission key exists');
SELECT pg_temp.preflight_actor('c1400000-0000-4000-8000-000000000001','c1400000-0000-4000-8000-000000000012');
SELECT extensions.is(pg_temp.course_preflight(),'DENY_UNAUTHENTICATED','mismatched account and session are denied');
SELECT pg_temp.preflight_actor('c1400000-0000-4000-8000-000000000001','c1400000-0000-4000-8000-000000000011');
UPDATE academic_authz.tenants SET is_active=false
WHERE id='c1400000-0000-4000-8000-000000000101';
SELECT extensions.is(pg_temp.course_preflight(),'DENY_RESOURCE_SCOPE',
 'an inactive tenant denies scope even if the binding would otherwise be valid');
UPDATE academic_authz.tenants SET is_active=true
WHERE id='c1400000-0000-4000-8000-000000000101';
SELECT academic_authz.record_tenant_college_version(
 'c1400000-0000-4000-8000-000000000021','c1400000-0000-4000-8000-000000000101',1,
 'c1400000-0000-4000-8000-000000000113',false,now()-interval '1 minute',NULL);
SELECT extensions.is(pg_temp.course_preflight(),'DENY_RESOURCE_SCOPE',
 'a disabled current binding must never fall back to its previous active revision');
SELECT extensions.ok(public.can_teach_course('c1400000-0000-4000-8000-000000000051'),
 'the private preflight does not mutate existing teaching authority');
UPDATE auth.users SET banned_until=now()+interval '1 hour' WHERE id='c1400000-0000-4000-8000-000000000001';
SELECT extensions.is(pg_temp.course_preflight(),'DENY_UNAUTHENTICATED','a banned account fails even with a retained session');
SELECT extensions.ok(NOT has_function_privilege(role_name,
 'academic_authz.preflight_candidate_academic_access(text,text,uuid,uuid)','EXECUTE'),
 'no direct evaluator execution for '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
SELECT * FROM extensions.finish();
ROLLBACK;
