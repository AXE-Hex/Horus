
alter table private.academic_exam_group_drafts
 add column workflow_status text not null default 'draft' check(workflow_status in('draft','submitted','returned','approved')),
 add column submitted_by uuid references public.profiles(id) on delete restrict,
 add column approved_by uuid references public.profiles(id) on delete restrict,
 add column approved_at timestamptz,
 add column review_comment text,
 add constraint academic_exam_approval_metadata check((workflow_status='approved')=(approved_by is not null and approved_at is not null));
alter table public.exam_schedules add column registration_group_id uuid references public.registration_groups(id) on delete restrict;
create unique index exam_schedules_group_course_type_uidx on public.exam_schedules(registration_group_id,course_id,exam_type) where registration_group_id is not null;
create table private.academic_exam_workflow_audit(
 id bigint generated always as identity primary key,
 draft_id uuid not null,
 actor_id uuid references public.profiles(id) on delete restrict,
 operation text not null check(operation in('INSERT','UPDATE')),
 previous_state jsonb,
 new_state jsonb not null,
 occurred_at timestamptz not null default clock_timestamp()
);
alter table private.academic_exam_workflow_audit enable row level security;
revoke all on private.academic_exam_workflow_audit from public,anon,authenticated;
create function private.s1_audit_exam_workflow() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into private.academic_exam_workflow_audit(draft_id,actor_id,operation,previous_state,new_state)
 values(new.id,auth.uid(),TG_OP,case when TG_OP='UPDATE' then to_jsonb(old) else null end,to_jsonb(new));
 return new;
end $$;
revoke all on function private.s1_audit_exam_workflow() from public,anon,authenticated;
create trigger academic_exam_workflow_audit after insert or update on private.academic_exam_group_drafts for each row execute function private.s1_audit_exam_workflow();
create function private.s1_exam_can_prepare(p_group_id uuid,p_course_id uuid) returns boolean language sql stable security definer set search_path='' as $$
 select auth.uid() is not null and public.is_active_university_member() and public.has_permission('schedules.manage') and exists(
 select 1 from public.registration_groups g
 join public.semesters t on t.id=g.semester_id and t.is_active
 join public.colleges f on f.id=g.college_id and f.is_active
 join public.courses c on c.id=p_course_id and c.is_active and c.semester_id=g.semester_id
 join public.departments cd on cd.id=c.department_id and cd.college_id=g.college_id and cd.is_active
 join public.profiles actor on actor.id=auth.uid() and actor.college_id=g.college_id and actor.is_active and not actor.is_banned and actor.deleted_at is null
 where g.id=p_group_id
 and exists(select 1 from private.schedule_course_level_scope l where l.group_id=g.id and l.course_id=c.id)
 and (
 private.s1_timetable_is_manager(g.college_id)
 or (
 exists(select 1 from public.user_roles u join public.role_definitions rd on rd.id=u.role_id where u.user_id=actor.id and rd.code='department_head' and rd.is_active and u.granted_at<=now() and (u.expires_at is null or u.expires_at>now()))
 and exists(select 1 from public.departments dep where dep.id=actor.department_id and dep.college_id=g.college_id and dep.is_active and dep.hod_id=actor.id
 and (dep.id=c.department_id or exists(select 1 from private.schedule_group_effective_scope gs join private.schedule_academic_programs ap on ap.id=gs.program_id join private.schedule_course_level_scope l on l.group_id=gs.group_id and l.study_level=gs.study_level and l.course_id=c.id where gs.group_id=g.id and ap.supervising_department_id=dep.id)))
 )
 or (
 c.professor_id=actor.id and exists(select 1 from public.user_roles u join public.role_definitions rd on rd.id=u.role_id where u.user_id=actor.id and rd.code in('professor','lecturer') and rd.is_active and u.granted_at<=now() and (u.expires_at is null or u.expires_at>now()))
 and exists(select 1 from public.schedules s where s.registration_group_id=g.id and s.semester_id=g.semester_id and s.course_id=c.id and s.professor_id=actor.id and s.schedule_type='lecture')
 )
 )
 );
$$;
revoke all on function private.s1_exam_can_prepare(uuid,uuid) from public,anon,authenticated;
CREATE OR REPLACE FUNCTION public.save_academic_exam_group_draft(p_group_id uuid, p_course_id uuid, p_exam_type text, p_exam_date date, p_start_time time without time zone, p_end_time time without time zone, p_room_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare g public.registration_groups%rowtype; t public.semesters%rowtype; rm private.academic_rooms%rowtype; v_id uuid; v_kind text; existing_draft private.academic_exam_group_drafts%rowtype; v_updated_at timestamptz;
begin
 select * into g from public.registration_groups where id=p_group_id;
 if not found or not private.s1_exam_can_prepare(g.id,p_course_id) then raise exception using errcode='42501',message='forbidden'; end if;
 perform pg_advisory_xact_lock(hashtextextended('horus:s1:exam-planning',0));
 if not private.s1_exam_can_prepare(g.id,p_course_id) then raise exception using errcode='42501',message='forbidden'; end if;
 select * into existing_draft from private.academic_exam_group_drafts d where d.group_id=g.id and d.course_id=p_course_id and d.exam_type=p_exam_type;
 if existing_draft.id is not null and (existing_draft.workflow_status in ('submitted','approved') or exists(select 1 from public.exam_schedules e where e.id=existing_draft.id)) and not private.s1_timetable_is_manager(g.college_id) then raise exception using errcode='42501',message='exam_draft_locked_for_dean_review'; end if;
 select * into strict t from public.semesters where id=g.semester_id and is_active;
 if p_exam_type is null or p_exam_type not in ('midterm','final') or p_exam_date is null or p_exam_date<t.start_date or p_exam_date>t.end_date or p_start_time is null or p_end_time is null or p_start_time>=p_end_time then raise exception using errcode='22023',message='invalid_exam_draft_period'; end if;
 if not private.s1_schedule_course_matches_group(g.id,p_course_id) or not exists(select 1 from private.schedule_course_level_scope l where l.group_id=g.id and l.course_id=p_course_id) then raise exception 'exam_course_outside_group_scope'; end if;
 select k.term_kind into v_kind from private.registration_term_kind k where k.semester_id=g.semester_id;
 if v_kind is null or v_kind not in ('fall','spring') then raise exception 'assessment_delivery_requires_review'; end if;
 select * into rm from private.academic_rooms r where r.id=p_room_id and r.college_id=g.college_id and r.is_active and r.room_kind in ('lecture_hall','classroom') and r.capacity>=g.capacity;
 if not found then raise exception 'exam_room_capacity_or_scope'; end if;
 if exists(select 1 from private.academic_exam_group_drafts x where x.exam_date=p_exam_date and x.start_time<p_end_time and x.end_time>p_start_time and (x.group_id,x.course_id,x.exam_type) is distinct from (g.id,p_course_id,p_exam_type) and (x.room_id=rm.id or (x.group_id=g.id and private.s1_course_cohorts_overlap(g.id,x.course_id,p_course_id)))) then raise exception 'exam_draft_conflict'; end if;
 if exists(select 1 from public.exam_schedules e join public.courses c on c.id=e.course_id join public.departments dep on dep.id=c.department_id where e.id is distinct from existing_draft.id and e.exam_date=p_exam_date and e.start_time<p_end_time and e.end_time>p_start_time and dep.college_id=g.college_id and ((lower(btrim(e.room))=lower(btrim(rm.room_name)) and lower(btrim(e.building))=lower(btrim(rm.building))) or ((e.registration_group_id is null or e.registration_group_id=g.id) and exists(select 1 from private.schedule_course_level_scope l where l.group_id=g.id and l.course_id=e.course_id and private.s1_course_cohorts_overlap(g.id,e.course_id,p_course_id))))) then raise exception 'published_exam_conflict'; end if;
 insert into private.academic_exam_group_drafts(group_id,course_id,exam_type,exam_date,start_time,end_time,room_id,planned_by)
 values(g.id,p_course_id,p_exam_type,p_exam_date,p_start_time,p_end_time,rm.id,auth.uid())
 on conflict(group_id,course_id,exam_type) do update set exam_date=excluded.exam_date,start_time=excluded.start_time,end_time=excluded.end_time,room_id=excluded.room_id,planned_by=excluded.planned_by,updated_at=clock_timestamp(),workflow_status='draft',submitted_by=null,approved_by=null,approved_at=null,review_comment=null
 returning id,updated_at into v_id,v_updated_at;
 return jsonb_build_object('draft_id',v_id,'published',false,'requires_institutional_confirmation',true,'workflow_status','draft','updated_at',v_updated_at);
end $function$
;
CREATE OR REPLACE FUNCTION public.get_academic_exam_planning_review(p_college_id uuid, p_semester_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare j jsonb; v_kind text;
begin
 if not (private.s1_timetable_is_manager(p_college_id) or exists(select 1 from private.schedule_course_level_scope l join public.registration_groups g on g.id=l.group_id where g.college_id=p_college_id and g.semester_id=p_semester_id and private.s1_exam_can_prepare(g.id,l.course_id))) then raise exception using errcode='42501',message='forbidden'; end if;
 if not exists(select 1 from public.semesters where id=p_semester_id and is_active) then raise exception 'invalid_semester'; end if;
 select term_kind into v_kind from private.registration_term_kind where semester_id=p_semester_id;
 select coalesce(jsonb_agg(to_jsonb(x) order by x.study_level,x.course_code,x.group_name),'[]'::jsonb) into j from (
 select g.id group_id,g.name group_name,g.capacity,c.id course_id,c.code course_code,l.study_level,
 case when v_kind='summer' then 'training_assessment_requires_review' when c.code in ('SC 404','SC 408') then 'assessment_type_requires_review' else 'exam_dates_and_assessment_require_review' end review_status,
 coalesce((select jsonb_agg(jsonb_build_object('id',e.id,'exam_type',e.exam_type,'date',e.exam_date,'start_time',e.start_time,'end_time',e.end_time,'room_id',r.id,'room_name',r.room_name,'building',r.building,'workflow_status',e.workflow_status,'updated_at',e.updated_at,'review_comment',e.review_comment,'approved_at',e.approved_at,'published',exists(select 1 from public.exam_schedules ep where ep.id=e.id)) order by e.exam_date,e.start_time) from private.academic_exam_group_drafts e join private.academic_rooms r on r.id=e.room_id where e.group_id=g.id and e.course_id=c.id),'[]'::jsonb) drafts
 from private.schedule_course_level_scope l join public.registration_groups g on g.id=l.group_id join public.courses c on c.id=l.course_id
 where g.college_id=p_college_id and g.semester_id=p_semester_id and private.s1_exam_can_prepare(g.id,c.id)
 )x;
 return jsonb_build_object('semester_id',p_semester_id,'planning_only',true,'published',exists(select 1 from public.exam_schedules e join public.registration_groups g on g.id=e.registration_group_id where g.college_id=p_college_id and g.semester_id=p_semester_id and private.s1_exam_can_prepare(g.id,e.course_id)),'institutional_dates_confirmed',false,'can_approve',private.s1_timetable_is_manager(p_college_id),'course_groups',j);
end $function$
;
create function public.review_academic_exam_group_draft(p_draft_id uuid,p_action text,p_expected_updated_at timestamptz,p_comment text default null) returns jsonb language plpgsql security definer set search_path='' as $$
declare d private.academic_exam_group_drafts%rowtype; g public.registration_groups%rowtype; t public.semesters%rowtype; r private.academic_rooms%rowtype; dean boolean; n int;
begin
 perform pg_advisory_xact_lock(hashtextextended('horus:s1:exam-planning',0));
 select * into d from private.academic_exam_group_drafts where id=p_draft_id;
 if not found or not private.s1_exam_can_prepare(d.group_id,d.course_id) then raise exception using errcode='42501',message='forbidden'; end if;
 if p_expected_updated_at is distinct from d.updated_at then raise exception using errcode='40001',message='exam_draft_revision_changed'; end if;
 select * into strict g from public.registration_groups where id=d.group_id;
 dean:=private.s1_timetable_is_manager(g.college_id);
 if p_action='submit' then
   if d.workflow_status not in('draft','returned') or (not dean and exists(select 1 from public.exam_schedules e where e.id=d.id)) then raise exception using errcode='42501',message='exam_draft_not_submittable'; end if;
   update private.academic_exam_group_drafts set workflow_status='submitted',submitted_by=auth.uid(),updated_at=clock_timestamp(),review_comment=null where id=d.id returning * into d;
 elsif p_action in('return','approve') then
   if not dean then raise exception using errcode='42501',message='dean_approval_required'; end if;
   if d.workflow_status<>'submitted' then raise exception using errcode='22023',message='exam_draft_not_submitted'; end if;
   if p_action='return' then
     if nullif(btrim(p_comment),'') is null or length(p_comment)>2000 then raise exception using errcode='22023',message='review_comment_required'; end if;
     update private.academic_exam_group_drafts set workflow_status='returned',review_comment=btrim(p_comment),updated_at=clock_timestamp() where id=d.id returning * into d;
   else
     perform public.save_academic_exam_group_draft(d.group_id,d.course_id,d.exam_type,d.exam_date,d.start_time,d.end_time,d.room_id);
     select * into strict t from public.semesters where id=g.semester_id and is_active;
     select * into strict r from private.academic_rooms where id=d.room_id;
     insert into public.exam_schedules(id,registration_group_id,course_id,exam_type,exam_date,start_time,end_time,room,building,semester,semester_id)
       values(d.id,g.id,d.course_id,d.exam_type,d.exam_date,d.start_time,d.end_time,r.room_name,r.building,t.code,t.id)
       on conflict(id) do update set exam_date=excluded.exam_date,start_time=excluded.start_time,end_time=excluded.end_time,room=excluded.room,building=excluded.building
       where public.exam_schedules.registration_group_id=excluded.registration_group_id and public.exam_schedules.course_id=excluded.course_id and public.exam_schedules.exam_type=excluded.exam_type and public.exam_schedules.semester_id=excluded.semester_id;
     get diagnostics n=row_count; if n<>1 then raise exception 'exam_publication_identity_mismatch'; end if;
     update private.academic_exam_group_drafts set workflow_status='approved',submitted_by=d.submitted_by,approved_by=auth.uid(),approved_at=clock_timestamp(),updated_at=clock_timestamp(),review_comment=null where id=d.id returning * into d;
   end if;
 else raise exception using errcode='22023',message='invalid_exam_workflow_action';
 end if;
 return jsonb_build_object('draft_id',d.id,'workflow_status',d.workflow_status,'updated_at',d.updated_at,'published',exists(select 1 from public.exam_schedules e where e.id=d.id));
end $$;
create function public.can_read_exam_group(p_group_id uuid,p_course_id uuid,p_semester_id uuid) returns boolean language sql stable security definer set search_path='' as $$
select public.is_active_university_member() and (
 private.s1_exam_can_prepare(p_group_id,p_course_id)
 or exists(select 1 from public.student_registrations sr
 join public.registration_groups g on g.id=sr.registration_group_id and g.semester_id=sr.semester_id
 join public.student_course_registrations cr on cr.student_id=sr.student_id and cr.semester_id=sr.semester_id and cr.course_id=p_course_id
 join public.enrollments e on e.student_id=sr.student_id and e.semester_id=sr.semester_id and e.course_id=cr.course_id and e.status='approved'
 where sr.student_id=auth.uid() and sr.semester_id=p_semester_id and sr.registration_group_id=p_group_id)
);
$$;
revoke all on function public.review_academic_exam_group_draft(uuid,text,timestamptz,text),public.can_read_exam_group(uuid,uuid,uuid) from public,anon;
grant execute on function public.review_academic_exam_group_draft(uuid,text,timestamptz,text),public.can_read_exam_group(uuid,uuid,uuid) to authenticated;
revoke insert,update,delete on public.exam_schedules from authenticated,anon;
create policy exam_schedules_group_boundary on public.exam_schedules as restrictive for select to authenticated using(registration_group_id is null or public.can_read_exam_group(registration_group_id,course_id,semester_id));

