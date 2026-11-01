-- Claim expired unlinked assets before deleting bytes, preventing cleanup/send
-- races. Failed deletes remain retryable; successfully purged rows retain audit.
ALTER TABLE private.chat_attachments DROP CONSTRAINT chat_attachments_state_check;
ALTER TABLE private.chat_attachments ADD CONSTRAINT chat_attachments_state_check
 CHECK(state IN('uploading','ready','linked','cancelled','rejected','expired','purged'));
CREATE OR REPLACE FUNCTION public.chat_attachment_cleanup_candidates(p_limit integer DEFAULT 100)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path='' AS $$
 WITH candidates AS (
  SELECT id FROM private.chat_attachments WHERE message_id IS NULL
  AND state IN('uploading','ready','cancelled','rejected','expired') AND created_at<now()-interval '1 day'
  ORDER BY created_at,id FOR UPDATE SKIP LOCKED LIMIT greatest(0,least(p_limit,100))
 ), claimed AS (
  UPDATE private.chat_attachments a SET state='expired' FROM candidates c WHERE a.id=c.id
  RETURNING a.id,a.object_path
 ) SELECT coalesce(jsonb_agg(to_jsonb(claimed)),'[]'::jsonb) FROM claimed;
$$;
CREATE OR REPLACE FUNCTION public.expire_chat_attachment(p_id uuid)
RETURNS void LANGUAGE sql SECURITY DEFINER SET search_path='' AS $$
 UPDATE private.chat_attachments SET state='purged' WHERE id=p_id AND message_id IS NULL AND state='expired';
$$;
REVOKE ALL ON FUNCTION public.chat_attachment_cleanup_candidates(integer),public.expire_chat_attachment(uuid) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.chat_attachment_cleanup_candidates(integer),public.expire_chat_attachment(uuid) TO service_role;
NOTIFY pgrst,'reload schema';
