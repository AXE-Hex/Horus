-- The immutable upload folder remains the target for retries of the original request.
ALTER TABLE private.academic_draft_files
  ADD COLUMN placement_folder_id uuid,
  ADD CHECK (placement_folder_id IS NULL OR ready_at IS NOT NULL),
  ADD FOREIGN KEY (placement_folder_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT;

CREATE INDEX academic_draft_files_placement_idx ON private.academic_draft_files
  ((coalesce(placement_folder_id, folder_id)), course_id, owner_id, ready_at DESC, id)
  WHERE ready_at IS NOT NULL;

CREATE FUNCTION public.move_academic_draft_folder(
  p_course_id uuid, p_folder_id uuid, p_expected_parent_id uuid, p_destination_id uuid
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  source_parent uuid;
  ancestor_id uuid := p_destination_id;
BEGIN
  -- Opposite moves in the same tree must observe each other's committed ancestry.
  PERFORM pg_advisory_xact_lock(
    hashtextextended('academic-draft-tree:' || actor_id::text || ':' || p_course_id::text, 0));
  SELECT parent_id INTO STRICT source_parent FROM private.academic_draft_folders
  WHERE (id, course_id, owner_id) = (p_folder_id, p_course_id, actor_id) FOR UPDATE;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);

  IF p_destination_id IS NOT NULL THEN
    PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);
  END IF;
  IF source_parent IS NOT DISTINCT FROM p_destination_id THEN RETURN; END IF;
  IF source_parent IS DISTINCT FROM p_expected_parent_id THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_PLACEMENT_CHANGED';
  END IF;

  WHILE ancestor_id IS NOT NULL LOOP
    IF ancestor_id = p_folder_id THEN
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_MOVE_CYCLE';
    END IF;
    -- Lock each ancestor so a stale snapshot cannot accept a superseded link.
    SELECT parent_id INTO STRICT ancestor_id FROM private.academic_draft_folders
    WHERE (id, course_id, owner_id) = (ancestor_id, p_course_id, actor_id) FOR SHARE;
  END LOOP;

  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  UPDATE private.academic_draft_folders SET parent_id = p_destination_id WHERE id = p_folder_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_folders', p_folder_id,
     jsonb_build_object('operation', 'move', 'course_id', p_course_id,
       'source_parent_id', source_parent, 'destination_parent_id', p_destination_id));
END;
$$;

CREATE FUNCTION public.move_academic_draft_file(
  p_course_id uuid, p_file_id uuid, p_expected_folder_id uuid, p_destination_id uuid
) RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_expected_folder_id);
  current_folder uuid;
  upload_folder uuid;
BEGIN
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);
  SELECT coalesce(placement_folder_id, folder_id), folder_id
  INTO current_folder, upload_folder FROM private.academic_draft_files
  WHERE (id, course_id, owner_id) = (p_file_id, p_course_id, actor_id)
    AND ready_at IS NOT NULL FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_destination_id);

  IF current_folder = p_destination_id THEN RETURN; END IF;
  IF current_folder IS DISTINCT FROM p_expected_folder_id THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_PLACEMENT_CHANGED';
  END IF;

  UPDATE private.academic_draft_files SET placement_folder_id =
    CASE WHEN p_destination_id = upload_folder THEN NULL ELSE p_destination_id END
  WHERE id = p_file_id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'update', 'academic_draft_files', p_file_id,
     jsonb_build_object('operation', 'move', 'course_id', p_course_id,
       'source_folder_id', current_folder, 'destination_folder_id', p_destination_id));
END;
$$;

REVOKE ALL ON FUNCTION public.move_academic_draft_folder(uuid,uuid,uuid,uuid),
  public.move_academic_draft_file(uuid,uuid,uuid,uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.move_academic_draft_folder(uuid,uuid,uuid,uuid),
  public.move_academic_draft_file(uuid,uuid,uuid,uuid) TO authenticated;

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
  WHERE (coalesce(entry.placement_folder_id, entry.folder_id), entry.course_id, entry.owner_id) = (p_folder_id, p_course_id, actor_id)
    AND entry.ready_at IS NOT NULL
  ORDER BY entry.ready_at DESC, entry.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE OR REPLACE FUNCTION public.rename_academic_draft_file(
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
    WHERE (id, coalesce(placement_folder_id, folder_id), course_id, owner_id) = (p_file_id, p_folder_id, p_course_id, actor_id)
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
