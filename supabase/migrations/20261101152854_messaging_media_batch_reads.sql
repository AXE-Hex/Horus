CREATE FUNCTION public.get_chat_attachment_batch(p_message_ids uuid[])
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE attachment private.chat_attachments; result jsonb:='[]'::jsonb;
BEGIN
 PERFORM private.chat_live_session();
 IF p_message_ids IS NULL OR cardinality(p_message_ids)>100 THEN
  RAISE EXCEPTION 'Attachment page exceeds limit' USING ERRCODE='22023'; END IF;
 FOR attachment IN SELECT * FROM private.chat_attachments
 WHERE message_id=ANY(p_message_ids) AND state='linked' ORDER BY created_at,id LOOP
  BEGIN
   PERFORM private.require_accessible_message(attachment.message_id,attachment.message_created_at);
  EXCEPTION WHEN insufficient_privilege THEN CONTINUE;
  END;
  result:=result||jsonb_build_array(jsonb_build_object('id',attachment.id,'message_id',attachment.message_id,
   'filename',attachment.filename,'mime_type',attachment.mime_type,'byte_count',attachment.byte_count,'duration_ms',attachment.duration_ms));
 END LOOP;
 RETURN result;
END;
$$;
REVOKE ALL ON FUNCTION public.get_chat_attachment_batch(uuid[]) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.get_chat_attachment_batch(uuid[]) TO authenticated;
NOTIFY pgrst,'reload schema';
