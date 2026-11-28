-- Search only the ready files in a currently owned folder. Older clients keep
-- their existing list functions and default pagination.
CREATE FUNCTION public.search_academic_draft_files(
  p_course_id uuid,
  p_folder_id uuid,
  p_query text,
  p_archived boolean,
  p_sort text,
  p_offset integer,
  p_limit integer
) RETURNS TABLE (id uuid, title text, mime_type text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  needle text := lower(btrim(p_query));
BEGIN
  IF needle IS NULL OR char_length(needle) > 120 OR needle ~ '[[:cntrl:]]'
     OR p_archived IS NULL OR p_sort IS NULL OR p_sort NOT IN ('recent', 'title')
     OR p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_SEARCH_INVALID';
  END IF;

  RETURN QUERY
  SELECT file.id, coalesce(file.display_title, file.title), file.mime_type
  FROM private.academic_draft_files file
  WHERE (coalesce(file.placement_folder_id, file.folder_id), file.course_id, file.owner_id)
       = (p_folder_id, p_course_id, actor_id)
    AND file.ready_at IS NOT NULL
    AND (file.archived_at IS NOT NULL) = p_archived
    AND (needle = '' OR strpos(lower(coalesce(file.display_title, file.title)), needle) > 0)
  ORDER BY
    CASE WHEN p_sort = 'title' THEN lower(coalesce(file.display_title, file.title)) END,
    CASE WHEN p_sort = 'recent' THEN coalesce(file.archived_at, file.ready_at) END DESC,
    file.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.search_academic_draft_files(uuid, uuid, text, boolean, text, integer, integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.search_academic_draft_files(uuid, uuid, text, boolean, text, integer, integer)
  TO authenticated;
