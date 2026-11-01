-- Message previews and read cutoffs come from persisted messages, not client clocks.
REVOKE UPDATE(last_message,last_message_at,updated_at) ON public.conversations FROM authenticated;
REVOKE UPDATE(last_read_at) ON public.conversation_members FROM authenticated;

CREATE FUNCTION public.mark_conversation_read(
  p_conversation_id uuid, p_message_id uuid, p_message_created_at timestamptz
)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth AS $$
DECLARE seen_time timestamptz;
BEGIN
  IF NOT public.is_active_university_member() OR NOT public.has_permission('forums.access')
    OR NOT public.is_conversation_member(p_conversation_id) THEN
    RAISE EXCEPTION 'Conversation read receipt not authorized' USING ERRCODE='42501';
  END IF;
  SELECT message.created_at INTO seen_time FROM public.messages message
  WHERE message.conversation_id=p_conversation_id AND message.id=p_message_id
    AND message.created_at=p_message_created_at AND message.deleted_at IS NULL;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Conversation read receipt not authorized' USING ERRCODE='42501';
  END IF;
  UPDATE public.conversation_members
  SET last_read_at=greatest(last_read_at,seen_time)
  WHERE conversation_id=p_conversation_id AND user_id=(SELECT auth.uid());
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Conversation read receipt not authorized' USING ERRCODE='42501';
  END IF;
END;
$$;
REVOKE ALL ON FUNCTION public.mark_conversation_read(uuid,uuid,timestamptz) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.mark_conversation_read(uuid,uuid,timestamptz) TO authenticated;
