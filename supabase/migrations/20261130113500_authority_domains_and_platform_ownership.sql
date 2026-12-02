-- Extend the private authorization schema without copying legacy role grants or
-- activating academic decisions. Provisioning an owner is a separate operation.
CREATE TABLE academic_authz.authority_domains (
  code text PRIMARY KEY CHECK (code IN ('platform', 'technical', 'academic'))
);

INSERT INTO academic_authz.authority_domains (code)
VALUES ('platform'), ('technical'), ('academic');

CREATE TABLE academic_authz.role_definitions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  domain_code text NOT NULL REFERENCES academic_authz.authority_domains(code) ON DELETE RESTRICT,
  code text NOT NULL CHECK (code ~ '^[a-z][a-z0-9_]{1,62}$'),
  is_active boolean NOT NULL DEFAULT false,
  UNIQUE (domain_code, code),
  CHECK (code <> 'system_owner' OR (domain_code = 'platform' AND is_active))
);

INSERT INTO academic_authz.role_definitions(domain_code, code, is_active)
VALUES ('platform', 'system_owner', true);

CREATE TABLE academic_authz.platform_ownership (
  singleton boolean PRIMARY KEY DEFAULT true CHECK (singleton),
  owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  revision bigint NOT NULL CHECK (revision > 0)
);

CREATE TABLE academic_authz.platform_ownership_events (
  revision bigint PRIMARY KEY CHECK (revision > 0),
  event_kind text NOT NULL CHECK (event_kind = 'initialized'),
  owner_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  approval_reference uuid NOT NULL UNIQUE,
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TRIGGER platform_ownership_cannot_remove_last
  BEFORE DELETE OR TRUNCATE ON academic_authz.platform_ownership
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

CREATE TRIGGER platform_ownership_events_append_only
  BEFORE UPDATE OR DELETE OR TRUNCATE ON academic_authz.platform_ownership_events
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

ALTER TABLE academic_authz.authority_domains ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_domains FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.role_definitions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.role_definitions FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.platform_ownership_events FORCE ROW LEVEL SECURITY;

REVOKE ALL ON academic_authz.authority_domains, academic_authz.role_definitions,
  academic_authz.platform_ownership, academic_authz.platform_ownership_events
  FROM PUBLIC, anon, authenticated, service_role;

-- Database operator only. The approval reference is an opaque identifier for
-- the operator's verified provisioning record, not a client-supplied claim.
CREATE FUNCTION academic_authz.initialize_platform_owner(p_owner_id uuid, p_approval_reference uuid)
RETURNS bigint LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE existing academic_authz.platform_ownership%ROWTYPE;
BEGIN
  IF p_owner_id IS NULL OR p_approval_reference IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'PLATFORM_OWNER_DESIGNATION_REQUIRED';
  END IF;

  LOCK TABLE academic_authz.platform_ownership IN SHARE ROW EXCLUSIVE MODE;
  SELECT * INTO existing FROM academic_authz.platform_ownership WHERE singleton;
  IF FOUND THEN
    IF existing.owner_id = p_owner_id AND existing.revision = 1 AND EXISTS (
      SELECT 1 FROM academic_authz.platform_ownership_events event
      WHERE event.revision = 1 AND event.approval_reference = p_approval_reference
        AND event.owner_id = p_owner_id
    ) THEN
      RETURN existing.revision;
    END IF;
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'PLATFORM_OWNER_ALREADY_DESIGNATED';
  END IF;

  PERFORM 1 FROM auth.users account JOIN public.profiles profile ON profile.id = account.id
  WHERE account.id = p_owner_id AND account.deleted_at IS NULL
    AND (account.email_confirmed_at IS NOT NULL OR account.phone_confirmed_at IS NOT NULL)
    AND (account.banned_until IS NULL OR account.banned_until <= clock_timestamp())
    AND profile.is_active IS TRUE AND profile.is_banned IS FALSE AND profile.deleted_at IS NULL
  FOR SHARE OF account, profile;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'PLATFORM_OWNER_DESIGNATION_UNAVAILABLE';
  END IF;

  INSERT INTO academic_authz.platform_ownership(owner_id, revision) VALUES (p_owner_id, 1);
  INSERT INTO academic_authz.platform_ownership_events(revision, event_kind, owner_id, approval_reference)
    VALUES (1, 'initialized', p_owner_id, p_approval_reference);
  RETURN 1;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.initialize_platform_owner(uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

-- Only reveal the live caller's own designation. Ownership is not a grant to
-- cross academic or technical boundaries and this RPC has no mutation path.
CREATE FUNCTION public.get_my_platform_ownership()
RETURNS TABLE (role_code text, revision bigint)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = '' AS $$
  SELECT definition.code, ownership.revision
  FROM academic_authz.platform_ownership ownership
  JOIN academic_authz.role_definitions definition
    ON definition.domain_code = 'platform' AND definition.code = 'system_owner' AND definition.is_active
  WHERE ownership.owner_id = (SELECT academic_authz.require_live_request_actor())
$$;

REVOKE ALL ON FUNCTION public.get_my_platform_ownership() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.get_my_platform_ownership() TO authenticated;

COMMENT ON TABLE academic_authz.role_definitions IS
  'Dynamic role definitions by authority domain. Definitions do not confer access.';
COMMENT ON TABLE academic_authz.platform_ownership IS
  'Single explicit platform designation. Carries no intrinsic academic or technical privileges.';
