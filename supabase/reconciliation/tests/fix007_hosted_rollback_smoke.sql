-- For acknowledged synthetic tests on the staged FIX-007 contract only.
-- No hosted fixture, policy, payment, or enrollment row survives this block.
do $fix007_hosted_smoke$
declare
  term_id uuid; college_id uuid; group_id uuid; section_id uuid;
  student_id uuid; outsider_id uuid; selected_courses uuid[];
  eligibility jsonb; receipt jsonb; invoice_id uuid; invoice_amount numeric;
  rejection_detail text;
begin
  begin
perform set_config('lock_timeout','3s',true);
create function pg_temp.fix007_hosted_smoke_id(p_key text) returns uuid
language sql immutable as $$ select md5('fix007:hosted-smoke:' || p_key)::uuid $$;

insert into auth.users(id,aud,role,email,raw_user_meta_data)
select pg_temp.fix007_hosted_smoke_id('student-'||n), 'authenticated', 'authenticated',
  'fix007-smoke-student-'||n||'@example.invalid','{"full_name":"Synthetic FIX-007 Student"}'
from generate_series(1,6) n;
insert into auth.users(id,aud,role,email,raw_user_meta_data)
select pg_temp.fix007_hosted_smoke_id('professor-'||n), 'authenticated', 'authenticated',
  'fix007-smoke-professor-'||n||'@example.invalid','{"full_name":"Synthetic FIX-007 Instructor"}'
from generate_series(1,5) n;
insert into public.colleges(id,code,name_en,name_ar)
values (pg_temp.fix007_hosted_smoke_id('college'),'FIX007SMOKE','Synthetic College','كلية تجريبية'),
       (pg_temp.fix007_hosted_smoke_id('outside'),'FIX007SMOKE-OUT','Other College','كلية أخرى');
insert into public.departments(id,college_id,code,name_en,name_ar)
values (pg_temp.fix007_hosted_smoke_id('dept'),pg_temp.fix007_hosted_smoke_id('college'),'FIX007SMOKE-D1','Synthetic Department','قسم تجريبي');
update public.profiles set college_id=pg_temp.fix007_hosted_smoke_id('college'),department_id=pg_temp.fix007_hosted_smoke_id('dept')
where id in (select pg_temp.fix007_hosted_smoke_id('student-'||n) from generate_series(1,5) n);
update public.profiles set college_id=pg_temp.fix007_hosted_smoke_id('outside')
where id=pg_temp.fix007_hosted_smoke_id('student-6');
delete from public.user_roles
where user_id in (select pg_temp.fix007_hosted_smoke_id('student-'||n) from generate_series(1,6) n);
insert into public.user_roles(user_id,role_id)
select pg_temp.fix007_hosted_smoke_id('student-'||n),r.id
from generate_series(1,6) n cross join public.role_definitions r
where r.code='freshman';
update public.profiles set college_id=pg_temp.fix007_hosted_smoke_id('college'),
  department_id=pg_temp.fix007_hosted_smoke_id('dept')
where id in (select pg_temp.fix007_hosted_smoke_id('professor-'||n) from generate_series(1,5) n);
insert into public.user_roles(user_id,role_id)
select pg_temp.fix007_hosted_smoke_id('professor-'||n),r.id
from generate_series(1,5) n cross join public.role_definitions r
where r.code='professor';

insert into public.semesters(id,code,name_en,name_ar,academic_year,start_date,end_date,is_current,is_active)
values (pg_temp.fix007_hosted_smoke_id('term'),'fix007-smoke-rehearsal','Synthetic Fall','خريف تجريبي',
  '2041/2042',current_date-10,current_date+90,false,true);
insert into private.registration_term_kind values (pg_temp.fix007_hosted_smoke_id('term'),'fall');
insert into private.registration_hold_policies values (pg_temp.fix007_hosted_smoke_id('college'),30);
insert into private.tuition_credit_rates(college_id,academic_year,price_per_credit)
values (pg_temp.fix007_hosted_smoke_id('college'),'2041/2042',10);
insert into private.schedule_academic_programs(id,college_id,program_code,regulation_year,name_en,name_ar,plan_status)
values (pg_temp.fix007_hosted_smoke_id('program'),pg_temp.fix007_hosted_smoke_id('college'),'FIX007SMOKE-P',2041,
  'Synthetic Program','برنامج تجريبي','reviewed_plan');
insert into private.student_academic_year_status(student_id,academic_year,study_level,year_attempt)
select pg_temp.fix007_hosted_smoke_id('student-'||n),'2041/2042',1,1 from generate_series(1,5) n;
insert into private.student_program_memberships(student_id,academic_year,program_id)
select pg_temp.fix007_hosted_smoke_id('student-'||n),'2041/2042',pg_temp.fix007_hosted_smoke_id('program')
from generate_series(1,5) n;
insert into public.registration_windows(semester_id,college_id,opens_at,closes_at,is_published,created_by,updated_by)
values (pg_temp.fix007_hosted_smoke_id('term'),pg_temp.fix007_hosted_smoke_id('college'),now()-interval '1 hour',
  now()+interval '2 hours',true,pg_temp.fix007_hosted_smoke_id('student-1'),pg_temp.fix007_hosted_smoke_id('student-1'));

insert into public.courses(id,department_id,code,name_en,name_ar,credit_hours,is_active,professor_id)
select pg_temp.fix007_hosted_smoke_id('course-'||n),pg_temp.fix007_hosted_smoke_id('dept'),'FIX007SMOKE-'||n,
  'Synthetic Course '||n,'مقرر تجريبي',case when n=4 then 10 else 3 end,true,
  pg_temp.fix007_hosted_smoke_id('professor-'||n)
from generate_series(1,5) n;
insert into public.course_prerequisites(course_id,prerequisite_course_id,minimum_grade)
values (pg_temp.fix007_hosted_smoke_id('course-5'),pg_temp.fix007_hosted_smoke_id('course-4'),60);
insert into private.hue_curriculum_staging(college_code,program_code,regulation_year,entry_key,
  study_level,term_slot,course_code,title_en,credit_hours,entry_kind,source_url,source_page)
select 'FIX007SMOKE','FIX007SMOKE-P',2041,c.code,1,'fall',c.code,c.name_en,c.credit_hours,'scheduled_course',
  'https://fixture.example.invalid',1
from public.courses c where c.department_id=pg_temp.fix007_hosted_smoke_id('dept');

insert into public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
select pg_temp.fix007_hosted_smoke_id('group-'||g),pg_temp.fix007_hosted_smoke_id('term'),pg_temp.fix007_hosted_smoke_id('college'),
  g,capacity,pg_temp.fix007_hosted_smoke_id('student-1')
from (values ('A',1),('B',2)) groups(g,capacity);
insert into public.registration_sections(id,group_id,name,capacity)
select pg_temp.fix007_hosted_smoke_id('section-'||g),pg_temp.fix007_hosted_smoke_id('group-'||g),g||'1',capacity
from (values ('A',1),('B',2)) groups(g,capacity);
insert into private.schedule_group_program_scope(group_id,semester_id,college_id,program_id,study_level)
select g.id,g.semester_id,g.college_id,pg_temp.fix007_hosted_smoke_id('program'),1
from public.registration_groups g where g.semester_id=pg_temp.fix007_hosted_smoke_id('term');
insert into public.course_sections(id,course_id,name,semester,semester_id,max_students,registration_group_id)
select pg_temp.fix007_hosted_smoke_id('slot-'||g.name||'-'||c.code),c.id,g.name,'fix007-smoke-rehearsal',
  g.semester_id,g.capacity,g.id
from public.registration_groups g cross join public.courses c
where g.semester_id=pg_temp.fix007_hosted_smoke_id('term') and c.department_id=pg_temp.fix007_hosted_smoke_id('dept');
insert into public.course_sub_sections(section_id,name,max_students,registration_section_id)
select cs.id,rs.name,rs.capacity,rs.id
from public.course_sections cs join public.registration_sections rs on rs.group_id=cs.registration_group_id
where cs.semester_id=pg_temp.fix007_hosted_smoke_id('term');
insert into public.schedules(id,course_id,day,start_time,end_time,schedule_type,semester,
  semester_id,registration_group_id,registration_section_id,professor_id)
select pg_temp.fix007_hosted_smoke_id('session-'||g||'-'||n),pg_temp.fix007_hosted_smoke_id('course-'||n),
  case when g='A' then 'monday'::public.day_of_week else 'tuesday'::public.day_of_week end,
  make_time(7+n,0,0),make_time(8+n,0,0),'lecture','fix007-smoke-rehearsal',
  pg_temp.fix007_hosted_smoke_id('term'),pg_temp.fix007_hosted_smoke_id('group-'||g),
  pg_temp.fix007_hosted_smoke_id('section-'||g),pg_temp.fix007_hosted_smoke_id('professor-'||n)
from generate_series(1,5) n cross join (values ('A'),('B')) groups(g)
where not (g='B' and n=3);

    term_id := pg_temp.fix007_hosted_smoke_id('term');
    college_id := pg_temp.fix007_hosted_smoke_id('college');
    group_id := pg_temp.fix007_hosted_smoke_id('group-A');
    section_id := pg_temp.fix007_hosted_smoke_id('section-A');
    student_id := pg_temp.fix007_hosted_smoke_id('student-1');
    outsider_id := pg_temp.fix007_hosted_smoke_id('student-6');
    select array_agg(pg_temp.fix007_hosted_smoke_id('course-'||n) order by n)
    into selected_courses from generate_series(1,3) n;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub',student_id::text,true);
    eligibility := public.get_my_registration_status(term_id);
    if eligibility->>'course_first_registration' is distinct from 'false'
        or eligibility->>'min_credits' is distinct from '9'
        or eligibility->>'max_credits' is distinct from '18' then
      raise exception 'FIX-007 staged scope or first-year policy failed';
    end if;
    begin
      perform public.begin_course_first_registration(term_id, selected_courses);
      raise exception 'FIX-007 invoice was allowed in a disabled scope';
    exception when insufficient_privilege then
      if sqlerrm <> 'course_first_registration_disabled' then raise; end if;
    end;
    reset role;
    insert into private.s1_course_first_rollout values (college_id,term_id);

    set local role authenticated;
    perform set_config('request.jwt.claim.sub',outsider_id::text,true);
    if jsonb_array_length(public.get_my_registration_catalog(term_id)->'groups') <> 0 then
      raise exception 'FIX-007 cross-college catalog isolation failed';
    end if;
    perform set_config('request.jwt.claim.sub',student_id::text,true);
    if public.get_my_registration_status(term_id)->>'course_first_registration' is distinct from 'true' then
      raise exception 'FIX-007 scoped activation failed';
    end if;
    begin
      perform public.begin_course_first_registration(term_id,
        selected_courses||array[pg_temp.fix007_hosted_smoke_id('course-5')]);
      raise exception 'FIX-007 unsatisfied prerequisite was accepted';
    exception when sqlstate 'P0001' then
      if sqlerrm <> 'prerequisite_missing' then raise; end if;
    end;
    begin
      perform public.begin_course_first_registration(term_id, array[selected_courses[1]]);
      raise exception 'FIX-007 insufficient credit was accepted';
    exception when sqlstate 'P0001' then
      if sqlerrm <> 'below_minimum_credits' then raise; end if;
    end;
    begin
      perform public.begin_course_first_registration(term_id,
        selected_courses||array[pg_temp.fix007_hosted_smoke_id('course-4')]);
      raise exception 'FIX-007 excessive credit was accepted';
    exception when sqlstate 'P0001' then
      if sqlerrm <> 'above_maximum_credits' then raise; end if;
    end;
    begin
      perform public.confirm_student_registration(term_id,group_id,section_id,selected_courses);
      raise exception 'FIX-007 legacy path bypassed the enabled course-first scope';
    exception when insufficient_privilege then
      if sqlerrm <> 'course_first_registration_required' then raise; end if;
    end;

    reset role;
    update public.schedules set start_time='08:30'
    where id=pg_temp.fix007_hosted_smoke_id('session-A-2');
    set local role authenticated;
    begin
      perform public.begin_course_first_registration(term_id,selected_courses);
      raise exception 'FIX-007 overlapping or incomplete alternatives permitted an invoice';
    exception when sqlstate 'P0001' then
      if sqlerrm <> 'no_feasible_timetable' then raise; end if;
      get stacked diagnostics rejection_detail=pg_exception_detail;
      if not (rejection_detail::jsonb->'issues' @>
          jsonb_build_array(
            jsonb_build_object('group_id', group_id, 'reason_code', 'schedule_conflict'),
            jsonb_build_object('group_id', pg_temp.fix007_hosted_smoke_id('group-B'),
              'reason_code', 'missing_required_sessions'))) then
        raise exception 'FIX-007 did not distinguish the conflict from the incomplete group';
      end if;
    end;
    reset role;
    update public.schedules set start_time='09:00'
    where id=pg_temp.fix007_hosted_smoke_id('session-A-2');

    -- Scheduling guards must stay active. A same-course lecture attempts
    -- to double-book its assigned instructor and is denied before enrollment.
    begin
      insert into public.schedules(id,course_id,day,start_time,end_time,schedule_type,semester,
        semester_id,registration_group_id,registration_section_id,professor_id)
      values (pg_temp.fix007_hosted_smoke_id('overlapping-same-course'),selected_courses[1],
        'monday','08:15','08:45','lecture','fix007-smoke-rehearsal',term_id,group_id,section_id,
        pg_temp.fix007_hosted_smoke_id('professor-1'));
      raise exception 'FIX-007 accepted a double-booked professor of the same course';
    exception when sqlstate 'P0001' then
      if sqlerrm <> 'schedule_conflict' then raise; end if;
    end;

    set local role authenticated;
    receipt := public.begin_course_first_registration(term_id,selected_courses);
    invoice_id := (receipt->>'invoice_id')::uuid;
    if receipt->>'status' is distinct from 'pending_payment' or invoice_id is null
        or receipt->>'group_id' is not null or receipt->>'section_id' is not null then
      raise exception 'FIX-007 did not create the course-only invoice';
    end if;
    if public.begin_course_first_registration(term_id,selected_courses)->>'invoice_id'
        is distinct from invoice_id::text then
      raise exception 'FIX-007 repeated request created a different invoice';
    end if;
    begin
      insert into public.enrollments(student_id,course_id,semester_id,status)
      values (student_id,selected_courses[1],term_id,'approved');
      raise exception 'FIX-007 direct unpaid enrollment succeeded';
    exception when insufficient_privilege then
      null;
    end;
    begin
      perform public.confirm_paid_registration_timetable(term_id,group_id,section_id);
      raise exception 'FIX-007 unpaid confirmation succeeded';
    exception when insufficient_privilege then
      if sqlerrm <> 'payment_required' then raise; end if;
    end;
    reset role;

    select i.amount into strict invoice_amount from public.invoices i where i.id=invoice_id;
    insert into public.payment_transactions(invoice_id,student_id,amount,payment_method,transaction_ref,status,processed_at)
    values (invoice_id,student_id,invoice_amount,'cash','fix007-smoke:'||invoice_id,'paid',now());
    set local role authenticated;
    receipt := public.get_my_tuition_registration(term_id);
    if receipt->>'status' is distinct from 'paid_pending_registration'
        or receipt->>'schedule_selection_required' is distinct from 'true'
        or jsonb_array_length(public.get_paid_registration_groups(term_id)) <> 1
        or jsonb_array_length(public.get_paid_registration_timetable(term_id,group_id,section_id)) <> 3 then
      raise exception 'FIX-007 paid selection or group isolation failed';
    end if;
    receipt := public.confirm_paid_registration_timetable(term_id,group_id,section_id);
    if receipt->>'status' is distinct from 'registered'
        or receipt->>'group_id' is distinct from group_id::text
        or receipt->>'section_id' is distinct from section_id::text then
      raise exception 'FIX-007 did not finalize the paid timetable';
    end if;
    reset role;
    if (select count(*) from public.student_registrations r where r.semester_id=term_id) <> 1
        or (select count(*) from public.student_course_registrations r where r.semester_id=term_id) <> 3
        or (select count(*) from public.enrollments e where e.semester_id=term_id and e.status='approved') <> 3 then
      raise exception 'FIX-007 finalization did not write the expected synthetic enrollment records';
    end if;

    set local role authenticated;
    perform set_config('request.jwt.claim.sub',pg_temp.fix007_hosted_smoke_id('student-2')::text,true);
    begin
      perform public.begin_course_first_registration(term_id,selected_courses);
      raise exception 'FIX-007 invoiced a student with no remaining feasible seat';
    exception when sqlstate 'P0001' then
      if sqlerrm <> 'no_feasible_timetable' then raise; end if;
      get stacked diagnostics rejection_detail=pg_exception_detail;
      if not (rejection_detail::jsonb->'issues' @>
          jsonb_build_array(jsonb_build_object('group_id', group_id, 'reason_code', 'section_full'))) then
        raise exception 'FIX-007 did not report the exhausted section';
      end if;
    end;
    reset role;

    -- Catch only this deliberately raised SQLSTATE. PostgreSQL restores all
    -- synthetic rows and scoped configuration in this inner transaction.
    raise exception using errcode='PZ007',message='FIX-007 synthetic verification passed; roll back fixture';
  exception when sqlstate 'PZ007' then
    null;
  end;
  if exists(select 1 from public.semesters t where t.code='fix007-smoke-rehearsal')
      or exists(select 1 from auth.users u where u.email like 'fix007-smoke-%@example.invalid') then
    raise exception 'FIX-007 fixture rollback proof failed';
  end if;
end
$fix007_hosted_smoke$;
select true as fix007_rollback_only_verification_passed;
