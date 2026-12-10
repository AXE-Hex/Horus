-- Expose metadata through the same live audience policy as the material list.
CREATE FUNCTION public.get_course_material_file_details(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid
) RETURNS TABLE (
  title text, mime_type text, byte_count integer,
  available_at timestamptz, modified_at timestamptz, audience_kind text
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  RETURN QUERY
  SELECT coalesce(file.display_title, file.title), file.mime_type, file.byte_count,
    file.ready_at, coalesce(file.modified_at, file.ready_at), audience.kind
  FROM private.academic_draft_files file
  LEFT JOIN private.course_material_audiences audience ON audience.folder_id =
    private.course_material_audience_root(p_folder_id, file.course_id, file.owner_id)
  WHERE (file.id, file.course_id, coalesce(file.placement_folder_id, file.folder_id))
      = (p_file_id, p_course_id, p_folder_id)
    AND file.archived_at IS NULL AND file.deleted_at IS NULL AND file.ready_at IS NOT NULL
    AND private.can_read_course_material_folder(p_folder_id, file.course_id, file.owner_id, actor);
END;
$$;

REVOKE ALL ON FUNCTION public.get_course_material_file_details(uuid,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_course_material_file_details(uuid,uuid,uuid) TO authenticated;
