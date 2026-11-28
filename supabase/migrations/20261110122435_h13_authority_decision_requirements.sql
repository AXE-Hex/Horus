-- Immutable source requirements only; no reviewer designation or authority.
-- Regenerate with generate_authority_requirements.py <migration> --check.
SET LOCAL standard_conforming_strings = on;
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.catalog_imports
    WHERE source_path = 'docs/registers/AUTHORITY_DECISION_REGISTER.csv' AND sha256 = 'bd8d9b3275aeabfc3a14bf9e72be619e96e1856f5b937b1e140ded1bffc3e3e1'
  ) THEN
    RAISE EXCEPTION 'Authority requirements do not match the imported source revision';
  END IF;
END;
$$;
CREATE TABLE academic_authz.authority_decision_requirements (
  decision_code text PRIMARY KEY CHECK (decision_code ~ '^DEC-[0-9]{3}$'),
  subject text NOT NULL CHECK (length(btrim(subject)) > 0),
  required_evidence text NOT NULL CHECK (length(btrim(required_evidence)) > 0),
  proposed_safe_contract text NOT NULL,
  default_until_verified text NOT NULL,
  suggested_review_office text NOT NULL,
  evidence_link text NOT NULL DEFAULT '' CHECK (evidence_link = ''),
  source_status text NOT NULL DEFAULT 'OPEN_REQUIRES_EXTERNAL_VERIFICATION'
    CHECK (source_status = 'OPEN_REQUIRES_EXTERNAL_VERIFICATION'),
  source_path text NOT NULL REFERENCES academic_authz.catalog_imports(source_path)
);
CREATE INDEX authority_decision_requirement_source_idx
 ON academic_authz.authority_decision_requirements(source_path);
INSERT INTO academic_authz.authority_decision_requirements (decision_code, subject, required_evidence, proposed_safe_contract, default_until_verified, suggested_review_office, source_path) VALUES
  ('DEC-001', 'Academic authority bootstrap', 'University verified competent authority', 'No appointment auto-issues grants', 'DENY high-risk grants until signed authority record exists', 'Academic Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-002', 'Dean delegation pool', 'Faculty-specific approved authority registry', 'Grant only explicit delegable keys within verified faculty', 'DENY undefined keys or university scope', 'University Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-003', 'Department Head grants', 'Bounded prior authority from valid grant chain', 'No title inheritance', 'DENY in absence of delegation', 'Faculty Dean', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-004', 'Final-grade approval', 'Independent verified academic decision body', 'Entry, verify, approve, publish separated', 'BLOCK reserved final approval', 'Examination Administration', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-005', 'Council decisions', 'Valid membership, agenda, quorum and voting', 'Chair does not equal council', 'BLOCK without recorded quorum/vote', 'University Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-006', 'Question bank release', 'Named verified exam authority', 'No assignment implies secret bank access', 'DENY all unverified access', 'Examination Administration', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-007', 'Scholarships/refunds', 'Qualified finance authority + limits', 'Independence from own cases', 'DENY adjustment approvals', 'University Finance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-008', 'Cross-faculty staff', 'Separate verified assignments', 'Distinct faculty-scoped records', 'DENY cross-faculty leakage', 'Human Resources', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-009', 'Student self-service', 'Authenticated ownership and enrollment', 'No role title grants; membership predicate', 'DENY foreign records', 'Registrar', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-010', 'Announcement signing', 'Verified faculty publishing mandate', 'Content and audience approval tied to revisions', 'DENY official publishing', 'Faculty Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-011', 'Social post audience', 'Named membership, allowed publication scope', 'Separate from official announcement approval', 'DENY escalation of audience', 'Communications Office', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-012', 'Grant expiration', 'UTC server-time validity and grant ancestry', 'No open-ended grants by default', 'DENY when elapsed or parent inactive', 'Academic Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-013', 'Exceptional conflict overrides', 'Independent formal documented legal path', 'Hard conflicts cannot be delegated away', 'DENY without formal exception', 'Compliance / Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-014', 'Acting appointments', 'Documented competent authority', 'Predecessor access not transferred', 'BLOCK reserved cases pending substitute', 'University Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-015', 'Private drafts', 'Account-bound encrypted local storage', 'No plaintext SharedPreferences for sensitive data', 'DISABLE persistence if secure store unavailable', 'Product Privacy Owner', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-016', 'Draft retention', 'Per-domain consent/retention policy', 'Local sensitive drafts cleared on logout by default', 'DISCARD local sensitive drafts on logout', 'Product Privacy Owner', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-017', 'Technical administration boundary', 'Dedicated separate application', 'No platform/system/security administrator duties here', 'EXCLUDED', 'Product Owner', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-018', 'Unknown title / label', 'Verified institutional chart + official glossary', 'Can render proposed label but not activate appointment', 'DISABLED', 'Academic Governance', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-019', 'Risk P1/P2 provisional cases', 'Review resource classification and view scope', '126 original classifications need resolution', 'DISABLED until review', 'Data Owner', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-020', 'Client state management', 'Existing Riverpod with planned BLoC migration', 'One authoritative repository; no contradictory projections', 'PRESERVE current functioning until migrated', 'Engineering Lead', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'),
  ('DEC-021', 'Release and production migration', 'Explicit user/institution release sign-off', 'Local shadow mode; gradual controlled rollout', 'NO HOSTED CHANGES', 'Product Owner', 'docs/registers/AUTHORITY_DECISION_REGISTER.csv');
ALTER TABLE academic_authz.authority_decision_requirements ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_decision_requirements FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.authority_decision_requirements
 FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authority_decision_requirements_immutable
 BEFORE UPDATE OR DELETE ON academic_authz.authority_decision_requirements
 FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
COMMENT ON TABLE academic_authz.authority_decision_requirements IS
 'Immutable unresolved source definitions, not live request decisions or a task tracker. Suggested offices are unverified hints, not reviewer assignments. No authority, grants or permissions are activated.';
