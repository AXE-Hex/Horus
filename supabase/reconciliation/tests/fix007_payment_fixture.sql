-- Run only on the disposable FIX-007 hosted-schema rehearsal database.
begin;
do $fixture$
begin
  if current_database() not in ('fix007_payment_candidate','fix007_payment_verification') then
    raise exception 'FIX-007 fixture requires its dedicated rehearsal database';
  end if;
end
$fixture$;

create function pg_temp.fixture_id(p_key text) returns uuid
language sql immutable as $$ select md5('fix007:' || p_key)::uuid $$;

insert into auth.users(id,aud,role,email,raw_user_meta_data)
select pg_temp.fixture_id('student-'||n), 'authenticated', 'authenticated',
  'fix007-student-'||n||'@example.invalid','{"full_name":"Synthetic FIX-007 Student"}'
from generate_series(1,6) n;
insert into public.colleges(id,code,name_en,name_ar)
values (pg_temp.fixture_id('college'),'FIX007','Synthetic College','كلية تجريبية'),
       (pg_temp.fixture_id('outside'),'FIX007-OUT','Other College','كلية أخرى');
insert into public.departments(id,college_id,code,name_en,name_ar)
values (pg_temp.fixture_id('dept'),pg_temp.fixture_id('college'),'FIX007-D1','Synthetic Department','قسم تجريبي');
update public.profiles set college_id=pg_temp.fixture_id('college'),department_id=pg_temp.fixture_id('dept')
where id in (select pg_temp.fixture_id('student-'||n) from generate_series(1,5) n);
update public.profiles set college_id=pg_temp.fixture_id('outside')
where id=pg_temp.fixture_id('student-6');
delete from public.user_roles
where user_id in (select pg_temp.fixture_id('student-'||n) from generate_series(1,6) n);
insert into public.user_roles(user_id,role_id)
select pg_temp.fixture_id('student-'||n),r.id
from generate_series(1,6) n cross join public.role_definitions r
where r.code='freshman';

insert into public.semesters(id,code,name_en,name_ar,academic_year,start_date,end_date,is_current,is_active)
values (pg_temp.fixture_id('term'),'fix007-rehearsal','Synthetic Fall','خريف تجريبي',
  '2037/2038',current_date-10,current_date+90,false,true);
insert into private.registration_term_kind values (pg_temp.fixture_id('term'),'fall');
insert into private.registration_hold_policies values (pg_temp.fixture_id('college'),30);
insert into private.tuition_credit_rates(college_id,academic_year,price_per_credit)
values (pg_temp.fixture_id('college'),'2037/2038',10);
insert into private.schedule_academic_programs(id,college_id,program_code,regulation_year,name_en,name_ar,plan_status)
values (pg_temp.fixture_id('program'),pg_temp.fixture_id('college'),'FIX007-P',2037,
  'Synthetic Program','برنامج تجريبي','reviewed_plan');
insert into private.student_academic_year_status(student_id,academic_year,study_level,year_attempt)
select pg_temp.fixture_id('student-'||n),'2037/2038',1,1 from generate_series(1,5) n;
insert into private.student_program_memberships(student_id,academic_year,program_id)
select pg_temp.fixture_id('student-'||n),'2037/2038',pg_temp.fixture_id('program')
from generate_series(1,5) n;
insert into public.registration_windows(semester_id,college_id,opens_at,closes_at,is_published,created_by,updated_by)
values (pg_temp.fixture_id('term'),pg_temp.fixture_id('college'),now()-interval '1 hour',
  now()+interval '2 hours',true,pg_temp.fixture_id('student-1'),pg_temp.fixture_id('student-1'));

insert into public.courses(id,department_id,code,name_en,name_ar,credit_hours,is_active)
select pg_temp.fixture_id('course-'||n),pg_temp.fixture_id('dept'),'FIX007-'||n,
  'Synthetic Course '||n,'مقرر تجريبي',case when n=4 then 10 else 3 end,true
from generate_series(1,5) n;
insert into public.course_prerequisites(course_id,prerequisite_course_id,minimum_grade)
values (pg_temp.fixture_id('course-5'),pg_temp.fixture_id('course-4'),60);
insert into private.hue_curriculum_staging(college_code,program_code,regulation_year,entry_key,
  study_level,term_slot,course_code,title_en,credit_hours,entry_kind,source_url,source_page)
select 'FIX007','FIX007-P',2037,c.code,1,'fall',c.code,c.name_en,c.credit_hours,'scheduled_course',
  'https://fixture.example.invalid',1
from public.courses c where c.department_id=pg_temp.fixture_id('dept');

insert into public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
select pg_temp.fixture_id('group-'||g),pg_temp.fixture_id('term'),pg_temp.fixture_id('college'),
  g,capacity,pg_temp.fixture_id('student-1')
from (values ('A',1),('B',2)) groups(g,capacity);
insert into public.registration_sections(id,group_id,name,capacity)
select pg_temp.fixture_id('section-'||g),pg_temp.fixture_id('group-'||g),g||'1',capacity
from (values ('A',1),('B',2)) groups(g,capacity);
insert into private.schedule_group_program_scope(group_id,semester_id,college_id,program_id,study_level)
select g.id,g.semester_id,g.college_id,pg_temp.fixture_id('program'),1
from public.registration_groups g where g.semester_id=pg_temp.fixture_id('term');
insert into public.course_sections(id,course_id,name,semester,semester_id,max_students,registration_group_id)
select pg_temp.fixture_id('slot-'||g.name||'-'||c.code),c.id,g.name,'fix007-rehearsal',
  g.semester_id,g.capacity,g.id
from public.registration_groups g cross join public.courses c
where g.semester_id=pg_temp.fixture_id('term') and c.department_id=pg_temp.fixture_id('dept');
insert into public.course_sub_sections(section_id,name,max_students,registration_section_id)
select cs.id,rs.name,rs.capacity,rs.id
from public.course_sections cs join public.registration_sections rs on rs.group_id=cs.registration_group_id
where cs.semester_id=pg_temp.fixture_id('term');
insert into public.schedules(id,course_id,day,start_time,end_time,schedule_type,semester,
  semester_id,registration_group_id,registration_section_id)
select pg_temp.fixture_id('session-'||g||'-'||n),pg_temp.fixture_id('course-'||n),
  'monday',make_time(7+n,0,0),make_time(8+n,0,0),'lecture','fix007-rehearsal',
  pg_temp.fixture_id('term'),pg_temp.fixture_id('group-'||g),pg_temp.fixture_id('section-'||g)
from generate_series(1,5) n cross join (values ('A'),('B')) groups(g)
where not (g='B' and n=3);
commit;
