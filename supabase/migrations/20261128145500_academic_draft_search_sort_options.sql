-- Historical modification times were not recorded. Leave those times unknown
-- until a row is actually edited rather than backdating the migration.
ALTER TABLE private.academic_draft_files ADD COLUMN modified_at timestamptz;
ALTER TABLE private.academic_draft_files ALTER COLUMN modified_at SET DEFAULT statement_timestamp();
ALTER TABLE private.academic_draft_folders ADD COLUMN modified_at timestamptz;
ALTER TABLE private.academic_draft_folders ALTER COLUMN modified_at SET DEFAULT statement_timestamp();

CREATE FUNCTION private.touch_academic_draft_modified_at()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  NEW.modified_at := statement_timestamp();
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.touch_academic_draft_modified_at()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER academic_draft_file_modified_at
BEFORE UPDATE ON private.academic_draft_files
FOR EACH ROW WHEN (OLD IS DISTINCT FROM NEW)
EXECUTE FUNCTION private.touch_academic_draft_modified_at();

CREATE TRIGGER academic_draft_folder_modified_at
BEFORE UPDATE ON private.academic_draft_folders
FOR EACH ROW WHEN (OLD IS DISTINCT FROM NEW)
EXECUTE FUNCTION private.touch_academic_draft_modified_at();

CREATE OR REPLACE FUNCTION public.search_academic_draft_files(
  p_course_id uuid, p_folder_id uuid, p_query text, p_archived boolean,
  p_sort text, p_offset integer, p_limit integer
) RETURNS TABLE (id uuid, title text, mime_type text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  needle text;
BEGIN
  IF p_query IS NULL OR char_length(p_query) > 120 OR p_query ~ '[[:cntrl:]]'
     OR p_archived IS NULL OR p_sort IS NULL
     OR p_sort NOT IN ('recent', 'title', 'created', 'modified', 'size', 'type')
     OR p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_SEARCH_INVALID';
  END IF;
  needle := lower(btrim(p_query));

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
    CASE WHEN p_sort = 'created' THEN file.reserved_at END DESC,
    CASE WHEN p_sort = 'modified' THEN file.modified_at END DESC NULLS LAST,
    CASE WHEN p_sort = 'size' THEN file.byte_count END DESC,
    CASE WHEN p_sort = 'type' THEN file.mime_type END,
    file.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.search_academic_draft_folders(
  p_course_id uuid, p_parent_id uuid, p_query text, p_archived boolean,
  p_sort text, p_offset integer, p_limit integer
) RETURNS TABLE (id uuid, name text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
  needle text;
BEGIN
  IF p_parent_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_parent_id);
  END IF;
  IF p_query IS NULL OR char_length(p_query) > 120 OR p_query ~ '[[:cntrl:]]'
     OR p_archived IS NULL OR p_sort IS NULL OR p_sort NOT IN ('title', 'created', 'modified')
     OR p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_SEARCH_INVALID';
  END IF;
  needle := lower(btrim(p_query));

  RETURN QUERY
  SELECT folder.id, folder.name
  FROM private.academic_draft_folders folder
  WHERE (folder.course_id, folder.owner_id) = (p_course_id, actor_id)
    AND folder.parent_id IS NOT DISTINCT FROM p_parent_id
    AND (folder.archived_at IS NOT NULL) = p_archived
    AND (needle = '' OR strpos(lower(folder.name), needle) > 0)
  ORDER BY
    CASE WHEN p_sort = 'title' THEN lower(folder.name) END,
    CASE WHEN p_sort = 'created' THEN folder.created_at END DESC,
    CASE WHEN p_sort = 'modified' THEN folder.modified_at END DESC NULLS LAST,
    folder.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.search_academic_draft_folders(uuid, uuid, text, boolean, text, integer, integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.search_academic_draft_folders(uuid, uuid, text, boolean, text, integer, integer)
  TO authenticated;
