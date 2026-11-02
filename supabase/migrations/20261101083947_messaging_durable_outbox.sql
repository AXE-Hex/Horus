-- Additive local outbox contract; legacy direct sends remain supported.
-- Only a digest and message identity survive in the private retry ledger.
CREATE TABLE private.chat_send_operations (
 sender_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 operation_id uuid NOT NULL,
 conversation_id uuid NOT NULL,
 payload_digest bytea NOT NULL CHECK(octet_length(payload_digest)=32),
 message_id uuid,
 message_created_at timestamptz,
 PRIMARY KEY(sender_id,operation_id),
 FOREIGN KEY(message_id,message_created_at) REFERENCES public.messages(id,created_at)
  MATCH FULL ON UPDATE CASCADE ON DELETE SET NULL
);
ALTER TABLE private.chat_send_operations ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_send_operations FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.chat_send_operations FROM PUBLIC,anon,authenticated;

CREATE FUNCTION public.chat_outbox_supported()
RETURNS boolean LANGUAGE sql STABLE SECURITY INVOKER SET search_path='' AS $$
 SELECT public.can_access_messaging();
$$;
REVOKE ALL ON FUNCTION public.chat_outbox_supported() FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.chat_outbox_supported() TO authenticated;

CREATE FUNCTION public.send_chat_message_once(
 p_operation_id uuid,p_conversation_id uuid,p_content text,p_expected_actor uuid,
 p_reply_to_id uuid DEFAULT NULL)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE
 actor uuid:=(SELECT auth.uid());
 digest bytea;
 previous private.chat_send_operations;
 result public.messages;
BEGIN
 IF actor IS NULL OR p_expected_actor IS DISTINCT FROM actor
  OR p_conversation_id IS NULL OR NOT public.can_access_messaging()
  OR NOT coalesce(public.is_conversation_member(p_conversation_id),false) THEN
  RAISE EXCEPTION 'Conversation unavailable' USING ERRCODE='42501';
 END IF;
 IF p_operation_id IS NULL OR p_content IS NULL
  OR length(btrim(p_content)) NOT BETWEEN 1 AND 10000 THEN
  RAISE EXCEPTION 'Invalid queued message' USING ERRCODE='22023';
 END IF;
 digest:=pg_catalog.sha256(convert_to(
  jsonb_build_array(p_conversation_id,btrim(p_content),p_reply_to_id)::text,'UTF8'));
 -- Serialize only this caller/operation, including requests from other devices.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtextextended(actor::text||p_operation_id::text,0));
 SELECT * INTO previous FROM private.chat_send_operations
 WHERE sender_id=actor AND operation_id=p_operation_id;
 IF FOUND THEN
  IF previous.conversation_id IS DISTINCT FROM p_conversation_id
   OR previous.payload_digest IS DISTINCT FROM digest THEN
   RAISE EXCEPTION 'Operation payload changed' USING ERRCODE='22023';
  END IF;
  IF previous.message_id IS NULL THEN
   RAISE EXCEPTION 'Original message unavailable' USING ERRCODE='42501';
  END IF;
  result:=private.require_accessible_message(previous.message_id,previous.message_created_at);
  IF result.sender_id IS DISTINCT FROM actor
   OR result.conversation_id IS DISTINCT FROM p_conversation_id THEN
   RAISE EXCEPTION 'Original message unavailable' USING ERRCODE='42501';
  END IF;
  RETURN to_jsonb(result);
 END IF;
 -- Server timestamps, reply validation, blocking, audience capture and all
 -- existing message triggers apply exactly as they do to a normal send.
 INSERT INTO public.messages(conversation_id,sender_id,content,reply_to_id)
 VALUES(p_conversation_id,actor,btrim(p_content),p_reply_to_id) RETURNING * INTO result;
 INSERT INTO private.chat_send_operations(sender_id,operation_id,conversation_id,
  payload_digest,message_id,message_created_at)
 VALUES(actor,p_operation_id,p_conversation_id,digest,result.id,result.created_at);
 RETURN to_jsonb(result);
END;
$$;
REVOKE ALL ON FUNCTION public.send_chat_message_once(uuid,uuid,text,uuid,uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.send_chat_message_once(uuid,uuid,text,uuid,uuid) TO authenticated;
NOTIFY pgrst,'reload schema';
