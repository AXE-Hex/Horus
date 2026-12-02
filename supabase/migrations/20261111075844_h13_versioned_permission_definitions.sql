-- Immutable exact-scope proposals. An approved policy will require a separate
-- publication decision and environment activation. Drafts cannot grant access.
CREATE TABLE academic_authz.permission_definition_revisions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  permission_key text NOT NULL REFERENCES academic_authz.permission_catalog(permission_key) ON DELETE RESTRICT,
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  resource_type text NOT NULL CHECK (resource_type IN ('college','department','course','course_section','course_sub_section')),
  resource_id uuid NOT NULL,
  revision integer NOT NULL CHECK (revision > 0),
  previous_revision integer GENERATED ALWAYS AS (nullif(revision - 1,0)) STORED,
  data_class text NOT NULL CHECK (length(btrim(data_class)) BETWEEN 1 AND 120),
  risk_level text NOT NULL CHECK (risk_level IN ('P1','P2','P3','P4','P5')),
  policy_notes text NOT NULL CHECK (length(btrim(policy_notes)) BETWEEN 1 AND 4000),
  source_version_id uuid,
  decision_code text REFERENCES academic_authz.authority_decision_requirements(decision_code) ON DELETE RESTRICT,
  author_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  operation_id uuid NOT NULL,
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp() CHECK (isfinite(recorded_at)),
  activation text NOT NULL DEFAULT 'disabled' CHECK (activation = 'disabled'),
  CHECK ((source_version_id IS NULL) = (decision_code IS NULL)),
  FOREIGN KEY (source_version_id,college_id)
    REFERENCES academic_authz.authority_source_versions(id,college_id) ON DELETE RESTRICT,
  UNIQUE (permission_key,college_id,resource_type,resource_id,revision),
  FOREIGN KEY (permission_key,college_id,resource_type,resource_id,previous_revision)
    REFERENCES academic_authz.permission_definition_revisions(permission_key,college_id,resource_type,resource_id,revision)
    ON DELETE RESTRICT,
  UNIQUE (author_user_id,operation_id)
);
CREATE INDEX permission_revision_college_idx ON academic_authz.permission_definition_revisions(college_id);
CREATE INDEX permission_revision_source_idx ON academic_authz.permission_definition_revisions(source_version_id,college_id);
CREATE INDEX permission_revision_decision_idx ON academic_authz.permission_definition_revisions(decision_code);
ALTER TABLE academic_authz.permission_definition_revisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_definition_revisions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.permission_definition_revisions
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER permission_revision_immutable BEFORE UPDATE OR DELETE
  ON academic_authz.permission_definition_revisions FOR EACH ROW
  EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

CREATE FUNCTION academic_authz.record_permission_definition_revision(
  p_permission_key text, p_resource_type text, p_resource_id uuid,
  p_expected_revision integer, p_data_class text, p_risk_level text, p_policy_notes text,
  p_operation_id uuid, p_source_version_id uuid DEFAULT NULL, p_decision_code text DEFAULT NULL
) RETURNS uuid LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_college uuid;
  v_existing academic_authz.permission_definition_revisions;
  v_id uuid;
BEGIN
  IF p_expected_revision IS NULL OR p_expected_revision NOT BETWEEN 0 AND 2147483646
    OR p_operation_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='PERMISSION_REVISION_INVALID';
  END IF;
  SELECT a.college_id INTO v_college
  FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type,p_resource_id) a
  JOIN public.profiles actor ON actor.id=v_actor AND actor.college_id=a.college_id;
  IF NOT FOUND OR NOT EXISTS (
    SELECT 1 FROM academic_authz.permission_catalog WHERE permission_key=p_permission_key
  ) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='PERMISSION_REVISION_UNAVAILABLE';
  END IF;
  -- The previous revision FK enforces continuity within the exact scope.
  -- A unique revision serializes competing writes without updating history.
  INSERT INTO academic_authz.permission_definition_revisions(
    permission_key,college_id,resource_type,resource_id,revision,data_class,risk_level,
    policy_notes,source_version_id,decision_code,author_user_id,operation_id
  ) VALUES (
    p_permission_key,v_college,p_resource_type,p_resource_id,p_expected_revision+1,p_data_class,p_risk_level,
    p_policy_notes,p_source_version_id,p_decision_code,v_actor,p_operation_id
  ) ON CONFLICT DO NOTHING RETURNING id INTO v_id;
  IF v_id IS NOT NULL THEN RETURN v_id; END IF;
  SELECT * INTO v_existing FROM academic_authz.permission_definition_revisions
    WHERE author_user_id=v_actor AND operation_id=p_operation_id;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='PERMISSION_REVISION_CONFLICT';
  END IF;
  IF (v_existing.permission_key,v_existing.college_id,v_existing.resource_type,v_existing.resource_id,
      v_existing.revision,v_existing.data_class,v_existing.risk_level,v_existing.policy_notes,
      v_existing.source_version_id,v_existing.decision_code)
    IS DISTINCT FROM (p_permission_key,v_college,p_resource_type,p_resource_id,
      p_expected_revision+1,p_data_class,p_risk_level,p_policy_notes,p_source_version_id,p_decision_code) THEN
    RAISE EXCEPTION USING ERRCODE='23505', MESSAGE='PERMISSION_REVISION_RETRY_CONFLICT';
  END IF;
  RETURN v_existing.id;
END;
$$;

CREATE FUNCTION academic_authz.permission_definition_review_state(p_revision_id uuid)
RETURNS text LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  SELECT coalesce((
    SELECT CASE
      WHEN NOT EXISTS (
        SELECT 1 FROM academic_authz.resolve_academic_resource_ancestry(r.resource_type,r.resource_id) a
        WHERE a.college_id=r.college_id
      ) THEN 'unavailable'
      WHEN EXISTS (
        SELECT 1 FROM academic_authz.permission_definition_revisions later
        WHERE (later.permission_key,later.college_id,later.resource_type,later.resource_id)
          =(r.permission_key,r.college_id,r.resource_type,r.resource_id)
          AND later.revision>r.revision
      ) THEN 'superseded'
      WHEN academic_authz.has_current_source_review(r.source_version_id,r.decision_code,r.college_id)
        AND EXISTS (
          SELECT 1 FROM academic_authz.independent_source_reviews review
          WHERE review.source_version_id=r.source_version_id AND review.decision_code=r.decision_code
            AND review.reviewer_user_id<>r.author_user_id
        ) THEN 'source_reviewed'
      ELSE 'draft'
    END
    FROM academic_authz.permission_definition_revisions r WHERE r.id=p_revision_id
  ),'unavailable');
$$;
REVOKE ALL ON FUNCTION academic_authz.record_permission_definition_revision(text,text,uuid,integer,text,text,text,uuid,uuid,text),
  academic_authz.permission_definition_review_state(uuid)
  FROM PUBLIC, anon, authenticated, service_role;
COMMENT ON FUNCTION academic_authz.permission_definition_review_state(uuid) IS
  'Current draft provenance state. Source review never approves a permission revision or activates it.';
