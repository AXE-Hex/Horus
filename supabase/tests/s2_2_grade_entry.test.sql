BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

-- The local seed is synthetic; each test file rolls back its changes.
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_policy_scopes WHERE college_id IS NULL), 1,
  'one University-global policy scope exists');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_policy_bands), 13,
  'baseline contains all 13 numeric bands');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_policy_special_results), 2,
  'FR and ABS are stored separately from numeric bands');
SELECT extensions.is((SELECT final_exam_minimum_ratio FROM public.s2_grading_policy_versions LIMIT 1), 0.40::numeric,
  'baseline final-exam minimum ratio is 0.40');
SELECT extensions.is(
  (SELECT jsonb_object_agg(grade_code, jsonb_build_array(lower_score, upper_score, gpa_points))
   FROM public.s2_grading_policy_bands),
  '{"A+":[96,100,4],"A":[92,96,3.8],"A-":[88,92,3.6],"B+":[84,88,3.3],"B":[80,84,3],"B-":[76,80,2.7],"C+":[72,76,2.4],"C":[68,72,2],"C-":[64,68,1.7],"D+":[60,64,1.4],"D":[55,60,1],"D-":[50,55,0.7],"F":[0,50,0]}'::jsonb,
  'baseline thresholds and GPA values exactly match the approved continuous scale');
SELECT extensions.throws_ok(
  $$UPDATE public.s2_grading_policy_versions SET final_exam_minimum_ratio = 0.5$$,
  '55000', NULL, 'policy version cannot be mutated after creation');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_academic_attempts), 7,
  'seed approved enrollments receive separate S2 academic attempts');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grade_results), 0,
  'S2-1 does not fabricate published or draft result rows');

-- Exact term assignments are required for Lead/TA authority.
UPDATE public.schedules
SET professor_id = 'd0000000-0000-4000-8000-000000000004',
    teaching_assistant_id = 'd0000000-0000-4000-8000-000000000005'
WHERE id = 'e5000000-0000-4000-8000-000000000001';

INSERT INTO auth.users(id, aud, role, email, raw_user_meta_data)
VALUES ('f1000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated',
        's2-lecturer@example.invalid', '{}'::jsonb);
UPDATE public.profiles SET college_id = 'd1000000-0000-4000-8000-000000000001',
  department_id = 'd2000000-0000-4000-8000-000000000001'
WHERE id = 'f1000000-0000-4000-8000-000000000001';
DELETE FROM public.user_roles WHERE user_id = 'f1000000-0000-4000-8000-000000000001';
INSERT INTO public.user_roles(user_id, role_id)
SELECT 'f1000000-0000-4000-8000-000000000001', id
FROM public.role_definitions WHERE code = 'lecturer';

INSERT INTO public.colleges(id,code,name_en,name_ar)
VALUES ('f2000000-0000-4000-8000-000000000001','S2-OTHER','S2 Other College','كلية أخرى'),
       ('f2000000-0000-4000-8000-000000000002','S2-FALLBACK','S2 Fallback College','كلية بديلة');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar)
VALUES ('f2100000-0000-4000-8000-000000000001','f2000000-0000-4000-8000-000000000001','S2-OTHER-D','S2 Other Department','قسم آخر'),
       ('f2100000-0000-4000-8000-000000000002','f2000000-0000-4000-8000-000000000002','S2-FALLBACK-D','S2 Fallback Department','قسم بديل');
INSERT INTO public.courses(id,department_id,code,name_en,name_ar,credit_hours)
VALUES ('f2200000-0000-4000-8000-000000000001','f2100000-0000-4000-8000-000000000001','S2-OTHER-101','Other Course','مقرر آخر',3),
       ('f2200000-0000-4000-8000-000000000002','f2100000-0000-4000-8000-000000000002','S2-FALLBACK-101','Fallback Course','مقرر بديل',3);
INSERT INTO public.schedules(id,course_id,day,start_time,end_time,semester,semester_id,professor_id)
VALUES ('f2300000-0000-4000-8000-000000000001','f2200000-0000-4000-8000-000000000001','monday','14:00','15:00','Fall 2026','e1000000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000004'),
       ('f2300000-0000-4000-8000-000000000002','f2200000-0000-4000-8000-000000000002','tuesday','14:00','15:00','Fall 2026','e1000000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000004');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT set_config('s2.bands', (
  SELECT jsonb_agg(jsonb_build_object('grade_code', b.grade_code,
      'lower_score', b.lower_score, 'upper_score', b.upper_score,
      'upper_inclusive', b.upper_inclusive, 'gpa_points', b.gpa_points))::text
  FROM public.s2_grading_policy_bands b
  JOIN public.s2_grading_policy_scopes s ON s.active_version_id = b.policy_version_id
  WHERE s.college_id IS NULL), true);
SELECT set_config('s2.special', (
  SELECT jsonb_agg(jsonb_build_object('result_code', r.result_code,
      'gpa_points', r.gpa_points))::text
  FROM public.s2_grading_policy_special_results r
  JOIN public.s2_grading_policy_scopes s ON s.active_version_id = r.policy_version_id
  WHERE s.college_id IS NULL), true);
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grading_policy_version('d1000000-0000-4000-8000-000000000001',1.1,current_setting('s2.bands')::jsonb,current_setting('s2.special')::jsonb)$$,
  '22023', NULL, 'invalid final-exam ratio is rejected server-side');
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grading_policy_version('f2000000-0000-4000-8000-000000000001',0.40,current_setting('s2.bands')::jsonb,current_setting('s2.special')::jsonb)$$,
  '42501', NULL, 'manager cannot configure a different College');
SELECT set_config('s2.policy_a', public.create_s2_grading_policy_version(
  'd1000000-0000-4000-8000-000000000001', 0.50,
  current_setting('s2.bands')::jsonb, current_setting('s2.special')::jsonb)::text, true);
SELECT extensions.is((SELECT final_exam_minimum_ratio FROM public.s2_grading_policy_versions
  WHERE id = current_setting('s2.policy_a')::uuid), 0.50::numeric,
  'authorized College override is stored with its own ratio');

SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grading_context('c1000000-0000-4000-8000-000000000002','e1000000-0000-4000-8000-000000000001','f1000000-0000-4000-8000-000000000001')$$,
  '42501', NULL, 'unassigned Lecturer cannot be designated Lead');
SELECT set_config('s2.context_a', public.create_s2_grading_context(
  'c1000000-0000-4000-8000-000000000001',
  'e1000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000004')::text, true);
SELECT extensions.is(public.create_s2_grading_context(
  'c1000000-0000-4000-8000-000000000001',
  'e1000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000004'), current_setting('s2.context_a')::uuid,
  'same Course + Term resolves to one shared grading context across sections');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_contexts
  WHERE course_id = 'c1000000-0000-4000-8000-000000000001'
    AND semester_id = 'e1000000-0000-4000-8000-000000000001'), 1,
  'database uniqueness prevents a second section-specific structure');
SELECT extensions.is((SELECT policy_version_id FROM public.s2_grading_contexts
  WHERE id = current_setting('s2.context_a')::uuid), current_setting('s2.policy_a')::uuid,
  'College override wins when course-term policy is first pinned');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_contexts
  WHERE id=current_setting('s2.context_a')::uuid),0,
  'assigned TA cannot read grading context before an explicit component grant');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
RESET ROLE;
SELECT extensions.is((SELECT count(*)::int FROM public.s2_academic_attempts
  WHERE course_id='c1000000-0000-4000-8000-000000000001'
    AND grading_policy_version_id=current_setting('s2.policy_a')::uuid), 3,
  'approved attempts for the context retain its immutable policy version');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT set_config('s2.policy_a_next', public.create_s2_grading_policy_version(
  'd1000000-0000-4000-8000-000000000001', 0.55,
  current_setting('s2.bands')::jsonb, current_setting('s2.special')::jsonb)::text, true);
SELECT extensions.is((SELECT policy_version_id FROM public.s2_grading_contexts
  WHERE id=current_setting('s2.context_a')::uuid), current_setting('s2.policy_a')::uuid,
  'newer policy version does not reinterpret existing context');
SELECT extensions.is((SELECT final_exam_minimum_ratio FROM public.s2_grading_policy_versions
  WHERE id=current_setting('s2.policy_a')::uuid), 0.50::numeric,
  'historical policy version retains its original ratio');
RESET ROLE;

-- The second College receives its own override. A third College keeps the
-- University-global fallback; neither can inherit the wrong override.
UPDATE public.profiles SET college_id='f2000000-0000-4000-8000-000000000001',
  department_id='f2100000-0000-4000-8000-000000000001'
WHERE id='d0000000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT set_config('s2.policy_b', public.create_s2_grading_policy_version(
  'f2000000-0000-4000-8000-000000000001', 0.60,
  current_setting('s2.bands')::jsonb, current_setting('s2.special')::jsonb)::text, true);
RESET ROLE;
UPDATE public.profiles SET college_id='d1000000-0000-4000-8000-000000000001',
  department_id='d2000000-0000-4000-8000-000000000001'
WHERE id='d0000000-0000-4000-8000-000000000002';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000001',true);
SELECT set_config('s2.context_b', public.create_s2_grading_context(
  'f2200000-0000-4000-8000-000000000001',
  'e1000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000004')::text, true);
SELECT set_config('s2.context_c', public.create_s2_grading_context(
  'f2200000-0000-4000-8000-000000000002',
  'e1000000-0000-4000-8000-000000000001',
  'd0000000-0000-4000-8000-000000000004')::text, true);
RESET ROLE;
SELECT extensions.is((SELECT policy_version_id FROM public.s2_grading_contexts
  WHERE id=current_setting('s2.context_b')::uuid), current_setting('s2.policy_b')::uuid,
  'second College resolves its own override');
SELECT extensions.is((SELECT resolution_source FROM public.s2_grading_policy_term_pins
  WHERE college_id='f2000000-0000-4000-8000-000000000002'
    AND semester_id='e1000000-0000-4000-8000-000000000001'), 'UNIVERSITY_GLOBAL',
  'College with no override pins the University-global fallback');
SELECT extensions.is((SELECT final_exam_minimum_ratio FROM public.s2_grading_policy_versions
  WHERE id=(SELECT policy_version_id FROM public.s2_grading_contexts
    WHERE id=current_setting('s2.context_c')::uuid)), 0.40::numeric,
  'fallback keeps the canonical baseline ratio, not another College override');

-- A valid structure alone cannot submit a course and term with no roster.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT public.create_s2_grade_component(
  current_setting('s2.context_c')::uuid,'final','Final exam','Synthetic final','FINAL_EXAM',100,0);
SELECT extensions.throws_ok(
  $$SELECT public.submit_s2_grading_context(current_setting('s2.context_c')::uuid)$$,
  '23514', 'GRADING_SUBMISSION_REQUIRES_ATTEMPTS', 'an empty course-term cannot submit grades for review');
SELECT extensions.is(
  (SELECT workflow_state::text FROM public.s2_grading_contexts WHERE id=current_setting('s2.context_c')::uuid),
  'DRAFT', 'an empty submission attempt leaves the grading context editable');
RESET ROLE;
SELECT extensions.is(
  (SELECT count(*)::int FROM public.s2_grade_workflow_events WHERE context_id=current_setting('s2.context_c')::uuid),
  0, 'denied empty submission records no workflow event');

-- Component versions are internal until S2-2. Their aggregate validation is
-- already server-authoritative and uses the current structure only.
WITH created AS (
  INSERT INTO public.s2_grade_structures(context_id,version_number,created_by)
  VALUES (current_setting('s2.context_a')::uuid,1,'d0000000-0000-4000-8000-000000000004')
  RETURNING id
) SELECT set_config('s2.structure_a',id::text,true) FROM created;
WITH created AS (
  INSERT INTO public.s2_grade_components(context_id,structure_id,component_key,label_en,label_ar,
    component_kind,maximum_marks,display_order,created_by)
  VALUES (current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid,
    'coursework','Coursework','أعمال الفصل','STANDARD',60,0,'d0000000-0000-4000-8000-000000000004')
  RETURNING id
) SELECT set_config('s2.component_a',id::text,true) FROM created;
INSERT INTO public.s2_grade_components(context_id,structure_id,component_key,label_en,label_ar,
  component_kind,maximum_marks,display_order,created_by)
VALUES (current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid,
  'final','Final','النهائي','FINAL_EXAM',30,1,'d0000000-0000-4000-8000-000000000004');
SELECT extensions.throws_ok(
  $$INSERT INTO public.s2_grade_components(context_id,structure_id,component_key,label_en,label_ar,maximum_marks,display_order,created_by)
    VALUES (current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid,'bad','Bad','غير صالح',101,2,'d0000000-0000-4000-8000-000000000004')$$,
  '23514', NULL, 'individual component maximum above 100 is rejected');
SELECT extensions.throws_ok(
  $$INSERT INTO public.s2_grade_components(context_id,structure_id,component_key,label_en,label_ar,maximum_marks,display_order,created_by)
    VALUES (current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid,'zero','Zero','صفر',0,2,'d0000000-0000-4000-8000-000000000004')$$,
  '23514', NULL, 'zero component maximum is rejected');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok(
  $$SELECT public.validate_s2_grade_structure(current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid)$$,
  '23514', NULL, '90-point structure cannot become submittable');
RESET ROLE;
INSERT INTO public.s2_grade_components(context_id,structure_id,component_key,label_en,label_ar,
  maximum_marks,display_order,created_by)
VALUES (current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid,
  'participation','Participation','مشاركة',10,2,'d0000000-0000-4000-8000-000000000004');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.ok(public.validate_s2_grade_structure(
  current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid),
  'exactly 100 points validates');
RESET ROLE;
UPDATE public.s2_grade_components SET maximum_marks=65
WHERE id=current_setting('s2.component_a')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok(
  $$SELECT public.validate_s2_grade_structure(current_setting('s2.context_a')::uuid,current_setting('s2.structure_a')::uuid)$$,
  '23514', NULL, '105-point structure cannot become submittable');
RESET ROLE;
UPDATE public.s2_grade_components SET maximum_marks=60
WHERE id=current_setting('s2.component_a')::uuid;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok(
  $$SELECT public.grant_s2_ta_component(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,'d0000000-0000-4000-8000-000000000008')$$,
  '42501', NULL, 'unassigned student cannot receive a TA component grant');
SELECT set_config('s2.grant_a', public.grant_s2_ta_component(
  current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,
  'd0000000-0000-4000-8000-000000000005')::text, true);
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_contexts
  WHERE id=current_setting('s2.context_a')::uuid),1,
  'TA can read the grading context after a scoped active component grant');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok(
  $$SELECT public.grant_s2_ta_component(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,'d0000000-0000-4000-8000-000000000005')$$,
  '23505', NULL, 'duplicate active TA/component grant is rejected');
RESET ROLE;

INSERT INTO public.schedules(id,course_id,day,start_time,end_time,semester,semester_id,professor_id)
VALUES ('f2300000-0000-4000-8000-000000000003',
  'c1000000-0000-4000-8000-000000000001','friday','14:00','15:00','Fall 2026',
  'e1000000-0000-4000-8000-000000000001','f1000000-0000-4000-8000-000000000001');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000003',true);
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT extensions.ok(public.can_access_course('c1000000-0000-4000-8000-000000000001'),
  'an assigned Professor can enter the existing Course Workspace through current-term assignment');
SELECT extensions.is((SELECT count(*)::int FROM public.courses
  WHERE id='c1000000-0000-4000-8000-000000000001'),1,
  'Course Workspace course identity is visible to its scheduled Professor');
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000003',true);
SELECT public.reassign_s2_grading_context_lead(
  current_setting('s2.context_a')::uuid,'f1000000-0000-4000-8000-000000000001');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_context_lead_events
  WHERE context_id=current_setting('s2.context_a')::uuid), 2,
  'Lead creation and reassignment are both auditable');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.throws_ok(
  $$SELECT public.revoke_s2_ta_component(current_setting('s2.grant_a')::uuid)$$,
  '42501', NULL, 'former Lead loses TA-grant authority after reassignment');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT extensions.ok(public.revoke_s2_ta_component(current_setting('s2.grant_a')::uuid),
  'current explicitly assigned Lead may revoke the TA grant');
SELECT extensions.is(public.revoke_s2_ta_component(current_setting('s2.grant_a')::uuid),false,
  'repeated revocation is safe and does not create a duplicate event');
RESET ROLE;

-- Historical attempts are keyed by enrollment, not student/course. Current
-- catalog edits cannot rewrite the already stored credit/display snapshot.
UPDATE public.courses SET credit_hours=4, name_en='Changed Catalog Name'
WHERE id='c1000000-0000-4000-8000-000000000001';
SELECT extensions.is((SELECT credit_hours_snapshot FROM public.s2_academic_attempts
  WHERE enrollment_id='e2000000-0000-4000-8000-000000000001'), 3,
  'historical credit hours do not follow later catalog edits');
SELECT extensions.is((SELECT course_name_en_snapshot FROM public.s2_academic_attempts
  WHERE enrollment_id='e2000000-0000-4000-8000-000000000001'),
  'Introduction to Programming', 'historical course display value stays stable');
INSERT INTO public.enrollments(student_id,course_id,status,semester,semester_id,approved_at)
VALUES ('d0000000-0000-4000-8000-000000000008',
  'c1000000-0000-4000-8000-000000000001','approved','Spring 2026',
  'e1000000-0000-4000-8000-000000000002',now());
SELECT extensions.is((SELECT count(*)::int FROM public.s2_academic_attempts
  WHERE student_id='d0000000-0000-4000-8000-000000000008'
    AND course_id='c1000000-0000-4000-8000-000000000001'), 2,
  'retake creates another attempt without overwriting the earlier attempt');

WITH created AS (
  INSERT INTO public.s2_grade_results(attempt_id,context_id,course_id,semester_id,policy_version_id,created_by)
  SELECT a.id, current_setting('s2.context_a')::uuid, a.course_id, a.semester_id,
    a.grading_policy_version_id, 'd0000000-0000-4000-8000-000000000004'
  FROM public.s2_academic_attempts a
  WHERE a.enrollment_id='e2000000-0000-4000-8000-000000000001'
  RETURNING id
) SELECT set_config('s2.result_a',id::text,true) FROM created;
SELECT extensions.throws_ok(
  $$INSERT INTO public.s2_grade_results(attempt_id,context_id,course_id,semester_id,policy_version_id,created_by)
    SELECT a.id,current_setting('s2.context_a')::uuid,a.course_id,a.semester_id,a.grading_policy_version_id,'d0000000-0000-4000-8000-000000000004'
    FROM public.s2_academic_attempts a WHERE a.enrollment_id='e2000000-0000-4000-8000-000000000001'$$,
  '23505', NULL, 'one result foundation per approved academic attempt is enforced');
SELECT extensions.throws_ok(
  $$DELETE FROM public.s2_academic_attempts WHERE enrollment_id='e2000000-0000-4000-8000-000000000001'$$,
  '55000', NULL, 'historical attempts cannot be deleted');

-- Client table writes are closed; student, Parent and Advisor see no draft
-- attempt/result data in S2-1. A wrong-College Dean cannot see the context.
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.s2_grade_results','INSERT'),
  'authenticated clients cannot directly create result rows');
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.s2_academic_attempts','SELECT'),
  'attempt snapshots are not exposed before S2-4 publication rules');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000008',true);
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_contexts), 0,
  'student cannot read draft grading contexts');
SELECT extensions.throws_ok($$SELECT * FROM public.s2_grade_results$$,'42501',NULL,
  'student cannot read result foundation before publication');
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_policy_versions
  WHERE id=current_setting('s2.policy_b')::uuid), 0,
  'College A identity cannot read a different College policy version');
RESET ROLE;
DELETE FROM public.user_roles WHERE user_id='d0000000-0000-4000-8000-000000000010';
INSERT INTO public.user_roles(user_id,role_id)
SELECT 'd0000000-0000-4000-8000-000000000010',id
FROM public.role_definitions WHERE code='parent';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000010',true);
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_contexts),0,
  'Parent has no S2 grading-context access');
SELECT extensions.throws_ok($$SELECT * FROM public.s2_academic_attempts$$,'42501',NULL,
  'Parent has no academic-attempt access');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000002',true);
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grading_contexts
  WHERE id=current_setting('s2.context_b')::uuid),0,
  'Dean cannot read grading context in a different College');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000007',true);
SELECT extensions.throws_ok($$SELECT * FROM public.s2_academic_attempts$$,'42501',NULL,
  'Advisor has no blanket academic-attempt access before advisee policy');
RESET ROLE;


-- S2-2: server-authoritative component, mark, ABS and submit workflow.
SELECT set_config('s2.final_component', (
  SELECT id::text FROM public.s2_grade_components
  WHERE context_id=current_setting('s2.context_a')::uuid AND component_key='final'), true);
SELECT set_config('s2.participation_component', (
  SELECT id::text FROM public.s2_grade_components
  WHERE context_id=current_setting('s2.context_a')::uuid AND component_key='participation'), true);
SELECT set_config('s2.attempt_a', (
  SELECT id::text FROM public.s2_academic_attempts
  WHERE enrollment_id='e2000000-0000-4000-8000-000000000001'), true);
SELECT set_config('s2.attempt_b', (
  SELECT id::text FROM public.s2_academic_attempts
  WHERE course_id='c1000000-0000-4000-8000-000000000001'
    AND semester_id='e1000000-0000-4000-8000-000000000001'
    AND id <> current_setting('s2.attempt_a')::uuid ORDER BY id LIMIT 1), true);
SELECT set_config('s2.attempt_c', (
  SELECT id::text FROM public.s2_academic_attempts
  WHERE course_id='c1000000-0000-4000-8000-000000000001'
    AND semester_id='e1000000-0000-4000-8000-000000000001'
    AND id NOT IN (current_setting('s2.attempt_a')::uuid,current_setting('s2.attempt_b')::uuid)
  ORDER BY id LIMIT 1), true);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grade_component(current_setting('s2.context_a')::uuid,'fraction','Fraction','جزء','STANDARD',1.234,4)$$,
  '22023', NULL, 'component maximum with excess precision is rejected');
SELECT set_config('s2.extra_component', public.create_s2_grade_component(
  current_setting('s2.context_a')::uuid,'extra','Extra','إضافي','STANDARD',1,3)::text, true);
SELECT extensions.ok(current_setting('s2.extra_component')::uuid IS NOT NULL,
  'Lead can create a scoped component');
SELECT public.delete_s2_grade_component(current_setting('s2.context_a')::uuid,current_setting('s2.extra_component')::uuid);
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grade_component(current_setting('s2.context_a')::uuid,'bad-final','Bad final','نهائي خاطئ','FINAL_EXAM',1,4)$$,
  '23505', NULL, 'a context cannot acquire a second typed final-exam component');
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',12.345)))$$,
  '22023', NULL, 'student mark with excess precision is rejected without rounding');
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',-0.01)))$$,
  '23514', NULL, 'negative student mark is rejected');
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',60.01)))$$,
  '23514', NULL, 'mark above component maximum is rejected');
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_mark_batch(current_setting('s2.context_a')::uuid,jsonb_build_array(
    jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'component_id',current_setting('s2.component_a'),'mark','44.00'),
    jsonb_build_object('attempt_id','dddddddd-dddd-4ddd-8ddd-dddddddddddd','component_id',current_setting('s2.component_a'),'mark','12.00')))$$,
  '42501', NULL, 'multi-component batch rejects any out-of-context attempt');
SELECT extensions.ok(NOT EXISTS (
  SELECT 1 FROM jsonb_array_elements(public.get_s2_grading_workspace(
    current_setting('s2.context_a')::uuid)->'students') e
  WHERE e.value->>'attempt_id'=current_setting('s2.attempt_a')
    AND e.value->'marks' ? current_setting('s2.component_a')),
  'mixed-validity batch is atomic and writes no partial mark');
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',12.50)));
SELECT extensions.is((SELECT e.value->'marks'->>current_setting('s2.component_a')
  FROM jsonb_array_elements(public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'students') e
  WHERE e.value->>'attempt_id'=current_setting('s2.attempt_a'))::numeric,
  12.50::numeric, 'exact two-decimal mark is accepted');
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',null)));
SELECT extensions.ok((SELECT e.value->'marks' ? current_setting('s2.component_a')
    AND e.value->'marks'->>current_setting('s2.component_a') IS NULL
  FROM jsonb_array_elements(public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'students') e
  WHERE e.value->>'attempt_id'=current_setting('s2.attempt_a')),
  'NULL remains not-entered and is not converted to zero');
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',0.00)));
SELECT extensions.is((SELECT e.value->'marks'->>current_setting('s2.component_a')
  FROM jsonb_array_elements(public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'students') e
  WHERE e.value->>'attempt_id'=current_setting('s2.attempt_a'))::numeric,
  0::numeric, '0.00 is stored as a numeric score distinct from NULL');
RESET ROLE;
SELECT extensions.ok((SELECT count(*) >= 3 FROM public.s2_grade_mark_events
  WHERE attempt_id=current_setting('s2.attempt_a')::uuid AND component_id=current_setting('s2.component_a')::uuid),
  'mark updates keep append-only actor-attributed history');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT extensions.ok(public.validate_s2_grade_structure(
  current_setting('s2.context_a')::uuid,
  current_setting('s2.structure_a')::uuid),
  'the exact 100.00 component total remains server validated');
SELECT extensions.throws_ok(
  $$SELECT public.submit_s2_grading_context(current_setting('s2.context_a')::uuid)$$,
  '23514', NULL, 'submission rejects any required mark that remains incomplete');

-- A non-Lead assigned Professor has scoped mark entry, but no structure, ABS, or submit authority.
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000004',true);
SELECT extensions.ok((public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->>'is_professor')::boolean,
  'assigned non-Lead Professor has the existing grades.manage mark-entry capability');
SELECT extensions.is(public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',15.50))),1,
  'assigned non-Lead Professor can enter scoped marks');
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grade_component(current_setting('s2.context_a')::uuid,'not-lead','Not Lead','ليس قائدًا','STANDARD',1,5)$$,
  '42501', NULL, 'assigned non-Lead Professor cannot create structure');
SELECT extensions.throws_ok(
  $$SELECT public.record_s2_final_exam_absence(current_setting('s2.context_a')::uuid,current_setting('s2.attempt_c')::uuid,current_setting('s2.final_component')::uuid)$$,
  '42501', NULL, 'assigned non-Lead Professor cannot record ABS');
SELECT extensions.throws_ok(
  $$SELECT public.submit_s2_grading_context(current_setting('s2.context_a')::uuid)$$,
  '42501', NULL, 'assigned non-Lead Professor cannot submit');
RESET ROLE;

-- TA requires both a live teaching assignment and explicit component grant.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT set_config('s2.grant_b', public.grant_s2_ta_component(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,'d0000000-0000-4000-8000-000000000005')::text,true);
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT extensions.is(jsonb_array_length(public.get_s2_grading_workspace(
  current_setting('s2.context_a')::uuid)->'components'),1,
  'TA workspace reveals only granted component');
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',10)));
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.final_component')::uuid,jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',10)))$$,
  '42501', NULL, 'TA cannot edit a component without an explicit grant');
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grade_component(current_setting('s2.context_a')::uuid,'ta','TA','مساعد','STANDARD',1,5)$$,
  '42501', NULL, 'TA cannot change structure');
SELECT extensions.throws_ok(
  $$SELECT public.record_s2_final_exam_absence(current_setting('s2.context_a')::uuid,current_setting('s2.attempt_c')::uuid,current_setting('s2.final_component')::uuid)$$,
  '42501', NULL, 'TA cannot record ABS');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT public.revoke_s2_ta_component(current_setting('s2.grant_b')::uuid);
RESET ROLE;
SELECT extensions.is((SELECT count(*)::int FROM public.s2_ta_component_grants
  WHERE id=current_setting('s2.grant_b')::uuid AND revoked_at IS NULL),0,
  'TA component grant is recorded as revoked');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000005',true);
SELECT extensions.throws_ok(
  $$SELECT public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)$$,
  '42501', NULL, 'revoked TA grant removes workspace access');
RESET ROLE;

-- Fill every required component for every approved attempt. Missing marks remain incomplete;
-- an explicit final-exam ABS substitutes only for that final component.
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.component_a')::uuid,
  (SELECT jsonb_agg(jsonb_build_object('attempt_id',e.value->>'attempt_id','mark',60))
   FROM jsonb_array_elements(public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'students') e));
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.participation_component')::uuid,
  (SELECT jsonb_agg(jsonb_build_object('attempt_id',e.value->>'attempt_id','mark',10))
   FROM jsonb_array_elements(public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'students') e));
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,
  current_setting('s2.final_component')::uuid,
  jsonb_build_array(
    jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',21.99),
    jsonb_build_object('attempt_id',current_setting('s2.attempt_b'),'mark',22)));
SELECT public.record_s2_final_exam_absence(current_setting('s2.context_a')::uuid,
  current_setting('s2.attempt_c')::uuid,current_setting('s2.final_component')::uuid);
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.final_component')::uuid,jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_c'),'mark',0)))$$,
  '23514', NULL, 'numeric final mark conflicts with active ABS');
SELECT extensions.throws_ok(
  $$SELECT public.record_s2_final_exam_absence(current_setting('s2.context_a')::uuid,current_setting('s2.attempt_a')::uuid,current_setting('s2.final_component')::uuid)$$,
  '23514', NULL, 'active numeric final mark prevents ABS');
SELECT extensions.is((SELECT count(*)::int FROM jsonb_array_elements(
  public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'preview') p
  WHERE p.value->>'result_code'='A-'),1,'exact total 91.99 resolves to A-');
SELECT extensions.is((SELECT count(*)::int FROM jsonb_array_elements(
  public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'preview') p
  WHERE p.value->>'result_code'='A'),1,'exact total 92.00 resolves to A');
SELECT extensions.is((SELECT count(*)::int FROM jsonb_array_elements(
  public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'preview') p
  WHERE p.value->>'status'='ABS'),1,'explicit final absence produces only an ABS preview');
SELECT extensions.ok(public.clear_s2_final_exam_absence(current_setting('s2.context_a')::uuid,
  current_setting('s2.attempt_c')::uuid,current_setting('s2.final_component')::uuid),
  'Lead can clear ABS while editable');
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_c'),'mark',0)));
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.participation_component')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_c'),'mark',0)));
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.final_component')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_c'),'mark',0)));
SELECT extensions.is((SELECT count(*)::int FROM jsonb_array_elements(
  public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)->'preview') p
  WHERE p.value->>'status'='RESULT_PRECEDENCE_REQUIRED'),1,
  'unresolved S2D-06 score overlap is surfaced without choosing a precedence rule');
SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.final_component')::uuid,
  jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_c'),'mark',null)));
SELECT public.record_s2_final_exam_absence(current_setting('s2.context_a')::uuid,
  current_setting('s2.attempt_c')::uuid,current_setting('s2.final_component')::uuid);
RESET ROLE;
SELECT extensions.is((SELECT count(*)::int FROM public.s2_grade_absence_events
  WHERE context_id=current_setting('s2.context_a')::uuid AND attempt_id=current_setting('s2.attempt_c')::uuid),3,
  'ABS record and clearing audit are retained append-only');
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','f1000000-0000-4000-8000-000000000001',true);
SELECT public.submit_s2_grading_context(current_setting('s2.context_a')::uuid);
SELECT extensions.is((SELECT workflow_state::text FROM public.s2_grading_contexts
  WHERE id=current_setting('s2.context_a')::uuid),'SUBMITTED','Submit enters SUBMITTED');
SELECT extensions.ok((SELECT submitted_by='f1000000-0000-4000-8000-000000000001' AND submitted_at IS NOT NULL
  FROM public.s2_grading_contexts WHERE id=current_setting('s2.context_a')::uuid),
  'Submit actor and time are retained');
SELECT extensions.throws_ok(
  $$SELECT public.save_s2_grade_marks(current_setting('s2.context_a')::uuid,current_setting('s2.component_a')::uuid,jsonb_build_array(jsonb_build_object('attempt_id',current_setting('s2.attempt_a'),'mark',59)))$$,
  '55000', NULL, 'SUBMITTED context rejects later mark edits');
SELECT extensions.throws_ok(
  $$SELECT public.create_s2_grade_component(current_setting('s2.context_a')::uuid,'locked','Locked','مقفل','STANDARD',1,6)$$,
  '55000', NULL, 'SUBMITTED context rejects structure edits');
SELECT extensions.throws_ok(
  $$SELECT public.clear_s2_final_exam_absence(current_setting('s2.context_a')::uuid,current_setting('s2.attempt_c')::uuid,current_setting('s2.final_component')::uuid)$$,
  '55000', NULL, 'SUBMITTED context rejects clearing ABS');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000008',true);
SELECT extensions.throws_ok(
  $$SELECT public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)$$,
  '42501', NULL, 'Student cannot read DRAFT or SUBMITTED teaching workspace');
RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000010',true);
SELECT extensions.throws_ok(
  $$SELECT public.get_s2_grading_workspace(current_setting('s2.context_a')::uuid)$$,
  '42501', NULL, 'Parent cannot read teaching workspace');
RESET ROLE;
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.s2_grade_component_marks','INSERT'),
  'authenticated clients cannot directly insert grade marks');
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.s2_grade_component_marks','SELECT'),
  'authenticated clients cannot directly read draft marks outside scoped RPC');

SELECT * FROM extensions.finish();
ROLLBACK;
