select
  (select count(*) from supabase_migrations.schema_migrations) as migration_records,
  (select count(*) from private.s1_course_first_rollout) as enabled_scopes,
  (select count(*) from auth.users where email like 'fix007-smoke-%@example.invalid') as synthetic_auth_rows,
  (select count(*) from public.semesters where code='fix007-smoke-rehearsal') as synthetic_term_rows,
  (select count(*) from public.payment_transactions where transaction_ref like 'fix007-smoke:%') as synthetic_payment_rows,
  (select count(*) from public.registration_windows
   where is_published and opens_at<=now() and closes_at>now()) as open_published_windows,
  exists(select 1 from pg_constraint
    where conrelid='private.tuition_registration_orders'::regclass and contype='u'
      and pg_get_constraintdef(oid)='UNIQUE (student_id, semester_id)') as one_order_per_student_term,
  (select bool_and(pg_get_functiondef(p.oid) like '%pg_advisory_xact_lock%'
     and pg_get_functiondef(p.oid) like '%horus:s1:schedule-integrity%')
   from pg_proc p join pg_namespace n on n.oid=p.pronamespace
   where n.nspname='public' and p.proname in
     ('begin_course_first_registration','confirm_paid_registration_timetable')) as payment_and_capacity_serialize;
