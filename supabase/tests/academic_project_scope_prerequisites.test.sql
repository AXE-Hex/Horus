begin;

create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;
select plan(9);

select has_table('private', 'schedule_academic_programs', 'Program table exists');
select has_table('private', 'student_academic_year_status', 'Academic standing table exists');
select has_table('private', 'student_program_memberships', 'Program membership table exists');
select has_column('private', 'schedule_academic_programs', 'supervising_department_id', 'Program supervisor column exists');

select ok(
  (
    select count(*) = 3 and bool_and(relrowsecurity and relforcerowsecurity)
    from pg_class
    where oid in (
      'private.schedule_academic_programs'::regclass,
      'private.student_academic_year_status'::regclass,
      'private.student_program_memberships'::regclass
    )
  ),
  'Academic project scope tables enforce RLS, including for table owners'
);

select ok(
  not exists (
    select 1
    from unnest(array['anon', 'authenticated']) as client(role_name)
    cross join unnest(array[
      'private.schedule_academic_programs',
      'private.student_academic_year_status',
      'private.student_program_memberships'
    ]) as scope(table_name)
    where has_table_privilege(role_name, table_name, 'SELECT, INSERT, UPDATE, DELETE')
  ),
  'Client roles cannot read or write private academic scope tables'
);

select ok(
  exists (
    select 1 from pg_constraint
    where conrelid = 'private.schedule_academic_programs'::regclass
      and conname = 'schedule_program_supervising_department_fk'
      and confrelid = 'public.departments'::regclass
      and array_length(conkey, 1) = 2
      and array_length(confkey, 1) = 2
  ),
  'Supervising department and college are checked together'
);

select ok(
  to_regprocedure('public.list_academic_projects(uuid,integer,integer)') is not null,
  'Project catalog was installed after its academic scope prerequisites'
);

select ok(
  to_regprocedure('public.get_academic_project_creation_options(uuid)') is not null,
  'Project creation options were installed after the same prerequisites'
);

select * from finish();
rollback;
