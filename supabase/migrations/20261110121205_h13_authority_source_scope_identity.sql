-- H13-02: keep a source's actual college stable across immutable revisions.
-- This identity is provenance, never appointment or operating authority.
CREATE TABLE academic_authz.authority_source_identities (
  source_id uuid PRIMARY KEY,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp(),
  UNIQUE (source_id, college_id)
);
CREATE INDEX authority_source_identity_college_idx
  ON academic_authz.authority_source_identities(college_id);
ALTER TABLE academic_authz.authority_source_identities ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.authority_source_identities FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.authority_source_identities
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authority_source_identity_immutable
  BEFORE UPDATE OR DELETE ON academic_authz.authority_source_identities
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

-- If existing revisions disagree, the primary key aborts this migration rather
-- than choosing a college, rewriting evidence or silently widening its scope.
INSERT INTO academic_authz.authority_source_identities(source_id,college_id)
  SELECT DISTINCT source_id,college_id
  FROM academic_authz.authority_source_versions;
ALTER TABLE academic_authz.authority_source_versions
  ADD CONSTRAINT authority_source_revision_identity_fk
  FOREIGN KEY (source_id,college_id)
  REFERENCES academic_authz.authority_source_identities(source_id,college_id)
  ON DELETE RESTRICT;
CREATE INDEX authority_source_revision_identity_idx
  ON academic_authz.authority_source_versions(source_id,college_id);

CREATE FUNCTION academic_authz.record_source_identity()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
AS $$
BEGIN
  -- The unique source key serializes concurrent first revisions. A different
  -- college cannot replace the winner; the composite FK rejects that revision.
  INSERT INTO academic_authz.authority_source_identities(source_id,college_id)
    VALUES (NEW.source_id,NEW.college_id)
    ON CONFLICT (source_id) DO NOTHING;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.record_source_identity()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER authority_source_revision_identity
  BEFORE INSERT ON academic_authz.authority_source_versions
  FOR EACH ROW EXECUTE FUNCTION academic_authz.record_source_identity();
COMMENT ON TABLE academic_authz.authority_source_identities IS
  'One actual college per private source identity. A new scope needs a distinct source and independent review; identities grant no privilege.';
