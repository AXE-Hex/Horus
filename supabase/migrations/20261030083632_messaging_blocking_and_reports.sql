CREATE TABLE private.message_contact_blocks (
 blocker_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 blocked_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
 created_at timestamptz NOT NULL DEFAULT now(),
 PRIMARY KEY(blocker_id,blocked_id), CHECK(blocker_id<>blocked_id)
);
CREATE INDEX message_blocks_reverse ON private.message_contact_blocks(blocked_id,blocker_id);
ALTER TABLE private.message_contact_blocks ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.message_contact_blocks FROM PUBLIC,anon,authenticated;
CREATE FUNCTION private.chat_contacts_blocked(p_first uuid,p_second uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT EXISTS(SELECT 1 FROM private.message_contact_blocks b
 WHERE (b.blocker_id=p_first AND b.blocked_id=p_second)
 OR (b.blocker_id=p_second AND b.blocked_id=p_first));
$$;
REVOKE ALL ON FUNCTION private.chat_contacts_blocked(uuid,uuid) FROM PUBLIC,anon,authenticated;
CREATE OR REPLACE FUNCTION public.can_message_college_member(p_peer_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT public.can_access_messaging() AND private.messaging_user_eligible(p_peer_id)
 AND NOT private.chat_contacts_blocked((SELECT auth.uid()),p_peer_id)
 AND EXISTS(SELECT 1 FROM public.profiles actor
 JOIN public.profiles peer ON peer.id=p_peer_id AND peer.id<>actor.id AND peer.college_id=actor.college_id
 JOIN public.colleges college ON college.id=actor.college_id AND college.is_active
 WHERE actor.id=(SELECT auth.uid())
 AND (actor.department_id IS NULL OR EXISTS(SELECT 1 FROM public.departments d
 WHERE d.id=actor.department_id AND d.college_id=actor.college_id AND d.is_active))
 AND (peer.department_id IS NULL OR EXISTS(SELECT 1 FROM public.departments d
 WHERE d.id=peer.department_id AND d.college_id=peer.college_id AND d.is_active)));
$$;
CREATE FUNCTION public.set_chat_contact_block(p_peer_id uuid,p_blocked boolean)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE actor uuid:=(SELECT auth.uid());
BEGIN
 IF NOT public.can_access_messaging() OR p_peer_id IS NULL OR p_peer_id=actor OR p_blocked IS NULL THEN
  RAISE EXCEPTION 'Contact operation unavailable' USING ERRCODE='42501'; END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
 'horus:contact:'||least(actor,p_peer_id)::text||':'||greatest(actor,p_peer_id)::text,0));
 IF p_blocked THEN
  IF NOT public.can_message_college_member(p_peer_id)
  AND NOT EXISTS(SELECT 1 FROM private.message_contact_blocks b WHERE b.blocker_id=actor AND b.blocked_id=p_peer_id)
  AND NOT EXISTS(SELECT 1 FROM public.conversations c
   JOIN public.conversation_members me ON me.conversation_id=c.id AND me.user_id=actor
   JOIN public.conversation_members peer ON peer.conversation_id=c.id AND peer.user_id=p_peer_id
   WHERE NOT c.is_group) THEN
   RAISE EXCEPTION 'Contact operation unavailable' USING ERRCODE='42501'; END IF;
  INSERT INTO private.message_contact_blocks(blocker_id,blocked_id) VALUES(actor,p_peer_id)
  ON CONFLICT DO NOTHING;
 ELSE
  DELETE FROM private.message_contact_blocks WHERE blocker_id=actor AND blocked_id=p_peer_id;
 END IF;
END;
$$;
CREATE FUNCTION public.chat_contact_is_blocked(p_peer_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT public.can_access_messaging() AND EXISTS(SELECT 1 FROM private.message_contact_blocks b
 WHERE b.blocker_id=(SELECT auth.uid()) AND b.blocked_id=p_peer_id);
$$;
CREATE FUNCTION private.guard_blocked_direct_message()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE peer uuid;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM public.conversations c WHERE c.id=NEW.conversation_id AND NOT c.is_group) THEN
  RETURN NEW; END IF;
 FOR peer IN SELECT m.user_id FROM public.conversation_members m
 WHERE m.conversation_id=NEW.conversation_id AND m.user_id<>NEW.sender_id ORDER BY m.user_id LOOP
  PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  'horus:contact:'||least(NEW.sender_id,peer)::text||':'||greatest(NEW.sender_id,peer)::text,0));
  IF EXISTS(SELECT 1 FROM private.message_contact_blocks b
   WHERE (b.blocker_id=NEW.sender_id AND b.blocked_id=peer)
   OR (b.blocker_id=peer AND b.blocked_id=NEW.sender_id)) THEN
   RAISE EXCEPTION 'Contact operation unavailable' USING ERRCODE='42501'; END IF;
 END LOOP;
 RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.guard_blocked_direct_message() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER message_block_guard BEFORE INSERT ON public.messages
 FOR EACH ROW EXECUTE FUNCTION private.guard_blocked_direct_message();

-- No academic role receives moderation access. There are no client table grants
-- or reviewer-assignment API. Only the reported message is retained as evidence.
CREATE TABLE private.message_reports (
 id uuid PRIMARY KEY DEFAULT gen_random_uuid(), operation_id uuid NOT NULL,
 reporter_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
 conversation_id uuid NOT NULL, message_id uuid NOT NULL, message_created_at timestamptz NOT NULL,
 reported_sender_id uuid, reason text NOT NULL CHECK(reason IN('spam','harassment','inappropriate','privacy','other')),
 notes text NOT NULL DEFAULT '' CHECK(length(notes)<=2000),
 content_snapshot text NOT NULL,
 created_at timestamptz NOT NULL DEFAULT now(), closed_at timestamptz,
 legal_hold boolean NOT NULL DEFAULT false,
 UNIQUE(reporter_id,operation_id)
);
CREATE TABLE private.message_report_audit (
 id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 report_id uuid NOT NULL REFERENCES private.message_reports(id) ON DELETE CASCADE,
 actor_id uuid, action text NOT NULL, created_at timestamptz NOT NULL DEFAULT now()
);
ALTER TABLE private.message_reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.message_report_audit ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON private.message_reports,private.message_report_audit FROM PUBLIC,anon,authenticated;
CREATE INDEX message_report_retention ON private.message_reports(closed_at) WHERE NOT legal_hold;
CREATE FUNCTION public.submit_chat_message_report(p_id uuid,p_created_at timestamptz,p_reason text,p_notes text,p_operation_id uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE target public.messages; report_id uuid;
BEGIN
 IF NOT public.can_access_messaging() THEN
  RAISE EXCEPTION 'Report submission unavailable' USING ERRCODE='42501'; END IF;
 IF p_reason IS NULL OR p_reason NOT IN('spam','harassment','inappropriate','privacy','other')
 OR p_notes IS NULL OR length(p_notes)>2000 OR p_operation_id IS NULL THEN
  RAISE EXCEPTION 'Invalid report' USING ERRCODE='22023'; END IF;
 target:=private.require_accessible_message(p_id,p_created_at);
 INSERT INTO private.message_reports(operation_id,reporter_id,conversation_id,message_id,message_created_at,
 reported_sender_id,reason,notes,content_snapshot)
 VALUES(p_operation_id,(SELECT auth.uid()),target.conversation_id,p_id,p_created_at,target.sender_id,p_reason,p_notes,target.content)
 ON CONFLICT(reporter_id,operation_id) DO NOTHING RETURNING id INTO report_id;
 IF report_id IS NOT NULL THEN
  INSERT INTO private.message_report_audit(report_id,actor_id,action) VALUES(report_id,(SELECT auth.uid()),'submitted');
 ELSE
  SELECT r.id INTO report_id FROM private.message_reports r
  WHERE r.reporter_id=(SELECT auth.uid()) AND r.operation_id=p_operation_id;
 END IF;
 RETURN report_id;
END;
$$;
CREATE FUNCTION private.purge_closed_chat_reports()
RETURNS bigint LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE removed bigint;
BEGIN
 DELETE FROM private.message_reports WHERE closed_at<statement_timestamp()-interval '180 days' AND NOT legal_hold;
 GET DIAGNOSTICS removed=ROW_COUNT; RETURN removed;
END;
$$;
REVOKE ALL ON FUNCTION private.purge_closed_chat_reports() FROM PUBLIC,anon,authenticated;
REVOKE ALL ON FUNCTION public.set_chat_contact_block(uuid,boolean),public.chat_contact_is_blocked(uuid),
 public.submit_chat_message_report(uuid,timestamptz,text,text,uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.set_chat_contact_block(uuid,boolean),public.chat_contact_is_blocked(uuid),
 public.submit_chat_message_report(uuid,timestamptz,text,text,uuid) TO authenticated;
NOTIFY pgrst,'reload schema';
