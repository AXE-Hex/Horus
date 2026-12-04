-- This internal helper examines only the requested student combination.
-- Instructors, rooms, and lab availability remain enforced by schedule writers.
create function private.s1_registration_timetable_issues(
  p_semester_id uuid,
  p_group_id uuid,
  p_section_id uuid,
  p_course_ids uuid[]
) returns jsonb
language sql stable security invoker set search_path = '' as $function$
  with scoped as (
    select s.id, s.course_id, s.registration_section_id, s.day, s.start_time, s.end_time,
      -- Hosted has explicit shared lecture membership. Older local schemas
      -- lack the column, so each row in those schemas remains a separate event.
      to_jsonb(s)->>'shared_lecture_id' as shared_id
    from public.schedules s
    where s.semester_id = p_semester_id
      and s.registration_group_id = p_group_id
      and (s.registration_section_id is null or s.registration_section_id = p_section_id)
      and s.course_id = any(p_course_ids)
  ), effective as (
    select distinct on (coalesce(shared_id,id::text),course_id,day,start_time,end_time)
      id, course_id, registration_section_id, day, start_time, end_time, shared_id
    from scoped
    order by coalesce(shared_id,id::text),course_id,day,start_time,end_time,id
  ), problems as (
    select 'invalid_interval'::text as reason_code,
      a.course_id, null::uuid as conflicting_course_id,
      a.day, a.start_time, a.end_time,
      null::time as conflicting_start_time, null::time as conflicting_end_time
    from effective a
    where a.start_time is null or a.end_time is null or a.start_time >= a.end_time
    union all
    select case
        when a.shared_id is not null and a.shared_id = b.shared_id then 'inconsistent_shared_session'
        when a.course_id = b.course_id and a.start_time = b.start_time and a.end_time = b.end_time
          then 'duplicate_session'
        else 'overlapping_sessions'
      end,
      a.course_id, b.course_id, a.day, a.start_time, a.end_time, b.start_time, b.end_time
    from effective a
    join effective b on a.id < b.id
      and ((a.shared_id is not null and a.shared_id = b.shared_id)
        or (a.day = b.day and a.start_time < a.end_time and b.start_time < b.end_time
          and a.start_time < b.end_time and b.start_time < a.end_time))
  )
  select coalesce(jsonb_agg(
    jsonb_strip_nulls(to_jsonb(p) || jsonb_build_object(
      'conflict_type','student_timetable',
      'semester_id',p_semester_id,'group_id',p_group_id,'section_id',p_section_id
    ))
    order by p.day,p.start_time,p.end_time,p.course_id,p.conflicting_course_id,p.reason_code
  ),'[]'::jsonb)
  from problems p;
$function$;

revoke all on function private.s1_registration_timetable_issues(uuid,uuid,uuid,uuid[])
  from public, anon, authenticated;
