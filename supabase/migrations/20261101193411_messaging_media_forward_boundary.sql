CREATE OR REPLACE FUNCTION public.forward_chat_message(p_id uuid,p_created_at timestamptz,p_target_conversation_id uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE source public.messages; new_id uuid;
BEGIN
 source:=private.require_accessible_message(p_id,p_created_at);
 IF NOT public.is_conversation_member(p_target_conversation_id) THEN
  RAISE EXCEPTION 'Forward destination unavailable' USING ERRCODE='42501'; END IF;
 -- Private attachments require an independently authorized copy workflow; never
 -- reuse a source conversation's URL in another conversation.
 IF source.media_url IS NOT NULL OR EXISTS(SELECT 1 FROM private.chat_attachments WHERE message_id=source.id AND message_created_at=source.created_at AND state='linked') THEN
  RAISE EXCEPTION 'Attachment forwarding requires secure media copy' USING ERRCODE='0A000'; END IF;
 INSERT INTO public.messages(conversation_id,sender_id,content,is_forwarded)
 VALUES(p_target_conversation_id,(SELECT auth.uid()),source.content,true) RETURNING id INTO new_id;
 RETURN new_id;
END;
$$;
NOTIFY pgrst,'reload schema';
