-- H13-02: protected provenance records only, not an authorization bootstrap.
-- No legacy permissions, role mappings, public RPCs, Storage or Realtime changes.
-- Sources cover one actual college each; broader authority needs separate,
-- reviewed scope contracts. No source rows or institutional approvals are seeded.
CREATE SCHEMA academic_authz;
REVOKE ALL ON SCHEMA academic_authz FROM PUBLIC, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA academic_authz
  REVOKE ALL ON TABLES FROM PUBLIC, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA academic_authz
  REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC, anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA academic_authz
  REVOKE ALL ON SEQUENCES FROM PUBLIC, anon, authenticated, service_role;

CREATE TABLE academic_authz.authority_evidence (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  -- Opaque reference to separately protected evidence, never a public media URL.
  -- This reference and its hash are provenance, not evidence-read permission.
  evidence_reference text NOT NULL CHECK (
    length(btrim(evidence_reference)) BETWEEN 1 AND 1024
  ),
  document_sha256 text NOT NULL CHECK (document_sha256 ~ '^[0-9a-f]{64}$'),
  submitted_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  UNIQUE (id, submitted_by)
);
CREATE INDEX authority_evidence_submitter_idx
  ON academic_authz.authority_evidence (submitted_by);
ALTER TABLE academic_authz.authority_evidence ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_evidence FORCE ROW LEVEL SECURITY;

CREATE TABLE academic_authz.authority_source_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id uuid NOT NULL,
  revision integer NOT NULL CHECK (revision > 0),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  issuer_body text NOT NULL CHECK (length(btrim(issuer_body)) BETWEEN 1 AND 200),
  evidence_id uuid NOT NULL,
  submitted_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  review_status text NOT NULL DEFAULT 'proposed' CHECK (
    review_status IN ('proposed', 'under_review', 'verified', 'rejected')
  ),
  reviewed_by uuid REFERENCES auth.users(id) ON DELETE RESTRICT,
  reviewed_at timestamptz,
  decision_reference text,
  valid_from timestamptz NOT NULL,
  valid_until timestamptz NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  FOREIGN KEY (evidence_id, submitted_by)
    REFERENCES academic_authz.authority_evidence (id, submitted_by) ON DELETE RESTRICT,
  UNIQUE (source_id, revision),
  CHECK (isfinite(valid_from) AND isfinite(valid_until) AND valid_until > valid_from),
  CHECK (reviewed_by IS NULL OR reviewed_by <> submitted_by),
  CHECK (
    (review_status IN ('proposed', 'under_review') AND reviewed_by IS NULL
      AND reviewed_at IS NULL AND decision_reference IS NULL)
    OR
    (review_status IN ('verified', 'rejected') AND reviewed_by IS NOT NULL
      AND reviewed_at IS NOT NULL AND isfinite(reviewed_at)
      AND decision_reference IS NOT NULL
      AND length(btrim(decision_reference)) BETWEEN 1 AND 1024)
  )
);
CREATE INDEX authority_source_college_idx
  ON academic_authz.authority_source_versions (college_id, valid_until);
CREATE INDEX authority_source_evidence_idx
  ON academic_authz.authority_source_versions (evidence_id, submitted_by);
CREATE INDEX authority_source_submitter_idx
  ON academic_authz.authority_source_versions (submitted_by);
CREATE INDEX authority_source_reviewer_idx
  ON academic_authz.authority_source_versions (reviewed_by);
ALTER TABLE academic_authz.authority_source_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_source_versions FORCE ROW LEVEL SECURITY;

-- Evidence and review snapshots are append-only. Later controlled workflows
-- must create a new revision and record revocation separately, never rewrite
-- which document or independent reviewer supported a historical decision.
CREATE FUNCTION academic_authz.reject_provenance_mutation()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  RAISE EXCEPTION USING ERRCODE = '42501',
    MESSAGE = 'Authority provenance is immutable; record a new decision.';
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.reject_provenance_mutation()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authority_evidence_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.authority_evidence
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER authority_source_version_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.authority_source_versions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
REVOKE ALL ON ALL TABLES IN SCHEMA academic_authz
  FROM PUBLIC, anon, authenticated, service_role;

COMMENT ON SCHEMA academic_authz IS
  'Private H13 academic provenance. Not exposed in the Data API. No title-derived grants.';
COMMENT ON TABLE academic_authz.authority_source_versions IS
  'Immutable source-review snapshots, not effective grants. Verified reviewer competence, policy activation, revocation and issuance require later protected workflows.';
