-- Share canonical RBAC semantics without exposing arbitrary-user permission queries to clients.
CREATE FUNCTION private.has_permission_for_user(p_user_id uuid, p_permission_code text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM public.user_roles ur
    JOIN public.role_definitions rd ON rd.id = ur.role_id AND rd.is_active
    JOIN public.role_permissions rp ON rp.role_id = rd.id
    JOIN public.permissions p ON p.id = rp.permission_id
    JOIN public.profiles pr ON pr.id = ur.user_id
    WHERE ur.user_id = p_user_id
      AND ur.granted_at <= pg_catalog.now()
      AND (ur.expires_at IS NULL OR ur.expires_at > pg_catalog.now())
      AND rd.code = ANY (ARRAY(SELECT pg_catalog.unnest(pg_catalog.enum_range(NULL::public.user_role))::text))
      AND p.code = p_permission_code
      AND pr.is_active AND NOT pr.is_banned AND pr.deleted_at IS NULL
  );
$$;
REVOKE ALL ON FUNCTION private.has_permission_for_user(uuid,text) FROM PUBLIC, anon, authenticated;

CREATE OR REPLACE FUNCTION public.has_permission(p_permission_code text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT private.has_permission_for_user(auth.uid(), p_permission_code);
$$;

-- S2 checks designated Leads/TAs as well as the caller; both paths use the same RBAC predicate.
CREATE OR REPLACE FUNCTION private.s2_user_has_permission(p_user_id uuid, p_permission text)
RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT private.has_permission_for_user(p_user_id, p_permission);
$$;

CREATE OR REPLACE FUNCTION public.grant_s2_ta_component(p_context_id uuid, p_component_id uuid, p_ta_id uuid)
RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_grant_id uuid;
BEGIN
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  WHERE gc.id = p_context_id FOR UPDATE;
  IF NOT private.s2_is_grade_lead(p_context_id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized current Lead Professor may grant TA component access'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'TA grants may change only while grading is editable'
      USING ERRCODE = '55000';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM public.s2_grade_components c
    JOIN public.s2_grade_structures s ON s.id = c.structure_id AND s.is_current
    WHERE c.id = p_component_id AND c.context_id = p_context_id) THEN
    RAISE EXCEPTION 'component does not belong to the current grading structure'
      USING ERRCODE = '23503';
  END IF;
  IF NOT private.s2_is_assigned_ta(v_context.course_id, v_context.semester_id, p_ta_id) THEN
    RAISE EXCEPTION 'TA requires an active term-scoped teaching assignment'
      USING ERRCODE = '42501';
  END IF;
  INSERT INTO public.s2_ta_component_grants(context_id, component_id, ta_id, granted_by)
  VALUES (p_context_id, p_component_id, p_ta_id, v_actor)
  RETURNING id INTO v_grant_id;
  RETURN v_grant_id;
END;
$$;

CREATE OR REPLACE FUNCTION public.revoke_s2_ta_component(p_grant_id uuid)
RETURNS boolean
LANGUAGE plpgsql SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_actor uuid := auth.uid();
  v_context public.s2_grading_contexts%ROWTYPE;
  v_grant public.s2_ta_component_grants%ROWTYPE;
BEGIN
  -- Match set-grants lock order so two grant interfaces cannot invert context/grant locks.
  SELECT gc.* INTO STRICT v_context FROM public.s2_grading_contexts gc
  JOIN public.s2_ta_component_grants g ON g.context_id = gc.id
  WHERE g.id = p_grant_id FOR UPDATE OF gc;
  IF NOT private.s2_is_grade_lead(v_context.id, v_actor) THEN
    RAISE EXCEPTION 'only the authorized current Lead Professor may revoke TA component access'
      USING ERRCODE = '42501';
  END IF;
  IF v_context.workflow_state NOT IN ('DRAFT', 'RETURNED') THEN
    RAISE EXCEPTION 'TA component access is locked in the current workflow state'
      USING ERRCODE = '55000';
  END IF;
  SELECT g.* INTO STRICT v_grant FROM public.s2_ta_component_grants g
  WHERE g.id = p_grant_id FOR UPDATE;
  IF v_grant.revoked_at IS NOT NULL THEN RETURN false; END IF;
  UPDATE public.s2_ta_component_grants
  SET revoked_by = v_actor, revoked_at = pg_catalog.now()
  WHERE id = p_grant_id AND revoked_at IS NULL;
  RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.has_permission(text),
  public.grant_s2_ta_component(uuid,uuid,uuid), public.revoke_s2_ta_component(uuid)
FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.has_permission(text),
  public.grant_s2_ta_component(uuid,uuid,uuid), public.revoke_s2_ta_component(uuid)
TO authenticated;
REVOKE ALL ON FUNCTION private.s2_user_has_permission(uuid,text) FROM PUBLIC, anon, authenticated;
