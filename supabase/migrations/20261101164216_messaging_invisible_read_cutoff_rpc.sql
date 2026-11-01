CREATE OR REPLACE FUNCTION public.mark_conversation_read(p_conversation_id uuid,p_message_id uuid,p_message_created_at timestamptz)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE seen_time timestamptz;
BEGIN
 IF NOT public.can_access_messaging() OR NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Conversation read receipt not authorized' USING ERRCODE='42501'; END IF;
 SELECT message.created_at INTO seen_time FROM public.messages message
 WHERE message.conversation_id=p_conversation_id AND message.id=p_message_id
 AND message.created_at=p_message_created_at AND message.deleted_at IS NULL;
 IF NOT FOUND THEN RAISE EXCEPTION 'Conversation read receipt not authorized' USING ERRCODE='42501'; END IF;
 IF coalesce((SELECT invisible FROM private.chat_presence_preferences WHERE user_id=(SELECT auth.uid())),false) THEN
  INSERT INTO private.chat_hidden_read_cutoffs(conversation_id,user_id,last_read_at)
  VALUES(p_conversation_id,(SELECT auth.uid()),seen_time)
  ON CONFLICT(conversation_id,user_id) DO UPDATE SET last_read_at=greatest(chat_hidden_read_cutoffs.last_read_at,EXCLUDED.last_read_at);
 ELSE
  UPDATE public.conversation_members SET last_read_at=greatest(last_read_at,seen_time)
  WHERE conversation_id=p_conversation_id AND user_id=(SELECT auth.uid());
  IF NOT FOUND THEN RAISE EXCEPTION 'Conversation read receipt not authorized' USING ERRCODE='42501'; END IF;
 END IF;
END;
$$;
REVOKE ALL ON FUNCTION public.mark_conversation_read(uuid,uuid,timestamptz) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.mark_conversation_read(uuid,uuid,timestamptz) TO authenticated;
NOTIFY pgrst,'reload schema';
