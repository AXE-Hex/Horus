begin;
create extension if not exists pgtap with schema extensions;
select extensions.plan(20);

insert into auth.users(id,aud,role,email)
values ('a8000000-0000-4000-8000-000000000001','authenticated','authenticated','diagnostics-dean@example.invalid');
insert into public.colleges(id,code,name_en,name_ar)
values ('a8010000-0000-4000-8000-000000000001','DIAG-C','Diagnostic College','كلية الاختبار');
insert into public.departments(id,college_id,code,name_en,name_ar)
values ('a8020000-0000-4000-8000-000000000001','a8010000-0000-4000-8000-000000000001','DIAG-D','Diagnostic Department','قسم الاختبار');
insert into public.semesters(id,code,name_en,name_ar,academic_year,start_date,end_date,is_current,is_active)
values ('a8030000-0000-4000-8000-000000000001','diagnostic-term','Diagnostic Term','فصل الاختبار','2026/2027',current_date-30,current_date+90,false,true);
insert into public.courses(id,department_id,code,name_en,name_ar)
select ('a8040000-0000-4000-8000-00000000000'||n)::uuid,
  'a8020000-0000-4000-8000-000000000001','DIAG-'||n,'Diagnostic Course '||n,'مقرر الاختبار'
from generate_series(1,3) n;
insert into public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
select ('a8050000-0000-4000-8000-00000000000'||n)::uuid,
  'a8030000-0000-4000-8000-000000000001','a8010000-0000-4000-8000-000000000001',
  'Diagnostic Group '||n,30,'a8000000-0000-4000-8000-000000000001'
from generate_series(1,2) n;
insert into public.registration_sections(id,group_id,name,capacity)
select ('a8060000-0000-4000-8000-00000000000'||n)::uuid,
  'a8050000-0000-4000-8000-000000000001','Diagnostic Section '||n,15
from generate_series(1,2) n;

create function pg_temp.diagnostic_issues() returns jsonb
language sql stable as $$
  select private.s1_registration_timetable_issues(
    'a8030000-0000-4000-8000-000000000001',
    'a8050000-0000-4000-8000-000000000001',
    'a8060000-0000-4000-8000-000000000001',
    array['a8040000-0000-4000-8000-000000000001','a8040000-0000-4000-8000-000000000002']::uuid[]
  )
$$;

-- Model the optional hosted linkage without changing persisted test schema.
alter table public.schedules add column if not exists shared_lecture_id uuid;
insert into public.schedules(id,course_id,semester_id,semester,day,start_time,end_time,
    registration_group_id,registration_section_id)
select ('a8070000-0000-4000-8000-00000000000'||n)::uuid,
  ('a8040000-0000-4000-8000-00000000000'||course)::uuid,
  'a8030000-0000-4000-8000-000000000001', 'diagnostic-term','monday',starts,ends,
  ('a8050000-0000-4000-8000-00000000000'||group_number)::uuid,
  case when section_number is not null then ('a8060000-0000-4000-8000-00000000000'||section_number)::uuid end
from (values
  (1,1,1,null::int,time '09:00',time '10:00'),
  (2,2,1,1,'10:00','11:00'),
  (3,2,2,null,'09:15','09:30'),
  (4,2,1,2,'09:15','09:30'),
  (5,3,1,1,'09:15','09:30')
) s(n,course,group_number,section_number,starts,ends);
select extensions.is(pg_temp.diagnostic_issues(),'[]'::jsonb,
  'Adjacent sessions, other groups, sibling sections and unselected courses are independent');

update public.schedules set start_time = '09:59'
where id = 'a8070000-0000-4000-8000-000000000002';
select extensions.is(pg_temp.diagnostic_issues()->0->>'reason_code','overlapping_sessions',
  'An actual overlap within the effective student timetable is detected');
select extensions.is(pg_temp.diagnostic_issues()->0->>'conflicting_course_id',
  'a8040000-0000-4000-8000-000000000002', 'A diagnostic identifies the affected course');
select extensions.is(jsonb_array_length(pg_temp.diagnostic_issues()),1,
  'Only one scoped pair contributes a conflict');
update public.schedules set start_time = '10:00'
where id = 'a8070000-0000-4000-8000-000000000002';

insert into public.schedules(id,course_id,semester_id,semester,day,start_time,end_time,
    registration_group_id,registration_section_id)
select 'a8070000-0000-4000-8000-000000000006',course_id,semester_id,semester,day,start_time,end_time,
  registration_group_id,'a8060000-0000-4000-8000-000000000001'
from public.schedules where id = 'a8070000-0000-4000-8000-000000000001';
select extensions.is(pg_temp.diagnostic_issues()->0->>'reason_code','duplicate_session',
  'Unlinked copies of a course session are flagged as duplicates');
update public.schedules set shared_lecture_id='a8080000-0000-4000-8000-000000000001'
where id in ('a8070000-0000-4000-8000-000000000001','a8070000-0000-4000-8000-000000000006');
select extensions.is(pg_temp.diagnostic_issues(),'[]'::jsonb,
  'Explicitly linked shared lecture copies count as one event');
update public.schedules set end_time='09:55'
where id = 'a8070000-0000-4000-8000-000000000006';
select extensions.is(pg_temp.diagnostic_issues()->0->>'reason_code','inconsistent_shared_session',
  'Inconsistent shared-lecture copies remain visible to validation');

select extensions.ok(not has_function_privilege('authenticated',
  'private.s1_registration_timetable_issues(uuid,uuid,uuid,uuid[])','execute'),
  'The internal diagnostic cannot be used to inspect arbitrary student schedules');
-- Same-course lecture and practical overlap is distinct from an exact duplicate.
update public.schedules set shared_lecture_id=null, start_time='09:45',end_time='10:15'
where id = 'a8070000-0000-4000-8000-000000000006';
select extensions.ok(pg_temp.diagnostic_issues() @> '[{
  "reason_code":"overlapping_sessions","course_id":"a8040000-0000-4000-8000-000000000001",
  "conflicting_course_id":"a8040000-0000-4000-8000-000000000001"
}]'::jsonb, 'A lecture and practical for the same course can conflict');
delete from public.schedules where id = 'a8070000-0000-4000-8000-000000000006';

create function pg_temp.assessment(p_course_ids uuid[] default array[
  'a8040000-0000-4000-8000-000000000001','a8040000-0000-4000-8000-000000000002'
]::uuid[]) returns jsonb language sql stable as $$
  select private.s1_assess_registration_timetables(
    'a8030000-0000-4000-8000-000000000001',
    p_course_ids,
    jsonb_build_object('semester_id', 'a8030000-0000-4000-8000-000000000001', 'groups', (
      select jsonb_agg(jsonb_build_object(
        'group_id',g.id,'group_name',g.name,'capacity',g.capacity,'available_seats',g.capacity,
        'sections',(select coalesce(jsonb_agg(jsonb_build_object(
          'section_id',s.id,'name',s.name,'capacity',s.capacity,'available_seats',s.capacity,
          'courses',(select jsonb_agg(jsonb_build_object(
            'course_id',c.id,'prerequisites_met',true,
            'schedule_configured',exists(select 1 from public.schedules sc
              where sc.course_id=c.id and sc.registration_group_id=g.id
                and (sc.registration_section_id is null or sc.registration_section_id=s.id)),
            'available_seats',case when c.code='DIAG-2' then 2 else 5 end))
            from public.courses c where c.code in ('DIAG-1','DIAG-2'))
        )), '[]'::jsonb) from public.registration_sections s where s.group_id=g.id)
      )) from public.registration_groups g where g.semester_id='a8030000-0000-4000-8000-000000000001'
    ))
  )
$$;

select extensions.is(jsonb_array_length(pg_temp.assessment()->'groups'),1,
  'A valid sibling remains selectable when another section conflicts');
select extensions.is(pg_temp.assessment()->'groups'->0->'sections'->0->>'section_id',
  'a8060000-0000-4000-8000-000000000001','Only the nonoverlapping section is selectable');
select extensions.is(pg_temp.assessment()->'groups'->0->'sections'->0->>'available_seats','2',
  'The course with the fewest seats limits the section');
select extensions.ok(pg_temp.assessment()->'issues' @> '[{
  "section_id":"a8060000-0000-4000-8000-000000000002","reason_code":"schedule_conflict"
}]'::jsonb, 'The sibling section reports a conflict without suppressing the valid section');
insert into public.registration_sections(id,group_id,name,capacity)
values ('a8060000-0000-4000-8000-000000000003','a8050000-0000-4000-8000-000000000002',
  'Other Group Section',10);
select extensions.ok(pg_temp.assessment()->'issues' @> '[{
  "section_id":"a8060000-0000-4000-8000-000000000003","reason_code":"missing_required_sessions"
}]'::jsonb, 'The second group cannot borrow required sessions from the first group');
select extensions.throws_ok(
  $$update public.schedules set end_time='09:00' where id='a8070000-0000-4000-8000-000000000001'$$,
  '23514','new row for relation "schedules" violates check constraint "chk_schedule_times"',
  'The source schema prevents zero-length sessions before selection');
select extensions.is(pg_temp.assessment(array[
  'a8040000-0000-4000-8000-000000000001','a8040000-0000-4000-8000-000000000001'
]::uuid[])->'groups','[]'::jsonb,'Duplicate course IDs never make a timetable feasible');
select extensions.is(pg_temp.assessment(array[]::uuid[])->'groups','[]'::jsonb,
  'An empty request does not make a timetable feasible');
select extensions.is(pg_temp.assessment(array['a8040000-0000-4000-8000-000000000003']::uuid[])->'groups',
  '[]'::jsonb, 'A course absent from the server catalog cannot be recovered through raw schedule rows');
select extensions.ok(not has_function_privilege('authenticated',
  'private.s1_assess_registration_timetables(uuid,uuid[],jsonb)','execute'),
  'Clients cannot supply a replacement catalog to the evaluator');
select extensions.ok(not has_function_privilege('anon',
  'private.s1_assess_registration_timetables(uuid,uuid[],jsonb)','execute'),
  'Anonymous clients cannot query the internal evaluator');

select * from extensions.finish();
rollback;
