-- FIX-002/FIX-007. Add a field to the already authorized paid-preview rows.
-- The scope, payment guard, section selection and ordering remain intact.
-- Archived schemas without the additive column project false.
begin;
set local lock_timeout = '3s';
set local statement_timeout = '15s';

create or replace function public.get_paid_registration_timetable(
 p_semester_id uuid,p_group_id uuid,p_section_id uuid
) returns jsonb language plpgsql stable security definer set search_path=''
as $f$
declare o private.tuition_registration_orders%rowtype; result jsonb;
begin
 o:=private.s1_my_paid_schedule_order(p_semester_id);
 if not exists(
   select 1 from jsonb_array_elements(public.get_paid_registration_groups(p_semester_id)) g
   cross join lateral jsonb_array_elements(g->'sections') s
   where g->>'id'=p_group_id::text and s->>'section_id'=p_section_id::text
 ) then raise exception using errcode='42501',message='group_mismatch'; end if;
 select coalesce(jsonb_agg(jsonb_build_object(
   'id',s.id,'course_id',s.course_id,'day',s.day,'start_time',s.start_time,
   'end_time',s.end_time,'schedule_type',s.schedule_type,'room',s.room,'building',s.building,
   'is_supervision',coalesce((to_jsonb(s)->>'is_supervision')::boolean,false),
   'registration_group_id',s.registration_group_id,'registration_section_id',s.registration_section_id,
   'course',jsonb_build_object('id',c.id,'code',c.code,'name_en',c.name_en,'name_ar',c.name_ar),
   'assigned_professor',jsonb_build_object('full_name',prof.full_name),
   'teaching_assistant',jsonb_build_object('full_name',ta.full_name))
   order by s.day,s.start_time,s.id),'[]'::jsonb) into result
 from (
   select distinct on (coalesce(to_jsonb(sc)->>'shared_lecture_id',sc.id::text),
       sc.course_id,sc.day,sc.start_time,sc.end_time) sc.*
   from public.schedules sc
   where sc.semester_id=p_semester_id and sc.registration_group_id=p_group_id
     and (sc.registration_section_id is null or sc.registration_section_id=p_section_id)
     and sc.course_id=any(o.course_ids)
   order by coalesce(to_jsonb(sc)->>'shared_lecture_id',sc.id::text),
     sc.course_id,sc.day,sc.start_time,sc.end_time,sc.id
 ) s join public.courses c on c.id=s.course_id
 left join public.profiles prof on prof.id=s.professor_id
 left join public.profiles ta on ta.id=s.teaching_assistant_id
;
 return result;
end $f$;

commit;
