-- Filter before pagination, using the same live-session audience guard for
-- existing clients and for the searchable materials interface.
CREATE FUNCTION public.search_course_material_folders(
  p_course_id uuid, p_parent_id uuid, p_query text, p_sort text, p_offset integer, p_limit integer
) RETURNS TABLE (id uuid, parent_id uuid, name text, created_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_query IS NULL OR length(p_query) > 120 OR p_query ~ '[[:cntrl:]]' OR p_sort IS NULL
    OR p_sort NOT IN ('title', 'created', 'modified')
    OR p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT f.id, f.parent_id, f.name, f.created_at
  FROM private.academic_draft_folders f
  WHERE f.course_id = p_course_id AND f.parent_id IS NOT DISTINCT FROM p_parent_id
    AND strpos(lower(f.name), lower(btrim(p_query))) > 0
    AND private.can_read_course_material_folder(f.id, f.course_id, f.owner_id, actor)
  ORDER BY CASE WHEN p_sort = 'title' THEN lower(f.name) END,
    CASE WHEN p_sort = 'created' THEN f.created_at END DESC,
    CASE WHEN p_sort = 'modified' THEN coalesce(f.modified_at, f.created_at) END DESC,
    f.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.search_course_material_files(
  p_course_id uuid, p_folder_id uuid, p_query text, p_sort text, p_kind text,
  p_offset integer, p_limit integer
) RETURNS TABLE (id uuid, title text, mime_type text, byte_count integer, ready_at timestamptz)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor uuid := academic_authz.require_live_request_actor();
BEGIN
  IF p_query IS NULL OR length(p_query) > 120 OR p_query ~ '[[:cntrl:]]' OR p_sort IS NULL
    OR p_sort NOT IN ('title', 'recent', 'created', 'modified', 'size', 'type')
    OR p_kind IS NULL OR p_kind NOT IN ('all', 'image', 'video', 'document')
    OR p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT f.id, coalesce(f.display_title, f.title), f.mime_type, f.byte_count, f.ready_at
  FROM private.academic_draft_files f
  WHERE f.course_id = p_course_id AND coalesce(f.placement_folder_id, f.folder_id) = p_folder_id
    AND f.archived_at IS NULL AND f.deleted_at IS NULL AND f.ready_at IS NOT NULL
    AND strpos(lower(coalesce(f.display_title, f.title)), lower(btrim(p_query))) > 0
    AND CASE p_kind
      WHEN 'all' THEN true
      WHEN 'image' THEN starts_with(f.mime_type, 'image/')
      WHEN 'video' THEN starts_with(f.mime_type, 'video/')
      WHEN 'document' THEN f.mime_type = 'application/pdf' OR starts_with(f.mime_type, 'text/')
      ELSE false END
    AND private.can_read_course_material_folder(p_folder_id, f.course_id, f.owner_id, actor)
  ORDER BY CASE WHEN p_sort = 'recent' THEN f.ready_at END DESC,
    CASE WHEN p_sort = 'title' THEN lower(coalesce(f.display_title, f.title)) END,
    CASE WHEN p_sort = 'created' THEN f.reserved_at END DESC,
    CASE WHEN p_sort = 'modified' THEN coalesce(f.modified_at, f.reserved_at) END DESC,
    CASE WHEN p_sort = 'size' THEN f.byte_count END DESC,
    CASE WHEN p_sort = 'type' THEN f.mime_type END,
    f.id OFFSET p_offset LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.search_course_material_folders(uuid,uuid,text,text,integer,integer),
  public.search_course_material_files(uuid,uuid,text,text,text,integer,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.search_course_material_folders(uuid,uuid,text,text,integer,integer),
  public.search_course_material_files(uuid,uuid,text,text,text,integer,integer) TO authenticated;

CREATE OR REPLACE FUNCTION public.list_course_material_folders(
  p_course_id uuid, p_parent_id uuid DEFAULT NULL, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, parent_id uuid, name text, created_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT * FROM public.search_course_material_folders(p_course_id, p_parent_id, '', 'title', p_offset, p_limit)
$$;

CREATE OR REPLACE FUNCTION public.list_course_material_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text, byte_count integer, ready_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT * FROM public.search_course_material_files(p_course_id, p_folder_id, '', 'recent', 'all', p_offset, p_limit)
$$;
