-- FIX-007. Apply only after the staged course-first registration contract.
-- Installs an empty, time-limited single-account pilot. Real windows and
-- payment-provider settlement stay on their existing paths.
begin;
set local lock_timeout = '3s';
set local statement_timeout = '30s';

alter type public.payment_method add value if not exists 'test_settlement';

create table private.s1_course_first_test_pilots (
  student_id uuid not null references public.profiles(id) on delete restrict,
  semester_id uuid not null references public.semesters(id) on delete restrict,
  opens_at timestamptz not null,
  closes_at timestamptz not null,
  primary key (student_id, semester_id),
  check (closes_at > opens_at and closes_at <= opens_at + interval '4 hours')
);
alter table private.s1_course_first_test_pilots enable row level security;
alter table private.s1_course_first_test_pilots force row level security;
revoke all on private.s1_course_first_test_pilots
  from public, anon, authenticated, service_role;

create table private.s1_course_first_test_settlements (
  student_id uuid not null,
  semester_id uuid not null,
  invoice_id uuid not null unique references public.invoices(id) on delete restrict,
  transaction_id uuid not null unique
    references public.payment_transactions(id) on delete restrict,
  operator_role name not null,
  settled_at timestamptz not null default statement_timestamp(),
  primary key (student_id, semester_id),
  foreign key (student_id, semester_id)
    references private.s1_course_first_test_pilots(student_id, semester_id)
    on delete restrict
);
alter table private.s1_course_first_test_settlements enable row level security;
alter table private.s1_course_first_test_settlements force row level security;
revoke all on private.s1_course_first_test_settlements
  from public, anon, authenticated, service_role;

create function private.s1_active_course_first_test_window(p_semester_id uuid)
returns tstzrange language sql stable security invoker set search_path='' as $$
  select tstzrange(pilot.opens_at, pilot.closes_at, '[)')
  from private.s1_course_first_test_pilots pilot
  join public.profiles p on p.id=pilot.student_id
  join public.semesters s on s.id=pilot.semester_id
  where pilot.student_id=auth.uid() and pilot.semester_id=p_semester_id
    and p.is_active and not p.is_banned and p.deleted_at is null
    and s.is_active and s.is_current
    and statement_timestamp() >= pilot.opens_at
    and statement_timestamp() < pilot.closes_at;
$$;
revoke all on function private.s1_active_course_first_test_window(uuid)
  from public, anon, authenticated, service_role;

create or replace function private.s1_course_first_enabled(p_semester_id uuid)
returns boolean language sql stable security invoker set search_path = ''
as $f$
  select private.s1_active_course_first_test_window(p_semester_id) is not null or exists (
    select 1 from private.s1_course_first_rollout rollout
    join public.profiles profile on profile.college_id = rollout.college_id
    where profile.id = auth.uid() and profile.is_active and not profile.is_banned
      and profile.deleted_at is null and rollout.semester_id = p_semester_id
  )
$f$;
revoke all on function private.s1_course_first_enabled(uuid) from public, anon, authenticated;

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
  v_test_window tstzrange;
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

  v_test_window := private.s1_active_course_first_test_window(p_semester_id);
  IF v_test_window IS NOT NULL THEN
    v_open := lower(v_test_window);
    v_close := upper(v_test_window);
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

-- Only the administrative database owner can run this procedure. The normal
-- payment integrity and settlement triggers still validate the payment row.
create function private.s1_settle_course_first_test_invoice(p_invoice_id uuid)
returns void language plpgsql security invoker set search_path='' as $$
declare
  target private.tuition_registration_orders%rowtype;
  pilot private.s1_course_first_test_pilots%rowtype;
  payment_id uuid;
begin
  select o.* into target from private.tuition_registration_orders o
  where o.invoice_id=p_invoice_id;
  if not found then
    raise exception using errcode='42501', message='test_invoice_outside_pilot';
  end if;

  perform pg_advisory_xact_lock(hashtextextended(
    target.student_id::text||':'||target.semester_id::text, 0
  ));
  select p.* into pilot
  from private.s1_course_first_test_pilots p
  join public.profiles student on student.id=p.student_id
  join public.semesters s on s.id=p.semester_id
  where p.student_id=target.student_id and p.semester_id=target.semester_id
    and student.is_active and not student.is_banned and student.deleted_at is null
    and s.is_active and s.is_current
    and statement_timestamp() >= p.opens_at and statement_timestamp() < p.closes_at
  for update of p;
  if not found then
    raise exception using errcode='42501', message='test_invoice_outside_pilot';
  end if;

  if exists (select 1 from private.s1_course_first_test_settlements a
    where a.invoice_id=p_invoice_id and a.student_id=pilot.student_id
      and a.semester_id=pilot.semester_id) then
    return;
  end if;

  select o.* into target from private.tuition_registration_orders o
  join public.invoices i on i.id=o.invoice_id and i.student_id=o.student_id
  where o.invoice_id=p_invoice_id and o.student_id=pilot.student_id
    and o.semester_id=pilot.semester_id
    and o.created_at >= pilot.opens_at and o.created_at < pilot.closes_at
    and o.status='pending_payment' and o.group_id is null and o.section_id is null
    and o.hold_expires_at > statement_timestamp()
    and i.status='pending' and i.currency='EGP' and i.amount=o.total_amount
    and not exists (select 1 from public.payment_transactions p
      where p.invoice_id=i.id)
  for update of o, i;
  if not found then
    raise exception using errcode='42501', message='test_invoice_not_eligible';
  end if;

  insert into public.payment_transactions (
    invoice_id, student_id, amount, payment_method, transaction_ref, status,
    processed_at
  ) values (
    target.invoice_id, target.student_id, target.total_amount, 'test_settlement',
    'horus-fix007-test:'||target.invoice_id::text, 'paid', statement_timestamp()
  )
  returning id into payment_id;

  if not exists (select 1 from private.tuition_registration_orders o
    where o.id=target.id and o.status='paid_pending_registration') then
    raise exception using errcode='P0001', message='test_settlement_not_confirmed';
  end if;

  insert into private.s1_course_first_test_settlements (
    student_id, semester_id, invoice_id, transaction_id, operator_role
  ) values (
    target.student_id, target.semester_id, target.invoice_id, payment_id, current_user
  );
end;
$$;
revoke all on function private.s1_settle_course_first_test_invoice(uuid)
  from public, anon, authenticated, service_role;

commit;
