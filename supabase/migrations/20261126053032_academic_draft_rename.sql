-- Keep the original upload descriptor immutable so rename does not break upload retries.
ALTER TABLE private.academic_draft_files ADD COLUMN display_title text
  CHECK (display_title = btrim(display_title) AND char_length(display_title) BETWEEN 1 AND 120
    AND display_title !~ '[[:cntrl:]]');

CREATE OR REPLACE FUNCTION public.list_academic_draft_files(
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
  WHERE (entry.folder_id, entry.course_id, entry.owner_id) = (p_folder_id, p_course_id, actor_id)
    AND entry.ready_at IS NOT NULL
  ORDER BY entry.ready_at DESC, entry.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION public.rename_academic_draft_folder(
  p_course_id uuid, p_folder_id uuid, p_expected_name text, p_name text
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  current_name text;
  new_name text := btrim(p_name);
BEGIN
  IF new_name IS NULL OR char_length(new_name) NOT BETWEEN 1 AND 120
    OR new_name IN ('.', '..') OR new_name ~ '[[:cntrl:]]'
    OR strpos(new_name, '/') > 0 OR strpos(new_name, chr(92)) > 0 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_NAME_INVALID';
  END IF;
  SELECT name INTO STRICT current_name FROM private.academic_draft_folders
    WHERE (id, course_id, owner_id) = (p_folder_id, p_course_id, actor_id)
    FOR UPDATE;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF current_name = new_name THEN RETURN; END IF;
  IF current_name IS DISTINCT FROM p_expected_name THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_NAME_CHANGED';
  END IF;

  UPDATE private.academic_draft_folders SET name = new_name WHERE id = p_folder_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_folders', p_folder_id,
    jsonb_build_object('course_id', p_course_id, 'operation', 'rename'));
END;
$$;

CREATE FUNCTION public.rename_academic_draft_file(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid, p_expected_title text, p_title text
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  current_title text;
  new_title text := btrim(p_title);
BEGIN
  IF new_title IS NULL OR char_length(new_title) NOT BETWEEN 1 AND 120
    OR new_title ~ '[[:cntrl:]]' THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_DRAFT_TITLE_INVALID';
  END IF;
  SELECT coalesce(display_title, title) INTO current_title FROM private.academic_draft_files
    WHERE (id, folder_id, course_id, owner_id) = (p_file_id, p_folder_id, p_course_id, actor_id)
      AND ready_at IS NOT NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF current_title = new_title THEN RETURN; END IF;
  IF current_title IS DISTINCT FROM p_expected_title THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_NAME_CHANGED';
  END IF;

  UPDATE private.academic_draft_files SET display_title = new_title WHERE id = p_file_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_files', p_file_id,
    jsonb_build_object('course_id', p_course_id, 'folder_id', p_folder_id, 'operation', 'rename'));
END;
$$;

REVOKE ALL ON FUNCTION public.rename_academic_draft_folder(uuid, uuid, text, text),
  public.rename_academic_draft_file(uuid, uuid, uuid, text, text)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.rename_academic_draft_folder(uuid, uuid, text, text),
  public.rename_academic_draft_file(uuid, uuid, uuid, text, text) TO authenticated;
