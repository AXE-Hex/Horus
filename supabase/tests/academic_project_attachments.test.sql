begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(23);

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
  select set_config('project_attachment_test.project_id', public.save_academic_project(
    p_project_id => null,
    p_department_id => 'a6020000-0000-4000-8000-000000000001',
    p_semester_id => 'a6030000-0000-4000-8000-000000000001',
    p_course_id => 'a6040000-0000-4000-8000-000000000001',
    p_program_id => null, p_study_level => 2, p_project_kind => 'course',
    p_title_en => 'Course study', p_title_ar => 'مشروع المقرر', p_description => '',
    p_team_scope => 'same_college', p_min_members => 1, p_max_members => 1,
    p_requirements => '',
    p_deliverables => '[{"id":"report","title":"Report","required":true,"kind":"file","file_constraints":{"allowed_extensions":["txt"],"max_bytes":32}}]',
    p_rubric => '[{"id":"reflection","title":"Reflection","points":20}]',
    p_opens_at => now() - interval '1 day',
    p_team_deadline => now() + interval '5 days',
    p_submission_deadline => now() + interval '8 days'
  )::text, true);
$test$, 'A scoped dean creates a course project draft');
select is(public.set_academic_project_lifecycle(
  current_setting('project_attachment_test.project_id')::uuid,'publish'
), 'published', 'Project with a file requirement can be published');

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000002', true);
select set_config('project_attachment_test.team_id', public.create_academic_project_team(
  current_setting('project_attachment_test.project_id')::uuid, 'Independent attachment team'
)::text, true);
select is(public.manage_academic_project_team(
  current_setting('project_attachment_test.team_id')::uuid,'lock',null
), 'ok', 'Team is ready to submit');
select throws_ok($q$
  select public.submit_academic_project(current_setting('project_attachment_test.team_id')::uuid,'{}');
$q$, 'P0001', 'required_deliverable_missing', 'Old clients cannot submit without the required file');
select ok(not has_function_privilege('authenticated',
  'public.reserve_academic_project_attachment(uuid,uuid,text,uuid,text,text,integer,text)', 'EXECUTE'
), 'The ordinary authenticated API cannot create a verified reservation');

set local role service_role;
select throws_ok($q$
  select public.reserve_academic_project_attachment('a6000000-0000-4000-8000-000000000002',
    current_setting('project_attachment_test.team_id')::uuid, 'report',
    'a6080000-0000-4000-8000-000000000001','report.txt','text/plain',33,repeat('a',64));
$q$, '22023', 'invalid_project_attachment', 'Deliverable size limit applies at the server boundary');
select is(public.reserve_academic_project_attachment('a6000000-0000-4000-8000-000000000002',
  current_setting('project_attachment_test.team_id')::uuid, 'report',
  'a6080000-0000-4000-8000-000000000001','report.txt','text/plain',22,repeat('a',64)),
  'reserved','Authorized gateway reserves exactly one operation');

set local role authenticated;
select throws_ok($q$
  select public.submit_academic_project_with_files(current_setting('project_attachment_test.team_id')::uuid,
    '{}','{"report":"a6080000-0000-4000-8000-000000000001"}');
$q$, '22023', 'invalid_submission', 'A reserved file cannot satisfy a submission');

set local role service_role;
select lives_ok($q$
  select public.finish_academic_project_attachment('a6000000-0000-4000-8000-000000000002',
    current_setting('project_attachment_test.team_id')::uuid,'a6080000-0000-4000-8000-000000000001');
$q$, 'Authorized gateway finalizes reservation after object verification');

set local role authenticated;
select is(public.get_academic_project_attachment('a6080000-0000-4000-8000-000000000001')->>'filename',
  'report.txt', 'Uploader can read the unsubmitted file');
select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000001', true);
select is(public.get_academic_project_attachment('a6080000-0000-4000-8000-000000000001'), null::jsonb,
  'Dean cannot inspect an unsubmitted draft file');

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000002', true);
select lives_ok($q$
  select public.submit_academic_project_with_files(current_setting('project_attachment_test.team_id')::uuid,
    '{}','{"report":"a6080000-0000-4000-8000-000000000001"}');
$q$, 'A verified file satisfies the required deliverable');
select is(
  public.get_academic_project_submissions(current_setting('project_attachment_test.team_id')::uuid)->0->'attachments'->0->>'id',
  'a6080000-0000-4000-8000-000000000001', 'Submission history preserves the verified file reference');

select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000001', true);
select is(public.get_academic_project_attachment('a6080000-0000-4000-8000-000000000001')->>'filename',
  'report.txt', 'Scoped dean can read a submitted file');
select set_config('request.jwt.claim.sub', 'a6000000-0000-4000-8000-000000000004', true);
select is(public.get_academic_project_attachment('a6080000-0000-4000-8000-000000000001'), null::jsonb,
  'A student from another college cannot read the file');

set local role service_role;
select is(public.discard_academic_project_attachment('a6000000-0000-4000-8000-000000000002',
  'a6080000-0000-4000-8000-000000000001'), false, 'A file linked to history cannot be discarded');

reset role;
insert into private.academic_project_attachments
  (id,project_id,team_id,deliverable_id,owner_id,filename,mime,byte_count,sha256,state)
select candidate.id::uuid, t.project_id, t.id,'report',t.leader_id,'unused.txt',
  'text/plain',5,repeat('b',64),candidate.state
from private.academic_project_teams t cross join (values
  ('a6080000-0000-4000-8000-000000000002','discarded'),
  ('a6080000-0000-4000-8000-000000000003','ready'),
  ('a6080000-0000-4000-8000-000000000004','discarded')
) as candidate(id,state)
where t.id=current_setting('project_attachment_test.team_id')::uuid;
insert into storage.objects (bucket_id,name) values
  ('academic-project-attachments','a6080000-0000-4000-8000-000000000001'),
  ('academic-project-attachments','a6080000-0000-4000-8000-000000000002'),
  ('academic-project-attachments','a6080000-0000-4000-8000-000000000003');

select ok(not has_function_privilege('anon',
  'public.claim_discarded_project_attachment_cleanup()', 'execute'), 'Anonymous users cannot claim cleanup work');
select ok(not has_function_privilege('authenticated',
  'public.claim_discarded_project_attachment_cleanup()', 'execute'), 'Authenticated users cannot claim cleanup work');
select ok(has_function_privilege('service_role',
  'public.claim_discarded_project_attachment_cleanup()', 'execute'), 'The worker can claim its cleanup work');

set local role service_role;
select is(public.claim_discarded_project_attachment_cleanup(),
  array['a6080000-0000-4000-8000-000000000002']::uuid[],
  'Only the discarded file with a Storage object is eligible');
select is(public.claim_discarded_project_attachment_cleanup(),array[]::uuid[],
  'A second worker excludes the file while its claim is fresh');
reset role;
update private.academic_project_attachments
  set cleanup_attempted_at=statement_timestamp()-interval '2 minutes'
  where id='a6080000-0000-4000-8000-000000000002';
set local role service_role;
select is(public.claim_discarded_project_attachment_cleanup(),
  array['a6080000-0000-4000-8000-000000000002']::uuid[],
  'The file is retried after its claim expires if Storage still has it');
reset role;
select is((select count(*) from storage.objects where bucket_id='academic-project-attachments'
  and name like 'a6080000-%'),3::bigint, 'The database claim never deletes Storage metadata directly');

select * from finish();
rollback;
