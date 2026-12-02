-- A read projection for the existing same-domain relationship command.
-- Role definitions and relationships do not confer academic authority.
CREATE FUNCTION public.list_authorization_role_parent_options(
  p_child_role_id uuid, p_after_code text DEFAULT NULL, p_limit integer DEFAULT 25
)
RETURNS TABLE (
  role_id uuid, role_code text, is_active boolean,
  is_inherited boolean, change_allowed boolean
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor uuid := academic_authz.require_live_request_actor();
  child_domain text;
  may_add boolean;
  may_remove boolean;
BEGIN
  IF NOT (SELECT allowed FROM academic_authz.evaluate_authorization(
    actor, 'platform.roles.read_catalog')) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTHORIZATION_ROLE_UNAVAILABLE';
  END IF;

  IF p_limit IS NULL OR p_limit NOT BETWEEN 1 AND 50
    OR (p_after_code IS NOT NULL AND p_after_code !~ '^[a-z][a-z0-9_]{1,62}$') THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_ROLE_FILTER_INVALID';
  END IF;

  SELECT definition.domain_code INTO child_domain
  FROM academic_authz.role_definitions definition
  WHERE definition.id = p_child_role_id AND definition.code <> 'system_owner';
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'AUTHORIZATION_ROLE_BOUNDARY';
  END IF;

  SELECT allowed INTO may_add
    FROM academic_authz.evaluate_authorization(actor, 'platform.roles.inherit');
  SELECT allowed INTO may_remove
    FROM academic_authz.evaluate_authorization(actor, 'platform.roles.remove_inheritance');

  RETURN QUERY SELECT definition.id, definition.code, definition.is_active,
    edge.parent_role_id IS NOT NULL,
    CASE WHEN edge.parent_role_id IS NULL THEN may_add ELSE may_remove END
  FROM academic_authz.role_definitions definition
  LEFT JOIN academic_authz.role_inheritance edge ON edge.child_role_id = p_child_role_id
    AND edge.parent_role_id = definition.id
  WHERE definition.domain_code = child_domain AND definition.id <> p_child_role_id
    AND definition.code <> 'system_owner' AND (p_after_code IS NULL OR definition.code > p_after_code)
  ORDER BY definition.code LIMIT p_limit;
END;
$$;

REVOKE ALL ON FUNCTION public.list_authorization_role_parent_options(uuid,text,integer)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_authorization_role_parent_options(uuid,text,integer)
  TO authenticated;
