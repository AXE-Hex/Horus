begin;
create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(14);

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

insert into auth.users(id,aud,role,email)
values ('98000000-0000-4000-8000-000000000003','authenticated','authenticated','sections-student-two@example.invalid');
update public.profiles set college_id='98010000-0000-4000-8000-000000000001',
  department_id='98020000-0000-4000-8000-000000000001'
where id='98000000-0000-4000-8000-000000000003';
insert into public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
values ('98040000-0000-4000-8000-000000000003','98030000-0000-4000-8000-000000000001',
  '98010000-0000-4000-8000-000000000002','Outside group',10,'98000000-0000-4000-8000-000000000001');

set local role authenticated;
select set_config('request.jwt.claim.sub','98000000-0000-4000-8000-000000000001',true);
select set_config('allocation.test_group', public.create_registration_group_with_sections(
  '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
  'Group A',90,array['A1','A2','A3'],array[35,30,25]
)::text,true);
select set_config('allocation.other_group', public.create_registration_group_with_sections(
  '98030000-0000-4000-8000-000000000001','98010000-0000-4000-8000-000000000001',
  'Group B',90,array['B1','B2','B3'],array[35,30,25]
)::text,true);

reset role;
select set_config('allocation.section_ids',array_agg(id order by name)::text,true)
from public.registration_sections where group_id=current_setting('allocation.test_group')::uuid;
insert into public.student_registrations(student_id,semester,semester_id,section_name,sub_section_name,registration_group_id,registration_section_id)
select actor, 'group-test-term','98030000-0000-4000-8000-000000000001','Group A','A1',
  current_setting('allocation.test_group')::uuid,(current_setting('allocation.section_ids')::uuid[])[1]
from unnest(array['98000000-0000-4000-8000-000000000002','98000000-0000-4000-8000-000000000003']::uuid[]) fixture(actor);

select ok(not has_function_privilege('anon',
  'public.set_registration_group_allocations(uuid,integer,integer,uuid[],integer[],integer[])','EXECUTE'),
  'Anonymous users cannot edit seats');
set local role authenticated;
select is(public.get_registration_group_allocations(current_setting('allocation.test_group')::uuid)->'sections'->0->>'capacity',
  '35','Scoped manager reads the saved capacity snapshot');
select is(public.get_registration_group_allocations('98040000-0000-4000-8000-000000000003'),null::jsonb,
  'Edit snapshot is hidden across colleges');
select throws_ok($q$
  select public.set_registration_group_allocations('98040000-0000-4000-8000-000000000003',
    90,90,current_setting('allocation.section_ids')::uuid[],array[35,30,25],array[40,28,22]);
$q$,'42501','forbidden','Manager cannot edit another college group');

select set_config('request.jwt.claim.sub','98000000-0000-4000-8000-000000000002',true);
select is(public.get_registration_group_allocations(current_setting('allocation.test_group')::uuid),null::jsonb,
  'A student cannot open the manager edit snapshot');
select throws_ok($q$
  select public.set_registration_group_allocations(current_setting('allocation.test_group')::uuid,
    90,90,current_setting('allocation.section_ids')::uuid[],array[35,30,25],array[40,28,22]);
$q$,'42501','forbidden','A student cannot change allocations');

select set_config('request.jwt.claim.sub','98000000-0000-4000-8000-000000000001',true);
select throws_ok($q$
  select public.set_registration_group_allocations(current_setting('allocation.test_group')::uuid,
    90,90,current_setting('allocation.section_ids')::uuid[],array[34,31,25],array[40,28,22]);
$q$,'P0001','conflict','Stale section snapshots cannot overwrite current allocations');
select throws_ok($q$
  select public.set_registration_group_allocations(current_setting('allocation.test_group')::uuid,
    90,90,current_setting('allocation.section_ids')::uuid[],array[35,30,25],array[40,28,21]);
$q$,'22023','validation','Allocations must add up to the group capacity');
select throws_ok($q$
  select public.set_registration_group_allocations(current_setting('allocation.test_group')::uuid,
    90,90,current_setting('allocation.section_ids')::uuid[],array[35,30,25],array[1,55,34]);
$q$,'P0001','capacity_below_occupancy','A section cannot be reduced below its two enrolled students');
select lives_ok($q$
  select public.set_registration_group_allocations(current_setting('allocation.test_group')::uuid,
    90,90,current_setting('allocation.section_ids')::uuid[],array[35,30,25],array[40,28,22]);
$q$,'Scoped manager saves an unequal split');

reset role;
select is((select array_agg(capacity order by name) from public.registration_sections
    where group_id=current_setting('allocation.test_group')::uuid),
  array[40,28,22],'Independent section capacities persist');
select is((select array_agg(capacity order by name) from public.registration_sections
    where group_id=current_setting('allocation.other_group')::uuid),
  array[35,30,25],'Separate group retains its original allocation');
select is((select e.registered_count from public.registration_capacity_events e
    where e.section_id=(current_setting('allocation.section_ids')::uuid[])[1]),
  2,'Capacity event retains the actual occupancy');
select is((select count(*) from private.registration_group_allocation_audit
    where group_id=current_setting('allocation.test_group')::uuid),
  1::bigint,'Only the successful edit is audited');

select * from finish();
rollback;
