-- H13-03 evidence intake only. These are not verified appointments or teaching
-- relationships and are never inputs to the legacy permission projection.
-- University/program/case scopes remain unsupported until their real models
-- and institutional mandates are reconciled; do not substitute college scope.
ALTER TABLE academic_authz.authority_source_versions
  ADD CONSTRAINT authority_source_version_college_unique UNIQUE (id,college_id);

CREATE FUNCTION academic_authz.require_claim_source_window(
  p_source_version_id uuid,p_college_id uuid,
  p_claimed_from timestamptz,p_claimed_until timestamptz
) RETURNS void
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.authority_source_versions s
    WHERE s.id=p_source_version_id AND s.college_id=p_college_id
      AND p_claimed_from >= s.valid_from AND p_claimed_until <= s.valid_until
  ) THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='RELATIONSHIP_SOURCE_WINDOW_INVALID';
  END IF;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.require_claim_source_window(uuid,uuid,timestamptz,timestamptz)
  FROM PUBLIC,anon,authenticated,service_role;

CREATE TABLE academic_authz.office_appointment_claims (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  subject_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  title_code text NOT NULL,
  dimension_code text NOT NULL DEFAULT 'office_appointment'
    CHECK (dimension_code='office_appointment'),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  scope_type text NOT NULL,
  scope_id uuid NOT NULL,
  source_version_id uuid NOT NULL,
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  idempotency_key uuid NOT NULL,
  claimed_from timestamptz NOT NULL,
  claimed_until timestamptz NOT NULL,
  verification_status text NOT NULL DEFAULT 'UNVERIFIED'
    CHECK (verification_status='UNVERIFIED'),
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp() CHECK (isfinite(recorded_at)),
  FOREIGN KEY (title_code,dimension_code)
    REFERENCES academic_authz.nominal_title_dimensions(title_code,dimension_code) ON DELETE RESTRICT,
  FOREIGN KEY (source_version_id,college_id)
    REFERENCES academic_authz.authority_source_versions(id,college_id) ON DELETE RESTRICT,
  FOREIGN KEY (evidence_id,recorded_by)
    REFERENCES academic_authz.authority_evidence(id,submitted_by) ON DELETE RESTRICT,
  UNIQUE (recorded_by,idempotency_key),
  CHECK (isfinite(claimed_from) AND isfinite(claimed_until) AND claimed_until > claimed_from),
  CHECK (
    (title_code IN ('LD06','LD07','LD08','LD09') AND scope_type='college' AND scope_id=college_id)
    OR (title_code IN ('LD10','LD11') AND scope_type='department')
  )
);
CREATE INDEX office_claim_subject_idx ON academic_authz.office_appointment_claims(subject_user_id,claimed_until);
CREATE INDEX office_claim_title_idx ON academic_authz.office_appointment_claims(title_code,dimension_code);
CREATE INDEX office_claim_college_idx ON academic_authz.office_appointment_claims(college_id);
CREATE INDEX office_claim_source_idx ON academic_authz.office_appointment_claims(source_version_id,college_id);
CREATE INDEX office_claim_evidence_idx ON academic_authz.office_appointment_claims(evidence_id,recorded_by);
CREATE INDEX office_claim_scope_idx ON academic_authz.office_appointment_claims(scope_type,scope_id);

CREATE FUNCTION academic_authz.validate_office_appointment_claim()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.resolve_academic_resource_ancestry(NEW.scope_type,NEW.scope_id) a
    WHERE a.college_id=NEW.college_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='RELATIONSHIP_SCOPE_INVALID';
  END IF;
  PERFORM academic_authz.require_claim_source_window(
    NEW.source_version_id,NEW.college_id,NEW.claimed_from,NEW.claimed_until);
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.validate_office_appointment_claim()
  FROM PUBLIC,anon,authenticated,service_role;
CREATE TRIGGER office_claim_validate BEFORE INSERT ON academic_authz.office_appointment_claims
  FOR EACH ROW EXECUTE FUNCTION academic_authz.validate_office_appointment_claim();
CREATE TRIGGER office_claim_immutable BEFORE UPDATE OR DELETE ON academic_authz.office_appointment_claims
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
ALTER TABLE academic_authz.office_appointment_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.office_appointment_claims FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.office_appointment_claims FROM PUBLIC,anon,authenticated,service_role;

CREATE TABLE academic_authz.teaching_assignment_claims (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  subject_user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  title_code text NOT NULL,
  dimension_code text NOT NULL DEFAULT 'functional_assignment'
    CHECK (dimension_code='functional_assignment'),
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  course_id uuid NOT NULL REFERENCES public.courses(id) ON DELETE RESTRICT,
  course_section_id uuid REFERENCES public.course_sections(id) ON DELETE RESTRICT,
  course_sub_section_id uuid REFERENCES public.course_sub_sections(id) ON DELETE RESTRICT,
  semester_id uuid NOT NULL REFERENCES public.semesters(id) ON DELETE RESTRICT,
  source_version_id uuid NOT NULL,
  evidence_id uuid NOT NULL,
  recorded_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  idempotency_key uuid NOT NULL,
  claimed_from timestamptz NOT NULL,
  claimed_until timestamptz NOT NULL,
  verification_status text NOT NULL DEFAULT 'UNVERIFIED'
    CHECK (verification_status='UNVERIFIED'),
  recorded_at timestamptz NOT NULL DEFAULT statement_timestamp() CHECK (isfinite(recorded_at)),
  FOREIGN KEY (title_code,dimension_code)
    REFERENCES academic_authz.nominal_title_dimensions(title_code,dimension_code) ON DELETE RESTRICT,
  FOREIGN KEY (source_version_id,college_id)
    REFERENCES academic_authz.authority_source_versions(id,college_id) ON DELETE RESTRICT,
  FOREIGN KEY (evidence_id,recorded_by)
    REFERENCES academic_authz.authority_evidence(id,submitted_by) ON DELETE RESTRICT,
  UNIQUE (recorded_by,idempotency_key),
  CHECK (isfinite(claimed_from) AND isfinite(claimed_until) AND claimed_until > claimed_from),
  CHECK (course_sub_section_id IS NULL OR course_section_id IS NOT NULL),
  CHECK (
    (title_code IN ('AS02','AS03','AS04') AND course_section_id IS NULL AND course_sub_section_id IS NULL)
    OR (title_code IN ('AS05','AS06') AND course_section_id IS NOT NULL)
  )
);
CREATE INDEX teaching_claim_subject_idx ON academic_authz.teaching_assignment_claims(subject_user_id,claimed_until);
CREATE INDEX teaching_claim_title_idx ON academic_authz.teaching_assignment_claims(title_code,dimension_code);
CREATE INDEX teaching_claim_college_idx ON academic_authz.teaching_assignment_claims(college_id);
CREATE INDEX teaching_claim_course_idx ON academic_authz.teaching_assignment_claims(course_id);
CREATE INDEX teaching_claim_section_idx ON academic_authz.teaching_assignment_claims(course_section_id);
CREATE INDEX teaching_claim_subsection_idx ON academic_authz.teaching_assignment_claims(course_sub_section_id);
CREATE INDEX teaching_claim_semester_idx ON academic_authz.teaching_assignment_claims(semester_id);
CREATE INDEX teaching_claim_source_idx ON academic_authz.teaching_assignment_claims(source_version_id,college_id);
CREATE INDEX teaching_claim_evidence_idx ON academic_authz.teaching_assignment_claims(evidence_id,recorded_by);

CREATE FUNCTION academic_authz.validate_teaching_assignment_claim()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_resource_type text := CASE WHEN NEW.course_sub_section_id IS NOT NULL THEN 'course_sub_section'
    WHEN NEW.course_section_id IS NOT NULL THEN 'course_section' ELSE 'course' END;
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM academic_authz.resolve_academic_resource_ancestry(
      v_resource_type,coalesce(NEW.course_sub_section_id,NEW.course_section_id,NEW.course_id)) a
    JOIN public.courses c ON c.id=a.course_id
    JOIN public.semesters term ON term.id=c.semester_id AND term.is_active IS TRUE
    WHERE a.college_id=NEW.college_id AND a.course_id=NEW.course_id
      AND a.course_section_id IS NOT DISTINCT FROM NEW.course_section_id
      AND c.semester_id=NEW.semester_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='RELATIONSHIP_SCOPE_OR_TERM_INVALID';
  END IF;
  PERFORM academic_authz.require_claim_source_window(
    NEW.source_version_id,NEW.college_id,NEW.claimed_from,NEW.claimed_until);
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.validate_teaching_assignment_claim()
  FROM PUBLIC,anon,authenticated,service_role;
CREATE TRIGGER teaching_claim_validate BEFORE INSERT ON academic_authz.teaching_assignment_claims
  FOR EACH ROW EXECUTE FUNCTION academic_authz.validate_teaching_assignment_claim();
CREATE TRIGGER teaching_claim_immutable BEFORE UPDATE OR DELETE ON academic_authz.teaching_assignment_claims
  FOR EACH ROW EXECUTE FUNCTION academic_authz.reject_provenance_mutation();
ALTER TABLE academic_authz.teaching_assignment_claims ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.teaching_assignment_claims FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.teaching_assignment_claims FROM PUBLIC,anon,authenticated,service_role;
COMMENT ON TABLE academic_authz.office_appointment_claims IS
 'Immutable UNVERIFIED evidence for supported college/department office scopes only. No actual appointments, reviewers, office exclusivity or permissions are activated.';
COMMENT ON TABLE academic_authz.teaching_assignment_claims IS
 'Immutable UNVERIFIED evidence for real course/section/subsection and explicit canonical semester. Not enrollment, teaching access, a course offering or an effective assignment.';
COMMENT ON FUNCTION academic_authz.require_claim_source_window(uuid,uuid,timestamptz,timestamptz) IS
 'Provenance and interval containment only, not verification of document competence, reviewer designation or permission eligibility. Scope must be re-resolved for future protected decisions.';
