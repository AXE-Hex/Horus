-- Privacy-sensitive leases are never published or directly exposed to clients.
CREATE TABLE private.chat_presence_preferences (
 user_id uuid PRIMARY KEY REFERENCES public.profiles(id) ON DELETE CASCADE,
 show_online boolean NOT NULL DEFAULT true,
 show_last_seen boolean NOT NULL DEFAULT false,
 invisible boolean NOT NULL DEFAULT false,
 dnd_enabled boolean NOT NULL DEFAULT false,
 dnd_until timestamptz,
 dnd_start time,
 dnd_end time,
 dnd_zone text NOT NULL DEFAULT 'UTC',
 last_seen_at timestamptz,
 updated_at timestamptz NOT NULL DEFAULT now(),
 CHECK ((dnd_start IS NULL) = (dnd_end IS NULL)),
 CHECK (dnd_start IS NULL OR dnd_start <> dnd_end)
);
CREATE TABLE private.chat_presence_leases (
 user_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 session_id uuid NOT NULL REFERENCES auth.sessions(id) ON DELETE CASCADE,
 connection_id uuid NOT NULL,
 activity text NOT NULL CHECK(activity IN ('online','away','offline')),
 touched_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(user_id,session_id,connection_id)
);
CREATE INDEX chat_presence_expiry ON private.chat_presence_leases(touched_at);
ALTER TABLE private.chat_presence_preferences ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_presence_preferences FORCE ROW LEVEL SECURITY;
ALTER TABLE private.chat_presence_leases ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.chat_presence_leases FORCE ROW LEVEL SECURITY;
REVOKE ALL ON private.chat_presence_preferences,private.chat_presence_leases FROM PUBLIC,anon,authenticated;

CREATE FUNCTION private.chat_live_session()
RETURNS uuid LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE session_key uuid;
BEGIN
 IF NOT public.can_access_messaging() THEN
  RAISE EXCEPTION 'Presence unavailable' USING ERRCODE='42501'; END IF;
 BEGIN session_key := nullif(auth.jwt()->>'session_id','')::uuid;
 EXCEPTION WHEN invalid_text_representation THEN
  RAISE EXCEPTION 'Presence unavailable' USING ERRCODE='42501'; END;
 IF session_key IS NULL OR NOT EXISTS(SELECT 1 FROM auth.sessions s
  WHERE s.id=session_key AND s.user_id=(SELECT auth.uid())
  AND (s.not_after IS NULL OR s.not_after>now())) THEN
  RAISE EXCEPTION 'Presence unavailable' USING ERRCODE='42501'; END IF;
 RETURN session_key;
END;
$$;
REVOKE ALL ON FUNCTION private.chat_live_session() FROM PUBLIC,anon,authenticated;

CREATE FUNCTION public.chat_presence_preferences()
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE preferences private.chat_presence_preferences;
BEGIN
 PERFORM private.chat_live_session();
 INSERT INTO private.chat_presence_preferences(user_id) VALUES((SELECT auth.uid())) ON CONFLICT DO NOTHING;
 SELECT * INTO preferences FROM private.chat_presence_preferences WHERE user_id=(SELECT auth.uid());
 RETURN to_jsonb(preferences)-'user_id'-'last_seen_at'-'updated_at';
END;
$$;
CREATE FUNCTION public.set_chat_presence_preferences(
 p_expected_actor uuid,p_show_online boolean,p_show_last_seen boolean,p_invisible boolean,
 p_dnd_enabled boolean,p_dnd_until timestamptz DEFAULT NULL,
 p_dnd_start time DEFAULT NULL,p_dnd_end time DEFAULT NULL,p_dnd_zone text DEFAULT 'UTC')
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.chat_live_session();
 IF p_expected_actor IS DISTINCT FROM (SELECT auth.uid()) THEN
  RAISE EXCEPTION 'Presence identity changed' USING ERRCODE='42501'; END IF;
 IF p_show_online IS NULL OR p_show_last_seen IS NULL OR p_invisible IS NULL
  OR p_dnd_enabled IS NULL OR p_dnd_zone IS NULL
  OR NOT EXISTS(SELECT 1 FROM pg_catalog.pg_timezone_names WHERE name=p_dnd_zone)
  OR ((p_dnd_start IS NULL) <> (p_dnd_end IS NULL)) OR p_dnd_start=p_dnd_end
  OR (p_dnd_until IS NOT NULL AND (p_dnd_until<=now() OR p_dnd_until>now()+interval '90 days')) THEN
  RAISE EXCEPTION 'Invalid presence preferences' USING ERRCODE='22023'; END IF;
 INSERT INTO private.chat_presence_preferences(user_id,show_online,show_last_seen,invisible,
  dnd_enabled,dnd_until,dnd_start,dnd_end,dnd_zone)
 VALUES((SELECT auth.uid()),p_show_online,p_show_last_seen,p_invisible,
  p_dnd_enabled,p_dnd_until,p_dnd_start,p_dnd_end,p_dnd_zone)
 ON CONFLICT(user_id) DO UPDATE SET show_online=EXCLUDED.show_online,
  show_last_seen=EXCLUDED.show_last_seen,invisible=EXCLUDED.invisible,
  dnd_enabled=EXCLUDED.dnd_enabled,dnd_until=EXCLUDED.dnd_until,
  dnd_start=EXCLUDED.dnd_start,dnd_end=EXCLUDED.dnd_end,dnd_zone=EXCLUDED.dnd_zone,updated_at=now();
 RETURN public.chat_presence_preferences();
END;
$$;
CREATE FUNCTION private.chat_dnd_active(p_user_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT coalesce((SELECT
  (p.dnd_enabled AND (p.dnd_until IS NULL OR p.dnd_until>now())) OR
  (p.dnd_start IS NOT NULL AND CASE WHEN p.dnd_start<p.dnd_end THEN
   (now() AT TIME ZONE p.dnd_zone)::time>=p.dnd_start AND (now() AT TIME ZONE p.dnd_zone)::time<p.dnd_end
   ELSE (now() AT TIME ZONE p.dnd_zone)::time>=p.dnd_start OR (now() AT TIME ZONE p.dnd_zone)::time<p.dnd_end END)
 FROM private.chat_presence_preferences p WHERE p.user_id=p_user_id),false);
$$;
REVOKE ALL ON FUNCTION private.chat_dnd_active(uuid) FROM PUBLIC,anon,authenticated;

CREATE FUNCTION public.heartbeat_chat_presence(p_connection_id uuid,p_activity text,p_expected_actor uuid)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE current_session uuid:=private.chat_live_session();
BEGIN
 IF p_expected_actor IS DISTINCT FROM (SELECT auth.uid()) THEN
  RAISE EXCEPTION 'Presence identity changed' USING ERRCODE='42501'; END IF;
 IF p_connection_id IS NULL OR p_activity IS NULL OR p_activity NOT IN('online','away','offline') THEN
  RAISE EXCEPTION 'Invalid presence heartbeat' USING ERRCODE='22023'; END IF;
 -- Bound malicious resource use per account; expired leases do not accumulate.
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('presence:'||(SELECT auth.uid())::text,0));
 DELETE FROM private.chat_presence_leases WHERE user_id=(SELECT auth.uid()) AND touched_at<now()-interval '1 day';
 IF NOT EXISTS(SELECT 1 FROM private.chat_presence_leases WHERE user_id=(SELECT auth.uid())
  AND session_id=current_session AND connection_id=p_connection_id)
  AND (SELECT count(*) FROM private.chat_presence_leases WHERE user_id=(SELECT auth.uid()))>=32 THEN
  RAISE EXCEPTION 'Presence session limit reached' USING ERRCODE='54000'; END IF;
 INSERT INTO private.chat_presence_leases(user_id,session_id,connection_id,activity)
 VALUES((SELECT auth.uid()),current_session,p_connection_id,p_activity)
 ON CONFLICT(user_id,session_id,connection_id) DO UPDATE SET activity=EXCLUDED.activity,touched_at=now();
 INSERT INTO private.chat_presence_preferences(user_id,last_seen_at) VALUES((SELECT auth.uid()),now())
 ON CONFLICT(user_id) DO UPDATE SET last_seen_at=now();
END;
$$;

CREATE FUNCTION public.get_chat_presence(p_peer_ids uuid[])
RETURNS jsonb LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE peers jsonb;
BEGIN
 PERFORM private.chat_live_session();
 IF p_peer_ids IS NULL OR cardinality(p_peer_ids)>100 THEN
  RAISE EXCEPTION 'Presence page exceeds limit' USING ERRCODE='22023'; END IF;
 SELECT coalesce(jsonb_agg(jsonb_build_object('user_id',u.id,'status',
 CASE WHEN coalesce(p.invisible,false) OR NOT coalesce(p.show_online,true) OR NOT coalesce(l.active,false) THEN 'offline'
 WHEN private.chat_dnd_active(u.id) THEN 'dnd' WHEN l.available THEN 'online' ELSE 'away' END,
 'last_seen_at',CASE WHEN coalesce(p.show_last_seen,false) AND NOT coalesce(p.invisible,false)
 AND NOT coalesce(l.active,false) THEN p.last_seen_at ELSE NULL END)),'[]'::jsonb)
 INTO peers FROM (SELECT DISTINCT unnest(p_peer_ids) AS id) u
 LEFT JOIN private.chat_presence_preferences p ON p.user_id=u.id
 LEFT JOIN LATERAL(SELECT bool_or(l.activity<>'offline') AS active,
 bool_or(l.activity='online') AS available
 FROM private.chat_presence_leases l JOIN auth.sessions s ON s.id=l.session_id AND s.user_id=l.user_id
 WHERE l.user_id=u.id AND l.touched_at>now()-interval '75 seconds'
 AND (s.not_after IS NULL OR s.not_after>now())) l ON true
 WHERE private.messaging_user_eligible(u.id) AND (u.id=(SELECT auth.uid()) OR
 (NOT private.chat_contacts_blocked((SELECT auth.uid()),u.id) AND EXISTS(
 SELECT 1 FROM public.conversation_members me JOIN public.conversation_members peer
 ON peer.conversation_id=me.conversation_id AND peer.user_id=u.id
 WHERE me.user_id=(SELECT auth.uid()) AND public.is_conversation_member(me.conversation_id))));
 RETURN peers;
END;
$$;
CREATE FUNCTION public.chat_interruption_allowed(p_conversation_id uuid)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
BEGIN
 PERFORM private.chat_live_session();
 IF NOT public.is_conversation_member(p_conversation_id) THEN
  RAISE EXCEPTION 'Conversation unavailable' USING ERRCODE='42501'; END IF;
 RETURN NOT private.chat_dnd_active((SELECT auth.uid())) AND EXISTS(SELECT 1
 FROM public.conversation_members WHERE conversation_id=p_conversation_id
 AND user_id=(SELECT auth.uid()) AND NOT is_muted);
END;
$$;
-- Chat notifications remain durable/unread; only interruption metadata is silent.
CREATE FUNCTION private.apply_chat_notification_dnd()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF NEW.metadata->>'source'='chat' OR NEW.action_url LIKE '/conversations/%' THEN
  NEW.metadata:=coalesce(NEW.metadata,'{}'::jsonb)||jsonb_build_object('silent',private.chat_dnd_active(NEW.user_id));
 END IF;
 RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.apply_chat_notification_dnd() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER notifications_chat_dnd BEFORE INSERT ON public.notifications
 FOR EACH ROW EXECUTE FUNCTION private.apply_chat_notification_dnd();

REVOKE ALL ON FUNCTION public.chat_presence_preferences(),
 public.set_chat_presence_preferences(uuid,boolean,boolean,boolean,boolean,timestamptz,time,time,text),
 public.heartbeat_chat_presence(uuid,text,uuid),public.get_chat_presence(uuid[]),
 public.chat_interruption_allowed(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.chat_presence_preferences(),
 public.set_chat_presence_preferences(uuid,boolean,boolean,boolean,boolean,timestamptz,time,time,text),
 public.heartbeat_chat_presence(uuid,text,uuid),public.get_chat_presence(uuid[]),
 public.chat_interruption_allowed(uuid) TO authenticated;
NOTIFY pgrst,'reload schema';
