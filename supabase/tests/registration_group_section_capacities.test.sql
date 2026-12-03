begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(10);

insert into auth.users(id, aud, role, email)
values
  ('98000000-0000-4000-8000-000000000001', 'authenticated', 'authenticated', 'sections-dean@example.invalid'),
  ('98000000-0000-4000-8000-000000000002', 'authenticated', 'authenticated', 'sections-student@example.invalid');
insert into public.colleges(id, code, name_en, name_ar)
values
  ('98010000-0000-4000-8000-000000000001', 'GRP-TEST-1', 'Section Test College', 'كلية الاختبار'),
  ('98010000-0000-4000-8000-000000000002', 'GRP-TEST-2', 'Other Test College', 'كلية أخرى');
insert into public.departments(id, college_id, code, name_en, name_ar)
values ('98020000-0000-4000-8000-000000000001', '98010000-0000-4000-8000-000000000001', 'GRP-D', 'Section Test Department', 'قسم الاختبار');
update public.profiles
set college_id = '98010000-0000-4000-8000-000000000001',
    department_id = '98020000-0000-4000-8000-000000000001'
where id in ('98000000-0000-4000-8000-000000000001', '98000000-0000-4000-8000-000000000002');
delete from public.user_roles where user_id in (
  '98000000-0000-4000-8000-000000000001','98000000-0000-4000-8000-000000000002'
);
insert into public.user_roles(user_id, role_id)
select fixture.id, rd.id from (values
  ('98000000-0000-4000-8000-000000000001'::uuid,'dean'),
  ('98000000-0000-4000-8000-000000000002'::uuid,'regular_student')
) fixture(id, code) join public.role_definitions rd on rd.code = fixture.code;
insert into public.semesters(id, code, name_en, name_ar, academic_year, start_date, end_date, is_current, is_active)
values ('98030000-0000-4000-8000-000000000001', 'group-test-term', 'Group Term', 'فصل الاختبار', '2026/2027', '2026-09-01', '2027-02-01', false, true);

select ok(not has_function_privilege(
  'anon', 'public.create_registration_group_with_sections(uuid,uuid,text,integer,text[],integer[])', 'EXECUTE'
), 'Anonymous clients cannot execute group creation');

set local role authenticated;
select set_config('request.jwt.claim.sub','98000000-0000-4000-8000-000000000002',true);
select throws_ok($$
  select public.create_registration_group_with_sections(
    '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
    'Student group',90,array['B1','B2'],array[35,55]
  );
$$,'42501','forbidden','Students cannot create academic groups');

select set_config('request.jwt.claim.sub','98000000-0000-4000-8000-000000000001',true);
select throws_ok($$
  select public.create_registration_group_with_sections(
    '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000002',
    'Other college group',90,array['B1','B2'],array[35,55]
  );
$$,'42501','forbidden','A dean cannot create groups outside their college');

select throws_ok($$
  select public.create_registration_group_with_sections(
    '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
    'Invalid total',90,array['B1','B2'],array[35,50]
  );
$$,'22023','validation','Allocations must add up exactly to group capacity');

select throws_ok($$
  select public.create_registration_group_with_sections(
    '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
    'Duplicate sections',90,array['B1',' b1 '],array[35,55]
  );
$$,'22023','validation','Trimmed, case-insensitive duplicate section names are rejected');

select throws_ok($$
  select public.create_registration_group_with_sections(
    '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
    'Invalid array',90,array['B1','B2'],array[90]
  );
$$,'22023','validation','Every named section requires one allocation');

select set_config('group_test.id',public.create_registration_group_with_sections(
  '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
  'B',90,array['B1','B2','B3'],array[35,30,25]
)::text,true);
select throws_ok($$
  select public.create_registration_group_with_sections(
    '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
    'B',90,array['B1','B2'],array[35,55]
  );
$$,'P0001','conflict','Repeat submission cannot create a duplicate group');

reset role;
select is(
  (select capacity from public.registration_groups where id = current_setting('group_test.id')::uuid),
  90, 'Group retains the requested total'
);
select is(
  (select array_agg(capacity order by name) from public.registration_sections where group_id = current_setting('group_test.id')::uuid),
  array[35,30,25], 'Unequal section capacities persist in the same newly created group'
);
select is(
  (select array_agg(e.capacity order by s.name)
   from public.registration_capacity_events e
   join public.registration_sections s on s.id = e.section_id
   where s.group_id = current_setting('group_test.id')::uuid),
  array[35,30,25], 'Availability notifications reflect the committed section capacities'
);
select * from finish();
rollback;
