create index academic_project_catalog_order_idx
  on public.department_projects(created_at desc, id);
create index academic_project_settings_semester_idx
  on private.academic_project_settings(semester_id, project_id);

create function public.page_academic_projects(
  p_semester_id uuid,
  p_before timestamptz default null,
  p_before_id uuid default null,
  p_query text default '',
  p_kind text default null,
  p_view text default 'available',
  p_project_id uuid default null,
  p_limit integer default 24
) returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  actor uuid := auth.uid();
  query text := lower(btrim(coalesce(p_query, '')));
  result jsonb;
begin
  if actor is null or not public.is_active_university_member() then
    raise exception using errcode = '42501', message = 'forbidden';
  end if;
  if p_semester_id is null or p_limit is null or p_limit not between 1 and 100
    or (p_before is null) <> (p_before_id is null)
    or length(query) > 200
    or (p_kind is not null and p_kind not in ('course','specialization','graduation','general'))
    or p_view is null or p_view not in ('available','myTeams','manage','detail') then
    raise exception using errcode = '22023', message = 'invalid_pagination';
  end if;
  if (p_view = 'detail') <> (p_project_id is not null) then
    raise exception using errcode = '22023', message = 'invalid_pagination';
  end if;

  with page as materialized (
    select p.id,p.created_at,
      jsonb_build_object(
        'id',p.id,'title_en',p.title_en,'title_ar',p.title_ar,'description',p.description_en,
        'department_id',p.department_id,'college_id',s.college_id,'semester_id',s.semester_id,
        'course_id',s.course_id,'course_code',c.code,'course_name_en',c.name_en,'course_name_ar',c.name_ar,
        'program_id',s.program_id,'study_level',s.study_level,'project_kind',s.project_kind,
        'team_scope',s.team_scope,'min_members',s.min_members,'max_members',s.max_members,
        'requirements',s.requirements,'deliverables',s.deliverables,'rubric',s.rubric,
        'opens_at',s.opens_at,'team_deadline',s.team_deadline,'submission_deadline',s.submission_deadline,
        'lifecycle',s.lifecycle,'can_manage',scope.can_manage,'my_team_id',m.team_id,
        'server_now',clock_timestamp()
      ) as item
    from public.department_projects p
    join private.academic_project_settings s on s.project_id = p.id
    left join public.courses c on c.id = s.course_id
    left join private.academic_project_members m on m.project_id = p.id and m.student_id = actor
    cross join lateral (select private.ap_can_manage(p.id) as can_manage) scope
    where s.semester_id = p_semester_id
      and (p_project_id is null or p.id = p_project_id)
      and (p_before is null or p.created_at < p_before or (p.created_at = p_before and p.id > p_before_id))
      and (p_kind is null or s.project_kind = p_kind)
      and (query = '' or strpos(lower(concat_ws(' ',p.title_en,p.title_ar,c.code,c.name_en,c.name_ar)), query) > 0)
      and (scope.can_manage or (s.lifecycle in ('published','closed') and s.opens_at <= now()
        and private.ap_student_eligible(p.id,actor)))
      and case p_view
        when 'available' then s.lifecycle <> 'draft'
        when 'myTeams' then m.team_id is not null
        when 'manage' then scope.can_manage
        else true
      end
    order by p.created_at desc,p.id
    limit p_limit + 1
  ), visible as (
    select * from page order by created_at desc,id limit p_limit
  )
  select jsonb_build_object(
    'items',coalesce((select jsonb_agg(item order by created_at desc,id) from visible),'[]'::jsonb),
    'next_cursor',case when (select count(*) from page) > p_limit then (
      select jsonb_build_object('created_at',created_at,'id',id)
      from visible order by created_at,id desc limit 1
    ) end
  ) into result;
  return result;
end;
$$;

revoke all on function public.page_academic_projects(uuid,timestamptz,uuid,text,text,text,uuid,integer)
  from public,anon,authenticated;
grant execute on function public.page_academic_projects(uuid,timestamptz,uuid,text,text,text,uuid,integer)
  to authenticated;
