-- Give the authorized owner a read-only lineage of completed replacements.
CREATE FUNCTION public.list_course_material_version_history(
  p_course_id uuid,
  p_folder_id uuid,
  p_file_id uuid,
  p_offset integer DEFAULT 0,
  p_limit integer DEFAULT 24
) RETURNS TABLE (id uuid, title text, replaced_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 50 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  IF private.require_owned_academic_draft_folder(p_course_id, p_folder_id) IS DISTINCT FROM actor
    OR private.course_material_audience_root(p_folder_id, p_course_id, actor) IS NULL
    OR NOT EXISTS (
      SELECT 1 FROM private.academic_draft_files file
      WHERE (file.id, file.course_id, file.owner_id, coalesce(file.placement_folder_id, file.folder_id))
        = (p_file_id, p_course_id, actor, p_folder_id)
      AND file.ready_at IS NOT NULL AND file.archived_at IS NULL AND file.deleted_at IS NULL
    ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
  END IF;

  RETURN QUERY
  WITH RECURSIVE history(depth, previous_id, completed_at, seen) AS (
    SELECT 1, receipt.previous_file_id, receipt.completed_at, ARRAY[p_file_id, receipt.previous_file_id]
    FROM private.course_material_replacements receipt
    WHERE receipt.upload_id = p_file_id AND receipt.course_id = p_course_id
      AND receipt.owner_id = actor AND receipt.completed_at IS NOT NULL
    UNION ALL
    SELECT history.depth + 1, receipt.previous_file_id, receipt.completed_at, history.seen || receipt.previous_file_id
    FROM history
    JOIN private.course_material_replacements receipt ON receipt.upload_id = history.previous_id
      AND receipt.course_id = p_course_id AND receipt.owner_id = actor AND receipt.completed_at IS NOT NULL
    WHERE NOT receipt.previous_file_id = ANY(history.seen)
  )
  SELECT file.id, coalesce(file.display_title, file.title), history.completed_at
  FROM history
  JOIN private.academic_draft_files file ON (file.id, file.course_id, file.owner_id)
    = (history.previous_id, p_course_id, actor)
  WHERE file.ready_at IS NOT NULL AND file.deleted_at IS NULL
  ORDER BY history.depth
  OFFSET p_offset LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.list_course_material_version_history(uuid,uuid,uuid,integer,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_course_material_version_history(uuid,uuid,uuid,integer,integer)
  TO authenticated;
