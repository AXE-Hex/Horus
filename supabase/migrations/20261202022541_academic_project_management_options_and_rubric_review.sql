alter table private.academic_project_settings drop constraint academic_project_settings_study_level_check;
alter table private.academic_project_settings add constraint academic_project_settings_study_level_check check(study_level between 1 and 10);
alter table private.academic_project_teams drop constraint academic_project_teams_status_check;
alter table private.academic_project_teams add constraint academic_project_teams_status_check check(status in ('forming','locked','submitted','disbanded'));

do $b$
declare d text; n text;
begin
 select pg_get_functiondef('public.save_academic_project(uuid,uuid,uuid,uuid,uuid,integer,text,text,text,text,text,integer,integer,text,jsonb,jsonb,timestamptz,timestamptz,timestamptz)'::regprocedure) into d;
 n:=replace(d,'p_study_level not between 1 and 8','p_study_level not between 1 and 10');
 if n=d then raise exception 'expected study level predicate missing'; end if;
 d:=n;
 n:=replace(d,'p.supervising_department_id=p_department_id','(p_course_id is not null or p.supervising_department_id=p_department_id)');
 if n=d then raise exception 'expected program predicate missing'; end if;
 d:=n;
 n:=replace(d,'if idv is null then','if exists(select 1 from jsonb_array_elements(p_rubric) r where jsonb_typeof(r)<>''object'' or coalesce(r->>''id'','''') !~ ''^[a-zA-Z0-9_-]{1,64}$'' or length(trim(coalesce(r->>''title'',''''))) not between 1 and 250 or case when jsonb_typeof(r->''points'')=''number'' then (r->>''points'')::numeric not between 0.01 and 10000 else true end) or (select count(*) from jsonb_array_elements(p_rubric))<>(select count(distinct r->>''id'') from jsonb_array_elements(p_rubric) r) then raise exception using errcode=''22023'',message=''invalid_project_rubric''; end if;
 if idv is null then');
 if n=d then raise exception 'expected save branch missing'; end if;
 execute n;
 select pg_get_functiondef('public.invite_academic_project_student(uuid,text)'::regprocedure) into d;
 n:=replace(d,'select * into t from private.academic_project_teams where id=p_team_id;','ts:=clock_timestamp(); select * into t from private.academic_project_teams where id=p_team_id;');
 if n=d then raise exception 'expected invite lock missing'; end if; execute n;
 select pg_get_functiondef('public.respond_academic_project_invitation(uuid,boolean)'::regprocedure) into d;
 n:=replace(d,'select * into i from private.academic_project_invites where id=p_invitation_id;','ts:=clock_timestamp(); select * into i from private.academic_project_invites where id=p_invitation_id;');
 if n=d then raise exception 'expected response lock missing'; end if; execute n;
 select pg_get_functiondef('public.manage_academic_project_team(uuid,text,uuid)'::regprocedure) into d;
 n:=replace(d,'elsif p_action=''revoke_invite'' then','elsif p_action=''disband'' then
 if t.leader_id<>a then raise exception using errcode=''42501'',message=''forbidden''; end if;
 update private.academic_project_teams set status=''disbanded'' where id=t.id;
 update private.academic_project_invites set status=''revoked'',responded_at=clock_timestamp() where team_id=t.id and status=''pending'';
 delete from private.academic_project_members where team_id=t.id;
 elsif p_action=''revoke_invite'' then');
 if n=d then raise exception 'expected management branch missing'; end if; execute n;
end $b$;

create function public.get_academic_project_creation_options(p_semester_id uuid) returns jsonb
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
 'study_levels',to_jsonb(array(select generate_series(1,10)))
 ) into result;
 return result;
end $f$;
revoke all on function public.get_academic_project_creation_options(uuid) from public,anon,authenticated;
grant execute on function public.get_academic_project_creation_options(uuid) to authenticated;

create function public.review_academic_project_submission(p_submission_id uuid,p_scores jsonb,p_feedback text) returns jsonb
language plpgsql security definer set search_path='' as $f$
declare a uuid:=auth.uid(); pid uuid; s private.academic_project_settings%rowtype; sub private.academic_project_submissions%rowtype; earned numeric; total numeric;
begin
 select project_id into pid from private.academic_project_submissions where id=p_submission_id;
 if a is null or pid is null or not private.ap_can_manage(pid) then raise exception using errcode='42501',message='forbidden'; end if;
 select * into s from private.academic_project_settings where project_id=pid for update;
 select * into sub from private.academic_project_submissions where id=p_submission_id;
 if s.lifecycle not in ('published','closed') then raise exception using errcode='P0001',message='review_unavailable'; end if;
 if p_scores is null or jsonb_typeof(p_scores)<>'object' or length(p_scores::text)>30000 or length(coalesce(p_feedback,''))>20000 then raise exception using errcode='22023',message='invalid_project_review'; end if;
 if exists(select 1 from jsonb_array_elements(s.rubric) r where jsonb_typeof(p_scores->(r->>'id')) is distinct from 'number' or case when jsonb_typeof(p_scores->(r->>'id'))='number' then (p_scores->>(r->>'id'))::numeric not between 0 and (r->>'points')::numeric else true end) or exists(select 1 from jsonb_each(p_scores) x where not exists(select 1 from jsonb_array_elements(s.rubric) r where r->>'id'=x.key)) then raise exception using errcode='22023',message='invalid_project_scores'; end if;
 select coalesce(sum((r->>'points')::numeric),0),coalesce(sum((p_scores->>(r->>'id'))::numeric),0) into total,earned from jsonb_array_elements(s.rubric) r;
 update private.academic_project_submissions set grade=case when total=0 then null else earned end,feedback=p_feedback,reviewed_by=a,reviewed_at=clock_timestamp() where id=p_submission_id;
 insert into private.academic_project_audit(project_id,actor_id,action,detail) values(pid,a,'reviewed',jsonb_build_object('submission_id',p_submission_id,'scores',p_scores,'earned',earned,'maximum',total));
 insert into public.notifications(user_id,title,title_ar,message,message_ar,type,action_url,metadata)
 select m.student_id,'Project reviewed','تم تقييم المشروع','Your project submission has been reviewed.','تمت مراجعة تسليم مشروعك.','info','/specialization-projects',jsonb_build_object('project_id',pid,'submission_id',p_submission_id) from private.academic_project_members m where m.team_id=sub.team_id;
 return jsonb_build_object('submission_id',p_submission_id,'earned',earned,'maximum',total);
end $f$;
revoke all on function public.review_academic_project_submission(uuid,jsonb,text) from public,anon,authenticated;
grant execute on function public.review_academic_project_submission(uuid,jsonb,text) to authenticated;
