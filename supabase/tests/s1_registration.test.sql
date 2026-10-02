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
SELECT * FROM extensions.finish();
ROLLBACK;
