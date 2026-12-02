-- The mutable status row and immutable revocation event commit together.
-- A row lock alone cannot refresh a repeatable-read transaction's snapshot.
CREATE TABLE academic_authz.source_reviewer_status (
  designation_id uuid PRIMARY KEY
    REFERENCES academic_authz.source_reviewer_designations(id) ON DELETE RESTRICT,
  revoked boolean NOT NULL DEFAULT false
);
INSERT INTO academic_authz.source_reviewer_status(designation_id, revoked)
SELECT d.id, r.designation_id IS NOT NULL
FROM academic_authz.source_reviewer_designations d
LEFT JOIN academic_authz.source_reviewer_revocations r ON r.designation_id = d.id;
ALTER TABLE academic_authz.source_reviewer_status ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.source_reviewer_status FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.source_reviewer_status
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION academic_authz.initialize_source_reviewer_status()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  INSERT INTO academic_authz.source_reviewer_status(designation_id) VALUES (NEW.id);
  RETURN NEW;
END;
$$;

CREATE FUNCTION academic_authz.apply_source_reviewer_revocation()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  UPDATE academic_authz.source_reviewer_status SET revoked = true
    WHERE designation_id = NEW.designation_id AND revoked IS FALSE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_REVOCATION_UNAVAILABLE';
  END IF;
  RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION academic_authz.reject_revoked_source_reviewer()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_session_end timestamptz;
BEGIN
  PERFORM 1 FROM academic_authz.source_reviewer_status
    WHERE designation_id = NEW.designation_id AND revoked IS FALSE
    FOR SHARE;
  IF NOT FOUND OR NEW.reviewer_user_id IS DISTINCT FROM v_actor THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_REVIEW_UNAVAILABLE';
  END IF;

  -- Serialize sensitive review writes against session deletion and account
  -- status changes, and check expiry after acquiring those locks.
  SELECT s.not_after INTO v_session_end
  FROM auth.sessions s
  JOIN auth.users u ON u.id = s.user_id
  JOIN public.profiles p ON p.id = u.id
  WHERE s.id = (auth.jwt()->>'session_id')::uuid AND s.user_id = v_actor
  FOR SHARE OF s, u, p;
  IF NOT FOUND OR (v_session_end IS NOT NULL AND v_session_end <= clock_timestamp())
    OR v_actor IS DISTINCT FROM academic_authz.require_live_request_actor() THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'SOURCE_REVIEW_UNAVAILABLE';
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER source_reviewer_designation_status
  AFTER INSERT ON academic_authz.source_reviewer_designations
  FOR EACH ROW EXECUTE FUNCTION academic_authz.initialize_source_reviewer_status();
CREATE TRIGGER source_reviewer_revocation_status
  AFTER INSERT ON academic_authz.source_reviewer_revocations
  FOR EACH ROW EXECUTE FUNCTION academic_authz.apply_source_reviewer_revocation();
REVOKE ALL ON FUNCTION academic_authz.initialize_source_reviewer_status(),
  academic_authz.apply_source_reviewer_revocation(), academic_authz.reject_revoked_source_reviewer()
  FROM PUBLIC, anon, authenticated, service_role;
