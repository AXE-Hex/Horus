-- List the current display title while keeping the validated upload descriptor immutable.
CREATE OR REPLACE FUNCTION public.list_course_material_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text, byte_count integer, ready_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT f.id, coalesce(f.display_title, f.title), f.mime_type, f.byte_count, f.ready_at
  FROM private.academic_draft_files f
  WHERE f.course_id = p_course_id AND coalesce(f.placement_folder_id, f.folder_id) = p_folder_id
    AND f.archived_at IS NULL AND f.ready_at IS NOT NULL
    AND private.can_read_course_material_folder(p_folder_id, f.course_id, f.owner_id, actor)
  ORDER BY f.ready_at DESC, f.id OFFSET p_offset LIMIT p_limit;
END;
$$;
