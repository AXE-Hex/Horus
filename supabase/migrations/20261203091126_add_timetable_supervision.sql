alter table public.schedules
  add column is_supervision boolean not null default false;

comment on column public.schedules.is_supervision is
  'Explicit supervision designation independent of schedule_type. Existing rows are unmarked until classified by an authorized source.';

notify pgrst, 'reload schema';
