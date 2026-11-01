ALTER TABLE private.chat_attachments ADD COLUMN retained_message_id uuid;
ALTER TABLE private.chat_attachments ADD COLUMN retained_message_created_at timestamptz;
UPDATE private.chat_attachments SET retained_message_id=message_id,retained_message_created_at=message_created_at WHERE message_id IS NOT NULL;
CREATE TABLE private.chat_media_orphans (
 id uuid PRIMARY KEY,
 object_path text NOT NULL UNIQUE,
 message_id uuid,
 message_created_at timestamptz,
 orphaned_at timestamptz NOT NULL DEFAULT now(),
 claimed_at timestamptz
);
CREATE INDEX chat_media_orphan_expiry ON private.chat_media_orphans(orphaned_at);
ALTER TABLE private.chat_media_orphans ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_media_orphans FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.chat_media_orphans FROM PUBLIC,anon,authenticated;
CREATE FUNCTION private.retain_chat_media_identity()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF NEW.message_id IS NOT NULL AND NEW.retained_message_id IS NULL THEN
  NEW.retained_message_id:=NEW.message_id;
  NEW.retained_message_created_at:=NEW.message_created_at;
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER chat_media_original_identity BEFORE UPDATE ON private.chat_attachments
 FOR EACH ROW EXECUTE FUNCTION private.retain_chat_media_identity();
CREATE FUNCTION private.queue_chat_media_orphan()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 INSERT INTO private.chat_media_orphans(id,object_path,message_id,message_created_at)
 VALUES(OLD.id,OLD.object_path,OLD.retained_message_id,OLD.retained_message_created_at)
 ON CONFLICT(id) DO NOTHING;
 RETURN OLD;
END;
$$;
CREATE TRIGGER chat_media_deletion_cleanup BEFORE DELETE ON private.chat_attachments
 FOR EACH ROW EXECUTE FUNCTION private.queue_chat_media_orphan();
CREATE FUNCTION private.chat_media_retention_hold(p_message_id uuid,p_created_at timestamptz)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT EXISTS(SELECT 1 FROM private.message_reports r WHERE r.message_id=p_message_id
 AND r.message_created_at=p_created_at AND (r.legal_hold OR r.closed_at IS NULL OR r.closed_at>now()-interval '180 days'));
$$;
REVOKE ALL ON FUNCTION private.retain_chat_media_identity(),private.queue_chat_media_orphan(),private.chat_media_retention_hold(uuid,timestamptz) FROM PUBLIC,anon,authenticated;
CREATE OR REPLACE FUNCTION public.chat_attachment_cleanup_candidates(p_limit integer DEFAULT 100)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path='' AS $$
 WITH orphan_candidates AS (
  SELECT id FROM private.chat_media_orphans WHERE orphaned_at<now()-interval '1 day'
  AND NOT private.chat_media_retention_hold(message_id,message_created_at)
  ORDER BY orphaned_at,id FOR UPDATE SKIP LOCKED LIMIT greatest(0,least(p_limit,100))
 ), orphan_claims AS (
  UPDATE private.chat_media_orphans q SET claimed_at=now() FROM orphan_candidates c
  WHERE q.id=c.id RETURNING q.id,q.object_path
 ), candidates AS (
  SELECT id FROM private.chat_attachments WHERE message_id IS NULL
  AND state IN('uploading','ready','cancelled','rejected','expired') AND created_at<now()-interval '1 day'
  ORDER BY created_at,id FOR UPDATE SKIP LOCKED
  LIMIT greatest(0,least(p_limit,100)-(SELECT count(*)::integer FROM orphan_claims))
 ), asset_claims AS (
  UPDATE private.chat_attachments a SET state='expired' FROM candidates c WHERE a.id=c.id
  RETURNING a.id,a.object_path
 ), claims AS (SELECT * FROM orphan_claims UNION ALL SELECT * FROM asset_claims)
 SELECT coalesce(jsonb_agg(to_jsonb(claims)),'[]'::jsonb) FROM claims;
$$;
CREATE OR REPLACE FUNCTION public.expire_chat_attachment(p_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 UPDATE private.chat_attachments SET state='purged' WHERE id=p_id AND message_id IS NULL AND state='expired';
 DELETE FROM private.chat_media_orphans WHERE id=p_id AND claimed_at IS NOT NULL
 AND NOT private.chat_media_retention_hold(message_id,message_created_at);
END;
$$;
REVOKE ALL ON FUNCTION public.chat_attachment_cleanup_candidates(integer),public.expire_chat_attachment(uuid) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.chat_attachment_cleanup_candidates(integer),public.expire_chat_attachment(uuid) TO service_role;
NOTIFY pgrst,'reload schema';
