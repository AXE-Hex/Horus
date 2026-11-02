-- Reassert the existing safe-directory contract after a deployed table-wide
-- SELECT grant. RLS limits rows; it cannot hide private columns on visible rows.
REVOKE SELECT ON public.profiles FROM PUBLIC, anon, authenticated;

-- Remove explicit column grants as well, including future private columns.
DO $profile_select_boundary$
DECLARE
  profile_columns text;
BEGIN
  SELECT string_agg(format('%I', attname), ', ' ORDER BY attnum)
    INTO profile_columns
  FROM pg_attribute
  WHERE attrelid = 'public.profiles'::regclass
    AND attnum > 0 AND NOT attisdropped;

  EXECUTE format(
    'REVOKE SELECT (%s) ON public.profiles FROM PUBLIC, anon, authenticated',
    profile_columns
  );
END
$profile_select_boundary$;

GRANT SELECT (
  id, full_name, full_name_ar, avatar_url,
  college_id, department_id, created_at, updated_at
) ON public.profiles TO authenticated;
