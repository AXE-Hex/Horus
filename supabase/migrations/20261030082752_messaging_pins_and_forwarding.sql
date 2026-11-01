ALTER TABLE public.messages ADD COLUMN is_forwarded boolean NOT NULL DEFAULT false;
CREATE TABLE public.message_pins (
 conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
 message_id uuid NOT NULL, message_created_at timestamptz NOT NULL,
 pinned_by uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 pinned_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(message_id,message_created_at),
 FOREIGN KEY(message_id,message_created_at) REFERENCES public.messages(id,created_at) ON DELETE CASCADE
);
CREATE INDEX message_pins_conversation ON public.message_pins(conversation_id,pinned_at DESC);
ALTER TABLE public.message_pins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_pins FORCE ROW LEVEL SECURITY;
REVOKE ALL ON public.message_pins FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.message_pins TO authenticated;
CREATE POLICY message_pins_member ON public.message_pins FOR SELECT TO authenticated
 USING ((SELECT public.can_access_messaging()) AND public.is_conversation_member(conversation_id)
 AND EXISTS(SELECT 1 FROM public.messages m WHERE m.id=message_id AND m.created_at=message_created_at));
CREATE FUNCTION private.can_pin_chat_message(p_conversation_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT public.can_access_messaging() AND EXISTS(
 SELECT 1 FROM public.conversations c JOIN public.conversation_members m
 ON m.conversation_id=c.id AND m.user_id=(SELECT auth.uid())
 WHERE c.id=p_conversation_id AND (NOT c.is_group OR m.is_admin OR c.created_by=(SELECT auth.uid())));
$$;
REVOKE ALL ON FUNCTION private.can_pin_chat_message(uuid) FROM PUBLIC,anon,authenticated;
CREATE FUNCTION public.pin_chat_message(p_id uuid,p_created_at timestamptz,p_pinned boolean)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 IF p_pinned IS NULL OR NOT private.can_pin_chat_message(target.conversation_id) THEN
  RAISE EXCEPTION 'Pin change not authorized' USING ERRCODE='42501'; END IF;
 IF p_pinned THEN
  INSERT INTO public.message_pins(conversation_id,message_id,message_created_at,pinned_by)
  VALUES(target.conversation_id,p_id,p_created_at,(SELECT auth.uid()))
  ON CONFLICT(message_id,message_created_at) DO NOTHING;
 ELSE
  DELETE FROM public.message_pins WHERE message_id=p_id AND message_created_at=p_created_at;
 END IF;
 UPDATE public.conversations SET updated_at=statement_timestamp() WHERE id=target.conversation_id;
END;
$$;
CREATE FUNCTION public.forward_chat_message(p_id uuid,p_created_at timestamptz,p_target_conversation_id uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE source public.messages; new_id uuid;
BEGIN
 source:=private.require_accessible_message(p_id,p_created_at);
 IF NOT public.is_conversation_member(p_target_conversation_id) THEN
  RAISE EXCEPTION 'Forward destination unavailable' USING ERRCODE='42501'; END IF;
 -- Private attachments require an independently authorized copy workflow; never
 -- reuse a source conversation's URL in another conversation.
 IF source.media_url IS NOT NULL THEN
  RAISE EXCEPTION 'Attachment forwarding requires secure media copy' USING ERRCODE='0A000'; END IF;
 INSERT INTO public.messages(conversation_id,sender_id,content,is_forwarded)
 VALUES(p_target_conversation_id,(SELECT auth.uid()),source.content,true) RETURNING id INTO new_id;
 RETURN new_id;
END;
$$;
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
 FROM public.message_reactions r WHERE r.message_id=p_id AND r.message_created_at=p_created_at),'[]'::jsonb));
END;
$$;
REVOKE ALL ON FUNCTION public.pin_chat_message(uuid,timestamptz,boolean),
 public.forward_chat_message(uuid,timestamptz,uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.pin_chat_message(uuid,timestamptz,boolean),
 public.forward_chat_message(uuid,timestamptz,uuid) TO authenticated;
NOTIFY pgrst,'reload schema';

CREATE FUNCTION public.chat_message_details_batch(p_conversation_id uuid,p_ids uuid[])
RETURNS TABLE(id uuid,created_at timestamptz,details jsonb)
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF NOT public.can_access_messaging() OR NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Conversation unavailable' USING ERRCODE='42501'; END IF;
 IF p_ids IS NULL OR cardinality(p_ids)>100 THEN
  RAISE EXCEPTION 'Invalid details page' USING ERRCODE='22023'; END IF;
 RETURN QUERY SELECT m.id,m.created_at,
 public.chat_message_details(m.id,m.created_at)||jsonb_build_object('forwarded',m.is_forwarded)
 FROM public.messages m WHERE m.conversation_id=p_conversation_id AND m.id=ANY(p_ids)
 AND m.deleted_at IS NULL ORDER BY m.created_at DESC,m.id DESC LIMIT 100;
END;
$$;
REVOKE ALL ON FUNCTION public.chat_message_details_batch(uuid,uuid[]) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.chat_message_details_batch(uuid,uuid[]) TO authenticated;
