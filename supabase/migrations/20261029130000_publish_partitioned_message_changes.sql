-- Postgres Changes uses wal2json, which emits monthly message leaf identities.
-- Publish an authorized conversation change in the same transaction instead;
-- clients invalidate protected history and never trust event bodies as messages.
CREATE FUNCTION public.refresh_conversation_message_preview()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public AS $$
DECLARE
  target_id uuid;
  latest_content text;
  latest_time timestamptz;
BEGIN
  IF TG_OP = 'DELETE' THEN
    target_id := OLD.conversation_id;
  ELSE
    target_id := NEW.conversation_id;
  END IF;
  -- Serialize preview calculation before reading, including concurrent sends.
  PERFORM 1 FROM public.conversations WHERE id=target_id FOR NO KEY UPDATE;
  IF NOT FOUND THEN RETURN NULL; END IF;
  SELECT message.content,message.created_at INTO latest_content,latest_time
  FROM public.messages message
  WHERE message.conversation_id=target_id AND message.deleted_at IS NULL
  ORDER BY message.created_at DESC,message.id DESC LIMIT 1;
  UPDATE public.conversations
  SET last_message=left(latest_content,280),last_message_at=latest_time
  WHERE id=target_id;
  RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION public.refresh_conversation_message_preview()
  FROM PUBLIC,anon,authenticated;
CREATE TRIGGER conversation_message_preview
AFTER INSERT OR UPDATE OF content,deleted_at OR DELETE ON public.messages
FOR EACH ROW EXECUTE FUNCTION public.refresh_conversation_message_preview();
