-- Resolve a folder deep link through the same audience rule as folder listings.
CREATE FUNCTION public.get_course_material_folder_path(
  p_course_id uuid, p_folder_id uuid
) RETURNS TABLE (id uuid, name text, depth bigint)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := academic_authz.require_live_request_actor();
  folder_owner uuid;
  folder_path uuid[];
BEGIN
  -- Establish an active, finite, single-owner path before invoking the shared
  -- audience rule. Missing, archived and malformed paths return no metadata.
  WITH RECURSIVE ancestry AS (
    SELECT folder.parent_id, folder.owner_id, ARRAY[folder.id] AS path
    FROM private.academic_draft_folders folder
    WHERE (folder.id, folder.course_id) = (p_folder_id, p_course_id)
      AND folder.archived_at IS NULL
    UNION ALL
    SELECT parent.parent_id, parent.owner_id, array_prepend(parent.id, child.path)
    FROM private.academic_draft_folders parent
    JOIN ancestry child ON (parent.id, parent.owner_id) = (child.parent_id, child.owner_id)
    WHERE parent.course_id = p_course_id AND parent.archived_at IS NULL
      AND NOT (parent.id = ANY(child.path))
  )
  SELECT ancestor.owner_id, ancestor.path INTO folder_owner, folder_path
  FROM ancestry ancestor WHERE ancestor.parent_id IS NULL;

  IF folder_path IS NULL OR NOT coalesce(
    private.can_read_course_material_folder(p_folder_id, p_course_id, folder_owner, actor_id), false
  ) THEN
    RETURN;
  END IF;

  RETURN QUERY
    SELECT folder.id, folder.name, step.ordinality - 1
    FROM unnest(folder_path) WITH ORDINALITY AS step(folder_id, ordinality)
    JOIN private.academic_draft_folders folder ON folder.id = step.folder_id
    ORDER BY step.ordinality;
END;
$$;

REVOKE ALL ON FUNCTION public.get_course_material_folder_path(uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_course_material_folder_path(uuid,uuid) TO authenticated;
