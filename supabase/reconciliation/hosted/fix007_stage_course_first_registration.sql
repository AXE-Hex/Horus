-- FIX-007. Primary hosted schema prerequisites are documented in the case report.
-- Phase 1 installs the endpoints with an empty allowlist. No registration window
-- or existing student, invoice, order, enrollment, or timetable row is altered.
begin;
set local lock_timeout = '3s';
set local statement_timeout = '30s';

do $prerequisites$
begin
  if to_regclass('private.tuition_registration_orders') is null
      or to_regprocedure('public.get_my_registration_catalog(uuid)') is null
      or to_regprocedure('private.s1_registration_with_payment(uuid,uuid,uuid,uuid[],uuid,boolean)') is null
      or to_regprocedure('private.s1_create_tuition_order(uuid,uuid,uuid,uuid,uuid[],integer)') is null then
    raise exception 'FIX-007 requires the hosted scoped catalog and tuition migrations';
  end if;
end
$prerequisites$;

create table private.s1_course_first_rollout (
  college_id uuid not null references public.colleges(id),
  semester_id uuid not null references public.semesters(id),
  primary key (college_id, semester_id)
);
alter table private.s1_course_first_rollout enable row level security;
revoke all on private.s1_course_first_rollout from public, anon, authenticated;

create function private.s1_course_first_enabled(p_semester_id uuid)
returns boolean language sql stable security invoker set search_path = ''
as $f$
  select exists (
    select 1 from private.s1_course_first_rollout rollout
    join public.profiles profile on profile.college_id = rollout.college_id
    where profile.id = auth.uid() and profile.is_active and not profile.is_banned
      and profile.deleted_at is null and rollout.semester_id = p_semester_id
  )
$f$;
revoke all on function private.s1_course_first_enabled(uuid) from public, anon, authenticated;

-- This internal helper examines only the requested student combination.
-- Instructors, rooms, and lab availability remain enforced by schedule writers.
create or replace function private.s1_registration_timetable_issues(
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

-- The caller must obtain the catalog from the current student's canonical RPC.
-- This private helper does not discover or change group membership.
create or replace function private.s1_assess_registration_timetables(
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

alter table private.tuition_registration_orders
  alter column group_id drop not null, alter column section_id drop not null;
alter table private.tuition_registration_orders
  add constraint tuition_schedule_selection_pair check ((group_id is null) = (section_id is null)),
  add constraint tuition_registered_requires_schedule check (status <> 'registered' or (group_id is not null and section_id is not null));

-- A refunded transaction no longer contributes to a course-first payment.
create function private.s1_tuition_ledger_is_paid(p_order private.tuition_registration_orders)
returns boolean language sql stable security invoker set search_path = ''
as $f$
  select coalesce(sum(p.amount),0) = p_order.total_amount
  from public.payment_transactions p
  where p.invoice_id = p_order.invoice_id and p.student_id = p_order.student_id
    and p.currency = 'EGP' and p.status = 'paid' and p.processed_at is not null
    and nullif(btrim(p.transaction_ref), '') is not null
$f$;
revoke all on function private.s1_tuition_ledger_is_paid(private.tuition_registration_orders)
  from public, anon, authenticated;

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
 IF v_order.group_id IS NULL AND v_order.section_id IS NULL THEN
   UPDATE public.invoices SET status='paid',paid_at=coalesce(paid_at,now())
   WHERE id=v_order.invoice_id AND student_id=v_order.student_id
     AND amount=v_order.total_amount AND currency='EGP'
     AND status in ('pending','paid');
   IF NOT FOUND THEN
     UPDATE private.tuition_registration_orders SET status='payment_review',review_reason='invoice_state_mismatch' WHERE id=v_order.id;
     RETURN NEW;
   END IF;
   -- Course-first orders have no reserved seat.
   IF (v_order.status='pending_payment' AND v_order.hold_expires_at<=now()) OR v_order.status='payment_review' THEN UPDATE private.tuition_registration_orders SET status='payment_review',review_reason=coalesce(v_order.review_reason,'payment_after_hold_expiration') WHERE id=v_order.id; RETURN NEW; END IF;
   IF v_order.status IN ('pending_payment','paid_pending_registration') THEN
     UPDATE private.tuition_registration_orders SET status='paid_pending_registration',review_reason=NULL WHERE id=v_order.id;
     RETURN NEW;
   END IF;
  RETURN NEW;
 END IF;
 UPDATE public.invoices SET status='paid',paid_at=now() WHERE id=v_order.invoice_id AND amount=v_order.total_amount AND currency='EGP';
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
END $function$;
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
  'status',case when o.status='pending_payment' and o.hold_expires_at<=now() then 'hold_expired' else o.status end,
  'hold_expires_at',case when o.group_id is not null then o.hold_expires_at else null end,
  'schedule_selection_required',o.status='paid_pending_registration' and o.group_id is null and o.section_id is null and i.status='paid' and private.s1_tuition_ledger_is_paid(o),'invoice_id',o.invoice_id,'invoice_status',i.status,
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
  RETURN jsonb_build_object('course_first_registration',private.s1_course_first_enabled(p_semester_id),
    'study_level', CASE WHEN private.s1_is_ai_student(v_student) THEN private.s1_ai_level_from_passed_credits(private.s1_ai_passed_credits(v_student)) ELSE v_academic.study_level END, 'recorded_study_level', v_academic.study_level, 'passed_credits', CASE WHEN private.s1_is_ai_student(v_student) THEN private.s1_ai_passed_credits(v_student) ELSE NULL END, 'term_kind', (SELECT term_kind FROM private.registration_term_kind WHERE semester_id=p_semester_id),
    'year_attempt', v_academic.year_attempt,
    'is_repeating_year', CASE WHEN v_academic.year_attempt IS NULL THEN NULL ELSE v_academic.year_attempt>1 END,
    'min_credits', private.s1_registration_min_credits(v_student,p_semester_id),
    'max_credits', private.s1_registration_credit_limit(v_student,p_semester_id,v_snapshot.cumulative_gpa),

    'semester_id', p_semester_id,
    'has_official_gpa', v_snapshot.source_semester_gpa_id is not null,
    'cumulative_gpa', CASE
      WHEN private.s1_course_first_enabled(p_semester_id) THEN
        case when v_snapshot.source_semester_gpa_id is not null then v_snapshot.cumulative_gpa end
      WHEN v_freshman THEN coalesce(v_snapshot.cumulative_gpa,0)
      ELSE v_snapshot.cumulative_gpa END,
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

create or replace function private.s1_current_registration_timetable_assessment(
  p_semester_id uuid,p_course_ids uuid[]
) returns jsonb language sql stable security invoker set search_path=''
as $f$
  select private.s1_assess_registration_timetables(
    p_semester_id,p_course_ids,public.get_my_registration_catalog(p_semester_id)
  )
$f$;
revoke all on function private.s1_current_registration_timetable_assessment(uuid,uuid[])
  from public,anon,authenticated;

create or replace function public.begin_course_first_registration(p_semester_id uuid,p_course_ids uuid[])
returns jsonb language plpgsql security definer set search_path=''
as $f$
declare actor uuid:=auth.uid(); order_row private.tuition_registration_orders%rowtype;
 eligibility jsonb; course_window jsonb; assessment jsonb; rejection text; selected_course uuid; credits integer;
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
 if not private.s1_course_first_enabled(p_semester_id) then
   raise exception using errcode='42501',message='course_first_registration_disabled';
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
 assessment:=private.s1_current_registration_timetable_assessment(p_semester_id,p_course_ids);
 if assessment->'groups' = '[]'::jsonb then
   select case when count(distinct issue->>'reason_code')=1 then min(issue->>'reason_code') end
   into rejection from jsonb_array_elements(assessment->'issues') issue;
   raise exception using errcode='P0001',message=case rejection
     when 'missing_required_sessions' then 'missing_required_sessions'
     when 'invalid_session_interval' then 'invalid_session_interval'
     when 'schedule_conflict' then 'schedule_conflict'
     when 'section_full' then 'section_full'
     else 'no_feasible_timetable' end,
     detail=jsonb_build_object('issues',assessment->'issues')::text;
 end if;
 perform private.s1_create_tuition_order(actor,p_semester_id,null,null,p_course_ids,credits);
 return public.get_my_tuition_registration(p_semester_id);
end $f$;
revoke all on function public.begin_course_first_registration(uuid,uuid[]) from public,anon,authenticated;
grant execute on function public.begin_course_first_registration(uuid,uuid[]) to authenticated;

-- Existing orders can still be read by an exact retry from an older client.
-- Only the course-first operation may create a new invoice.
create or replace function public.confirm_student_registration(
 p_semester_id uuid,p_group_id uuid,p_section_id uuid,p_course_ids uuid[]
) returns jsonb language plpgsql security definer set search_path=''
as $f$
declare actor uuid:=auth.uid(); existing private.tuition_registration_orders%rowtype;
begin
 if actor is null or not public.is_active_university_member() or not public.has_permission('courses.enroll') then
   raise exception using errcode='42501',message='forbidden';
 end if;
 if p_semester_id is null or p_group_id is null or p_section_id is null
    or p_course_ids is null or cardinality(p_course_ids)=0
    or cardinality(p_course_ids)<>(select count(distinct id) from unnest(p_course_ids) id) then
   raise exception using errcode='22023',message='validation';
 end if;
 if not private.s1_course_first_enabled(p_semester_id) then
   return private.s1_registration_with_payment(
     p_semester_id,p_group_id,p_section_id,p_course_ids,actor,false
   );
 end if;
 select * into existing from private.tuition_registration_orders
 where student_id=actor and semester_id=p_semester_id;
 if found and existing.group_id=p_group_id and existing.section_id=p_section_id
    and existing.course_ids @> p_course_ids and existing.course_ids <@ p_course_ids then
   return public.get_my_tuition_registration(p_semester_id);
 end if;
 raise exception using errcode='42501',message='course_first_registration_required';
end $f$;
revoke all on function public.confirm_student_registration(uuid,uuid,uuid,uuid[]) from public,anon,authenticated;
grant execute on function public.confirm_student_registration(uuid,uuid,uuid,uuid[]) to authenticated;

create or replace function public.confirm_paid_registration_timetable(p_semester_id uuid,p_group_id uuid,p_section_id uuid)
returns jsonb language plpgsql security definer set search_path=''
as $f$
declare actor uuid:=auth.uid(); order_row private.tuition_registration_orders%rowtype;
 assessment jsonb; rejection text; result jsonb;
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
   and i.student_id=actor and i.status='paid' and i.amount=order_row.total_amount and i.currency='EGP')
   or (order_row.group_id is null and not private.s1_tuition_ledger_is_paid(order_row)) then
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
 assessment:=private.s1_current_registration_timetable_assessment(p_semester_id,order_row.course_ids);
 if not exists(
   select 1 from jsonb_array_elements(assessment->'groups') g
   cross join lateral jsonb_array_elements(g->'sections') section
   where g->>'id'=p_group_id::text and section->>'section_id'=p_section_id::text
 ) then
   select issue->>'reason_code' into rejection from jsonb_array_elements(assessment->'issues') issue
   where issue->>'group_id'=p_group_id::text and issue->>'section_id'=p_section_id::text;
   raise exception using errcode='P0001',message=coalesce(rejection,'group_mismatch');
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
   and i.status='paid' and i.amount=o.total_amount and i.currency='EGP'
   and private.s1_tuition_ledger_is_paid(o);
 if not found then raise exception using errcode='42501',message='payment_required'; end if;
 return order_row;
end $f$;
revoke all on function private.s1_my_paid_schedule_order(uuid) from public,anon,authenticated;

create or replace function public.get_paid_registration_groups(p_semester_id uuid)
returns jsonb language plpgsql stable security definer set search_path=''
as $f$
declare paid_order private.tuition_registration_orders%rowtype;
begin
 paid_order:=private.s1_my_paid_schedule_order(p_semester_id);
 return private.s1_current_registration_timetable_assessment(
   p_semester_id,paid_order.course_ids)->'groups';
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
revoke all on function public.get_paid_registration_timetable(uuid,uuid,uuid) from public,anon,authenticated;
grant execute on function public.get_paid_registration_timetable(uuid,uuid,uuid) to authenticated;
notify pgrst, 'reload schema';
commit;
