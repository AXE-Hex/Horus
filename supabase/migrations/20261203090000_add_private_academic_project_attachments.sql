insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('academic-project-attachments', 'academic-project-attachments', false, 5242880,
  array['application/pdf','image/png','image/jpeg','image/webp','text/plain','text/csv','text/markdown']);

-- The authenticated Edge gateway rechecks scope on every read. Restrict
-- generic Storage policies as well, so these paths cannot mint signed URLs.
create policy academic_project_attachments_gateway_only on storage.objects
  as restrictive for all to anon, authenticated
  using (bucket_id <> 'academic-project-attachments')
  with check (bucket_id <> 'academic-project-attachments');

create table private.academic_project_attachments (
  id uuid primary key,
  project_id uuid not null,
  team_id uuid not null,
  deliverable_id text not null check (deliverable_id ~ '^[a-zA-Z0-9_-]{1,64}$'),
  owner_id uuid not null references public.profiles(id),
  filename text not null,
  mime text not null,
  byte_count integer not null check (byte_count between 1 and 5242880),
  sha256 text not null check (sha256 ~ '^[a-f0-9]{64}$'),
  state text not null default 'reserved' check (state in ('reserved','ready','discarded')),
  created_at timestamptz not null default now(),
  unique(id, team_id, deliverable_id),
  foreign key (team_id, project_id) references private.academic_project_teams(id, project_id) on delete restrict
);
create index academic_project_attachments_team_idx
  on private.academic_project_attachments(team_id, project_id, deliverable_id, owner_id);
create index academic_project_attachments_owner_idx on private.academic_project_attachments(owner_id);

alter table private.academic_project_submissions
  add constraint academic_project_submission_team_key unique(id, team_id);
create table private.academic_project_submission_attachments (
  submission_id uuid not null,
  team_id uuid not null,
  deliverable_id text not null,
  attachment_id uuid not null,
  primary key (submission_id, deliverable_id),
  foreign key (submission_id, team_id) references private.academic_project_submissions(id, team_id) on delete restrict,
  foreign key (attachment_id, team_id, deliverable_id)
    references private.academic_project_attachments(id, team_id, deliverable_id) on delete restrict
);
create index academic_project_submission_attachments_file_idx
  on private.academic_project_submission_attachments(attachment_id, team_id, deliverable_id);

alter table private.academic_project_attachments enable row level security;
alter table private.academic_project_attachments force row level security;
alter table private.academic_project_submission_attachments enable row level security;
alter table private.academic_project_submission_attachments force row level security;
revoke all on private.academic_project_attachments, private.academic_project_submission_attachments
  from public, anon, authenticated;

-- Serialize writes with submission and team lifecycle changes.
create function private.ap_lock_submission_project(p_team_id uuid, p_actor uuid)
returns private.academic_project_settings
language plpgsql security definer set search_path = '' as $$
declare
  project private.academic_project_settings;
  team private.academic_project_teams;
begin
  select s.* into project
  from private.academic_project_settings s join private.academic_project_teams t on t.project_id = s.project_id
  where t.id = p_team_id and t.leader_id = p_actor for update of s;
  if not found or not private.ap_student_eligible(project.project_id, p_actor) then
    raise exception using errcode = '42501', message = 'forbidden';
  end if;
  select * into strict team from private.academic_project_teams where id = p_team_id;
  if team.leader_id <> p_actor or team.status not in ('locked','submitted')
    or project.lifecycle <> 'published' or clock_timestamp() < project.opens_at
    or clock_timestamp() >= project.submission_deadline then
    raise exception using errcode = 'P0001', message = 'submission_unavailable';
  end if;
  if (select count(*) from private.academic_project_members where team_id = team.id)
    not between project.min_members and project.max_members
    or not exists (select 1 from private.academic_project_members where team_id = team.id and student_id = p_actor)
    or exists (
      select 1 from private.academic_project_members m where m.team_id = team.id
        and (not private.ap_student_eligible(project.project_id, m.student_id)
          or not private.ap_team_match(project.project_id, p_actor, m.student_id))
    ) then
    raise exception using errcode = 'P0001', message = 'team_requirements_not_met';
  end if;
  return project;
end;
$$;

create function public.reserve_academic_project_attachment(
  p_actor uuid, p_team_id uuid, p_deliverable text, p_file_id uuid,
  p_filename text, p_mime text, p_byte_count integer, p_sha256 text
) returns text language plpgsql security definer set search_path = '' as $$
declare
  project private.academic_project_settings := private.ap_lock_submission_project(p_team_id, p_actor);
  file private.academic_project_attachments;
  constraints jsonb;
  extension text := lower(substring(p_filename from '[.]([a-zA-Z0-9]+)$'));
begin
  select value->'file_constraints' into constraints
    from jsonb_array_elements(project.deliverables)
    where value->>'id' = p_deliverable and value->>'kind' = 'file';
  if not found or p_filename is null or char_length(p_filename) not between 1 and 120
    or btrim(p_filename) <> p_filename or p_filename ~ '[[:cntrl:]/]' or strpos(p_filename, chr(92)) > 0
    or p_mime is null or extension is null or p_mime is distinct from (case extension
      when 'pdf' then 'application/pdf' when 'png' then 'image/png'
      when 'jpg' then 'image/jpeg' when 'jpeg' then 'image/jpeg'
      when 'webp' then 'image/webp' when 'txt' then 'text/plain'
      when 'csv' then 'text/csv' when 'md' then 'text/markdown' end)
    or p_byte_count is null or p_byte_count not between 1 and 5242880
    or p_sha256 is null or p_sha256 !~ '^[a-f0-9]{64}$'
    or (constraints is not null and constraints <> 'null'::jsonb and (
      jsonb_typeof(constraints->'allowed_extensions') is distinct from 'array'
      or (constraints->'allowed_extensions' ? extension) is distinct from true
      or jsonb_typeof(constraints->'max_bytes') is distinct from 'number'
      or p_byte_count > (constraints->>'max_bytes')::numeric
    )) then
    raise exception using errcode = '22023', message = 'invalid_project_attachment';
  end if;

  select * into file from private.academic_project_attachments where id = p_file_id;
  if found then
    if (file.team_id,file.owner_id,file.deliverable_id,file.filename,file.mime,file.byte_count,file.sha256)
      is distinct from (p_team_id,p_actor,p_deliverable,p_filename,p_mime,p_byte_count,p_sha256)
      or file.state = 'discarded' then
      raise exception using errcode = '23505', message = 'attachment_conflict';
    end if;
    return file.state;
  end if;
  -- Allow an in-flight replacement alongside the current draft file.
  if (select count(*) from private.academic_project_attachments a
      where a.team_id = p_team_id and a.deliverable_id = p_deliverable and a.state <> 'discarded'
      and not exists (select 1 from private.academic_project_submission_attachments l where l.attachment_id = a.id)) >= 2 then
    raise exception using errcode = '22023', message = 'attachment_limit';
  end if;
  insert into private.academic_project_attachments (id, project_id, team_id, deliverable_id, owner_id, filename, mime, byte_count, sha256)
    values (p_file_id, project.project_id, p_team_id, p_deliverable, p_actor, p_filename, p_mime, p_byte_count, p_sha256);
  return 'reserved';
end;
$$;

create function public.finish_academic_project_attachment(p_actor uuid, p_team_id uuid, p_file_id uuid)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform private.ap_lock_submission_project(p_team_id, p_actor);
  update private.academic_project_attachments set state = 'ready'
    where id = p_file_id and team_id = p_team_id and owner_id = p_actor and state in ('reserved','ready');
  if not found then
    raise exception using errcode = '23505', message = 'attachment_conflict';
  end if;
end;
$$;

create function public.discard_academic_project_attachment(p_actor uuid, p_file_id uuid)
returns boolean language plpgsql security definer set search_path = '' as $$
begin
  -- Cleanup remains available to the uploader when a project closes.
  perform 1 from private.academic_project_settings s
    join private.academic_project_attachments a on a.project_id = s.project_id
    where a.id = p_file_id and a.owner_id = p_actor for update of s;
  if not found then return false; end if;
  update private.academic_project_attachments set state = 'discarded'
    where id = p_file_id and owner_id = p_actor
      and not exists (
        select 1 from private.academic_project_submission_attachments where attachment_id = p_file_id
      );
  return found;
end;
$$;

create function public.get_academic_project_attachment(p_file_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('id',a.id,'filename',a.filename,'mime',a.mime,'byte_count',a.byte_count)
  from private.academic_project_attachments a
  join private.academic_project_teams t on t.id = a.team_id
  where a.id = p_file_id and a.state = 'ready' and auth.uid() is not null and (
    (
      a.owner_id = auth.uid() and t.leader_id = auth.uid()
      and private.ap_student_eligible(a.project_id, auth.uid())
      and exists (select 1 from private.academic_project_members m where m.team_id = a.team_id and m.student_id = auth.uid())
    )
    or (
      exists (select 1 from private.academic_project_submission_attachments l where l.attachment_id = a.id)
      and (
        private.ap_can_manage(a.project_id)
        or (private.ap_student_eligible(a.project_id, auth.uid())
          and exists (select 1 from private.academic_project_members m where m.team_id = a.team_id and m.student_id = auth.uid()))
      )
    )
  );
$$;

create function public.list_academic_project_uploads(p_team_id uuid)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id',a.id,'deliverable_id',a.deliverable_id,
    'filename',a.filename,'mime',a.mime,'byte_count',a.byte_count,'ready',a.state = 'ready')
    order by a.created_at, a.id),'[]'::jsonb)
  from private.academic_project_attachments a join private.academic_project_teams t on t.id = a.team_id
  where a.team_id = p_team_id and a.owner_id = auth.uid() and t.leader_id = auth.uid()
    and a.state <> 'discarded' and private.ap_student_eligible(a.project_id, auth.uid())
    and exists (select 1 from private.academic_project_members m where m.team_id = a.team_id and m.student_id = auth.uid())
    and not exists (select 1 from private.academic_project_submission_attachments l where l.attachment_id = a.id);
$$;

create function public.submit_academic_project_with_files(p_team_id uuid, p_answers jsonb, p_files jsonb)
returns uuid language plpgsql security definer set search_path = '' as $$
declare
  actor uuid := auth.uid();
  project private.academic_project_settings := private.ap_lock_submission_project(p_team_id, actor);
  submission uuid;
  next_version integer;
begin
  if jsonb_typeof(p_answers) is distinct from 'object' or length(p_answers::text) > 100000
    or jsonb_typeof(p_files) is distinct from 'object' or length(p_files::text) > 4000 then
    raise exception using errcode = '22023', message = 'invalid_submission';
  end if;
  if exists (
    select 1 from jsonb_array_elements(project.deliverables) d
    where (d->>'required')::boolean and (
      case when d->>'kind' = 'file' then not (p_files ? (d->>'id'))
        else length(trim(coalesce(p_answers->>(d->>'id'),''))) = 0 end
    )
  ) then
    raise exception using errcode = 'P0001', message = 'required_deliverable_missing';
  end if;
  if exists (
    select 1 from jsonb_each(p_answers) x where jsonb_typeof(x.value) <> 'string' or not exists (
      select 1 from jsonb_array_elements(project.deliverables) d
      where d->>'id' = x.key and d->>'kind' in ('text','link')
        and (d->>'kind' <> 'link' or x.value#>>'{}' ~ '^https://[^[:space:]]+$')
    )
  ) or exists (
    select 1 from jsonb_each(p_files) x
    where jsonb_typeof(x.value) <> 'string' or not exists (
      select 1 from private.academic_project_attachments a
      join jsonb_array_elements(project.deliverables) d on d->>'id' = x.key and d->>'kind' = 'file'
      where a.id::text = x.value#>>'{}' and a.team_id = p_team_id
        and a.deliverable_id = x.key and a.state = 'ready'
        and (a.owner_id = actor or exists (
          select 1 from private.academic_project_submission_attachments l where l.attachment_id = a.id
        ))
    )
  ) then
    raise exception using errcode = '22023', message = 'invalid_submission';
  end if;

  select coalesce(max(version),0)+1 into next_version
    from private.academic_project_submissions where team_id = p_team_id;
  insert into private.academic_project_submissions(project_id,team_id,version,submitted_by,answers)
    values (project.project_id,p_team_id,next_version,actor,p_answers) returning id into submission;
  insert into private.academic_project_submission_attachments (submission_id,team_id,deliverable_id,attachment_id)
    select submission,p_team_id,key,value::uuid from jsonb_each_text(p_files);
  update private.academic_project_teams set status = 'submitted' where id = p_team_id;
  insert into private.academic_project_audit(project_id,actor_id,action,detail)
    values (project.project_id,actor,'submitted',jsonb_build_object('submission_id',submission,'version',next_version));
  return submission;
end;
$$;

create or replace function public.submit_academic_project(p_team_id uuid, p_answers jsonb)
returns uuid language sql security invoker set search_path = '' as $$
  select public.submit_academic_project_with_files(p_team_id,p_answers,'{}'::jsonb);
$$;

create or replace function public.get_academic_project_submissions(p_team_id uuid)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare actor uuid := auth.uid(); project uuid;
begin
  select project_id into project from private.academic_project_teams where id = p_team_id;
  if actor is null or project is null or (not private.ap_can_manage(project) and not (
    private.ap_student_eligible(project,actor)
    and exists (select 1 from private.academic_project_members where team_id = p_team_id and student_id = actor)
  )) then raise exception using errcode = '42501', message = 'forbidden'; end if;
  return coalesce((
    select jsonb_agg(to_jsonb(x) || jsonb_build_object('attachments',coalesce((
      select jsonb_agg(jsonb_build_object('id',a.id,'deliverable_id',l.deliverable_id,
        'filename',a.filename,'mime',a.mime,'byte_count',a.byte_count) order by l.deliverable_id)
      from private.academic_project_submission_attachments l
      join private.academic_project_attachments a on a.id = l.attachment_id
      where l.submission_id = x.id
    ),'[]'::jsonb)) order by x.version desc)
    from (select * from private.academic_project_submissions where team_id = p_team_id order by version desc limit 100) x
  ),'[]'::jsonb);
end;
$$;

revoke all on function private.ap_lock_submission_project(uuid,uuid) from public,anon,authenticated;
revoke all on function public.reserve_academic_project_attachment(uuid,uuid,text,uuid,text,text,integer,text),
  public.finish_academic_project_attachment(uuid,uuid,uuid),
  public.discard_academic_project_attachment(uuid,uuid) from public,anon,authenticated;
grant execute on function public.reserve_academic_project_attachment(uuid,uuid,text,uuid,text,text,integer,text),
  public.finish_academic_project_attachment(uuid,uuid,uuid),
  public.discard_academic_project_attachment(uuid,uuid) to service_role;
revoke all on function public.get_academic_project_attachment(uuid),
  public.list_academic_project_uploads(uuid),
  public.submit_academic_project_with_files(uuid,jsonb,jsonb) from public,anon,authenticated;
grant execute on function public.get_academic_project_attachment(uuid),
  public.list_academic_project_uploads(uuid),
  public.submit_academic_project_with_files(uuid,jsonb,jsonb) to authenticated;

-- Existing clients ignore this additive capability field.
create or replace function public.get_academic_project_creation_options(p_semester_id uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $f$
declare a uuid:=auth.uid(); result jsonb; college uuid;
begin
 if a is null or not public.is_active_university_member() then raise exception using errcode='42501',message='forbidden'; end if;
 select college_id into college from public.profiles where id=a;
 if not exists(select 1 from public.semesters where id=p_semester_id and is_active) then raise exception using errcode='22023',message='invalid_semester'; end if;
 select jsonb_build_object(
 'departments',coalesce((select jsonb_agg(jsonb_build_object('id',d.id,'name_en',d.name_en,'name_ar',d.name_ar,'college_id',d.college_id) order by d.name_en) from public.departments d where d.is_active and d.college_id=college and public.s1_can_manage_academic_scope(d.college_id,d.id,null)),'[]'::jsonb),
 'courses',coalesce((select jsonb_agg(jsonb_build_object('id',c.id,'department_id',d.id,'college_id',d.college_id,'code',c.code,'name_en',c.name_en,'name_ar',c.name_ar) order by c.code) from public.courses c join public.departments d on d.id=c.department_id where c.is_active and d.is_active and d.college_id=college and (c.semester_id=p_semester_id or exists(select 1 from public.course_sections cs where cs.course_id=c.id and cs.semester_id=p_semester_id)) and public.s1_can_manage_academic_scope(d.college_id,d.id,c.id)),'[]'::jsonb),
 'programs',coalesce((select jsonb_agg(jsonb_build_object('id',p.id,'department_id',p.supervising_department_id,'name_en',p.name_en,'name_ar',p.name_ar) order by p.name_en) from private.schedule_academic_programs p where p.college_id=college and (public.s1_can_manage_academic_scope(college,p.supervising_department_id,null) or exists(select 1 from public.courses c join public.departments d on d.id=c.department_id where d.college_id=college and c.is_active and public.s1_can_manage_academic_scope(college,d.id,c.id)))),'[]'::jsonb),
 'supports_attachments',true,
 'study_levels',to_jsonb(array(select generate_series(1,10)))
 ) into result;
 return result;
end $f$;
