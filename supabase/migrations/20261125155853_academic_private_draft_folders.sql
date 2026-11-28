-- Private draft organization for the existing course upload workflow.
CREATE TABLE private.academic_draft_folders (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  course_id uuid NOT NULL REFERENCES public.courses(id) ON DELETE RESTRICT,
  owner_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  parent_id uuid,
  name text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  UNIQUE (id, course_id, owner_id),
  FOREIGN KEY (parent_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT,
  CHECK (parent_id IS DISTINCT FROM id),
  CHECK (name = btrim(name) AND char_length(name) BETWEEN 1 AND 120
    AND name NOT IN ('.', '..') AND name !~ '[[:cntrl:]]'
    AND strpos(name, '/') = 0 AND strpos(name, chr(92)) = 0)
);
CREATE UNIQUE INDEX academic_draft_folder_sibling_name
  ON private.academic_draft_folders (course_id, owner_id, parent_id, lower(name))
  NULLS NOT DISTINCT;
CREATE INDEX academic_draft_folder_owner_idx ON private.academic_draft_folders(owner_id);
ALTER TABLE private.academic_draft_folders ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.academic_draft_folders FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.academic_draft_folders FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION private.require_academic_draft_folder_owner(p_course_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  actor_id uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_course_id IS NULL OR NOT public.can_upload_storage_course_file(p_course_id::text)
     OR NOT EXISTS (
       SELECT 1
       FROM public.courses course
       JOIN public.departments department ON department.id = course.department_id
       JOIN public.profiles actor ON actor.id = actor_id
         AND actor.college_id = department.college_id
       WHERE course.id = p_course_id AND course.is_active
     ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_FOLDER_UNAVAILABLE';
  END IF;
  RETURN actor_id;
END;
$$;
REVOKE ALL ON FUNCTION private.require_academic_draft_folder_owner(uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.list_academic_draft_folders(
  p_course_id uuid, p_parent_id uuid DEFAULT NULL,
  p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
)
RETURNS TABLE (id uuid, parent_id uuid, name text, created_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY
  SELECT folder.id, folder.parent_id, folder.name, folder.created_at
  FROM private.academic_draft_folders folder
  WHERE folder.course_id = p_course_id AND folder.owner_id = actor_id
    AND folder.parent_id IS NOT DISTINCT FROM p_parent_id
  ORDER BY lower(folder.name), folder.id
  OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.create_academic_draft_folder(
  p_course_id uuid, p_parent_id uuid, p_name text
) RETURNS uuid LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
  folder_name text := btrim(p_name);
  folder_id uuid;
BEGIN
  IF folder_name IS NULL OR char_length(folder_name) NOT BETWEEN 1 AND 120
    OR folder_name IN ('.', '..') OR folder_name ~ '[[:cntrl:]]'
    OR strpos(folder_name, '/') > 0 OR strpos(folder_name, chr(92)) > 0
  THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_NAME_INVALID';
  END IF;
  IF p_parent_id IS NOT NULL AND NOT EXISTS (
    SELECT 1 FROM private.academic_draft_folders folder
    WHERE folder.id = p_parent_id AND folder.course_id = p_course_id
      AND folder.owner_id = actor_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_FOLDER_UNAVAILABLE';
  END IF;

  INSERT INTO private.academic_draft_folders (course_id, owner_id, parent_id, name)
  VALUES (p_course_id, actor_id, p_parent_id, folder_name)
  ON CONFLICT (course_id, owner_id, parent_id, lower(name)) DO NOTHING
  RETURNING id INTO folder_id;
  IF folder_id IS NULL THEN
    SELECT folder.id INTO STRICT folder_id FROM private.academic_draft_folders folder
    WHERE folder.course_id = p_course_id AND folder.owner_id = actor_id
      AND folder.parent_id IS NOT DISTINCT FROM p_parent_id
      AND lower(folder.name) = lower(folder_name);
    RETURN folder_id;
  END IF;

  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'create', 'academic_draft_folders', folder_id,
    jsonb_build_object('course_id', p_course_id, 'parent_id', p_parent_id));
  RETURN folder_id;
END;
$$;

REVOKE ALL ON FUNCTION public.list_academic_draft_folders(uuid, uuid, integer, integer),
  public.create_academic_draft_folder(uuid, uuid, text)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_academic_draft_folders(uuid, uuid, integer, integer),
  public.create_academic_draft_folder(uuid, uuid, text) TO authenticated;
