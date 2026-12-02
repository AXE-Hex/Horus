-- UNVERIFIED REVIEW CANDIDATE. Not an automatically applied migration.
-- Reconcile missing hosted tuition and catalog migrations and pass isolated replay/CI before promotion.
-- Existing group-first orders are preserved for compatibility.
begin;
alter table private.tuition_registration_orders
  alter column group_id drop not null, alter column section_id drop not null;
alter table private.tuition_registration_orders
  add constraint tuition_schedule_selection_pair check ((group_id is null) = (section_id is null)),
  add constraint tuition_registered_requires_schedule check (status <> 'registered' or (group_id is not null and section_id is not null));

CREATE OR REPLACE FUNCTION private.s1_set_order_hold()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
DECLARE v_minutes integer;
BEGIN
 SELECT h.hold_minutes INTO v_minutes FROM public.registration_groups g JOIN private.registration_hold_policies h ON h.college_id=g.college_id WHERE g.id=NEW.group_id;
 IF NEW.group_id IS NULL AND NEW.section_id IS NULL THEN
   SELECT h.hold_minutes INTO v_minutes FROM public.profiles p JOIN private.registration_hold_policies h ON h.college_id=p.college_id WHERE p.id=NEW.student_id;
 END IF;
 IF NOT FOUND THEN RAISE EXCEPTION 'registration_hold_policy_unconfigured'; END IF;
 NEW.hold_expires_at:=NEW.created_at+make_interval(mins=>v_minutes);
 RETURN NEW;
END $function$
;
CREATE OR REPLACE FUNCTION private.s1_settle_tuition_registration()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
DECLARE v_order private.tuition_registration_orders%ROWTYPE; v_paid numeric; v_result jsonb;
BEGIN
 IF NEW.status<>'paid' THEN RETURN NEW; END IF;
 SELECT * INTO v_order FROM private.tuition_registration_orders WHERE invoice_id=NEW.invoice_id;
 IF NOT FOUND THEN RETURN NEW; END IF;
 PERFORM pg_advisory_xact_lock(hashtextextended(v_order.student_id::text||':'||v_order.semester_id::text,0));
 SELECT * INTO v_order FROM private.tuition_registration_orders WHERE invoice_id=NEW.invoice_id FOR UPDATE;
 IF v_order.status='registered' THEN RETURN NEW; END IF;
 IF NEW.transaction_ref IS NULL OR btrim(NEW.transaction_ref)='' OR NEW.processed_at IS NULL THEN RAISE EXCEPTION 'verified_payment_reference_required'; END IF;
 SELECT coalesce(sum(amount),0) INTO v_paid FROM public.payment_transactions WHERE invoice_id=v_order.invoice_id AND student_id=v_order.student_id AND currency='EGP' AND status='paid' AND processed_at IS NOT NULL AND transaction_ref IS NOT NULL AND btrim(transaction_ref)<>'';
 IF v_paid<v_order.total_amount THEN RETURN NEW; END IF;
 IF v_paid>v_order.total_amount THEN UPDATE private.tuition_registration_orders SET status='payment_review',review_reason='overpayment' WHERE id=v_order.id; RETURN NEW; END IF;
 UPDATE public.invoices SET status='paid',paid_at=now() WHERE id=v_order.invoice_id AND amount=v_order.total_amount AND currency='EGP';
 -- Course-first orders have no reserved seat.
 IF v_order.group_id IS NULL AND v_order.section_id IS NULL AND v_order.status IN ('pending_payment','paid_pending_registration') THEN
   UPDATE private.tuition_registration_orders SET status='paid_pending_registration',review_reason=NULL WHERE id=v_order.id;
   RETURN NEW;
 END IF;
 IF v_order.hold_expires_at<=now() OR v_order.status='payment_review' THEN UPDATE private.tuition_registration_orders SET status='payment_review',review_reason=coalesce(v_order.review_reason,'payment_after_hold_expiration') WHERE id=v_order.id; RETURN NEW; END IF;
 UPDATE private.tuition_registration_orders SET status='paid_pending_registration',review_reason=NULL WHERE id=v_order.id;
 BEGIN
 v_result:=private.s1_registration_with_payment(v_order.semester_id,v_order.group_id,v_order.section_id,v_order.course_ids,v_order.student_id,true);
 IF v_result->>'status'<>'registered' THEN RAISE EXCEPTION 'registration_not_completed'; END IF;
 UPDATE private.tuition_registration_orders SET status='registered',finalized_at=now(),review_reason=NULL WHERE id=v_order.id;
 EXCEPTION WHEN OTHERS THEN
 UPDATE private.tuition_registration_orders SET status='payment_review',review_reason=SQLSTATE||':'||left(SQLERRM,160) WHERE id=v_order.id;
 END;
 RETURN NEW;
END $function$
;
CREATE OR REPLACE FUNCTION public.get_my_tuition_registration(p_semester_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_result jsonb;
begin
 if auth.uid() is null or not public.is_active_university_member() or not public.has_permission('courses.enroll') then
   raise exception using errcode='42501',message='forbidden';
 end if;
 select jsonb_build_object(
  'status',case when o.status='pending_payment' and o.group_id is not null and o.hold_expires_at<=now() then 'hold_expired' else o.status end,
  'hold_expires_at',case when o.group_id is not null then o.hold_expires_at else null end,
  'schedule_selection_required',o.status='paid_pending_registration' and o.group_id is null and o.section_id is null and i.status='paid','invoice_id',o.invoice_id,'invoice_status',i.status,
  'order_id',o.id,'semester_id',o.semester_id,'credits',o.credits,'price_per_credit',o.price_per_credit,
  'amount',o.total_amount,'currency',i.currency,'registration_confirmed',o.status='registered',
  'group_id',o.group_id,'group_name',g.name,'section_id',o.section_id,'section_name',s.name,
  'course_ids',to_jsonb(o.course_ids),'submitted_at',o.created_at,'finalized_at',o.finalized_at,
  'courses',coalesce((select jsonb_agg(jsonb_build_object('id',c.id,'code',c.code,'name_en',c.name_en,'name_ar',c.name_ar,'credit_hours',c.credit_hours) order by c.code,c.id) from public.courses c where c.id=any(o.course_ids)),'[]'::jsonb)
 ) into v_result
 from private.tuition_registration_orders o join public.invoices i on i.id=o.invoice_id and i.student_id=o.student_id
 left join public.registration_groups g on g.id=o.group_id and g.semester_id=o.semester_id
 left join public.registration_sections s on s.id=o.section_id and s.group_id=g.id
 where o.student_id=auth.uid() and o.semester_id=p_semester_id;
 return coalesce(v_result,jsonb_build_object('status','not_submitted','registration_confirmed',false));
end $function$
;
CREATE OR REPLACE FUNCTION public.get_my_registration_status(p_semester_id uuid, p_course_ids uuid[] DEFAULT '{}'::uuid[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth'
AS $function$
DECLARE
  v_student uuid := auth.uid();
  v_college uuid;
  v_snapshot public.registration_priority_snapshots%ROWTYPE;
  v_freshman boolean := false;
  v_academic private.student_academic_year_status%ROWTYPE;
  v_open timestamptz;
  v_close timestamptz;
  v_now timestamptz := clock_timestamp();
BEGIN
  IF v_student IS NULL OR NOT public.has_permission('courses.enroll') THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  SELECT college_id INTO v_college FROM public.profiles
  WHERE id = v_student AND is_active AND NOT is_banned AND deleted_at IS NULL;
  IF v_college IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
  END IF;
  IF EXISTS (SELECT 1 FROM unnest(coalesce(p_course_ids,'{}'::uuid[])) x WHERE x IS NULL OR NOT private.s1_scoped_registration_course(v_student,p_semester_id,x)) THEN RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='course_outside_registration_scope'; END IF;
  v_freshman := private.s1_is_first_year_freshman(v_student,p_semester_id);
  SELECT * INTO v_snapshot FROM public.registration_priority_snapshots
  WHERE semester_id = p_semester_id AND student_id = v_student
    AND college_id = v_college;
  IF cardinality(coalesce(p_course_ids, '{}'::uuid[])) = 0 THEN
    SELECT w.opens_at + (CASE WHEN v_freshman THEN interval '0 seconds' ELSE v_snapshot.opens_after END),
           w.closes_at
      INTO v_open, v_close
    FROM public.registration_windows w
    WHERE w.semester_id = p_semester_id AND w.college_id = v_college
      AND w.department_id IS NULL AND w.course_id IS NULL AND w.is_published;
  ELSE
    WITH requested AS (
      SELECT DISTINCT unnest(p_course_ids) AS course_id
    ), windows AS (
      SELECT r.course_id, w.opens_at, w.closes_at
      FROM requested r
      JOIN public.courses c ON c.id = r.course_id
      JOIN public.departments d ON d.id = c.department_id
      LEFT JOIN LATERAL (
        SELECT rw.opens_at, rw.closes_at
        FROM public.registration_windows rw
        WHERE rw.semester_id = p_semester_id AND rw.college_id = v_college
          AND rw.is_published
          AND (rw.course_id = c.id OR rw.course_id IS NULL)
          AND (rw.department_id = d.id OR rw.department_id IS NULL)
        ORDER BY (rw.course_id IS NOT NULL) DESC,
                 (rw.department_id IS NOT NULL) DESC
        LIMIT 1
      ) w ON true
      WHERE d.college_id = v_college
    )
    SELECT max(w.opens_at) + (CASE WHEN v_freshman THEN interval '0 seconds' ELSE v_snapshot.opens_after END),
           min(w.closes_at)
      INTO v_open, v_close
    FROM windows w
    WHERE w.opens_at IS NOT NULL;
    IF (SELECT count(DISTINCT x) FROM unnest(p_course_ids) x)
       <> (SELECT count(*) FROM public.courses c JOIN public.departments d
           ON d.id = c.department_id WHERE c.id = ANY(p_course_ids)
             AND d.college_id = v_college) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'forbidden';
    END IF;
  END IF;
  
  SELECT a.* INTO v_academic FROM private.student_academic_year_status a
  JOIN public.semesters s ON s.academic_year=a.academic_year
  WHERE a.student_id=v_student AND s.id=p_semester_id;
  RETURN jsonb_build_object('course_first_registration',true,
    'study_level', CASE WHEN private.s1_is_ai_student(v_student) THEN private.s1_ai_level_from_passed_credits(private.s1_ai_passed_credits(v_student)) ELSE v_academic.study_level END, 'recorded_study_level', v_academic.study_level, 'passed_credits', CASE WHEN private.s1_is_ai_student(v_student) THEN private.s1_ai_passed_credits(v_student) ELSE NULL END, 'term_kind', (SELECT term_kind FROM private.registration_term_kind WHERE semester_id=p_semester_id),
    'year_attempt', v_academic.year_attempt,
    'is_repeating_year', CASE WHEN v_academic.year_attempt IS NULL THEN NULL ELSE v_academic.year_attempt>1 END,
    'min_credits', private.s1_registration_min_credits(v_student,p_semester_id),
    'max_credits', private.s1_registration_credit_limit(v_student,p_semester_id,v_snapshot.cumulative_gpa),

    'semester_id', p_semester_id,
    'cumulative_gpa', CASE WHEN v_freshman THEN coalesce(v_snapshot.cumulative_gpa,0) ELSE v_snapshot.cumulative_gpa END,
    'priority_tier', CASE WHEN v_freshman THEN NULL ELSE v_snapshot.tier END, 'priority_applies', NOT v_freshman,
    'priority_opens_at', v_open,
    'registration_closes_at', v_close,
    'server_now', v_now,
    'status', CASE WHEN v_open IS NULL OR v_close IS NULL OR private.s1_registration_credit_limit(v_student,p_semester_id,v_snapshot.cumulative_gpa) IS NULL THEN 'unconfigured'
      WHEN v_now >= v_close THEN 'closed'
      WHEN v_now < v_open THEN 'priority_not_open'
      ELSE 'open' END
  );
END;
$function$
;

create or replace function public.begin_course_first_registration(p_semester_id uuid,p_course_ids uuid[])
returns jsonb language plpgsql security definer set search_path=''
as $f$
declare actor uuid:=auth.uid(); order_row private.tuition_registration_orders%rowtype;
 eligibility jsonb; course_window jsonb; selected_course uuid; credits integer;
begin
 if actor is null or not public.is_active_university_member() or not public.has_permission('courses.enroll') then
   raise exception using errcode='42501',message='forbidden';
 end if;
 if p_semester_id is null or p_course_ids is null or cardinality(p_course_ids)=0
    or cardinality(p_course_ids)<>(select count(distinct x) from unnest(p_course_ids) x) then
   raise exception using errcode='22023',message='validation';
 end if;
 perform pg_advisory_xact_lock(hashtextextended(actor::text||':'||p_semester_id::text,0));
 perform pg_advisory_xact_lock(hashtextextended('horus:s1:schedule-integrity',0));
 select * into order_row from private.tuition_registration_orders where student_id=actor and semester_id=p_semester_id for update;
 if found then
   if order_row.course_ids @> p_course_ids and order_row.course_ids <@ p_course_ids then
     return public.get_my_tuition_registration(p_semester_id);
   end if;
   raise exception using errcode='P0001',message='pending_registration_exists';
 end if;
 if not exists(select 1 from public.semesters t where t.id=p_semester_id and t.is_active)
    or exists(select 1 from public.student_registrations r where r.student_id=actor and r.semester_id=p_semester_id) then
   raise exception using errcode='P0001',message='course_unavailable';
 end if;
 eligibility:=public.get_my_registration_status(p_semester_id,p_course_ids);
 if eligibility->>'status' is distinct from 'open' then
   if eligibility->>'status'='priority_not_open' then raise exception using errcode='P0001',message='priority_window_not_open'; end if;
   raise exception using errcode='P0001',message='registration_closed';
 end if;
 foreach selected_course in array p_course_ids loop
   if not private.s1_scoped_registration_course(actor,p_semester_id,selected_course)
      or not exists(select 1 from public.courses c where c.id=selected_course and c.is_active) then
     raise exception using errcode='42501',message='course_unavailable';
   end if;
   course_window:=public.get_my_registration_status(p_semester_id,array[selected_course]);
   if course_window->>'status' is distinct from 'open' then raise exception using errcode='P0001',message='registration_closed'; end if;
   if not private.s1_tuition_prerequisites_met(actor,selected_course) then
     raise exception using errcode='P0001',message='prerequisite_missing',detail=jsonb_build_object('course_id',selected_course)::text;
   end if;
 end loop;
 select sum(c.credit_hours)::integer into credits from public.courses c where c.id=any(p_course_ids);
 if eligibility->>'min_credits' is null or eligibility->>'max_credits' is null then
   raise exception using errcode='P0001',message='course_unavailable';
 end if;
 if credits<(eligibility->>'min_credits')::integer then
   raise exception using errcode='P0001',message='below_minimum_credits',detail=jsonb_build_object('minimum',(eligibility->>'min_credits')::integer,'selected',credits)::text;
 end if;
 if credits>(eligibility->>'max_credits')::integer then
   raise exception using errcode='P0001',message='above_maximum_credits',detail=jsonb_build_object('maximum',(eligibility->>'max_credits')::integer,'selected',credits)::text;
 end if;
 perform private.s1_create_tuition_order(actor,p_semester_id,null,null,p_course_ids,credits);
 return public.get_my_tuition_registration(p_semester_id);
end $f$;
revoke all on function public.begin_course_first_registration(uuid,uuid[]) from public,anon,authenticated;
grant execute on function public.begin_course_first_registration(uuid,uuid[]) to authenticated;

create or replace function public.confirm_paid_registration_timetable(p_semester_id uuid,p_group_id uuid,p_section_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $f$
declare actor uuid:=auth.uid(); order_row private.tuition_registration_orders%rowtype; result jsonb;
begin
 if actor is null or not public.is_active_university_member() or not public.has_permission('courses.enroll') then
   raise exception using errcode='42501',message='forbidden';
 end if;
 if p_semester_id is null or p_group_id is null or p_section_id is null then
   raise exception using errcode='22023',message='validation';
 end if;
 perform pg_advisory_xact_lock(hashtextextended(actor::text||':'||p_semester_id::text,0));
 select * into order_row from private.tuition_registration_orders where student_id=actor and semester_id=p_semester_id for update;
 if not found or not exists(select 1 from public.invoices i where i.id=order_row.invoice_id
   and i.student_id=actor and i.status='paid' and i.amount=order_row.total_amount and i.currency='EGP') then
   raise exception using errcode='42501',message='payment_required';
 end if;
 if order_row.status='registered' then
   if order_row.group_id=p_group_id and order_row.section_id=p_section_id then return public.get_my_tuition_registration(p_semester_id); end if;
   raise exception using errcode='P0001',message='already_registered';
 end if;
 if order_row.status<>'paid_pending_registration' or order_row.group_id is not null or order_row.section_id is not null then
   raise exception using errcode='42501',message='payment_required';
 end if;
 perform pg_advisory_xact_lock(hashtextextended('horus:s1:schedule-integrity',0));
 if not exists(select 1 from public.registration_groups g join public.registration_sections s on s.group_id=g.id
   join public.profiles p on p.id=actor and p.college_id=g.college_id
   where g.id=p_group_id and s.id=p_section_id and g.semester_id=p_semester_id) then
   raise exception using errcode='P0001',message='group_mismatch';
 end if;
 -- A failure rolls back schedule selection without removing the paid invoice.
 update private.tuition_registration_orders set group_id=p_group_id,section_id=p_section_id where id=order_row.id;
 result:=private.s1_registration_with_payment(p_semester_id,p_group_id,p_section_id,order_row.course_ids,actor,true);
 if result->>'status' is distinct from 'registered' then raise exception using errcode='P0001',message='registration_not_completed'; end if;
 update private.tuition_registration_orders set status='registered',finalized_at=clock_timestamp(),review_reason=null where id=order_row.id;
 return public.get_my_tuition_registration(p_semester_id);
end $f$;
revoke all on function public.confirm_paid_registration_timetable(uuid,uuid,uuid) from public,anon,authenticated;
grant execute on function public.confirm_paid_registration_timetable(uuid,uuid,uuid) to authenticated;
-- Paid-only option and preview reads. Existing catalog reads remain for legacy clients.
create or replace function private.s1_my_paid_schedule_order(p_semester_id uuid)
returns private.tuition_registration_orders language plpgsql stable security invoker set search_path=''
as $f$
declare order_row private.tuition_registration_orders%rowtype;
begin
 if auth.uid() is null or not public.is_active_university_member() or not public.has_permission('courses.enroll') then
   raise exception using errcode='42501',message='forbidden';
 end if;
 select o.* into order_row from private.tuition_registration_orders o
 join public.invoices i on i.id=o.invoice_id and i.student_id=o.student_id
 where o.student_id=auth.uid() and o.semester_id=p_semester_id
   and o.status='paid_pending_registration' and o.group_id is null and o.section_id is null
   and i.status='paid' and i.amount=o.total_amount and i.currency='EGP';
 if not found then raise exception using errcode='42501',message='payment_required'; end if;
 return order_row;
end $f$;
revoke all on function private.s1_my_paid_schedule_order(uuid) from public,anon,authenticated;

create or replace function public.get_paid_registration_groups(p_semester_id uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $f$
declare o private.tuition_registration_orders%rowtype; result jsonb;
begin
 o:=private.s1_my_paid_schedule_order(p_semester_id);
 select coalesce(jsonb_agg(jsonb_build_object(
   'id',g.id,'semester_id',g.semester_id,'name',g.name,'capacity',g.capacity,'sections',ss.sections)
   order by g.name,g.id),'[]'::jsonb) into result
 from public.registration_groups g
 join public.profiles p on p.id=o.student_id and p.college_id=g.college_id
 cross join lateral (
   select coalesce(jsonb_agg(jsonb_build_object(
     'section_id',s.id,'group_id',g.id,'section_name',s.name,'capacity',s.capacity,
     'registered_count',v.registered_count,
     'available_seats',greatest(0,least(
       s.capacity-v.registered_count-private.s1_pending_seat_count(g.id,s.id,null,o.student_id),
       g.capacity-(select count(*)::integer from public.student_registrations sr where sr.registration_group_id=g.id)
         -private.s1_pending_seat_count(g.id,null,null,o.student_id),
       v.course_seats
     ))) order by s.name,s.id),'[]'::jsonb) as sections
   from public.registration_sections s
   cross join lateral (
     select (select count(*)::integer from public.student_registrations sr where sr.registration_section_id=s.id) as registered_count,
       (select min(least(cs.max_students,css.max_students,g.capacity,s.capacity)
         -(select count(*)::integer from public.student_course_registrations r
           where r.course_id=cs.course_id and r.semester_id=p_semester_id and r.course_sub_section_id=css.id)
         -private.s1_pending_seat_count(g.id,s.id,cs.course_id,o.student_id))
        from public.course_sections cs join public.course_sub_sections css on css.section_id=cs.id
        where cs.semester_id=p_semester_id and cs.registration_group_id=g.id
          and css.registration_section_id=s.id and cs.course_id=any(o.course_ids)) as course_seats
   ) v
   where s.group_id=g.id and not exists(
     select 1 from unnest(o.course_ids) c(id)
     where not private.s1_student_course_matches_group(o.student_id,g.id,c.id)
        or not private.s1_course_section_schedule_ready(p_semester_id,g.id,s.id,c.id)
        or not exists(select 1 from public.course_sections cs join public.course_sub_sections css on css.section_id=cs.id
           where cs.course_id=c.id and cs.semester_id=p_semester_id and cs.registration_group_id=g.id
             and cs.name=g.name and css.registration_section_id=s.id and css.name=s.name)
   )
 ) ss
 where g.semester_id=p_semester_id and private.s1_student_matches_group(o.student_id,g.id)
   and jsonb_array_length(ss.sections)>0;
 return result;
end $f$;
revoke all on function public.get_paid_registration_groups(uuid) from public,anon,authenticated;
grant execute on function public.get_paid_registration_groups(uuid) to authenticated;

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
   'registration_group_id',s.registration_group_id,'registration_section_id',s.registration_section_id,
   'course',jsonb_build_object('id',c.id,'code',c.code,'name_en',c.name_en,'name_ar',c.name_ar),
   'assigned_professor',jsonb_build_object('full_name',prof.full_name),
   'teaching_assistant',jsonb_build_object('full_name',ta.full_name))
   order by s.day,s.start_time,s.id),'[]'::jsonb) into result
 from public.schedules s join public.courses c on c.id=s.course_id
 left join public.profiles prof on prof.id=s.professor_id
 left join public.profiles ta on ta.id=s.teaching_assistant_id
 where s.semester_id=p_semester_id and s.registration_group_id=p_group_id
   and (s.registration_section_id is null or s.registration_section_id=p_section_id)
   and s.course_id=any(o.course_ids);
 return result;
end $f$;
revoke all on function public.get_paid_registration_timetable(uuid,uuid,uuid) from public,anon,authenticated;
grant execute on function public.get_paid_registration_timetable(uuid,uuid,uuid) to authenticated;
commit;
