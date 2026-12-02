create table private.academic_project_settings (
 project_id uuid primary key references public.department_projects(id) on delete cascade,
 college_id uuid not null references public.colleges(id),
 semester_id uuid not null references public.semesters(id),
 course_id uuid references public.courses(id),
 program_id uuid references private.schedule_academic_programs(id),
 study_level smallint not null check(study_level between 1 and 8),
 project_kind text not null check(project_kind in ('course','specialization','graduation','general')),
 team_scope text not null check(team_scope in ('same_section','same_group','same_specialization','same_college')),
 min_members integer not null check(min_members between 1 and 50),
 max_members integer not null check(max_members between min_members and 50),
 requirements text not null,
 deliverables jsonb not null check(jsonb_typeof(deliverables)='array'),
 rubric jsonb not null check(jsonb_typeof(rubric)='array'),
 opens_at timestamptz not null,
 team_deadline timestamptz not null,
 submission_deadline timestamptz not null,
 lifecycle text not null default 'draft' check(lifecycle in ('draft','published','closed','cancelled')),
 created_by uuid not null references public.profiles(id),
 check(opens_at < team_deadline and team_deadline <= submission_deadline),
 check((project_kind='course')=(course_id is not null))
);
create index academic_project_settings_scope_idx on private.academic_project_settings(college_id,semester_id,study_level);
create index academic_project_settings_course_idx on private.academic_project_settings(course_id);
create index academic_project_settings_program_idx on private.academic_project_settings(program_id);
create index academic_project_settings_creator_idx on private.academic_project_settings(created_by);
create table private.academic_project_teams (
 id uuid primary key default gen_random_uuid(),
 project_id uuid not null references private.academic_project_settings(project_id) on delete cascade,
 leader_id uuid not null references public.profiles(id),
 name text not null check(length(trim(name)) between 1 and 100),
 status text not null default 'forming' check(status in ('forming','locked','submitted')),
 created_at timestamptz not null default now(),
 unique(id,project_id)
);
create index academic_project_teams_project_idx on private.academic_project_teams(project_id);
create index academic_project_teams_leader_idx on private.academic_project_teams(leader_id);
create table private.academic_project_members (
 project_id uuid not null,
 team_id uuid not null,
 student_id uuid not null references public.profiles(id),
 joined_at timestamptz not null default now(),
 primary key(project_id,student_id),
 foreign key(team_id,project_id) references private.academic_project_teams(id,project_id) on delete cascade
);
create index academic_project_members_team_idx on private.academic_project_members(team_id,project_id);
create index academic_project_members_student_idx on private.academic_project_members(student_id);
create table private.academic_project_invites (
 id uuid primary key default gen_random_uuid(),
 project_id uuid not null,
 team_id uuid not null,
 inviter_id uuid not null references public.profiles(id),
 invitee_id uuid not null references public.profiles(id),
 status text not null default 'pending' check(status in ('pending','accepted','declined','revoked','expired')),
 created_at timestamptz not null default now(),
 expires_at timestamptz not null,
 responded_at timestamptz,
 foreign key(team_id,project_id) references private.academic_project_teams(id,project_id) on delete cascade,
 check(inviter_id<>invitee_id)
);
create unique index academic_project_invites_pending_idx on private.academic_project_invites(team_id,invitee_id) where status='pending';
create index academic_project_invites_project_idx on private.academic_project_invites(project_id,invitee_id,status);
create index academic_project_invites_inbox_idx on private.academic_project_invites(invitee_id,status,created_at desc);
create index academic_project_invites_team_fk_idx on private.academic_project_invites(team_id,project_id);
create index academic_project_invites_inviter_idx on private.academic_project_invites(inviter_id);
create table private.academic_project_invite_limits (
 actor_id uuid primary key references public.profiles(id),
 hour_start timestamptz not null,
 attempts int not null check(attempts>=0)
);
create table private.academic_project_audit (
 id uuid primary key default gen_random_uuid(),
 project_id uuid not null references private.academic_project_settings(project_id) on delete cascade,
 actor_id uuid not null references public.profiles(id),
 action text not null,
 detail jsonb not null default '{}',
 created_at timestamptz not null default clock_timestamp()
);
create index academic_project_audit_scope_idx on private.academic_project_audit(project_id,created_at desc);
create index academic_project_audit_actor_idx on private.academic_project_audit(actor_id);
create table private.academic_project_submissions (
 id uuid primary key default gen_random_uuid(),
 project_id uuid not null,
 team_id uuid not null,
 version int not null check(version>0),
 submitted_by uuid not null references public.profiles(id),
 answers jsonb not null check(jsonb_typeof(answers)='object'),
 submitted_at timestamptz not null default clock_timestamp(),
 feedback text,
 grade numeric check(grade>=0),
 reviewed_by uuid references public.profiles(id),
 reviewed_at timestamptz,
 unique(team_id,version),
 foreign key(team_id,project_id) references private.academic_project_teams(id,project_id) on delete cascade
);
create index academic_project_submissions_project_idx on private.academic_project_submissions(project_id,team_id);
create index academic_project_submissions_author_idx on private.academic_project_submissions(submitted_by);
create index academic_project_submissions_reviewer_idx on private.academic_project_submissions(reviewed_by);
do $b$ declare t text; begin
 foreach t in array array['academic_project_settings','academic_project_teams','academic_project_members','academic_project_invites','academic_project_invite_limits','academic_project_audit','academic_project_submissions'] loop
 execute format('alter table private.%I enable row level security',t);
 execute format('revoke all on private.%I from public,anon,authenticated',t);
 end loop;
end $b$;

create function private.ap_can_manage(p_project uuid) returns boolean
language sql stable security definer set search_path='' as $f$
 select auth.uid() is not null and public.is_active_university_member() and exists(
 select 1 from private.academic_project_settings s join public.department_projects p on p.id=s.project_id
 where p.id=p_project and public.s1_can_manage_academic_scope(s.college_id,p.department_id,s.course_id));
$f$;

create function private.ap_student_eligible(p_project uuid,p_student uuid) returns boolean
language sql stable security definer set search_path='' as $f$
 select exists(
 select 1 from private.academic_project_settings s
 join public.semesters term on term.id=s.semester_id and term.is_active
 join public.profiles u on u.id=p_student and u.college_id=s.college_id and u.is_active and not u.is_banned and u.deleted_at is null
 join private.student_academic_year_status y on y.student_id=u.id and y.academic_year=term.academic_year and y.study_level=s.study_level
 where s.project_id=p_project
 and exists(select 1 from public.user_roles ur join public.role_definitions rd on rd.id=ur.role_id
 where ur.user_id=u.id and rd.is_active and rd.code in ('student','regular_student','freshman','class_representative') and ur.granted_at<=now() and (ur.expires_at is null or ur.expires_at>now()))
 and (s.program_id is null or exists(select 1 from private.student_program_memberships m where m.student_id=u.id and m.academic_year=term.academic_year and m.program_id=s.program_id))
 and (s.course_id is null or exists(select 1 from public.student_course_registrations r where r.student_id=u.id and r.semester_id=s.semester_id and r.course_id=s.course_id) or exists(select 1 from public.enrollments e where e.student_id=u.id and e.semester_id=s.semester_id and e.course_id=s.course_id and e.status::text='approved'))
 );
$f$;

create function private.ap_team_match(p_project uuid,p_first uuid,p_second uuid) returns boolean
language sql stable security definer set search_path='' as $f$
 select coalesce((select case s.team_scope
 when 'same_college' then true
 when 'same_specialization' then exists(select 1 from private.student_program_memberships a join private.student_program_memberships b on a.academic_year=b.academic_year and a.program_id=b.program_id join public.semesters t on t.academic_year=a.academic_year where a.student_id=p_first and b.student_id=p_second and t.id=s.semester_id)
 else exists(select 1 from public.student_registrations a join public.student_registrations b on a.semester_id=b.semester_id and a.registration_group_id=b.registration_group_id where a.student_id=p_first and b.student_id=p_second and a.semester_id=s.semester_id and a.registration_group_id is not null and (s.team_scope='same_group' or (a.registration_section_id is not null and a.registration_section_id=b.registration_section_id)))
 end from private.academic_project_settings s where s.project_id=p_project),false);
$f$;

create function private.ap_can_read_legacy_row(p_project uuid) returns boolean
language sql stable security definer set search_path='' as $f$
 select not exists(select 1 from private.academic_project_settings s where s.project_id=p_project)
 or private.ap_can_manage(p_project)
 or (auth.uid() is not null and exists(select 1 from private.academic_project_settings s where s.project_id=p_project and s.lifecycle in ('published','closed') and s.opens_at<=now()) and private.ap_student_eligible(p_project,auth.uid()));
$f$;
revoke all on function private.ap_can_manage(uuid),private.ap_student_eligible(uuid,uuid),private.ap_team_match(uuid,uuid,uuid),private.ap_can_read_legacy_row(uuid) from public,anon,authenticated;
grant execute on function private.ap_can_read_legacy_row(uuid) to authenticated;
create policy academic_project_managed_visibility on public.department_projects as restrictive for select to authenticated using (private.ap_can_read_legacy_row(id));

create function public.save_academic_project(p_project_id uuid,p_department_id uuid,p_semester_id uuid,p_course_id uuid,p_program_id uuid,p_study_level integer,p_project_kind text,p_title_en text,p_title_ar text,p_description text,p_team_scope text,p_min_members integer,p_max_members integer,p_requirements text,p_deliverables jsonb,p_rubric jsonb,p_opens_at timestamptz,p_team_deadline timestamptz,p_submission_deadline timestamptz) returns uuid
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); c uuid; idv uuid:=p_project_id; old private.academic_project_settings%rowtype;
begin
 select college_id into c from public.departments where id=p_department_id and is_active;
 if a is null or c is null or not public.is_active_university_member() or not public.s1_can_manage_academic_scope(c,p_department_id,p_course_id) then raise exception using errcode='42501',message='forbidden'; end if;
 if p_project_kind is null or p_project_kind not in ('course','specialization','graduation','general') or ((p_project_kind='course')<>(p_course_id is not null)) or
 p_team_scope is null or p_team_scope not in ('same_section','same_group','same_specialization','same_college') or
 p_study_level is null or p_study_level not between 1 and 8 or p_min_members is null or p_max_members is null or p_min_members<1 or p_max_members>50 or p_min_members>p_max_members or
 p_title_en is null or length(trim(p_title_en)) not between 1 and 250 or p_title_ar is null or length(trim(p_title_ar)) not between 1 and 250 or
 length(coalesce(p_description,''))>20000 or p_requirements is null or length(p_requirements)>20000 or
 p_opens_at is null or p_team_deadline is null or p_submission_deadline is null or not isfinite(p_opens_at) or not isfinite(p_team_deadline) or not isfinite(p_submission_deadline) or p_opens_at>=p_team_deadline or p_team_deadline>p_submission_deadline or
 not exists(select 1 from public.semesters where id=p_semester_id and is_active) or
 (p_course_id is not null and not exists(select 1 from public.courses x where x.id=p_course_id and x.department_id=p_department_id and x.is_active and (x.semester_id=p_semester_id or exists(select 1 from public.course_sections cs where cs.course_id=x.id and cs.semester_id=p_semester_id)))) or
 (p_program_id is not null and not exists(select 1 from private.schedule_academic_programs p where p.id=p_program_id and p.college_id=c and p.supervising_department_id=p_department_id))
 then raise exception using errcode='22023',message='invalid_project_configuration'; end if;
 if p_deliverables is null or jsonb_typeof(p_deliverables)<>'array' or p_rubric is null or jsonb_typeof(p_rubric)<>'array' then raise exception using errcode='22023',message='invalid_project_requirements'; end if;
 if jsonb_array_length(p_deliverables)>30 or jsonb_array_length(p_rubric)>30 or length(p_deliverables::text)>50000 or length(p_rubric::text)>50000 then raise exception using errcode='22023',message='invalid_project_requirements'; end if;
 if exists(select 1 from jsonb_array_elements(p_deliverables) d where jsonb_typeof(d)<>'object' or coalesce(d->>'id','') !~ '^[a-zA-Z0-9_-]{1,64}$' or length(trim(coalesce(d->>'title',''))) not between 1 and 250 or coalesce(d->>'kind','') not in ('text','link','file') or jsonb_typeof(d->'required') is distinct from 'boolean') or
 (select count(*) from jsonb_array_elements(p_deliverables))<>(select count(distinct d->>'id') from jsonb_array_elements(p_deliverables) d)
 then raise exception using errcode='22023',message='invalid_project_deliverables'; end if;
 if idv is null then
 insert into public.department_projects(department_id,title_en,title_ar,description_en,description_ar,status) values(p_department_id,trim(p_title_en),trim(p_title_ar),p_description,p_description,'paused') returning id into idv;
 insert into private.academic_project_settings(project_id,college_id,semester_id,course_id,program_id,study_level,project_kind,team_scope,min_members,max_members,requirements,deliverables,rubric,opens_at,team_deadline,submission_deadline,created_by)
 values(idv,c,p_semester_id,p_course_id,p_program_id,p_study_level,p_project_kind,p_team_scope,p_min_members,p_max_members,p_requirements,p_deliverables,p_rubric,p_opens_at,p_team_deadline,p_submission_deadline,a);
 else
 select * into old from private.academic_project_settings where project_id=idv for update;
 if not found or not private.ap_can_manage(idv) then raise exception using errcode='42501',message='forbidden'; end if;
 if old.lifecycle<>'draft' then raise exception using errcode='P0001',message='project_configuration_locked'; end if;
 update public.department_projects set department_id=p_department_id,title_en=trim(p_title_en),title_ar=trim(p_title_ar),description_en=p_description,description_ar=p_description,updated_at=now() where id=idv;
 update private.academic_project_settings set college_id=c,semester_id=p_semester_id,course_id=p_course_id,program_id=p_program_id,study_level=p_study_level,project_kind=p_project_kind,team_scope=p_team_scope,min_members=p_min_members,max_members=p_max_members,requirements=p_requirements,deliverables=p_deliverables,rubric=p_rubric,opens_at=p_opens_at,team_deadline=p_team_deadline,submission_deadline=p_submission_deadline where project_id=idv;
 end if;
 insert into private.academic_project_audit(project_id,actor_id,action) values(idv,a,case when p_project_id is null then 'created' else 'edited' end);
 return idv;
end $f$;

create function public.set_academic_project_lifecycle(p_project_id uuid,p_action text) returns text
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); s private.academic_project_settings%rowtype; next_state text;
begin
 select * into s from private.academic_project_settings where project_id=p_project_id for update;
 if not found or not private.ap_can_manage(p_project_id) then raise exception using errcode='42501',message='forbidden'; end if;
 if p_action='publish' and s.lifecycle='draft' and s.team_deadline>clock_timestamp() then next_state:='published';
 elsif p_action='close' and s.lifecycle='published' then next_state:='closed';
 elsif p_action='cancel' and s.lifecycle in ('draft','published') then next_state:='cancelled';
 else raise exception using errcode='22023',message='invalid_project_transition'; end if;
 update private.academic_project_settings set lifecycle=next_state where project_id=p_project_id;
 update public.department_projects set status=case next_state when 'published' then 'active' when 'closed' then 'completed' else 'cancelled' end,updated_at=now() where id=p_project_id;
 if next_state in ('closed','cancelled') then update private.academic_project_invites set status='revoked',responded_at=clock_timestamp() where project_id=p_project_id and status='pending'; end if;
 insert into private.academic_project_audit(project_id,actor_id,action) values(p_project_id,a,next_state);
 return next_state;
end $f$;

create function public.list_academic_projects(p_semester_id uuid default null,p_limit integer default 50,p_offset integer default 0) returns jsonb
language plpgsql stable security definer set search_path='' as $f$
declare a uuid:=auth.uid(); result jsonb;
begin
 if a is null or not public.is_active_university_member() then raise exception using errcode='42501',message='forbidden'; end if;
 if p_limit is null or p_limit not between 1 and 100 or p_offset is null or p_offset<0 then raise exception using errcode='22023',message='invalid_pagination'; end if;
 select coalesce(jsonb_agg(x.item order by x.created_at desc,x.id),'[]') into result from (
 select p.id,p.created_at,jsonb_build_object('id',p.id,'title_en',p.title_en,'title_ar',p.title_ar,'description',p.description_en,'department_id',p.department_id,'college_id',s.college_id,'semester_id',s.semester_id,'course_id',s.course_id,'course_code',c.code,'course_name_en',c.name_en,'course_name_ar',c.name_ar,'program_id',s.program_id,'study_level',s.study_level,'project_kind',s.project_kind,'team_scope',s.team_scope,'min_members',s.min_members,'max_members',s.max_members,'requirements',s.requirements,'deliverables',s.deliverables,'rubric',s.rubric,'opens_at',s.opens_at,'team_deadline',s.team_deadline,'submission_deadline',s.submission_deadline,'lifecycle',s.lifecycle,'can_manage',private.ap_can_manage(p.id),'my_team_id',(select m.team_id from private.academic_project_members m where m.project_id=p.id and m.student_id=a),'server_now',clock_timestamp()) item
 from public.department_projects p join private.academic_project_settings s on s.project_id=p.id left join public.courses c on c.id=s.course_id
 where (p_semester_id is null or s.semester_id=p_semester_id) and (private.ap_can_manage(p.id) or (s.lifecycle in ('published','closed') and s.opens_at<=now() and private.ap_student_eligible(p.id,a)))
 order by p.created_at desc,p.id limit p_limit offset p_offset) x;
 return result;
end $f$;

create function public.create_academic_project_team(p_project_id uuid,p_name text) returns uuid
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); s private.academic_project_settings%rowtype; tid uuid;
begin
 select * into s from private.academic_project_settings where project_id=p_project_id for update;
 if a is null or not found or not private.ap_student_eligible(p_project_id,a) then raise exception using errcode='42501',message='forbidden'; end if;
 if s.lifecycle<>'published' or clock_timestamp()<s.opens_at or clock_timestamp()>=s.team_deadline then raise exception using errcode='P0001',message='team_registration_closed'; end if;
 if p_name is null or length(trim(p_name)) not between 1 and 100 then raise exception using errcode='22023',message='invalid_team_name'; end if;
 if not private.ap_team_match(p_project_id,a,a) then raise exception using errcode='P0001',message='academic_scope_unavailable'; end if;
 if exists(select 1 from private.academic_project_members where project_id=p_project_id and student_id=a) then raise exception using errcode='P0001',message='already_in_team'; end if;
 insert into private.academic_project_teams(project_id,leader_id,name) values(p_project_id,a,trim(p_name)) returning id into tid;
 insert into private.academic_project_members(project_id,team_id,student_id) values(p_project_id,tid,a);
 update private.academic_project_invites set status='revoked',responded_at=clock_timestamp() where project_id=p_project_id and invitee_id=a and status='pending';
 insert into private.academic_project_audit(project_id,actor_id,action,detail) values(p_project_id,a,'team_created',jsonb_build_object('team_id',tid));
 return tid;
end $f$;

create function public.invite_academic_project_student(p_team_id uuid,p_student_number text) returns jsonb
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); pid uuid; s private.academic_project_settings%rowtype; t private.academic_project_teams%rowtype; target uuid; matches int; inv uuid; attempts int; ts timestamptz:=clock_timestamp();
begin
 select project_id into pid from private.academic_project_teams where id=p_team_id and leader_id=a;
 if a is null or pid is null then raise exception using errcode='42501',message='forbidden'; end if;
 select * into s from private.academic_project_settings where project_id=pid for update;
 select * into t from private.academic_project_teams where id=p_team_id;
 if t.leader_id<>a or not private.ap_student_eligible(pid,a) then raise exception using errcode='42501',message='forbidden'; end if;
 if s.lifecycle<>'published' or t.status<>'forming' or ts<s.opens_at or ts>=s.team_deadline then raise exception using errcode='P0001',message='team_registration_closed'; end if;
 if (select count(*) from private.academic_project_members where team_id=p_team_id)>=s.max_members then raise exception using errcode='P0001',message='team_full'; end if;
 insert into private.academic_project_invite_limits as l(actor_id,hour_start,attempts) values(a,ts,1)
 on conflict(actor_id) do update set attempts=case when l.hour_start+interval '1 hour'<=ts then 1 else l.attempts+1 end,hour_start=case when l.hour_start+interval '1 hour'<=ts then ts else l.hour_start end returning l.attempts into attempts;
 if attempts>20 then return jsonb_build_object('status','rate_limited'); end if;
 if p_student_number is null or length(trim(p_student_number)) not between 1 and 64 then return jsonb_build_object('status','unavailable'); end if;
 select count(*),(array_agg(u.id))[1] into matches,target from public.profiles u where u.student_id=trim(p_student_number) and u.college_id=s.college_id and u.is_active and not u.is_banned and u.deleted_at is null;
 if matches<>1 or target=a or not private.ap_student_eligible(pid,target) or exists(select 1 from private.academic_project_members m where m.project_id=pid and m.student_id=target) or exists(select 1 from private.academic_project_members m where m.team_id=p_team_id and (not private.ap_student_eligible(pid,m.student_id) or not private.ap_team_match(pid,m.student_id,target))) then return jsonb_build_object('status','unavailable'); end if;
 update private.academic_project_invites set status='expired',responded_at=ts where team_id=p_team_id and invitee_id=target and status='pending' and expires_at<=ts;
 select id into inv from private.academic_project_invites where team_id=p_team_id and invitee_id=target and status='pending';
 if inv is not null then return jsonb_build_object('status','pending','invitation_id',inv); end if;
 insert into private.academic_project_invites(project_id,team_id,inviter_id,invitee_id,expires_at) values(pid,p_team_id,a,target,least(s.team_deadline,ts+interval '48 hours')) returning id into inv;
 insert into public.notifications(user_id,title,title_ar,message,message_ar,type,action_url,metadata) values(target,'Project team invitation','دعوة للانضمام إلى فريق مشروع','You have a new academic project team invitation.','لديك دعوة جديدة للانضمام إلى فريق مشروع أكاديمي.','info','/specialization-projects',jsonb_build_object('project_id',pid,'invitation_id',inv));
 insert into private.academic_project_audit(project_id,actor_id,action,detail) values(pid,a,'invited',jsonb_build_object('invitation_id',inv,'team_id',p_team_id));
 return jsonb_build_object('status','pending','invitation_id',inv);
end $f$;

create function public.respond_academic_project_invitation(p_invitation_id uuid,p_accept boolean) returns text
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); pid uuid; s private.academic_project_settings%rowtype; i private.academic_project_invites%rowtype; t private.academic_project_teams%rowtype; ts timestamptz:=clock_timestamp(); outcome text;
begin
 select project_id into pid from private.academic_project_invites where id=p_invitation_id and invitee_id=a;
 if a is null or pid is null or not public.is_active_university_member() then raise exception using errcode='42501',message='forbidden'; end if;
 if p_accept is null then raise exception using errcode='22023',message='invalid_response'; end if;
 select * into s from private.academic_project_settings where project_id=pid for update;
 select * into i from private.academic_project_invites where id=p_invitation_id;
 if i.status<>'pending' then return i.status; end if;
 select * into t from private.academic_project_teams where id=i.team_id;
 if not p_accept then outcome:='declined';
 elsif ts>=i.expires_at or ts>=s.team_deadline or s.lifecycle<>'published' then outcome:='expired';
 elsif t.status<>'forming' or not private.ap_student_eligible(pid,a) or exists(select 1 from private.academic_project_members where project_id=pid and student_id=a) or (select count(*) from private.academic_project_members where team_id=t.id)>=s.max_members or exists(select 1 from private.academic_project_members m where m.team_id=t.id and (not private.ap_student_eligible(pid,m.student_id) or not private.ap_team_match(pid,m.student_id,a))) then outcome:='revoked';
 else
 insert into private.academic_project_members(project_id,team_id,student_id) values(pid,t.id,a);
 outcome:='accepted';
 update private.academic_project_invites set status='revoked',responded_at=ts where project_id=pid and invitee_id=a and id<>p_invitation_id and status='pending';
 end if;
 update private.academic_project_invites set status=outcome,responded_at=ts where id=p_invitation_id;
 insert into public.notifications(user_id,title,title_ar,message,message_ar,type,action_url,metadata) values(i.inviter_id,'Project invitation response','رد على دعوة المشروع','An invitation status has changed.','تم تحديث حالة إحدى دعوات الفريق.','info','/specialization-projects',jsonb_build_object('project_id',pid,'invitation_id',i.id,'status',outcome));
 insert into private.academic_project_audit(project_id,actor_id,action,detail) values(pid,a,'invitation_'||outcome,jsonb_build_object('invitation_id',i.id,'team_id',i.team_id));
 return outcome;
end $f$;

create function public.get_my_academic_project_invitations() returns jsonb
language plpgsql stable security definer set search_path='' as $f$
declare a uuid:=auth.uid(); result jsonb;
begin
 if a is null or not public.is_active_university_member() then raise exception using errcode='42501',message='forbidden'; end if;
 select coalesce(jsonb_agg(x.item order by x.created_at desc),'[]') into result from (
 select i.created_at,jsonb_build_object('id',i.id,'project_id',i.project_id,'project_title_en',p.title_en,'project_title_ar',p.title_ar,'team_id',i.team_id,'team_name',t.name,'inviter_name',u.full_name,'status',case when i.status='pending' and i.expires_at<=now() then 'expired' else i.status end,'expires_at',i.expires_at,'created_at',i.created_at) item
 from private.academic_project_invites i join private.academic_project_teams t on t.id=i.team_id join public.department_projects p on p.id=i.project_id join public.profiles u on u.id=i.inviter_id
 where i.invitee_id=a and private.ap_student_eligible(i.project_id,a) order by i.created_at desc limit 100) x;
 return result;
end $f$;

create function public.get_academic_project_teams(p_project_id uuid,p_limit integer default 50,p_offset integer default 0) returns jsonb
language plpgsql stable security definer set search_path='' as $f$
declare a uuid:=auth.uid(); manager boolean; result jsonb;
begin
 manager:=private.ap_can_manage(p_project_id);
 if a is null or (not manager and not private.ap_student_eligible(p_project_id,a)) then raise exception using errcode='42501',message='forbidden'; end if;
 if p_limit is null or p_limit not between 1 and 100 or p_offset is null or p_offset<0 then raise exception using errcode='22023',message='invalid_pagination'; end if;
 select coalesce(jsonb_agg(x.item order by x.created_at,x.id),'[]') into result from (
 select t.id,t.created_at,jsonb_build_object('id',t.id,'project_id',t.project_id,'name',t.name,'leader_id',t.leader_id,'status',t.status,'members',(select coalesce(jsonb_agg(jsonb_build_object('id',u.id,'full_name',u.full_name,'full_name_ar',u.full_name_ar,'student_number',u.student_id,'is_leader',u.id=t.leader_id) order by m.joined_at),'[]') from private.academic_project_members m join public.profiles u on u.id=m.student_id where m.team_id=t.id),'invitations',case when manager or t.leader_id=a then (select coalesce(jsonb_agg(jsonb_build_object('id',i.id,'status',case when i.status='pending' and i.expires_at<=now() then 'expired' else i.status end,'expires_at',i.expires_at,'invitee_name',u.full_name) order by i.created_at desc),'[]') from private.academic_project_invites i join public.profiles u on u.id=i.invitee_id where i.team_id=t.id) else '[]'::jsonb end) item
 from private.academic_project_teams t where t.project_id=p_project_id and (manager or exists(select 1 from private.academic_project_members m where m.team_id=t.id and m.student_id=a)) order by t.created_at,t.id limit p_limit offset p_offset) x;
 return result;
end $f$;

create function public.manage_academic_project_team(p_team_id uuid,p_action text,p_target_id uuid default null) returns text
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); pid uuid; s private.academic_project_settings%rowtype; t private.academic_project_teams%rowtype; n int; target uuid;
begin
 select project_id into pid from private.academic_project_teams where id=p_team_id;
 if a is null or pid is null or not private.ap_student_eligible(pid,a) then raise exception using errcode='42501',message='forbidden'; end if;
 select * into s from private.academic_project_settings where project_id=pid for update;
 select * into t from private.academic_project_teams where id=p_team_id;
 if not exists(select 1 from private.academic_project_members where team_id=p_team_id and student_id=a) then raise exception using errcode='42501',message='forbidden'; end if;
 if s.lifecycle<>'published' or t.status<>'forming' or clock_timestamp()>=s.team_deadline then raise exception using errcode='P0001',message='team_registration_closed'; end if;
 if p_action='lock' then
 if t.leader_id<>a then raise exception using errcode='42501',message='forbidden'; end if;
 select count(*) into n from private.academic_project_members where team_id=t.id;
 if n<s.min_members or n>s.max_members or exists(select 1 from private.academic_project_members m where m.team_id=t.id and (not private.ap_student_eligible(pid,m.student_id) or not private.ap_team_match(pid,a,m.student_id))) then raise exception using errcode='P0001',message='team_requirements_not_met'; end if;
 update private.academic_project_teams set status='locked' where id=t.id;
 update private.academic_project_invites set status='revoked',responded_at=clock_timestamp() where team_id=t.id and status='pending';
 elsif p_action='revoke_invite' then
 if t.leader_id<>a then raise exception using errcode='42501',message='forbidden'; end if;
 update private.academic_project_invites set status='revoked',responded_at=clock_timestamp() where id=p_target_id and team_id=t.id and status='pending';
 if not found then raise exception using errcode='22023',message='invalid_invitation'; end if;
 elsif p_action in ('leave','remove_member') then
 target:=case when p_action='leave' then a else p_target_id end;
 if (p_action='remove_member' and t.leader_id<>a) or target=t.leader_id then raise exception using errcode='42501',message='forbidden'; end if;
 delete from private.academic_project_members where team_id=t.id and student_id=target;
 if not found then raise exception using errcode='22023',message='invalid_member'; end if;
 elsif p_action='transfer_leader' then
 if t.leader_id<>a or not exists(select 1 from private.academic_project_members where team_id=t.id and student_id=p_target_id) then raise exception using errcode='42501',message='forbidden'; end if;
 update private.academic_project_teams set leader_id=p_target_id where id=t.id;
 else raise exception using errcode='22023',message='invalid_team_action'; end if;
 insert into private.academic_project_audit(project_id,actor_id,action,detail) values(pid,a,p_action,jsonb_build_object('team_id',t.id,'target_id',p_target_id));
 return 'ok';
end $f$;

create function public.submit_academic_project(p_team_id uuid,p_answers jsonb) returns uuid
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); pid uuid; s private.academic_project_settings%rowtype; t private.academic_project_teams%rowtype; sid uuid; v int; n int;
begin
 select project_id into pid from private.academic_project_teams where id=p_team_id and leader_id=a;
 if a is null or pid is null or not private.ap_student_eligible(pid,a) then raise exception using errcode='42501',message='forbidden'; end if;
 select * into s from private.academic_project_settings where project_id=pid for update;
 select * into t from private.academic_project_teams where id=p_team_id;
 if t.leader_id<>a or t.status not in ('locked','submitted') or s.lifecycle<>'published' or clock_timestamp()>=s.submission_deadline then raise exception using errcode='P0001',message='submission_unavailable'; end if;
 select count(*) into n from private.academic_project_members where team_id=t.id;
 if n<s.min_members or n>s.max_members or exists(select 1 from private.academic_project_members m where m.team_id=t.id and (not private.ap_student_eligible(pid,m.student_id) or not private.ap_team_match(pid,a,m.student_id))) then raise exception using errcode='P0001',message='team_requirements_not_met'; end if;
 if p_answers is null or jsonb_typeof(p_answers)<>'object' or length(p_answers::text)>100000 then raise exception using errcode='22023',message='invalid_submission'; end if;
 -- File requirements cannot be satisfied with an unverified path or URL.
 if exists(select 1 from jsonb_array_elements(s.deliverables) d where (d->>'kind'='file' and (d->>'required')::boolean) or ((d->>'required')::boolean and length(trim(coalesce(p_answers->>(d->>'id'),'')))=0)) then raise exception using errcode='P0001',message='required_deliverable_missing'; end if;
 if exists(select 1 from jsonb_each(p_answers) x where jsonb_typeof(x.value)<>'string' or not exists(select 1 from jsonb_array_elements(s.deliverables) d where d->>'id'=x.key and d->>'kind' in ('text','link') and (d->>'kind'<>'link' or x.value#>>'{}' ~ '^https://[^[:space:]]+$'))) then raise exception using errcode='22023',message='invalid_submission'; end if;
 select coalesce(max(version),0)+1 into v from private.academic_project_submissions where team_id=t.id;
 insert into private.academic_project_submissions(project_id,team_id,version,submitted_by,answers) values(pid,t.id,v,a,p_answers) returning id into sid;
 update private.academic_project_teams set status='submitted' where id=t.id;
 insert into private.academic_project_audit(project_id,actor_id,action,detail) values(pid,a,'submitted',jsonb_build_object('submission_id',sid,'version',v));
 return sid;
end $f$;

create function public.get_academic_project_submissions(p_team_id uuid) returns jsonb
language plpgsql stable security definer set search_path='' as $f$
declare a uuid:=auth.uid(); pid uuid; result jsonb;
begin
 select project_id into pid from private.academic_project_teams where id=p_team_id;
 if a is null or pid is null or (not private.ap_can_manage(pid) and not (private.ap_student_eligible(pid,a) and exists(select 1 from private.academic_project_members where team_id=p_team_id and student_id=a))) then raise exception using errcode='42501',message='forbidden'; end if;
 select coalesce(jsonb_agg(to_jsonb(x) order by x.version desc),'[]') into result from (select * from private.academic_project_submissions where team_id=p_team_id order by version desc limit 100)x;
 return result;
end $f$;

do $b$ declare f record; begin
 for f in select p.oid::regprocedure::text sig from pg_proc p join pg_namespace n on n.oid=p.pronamespace where n.nspname='public' and p.proname=any(array['save_academic_project','set_academic_project_lifecycle','list_academic_projects','create_academic_project_team','invite_academic_project_student','respond_academic_project_invitation','get_my_academic_project_invitations','get_academic_project_teams','manage_academic_project_team','submit_academic_project','get_academic_project_submissions']) loop
 execute format('revoke all on function %s from public,anon,authenticated',f.sig);
 execute format('grant execute on function %s to authenticated',f.sig);
 end loop;
end $b$;
