-- Storage metadata is the durable work list: only the Storage API removes it.
-- A rotating cursor prevents a failed key from starving later keys.
CREATE TABLE private.academic_draft_video_cleanup_cursor (
  bucket_id text PRIMARY KEY CHECK (bucket_id IN ('academic_drafts', 'academic_video_staging')),
  after_name text NOT NULL DEFAULT ''
);
ALTER TABLE private.academic_draft_video_cleanup_cursor ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.academic_draft_video_cleanup_cursor FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.academic_draft_video_cleanup_cursor
  FROM PUBLIC, anon, authenticated, service_role;
INSERT INTO private.academic_draft_video_cleanup_cursor(bucket_id)
  VALUES ('academic_drafts'), ('academic_video_staging');

CREATE INDEX academic_draft_files_copy_source_idx ON private.academic_draft_files(copy_source_id)
  WHERE copy_source_id IS NOT NULL;
CREATE INDEX academic_draft_files_blob_idx ON private.academic_draft_files(blob_file_id)
  WHERE blob_file_id IS NOT NULL;

-- Immediate cleanup and the sweep must both skip an in-flight finalizer.
CREATE OR REPLACE FUNCTION public.can_cleanup_academic_draft_video(
  p_course_id uuid, p_folder_id uuid, p_file_id uuid
) RETURNS boolean LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE reservation private.academic_draft_files%ROWTYPE;
BEGIN
  SELECT file.* INTO reservation FROM private.academic_draft_files file
  WHERE (file.id, file.course_id, file.folder_id) = (p_file_id, p_course_id, p_folder_id)
    AND file.mime_type = 'video/mp4' AND file.ready_at IS NULL
    AND file.copy_source_id IS NULL AND file.blob_file_id IS NULL
  FOR UPDATE SKIP LOCKED;
  IF NOT FOUND THEN RETURN false; END IF;

  RETURN (
    reservation.reserved_at <= statement_timestamp() - interval '24 hours'
    OR private.academic_draft_video_discarded(p_file_id, p_course_id, p_folder_id, reservation.owner_id)
  ) AND NOT EXISTS (
    SELECT 1 FROM private.academic_draft_files linked
    WHERE linked.copy_source_id = p_file_id OR linked.blob_file_id = p_file_id
  );
END;
$$;

CREATE FUNCTION public.next_academic_draft_video_cleanup()
RETURNS TABLE (bucket_id text, file_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  sweep private.academic_draft_video_cleanup_cursor%ROWTYPE;
  reservation private.academic_draft_files%ROWTYPE;
  object_name text;
  last_name text;
  inspected integer;
  page_size CONSTANT integer := 50;
BEGIN
  FOR sweep IN
    SELECT cursor_row.* FROM private.academic_draft_video_cleanup_cursor cursor_row
    ORDER BY cursor_row.bucket_id FOR UPDATE SKIP LOCKED
  LOOP
    inspected := 0;
    last_name := '';
    FOR object_name IN
      SELECT object.name FROM storage.objects object
      WHERE object.bucket_id = sweep.bucket_id AND object.name > sweep.after_name
      ORDER BY object.name LIMIT page_size
    LOOP
      inspected := inspected + 1;
      last_name := object_name;
      IF object_name !~ '^[a-f0-9]{8}(-[a-f0-9]{4}){3}-[a-f0-9]{12}$' THEN
        CONTINUE;
      END IF;

      SELECT file.* INTO reservation FROM private.academic_draft_files file
      WHERE file.id = object_name::uuid AND file.mime_type = 'video/mp4'
        AND file.copy_source_id IS NULL AND file.blob_file_id IS NULL;
      IF NOT FOUND THEN CONTINUE; END IF;

      -- Ready is irreversible. All other removals share the locking check
      -- with immediate cleanup, including an upload finishing around expiry.
      IF (sweep.bucket_id = 'academic_video_staging' AND reservation.ready_at IS NOT NULL)
        OR public.can_cleanup_academic_draft_video(
          reservation.course_id, reservation.folder_id, reservation.id)
      THEN
        bucket_id := sweep.bucket_id;
        file_id := reservation.id;
        RETURN NEXT;
      END IF;
    END LOOP;

    UPDATE private.academic_draft_video_cleanup_cursor cursor_row
    SET after_name = CASE WHEN inspected < page_size THEN '' ELSE last_name END
    WHERE cursor_row.bucket_id = sweep.bucket_id;
  END LOOP;
END;
$$;
REVOKE ALL ON FUNCTION public.next_academic_draft_video_cleanup()
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.next_academic_draft_video_cleanup() TO service_role;
