-- Resumable bytes are quarantined until the academic Edge function verifies them.
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('academic_video_staging', 'academic_video_staging', false, 52428800, ARRAY['video/mp4']);

UPDATE storage.buckets
SET file_size_limit = 52428800, allowed_mime_types = ARRAY['image/png', 'image/jpeg', 'video/mp4']
WHERE id = 'academic_drafts';

ALTER TABLE private.academic_draft_files
  DROP CONSTRAINT academic_draft_files_mime_type_check,
  DROP CONSTRAINT academic_draft_files_byte_count_check,
  ADD CONSTRAINT academic_draft_files_content_limit CHECK (
    (mime_type IN ('image/png', 'image/jpeg') AND byte_count BETWEEN 1 AND 5242880)
    OR (mime_type = 'video/mp4' AND byte_count BETWEEN 1 AND 52428800)
  );

CREATE FUNCTION private.can_stage_academic_draft_video(p_name text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE entry private.academic_draft_files%ROWTYPE;
BEGIN
  IF p_name IS NULL OR p_name !~ '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$' THEN
    RETURN false;
  END IF;
  SELECT * INTO entry FROM private.academic_draft_files file
  WHERE file.id = p_name::uuid AND file.owner_id = (SELECT auth.uid())
    AND file.mime_type = 'video/mp4' AND file.ready_at IS NULL AND file.archived_at IS NULL
    AND file.reserved_at > statement_timestamp() - interval '24 hours';
  IF NOT FOUND THEN RETURN false; END IF;
  RETURN private.require_owned_academic_draft_folder(entry.course_id, entry.folder_id) = entry.owner_id;
EXCEPTION WHEN insufficient_privilege OR SQLSTATE 'PT401' THEN RETURN false;
END;
$$;

REVOKE ALL ON FUNCTION private.can_stage_academic_draft_video(text)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.can_stage_academic_draft_video(text) TO authenticated;

CREATE POLICY academic_video_staging_insert ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'academic_video_staging' AND private.can_stage_academic_draft_video(name));
CREATE POLICY academic_video_staging_no_read ON storage.objects AS RESTRICTIVE
  FOR SELECT TO anon, authenticated USING (bucket_id <> 'academic_video_staging');
CREATE POLICY academic_video_staging_no_update ON storage.objects AS RESTRICTIVE
  FOR UPDATE TO anon, authenticated USING (bucket_id <> 'academic_video_staging')
  WITH CHECK (bucket_id <> 'academic_video_staging');
CREATE POLICY academic_video_staging_no_delete ON storage.objects AS RESTRICTIVE
  FOR DELETE TO anon, authenticated USING (bucket_id <> 'academic_video_staging');

CREATE FUNCTION public.get_academic_draft_video_upload(p_course_id uuid, p_folder_id uuid, p_file_id uuid)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := private.require_owned_academic_draft_folder(p_course_id, p_folder_id);
  entry private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT * INTO entry FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, file.folder_id, file.owner_id) =
    (p_file_id, p_course_id, p_folder_id, actor_id)
    AND file.mime_type = 'video/mp4' AND file.archived_at IS NULL
    AND file.copy_source_id IS NULL;
  IF NOT FOUND OR (entry.ready_at IS NULL AND
      entry.reserved_at <= statement_timestamp() - interval '24 hours') THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ACADEMIC_DRAFT_UNAVAILABLE';
  END IF;
  RETURN jsonb_build_object('byte_count', entry.byte_count, 'sha256', entry.sha256,
    'ready', entry.ready_at IS NOT NULL);
END;
$$;

REVOKE ALL ON FUNCTION public.get_academic_draft_video_upload(uuid, uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_academic_draft_video_upload(uuid, uuid, uuid) TO authenticated;
