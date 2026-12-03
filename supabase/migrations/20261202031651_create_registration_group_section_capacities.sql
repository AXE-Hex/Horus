-- Keep the existing group RPC and its Dean and college scope in charge of
-- creation. Apply the reviewed allocation in the same database transaction.
create function public.create_registration_group_with_sections(
  p_semester_id uuid,
  p_college_id uuid,
  p_name text,
  p_capacity integer,
  p_section_names text[],
  p_section_capacities integer[]
) returns uuid
language plpgsql
security definer
set search_path = ''
as $function$
declare
  v_id uuid;
  v_count integer := cardinality(p_section_names);
begin
  if p_name is null or length(btrim(p_name)) not between 1 and 100
     or p_capacity is null or p_capacity < 1
     or v_count is null or v_count not between 1 and 20
     or array_ndims(p_section_names) is distinct from 1
     or array_ndims(p_section_capacities) is distinct from 1
     or array_lower(p_section_names, 1) is distinct from 1
     or cardinality(p_section_capacities) is distinct from v_count
     or exists (
       select 1 from unnest(p_section_names) as names(name)
       where name is null or length(btrim(name)) not between 1 and 100
     )
     or (select count(distinct lower(btrim(name)))
         from unnest(p_section_names) as names(name)) <> v_count
     or exists (
       select 1 from unnest(p_section_capacities) as seats(capacity)
       where capacity is null or capacity < 1
     )
     or (select sum(capacity)
         from unnest(p_section_capacities) as seats(capacity)) is distinct from p_capacity::bigint
  then
    raise exception using errcode = '22023', message = 'validation';
  end if;

  v_id := public.create_registration_group(
    p_semester_id, p_college_id, p_name, p_capacity, p_section_names
  );

  update public.registration_sections as section
  set capacity = requested.capacity
  from unnest(p_section_names, p_section_capacities) as requested(name, capacity)
  where section.group_id = v_id and section.name = btrim(requested.name);

  update public.registration_capacity_events as event
  set capacity = section.capacity
  from public.registration_sections as section
  where section.group_id = v_id and section.id = event.section_id;

  return v_id;
end;
$function$;

revoke all on function public.create_registration_group_with_sections(
  uuid, uuid, text, integer, text[], integer[]
) from public, anon, authenticated;
grant execute on function public.create_registration_group_with_sections(
  uuid, uuid, text, integer, text[], integer[]
) to authenticated;
