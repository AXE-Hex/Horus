with expected_rpc(signature) as (
  values ('public.begin_course_first_registration(uuid,uuid[])'),
         ('public.confirm_paid_registration_timetable(uuid,uuid,uuid)'),
         ('public.get_paid_registration_groups(uuid)'),
         ('public.get_paid_registration_timetable(uuid,uuid,uuid)')
), expected_tbl(relation) as (
  values ('public.invoices'), ('public.payment_transactions'), ('public.student_registrations'),
         ('public.student_course_registrations'), ('public.enrollments'),
         ('private.tuition_registration_orders'), ('private.s1_course_first_rollout')
), rpc as (
  select e.signature, p.oid is not null as installed, p.prosecdef as security_definer,
    has_function_privilege('authenticated',p.oid,'EXECUTE') as authenticated_execute,
    has_function_privilege('anon',p.oid,'EXECUTE') as anon_execute
  from expected_rpc e left join pg_proc p on p.oid=to_regprocedure(e.signature)
), relations as (
  select e.relation, c.relrowsecurity as rls, c.relforcerowsecurity as forced_rls,
    (has_any_column_privilege('authenticated',c.oid,'INSERT')
      or has_any_column_privilege('authenticated',c.oid,'UPDATE')
      or has_table_privilege('authenticated',c.oid,'DELETE')) as authenticated_write,
    (has_any_column_privilege('anon',c.oid,'INSERT')
      or has_any_column_privilege('anon',c.oid,'UPDATE')
      or has_table_privilege('anon',c.oid,'DELETE')) as anon_write
  from expected_tbl e left join pg_class c on c.oid=to_regclass(e.relation)
)
select
  (select jsonb_agg(to_jsonb(rpc) order by signature) from rpc) as endpoints,
  (select jsonb_agg(to_jsonb(relations) order by relation) from relations) as protected_relations,
  (select jsonb_agg(to_jsonb(h) order by version) from
    (select version,name from supabase_migrations.schema_migrations
     where name = 'fix007_stage_course_first_registration') h) as fix007_migration,
  (select count(*) from private.s1_course_first_rollout) as enabled_scopes,
  (select count(*) from public.registration_windows
    where is_published and opens_at<=now() and closes_at>now()) as open_published_windows,
  (select count(*) from private.tuition_registration_orders) as tuition_orders,
  (select count(*) from public.registration_groups) as registration_groups,
  (select count(*) from public.registration_sections) as registration_sections,
  (select count(*) from public.schedules) as schedules,
  (select count(*) from pg_trigger t join pg_proc p on p.oid=t.tgfoid
    where p.proname='s1_require_paid_registration' and t.tgenabled in ('O','A')
      and t.tgrelid in ('public.student_registrations'::regclass,
        'public.student_course_registrations'::regclass,'public.enrollments'::regclass)) as paid_guard_triggers,
  (select count(*) from pg_trigger t join pg_proc p on p.oid=t.tgfoid
    where p.proname='s1_settle_tuition_registration' and t.tgenabled in ('O','A')
      and t.tgrelid='public.payment_transactions'::regclass) as settlement_triggers;
