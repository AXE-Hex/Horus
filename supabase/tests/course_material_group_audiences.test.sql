BEGIN;
CREATE EXTENSION IF NOT EXISTS pgtap WITH SCHEMA extensions;
SELECT extensions.plan(12);

SELECT set_config('test.course','c1000000-0000-4000-8000-000000000001',true);
SELECT set_config('test.term','e1000000-0000-4000-8000-000000000001',true);

INSERT INTO auth.sessions(id,user_id,created_at,updated_at)
VALUES ('dc010000-0000-4000-8000-000000000001','d0000000-0000-4000-8000-000000000005',now(),now()),
       ('dc010000-0000-4000-8000-000000000002','d0000000-0000-4000-8000-000000000008',now(),now()),
       ('dc010000-0000-4000-8000-000000000003','d0000000-0000-4000-8000-000000000009',now(),now());

INSERT INTO public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
SELECT group_id, current_setting('test.term')::uuid, professor.college_id, name, 30, professor.id
FROM public.profiles professor
CROSS JOIN (VALUES ('dc020000-0000-4000-8000-000000000001'::uuid,'Fixture Group A'),
                   ('dc020000-0000-4000-8000-000000000002'::uuid,'Fixture Group B')) groups(group_id,name)
WHERE professor.id='d0000000-0000-4000-8000-000000000004';

UPDATE public.course_sections SET name='Fixture A', registration_group_id='dc020000-0000-4000-8000-000000000001'
WHERE id='c2000000-0000-4000-8000-000000000001';
INSERT INTO public.course_sections(id,course_id,name,semester,semester_id,registration_group_id)
VALUES ('dc030000-0000-4000-8000-000000000002',current_setting('test.course')::uuid,'Fixture B','Fall 2026',
        current_setting('test.term')::uuid,'dc020000-0000-4000-8000-000000000002');

CREATE TEMP TABLE material_section_fixture ON COMMIT DROP AS
SELECT
  ('dc040000-0000-4000-8000-00000000000'||number)::uuid AS registration_section_id,
  ('dc050000-0000-4000-8000-00000000000'||number)::uuid AS course_sub_section_id,
  parent.group_id,parent.section_id,parent.label||(1+(number-1)%3) AS section_name
FROM generate_series(1,6) number
JOIN (VALUES
  (1,'A','dc020000-0000-4000-8000-000000000001'::uuid,'c2000000-0000-4000-8000-000000000001'::uuid),
  (2,'B','dc020000-0000-4000-8000-000000000002'::uuid,'dc030000-0000-4000-8000-000000000002'::uuid)
) parent(group_number,label,group_id,section_id) ON parent.group_number=1+(number-1)/3;

INSERT INTO public.registration_sections(id,group_id,name,capacity)
SELECT registration_section_id,group_id,section_name,10 FROM material_section_fixture;
INSERT INTO public.course_sub_sections(id,section_id,name,registration_section_id,max_students)
SELECT course_sub_section_id,section_id,section_name,registration_section_id,10 FROM material_section_fixture;

UPDATE public.student_registrations registration
SET registration_group_id=fixture.group_id,registration_section_id=fixture.registration_section_id
FROM material_section_fixture fixture
JOIN (VALUES ('d0000000-0000-4000-8000-000000000008'::uuid,'A3'),
             ('d0000000-0000-4000-8000-000000000009'::uuid,'B1')) member(id,section_name)
  ON member.section_name=fixture.section_name
WHERE registration.student_id=member.id AND registration.semester_id=current_setting('test.term')::uuid;

UPDATE public.student_course_registrations registration
SET course_section_id=fixture.section_id,course_sub_section_id=fixture.course_sub_section_id
FROM material_section_fixture fixture
JOIN (VALUES ('d0000000-0000-4000-8000-000000000008'::uuid,'A3'),
             ('d0000000-0000-4000-8000-000000000009'::uuid,'B1')) member(id,section_name)
  ON member.section_name=fixture.section_name
WHERE registration.student_id=member.id AND registration.course_id=current_setting('test.course')::uuid
  AND registration.semester_id=current_setting('test.term')::uuid;

SELECT extensions.is((
  SELECT count(*) FROM material_section_fixture fixture
  CROSS JOIN LATERAL academic_authz.resolve_academic_term_scope(
    'course_sub_section',fixture.course_sub_section_id,current_setting('test.term')::uuid
  ) resolved
  WHERE resolved.course_id=current_setting('test.course')::uuid
    AND resolved.registration_section_id=fixture.registration_section_id
    AND resolved.registration_group_id=fixture.group_id
),6::bigint,'Both groups have three authoritative subsection links');

SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000005","session_id":"dc010000-0000-4000-8000-000000000001"}',true);
SELECT extensions.results_eq(
  $$ SELECT label FROM public.list_course_material_audience_choices(current_setting('test.course')::uuid,'group','Fixture Group') $$,
  $$ VALUES ('Fixture Group A'::text),('Fixture Group B'::text) $$,
  'Both groups appear once for an eligible staff author');
SELECT set_config('test.group_a',public.create_course_material_folder(current_setting('test.course')::uuid,
  NULL,'Fixture A material','group','dc020000-0000-4000-8000-000000000001')::text,true);
SELECT set_config('test.group_b',public.create_course_material_folder(current_setting('test.course')::uuid,
  NULL,'Fixture B material','group','dc020000-0000-4000-8000-000000000002')::text,true);
SELECT set_config('test.group_a_child',public.create_course_material_folder(current_setting('test.course')::uuid,
  current_setting('test.group_a')::uuid,'Fixture A handouts')::text,true);

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000008","session_id":"dc010000-0000-4000-8000-000000000002"}',true);
RESET ROLE;
SELECT extensions.ok(academic_authz.has_live_student_membership('course_sub_section',
  'dc050000-0000-4000-8000-000000000003',current_setting('test.term')::uuid),
  'A3 student resolves the synthetic exact subsection');
SELECT extensions.ok(NOT academic_authz.has_live_student_membership('course_sub_section',
  'dc050000-0000-4000-8000-000000000001',current_setting('test.term')::uuid),
  'A3 student is not a member of A1');
SET LOCAL ROLE authenticated;
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.group_a')::uuid),1::bigint,'A3 sees Group A in the root listing');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,
  current_setting('test.group_a_child')::uuid)),2::bigint,'A3 sees the inherited Group A child path');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.group_b')::uuid),0::bigint,'A3 cannot see Group B in the listing');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,
  current_setting('test.group_b')::uuid)),0::bigint,'A3 cannot resolve a Group B folder link');

SELECT set_config('request.jwt.claims','{"sub":"d0000000-0000-4000-8000-000000000009","session_id":"dc010000-0000-4000-8000-000000000003"}',true);
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.group_b')::uuid),1::bigint,'B1 sees Group B in the root listing');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid)
  WHERE id=current_setting('test.group_a')::uuid),0::bigint,'B1 cannot see Group A in the listing');
SELECT extensions.is((SELECT count(*) FROM public.get_course_material_folder_path(current_setting('test.course')::uuid,
  current_setting('test.group_a_child')::uuid)),0::bigint,'B1 cannot discover Group A parent or child names');
SELECT extensions.is((SELECT count(*) FROM public.list_course_material_folders(current_setting('test.course')::uuid,
  current_setting('test.group_a')::uuid)),0::bigint,'B1 cannot list the Group A children directly');

SELECT * FROM extensions.finish();
ROLLBACK;
