-- Local messaging actions. Existing roles and conversation history are retained.
CREATE TABLE public.message_personal_state (
 user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 message_id uuid NOT NULL, message_created_at timestamptz NOT NULL,
 conversation_id uuid NOT NULL REFERENCES public.conversations(id) ON DELETE CASCADE,
 is_hidden boolean NOT NULL DEFAULT false, is_starred boolean NOT NULL DEFAULT false,
 PRIMARY KEY(user_id,message_id,message_created_at),
 FOREIGN KEY(message_id,message_created_at) REFERENCES public.messages(id,created_at) ON DELETE CASCADE
);
ALTER TABLE public.message_personal_state ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.message_personal_state FORCE ROW LEVEL SECURITY;
REVOKE ALL ON public.message_personal_state FROM PUBLIC,anon,authenticated;
GRANT SELECT ON public.message_personal_state TO authenticated;
CREATE POLICY message_personal_state_owner ON public.message_personal_state
 FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid())
 AND (SELECT public.can_access_messaging()) AND public.is_conversation_member(conversation_id));
CREATE POLICY messages_personal_visibility ON public.messages AS RESTRICTIVE
 FOR SELECT TO authenticated USING(NOT EXISTS(
 SELECT 1 FROM public.message_personal_state s WHERE s.user_id=(SELECT auth.uid())
 AND s.message_id=messages.id AND s.message_created_at=messages.created_at AND s.is_hidden));

CREATE FUNCTION private.require_accessible_message(p_id uuid,p_created_at timestamptz)
RETURNS public.messages LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE result public.messages;
BEGIN
 SELECT m.* INTO result FROM public.messages m
 WHERE m.id=p_id AND m.created_at=p_created_at AND m.deleted_at IS NULL
 AND public.can_access_messaging() AND public.is_conversation_member(m.conversation_id)
 AND NOT EXISTS(SELECT 1 FROM public.message_personal_state s
 WHERE s.user_id=(SELECT auth.uid()) AND s.message_id=m.id
 AND s.message_created_at=m.created_at AND s.is_hidden);
 IF NOT FOUND THEN RAISE EXCEPTION 'Message unavailable' USING ERRCODE='42501'; END IF;
 RETURN result;
END;
$$;
REVOKE ALL ON FUNCTION private.require_accessible_message(uuid,timestamptz) FROM PUBLIC,anon,authenticated;

-- The table boundary also protects older clients that update directly.
CREATE FUNCTION private.validate_message_change()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF current_setting('role',true)='authenticated' THEN
  IF NOT public.can_access_messaging() OR NOT public.is_conversation_member(OLD.conversation_id)
    OR OLD.sender_id IS DISTINCT FROM (SELECT auth.uid()) THEN
    RAISE EXCEPTION 'Message change not authorized' USING ERRCODE='42501'; END IF;
  IF TG_OP='DELETE' THEN
   IF OLD.created_at < statement_timestamp()-interval '48 hours' THEN
    RAISE EXCEPTION 'Deletion window expired' USING ERRCODE='42501'; END IF;
  ELSIF NEW.deleted_at IS NOT NULL AND OLD.deleted_at IS NULL
    AND OLD.created_at < statement_timestamp()-interval '48 hours' THEN
    RAISE EXCEPTION 'Deletion window expired' USING ERRCODE='42501';
  END IF;
 END IF;
 IF TG_OP='DELETE' THEN RETURN OLD; END IF;
 IF NEW.content IS DISTINCT FROM OLD.content THEN NEW.is_edited:=true; END IF;
 IF NEW.deleted_at IS NOT NULL THEN
  NEW.deleted_at:=coalesce(OLD.deleted_at,statement_timestamp());
  NEW.content:=''; NEW.media_url:=NULL;
 END IF;
 RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.validate_message_change() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER message_change_guard BEFORE UPDATE OR DELETE ON public.messages
 FOR EACH ROW EXECUTE FUNCTION private.validate_message_change();
-- Extend the existing reference validator, preserving its 23503 contract.
CREATE OR REPLACE FUNCTION public.enforce_message_reply_scope()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF NEW.reply_to_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM public.messages parent
 WHERE parent.id=NEW.reply_to_id AND parent.conversation_id=NEW.conversation_id
 AND parent.deleted_at IS NULL
 AND NOT EXISTS(SELECT 1 FROM public.message_personal_state s
 WHERE s.user_id=NEW.sender_id AND s.message_id=parent.id
 AND s.message_created_at=parent.created_at AND s.is_hidden)) THEN
  RAISE EXCEPTION 'Reply target unavailable' USING ERRCODE='23503'; END IF;
 RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION public.enforce_message_reply_scope() FROM PUBLIC,anon,authenticated;

CREATE FUNCTION public.edit_chat_message(p_id uuid,p_created_at timestamptz,p_content text,p_expected_content text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 IF target.sender_id IS DISTINCT FROM (SELECT auth.uid()) THEN
  RAISE EXCEPTION 'Message change not authorized' USING ERRCODE='42501'; END IF;
 IF p_content IS NULL OR length(btrim(p_content)) NOT BETWEEN 1 AND 10000 THEN
  RAISE EXCEPTION 'Invalid message content' USING ERRCODE='22023'; END IF;
 UPDATE public.messages SET content=btrim(p_content),is_edited=true
 WHERE id=p_id AND created_at=p_created_at AND deleted_at IS NULL AND content=p_expected_content;
 IF NOT FOUND THEN RAISE EXCEPTION 'Message changed; reload before editing' USING ERRCODE='40001'; END IF;
END;
$$;
CREATE FUNCTION public.delete_chat_message(p_id uuid,p_created_at timestamptz,p_everyone boolean DEFAULT false)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 IF p_everyone IS NULL THEN RAISE EXCEPTION 'Invalid deletion scope' USING ERRCODE='22023'; END IF;
 IF p_everyone THEN
  IF target.sender_id IS DISTINCT FROM (SELECT auth.uid()) OR
   target.created_at < statement_timestamp()-interval '48 hours' THEN
   RAISE EXCEPTION 'Message deletion not authorized' USING ERRCODE='42501'; END IF;
  UPDATE public.messages SET deleted_at=statement_timestamp() WHERE id=p_id AND created_at=p_created_at;
 ELSE
  INSERT INTO public.message_personal_state(user_id,message_id,message_created_at,conversation_id,is_hidden)
   VALUES((SELECT auth.uid()),p_id,p_created_at,target.conversation_id,true)
  ON CONFLICT(user_id,message_id,message_created_at) DO UPDATE SET is_hidden=true;
 END IF;
END;
$$;
CREATE FUNCTION public.star_chat_message(p_id uuid,p_created_at timestamptz,p_starred boolean)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 IF p_starred IS NULL THEN RAISE EXCEPTION 'Invalid star state' USING ERRCODE='22023'; END IF;
 INSERT INTO public.message_personal_state(user_id,message_id,message_created_at,conversation_id,is_starred)
 VALUES((SELECT auth.uid()),p_id,p_created_at,target.conversation_id,p_starred)
 ON CONFLICT(user_id,message_id,message_created_at) DO UPDATE SET is_starred=excluded.is_starred;
END;
$$;
CREATE FUNCTION public.react_to_chat_message(p_id uuid,p_created_at timestamptz,p_emoji text DEFAULT NULL)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 IF p_emoji IS NOT NULL AND p_emoji NOT IN ('👍','❤️','😂','😮','😢','🙏') THEN
  RAISE EXCEPTION 'Unsupported reaction' USING ERRCODE='22023'; END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  'horus:reaction:'||p_id::text||p_created_at::text||(SELECT auth.uid())::text,0));
 DELETE FROM public.message_reactions WHERE message_id=p_id AND message_created_at=p_created_at
 AND user_id=(SELECT auth.uid());
 IF p_emoji IS NOT NULL THEN
 INSERT INTO public.message_reactions(message_id,message_created_at,user_id,emoji)
 VALUES(p_id,p_created_at,(SELECT auth.uid()),p_emoji); END IF;
 UPDATE public.conversations SET updated_at=statement_timestamp() WHERE id=target.conversation_id;
END;
$$;
CREATE FUNCTION public.search_chat_messages(p_conversation_id uuid,p_query text,p_offset integer DEFAULT 0,p_limit integer DEFAULT 30)
RETURNS SETOF public.messages LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path='' AS $$
BEGIN
 IF NOT public.can_access_messaging() OR NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Conversation unavailable' USING ERRCODE='42501'; END IF;
 IF p_query IS NULL OR length(btrim(p_query)) NOT BETWEEN 1 AND 120 OR
 p_offset IS NULL OR p_offset<0 OR p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION 'Invalid search page' USING ERRCODE='22023'; END IF;
 RETURN QUERY SELECT m.* FROM public.messages m WHERE m.conversation_id=p_conversation_id
 AND m.deleted_at IS NULL AND position(lower(btrim(p_query)) IN lower(m.content))>0
 ORDER BY m.created_at DESC,m.id DESC OFFSET p_offset LIMIT p_limit;
END;
$$;
REVOKE ALL ON FUNCTION public.edit_chat_message(uuid,timestamptz,text,text),
 public.delete_chat_message(uuid,timestamptz,boolean),public.star_chat_message(uuid,timestamptz,boolean),
 public.react_to_chat_message(uuid,timestamptz,text),public.search_chat_messages(uuid,text,integer,integer)
 FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.edit_chat_message(uuid,timestamptz,text,text),
 public.delete_chat_message(uuid,timestamptz,boolean),public.star_chat_message(uuid,timestamptz,boolean),
 public.react_to_chat_message(uuid,timestamptz,text),public.search_chat_messages(uuid,text,integer,integer)
 TO authenticated;
NOTIFY pgrst,'reload schema';

CREATE FUNCTION public.chat_message_details(p_id uuid,p_created_at timestamptz)
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages;
BEGIN
 target:=private.require_accessible_message(p_id,p_created_at);
 RETURN jsonb_build_object(
 'starred',coalesce((SELECT s.is_starred FROM public.message_personal_state s
 WHERE s.user_id=(SELECT auth.uid()) AND s.message_id=p_id AND s.message_created_at=p_created_at),false),
 'can_delete_everyone',target.sender_id=(SELECT auth.uid()) AND target.created_at>=statement_timestamp()-interval '48 hours',
 'reactions',coalesce((SELECT jsonb_agg(jsonb_build_object('emoji',r.emoji,'mine',r.user_id=(SELECT auth.uid())))
 FROM public.message_reactions r WHERE r.message_id=p_id AND r.message_created_at=p_created_at),'[]'::jsonb));
END;
$$;
REVOKE ALL ON FUNCTION public.chat_message_details(uuid,timestamptz) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.chat_message_details(uuid,timestamptz) TO authenticated;
