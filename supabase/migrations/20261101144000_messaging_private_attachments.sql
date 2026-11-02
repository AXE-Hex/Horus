-- Quarantine is upload-only; verified objects are served through authenticated
-- Edge reads, not transferable signed URLs or public permanent object URLs.
INSERT INTO storage.buckets(id,name,public,file_size_limit,allowed_mime_types) VALUES
 ('chat_uploads','chat_uploads',false,26214400,ARRAY['image/jpeg','image/png','image/webp','video/mp4','video/webm','audio/mpeg','audio/ogg','audio/wav','audio/webm','application/pdf','text/plain','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.openxmlformats-officedocument.presentationml.presentation','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet']),
 ('chat_attachments','chat_attachments',false,26214400,NULL)
ON CONFLICT(id) DO NOTHING;
CREATE TABLE private.chat_attachments (
 id uuid PRIMARY KEY,
 conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
 owner_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 filename text NOT NULL CHECK(length(filename) BETWEEN 1 AND 150 AND position('/' in filename)=0 AND position(chr(92) in filename)=0 AND filename!~'[[:cntrl:]]'),
 mime_type text NOT NULL CHECK(mime_type IN('image/jpeg','image/png','image/webp','video/mp4','video/webm','audio/mpeg','audio/ogg','audio/wav','audio/webm','application/pdf','text/plain','application/vnd.openxmlformats-officedocument.wordprocessingml.document','application/vnd.openxmlformats-officedocument.presentationml.presentation','application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')),
 byte_count bigint NOT NULL CHECK(byte_count BETWEEN 1 AND 26214400),
 object_path text NOT NULL UNIQUE,
 state text NOT NULL DEFAULT 'uploading' CHECK(state IN('uploading','ready','linked','cancelled','rejected','expired')),
 sha256 text CHECK(sha256 IS NULL OR sha256~'^[0-9a-f]{64}$'),
 duration_ms integer CHECK(duration_ms IS NULL OR duration_ms BETWEEN 1 AND 7200000),
 message_id uuid,
 message_created_at timestamptz,
 created_at timestamptz NOT NULL DEFAULT now(),
 verified_at timestamptz,
 FOREIGN KEY(message_id,message_created_at) REFERENCES public.messages(id,created_at)
 MATCH FULL ON DELETE SET NULL
);
CREATE INDEX chat_attachments_owner_quota ON private.chat_attachments(owner_id,created_at);
CREATE INDEX chat_attachments_message ON private.chat_attachments(message_id,message_created_at);
CREATE INDEX chat_attachments_orphans ON private.chat_attachments(created_at) WHERE state IN('uploading','ready','cancelled','rejected','expired');
ALTER TABLE private.chat_attachments ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_attachments FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.chat_attachments FROM PUBLIC,anon,authenticated;
CREATE FUNCTION public.chat_attachments_supported()
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path='' AS $$ SELECT public.can_access_messaging(); $$;

CREATE FUNCTION public.begin_chat_attachment(p_id uuid,p_conversation_id uuid,p_filename text,p_mime_type text,p_byte_count bigint,p_expected_actor uuid)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE existing private.chat_attachments;
BEGIN
 PERFORM private.chat_live_session();
 IF p_expected_actor IS DISTINCT FROM (SELECT auth.uid()) OR NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Conversation unavailable' USING ERRCODE='42501'; END IF;
 IF p_id IS NULL THEN RAISE EXCEPTION 'Invalid attachment' USING ERRCODE='22023'; END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('chat-upload:'||(SELECT auth.uid())::text,0));
 SELECT * INTO existing FROM private.chat_attachments WHERE id=p_id;
 IF FOUND THEN
  IF existing.owner_id IS DISTINCT FROM (SELECT auth.uid()) OR existing.conversation_id IS DISTINCT FROM p_conversation_id
   OR existing.filename IS DISTINCT FROM p_filename OR existing.mime_type IS DISTINCT FROM p_mime_type OR existing.byte_count IS DISTINCT FROM p_byte_count THEN
   RAISE EXCEPTION 'Attachment identity changed' USING ERRCODE='42501'; END IF;
  RETURN to_jsonb(existing);
 END IF;
 IF (SELECT count(*) FROM private.chat_attachments WHERE owner_id=(SELECT auth.uid()) AND created_at>now()-interval '1 day')>=100
 OR coalesce((SELECT sum(byte_count) FROM private.chat_attachments WHERE owner_id=(SELECT auth.uid()) AND created_at>now()-interval '1 day'),0)+p_byte_count>262144000 THEN
  RAISE EXCEPTION 'Attachment quota reached' USING ERRCODE='54000'; END IF;
 INSERT INTO private.chat_attachments(id,conversation_id,owner_id,filename,mime_type,byte_count,object_path)
 VALUES(p_id,p_conversation_id,(SELECT auth.uid()),p_filename,p_mime_type,p_byte_count,
  p_conversation_id::text||'/'||(SELECT auth.uid())::text||'/'||p_id::text) RETURNING * INTO existing;
 RETURN to_jsonb(existing);
END;
$$;
CREATE FUNCTION public.can_upload_chat_attachment(p_path text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.chat_live_session();
 RETURN EXISTS(SELECT 1 FROM private.chat_attachments a WHERE a.object_path=p_path
 AND a.owner_id=(SELECT auth.uid()) AND a.state='uploading'
 AND a.created_at>now()-interval '1 day' AND public.is_conversation_member(a.conversation_id));
END;
$$;
CREATE POLICY chat_quarantine_insert ON storage.objects FOR INSERT TO authenticated
 WITH CHECK(bucket_id='chat_uploads' AND public.can_upload_chat_attachment(name));
CREATE POLICY chat_quarantine_update ON storage.objects FOR UPDATE TO authenticated
 USING(bucket_id='chat_uploads' AND public.can_upload_chat_attachment(name))
 WITH CHECK(bucket_id='chat_uploads' AND public.can_upload_chat_attachment(name));
-- No authenticated SELECT/DELETE policy exists for quarantine or verified bytes.
CREATE FUNCTION public.chat_attachment_access(p_id uuid,p_upload boolean DEFAULT false)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE attachment private.chat_attachments;
BEGIN
 PERFORM private.chat_live_session();
 SELECT * INTO attachment FROM private.chat_attachments WHERE id=p_id;
 IF NOT FOUND OR NOT public.is_conversation_member(attachment.conversation_id) THEN
  RAISE EXCEPTION 'Attachment unavailable' USING ERRCODE='42501'; END IF;
 IF p_upload THEN
  IF attachment.owner_id IS DISTINCT FROM (SELECT auth.uid()) OR attachment.state NOT IN('uploading','ready') THEN
   RAISE EXCEPTION 'Attachment unavailable' USING ERRCODE='42501'; END IF;
 ELSIF attachment.state='linked' AND attachment.message_id IS NOT NULL THEN
  PERFORM private.require_accessible_message(attachment.message_id,attachment.message_created_at);
 ELSIF attachment.state<>'ready' OR attachment.owner_id IS DISTINCT FROM (SELECT auth.uid()) THEN
  RAISE EXCEPTION 'Attachment unavailable' USING ERRCODE='42501'; END IF;
 RETURN to_jsonb(attachment);
END;
$$;
CREATE FUNCTION public.verify_chat_attachment(p_id uuid,p_sha256 text,p_byte_count bigint,p_mime_type text,p_duration_ms integer DEFAULT NULL)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE attachment private.chat_attachments;
BEGIN
 SELECT * INTO attachment FROM private.chat_attachments WHERE id=p_id FOR UPDATE;
 IF NOT FOUND OR attachment.state NOT IN('uploading','ready') OR attachment.byte_count IS DISTINCT FROM p_byte_count
 OR attachment.mime_type IS DISTINCT FROM p_mime_type OR p_sha256 IS NULL OR p_sha256!~'^[0-9a-f]{64}$' THEN
  RAISE EXCEPTION 'Attachment verification conflict' USING ERRCODE='22023'; END IF;
 IF attachment.state='ready' AND attachment.sha256 IS DISTINCT FROM p_sha256 THEN
  RAISE EXCEPTION 'Attachment verification conflict' USING ERRCODE='22023'; END IF;
 IF NOT private.messaging_user_eligible(attachment.owner_id) OR NOT EXISTS(SELECT 1 FROM public.conversation_members
 WHERE conversation_id=attachment.conversation_id AND user_id=attachment.owner_id) THEN
  RAISE EXCEPTION 'Attachment owner access revoked' USING ERRCODE='42501'; END IF;
 UPDATE private.chat_attachments SET state='ready',sha256=p_sha256,duration_ms=p_duration_ms,verified_at=now() WHERE id=p_id;
END;
$$;
CREATE FUNCTION public.cancel_chat_attachment(p_id uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.chat_live_session();
 UPDATE private.chat_attachments SET state='cancelled' WHERE id=p_id AND owner_id=(SELECT auth.uid()) AND state IN('uploading','ready');
 IF NOT FOUND THEN RAISE EXCEPTION 'Attachment unavailable' USING ERRCODE='42501'; END IF;
END;
$$;
CREATE FUNCTION public.get_chat_message_attachments(p_message_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.require_accessible_message(p_message_id,p_created_at);
 RETURN (SELECT coalesce(jsonb_agg(to_jsonb(a)-'object_path'-'owner_id'-'sha256' ORDER BY a.created_at,a.id),'[]'::jsonb)
 FROM private.chat_attachments a WHERE a.message_id=p_message_id AND a.message_created_at=p_created_at AND a.state='linked');
END;
$$;
CREATE FUNCTION public.send_chat_media_message_once(p_operation_id uuid,p_conversation_id uuid,p_content text,p_expected_actor uuid,p_attachment_ids uuid[],p_reply_to_id uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE actor uuid:=(SELECT auth.uid()); previous private.chat_send_operations; result public.messages; digest bytea; asset_id uuid; attachment private.chat_attachments;
BEGIN
 PERFORM private.chat_live_session();
 IF p_expected_actor IS DISTINCT FROM actor OR NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Conversation unavailable' USING ERRCODE='42501'; END IF;
 IF p_operation_id IS NULL OR p_content IS NULL OR length(btrim(p_content)) NOT BETWEEN 1 AND 10000
 OR p_attachment_ids IS NULL OR cardinality(p_attachment_ids) NOT BETWEEN 1 AND 10
 OR cardinality(p_attachment_ids)<>(SELECT count(DISTINCT id) FROM unnest(p_attachment_ids)id) THEN
  RAISE EXCEPTION 'Invalid media send' USING ERRCODE='22023'; END IF;
 digest:=pg_catalog.sha256(convert_to(jsonb_build_array(p_conversation_id,btrim(p_content),p_reply_to_id,p_attachment_ids)::text,'UTF8'));
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(actor::text||p_operation_id::text,0));
 SELECT * INTO previous FROM private.chat_send_operations WHERE sender_id=actor AND operation_id=p_operation_id;
 IF FOUND THEN
  IF previous.conversation_id IS DISTINCT FROM p_conversation_id OR previous.payload_digest IS DISTINCT FROM digest THEN
   RAISE EXCEPTION 'Operation payload changed' USING ERRCODE='22023'; END IF;
  IF previous.message_id IS NULL THEN RAISE EXCEPTION 'Original message unavailable' USING ERRCODE='42501'; END IF;
  result:=private.require_accessible_message(previous.message_id,previous.message_created_at);
  RETURN to_jsonb(result);
 END IF;
 FOR asset_id IN SELECT id FROM unnest(p_attachment_ids)id ORDER BY id LOOP
  SELECT * INTO attachment FROM private.chat_attachments WHERE id=asset_id FOR UPDATE;
  IF NOT FOUND OR attachment.owner_id IS DISTINCT FROM actor OR attachment.conversation_id IS DISTINCT FROM p_conversation_id
  OR attachment.state<>'ready' OR attachment.sha256 IS NULL THEN
   RAISE EXCEPTION 'Attachment unavailable' USING ERRCODE='42501'; END IF;
 END LOOP;
 INSERT INTO public.messages(conversation_id,sender_id,content,reply_to_id)
 VALUES(p_conversation_id,actor,btrim(p_content),p_reply_to_id) RETURNING * INTO result;
 UPDATE private.chat_attachments SET state='linked',message_id=result.id,message_created_at=result.created_at WHERE id=ANY(p_attachment_ids);
 INSERT INTO private.chat_send_operations(sender_id,operation_id,conversation_id,payload_digest,message_id,message_created_at)
 VALUES(actor,p_operation_id,p_conversation_id,digest,result.id,result.created_at);
 RETURN to_jsonb(result);
END;
$$;
CREATE FUNCTION public.chat_attachment_cleanup_candidates(p_limit integer DEFAULT 100)
RETURNS jsonb LANGUAGE sql SECURITY DEFINER SET search_path='' AS $$
 SELECT coalesce(jsonb_agg(to_jsonb(a)),'[]'::jsonb) FROM
 (SELECT id,object_path FROM private.chat_attachments WHERE message_id IS NULL
 AND state IN('uploading','ready','cancelled','rejected','expired') AND created_at<now()-interval '1 day'
 ORDER BY created_at LIMIT greatest(0,least(p_limit,100)))a;
$$;
CREATE FUNCTION public.expire_chat_attachment(p_id uuid)
RETURNS void LANGUAGE sql SECURITY DEFINER SET search_path='' AS $$
 UPDATE private.chat_attachments SET state='expired' WHERE id=p_id AND message_id IS NULL
 AND state IN('uploading','ready','cancelled','rejected','expired') AND created_at<now()-interval '1 day';
$$;
REVOKE ALL ON FUNCTION public.chat_attachments_supported(),public.begin_chat_attachment(uuid,uuid,text,text,bigint,uuid),
 public.can_upload_chat_attachment(text),public.chat_attachment_access(uuid,boolean),public.cancel_chat_attachment(uuid),
 public.get_chat_message_attachments(uuid,timestamptz),public.send_chat_media_message_once(uuid,uuid,text,uuid,uuid[],uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.chat_attachments_supported(),public.begin_chat_attachment(uuid,uuid,text,text,bigint,uuid),
 public.can_upload_chat_attachment(text),public.chat_attachment_access(uuid,boolean),public.cancel_chat_attachment(uuid),
 public.get_chat_message_attachments(uuid,timestamptz),public.send_chat_media_message_once(uuid,uuid,text,uuid,uuid[],uuid) TO authenticated;
REVOKE ALL ON FUNCTION public.verify_chat_attachment(uuid,text,bigint,text,integer),public.chat_attachment_cleanup_candidates(integer),public.expire_chat_attachment(uuid) FROM PUBLIC,anon,authenticated;
GRANT EXECUTE ON FUNCTION public.verify_chat_attachment(uuid,text,bigint,text,integer),public.chat_attachment_cleanup_candidates(integer),public.expire_chat_attachment(uuid) TO service_role;
NOTIFY pgrst,'reload schema';
