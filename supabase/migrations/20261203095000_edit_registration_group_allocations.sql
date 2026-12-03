create table private.registration_group_allocation_audit (
  id bigint generated always as identity primary key,
  group_id uuid not null references public.registration_groups(id) on delete restrict,
  actor_id uuid not null references public.profiles(id) on delete restrict,
  before_capacity integer not null,
  after_capacity integer not null,
  changes jsonb not null,
  created_at timestamptz not null default clock_timestamp()
);
create index registration_group_allocation_audit_group_idx
 on private.registration_group_allocation_audit(group_id,created_at desc);
create index registration_group_allocation_audit_actor_idx
 on private.registration_group_allocation_audit(actor_id);
alter table private.registration_group_allocation_audit enable row level security;
alter table private.registration_group_allocation_audit force row level security;
revoke all on private.registration_group_allocation_audit from public,anon,authenticated;

create function private.registration_allocation_held_seats(
  p_group_id uuid, p_section_id uuid, p_course_id uuid
) returns integer language plpgsql stable security invoker set search_path = '' as $$
begin
  if to_regclass('private.tuition_registration_orders') is null then
    return 0;
  end if;
  if to_regprocedure('private.s1_pending_seat_count(uuid,uuid,uuid,uuid)') is null then
    raise exception using errcode='P0001', message='capacity_policy_unavailable';
  end if;
  return private.s1_pending_seat_count(p_group_id,p_section_id,p_course_id,null);
end;
$$;
revoke all on function private.registration_allocation_held_seats(uuid,uuid,uuid)
 from public,anon,authenticated;

-- Same authority as the existing group capacity operation, with an explicit
-- allocation and a compare-and-swap guard for stale editor snapshots.
create function public.set_registration_group_allocations(
  p_group_id uuid, p_expected_capacity integer, p_capacity integer,
  p_section_ids uuid[], p_expected_section_capacities integer[], p_section_capacities integer[]
) returns void language plpgsql security definer set search_path = '' as $$
declare
  actor uuid := auth.uid();
  target public.registration_groups;
  section record;
  section_count integer := cardinality(p_section_ids);
begin
  if actor is null or public.is_active_university_member() is distinct from true
    or public.get_my_role()::text is distinct from 'dean'
    or not exists (
      select 1 from public.registration_groups g where g.id=p_group_id
        and public.s1_can_manage_academic_scope(g.college_id)
    ) then
    raise exception using errcode='42501', message='forbidden';
  end if;
  if p_expected_capacity is null or p_capacity is null or p_capacity < 1
    or section_count is null or section_count not between 1 and 20
    or array_ndims(p_section_ids) is distinct from 1
    or array_ndims(p_expected_section_capacities) is distinct from 1
    or array_ndims(p_section_capacities) is distinct from 1
    or cardinality(p_expected_section_capacities) is distinct from section_count
    or cardinality(p_section_capacities) is distinct from section_count
    or (select count(distinct id) from unnest(p_section_ids) section_id(id)) <> section_count
    or exists (select 1 from unnest(p_section_capacities) seats(capacity) where capacity is null or capacity < 1)
    or (select sum(capacity) from unnest(p_section_capacities) seats(capacity)) is distinct from p_capacity::bigint then
    raise exception using errcode='22023', message='validation';
  end if;
  perform pg_advisory_xact_lock(hashtextextended('horus:s1:schedule-integrity',0));
  select * into target from public.registration_groups g where g.id=p_group_id
    and public.s1_can_manage_academic_scope(g.college_id) for update;
  if not found then
    raise exception using errcode='42501', message='forbidden';
  end if;
  if target.capacity <> p_expected_capacity
    or section_count <> (select count(*) from public.registration_sections where group_id=p_group_id)
    or exists (
      select 1 from unnest(p_section_ids,p_expected_section_capacities) expected(id,capacity)
      left join public.registration_sections s on s.id=expected.id and s.group_id=p_group_id
      where s.id is null or s.capacity is distinct from expected.capacity
    ) then
    raise exception using errcode='P0001', message='conflict';
  end if;

  if p_capacity < private.registration_allocation_held_seats(p_group_id,null,null)
      + (select count(*) from public.student_registrations where registration_group_id=p_group_id)
    or exists (
      select 1 from public.course_sections cs
      join public.student_course_registrations scr on scr.course_section_id=cs.id
      where cs.registration_group_id=p_group_id
      group by cs.course_id,cs.id
      having count(*) + private.registration_allocation_held_seats(p_group_id,null,cs.course_id) > p_capacity
    ) then
    raise exception using errcode='P0001', message='capacity_below_occupancy';
  end if;
  for section in
    select s.id, requested.capacity
    from public.registration_sections s
    join unnest(p_section_ids,p_section_capacities) requested(id,capacity) on requested.id=s.id
    where s.group_id=p_group_id order by s.id for update of s
  loop
    if section.capacity < private.registration_allocation_held_seats(p_group_id,section.id,null)
        + (select count(*) from public.student_registrations where registration_section_id=section.id)
      or exists (
        select 1 from public.course_sub_sections css
        join public.course_sections cs on cs.id=css.section_id
        join public.student_course_registrations scr on scr.course_sub_section_id=css.id
        where cs.registration_group_id=p_group_id and css.registration_section_id=section.id
        group by cs.course_id,css.id
        having count(*) + private.registration_allocation_held_seats(p_group_id,section.id,cs.course_id) > section.capacity
      ) then
      raise exception using errcode='P0001', message='capacity_below_occupancy';
    end if;
  end loop;

  update public.registration_groups set capacity=p_capacity where id=p_group_id;
  update public.registration_sections s set capacity=allocation.capacity
    from unnest(p_section_ids,p_section_capacities) allocation(id,capacity)
    where s.id=allocation.id and s.group_id=p_group_id;
  update public.course_sections set max_students=p_capacity where registration_group_id=p_group_id;
  update public.course_sub_sections css set max_students=s.capacity
    from public.registration_sections s
    join public.course_sections cs on cs.registration_group_id=s.group_id
    where css.section_id=cs.id and css.registration_section_id=s.id and s.group_id=p_group_id;
  insert into public.registration_capacity_events(section_id,registered_count,capacity)
  select s.id,count(r.student_id)::integer,s.capacity
    from public.registration_sections s
    left join public.student_registrations r on r.registration_section_id=s.id
    where s.group_id=p_group_id group by s.id,s.capacity
  on conflict(section_id) do update set
    registered_count=excluded.registered_count,capacity=excluded.capacity,updated_at=now();

  insert into private.registration_group_allocation_audit(group_id,actor_id,before_capacity,after_capacity,changes)
  select p_group_id,actor,target.capacity,p_capacity,jsonb_agg(
    jsonb_build_object('section_id',id,'before',before_capacity,'after',after_capacity) order by id
  )
  from unnest(p_section_ids,p_expected_section_capacities,p_section_capacities)
    delta(id,before_capacity,after_capacity);
end;
$$;

revoke all on function public.set_registration_group_allocations(uuid,integer,integer,uuid[],integer[],integer[])
 from public,anon,authenticated;
grant execute on function public.set_registration_group_allocations(uuid,integer,integer,uuid[],integer[],integer[])
 to authenticated;


-- Advertise edit data only to an actor who can issue the existing management
-- operation. Older clients and unauthorized readers can keep their read views.
create function public.get_registration_group_allocations(p_group_id uuid)
returns jsonb language sql stable security definer set search_path='' as $$
  select jsonb_build_object('id',g.id,'name',g.name,'capacity',g.capacity,'sections',coalesce((
    select jsonb_agg(jsonb_build_object('id',s.id,'name',s.name,'capacity',s.capacity) order by s.name,s.id)
    from public.registration_sections s where s.group_id=g.id
  ),'[]'::jsonb))
  from public.registration_groups g where g.id=p_group_id
    and auth.uid() is not null and public.is_active_university_member()
    and public.get_my_role()::text='dean' and public.s1_can_manage_academic_scope(g.college_id);
$$;

revoke all on function public.get_registration_group_allocations(uuid) from public,anon,authenticated;
grant execute on function public.get_registration_group_allocations(uuid) to authenticated;
