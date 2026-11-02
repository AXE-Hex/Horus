-- Messaging is distinct from forums. Existing conversations and memberships stay intact.
-- The existing internal-member boundary has 18 roles; external relationships are
-- not modeled, so guest/parent/recruiter receive no internal messaging grant.
-- Older shipped clients reject unknown canonical permission codes. Keep that
-- catalog unchanged and expose this capability through a caller-bound RPC.
CREATE SCHEMA IF NOT EXISTS private;
CREATE TABLE private.messaging_role_access (
 role_id uuid PRIMARY KEY REFERENCES public.role_definitions(id) ON DELETE CASCADE
);
ALTER TABLE private.messaging_role_access ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE private.messaging_role_access FROM PUBLIC,anon,authenticated;
INSERT INTO private.messaging_role_access(role_id)
SELECT id FROM public.role_definitions
WHERE code IN ('rector','dean','department_head','assistant_hod',
 'academic_coordinator','professor','lecturer','teaching_assistant',
 'registrar_officer','academic_advisor','librarian','freshman','regular_student',
 'student','class_representative','alumni','dorm_supervisor','security_officer');

CREATE OR REPLACE FUNCTION private.messaging_user_eligible(p_user_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT EXISTS (
   SELECT 1 FROM public.profiles actor
   JOIN public.user_roles ur ON ur.user_id=actor.id
   JOIN public.role_definitions rd ON rd.id=ur.role_id AND rd.is_active
   JOIN private.messaging_role_access capability ON capability.role_id=rd.id
   WHERE actor.id=p_user_id AND actor.is_active AND NOT actor.is_banned
     AND actor.deleted_at IS NULL AND ur.granted_at<=now()
     AND (ur.expires_at IS NULL OR ur.expires_at>now())
     AND rd.code=ANY(ARRAY(SELECT unnest(enum_range(NULL::public.user_role))::text))
     AND rd.code NOT IN ('guest','parent','recruiter')
 );
$$;
REVOKE ALL ON FUNCTION private.messaging_user_eligible(uuid) FROM PUBLIC,anon,authenticated;
CREATE OR REPLACE FUNCTION public.can_access_messaging()
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT private.messaging_user_eligible((SELECT auth.uid()));
$$;
REVOKE ALL ON FUNCTION public.can_access_messaging() FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.can_access_messaging() TO authenticated;

CREATE OR REPLACE FUNCTION public.can_message_college_member(p_peer_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT public.can_access_messaging()
   AND private.messaging_user_eligible(p_peer_id)
   AND EXISTS (
     SELECT 1 FROM public.profiles actor
     JOIN public.profiles peer ON peer.id=p_peer_id AND peer.id<>actor.id
       AND peer.college_id=actor.college_id
     JOIN public.colleges college ON college.id=actor.college_id AND college.is_active
     WHERE actor.id=(SELECT auth.uid())
       AND (actor.department_id IS NULL OR EXISTS (
         SELECT 1 FROM public.departments d WHERE d.id=actor.department_id
           AND d.college_id=actor.college_id AND d.is_active))
       AND (peer.department_id IS NULL OR EXISTS (
         SELECT 1 FROM public.departments d WHERE d.id=peer.department_id
           AND d.college_id=peer.college_id AND d.is_active))
   );
$$;
REVOKE ALL ON FUNCTION public.can_message_college_member(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.can_message_college_member(uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.open_college_direct_conversation(p_peer_id uuid)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth AS $$
DECLARE
  actor_id uuid := (SELECT auth.uid());
  conversation_id uuid;
BEGIN
  IF actor_id IS NULL OR p_peer_id IS NULL OR actor_id = p_peer_id
    OR NOT public.can_message_college_member(p_peer_id) THEN
    RAISE EXCEPTION 'College conversation not authorized' USING ERRCODE = '42501';
  END IF;
  -- Both callers acquire the same transaction lock before lookup and creation.
  PERFORM pg_advisory_xact_lock(hashtextextended(
    'horus:direct:' || LEAST(actor_id,p_peer_id)::text || ':' || GREATEST(actor_id,p_peer_id)::text, 0));
  SELECT c.id INTO conversation_id FROM public.conversations c
  WHERE NOT c.is_group
    AND EXISTS (SELECT 1 FROM public.conversation_members m WHERE m.conversation_id=c.id AND m.user_id=actor_id)
    AND EXISTS (SELECT 1 FROM public.conversation_members m WHERE m.conversation_id=c.id AND m.user_id=p_peer_id)
    AND (SELECT count(*) FROM public.conversation_members m WHERE m.conversation_id=c.id)=2
  ORDER BY c.created_at,c.id LIMIT 1;
  IF conversation_id IS NULL THEN
    INSERT INTO public.conversations(created_by,is_group)
      VALUES(actor_id,false) RETURNING id INTO conversation_id;
    INSERT INTO public.conversation_members(conversation_id,user_id,is_admin)
      VALUES(conversation_id,actor_id,true),(conversation_id,p_peer_id,false);
  END IF;
  RETURN conversation_id;
END;
$$;
REVOKE ALL ON FUNCTION public.open_college_direct_conversation(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.open_college_direct_conversation(uuid) TO authenticated;


-- Self membership is allowed only in one's own newly created conversation;
-- every other addition must pass the server-side organization check.
ALTER POLICY conversation_members_insert_creator ON public.conversation_members
 WITH CHECK (public.is_conversation_creator(conversation_id)
   AND public.can_access_messaging()
   AND (user_id=(SELECT auth.uid()) OR public.can_message_college_member(user_id)));

CREATE OR REPLACE FUNCTION public.search_college_message_people(
 p_query text DEFAULT '', p_department_id uuid DEFAULT NULL,
 p_role text DEFAULT NULL,p_offset integer DEFAULT 0,p_limit integer DEFAULT 30
)
RETURNS TABLE(id uuid,full_name text,full_name_ar text,avatar_url text,
 college_id uuid,department_id uuid,created_at timestamptz,role_codes text[])
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
DECLARE actor_college uuid;
BEGIN
 IF NOT public.can_access_messaging() THEN
   RAISE EXCEPTION 'Messaging directory not authorized' USING ERRCODE='42501';
 END IF;
 IF p_offset IS NULL OR p_offset<0 OR p_limit IS NULL OR p_limit<1 OR p_limit>100
   OR length(coalesce(p_query,''))>120 THEN
   RAISE EXCEPTION 'Invalid directory page' USING ERRCODE='22023';
 END IF;
 SELECT actor.college_id INTO actor_college FROM public.profiles actor
 WHERE actor.id=(SELECT auth.uid());
 -- Unaffiliated staff can keep existing history, but cannot discover a college.
 IF actor_college IS NULL THEN RETURN; END IF;
 RETURN QUERY
 SELECT peer.id,peer.full_name::text,peer.full_name_ar::text,peer.avatar_url::text,
   peer.college_id,peer.department_id,peer.created_at,roles.codes
 FROM public.profiles peer
 CROSS JOIN LATERAL (
   SELECT coalesce(array_agg(DISTINCT rd.code ORDER BY rd.code),ARRAY[]::text[]) codes
   FROM public.user_roles ur JOIN public.role_definitions rd
     ON rd.id=ur.role_id AND rd.is_active
   WHERE ur.user_id=peer.id AND ur.granted_at<=now()
     AND (ur.expires_at IS NULL OR ur.expires_at>now())
     AND rd.code=ANY(ARRAY(SELECT unnest(enum_range(NULL::public.user_role))::text))
 ) roles
 WHERE peer.college_id=actor_college AND public.can_message_college_member(peer.id)
   AND (p_department_id IS NULL OR peer.department_id=p_department_id)
   AND (p_role IS NULL OR p_role=ANY(roles.codes))
   AND (btrim(coalesce(p_query,''))='' OR peer.full_name ILIKE '%'||btrim(p_query)||'%'
     OR peer.full_name_ar ILIKE '%'||btrim(p_query)||'%')
 ORDER BY peer.full_name,peer.id OFFSET p_offset LIMIT p_limit;
END;
$$;
REVOKE ALL ON FUNCTION public.search_college_message_people(text,uuid,text,integer,integer) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.search_college_message_people(text,uuid,text,integer,integer) TO authenticated;

-- Existing membership is authoritative. The private empty-state predicate
-- permits legacy INSERT RETURNING before memberships exist; unlike a creator
-- bypass, it never exposes retained history after someone leaves.
CREATE OR REPLACE FUNCTION private.messaging_conversation_empty(p_conversation_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
 SELECT public.can_access_messaging()
   AND NOT EXISTS(SELECT 1 FROM public.conversation_members m WHERE m.conversation_id=p_conversation_id)
   AND NOT EXISTS(SELECT 1 FROM public.messages message WHERE message.conversation_id=p_conversation_id);
$$;
REVOKE ALL ON FUNCTION private.messaging_conversation_empty(uuid) FROM PUBLIC,anon;
-- RLS references the stored function OID. The private schema is not an API schema.
GRANT EXECUTE ON FUNCTION private.messaging_conversation_empty(uuid) TO authenticated;
ALTER POLICY conversations_member_select ON public.conversations
 USING(public.is_conversation_member(id)
   OR (created_by=(SELECT auth.uid()) AND private.messaging_conversation_empty(id)));

-- Intersect existing membership RLS; never replace it with role-wide access.
DO $boundary$
DECLARE target text;
BEGIN
 FOREACH target IN ARRAY ARRAY['conversations','conversation_members','messages','message_reactions'] LOOP
   EXECUTE format('CREATE POLICY %I ON public.%I AS RESTRICTIVE FOR ALL TO authenticated USING ((SELECT public.can_access_messaging())) WITH CHECK ((SELECT public.can_access_messaging()))',target||'_messaging_boundary',target);
 END LOOP;
END;
$boundary$;

CREATE OR REPLACE FUNCTION public.can_access_storage_conversation(p_conversation_id text)
RETURNS boolean LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path='' AS $$
BEGIN
 IF NOT public.can_access_messaging() OR p_conversation_id IS NULL OR p_conversation_id !~*
   '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' THEN
   RETURN false;
 END IF;
 RETURN public.is_conversation_member(p_conversation_id::uuid);
END;
$$;
REVOKE ALL ON FUNCTION public.can_access_storage_conversation(text) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.can_access_storage_conversation(text) TO authenticated;

-- Postgres Changes uses wal2json, which emits monthly message leaf identities.
-- Publish an authorized conversation change in the same transaction instead;
-- clients invalidate protected history and never trust event bodies as messages.
CREATE OR REPLACE FUNCTION public.refresh_conversation_message_preview()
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
DROP TRIGGER IF EXISTS conversation_message_preview ON public.messages;
CREATE TRIGGER conversation_message_preview
AFTER INSERT OR UPDATE OF content,deleted_at OR DELETE ON public.messages
FOR EACH ROW EXECUTE FUNCTION public.refresh_conversation_message_preview();

-- Message previews and read cutoffs come from persisted messages, not client clocks.
REVOKE UPDATE(last_message,last_message_at,updated_at) ON public.conversations FROM authenticated;
REVOKE UPDATE(last_read_at) ON public.conversation_members FROM authenticated;

CREATE OR REPLACE FUNCTION public.mark_conversation_read(
  p_conversation_id uuid, p_message_id uuid, p_message_created_at timestamptz
)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER
SET search_path = pg_catalog, public, auth AS $$
DECLARE seen_time timestamptz;
BEGIN
  IF NOT public.can_access_messaging()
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

-- Preserve older clients' clock-based acknowledgement request, but store only
-- actual persisted message cutoffs. New clients use the precise message RPC.
CREATE OR REPLACE FUNCTION private.clamp_legacy_message_read()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path='' AS $$
DECLARE requested_time timestamptz; prior_time timestamptz;
BEGIN
 IF current_setting('role',true)<>'authenticated' THEN RETURN NEW; END IF;
 IF NOT public.can_access_messaging() OR NEW.user_id<>(SELECT auth.uid())
   OR NOT public.is_conversation_member(NEW.conversation_id) THEN
   RAISE EXCEPTION 'Conversation acknowledgement not authorized' USING ERRCODE='42501';
 END IF;
 SELECT max(message.created_at) INTO requested_time FROM public.messages message
 WHERE message.conversation_id=NEW.conversation_id AND message.deleted_at IS NULL
   AND message.created_at<=NEW.last_read_at;
 SELECT max(message.created_at) INTO prior_time FROM public.messages message
 WHERE message.conversation_id=OLD.conversation_id AND message.deleted_at IS NULL
   AND message.created_at<=OLD.last_read_at;
 NEW.last_read_at:=coalesce(greatest(prior_time,requested_time),OLD.last_read_at);
 RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.clamp_legacy_message_read() FROM PUBLIC,anon,authenticated;
CREATE TRIGGER conversation_member_read_cutoff BEFORE UPDATE OF last_read_at
 ON public.conversation_members FOR EACH ROW EXECUTE FUNCTION private.clamp_legacy_message_read();
GRANT UPDATE(last_read_at) ON public.conversation_members TO authenticated;

NOTIFY pgrst,'reload schema';
