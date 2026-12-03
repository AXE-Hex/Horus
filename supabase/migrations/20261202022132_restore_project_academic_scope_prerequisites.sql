-- These schema contracts previously existed outside the checked-in chain.
-- Restore only the structures required by Academic Projects. University
-- programs, academic standing, and membership are supplied by authorized data.
create table if not exists private.schedule_academic_programs (
  id uuid primary key default gen_random_uuid(),
  college_id uuid not null references public.colleges(id),
  program_code text not null,
  regulation_year integer not null check (regulation_year >= 1900),
  name_en text not null,
  name_ar text not null,
  plan_status text not null check (plan_status in ('reviewed_plan', 'proposed_plan')),
  unique (college_id, program_code, regulation_year),
  unique (id, college_id)
);

alter table private.schedule_academic_programs
  add column if not exists supervising_department_id uuid;

do $migration$
begin
  if not exists (
    select 1
    from pg_constraint
    where conrelid = 'private.schedule_academic_programs'::regclass
      and conname = 'schedule_program_supervising_department_fk'
  ) then
    alter table private.schedule_academic_programs
      add constraint schedule_program_supervising_department_fk
      foreign key (supervising_department_id, college_id)
      references public.departments(id, college_id) on delete restrict;
  end if;
end
$migration$;

create table if not exists private.student_academic_year_status (
  student_id uuid not null references public.profiles(id) on delete cascade,
  academic_year text not null check (length(btrim(academic_year)) > 0),
  study_level smallint not null check (study_level between 1 and 10),
  year_attempt smallint not null check (year_attempt >= 1),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (student_id, academic_year)
);

create table if not exists private.student_program_memberships (
  student_id uuid not null references public.profiles(id) on delete restrict,
  academic_year text not null check (academic_year ~ '^[0-9]{4}/[0-9]{4}$'),
  program_id uuid not null references private.schedule_academic_programs(id) on delete restrict,
  assigned_at timestamptz not null default now(),
  assigned_by uuid references public.profiles(id),
  primary key (student_id, academic_year)
);

alter table private.schedule_academic_programs enable row level security;
alter table private.schedule_academic_programs force row level security;
alter table private.student_academic_year_status enable row level security;
alter table private.student_academic_year_status force row level security;
alter table private.student_program_memberships enable row level security;
alter table private.student_program_memberships force row level security;

revoke all on table
  private.schedule_academic_programs,
  private.student_academic_year_status,
  private.student_program_memberships
from public, anon, authenticated;
