-- College messaging reuses existing effective grants and trusted profile scope.
-- Existing conversation reads, history and authorized memberships are unchanged.
CREATE FUNCTION public.can_message_college_member(p_peer_id uuid)
RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth AS $$
  SELECT public.is_active_university_member()
    AND public.has_permission('forums.access')
    AND EXISTS (
      SELECT 1 FROM public.profiles actor JOIN public.profiles peer
        ON peer.id = p_peer_id AND peer.college_id = actor.college_id
      WHERE actor.id = (SELECT auth.uid()) AND actor.college_id IS NOT NULL
        AND peer.is_active AND NOT peer.is_banned AND peer.deleted_at IS NULL
        AND private.has_permission_for_user(peer.id, 'forums.access')
    );
$$;
REVOKE ALL ON FUNCTION public.can_message_college_member(uuid) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.can_message_college_member(uuid) TO authenticated;

CREATE FUNCTION public.open_college_direct_conversation(p_peer_id uuid)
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

-- Do not let direct PostgREST membership writes bypass the college boundary.
-- Already-authorized cross-college conversations retain read/send access.
ALTER POLICY conversation_members_insert_creator ON public.conversation_members
  WITH CHECK (public.is_conversation_creator(conversation_id)
    AND public.can_message_college_member(user_id));

CREATE FUNCTION public.search_college_message_people(
  p_query text DEFAULT '', p_department_id uuid DEFAULT NULL,
  p_role text DEFAULT NULL, p_offset integer DEFAULT 0, p_limit integer DEFAULT 30
)
RETURNS TABLE(id uuid,full_name text,full_name_ar text,avatar_url text,
  college_id uuid,department_id uuid,created_at timestamptz,role_codes text[])
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public, auth AS $$
DECLARE actor_college uuid;
BEGIN
  IF NOT public.is_active_university_member() OR NOT public.has_permission('forums.access') THEN
    RAISE EXCEPTION 'College directory not authorized' USING ERRCODE='42501';
  END IF;
  IF p_offset IS NULL OR p_offset < 0 OR p_limit IS NULL OR p_limit < 1 OR p_limit > 100
    OR length(coalesce(p_query,'')) > 120 THEN
    RAISE EXCEPTION 'Invalid directory page' USING ERRCODE='22023';
  END IF;
  SELECT p.college_id INTO actor_college FROM public.profiles p WHERE p.id=(SELECT auth.uid());
  IF actor_college IS NULL THEN
    RAISE EXCEPTION 'College affiliation required' USING ERRCODE='42501';
  END IF;
  RETURN QUERY SELECT d.id,d.full_name::text,d.full_name_ar::text,d.avatar_url::text,
    d.college_id,d.department_id,d.created_at,d.role_codes
  FROM public.profile_directory d
  WHERE d.college_id=actor_college AND d.id<>(SELECT auth.uid())
    AND public.can_message_college_member(d.id)
    AND (p_department_id IS NULL OR d.department_id=p_department_id)
    AND (p_role IS NULL OR p_role=ANY(d.role_codes))
    AND (btrim(coalesce(p_query,''))='' OR d.full_name ILIKE '%'||btrim(p_query)||'%'
      OR d.full_name_ar ILIKE '%'||btrim(p_query)||'%')
  ORDER BY d.full_name,d.id OFFSET p_offset LIMIT p_limit;
END;
$$;
REVOKE ALL ON FUNCTION public.search_college_message_people(text,uuid,text,integer,integer) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.search_college_message_people(text,uuid,text,integer,integer) TO authenticated;
