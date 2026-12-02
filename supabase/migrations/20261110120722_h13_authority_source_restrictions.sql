-- H13-02: append-only source invalidation, not institutional approval or grants.
-- No source/restriction records are seeded; existing public authorization is intact.
CREATE TABLE academic_authz.authority_source_restrictions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_version_id uuid NOT NULL
    REFERENCES academic_authz.authority_source_versions(id) ON DELETE RESTRICT,
  restriction_kind text NOT NULL CHECK (restriction_kind IN ('suspended','revoked')),
  effective_at timestamptz NOT NULL,
  expires_at timestamptz,
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  decision_reference text NOT NULL CHECK (
    length(btrim(decision_reference)) BETWEEN 1 AND 1024
  ),
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  FOREIGN KEY (evidence_id, recorded_by)
    REFERENCES academic_authz.authority_evidence(id, submitted_by) ON DELETE RESTRICT,
  UNIQUE (source_version_id, decision_reference),
  CHECK (isfinite(effective_at) AND isfinite(recorded_at)),
  CHECK (
    (restriction_kind = 'revoked' AND expires_at IS NULL)
    OR
    (restriction_kind = 'suspended' AND expires_at IS NOT NULL
      AND isfinite(expires_at) AND expires_at > effective_at)
  )
);
CREATE INDEX authority_restriction_source_window_idx
  ON academic_authz.authority_source_restrictions(source_version_id, effective_at);
CREATE INDEX authority_restriction_evidence_owner_idx
  ON academic_authz.authority_source_restrictions(evidence_id, recorded_by);
CREATE INDEX authority_restriction_actor_idx
  ON academic_authz.authority_source_restrictions(recorded_by);
ALTER TABLE academic_authz.authority_source_restrictions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_source_restrictions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.authority_source_restrictions
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authority_source_restriction_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.authority_source_restrictions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

-- Necessary structural check only. A true result does not establish competent
-- authority, approved action/scope, an appointment, a valid grant or actor access.
-- Future trusted evaluation must independently verify all those predicates.
CREATE FUNCTION academic_authz.authority_source_snapshot_in_window(
  p_source_version_id uuid, p_at timestamptz
) RETURNS boolean
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1 FROM academic_authz.authority_source_versions s
    WHERE s.id = p_source_version_id
      AND p_at IS NOT NULL AND isfinite(p_at)
      AND s.review_status = 'verified'
      AND s.reviewed_at <= p_at AND s.recorded_at <= p_at
      AND s.valid_from <= p_at AND p_at < s.valid_until
      AND NOT EXISTS (
        SELECT 1 FROM academic_authz.authority_source_restrictions r
        WHERE r.source_version_id = s.id
          AND r.effective_at <= p_at
          AND (r.expires_at IS NULL OR p_at < r.expires_at)
      )
  );
$$;
REVOKE ALL ON FUNCTION academic_authz.authority_source_snapshot_in_window(uuid,timestamptz)
  FROM PUBLIC, anon, authenticated, service_role;
COMMENT ON TABLE academic_authz.authority_source_restrictions IS
  'Immutable decision evidence with no client grants. Revocation never expires; suspension has a finite window. Recording a decision does not prove the recorder has institutional competence.';
COMMENT ON FUNCTION academic_authz.authority_source_snapshot_in_window(uuid,timestamptz) IS
  'Private structural prerequisite only; never an actor authorization decision or proof of reviewer competence. No public RPC and no effective permission changes.';
