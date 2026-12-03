begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(15);

insert into auth.users(id, aud, role, email) values
  ('a6000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', 'project-dean@example.invalid'),
  ('a6000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', 'project-student@example.invalid'),
  ('a6000000-0000-4000-8000-000000000003', 'authenticated', 'authenticated', 'project-pending@example.invalid'),
  ('a6000000-0000-4000-8000-000000000004', 'authenticated', 'authenticated', 'project-outside@example.invalid');

insert into public.colleges(id, code, name_en, name_ar) values
  ('a6010000-0000-4000-8000-000000000001', 'PROJECT-SCOPE', 'Synthetic college', 'كلية الاختبار'),
  ('a6010000-0000-4000-8000-000000000002', 'PROJECT-OTHER', 'Other synthetic college', 'كلية اختبار أخرى');
insert into public.departments(id, college_id, code, name_en, name_ar) values
  ('a6020000-0000-4000-8000-000000000001', 'a6010000-0000-4000-8000-000000000001', 'PROJECT-CS', 'Synthetic department', 'قسم الاختبار'),
  ('a6020000-0000-4000-8000-000000000002', 'a6010000-0000-4000-8000-000000000002', 'PROJECT-BIO', 'Other synthetic department', 'قسم اختبار آخر');
update public.profiles
set college_id = 'a6010000-0000-4000-8000-000000000001',
    department_id = 'a6020000-0000-4000-8000-000000000001'
where id in (
  'a6000000-0000-4000-8000-000000000001',
  'a6000000-0000-4000-8000-000000000002',
  'a6000000-0000-4000-8000-000000000003'
);
update public.profiles
set college_id = 'a6010000-0000-4000-8000-000000000002',
    department_id = 'a6020000-0000-4000-8000-000000000002'
where id = 'a6000000-0000-4000-8000-000000000004';

delete from public.user_roles where user_id = any(array[
  'a6000000-0000-4000-8000-000000000001',
  'a6000000-0000-4000-8000-000000000002',
  'a6000000-0000-4000-8000-000000000003',
  'a6000000-0000-4000-8000-000000000004'
]::uuid[]);
insert into public.user_roles(user_id, role_id)
select fixture.id, role.id
from (values
  ('a6000000-0000-4000-8000-000000000001'::uuid, 'dean'),
  ('a6000000-0000-4000-8000-000000000002'::uuid, 'regular_student'),
  ('a6000000-0000-4000-8000-000000000003'::uuid, 'regular_student'),
  ('a6000000-0000-4000-8000-000000000004'::uuid, 'regular_student')
) fixture(id, code)
join public.role_definitions role on role.code = fixture.code;

insert into public.semesters(id, code, name_en, name_ar, academic_year, start_date, end_date, is_current, is_active)
values ('a6030000-0000-4000-8000-000000000001', 'project-test-term', 'Synthetic term', 'فصل الاختبار', '2026/2027', current_date - 30, current_date + 90, false, true);
insert into public.courses(id, department_id, code, name_en, name_ar, semester_id)
values ('a6040000-0000-4000-8000-000000000001', 'a6020000-0000-4000-8000-000000000001', 'SYN-PROJECT', 'Synthetic course', 'مقرر الاختبار', 'a6030000-0000-4000-8000-000000000001');
insert into private.student_academic_year_status(student_id, academic_year, study_level, year_attempt) values
  ('a6000000-0000-4000-8000-000000000002', '2026/2027', 2, 1),
  ('a6000000-0000-4000-8000-000000000003', '2026/2027', 2, 1),
  ('a6000000-0000-4000-8000-000000000004', '2026/2027', 2, 1);
insert into public.enrollments(student_id, course_id, semester, semester_id, status) values
  ('a6000000-0000-4000-8000-000000000002', 'a6040000-0000-4000-8000-000000000001', 'project-test-term', 'a6030000-0000-4000-8000-000000000001', 'approved'),
  ('a6000000-0000-4000-8000-000000000003', 'a6040000-0000-4000-8000-000000000001', 'project-test-term', 'a6030000-0000-4000-8000-000000000001', 'pending');

set local role authenticated;
select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000001', true);
select lives_ok($test$
  select set_config('course_project_test.project_id', public.save_academic_project(
    p_project_id => null,
    p_department_id => 'a6020000-0000-4000-8000-000000000001',
    p_semester_id => 'a6030000-0000-4000-8000-000000000001',
    p_course_id => 'a6040000-0000-4000-8000-000000000001',
    p_program_id => null, p_study_level => 2, p_project_kind => 'course',
    p_title_en => 'Course study', p_title_ar => 'مشروع المقرر', p_description => '',
    p_team_scope => 'same_college', p_min_members => 1, p_max_members => 1,
    p_requirements => '',
    p_deliverables => '[{"id":"report","title":"Report","required":true,"kind":"text"}]',
    p_rubric => '[{"id":"reflection","title":"Reflection","points":20}]',
    p_opens_at => now() - interval '1 day',
    p_team_deadline => now() + interval '5 days',
    p_submission_deadline => now() + interval '8 days'
  )::text, true);
$test$, 'A scoped dean creates a course project draft');
select is(
  public.list_academic_projects('a6030000-0000-4000-8000-000000000001')->0->>'lifecycle',
  'draft', 'Dean can reopen the project draft'
);

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000002', true);
select is(
  public.list_academic_projects('a6030000-0000-4000-8000-000000000001'),
  '[]'::jsonb, 'Approved student cannot see unpublished drafts'
);
select throws_ok($test$
  select public.set_academic_project_lifecycle(current_setting('course_project_test.project_id')::uuid, 'publish');
$test$, '42501', 'forbidden', 'Student cannot publish the course project');

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000001', true);
select is(
  public.set_academic_project_lifecycle(current_setting('course_project_test.project_id')::uuid, 'publish'),
  'published', 'Scoped dean publishes the project'
);

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000003', true);
select is(public.list_academic_projects('a6030000-0000-4000-8000-000000000001'), '[]'::jsonb,
  'Pending course enrollment does not expose the project');
select throws_ok($test$
  select public.create_academic_project_team(current_setting('course_project_test.project_id')::uuid, 'Pending team');
$test$, '42501', 'forbidden', 'Pending course enrollment does not permit project membership');
select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000004', true);
select is(public.list_academic_projects('a6030000-0000-4000-8000-000000000001'), '[]'::jsonb,
  'An unrelated college cannot see the project');

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000002', true);
select is(
  public.list_academic_projects('a6030000-0000-4000-8000-000000000001')->0->>'id',
  current_setting('course_project_test.project_id'), 'Approved student can list the published project'
);
select lives_ok($test$
  select set_config('course_project_test.team_id', public.create_academic_project_team(
    current_setting('course_project_test.project_id')::uuid, 'Independent submission'
  )::text, true);
$test$, 'Approved student creates their project team');
select is(
  public.manage_academic_project_team(current_setting('course_project_test.team_id')::uuid, 'lock', null),
  'ok', 'Student locks a team meeting the project size requirement'
);
select lives_ok($test$
  select set_config('course_project_test.submission_id', public.submit_academic_project(
    current_setting('course_project_test.team_id')::uuid, '{"report":"Synthetic final report"}'
  )::text, true);
$test$, 'Student submits the required text deliverable');
select throws_ok($test$
  select public.review_academic_project_submission(current_setting('course_project_test.submission_id')::uuid,
    '{"reflection":19}', 'Unauthorized score');
$test$, '42501', 'forbidden', 'Student cannot grade the submission');

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000001', true);
select is(
  (public.review_academic_project_submission(current_setting('course_project_test.submission_id')::uuid,
    '{"reflection":19}', 'Synthetic feedback')->>'maximum')::numeric,
  20::numeric, 'Grades use the course project rubric maximum'
);
select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000002', true);
select is(
  public.get_academic_project_submissions(current_setting('course_project_test.team_id')::uuid)->0->>'feedback',
  'Synthetic feedback', 'Student reads feedback on their own submission'
);

select * from finish();
rollback;
