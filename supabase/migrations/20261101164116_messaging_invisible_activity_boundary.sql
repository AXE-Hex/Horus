-- Invisible activity acknowledgements never update public receipt timestamps,
-- member read cutoffs or sender-scoped Realtime invalidation signals.
CREATE TABLE private.chat_hidden_receipts (
 message_id uuid NOT NULL, message_created_at timestamptz NOT NULL,
 recipient_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 delivered_at timestamptz NOT NULL, read_at timestamptz,
 PRIMARY KEY(message_id,message_created_at,recipient_id),
 FOREIGN KEY(message_id,message_created_at) REFERENCES public.messages(id,created_at) ON DELETE CASCADE
);
CREATE TABLE private.chat_hidden_read_cutoffs (
 conversation_id uuid NOT NULL, user_id uuid NOT NULL,
 last_read_at timestamptz NOT NULL,
 PRIMARY KEY(conversation_id,user_id),
 FOREIGN KEY(conversation_id,user_id) REFERENCES public.conversation_members(conversation_id,user_id) ON DELETE CASCADE
);
ALTER TABLE private.chat_hidden_receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_hidden_receipts FORCE ROW LEVEL SECURITY;
ALTER TABLE private.chat_hidden_read_cutoffs ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_hidden_read_cutoffs FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.chat_hidden_receipts,private.chat_hidden_read_cutoffs FROM PUBLIC,anon,authenticated;
CREATE FUNCTION private.capture_hidden_chat_receipt()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF coalesce((SELECT invisible FROM private.chat_presence_preferences WHERE user_id=NEW.recipient_id),false) THEN
  INSERT INTO private.chat_hidden_receipts(message_id,message_created_at,recipient_id,delivered_at,read_at)
  VALUES(NEW.message_id,NEW.message_created_at,NEW.recipient_id,NEW.delivered_at,NEW.read_at)
  ON CONFLICT(message_id,message_created_at,recipient_id) DO UPDATE SET
   delivered_at=least(chat_hidden_receipts.delivered_at,EXCLUDED.delivered_at),
   read_at=coalesce(chat_hidden_receipts.read_at,EXCLUDED.read_at);
  -- Skipping the public update also prevents sender-scoped revision events.
  RETURN NULL;
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER chat_receipt_hidden_activity BEFORE UPDATE ON public.message_receipts
 FOR EACH ROW EXECUTE FUNCTION private.capture_hidden_chat_receipt();
CREATE FUNCTION private.capture_hidden_chat_cutoff()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF NEW.last_read_at IS DISTINCT FROM OLD.last_read_at
 AND NEW.user_id=(SELECT auth.uid()) AND coalesce((SELECT invisible FROM private.chat_presence_preferences WHERE user_id=NEW.user_id),false) THEN
  -- Existing cutoff validation runs first, so only persisted message times enter.
  INSERT INTO private.chat_hidden_read_cutoffs(conversation_id,user_id,last_read_at)
  VALUES(NEW.conversation_id,NEW.user_id,NEW.last_read_at)
  ON CONFLICT(conversation_id,user_id) DO UPDATE SET last_read_at=greatest(chat_hidden_read_cutoffs.last_read_at,EXCLUDED.last_read_at);
  -- No conversation-members UPDATE event is emitted, even with identical data.
  IF (to_jsonb(NEW)-'last_read_at')=(to_jsonb(OLD)-'last_read_at') THEN RETURN NULL; END IF;
  NEW.last_read_at:=OLD.last_read_at;
 END IF;
 RETURN NEW;
END;
$$;
CREATE TRIGGER z_chat_member_hidden_activity BEFORE UPDATE OF last_read_at ON public.conversation_members
 FOR EACH ROW EXECUTE FUNCTION private.capture_hidden_chat_cutoff();
REVOKE ALL ON FUNCTION private.capture_hidden_chat_receipt(),private.capture_hidden_chat_cutoff() FROM PUBLIC,anon,authenticated;
ALTER FUNCTION private.chat_receipt_details(uuid,timestamptz) RENAME TO chat_receipt_details_visible_base;
CREATE FUNCTION private.chat_receipt_details(p_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE result jsonb; receipt private.chat_hidden_receipts;
BEGIN
 result:=private.chat_receipt_details_visible_base(p_id,p_created_at);
 SELECT * INTO receipt FROM private.chat_hidden_receipts WHERE message_id=p_id AND message_created_at=p_created_at AND recipient_id=(SELECT auth.uid());
 IF FOUND THEN
  result:=result||jsonb_build_object('my_delivery_acknowledged',true,
   'my_read_acknowledged',(result->>'my_read_acknowledged')::boolean OR receipt.read_at IS NOT NULL);
 END IF;
 RETURN result;
END;
$$;
REVOKE ALL ON FUNCTION private.chat_receipt_details(uuid,timestamptz) FROM PUBLIC,anon,authenticated;
CREATE FUNCTION public.get_chat_private_read_cutoffs(p_conversation_ids uuid[])
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.chat_live_session();
 IF p_conversation_ids IS NULL OR cardinality(p_conversation_ids)>100 THEN
  RAISE EXCEPTION 'Cutoff page exceeds limit' USING ERRCODE='22023'; END IF;
 RETURN (SELECT coalesce(jsonb_agg(jsonb_build_object('conversation_id',c.conversation_id,'last_read_at',c.last_read_at)),'[]'::jsonb)
 FROM private.chat_hidden_read_cutoffs c WHERE c.user_id=(SELECT auth.uid()) AND c.conversation_id=ANY(p_conversation_ids)
 AND public.is_conversation_member(c.conversation_id));
END;
$$;
REVOKE ALL ON FUNCTION public.get_chat_private_read_cutoffs(uuid[]) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.get_chat_private_read_cutoffs(uuid[]) TO authenticated;
NOTIFY pgrst,'reload schema';
