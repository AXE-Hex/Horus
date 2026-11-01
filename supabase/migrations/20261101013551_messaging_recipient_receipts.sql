-- Receipt audiences are captured at send time. Existing history is not backfilled.
ALTER TABLE public.messages ADD COLUMN receipts_tracked boolean NOT NULL DEFAULT false;
CREATE TABLE public.message_receipts (
 message_id uuid NOT NULL, message_created_at timestamptz NOT NULL,
 conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
 recipient_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 delivered_at timestamptz, read_at timestamptz,
 PRIMARY KEY(message_id,message_created_at,recipient_id),
 FOREIGN KEY(message_id,message_created_at) REFERENCES public.messages(id,created_at) ON UPDATE CASCADE ON DELETE CASCADE,
 CHECK(read_at IS NULL OR (delivered_at IS NOT NULL AND read_at>=delivered_at))
);
CREATE INDEX message_receipts_recipient ON public.message_receipts(recipient_id,conversation_id);
ALTER TABLE public.message_receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_receipts FORCE ROW LEVEL SECURITY;
REVOKE ALL ON public.message_receipts FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.message_receipts TO authenticated;
CREATE POLICY message_receipts_participant ON public.message_receipts FOR SELECT TO authenticated
 USING((SELECT public.can_access_messaging()) AND public.is_conversation_member(conversation_id)
 AND EXISTS(SELECT 1 FROM public.messages m WHERE m.id=message_id AND m.created_at=message_created_at
 AND (m.sender_id=(SELECT auth.uid()) OR recipient_id=(SELECT auth.uid()))));

CREATE FUNCTION private.enable_message_receipts()
RETURNS trigger LANGUAGE plpgsql SET search_path='' AS $$
BEGIN NEW.receipts_tracked:=true; RETURN NEW; END;
$$;
REVOKE ALL ON FUNCTION private.enable_message_receipts() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER message_receipts_enable BEFORE INSERT ON public.messages
 FOR EACH ROW EXECUTE FUNCTION private.enable_message_receipts();
CREATE FUNCTION private.create_message_receipt_targets()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 INSERT INTO public.message_receipts(message_id,message_created_at,conversation_id,recipient_id)
 SELECT NEW.id,NEW.created_at,NEW.conversation_id,m.user_id
 FROM public.conversation_members m WHERE m.conversation_id=NEW.conversation_id
 AND m.user_id<>NEW.sender_id AND m.joined_at<=NEW.created_at
 AND private.messaging_user_eligible(m.user_id);
 RETURN NULL;
END;
$$;
REVOKE ALL ON FUNCTION private.create_message_receipt_targets() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER message_receipt_targets AFTER INSERT ON public.messages
 FOR EACH ROW EXECUTE FUNCTION private.create_message_receipt_targets();

-- Publish only owner-scoped invalidation signals. Actual receipt records stay
-- outside the publication, avoiding DELETE-event leakage of composite keys.
CREATE TABLE public.message_receipt_signals (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
 conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
 user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 revision bigint NOT NULL DEFAULT 1 CHECK(revision>0),
 UNIQUE(conversation_id,user_id)
);
ALTER TABLE public.message_receipt_signals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_receipt_signals FORCE ROW LEVEL SECURITY;
REVOKE ALL ON public.message_receipt_signals FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.message_receipt_signals TO authenticated;
CREATE POLICY receipt_signals_owner ON public.message_receipt_signals FOR SELECT TO authenticated
 USING(user_id=(SELECT auth.uid()) AND (SELECT public.can_access_messaging())
 AND public.is_conversation_member(conversation_id));

CREATE FUNCTION public.acknowledge_chat_messages(p_conversation_id uuid,p_messages jsonb,p_read boolean DEFAULT false,p_expected_actor uuid DEFAULT NULL)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE item record; target public.messages; changed integer; audience uuid[]:=ARRAY[]::uuid[];
BEGIN
 IF (p_expected_actor IS NOT NULL AND p_expected_actor IS DISTINCT FROM (SELECT auth.uid()))
 OR NOT public.can_access_messaging() OR NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Receipt unavailable' USING ERRCODE='42501'; END IF;
 IF p_read IS NULL OR p_messages IS NULL OR jsonb_typeof(p_messages)<>'array' THEN
  RAISE EXCEPTION 'Invalid receipt page' USING ERRCODE='22023'; END IF;
 IF jsonb_array_length(p_messages) NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION 'Invalid receipt page' USING ERRCODE='22023'; END IF;
 FOR item IN SELECT * FROM jsonb_to_recordset(p_messages) AS x(id uuid,created_at timestamptz) LOOP
  target:=private.require_accessible_message(item.id,item.created_at);
  IF target.conversation_id<>p_conversation_id OR target.sender_id=(SELECT auth.uid())
   OR NOT EXISTS(SELECT 1 FROM public.message_receipts r WHERE r.message_id=item.id
    AND r.message_created_at=item.created_at AND r.recipient_id=(SELECT auth.uid())) THEN
   RAISE EXCEPTION 'Receipt unavailable' USING ERRCODE='42501'; END IF;
  UPDATE public.message_receipts r
  SET delivered_at=coalesce(r.delivered_at,statement_timestamp()),
   read_at=CASE WHEN p_read THEN coalesce(r.read_at,greatest(r.delivered_at,statement_timestamp())) ELSE r.read_at END
  WHERE r.message_id=item.id AND r.message_created_at=item.created_at
  AND r.recipient_id=(SELECT auth.uid()) AND (r.delivered_at IS NULL OR (p_read AND r.read_at IS NULL));
  GET DIAGNOSTICS changed=ROW_COUNT;
  IF changed>0 THEN audience:=array_append(audience,target.sender_id); END IF;
 END LOOP;
 IF cardinality(audience)>0 THEN
  audience:=array_append(audience,(SELECT auth.uid()));
  INSERT INTO public.message_receipt_signals(conversation_id,user_id)
  SELECT p_conversation_id,recipient FROM (SELECT DISTINCT unnest(audience) AS recipient) users
  ON CONFLICT(conversation_id,user_id) DO NOTHING;
  UPDATE public.message_receipt_signals SET revision=revision+1
  WHERE conversation_id=p_conversation_id AND user_id=ANY(audience);
 END IF;
 -- Conversation rows are unchanged: receipt updates must not discard history pages.

END;
$$;
REVOKE ALL ON FUNCTION public.acknowledge_chat_messages(uuid,jsonb,boolean,uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.acknowledge_chat_messages(uuid,jsonb,boolean,uuid) TO authenticated;

CREATE FUNCTION private.chat_receipt_details(p_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages; expected integer; delivered integer; seen integer;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 SELECT count(*),count(r.delivered_at),count(r.read_at) INTO expected,delivered,seen
 FROM public.message_receipts r WHERE r.message_id=p_id AND r.message_created_at=p_created_at;
 RETURN jsonb_build_object(
 'receipts_tracked',target.receipts_tracked,
 'can_acknowledge',EXISTS(SELECT 1 FROM public.message_receipts r WHERE r.message_id=p_id
   AND r.message_created_at=p_created_at AND r.recipient_id=(SELECT auth.uid())),
 'my_delivery_acknowledged',EXISTS(SELECT 1 FROM public.message_receipts r WHERE r.message_id=p_id
   AND r.message_created_at=p_created_at AND r.recipient_id=(SELECT auth.uid()) AND r.delivered_at IS NOT NULL),
 'my_read_acknowledged',EXISTS(SELECT 1 FROM public.message_receipts r WHERE r.message_id=p_id
   AND r.message_created_at=p_created_at AND r.recipient_id=(SELECT auth.uid()) AND r.read_at IS NOT NULL),
 'delivery_status',CASE WHEN NOT target.receipts_tracked OR target.sender_id<>(SELECT auth.uid()) THEN NULL
   WHEN expected>0 AND seen=expected THEN 'read'
   WHEN expected>0 AND delivered=expected THEN 'delivered' ELSE 'sent' END);
END;
$$;
REVOKE ALL ON FUNCTION private.chat_receipt_details(uuid,timestamptz) FROM PUBLIC,anon,authenticated;

-- Extend the existing protected metadata contract without changing old clients.
CREATE OR REPLACE FUNCTION public.chat_message_details(p_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 RETURN jsonb_build_object(
 'starred',coalesce((SELECT s.is_starred FROM public.message_personal_state s
 WHERE s.user_id=(SELECT auth.uid()) AND s.message_id=p_id AND s.message_created_at=p_created_at),false),
 'pinned',EXISTS(SELECT 1 FROM public.message_pins p WHERE p.message_id=p_id AND p.message_created_at=p_created_at),
 'can_pin',private.can_pin_chat_message(target.conversation_id),
 'can_delete_everyone',target.sender_id=(SELECT auth.uid()) AND target.created_at>=statement_timestamp()-interval '48 hours',
 'reactions',coalesce((SELECT jsonb_agg(jsonb_build_object('emoji',r.emoji,'mine',r.user_id=(SELECT auth.uid())))
 FROM public.message_reactions r WHERE r.message_id=p_id AND r.message_created_at=p_created_at),'[]'::jsonb))
 ||private.chat_receipt_details(p_id,p_created_at);
END;
$$;
CREATE FUNCTION public.chat_message_receipt_info(p_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 IF target.sender_id<>(SELECT auth.uid()) THEN
  RAISE EXCEPTION 'Message information unavailable' USING ERRCODE='42501'; END IF;
 RETURN jsonb_build_object('tracked',target.receipts_tracked,'sent_at',target.created_at,
 'recipients',coalesce((SELECT jsonb_agg(jsonb_build_object('user_id',r.recipient_id,
  'name',CASE WHEN EXISTS(SELECT 1 FROM public.conversation_members cm WHERE cm.conversation_id=target.conversation_id
    AND cm.user_id=r.recipient_id) THEN p.full_name END,
  'delivered_at',r.delivered_at,'read_at',r.read_at) ORDER BY r.recipient_id)
 FROM public.message_receipts r LEFT JOIN public.profiles p ON p.id=r.recipient_id
 WHERE r.message_id=p_id AND r.message_created_at=p_created_at),'[]'::jsonb));
END;
$$;
REVOKE ALL ON FUNCTION public.chat_message_receipt_info(uuid,timestamptz) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.chat_message_receipt_info(uuid,timestamptz) TO authenticated;
ALTER PUBLICATION supabase_realtime ADD TABLE public.message_receipt_signals;
NOTIFY pgrst,'reload schema';
