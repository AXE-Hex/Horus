alter table private.academic_project_attachments
  add column cleanup_attempted_at timestamptz;

create index academic_project_discarded_cleanup_idx
  on private.academic_project_attachments (cleanup_attempted_at nulls first, id)
  where state = 'discarded';

create function public.claim_discarded_project_attachment_cleanup()
returns uuid[] language sql security definer set search_path = '' as $$
  with candidates as (
    select f.id
    from private.academic_project_attachments f
    where f.state = 'discarded'
      and (f.cleanup_attempted_at is null
        or f.cleanup_attempted_at < statement_timestamp() - interval '1 minute')
      and exists (
        select 1 from storage.objects o
        where o.bucket_id = 'academic-project-attachments' and o.name = f.id::text
      )
      and not exists (
        select 1 from private.academic_project_submission_attachments l
        where l.attachment_id = f.id
      )
    order by f.cleanup_attempted_at nulls first, f.id
    limit 50
    for update of f skip locked
  ), claimed as (
    update private.academic_project_attachments f
    set cleanup_attempted_at = statement_timestamp()
    from candidates c
    where f.id = c.id
    returning f.id
  )
  select coalesce(array_agg(id order by id), '{}'::uuid[]) from claimed;
$$;

revoke all on function public.claim_discarded_project_attachment_cleanup()
  from public, anon, authenticated;
grant execute on function public.claim_discarded_project_attachment_cleanup() to service_role;
