-- Remove the logical file entry while retaining verified bytes and references.
ALTER TABLE private.academic_draft_files ADD COLUMN deleted_at timestamptz;
ALTER TABLE private.academic_draft_files
  ADD CONSTRAINT academic_material_deleted_not_restorable
  CHECK (deleted_at IS NULL OR archived_at IS NOT NULL) NOT VALID;

CREATE OR REPLACE FUNCTION public.list_archived_academic_draft_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT entry.id, coalesce(entry.display_title, entry.title), entry.mime_type
  FROM private.academic_draft_files entry
  WHERE (coalesce(entry.placement_folder_id, entry.folder_id), entry.course_id, entry.owner_id) = (p_folder_id, p_course_id, actor_id)
    AND entry.ready_at IS NOT NULL AND entry.archived_at IS NOT NULL AND entry.deleted_at IS NULL
  ORDER BY entry.archived_at DESC, entry.id OFFSET p_offset LIMIT p_limit;
END;
$$;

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
    AND file.ready_at IS NOT NULL AND file.deleted_at IS NULL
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

CREATE FUNCTION public.delete_course_material_file(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid
) RETURNS void LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  previous_archive timestamptz;
  previous_delete timestamptz;
  removed_at timestamptz;
BEGIN
  PERFORM private.lock_academic_draft_tree(p_course_id, actor);
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF private.course_material_audience_root(p_folder_id, p_course_id, actor) IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
  END IF;

  SELECT file.archived_at, file.deleted_at INTO previous_archive, previous_delete
  FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, file.owner_id, coalesce(file.placement_folder_id, file.folder_id))
    = (p_file_id, p_course_id, actor, p_folder_id)
    AND file.ready_at IS NOT NULL
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'MATERIAL_FILE_UNAVAILABLE';
  END IF;
  IF previous_delete IS NOT NULL THEN RETURN; END IF;

  removed_at := clock_timestamp();
  UPDATE private.academic_draft_files
  SET deleted_at = removed_at, archived_at = coalesce(previous_archive, removed_at)
  WHERE id = p_file_id;
  INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor, 'delete', 'academic_draft_files', p_file_id,
      jsonb_build_object('operation','direct_material_remove','course_id',p_course_id,
        'folder_id',p_folder_id,'deleted_at',removed_at));
END;
$$;

REVOKE ALL ON FUNCTION public.delete_course_material_file(uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.delete_course_material_file(uuid,uuid,uuid)
  TO authenticated;
