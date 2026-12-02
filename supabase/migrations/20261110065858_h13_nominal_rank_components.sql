-- H13-03: normalize proposed rank labels without creating security roles.
-- Ordinary rank labels do NOT prove active employment, appointment or eligibility.
-- All rows remain candidates; no user ranks, assignments or grants are backfilled.
CREATE TABLE academic_authz.academic_rank_candidates (
  code text PRIMARY KEY CHECK (code IN (
    'professor','associate_professor','lecturer','assistant_lecturer','demonstrator'
  )),
  base_title_code text NOT NULL UNIQUE REFERENCES academic_authz.title_catalog(code),
  approval_status text NOT NULL DEFAULT 'PROPOSED_UNAPPROVED'
    CHECK (approval_status = 'PROPOSED_UNAPPROVED')
);
CREATE TABLE academic_authz.title_rank_components (
  title_code text PRIMARY KEY REFERENCES academic_authz.title_catalog(code),
  rank_code text NOT NULL REFERENCES academic_authz.academic_rank_candidates(code),
  employment_qualifier_candidate text NOT NULL CHECK (
    employment_qualifier_candidate IN ('unspecified','emeritus')
  ),
  approval_status text NOT NULL DEFAULT 'PROPOSED_UNAPPROVED'
    CHECK (approval_status = 'PROPOSED_UNAPPROVED')
);
CREATE INDEX title_rank_component_rank_idx ON academic_authz.title_rank_components(rank_code);
CREATE TABLE academic_authz.rank_alias_candidates (
  alias_code text PRIMARY KEY CHECK (alias_code ~ '^[a-z][a-z_]{0,63}$'),
  rank_code text NOT NULL REFERENCES academic_authz.academic_rank_candidates(code),
  approval_status text NOT NULL DEFAULT 'PROPOSED_UNAPPROVED'
    CHECK (approval_status = 'PROPOSED_UNAPPROVED')
);
CREATE INDEX rank_alias_candidate_rank_idx ON academic_authz.rank_alias_candidates(rank_code);

INSERT INTO academic_authz.academic_rank_candidates(code,base_title_code) VALUES
 ('professor','AR01'),('associate_professor','AR02'),('lecturer','AR03'),
 ('assistant_lecturer','AR04'),('demonstrator','AR05');
INSERT INTO academic_authz.title_rank_components(title_code,rank_code,employment_qualifier_candidate) VALUES
 ('AR01','professor','unspecified'),('AR02','associate_professor','unspecified'),
 ('AR03','lecturer','unspecified'),('AR04','assistant_lecturer','unspecified'),
 ('AR05','demonstrator','unspecified'),('AR06','professor','emeritus'),
 ('AR07','associate_professor','emeritus'),('AR08','lecturer','emeritus');
INSERT INTO academic_authz.rank_alias_candidates(alias_code,rank_code) VALUES
 ('professor','professor'),('associate_professor','associate_professor'),
 ('lecturer','lecturer'),('assistant_lecturer','assistant_lecturer'),
 ('demonstrator','demonstrator'),('teaching_assistant','demonstrator');

ALTER TABLE academic_authz.academic_rank_candidates ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.academic_rank_candidates FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.title_rank_components ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.title_rank_components FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.rank_alias_candidates ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.rank_alias_candidates FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.academic_rank_candidates,
 academic_authz.title_rank_components,academic_authz.rank_alias_candidates
 FROM PUBLIC,anon,authenticated,service_role;
CREATE TRIGGER academic_rank_candidate_immutable
 BEFORE UPDATE OR DELETE ON academic_authz.academic_rank_candidates
 FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER title_rank_component_immutable
 BEFORE UPDATE OR DELETE ON academic_authz.title_rank_components
 FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
CREATE TRIGGER rank_alias_candidate_immutable
 BEFORE UPDATE OR DELETE ON academic_authz.rank_alias_candidates
 FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
COMMENT ON TABLE academic_authz.title_rank_components IS
 'Proposed label decomposition only. Rank, employment, office, assignment and permissions remain independent; these rows establish none of them for an individual.';
