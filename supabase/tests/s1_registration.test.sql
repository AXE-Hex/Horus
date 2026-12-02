BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.no_plan();

INSERT INTO auth.users (id, aud, role, email, raw_user_meta_data)
SELECT ('a1000000-0000-4000-8000-' || lpad(i::text, 12, '0'))::uuid,
       'authenticated', 'authenticated', 's1-student-' || i || '@example.invalid',
       '{"full_name":"S1 Test Student"}'::jsonb
FROM generate_series(1, 11) i;
INSERT INTO auth.users (id, aud, role, email, raw_user_meta_data)
VALUES ('a1000000-0000-4000-8000-000000000020','authenticated','authenticated','s1-dean@example.invalid','{"full_name":"S1 Test Dean"}'),
       ('a1000000-0000-4000-8000-000000000021','authenticated','authenticated','s1-professor-a@example.invalid','{"full_name":"S1 Professor A"}'),
       ('a1000000-0000-4000-8000-000000000022','authenticated','authenticated','s1-professor-b@example.invalid','{"full_name":"S1 Professor B"}'),
       ('a1000000-0000-4000-8000-000000000023','authenticated','authenticated','s1-ta@example.invalid','{"full_name":"S1 Test TA"}'),
       ('a1000000-0000-4000-8000-000000000024','authenticated','authenticated','s1-hod@example.invalid','{"full_name":"S1 Test HOD"}');

INSERT INTO public.colleges(id,code,name_en,name_ar)
VALUES ('a2000000-0000-4000-8000-000000000001','S1-C','S1 College','كلية الاختبار');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar)
VALUES ('a2100000-0000-4000-8000-000000000001','a2000000-0000-4000-8000-000000000001','S1-D1','S1 Department 1','قسم ١'),
       ('a2100000-0000-4000-8000-000000000002','a2000000-0000-4000-8000-000000000001','S1-D2','S1 Department 2','قسم ٢');
INSERT INTO public.semesters(id,code,name_en,name_ar,academic_year,start_date,end_date,is_current,is_active)
VALUES ('a2200000-0000-4000-8000-000000000001','s1-fall-2026','S1 Fall','خريف س١','2026-2027','2026-09-01','2027-01-31',true,true),
       ('a2200000-0000-4000-8000-000000000002','s1-spring-2027','S1 Spring','ربيع س١','2026-2027','2027-02-01','2027-06-30',false,true);

UPDATE public.profiles SET college_id='a2000000-0000-4000-8000-000000000001',department_id='a2100000-0000-4000-8000-000000000001'
WHERE id BETWEEN 'a1000000-0000-4000-8000-000000000001'::uuid AND 'a1000000-0000-4000-8000-000000000011'::uuid;
UPDATE public.profiles SET college_id='a2000000-0000-4000-8000-000000000001',department_id='a2100000-0000-4000-8000-000000000001'
WHERE id IN ('a1000000-0000-4000-8000-000000000020','a1000000-0000-4000-8000-000000000021','a1000000-0000-4000-8000-000000000023','a1000000-0000-4000-8000-000000000024');
UPDATE public.profiles SET college_id='a2000000-0000-4000-8000-000000000001',department_id='a2100000-0000-4000-8000-000000000002'
WHERE id='a1000000-0000-4000-8000-000000000022';

DELETE FROM public.user_roles WHERE user_id BETWEEN 'a1000000-0000-4000-8000-000000000001'::uuid AND 'a1000000-0000-4000-8000-000000000024'::uuid;
INSERT INTO public.user_roles(user_id,role_id)
SELECT u.user_id,rd.id FROM (VALUES
  ('a1000000-0000-4000-8000-000000000001'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000002'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000003'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000004'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000005'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000006'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000007'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000008'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000009'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000010'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000011'::uuid,'regular_student'),
  ('a1000000-0000-4000-8000-000000000020'::uuid,'dean'),
  ('a1000000-0000-4000-8000-000000000021'::uuid,'professor'),
  ('a1000000-0000-4000-8000-000000000022'::uuid,'professor'),
  ('a1000000-0000-4000-8000-000000000023'::uuid,'teaching_assistant'),
  ('a1000000-0000-4000-8000-000000000024'::uuid,'department_head')
) u(user_id,role_code) JOIN public.role_definitions rd ON rd.code=u.role_code;

INSERT INTO public.courses(id,department_id,code,name_en,name_ar,credit_hours,professor_id,is_active)
VALUES ('a3000000-0000-4000-8000-000000000001','a2100000-0000-4000-8000-000000000001','S1-101','S1 Course 1','مقرر ١',3,'a1000000-0000-4000-8000-000000000021',true),
       ('a3000000-0000-4000-8000-000000000002','a2100000-0000-4000-8000-000000000001','S1-102','S1 Course 2','مقرر ٢',3,'a1000000-0000-4000-8000-000000000021',true),
       ('a3000000-0000-4000-8000-000000000003','a2100000-0000-4000-8000-000000000001','S1-103','S1 Course 3','مقرر ٣',3,'a1000000-0000-4000-8000-000000000021',true),
       ('a3000000-0000-4000-8000-000000000004','a2100000-0000-4000-8000-000000000001','S1-104','S1 Locked Course','مقرر مقفل',3,'a1000000-0000-4000-8000-000000000022',true),
       ('a3000000-0000-4000-8000-000000000005','a2100000-0000-4000-8000-000000000001','S1-105','S1 Prerequisite','المتطلب السابق',1,'a1000000-0000-4000-8000-000000000022',true),
       ('a3000000-0000-4000-8000-000000000006','a2100000-0000-4000-8000-000000000002','S1-201','Other Department Course','مقرر قسم آخر',3,'a1000000-0000-4000-8000-000000000022',true),
       ('a3000000-0000-4000-8000-000000000007','a2100000-0000-4000-8000-000000000001','S1-107','S1 Two Credit Course','مقرر ساعتين',2,'a1000000-0000-4000-8000-000000000021',true),
       ('a3000000-0000-4000-8000-000000000008','a2100000-0000-4000-8000-000000000001','S1-108','S1 Three Credit Course','مقرر ٣ إضافي',3,'a1000000-0000-4000-8000-000000000021',true),
       ('a3000000-0000-4000-8000-000000000009','a2100000-0000-4000-8000-000000000001','S1-109','S1 Three Credit Course','مقرر ٣ إضافي ٢',3,'a1000000-0000-4000-8000-000000000021',true);
INSERT INTO public.course_prerequisites(course_id,prerequisite_course_id,minimum_grade)
VALUES ('a3000000-0000-4000-8000-000000000004','a3000000-0000-4000-8000-000000000005',50);
INSERT INTO public.professor_details(id,department_id)
VALUES ('a1000000-0000-4000-8000-000000000021','a2100000-0000-4000-8000-000000000001'),
       ('a1000000-0000-4000-8000-000000000022','a2100000-0000-4000-8000-000000000002');
INSERT INTO public.teaching_assistants(profile_id,professor_id,course_id,is_active)
VALUES ('a1000000-0000-4000-8000-000000000023','a1000000-0000-4000-8000-000000000021','a3000000-0000-4000-8000-000000000001',true),
       ('a1000000-0000-4000-8000-000000000023','a1000000-0000-4000-8000-000000000022','a3000000-0000-4000-8000-000000000004',true);

INSERT INTO public.semester_gpa(student_id,semester,semester_id,cumulative_gpa,is_official)
SELECT ('a1000000-0000-4000-8000-'||lpad(i::text,12,'0'))::uuid,
       's1-prior','a2200000-0000-4000-8000-000000000002',gpa,true
FROM (VALUES (1,1.80),(2,1.99),(3,2.00),(4,2.20),(5,2.49),(6,2.50),
             (7,2.99),(8,3.00),(9,3.49),(10,3.50),(11,3.80)) v(i,gpa);

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000020',true);
SELECT set_config('s1.group_b', public.create_registration_group(
  'a2200000-0000-4000-8000-000000000001','a2000000-0000-4000-8000-000000000001',
  'B',90,ARRAY['B1','B2','B3'])::text, true);
SELECT extensions.is((SELECT count(*)::int FROM public.registration_groups
  WHERE id=current_setting('s1.group_b')::uuid),1,
  'dean creates a global main group using server-side scope');
SELECT extensions.is((SELECT array_agg(capacity ORDER BY name) FROM public.registration_sections WHERE group_id=current_setting('s1.group_b')::uuid), ARRAY[30,30,30], '90 seats split evenly across three sections');
SELECT set_config('s1.group_c', public.create_registration_group(
  'a2200000-0000-4000-8000-000000000001','a2000000-0000-4000-8000-000000000001',
  'C',31,ARRAY['C1','C2','C3'])::text, true);
SELECT extensions.is((SELECT array_agg(capacity ORDER BY name) FROM public.registration_sections WHERE group_id=current_setting('s1.group_c')::uuid), ARRAY[11,10,10], 'capacity remainder is distributed deterministically within one seat');
SELECT public.set_registration_priority_bands(
  'a2000000-0000-4000-8000-000000000001',
  '[{"tier":1,"min_gpa":3.50,"opens_after_seconds":0},
    {"tier":2,"min_gpa":3.00,"opens_after_seconds":600},
    {"tier":3,"min_gpa":2.50,"opens_after_seconds":1200},
    {"tier":4,"min_gpa":2.00,"opens_after_seconds":1800},
    {"tier":5,"min_gpa":0.00,"opens_after_seconds":2400}]'::jsonb);
SELECT extensions.is(public.publish_registration_priority_snapshot(
  'a2200000-0000-4000-8000-000000000001','a2000000-0000-4000-8000-000000000001'),11,
  'dean publishes server-derived GPA snapshots for eligible students');

RESET ROLE;
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000001'),5,'GPA 1.80 receives Tier 5');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000002'),5,'GPA 1.99 receives Tier 5');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000003'),4,'GPA 2.00 receives Tier 4');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000004'),4,'GPA 2.20 receives Tier 4');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000005'),4,'GPA 2.49 receives Tier 4');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000006'),3,'GPA 2.50 receives Tier 3');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000007'),3,'GPA 2.99 receives Tier 3');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000008'),2,'GPA 3.00 receives Tier 2');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000009'),2,'GPA 3.49 receives Tier 2');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000010'),1,'GPA 3.50 receives Tier 1');
SELECT extensions.is((SELECT tier::int FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000011'),1,'GPA 3.80 receives Tier 1');
SELECT extensions.is((SELECT opens_after FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000010'),
                     (SELECT opens_after FROM public.registration_priority_snapshots WHERE student_id='a1000000-0000-4000-8000-000000000011'),
                     'same-tier students receive identical opening offsets');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000020',true);
SELECT public.save_registration_window(
  'a2200000-0000-4000-8000-000000000001','a2000000-0000-4000-8000-000000000001',NULL,NULL,
  clock_timestamp()-interval '15 minutes',clock_timestamp()+interval '2 hours');

SELECT set_config('s1.section_b1',(SELECT id::text FROM public.registration_sections WHERE group_id=current_setting('s1.group_b')::uuid AND name='B1'),true);
SELECT set_config('s1.section_b2',(SELECT id::text FROM public.registration_sections WHERE group_id=current_setting('s1.group_b')::uuid AND name='B2'),true);
SELECT set_config('s1.section_c1',(SELECT id::text FROM public.registration_sections WHERE group_id=current_setting('s1.group_c')::uuid AND name='C1'),true);

SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000001','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'monday','08:00','09:00','lecture','a1000000-0000-4000-8000-000000000021','a1000000-0000-4000-8000-000000000023','Hall 1','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000002','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'monday','09:00','10:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 2','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000003','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'monday','10:00','11:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 3','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'monday','11:00','12:00','lab','a1000000-0000-4000-8000-000000000022','a1000000-0000-4000-8000-000000000023','Lab 1','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000005','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,current_setting('s1.section_c1')::uuid,'monday','08:00','09:00','lecture','a1000000-0000-4000-8000-000000000022',NULL,'Hall 8','Annex');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b2')::uuid,'tuesday','08:00','09:00','lecture','a1000000-0000-4000-8000-000000000022',NULL,'Hall 9','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000007','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'friday','08:00','09:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 6','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000008','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'friday','09:00','10:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 7','Main');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000009','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'friday','10:00','11:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 10','Main');

SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000001',true);
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000001','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'saturday','12:00','13:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 13','Main')$$,'42501','forbidden','student cannot call schedule builder RPC');
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000020',true);
SELECT extensions.is((SELECT conflicts <> '[]'::jsonb
  FROM public.preview_schedule_time_slots(
    'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',
    current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,
    'monday',60,'a1000000-0000-4000-8000-000000000022',NULL,'Unused','Elsewhere'
  ) WHERE start_time='08:00'),true,'conflicting slots are returned as unavailable');
SELECT extensions.is((SELECT conflicts = '[]'::jsonb
  FROM public.preview_schedule_time_slots(
    'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',
    current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,
    'monday',60,'a1000000-0000-4000-8000-000000000022',NULL,'Unused','Elsewhere'
  ) WHERE start_time='12:00'),true,'available non-overlapping slots remain selectable');
SELECT extensions.is((SELECT jsonb_array_length(conflicts)::int
  FROM public.preview_schedule_time_slots(
    'a3000000-0000-4000-8000-000000000001','a2200000-0000-4000-8000-000000000001',
    current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,
    'monday',60,'a1000000-0000-4000-8000-000000000021',NULL,'Hall 1','Main'
  ) WHERE start_time='08:00'),3,'slot preview reports every applicable conflict cause');
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,NULL,'monday','08:30','08:45','lecture','a1000000-0000-4000-8000-000000000022',NULL,'Remote Room','Elsewhere')$$,'P0001','schedule_conflict','overlapping main-group meeting is rejected');
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'monday','08:30','08:45','lab','a1000000-0000-4000-8000-000000000022',NULL,'Remote Room','Elsewhere')$$,'P0001','schedule_conflict','overlapping section meeting is rejected');
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,(SELECT id FROM public.registration_sections WHERE group_id=current_setting('s1.group_c')::uuid AND name='C2'),'monday','08:30','08:45','lab','a1000000-0000-4000-8000-000000000022',NULL,'Different Room','Elsewhere')$$,'P0001','schedule_conflict','professor cannot teach overlapping courses');
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,current_setting('s1.section_c1')::uuid,'monday','08:30','08:45','lab','a1000000-0000-4000-8000-000000000022','a1000000-0000-4000-8000-000000000023','Different Room','Elsewhere')$$,'P0001','schedule_conflict','teaching assistant cannot teach overlapping courses');
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,current_setting('s1.section_c1')::uuid,'monday','08:30','08:45','lab','a1000000-0000-4000-8000-000000000022',NULL,'Hall 1','Main')$$,'P0001','schedule_conflict','room cannot host overlapping meetings');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000004','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,current_setting('s1.section_c1')::uuid,'monday','09:00','09:30','tutorial','a1000000-0000-4000-8000-000000000022',NULL,'Different Room','Elsewhere');

SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000010',true);
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'priority_tier')::int,1,'student receives their stored Tier 1 status');
SELECT extensions.is((public.get_my_registration_status(
 'a2200000-0000-4000-8000-000000000001')->>'has_official_gpa')::boolean,true,
 'a sourced GPA remains reportable when calculating registration priority');
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'status'),'open','GPA 3.50+ window opens before GPA 2.00');
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.student_registrations','INSERT'),'student has no direct registration insert privilege');
SELECT extensions.ok(NOT has_table_privilege('authenticated','public.student_course_registrations','DELETE'),'student cannot use direct delete as add/drop');
SELECT extensions.throws_ok($$INSERT INTO public.student_registrations(student_id,semester,section_name,sub_section_name) VALUES (auth.uid(),'forged','B','B1')$$,'42501',NULL,'direct registration write cannot bypass confirmation RPC');
SELECT extensions.ok(NOT public.has_satisfied_course_prerequisites(auth.uid(),'a3000000-0000-4000-8000-000000000004'),'missing prerequisite is denied by server rule');
SELECT extensions.is(public.confirm_student_registration(
  'a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,
  ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003']::uuid[])->>'status','registered','eligible GPA 3.80 student confirms all courses atomically');
SELECT extensions.is((SELECT count(*)::int FROM public.student_course_registrations WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001'),3,'multi-course confirmation writes all selected courses');
SELECT extensions.is((SELECT count(DISTINCT course_section_id)::int FROM public.student_course_registrations WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001'),3,'each course maps to its own actual course-section row');
SELECT extensions.is((SELECT count(*)::int FROM public.enrollments WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001' AND status='approved'),3,'successful confirmation creates active enrollments atomically');
SELECT extensions.is((SELECT registered_count FROM public.registration_section_availability WHERE section_id=current_setting('s1.section_b1')::uuid),1,'capacity availability counts registrations without exposing student rows');
SELECT extensions.throws_ok($$SELECT public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003']::uuid[])$$,'P0001','already_registered','registration locks after successful confirmation');

SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000003',true);
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'priority_tier')::int,4,'GPA 2.00 keeps exact Tier 4 snapshot');
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'status'),'priority_not_open','lower GPA stays locked before its configured opening');
SELECT extensions.throws_ok($$SELECT public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003']::uuid[])$$,'P0001','priority_window_not_open','direct RPC call cannot bypass priority opening');
RESET ROLE;
UPDATE public.registration_priority_snapshots SET opens_after=interval '0 seconds'
WHERE semester_id='a2200000-0000-4000-8000-000000000001'
  AND student_id='a1000000-0000-4000-8000-000000000003';
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000003',true);
SELECT extensions.throws_ok($$SELECT public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000004']::uuid[])$$,'P0001','prerequisite_missing','server denies missing prerequisite without writing partial rows');
SELECT extensions.is((SELECT count(*)::int FROM public.student_registrations WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001'),0,'failed multi-course request rolls back the registration row');
SELECT extensions.is((SELECT count(*)::int FROM public.student_course_registrations WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001'),0,'failed multi-course request rolls back all course rows');
SELECT extensions.is((SELECT count(*)::int FROM public.enrollments WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001'),0,'failed multi-course request rolls back enrollment rows');

RESET ROLE;
INSERT INTO public.grades(student_id,course_id,semester,semester_id,total,is_published)
VALUES ('a1000000-0000-4000-8000-000000000003','a3000000-0000-4000-8000-000000000005','s1-prior','a2200000-0000-4000-8000-000000000002',75,true);
UPDATE public.registration_priority_snapshots SET opens_after=interval '0 seconds'
WHERE semester_id='a2200000-0000-4000-8000-000000000001'
  AND student_id='a1000000-0000-4000-8000-000000000002';
UPDATE public.semester_gpa SET cumulative_gpa=3.80
WHERE student_id='a1000000-0000-4000-8000-000000000002' AND is_official;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000002',true);
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'priority_tier')::int,5,'later grade change cannot move an active registration snapshot to a higher tier');
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'cumulative_gpa')::numeric,1.99,'registration reports the snapshotted authoritative cumulative GPA');
SELECT extensions.throws_ok($$SELECT public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000007']::uuid[])$$,'P0001','below_minimum_credits','8 credits is rejected');
SELECT extensions.throws_ok($$SELECT public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003','a3000000-0000-4000-8000-000000000008','a3000000-0000-4000-8000-000000000005']::uuid[])$$,'P0001','above_maximum_credits','GPA 1.99 cannot exceed 12 credits');
SELECT extensions.is(public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003','a3000000-0000-4000-8000-000000000008']::uuid[])->>'status','registered','GPA 1.99 may register exactly 12 credits');

SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000010',true);
SELECT extensions.is((public.get_my_registration_status('a2200000-0000-4000-8000-000000000001')->>'status'),'open','higher GPA tier remains eligible after later tiers open');

RESET ROLE;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000003',true);
SELECT extensions.throws_ok($$SELECT public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003','a3000000-0000-4000-8000-000000000004','a3000000-0000-4000-8000-000000000008','a3000000-0000-4000-8000-000000000009','a3000000-0000-4000-8000-000000000005']::uuid[])$$,'P0001','above_maximum_credits','GPA 2.00 cannot exceed 18 credits');
SELECT extensions.is(public.confirm_student_registration('a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,ARRAY['a3000000-0000-4000-8000-000000000001','a3000000-0000-4000-8000-000000000002','a3000000-0000-4000-8000-000000000003','a3000000-0000-4000-8000-000000000004','a3000000-0000-4000-8000-000000000008','a3000000-0000-4000-8000-000000000009']::uuid[])->>'status','registered','GPA 2.00 may register exactly 18 credits');

SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000024',true);
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000006','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'tuesday','08:00','09:00','lecture','a1000000-0000-4000-8000-000000000022',NULL,'Hall 5','Main')$$,'42501','forbidden','department head cannot schedule a course outside their department');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000001','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,(SELECT id FROM public.registration_sections WHERE group_id=current_setting('s1.group_c')::uuid AND name='C2'),'tuesday','10:00','11:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 11','Main');
SELECT set_config('request.jwt.claim.sub','a1000000-0000-4000-8000-000000000021',true);
SELECT extensions.throws_ok($$SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000006','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_b')::uuid,current_setting('s1.section_b1')::uuid,'tuesday','08:00','09:00','lecture','a1000000-0000-4000-8000-000000000022',NULL,'Hall 5','Main')$$,'42501','forbidden','professor cannot schedule another professor course');
SELECT public.save_schedule_slot(NULL,'a3000000-0000-4000-8000-000000000001','a2200000-0000-4000-8000-000000000001',current_setting('s1.group_c')::uuid,(SELECT id FROM public.registration_sections WHERE group_id=current_setting('s1.group_c')::uuid AND name='C2'),'thursday','12:00','13:00','lecture','a1000000-0000-4000-8000-000000000021',NULL,'Hall 12','Main');

RESET ROLE;
-- Reuse the real S1 confirmation above as the membership source. These
-- synthetic Auth sessions exercise database checks, not JWT signature parsing.
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('a1000000-0000-4000-8000-000000000101','a1000000-0000-4000-8000-000000000010',now()+interval '1 day'),
 ('a1000000-0000-4000-8000-000000000110','a1000000-0000-4000-8000-000000000001',now()+interval '1 day');
CREATE TEMP TABLE h13_confirmed_scope AS
 SELECT course_id,course_section_id,course_sub_section_id,semester_id
 FROM public.student_course_registrations
 WHERE student_id='a1000000-0000-4000-8000-000000000010'
   AND course_id='a3000000-0000-4000-8000-000000000001';
CREATE FUNCTION pg_temp.s1_h13_claims(p_user uuid,p_session uuid)
RETURNS void LANGUAGE plpgsql AS $$
BEGIN
 PERFORM set_config('request.jwt.claim.sub',p_user::text,true);
 PERFORM set_config('request.jwt.claims',jsonb_build_object('sub',p_user,'session_id',p_session)::text,true);
END;
$$;
CREATE FUNCTION pg_temp.s1_h13_own_subsection() RETURNS boolean LANGUAGE sql AS $$
 SELECT academic_authz.has_live_student_membership('course_sub_section',course_sub_section_id,semester_id)
 FROM h13_confirmed_scope;
$$;
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000010','a1000000-0000-4000-8000-000000000101');
SELECT extensions.ok((SELECT academic_authz.has_live_student_membership('course',course_id,semester_id) FROM h13_confirmed_scope),'actual S1 confirmation establishes course membership even without a course default term');
SELECT extensions.ok((SELECT academic_authz.has_live_student_membership('course_section',course_section_id,semester_id) FROM h13_confirmed_scope),'registered subsection establishes the exact parent section relationship');
SELECT extensions.ok(pg_temp.s1_h13_own_subsection(),'actual S1 confirmation establishes exact subsection membership');


-- Attendance uses two actual slots from the same course and weekday. Only the
-- slot with the learner's exact subsection assignment can include them.
SAVEPOINT s1_session_attendance;
INSERT INTO auth.sessions(id,user_id,not_after) VALUES
 ('a1000000-0000-4000-8000-000000000121','a1000000-0000-4000-8000-000000000021',now()+interval '1 day'),
 ('a1000000-0000-4000-8000-000000000122','a1000000-0000-4000-8000-000000000022',now()+interval '1 day'),
 ('a1000000-0000-4000-8000-000000000123','a1000000-0000-4000-8000-000000000023',now()+interval '1 day');
INSERT INTO public.schedules(
 id,course_id,day,start_time,end_time,schedule_type,semester,semester_id,
 course_section_id,course_sub_section_id,section_name,sub_section_name,professor_id,teaching_assistant_id)
SELECT slot.id,scope.course_id,'monday',slot.start_time,slot.start_time+interval '1 hour',
       slot.kind,'s1-fall-2026',scope.semester_id,parent.id,sub.id,parent.name,sub.name,
       'a1000000-0000-4000-8000-000000000021',slot.assistant
FROM h13_confirmed_scope scope
JOIN public.course_sections parent ON parent.id=scope.course_section_id
CROSS JOIN (VALUES
 ('a2300000-0000-4000-8000-000000000101'::uuid,time '10:00','lab',
  current_setting('s1.section_b1')::uuid,'a1000000-0000-4000-8000-000000000023'::uuid),
 ('a2300000-0000-4000-8000-000000000102'::uuid,time '12:00','tutorial',
  current_setting('s1.section_b2')::uuid,NULL::uuid),
 ('a2300000-0000-4000-8000-000000000103'::uuid,time '13:00','lecture',NULL::uuid,NULL::uuid)
) slot(id,start_time,kind,registration_section,assistant)
LEFT JOIN public.course_sub_sections sub ON sub.section_id=parent.id
 AND sub.registration_section_id=slot.registration_section;
INSERT INTO public.schedules(
 id,course_id,day,start_time,end_time,schedule_type,semester,semester_id,professor_id)
SELECT 'a2300000-0000-4000-8000-000000000104',course_id,'monday','14:00','15:00',
 'lecture','s1-fall-2026',semester_id,'a1000000-0000-4000-8000-000000000021' FROM h13_confirmed_scope;

SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000021','a1000000-0000-4000-8000-000000000121');
SELECT extensions.is((SELECT starts_at FROM academic_authz.resolve_staff_attendance_session(
  'a2300000-0000-4000-8000-000000000101','2026-11-23')),'2026-11-23 08:00:00+00'::timestamptz,
  'the exact occurrence uses the Cairo timetable time');
SELECT extensions.is((SELECT ends_at FROM academic_authz.resolve_staff_attendance_session(
  'a2300000-0000-4000-8000-000000000102','2026-11-23')),'2026-11-23 11:00:00+00'::timestamptz,
  'another slot on the same day has its own occurrence window');
SELECT extensions.ok(EXISTS (SELECT 1 FROM academic_authz.list_staff_attendance_session_roster(
  'a2300000-0000-4000-8000-000000000101','2026-11-23')
  WHERE student_id='a1000000-0000-4000-8000-000000000010'),
  'the assigned professor sees the registered learner in the exact subsection');
SELECT extensions.ok(NOT EXISTS (SELECT 1 FROM academic_authz.list_staff_attendance_session_roster(
  'a2300000-0000-4000-8000-000000000102','2026-11-23')
  WHERE student_id='a1000000-0000-4000-8000-000000000010'),
  'an approved enrollment cannot carry the learner into a sibling subsection');
SELECT extensions.ok(EXISTS (SELECT 1 FROM academic_authz.list_staff_attendance_session_roster(
  'a2300000-0000-4000-8000-000000000103','2026-11-23')
  WHERE student_id='a1000000-0000-4000-8000-000000000010'),
  'the typed parent section includes its matching subsection registrations');
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.list_staff_attendance_session_roster('a2300000-0000-4000-8000-000000000104','2026-11-23')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','a legacy slot without a typed section fails closed');
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.resolve_staff_attendance_session('a2300000-0000-4000-8000-000000000101','2026-11-24')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','a different weekday cannot identify the occurrence');
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.resolve_staff_attendance_session('a2300000-0000-4000-8000-000000000101','2027-02-08')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','a date outside the slot term fails closed');

SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000022','a1000000-0000-4000-8000-000000000122');
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.list_staff_attendance_session_roster('a2300000-0000-4000-8000-000000000101','2026-11-23')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','an unrelated professor cannot inspect an assigned roster');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000023','a1000000-0000-4000-8000-000000000123');
SELECT extensions.ok(EXISTS (SELECT 1 FROM academic_authz.list_staff_attendance_session_roster(
  'a2300000-0000-4000-8000-000000000101','2026-11-23')
  WHERE student_id='a1000000-0000-4000-8000-000000000010'),
  'the assigned TA with an active matching role sees their subsection roster');
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.list_staff_attendance_session_roster('a2300000-0000-4000-8000-000000000102','2026-11-23')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','an active TA course assignment does not authorize an unassigned slot');
SELECT extensions.results_eq($$SELECT schedule_id FROM public.list_staff_attendance_sessions(
  'a3000000-0000-4000-8000-000000000001','2026-11-16')
  WHERE schedule_id BETWEEN 'a2300000-0000-4000-8000-000000000101' AND 'a2300000-0000-4000-8000-000000000104'$$,
  $$VALUES ('a2300000-0000-4000-8000-000000000101'::uuid)$$,
  'TA session discovery only lists the assigned typed slot');
SELECT extensions.ok(EXISTS (SELECT 1 FROM public.list_staff_attendance_session_marks(
  'a2300000-0000-4000-8000-000000000101','2026-11-16')
  WHERE student_id='a1000000-0000-4000-8000-000000000010' AND status IS NULL AND revision=0),
  'an unmarked roster member has revision zero');
SELECT extensions.ok(NOT EXISTS (SELECT 1 FROM public.list_staff_attendance_session_marks(
  'a2300000-0000-4000-8000-000000000101','2026-11-16','a1000000-0000-4000-8000-000000000010')
  WHERE student_id<='a1000000-0000-4000-8000-000000000010'),
  'roster pages do not repeat the cursor identity');
-- A course assignment cannot survive a change to the TA's institutional scope.
SAVEPOINT s1_ta_college_change;
INSERT INTO public.colleges(id,code,name_en,name_ar)
VALUES ('a2000000-0000-4000-8000-000000000003','S1-H13-ATTENDANCE-OTHER',
        'Synthetic attendance college','Synthetic attendance college');
UPDATE public.profiles
SET college_id='a2000000-0000-4000-8000-000000000003', department_id=NULL
WHERE id=auth.uid();
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*) FROM public.list_staff_attendance_sessions(
  'a3000000-0000-4000-8000-000000000001','2026-11-16')),0::bigint,
  'a live TA session in another college cannot discover sessions through an existing assignment');
SELECT extensions.throws_ok($$SELECT * FROM public.list_staff_attendance_session_marks(
  'a2300000-0000-4000-8000-000000000101','2026-11-16')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','a TA in another college cannot read the previous roster');
RESET ROLE;
ROLLBACK TO s1_ta_college_change;
-- Mark two distinct sessions on the same date without touching daily records.
SELECT extensions.is((SELECT revision FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',0,'present')),1,'the assigned TA records first exact mark');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000021','a1000000-0000-4000-8000-000000000121');
SELECT extensions.is((SELECT revision FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000103','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',0,'absent')),1,'another slot persists an independent mark');
SELECT extensions.is((SELECT revision FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',1,'late')),2,'the assigned professor corrects the exact mark');
SELECT extensions.is((SELECT revision FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',2,'late')),2,'same status at the matching revision creates no extra change');
SELECT extensions.results_eq($$SELECT mark.status::text,mark.revision,mark.recorded_by
  FROM academic_authz.attendance_session_marks mark
  JOIN academic_authz.attendance_session_occurrences occurrence ON occurrence.id=mark.occurrence_id
  WHERE occurrence.occurrence_date='2026-11-16' AND mark.student_id='a1000000-0000-4000-8000-000000000010'
  ORDER BY occurrence.starts_at$$,
  $$VALUES ('late',2,'a1000000-0000-4000-8000-000000000023'::uuid),
    ('absent',1,'a1000000-0000-4000-8000-000000000021'::uuid)$$,
  'two marks have independent status and retain the original recorder');
SELECT extensions.ok(EXISTS (SELECT 1 FROM public.list_staff_attendance_session_marks(
  'a2300000-0000-4000-8000-000000000101','2026-11-16')
  WHERE student_id='a1000000-0000-4000-8000-000000000010' AND status='late' AND revision=2),
  'roster readback returns the persisted mark and revision to assigned staff');
SELECT extensions.is((SELECT count(*) FROM public.audit_logs audit
  JOIN academic_authz.attendance_session_marks mark ON mark.id=audit.record_id
  WHERE audit.table_name='attendance_session_marks'),3::bigint,'one audit receipt per committed change');
SELECT extensions.ok(EXISTS (SELECT 1 FROM public.audit_logs audit
  JOIN academic_authz.attendance_session_marks mark ON mark.id=audit.record_id
  WHERE audit.table_name='attendance_session_marks' AND audit.action='update' AND audit.performed_by=auth.uid()
    AND audit.old_data->>'status'='present' AND audit.new_data->>'status'='late'),
  'the protected correction receipt attributes the actual actor and transition');
SELECT extensions.ok(NOT EXISTS (SELECT 1 FROM public.attendance mark
  WHERE mark.student_id='a1000000-0000-4000-8000-000000000010' AND mark.date='2026-11-16'),
  'exact session writes create no legacy course-day record');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000010','a1000000-0000-4000-8000-000000000101');
SELECT extensions.results_eq($$SELECT status::text,start_time FROM public.list_my_attendance_session_marks()$$,
  $$VALUES ('absent',time '13:00'),('late',time '10:00')$$,
  'student sees both own same-day session marks in descending time order');
SELECT extensions.is((SELECT status FROM public.list_my_attendance_session_marks(
  'a3000000-0000-4000-8000-000000000001',1,1)),'late'::public.attendance_status,
  'the course filter and page preserve separate chronological marks');
SELECT extensions.is((SELECT count(*) FROM public.list_my_attendance_session_marks(
  'a3000000-0000-4000-8000-000000000002')),0::bigint,'another subject does not carry a mark from the enrolled course');
SELECT extensions.throws_ok($$SELECT * FROM public.list_my_attendance_session_marks(NULL,0,101)$$,
  '22023','ATTENDANCE_PAGE_INVALID','history page size is bounded');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000001','a1000000-0000-4000-8000-000000000110');
SELECT extensions.is((SELECT count(*) FROM public.list_my_attendance_session_marks(
  'a3000000-0000-4000-8000-000000000001')),0::bigint,'another learner never sees a marked classmate');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000021','a1000000-0000-4000-8000-000000000121');

SELECT extensions.throws_ok($$SELECT * FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',1,'excused')$$,
  'PT409','ATTENDANCE_MARK_CHANGED','a stale correction cannot replace the current revision');
SELECT extensions.throws_ok($$SELECT * FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101','2026-11-09',
  'a1000000-0000-4000-8000-000000000010',1,'excused')$$,
  'PT409','ATTENDANCE_MARK_CHANGED','a nonexistent mark cannot be changed with a positive revision');
SELECT extensions.ok(NOT EXISTS (SELECT 1 FROM academic_authz.attendance_session_occurrences occurrence
  WHERE occurrence.schedule_source_id='a2300000-0000-4000-8000-000000000101'
    AND occurrence.occurrence_date='2026-11-09'), 'a rejected write rolls back its unmarked occurrence');
SELECT extensions.throws_ok($$SELECT * FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000102','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',0,'excused')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','staff cannot mark a learner in a sibling subsection');
UPDATE public.semesters SET end_date=greatest(end_date,current_date+14)
WHERE id=(SELECT semester_id FROM h13_confirmed_scope);
SELECT extensions.throws_ok($$SELECT * FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101',date_trunc('week',current_date)::date+7,
  'a1000000-0000-4000-8000-000000000010',0,'excused')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','attendance cannot be marked before its occurrence starts');
SAVEPOINT s1_rescheduled_mark;
UPDATE public.schedules SET end_time='11:30' WHERE id='a2300000-0000-4000-8000-000000000101';
SELECT extensions.throws_ok($$SELECT * FROM public.save_staff_attendance_session_mark(
  'a2300000-0000-4000-8000-000000000101','2026-11-16',
  'a1000000-0000-4000-8000-000000000010',2,'excused')$$,
  'PT409','ATTENDANCE_SESSION_CHANGED','rescheduling cannot silently reinterpret the original marks');
SELECT extensions.throws_ok($$SELECT * FROM public.list_staff_attendance_session_marks(
  'a2300000-0000-4000-8000-000000000101','2026-11-16')$$,
  'PT409','ATTENDANCE_SESSION_CHANGED','a changed timetable does not read the original occurrence as a new roster');
ROLLBACK TO s1_rescheduled_mark;
SELECT extensions.ok(
  NOT has_table_privilege(role_name,'academic_authz.attendance_session_occurrences','SELECT,INSERT,UPDATE,DELETE')
  AND NOT has_table_privilege(role_name,'academic_authz.attendance_session_marks','SELECT,INSERT,UPDATE,DELETE'),
  'attendance storage has no direct CRUD privilege for '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
SELECT extensions.is(
  has_function_privilege(role_name,'public.save_staff_attendance_session_mark(uuid,date,uuid,integer,public.attendance_status)','EXECUTE'),
  role_name='authenticated','only authenticated callers can invoke the guarded mark RPC: '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000023','a1000000-0000-4000-8000-000000000123');

UPDATE public.enrollments SET status='withdrawn'
WHERE student_id='a1000000-0000-4000-8000-000000000010' AND course_id=(SELECT course_id FROM h13_confirmed_scope)
AND semester_id=(SELECT semester_id FROM h13_confirmed_scope);
SELECT extensions.ok(NOT EXISTS (SELECT 1 FROM academic_authz.list_staff_attendance_session_roster(
  'a2300000-0000-4000-8000-000000000101','2026-11-23')
  WHERE student_id='a1000000-0000-4000-8000-000000000010'),
  'an enrolled roster loses the student immediately after withdrawal');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000010','a1000000-0000-4000-8000-000000000101');
SELECT extensions.is((SELECT count(*) FROM public.list_my_attendance_session_marks()),2::bigint,
  'the student retains private academic history after withdrawal');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000023','a1000000-0000-4000-8000-000000000123');

UPDATE public.teaching_assistants SET is_active=false
WHERE profile_id=auth.uid() AND course_id=(SELECT course_id FROM h13_confirmed_scope);
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.list_staff_attendance_session_roster('a2300000-0000-4000-8000-000000000101','2026-11-23')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','revoking the course TA assignment defeats the old schedule');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000021','a1000000-0000-4000-8000-000000000121');
UPDATE public.user_roles SET granted_at=now()-interval '2 days',expires_at=now()-interval '1 day'
WHERE user_id=auth.uid();
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.list_staff_attendance_session_roster('a2300000-0000-4000-8000-000000000101','2026-11-23')$$,
  '42501','ATTENDANCE_SESSION_UNAVAILABLE','a schedule assignment cannot substitute for an expired role');
DELETE FROM auth.sessions WHERE id='a1000000-0000-4000-8000-000000000121';
SELECT extensions.throws_ok(
  $$SELECT * FROM academic_authz.resolve_staff_attendance_session('a2300000-0000-4000-8000-000000000101','2026-11-23')$$,
  '42501','AUTH_REQUEST_UNAVAILABLE','a revoked Auth session cannot resolve a slot');
SELECT extensions.ok(
  NOT has_function_privilege(role_name,'academic_authz.list_staff_attendance_session_roster(uuid,date)','EXECUTE')
  AND NOT has_function_privilege(role_name,'academic_authz.resolve_staff_attendance_session(uuid,date,boolean,timestamptz)','EXECUTE')
  AND NOT has_function_privilege(role_name,'academic_authz.student_matches_live_membership(uuid,text,uuid,uuid)','EXECUTE'),
  'attendance scope helpers have no direct execution for '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
ROLLBACK TO s1_session_attendance;
INSERT INTO public.colleges(id,code,name_en,name_ar)
VALUES ('a2000000-0000-4000-8000-000000000002','S1-H13-OTHER','Synthetic other college','Synthetic other college');
UPDATE public.profiles SET college_id='a2000000-0000-4000-8000-000000000002',department_id=NULL
WHERE id=auth.uid();
SELECT extensions.ok(NOT pg_temp.s1_h13_own_subsection(),'old enrollment cannot cross the current profile college');
UPDATE public.profiles SET college_id='a2000000-0000-4000-8000-000000000001',department_id='a2100000-0000-4000-8000-000000000001'
WHERE id=auth.uid();
UPDATE public.semesters SET is_active=false WHERE id=(SELECT semester_id FROM h13_confirmed_scope);
SELECT extensions.ok(NOT pg_temp.s1_h13_own_subsection(),'inactive term invalidates current membership evidence');
UPDATE public.semesters SET is_active=true WHERE id=(SELECT semester_id FROM h13_confirmed_scope);

SELECT extensions.is((
 SELECT academic_authz.has_live_student_membership('course_sub_section',s.id,t.semester_id)
 FROM h13_confirmed_scope t JOIN public.course_sub_sections s ON s.section_id=t.course_section_id
 WHERE s.registration_section_id=current_setting('s1.section_b2')::uuid
),false,'existing sibling subsection in same course is denied');
SELECT extensions.ok(NOT (SELECT academic_authz.has_live_student_membership('course_section',course_section_id,'a2200000-0000-4000-8000-000000000002') FROM h13_confirmed_scope),'a different semester cannot reuse the registration');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000001','a1000000-0000-4000-8000-000000000110');
SELECT extensions.ok(NOT pg_temp.s1_h13_own_subsection(),'another live student cannot reuse another account roster');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000010','a1000000-0000-4000-8000-000000000110');
SELECT extensions.throws_ok('SELECT pg_temp.s1_h13_own_subsection()','42501','AUTH_REQUEST_UNAVAILABLE','a switched identity cannot reuse the previous session');
SELECT pg_temp.s1_h13_claims('a1000000-0000-4000-8000-000000000010','a1000000-0000-4000-8000-000000000101');
INSERT INTO public.enrollments(student_id,course_id,status,semester,semester_id)
SELECT auth.uid(),course_id,'withdrawn','s1-conflicting-legacy-label',semester_id FROM h13_confirmed_scope;
SELECT extensions.ok(NOT pg_temp.s1_h13_own_subsection(),'conflicting canonical enrollment rows fail closed');
DELETE FROM public.enrollments WHERE student_id=auth.uid() AND semester='s1-conflicting-legacy-label';
UPDATE public.enrollments e SET status='withdrawn' FROM h13_confirmed_scope t
WHERE e.student_id=auth.uid() AND e.course_id=t.course_id AND e.semester_id=t.semester_id;
SELECT extensions.ok(NOT pg_temp.s1_h13_own_subsection(),'withdrawal defeats old roster records');
UPDATE public.enrollments e SET status='approved' FROM h13_confirmed_scope t
WHERE e.student_id=auth.uid() AND e.course_id=t.course_id AND e.semester_id=t.semester_id;
UPDATE public.student_registrations SET registration_section_id=current_setting('s1.section_b2')::uuid
WHERE student_id=auth.uid() AND semester_id='a2200000-0000-4000-8000-000000000001';
SELECT extensions.ok(NOT pg_temp.s1_h13_own_subsection(),'contradictory semester and course rosters cannot establish section membership');
SELECT extensions.ok((SELECT academic_authz.has_live_student_membership('course',course_id,semester_id) FROM h13_confirmed_scope),'independent course enrollment remains valid when section membership is unresolved');
DELETE FROM auth.sessions WHERE id='a1000000-0000-4000-8000-000000000101';
SELECT extensions.throws_ok('SELECT pg_temp.s1_h13_own_subsection()','42501','AUTH_REQUEST_UNAVAILABLE','session revocation defeats the existing database relationship');
SELECT extensions.ok(NOT has_function_privilege(role_name,'academic_authz.has_live_student_membership(text,uuid,uuid)','EXECUTE'),'no direct membership probe for '||role_name)
FROM (VALUES ('anon'),('authenticated'),('service_role')) roles(role_name);
SET LOCAL ROLE authenticated;
SELECT extensions.throws_ok($sql$SELECT academic_authz.has_live_student_membership('course','a3000000-0000-4000-8000-000000000001','a2200000-0000-4000-8000-000000000001')$sql$,'42501',NULL,'direct authenticated invocation denied');
RESET ROLE;

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','d0000000-0000-4000-8000-000000000009',true);
SELECT extensions.is((public.get_my_registration_status(
 'a2200000-0000-4000-8000-000000000001')->>'has_official_gpa')::boolean,false,
 'a student without a scoped snapshot has no official GPA to display');
RESET ROLE;

SELECT * FROM extensions.finish();
ROLLBACK;
