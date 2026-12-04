-- The caller must obtain the catalog from the current student's canonical RPC.
-- This private helper does not discover or change group membership.
create function private.s1_assess_registration_timetables(
  p_semester_id uuid,
  p_course_ids uuid[],
  p_catalog jsonb
) returns jsonb
language sql stable security invoker set search_path = '' as $function$
  with choices as (
    select (g->>'group_id')::uuid as group_id,
      (s->>'section_id')::uuid as section_id,
      g->>'group_name' as group_name, s->>'name' as section_name,
      (g->>'capacity')::integer as group_capacity,
      (s->>'capacity')::integer as section_capacity,
      least(coalesce((g->>'available_seats')::integer, 0),
        coalesce((s->>'available_seats')::integer, 0), coalesce(scoring.course_seats, 0)) as available_seats,
      scoring.course_count, scoring.prerequisites_met, scoring.sessions_complete
    from jsonb_array_elements(p_catalog->'groups') g
    cross join lateral jsonb_array_elements(g->'sections') s
    cross join lateral (
      select count(distinct (c->>'course_id')::uuid) as course_count,
        bool_and(coalesce((c->>'prerequisites_met')::boolean, false)) as prerequisites_met,
        bool_and(coalesce((c->>'schedule_configured')::boolean, false)) as sessions_complete,
        min(coalesce((c->>'available_seats')::integer, 0)) as course_seats
      from jsonb_array_elements(s->'courses') c
      where (c->>'course_id')::uuid = any(p_course_ids)
    ) scoring
    where (p_catalog->>'semester_id')::uuid = p_semester_id
      and cardinality(p_course_ids) > 0
  ), assessed as (
    select c.*,
      case
        when c.course_count <> cardinality(p_course_ids) then 'course_unavailable'
        when not c.prerequisites_met then 'prerequisite_missing'
        when not c.sessions_complete then 'missing_required_sessions'
        when diagnostics.issues @> '[{"reason_code":"invalid_interval"}]'::jsonb
          then 'invalid_session_interval'
        when diagnostics.issues <> '[]'::jsonb then 'schedule_conflict'
        when c.available_seats <= 0 then 'section_full'
        else 'valid'
      end as assessment
    from choices c
    cross join lateral (
      select private.s1_registration_timetable_issues(
        p_semester_id, c.group_id, c.section_id, p_course_ids
      ) as issues
      offset 0
    ) diagnostics
  ), feasible as (
    select a.group_id, a.group_name, a.group_capacity,
      jsonb_agg(jsonb_build_object(
        'section_id', a.section_id, 'group_id', a.group_id,
        'section_name', a.section_name, 'capacity', a.section_capacity,
        'registered_count', (
          select count(*) from public.student_registrations r
          where r.semester_id = p_semester_id and r.registration_section_id = a.section_id
        ),
        'available_seats', a.available_seats
      ) order by a.section_name, a.section_id) as sections
    from assessed a
    where a.assessment = 'valid'
    group by a.group_id, a.group_name, a.group_capacity
  )
  select jsonb_build_object(
    'groups', coalesce((select jsonb_agg(jsonb_build_object(
      'id', f.group_id, 'semester_id', p_semester_id, 'name', f.group_name,
      'capacity', f.group_capacity, 'sections', f.sections
    ) order by f.group_name, f.group_id) from feasible f), '[]'::jsonb),
    'issues', coalesce((select jsonb_agg(jsonb_build_object(
      'group_id', a.group_id, 'section_id', a.section_id, 'reason_code', a.assessment
    ) order by a.group_id, a.section_id) from assessed a where a.assessment <> 'valid'), '[]'::jsonb)
  );
$function$;

revoke all on function private.s1_assess_registration_timetables(uuid,uuid[],jsonb)
  from public, anon, authenticated;
