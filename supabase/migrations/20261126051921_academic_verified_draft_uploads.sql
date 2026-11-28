-- Private drafts are isolated from the published course_files bucket.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('academic_drafts', 'academic_drafts', false, 5242880, ARRAY['image/png', 'image/jpeg']);

CREATE TABLE private.academic_draft_files (
  id uuid PRIMARY KEY,
  folder_id uuid NOT NULL,
  course_id uuid NOT NULL,
  owner_id uuid NOT NULL,
  title text NOT NULL CHECK (title = btrim(title) AND char_length(title) BETWEEN 1 AND 120
    AND title !~ '[[:cntrl:]]'),
  mime_type text NOT NULL CHECK (mime_type IN ('image/png', 'image/jpeg')),
  byte_count integer NOT NULL CHECK (byte_count BETWEEN 1 AND 5242880),
  sha256 text NOT NULL CHECK (sha256 ~ '^[0-9a-f]{64}$'),
  reserved_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  ready_at timestamptz CHECK (ready_at >= reserved_at),
  FOREIGN KEY (folder_id, course_id, owner_id)
    REFERENCES private.academic_draft_folders(id, course_id, owner_id) ON DELETE RESTRICT
);
CREATE INDEX academic_draft_files_folder_idx
  ON private.academic_draft_files(folder_id, course_id, owner_id, ready_at DESC, id);
CREATE INDEX academic_draft_files_owner_rate_idx
  ON private.academic_draft_files(owner_id, reserved_at);
ALTER TABLE private.academic_draft_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.academic_draft_files FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.academic_draft_files FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION private.require_owned_academic_draft_folder(p_course_id uuid, p_folder_id uuid)
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_academic_draft_folder_owner(p_course_id);
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM private.academic_draft_folders folder
    WHERE (folder.id, folder.course_id, folder.owner_id) = (p_folder_id, p_course_id, actor_id)
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_FOLDER_UNAVAILABLE';
  END IF;
  RETURN actor_id;
END;
$$;
REVOKE ALL ON FUNCTION private.require_owned_academic_draft_folder(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION public.authorize_academic_draft_upload(p_course_id uuid, p_folder_id uuid)
RETURNS void LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
END;
$$;

CREATE FUNCTION public.reserve_academic_draft_upload(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid, p_title text,
  p_mime_type text, p_byte_count integer, p_sha256 text
) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
  -- Serialize the quota check and reservation for this owner across devices.
  PERFORM pg_advisory_xact_lock(hashtextextended('academic-drafts:' || actor_id::text, 0));
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  SELECT * INTO entry FROM private.academic_draft_files WHERE id = p_file_id;
  IF FOUND THEN
    IF (entry.course_id, entry.folder_id, entry.owner_id)
        IS DISTINCT FROM (p_course_id, p_folder_id, actor_id) THEN
      RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
    END IF;
    IF (entry.title, entry.mime_type, entry.byte_count, entry.sha256)
        IS DISTINCT FROM (p_title, p_mime_type, p_byte_count, p_sha256) THEN
      RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_DESCRIPTOR_CHANGED';
    END IF;
    RETURN entry.ready_at IS NOT NULL;
  END IF;
  IF (SELECT count(*) FROM private.academic_draft_files file WHERE file.owner_id = actor_id
      AND file.reserved_at >= statement_timestamp() - interval '1 hour') >= 20 THEN
    RAISE EXCEPTION USING ERRCODE = 'PT429', MESSAGE = 'ACADEMIC_DRAFT_UPLOAD_LIMIT';
  END IF;
  INSERT INTO private.academic_draft_files (id, course_id, folder_id, owner_id, title,
      mime_type, byte_count, sha256)
  VALUES (p_file_id, p_course_id, p_folder_id, actor_id, p_title, p_mime_type, p_byte_count, p_sha256);
  RETURN false;
END;
$$;

CREATE FUNCTION public.finish_academic_draft_upload(p_course_id uuid, p_folder_id uuid, p_file_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO entry FROM private.academic_draft_files
  WHERE (id, course_id, folder_id, owner_id) = (p_file_id, p_course_id, p_folder_id, actor_id)
  FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  PERFORM private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  IF entry.ready_at IS NOT NULL THEN RETURN; END IF;

  -- Storage writes to this bucket are restricted to the byte-validating server path.
  PERFORM 1 FROM storage.objects object
  WHERE object.bucket_id = 'academic_drafts' AND object.name = p_file_id::text
    AND object.metadata->>'mimetype' = entry.mime_type
    AND object.metadata->>'size' = entry.byte_count::text FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ACADEMIC_DRAFT_OBJECT_UNCONFIRMED';
  END IF;
  UPDATE private.academic_draft_files SET ready_at = clock_timestamp() WHERE id = entry.id;
  INSERT INTO public.audit_logs (performed_by, action, table_name, record_id, new_data)
  VALUES (actor_id, 'create', 'academic_draft_files', entry.id,
    jsonb_build_object('course_id', p_course_id, 'folder_id', p_folder_id));
END;
$$;

CREATE FUNCTION public.list_academic_draft_files(
  p_course_id uuid, p_folder_id uuid, p_offset integer DEFAULT 0, p_limit integer DEFAULT 50
) RETURNS TABLE (id uuid, title text, mime_type text)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
BEGIN
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ACADEMIC_FOLDER_PAGE_INVALID';
  END IF;
  RETURN QUERY SELECT entry.id, entry.title, entry.mime_type FROM private.academic_draft_files entry
  WHERE (entry.folder_id, entry.course_id, entry.owner_id) = (p_folder_id, p_course_id, actor_id)
    AND entry.ready_at IS NOT NULL
  ORDER BY entry.ready_at DESC, entry.id OFFSET p_offset LIMIT p_limit;
END;
$$;

CREATE FUNCTION private.can_read_academic_draft_object(p_name text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE entry private.academic_draft_files%ROWTYPE;
BEGIN
  IF p_name IS NULL OR p_name !~ '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$' THEN
    RETURN false;
  END IF;
  SELECT * INTO entry FROM private.academic_draft_files
  WHERE id = p_name::uuid AND owner_id = (SELECT auth.uid()) AND ready_at IS NOT NULL;
  IF NOT FOUND THEN RETURN false; END IF;
  RETURN private.require_owned_academic_draft_folder(entry.course_id, entry.folder_id) = entry.owner_id;
EXCEPTION WHEN insufficient_privilege OR SQLSTATE 'PT401' THEN RETURN false;
END;
$$;

REVOKE ALL ON FUNCTION public.authorize_academic_draft_upload(uuid, uuid),
  public.reserve_academic_draft_upload(uuid, uuid, uuid, text, text, integer, text),
  public.finish_academic_draft_upload(uuid, uuid, uuid),
  public.list_academic_draft_files(uuid, uuid, integer, integer),
  private.can_read_academic_draft_object(text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.authorize_academic_draft_upload(uuid, uuid),
  public.reserve_academic_draft_upload(uuid, uuid, uuid, text, text, integer, text),
  public.finish_academic_draft_upload(uuid, uuid, uuid),
  public.list_academic_draft_files(uuid, uuid, integer, integer),
  private.can_read_academic_draft_object(text) TO authenticated;

CREATE POLICY academic_draft_objects_owner_read ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'academic_drafts' AND private.can_read_academic_draft_object(name));
CREATE POLICY academic_draft_objects_no_client_insert ON storage.objects AS RESTRICTIVE
  FOR INSERT TO anon, authenticated WITH CHECK (bucket_id <> 'academic_drafts');
CREATE POLICY academic_draft_objects_no_client_update ON storage.objects AS RESTRICTIVE
  FOR UPDATE TO anon, authenticated USING (bucket_id <> 'academic_drafts')
  WITH CHECK (bucket_id <> 'academic_drafts');
CREATE POLICY academic_draft_objects_no_client_delete ON storage.objects AS RESTRICTIVE
  FOR DELETE TO anon, authenticated USING (bucket_id <> 'academic_drafts');
