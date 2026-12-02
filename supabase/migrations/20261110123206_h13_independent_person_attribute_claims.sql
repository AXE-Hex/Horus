-- H13-03: private evidence claims, not verified HR state or role assignments.
-- Legacy role labels are deliberately not backfilled into personal attributes.
CREATE TABLE academic_authz.person_rank_claims (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  subject_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  rank_code text NOT NULL REFERENCES academic_authz.academic_rank_candidates(code),
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  claimed_from timestamptz,
  claimed_until timestamptz,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  verification_status text NOT NULL DEFAULT 'UNVERIFIED'
    CHECK (verification_status = 'UNVERIFIED'),
  FOREIGN KEY (evidence_id,recorded_by)
    REFERENCES academic_authz.authority_evidence(id,submitted_by) ON DELETE RESTRICT,
  CHECK (isfinite(recorded_at)),
  CHECK (
    (claimed_from IS NULL AND claimed_until IS NULL)
    OR
    (claimed_from IS NOT NULL AND isfinite(claimed_from)
      AND (claimed_until IS NULL OR
        (isfinite(claimed_until) AND claimed_until > claimed_from)))
  )
);
CREATE INDEX person_rank_claim_subject_idx
  ON academic_authz.person_rank_claims(subject_user_id,recorded_at);
CREATE INDEX person_rank_claim_rank_idx ON academic_authz.person_rank_claims(rank_code);
CREATE INDEX person_rank_claim_evidence_idx
  ON academic_authz.person_rank_claims(evidence_id,recorded_by);
CREATE INDEX person_rank_claim_recorder_idx ON academic_authz.person_rank_claims(recorded_by);

CREATE TABLE academic_authz.person_employment_claims (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  subject_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  employment_code text NOT NULL CHECK (
    employment_code IN ('active','emeritus','visiting','seconded','suspended','ended')
  ),
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  claimed_from timestamptz,
  claimed_until timestamptz,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  verification_status text NOT NULL DEFAULT 'UNVERIFIED'
    CHECK (verification_status = 'UNVERIFIED'),
  FOREIGN KEY (evidence_id,recorded_by)
    REFERENCES academic_authz.authority_evidence(id,submitted_by) ON DELETE RESTRICT,
  CHECK (isfinite(recorded_at)),
  CHECK (
    (claimed_from IS NULL AND claimed_until IS NULL)
    OR
    (claimed_from IS NOT NULL AND isfinite(claimed_from)
      AND (claimed_until IS NULL OR
        (isfinite(claimed_until) AND claimed_until > claimed_from)))
  )
);
CREATE INDEX person_employment_claim_subject_idx
  ON academic_authz.person_employment_claims(subject_user_id,recorded_at);
CREATE INDEX person_employment_claim_evidence_idx
  ON academic_authz.person_employment_claims(evidence_id,recorded_by);
CREATE INDEX person_employment_claim_recorder_idx
  ON academic_authz.person_employment_claims(recorded_by);
ALTER TABLE academic_authz.person_rank_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.person_rank_claims FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.person_employment_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.person_employment_claims FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.person_rank_claims,academic_authz.person_employment_claims
  FROM PUBLIC,anon,authenticated,service_role;
CREATE TRIGGER person_rank_claim_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.person_rank_claims
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER person_employment_claim_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.person_employment_claims
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
COMMENT ON TABLE academic_authz.person_rank_claims IS
 'Immutable unverified claims only, not current rank, appointments or permissions. Multiple evidence submissions are not multiple active entitlements. No legacy-title backfill.';
COMMENT ON TABLE academic_authz.person_employment_claims IS
 'Employment evidence independent of rank and office. All claims remain unverified; active is a claimed employment descriptor, never account activation or a grant.';
