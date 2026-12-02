-- No existing college is assigned a tenant without an operator-verified
-- association. A tenant association describes scope, not academic authority.
CREATE TABLE academic_authz.tenants (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE CHECK (code ~ '^[a-z][a-z0-9_]{1,62}$'),
  name text NOT NULL CHECK (char_length(btrim(name)) BETWEEN 1 AND 160),
  is_active boolean NOT NULL DEFAULT false,
  created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE academic_authz.tenant_college_versions (
  college_id uuid NOT NULL REFERENCES public.colleges(id) ON DELETE RESTRICT,
  revision integer NOT NULL CHECK (revision > 0),
  previous_revision integer GENERATED ALWAYS AS (nullif(revision - 1, 0)) STORED,
  tenant_id uuid NOT NULL REFERENCES academic_authz.tenants(id) ON DELETE RESTRICT,
  approval_reference uuid NOT NULL UNIQUE,
  is_enabled boolean NOT NULL DEFAULT false,
  valid_from timestamptz NOT NULL,
  valid_until timestamptz,
  recorded_at timestamptz NOT NULL DEFAULT clock_timestamp(),
  PRIMARY KEY (college_id, revision),
  FOREIGN KEY (college_id, previous_revision)
    REFERENCES academic_authz.tenant_college_versions(college_id, revision) ON DELETE RESTRICT,
  CHECK (isfinite(valid_from)
    AND (valid_until IS NULL OR (isfinite(valid_until) AND valid_until > valid_from)))
);
CREATE INDEX tenant_college_version_tenant_idx
  ON academic_authz.tenant_college_versions(tenant_id, college_id);
CREATE TRIGGER tenant_college_versions_append_only
  BEFORE UPDATE OR DELETE OR TRUNCATE ON academic_authz.tenant_college_versions
  FOR EACH STATEMENT EXECUTE FUNCTION academic_authz.reject_provenance_mutation();

ALTER TABLE academic_authz.tenants ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.tenants FORCE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.tenant_college_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.tenant_college_versions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.tenants, academic_authz.tenant_college_versions
  FROM PUBLIC, anon, authenticated, service_role;

-- Compare-and-set the binding of one college. Reconcile a new institution
-- with verified evidence outside the client before calling this private command.
CREATE FUNCTION academic_authz.record_tenant_college_version(
  p_college_id uuid, p_tenant_id uuid, p_expected_revision integer,
  p_approval_reference uuid, p_enabled boolean, p_valid_from timestamptz, p_valid_until timestamptz
)
RETURNS integer LANGUAGE plpgsql VOLATILE SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  latest academic_authz.tenant_college_versions%ROWTYPE;
BEGIN
  IF p_college_id IS NULL OR p_tenant_id IS NULL OR p_approval_reference IS NULL
    OR p_enabled IS NULL OR p_expected_revision IS NULL OR p_expected_revision NOT BETWEEN 0 AND 2147483646
    OR p_valid_from IS NULL OR NOT isfinite(p_valid_from)
    OR (p_valid_until IS NOT NULL AND (NOT isfinite(p_valid_until) OR p_valid_until <= p_valid_from)) THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'TENANT_BINDING_INVALID';
  END IF;

  PERFORM 1 FROM public.colleges college WHERE college.id = p_college_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'TENANT_BINDING_INVALID';
  END IF;
  SELECT * INTO latest FROM academic_authz.tenant_college_versions version
    WHERE version.college_id = p_college_id ORDER BY version.revision DESC LIMIT 1;
  IF latest.revision = p_expected_revision + 1
    AND (latest.tenant_id, latest.approval_reference, latest.is_enabled, latest.valid_from, latest.valid_until)
    IS NOT DISTINCT FROM (p_tenant_id, p_approval_reference, p_enabled, p_valid_from, p_valid_until) THEN
    RETURN latest.revision;
  END IF;
  IF coalesce(latest.revision, 0) <> p_expected_revision THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'TENANT_BINDING_REVISION_CHANGED';
  END IF;

  INSERT INTO academic_authz.tenant_college_versions(
    college_id, tenant_id, revision, approval_reference, is_enabled, valid_from, valid_until
  )
  VALUES (p_college_id, p_tenant_id, p_expected_revision + 1, p_approval_reference,
    p_enabled, p_valid_from, p_valid_until);
  RETURN p_expected_revision + 1;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.record_tenant_college_version(uuid,uuid,integer,uuid,boolean,timestamptz,timestamptz)
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION academic_authz.resolve_trusted_academic_scope(
  p_actor uuid, p_resource_type text, p_resource_id uuid, p_semester_id uuid
)
RETURNS TABLE (
  tenant_id uuid, tenant_binding_revision integer, college_id uuid, department_id uuid, course_id uuid,
  course_section_id uuid, course_sub_section_id uuid, registration_group_id uuid, registration_section_id uuid,
  semester_id uuid
)
LANGUAGE sql STABLE SECURITY INVOKER SET search_path = '' AS $$
  WITH ancestry AS (
    SELECT scope.college_id, scope.department_id, scope.course_id, scope.course_section_id,
      scope.course_sub_section_id, NULL::uuid AS registration_group_id, NULL::uuid AS registration_section_id
    FROM academic_authz.resolve_academic_resource_ancestry(p_resource_type, p_resource_id) scope
    WHERE p_resource_type IN ('college', 'department') AND p_semester_id IS NULL
    UNION ALL
    SELECT term_scope.college_id, term_scope.department_id, term_scope.course_id, term_scope.course_section_id,
      term_scope.course_sub_section_id, term_scope.registration_group_id, term_scope.registration_section_id
    FROM academic_authz.resolve_academic_term_scope(p_resource_type, p_resource_id, p_semester_id) term_scope
    WHERE p_resource_type IN ('course', 'course_section', 'course_sub_section') AND p_semester_id IS NOT NULL
  )
  SELECT tenant.id, binding.revision, ancestry.college_id, ancestry.department_id, ancestry.course_id,
    ancestry.course_section_id, ancestry.course_sub_section_id, ancestry.registration_group_id,
    ancestry.registration_section_id, p_semester_id
  FROM ancestry
  JOIN public.profiles profile ON profile.id = p_actor AND profile.college_id = ancestry.college_id
    AND profile.deleted_at IS NULL AND profile.is_active IS TRUE AND profile.is_banned IS FALSE
  JOIN LATERAL (
    SELECT version.revision, version.tenant_id, version.is_enabled, version.valid_from, version.valid_until
    FROM academic_authz.tenant_college_versions version
    WHERE version.college_id = ancestry.college_id
    ORDER BY version.revision DESC LIMIT 1
  ) binding ON binding.is_enabled AND binding.valid_from <= statement_timestamp()
    AND (binding.valid_until IS NULL OR binding.valid_until > statement_timestamp())
  JOIN academic_authz.tenants tenant ON tenant.id = binding.tenant_id AND tenant.is_active
$$;
REVOKE ALL ON FUNCTION academic_authz.resolve_trusted_academic_scope(uuid,text,uuid,uuid)
  FROM PUBLIC, anon, authenticated, service_role;

COMMENT ON FUNCTION academic_authz.resolve_trusted_academic_scope(uuid,text,uuid,uuid) IS
  'Private current academic ancestry and tenant-binding evidence for a verified subject. Scope evidence never grants access to an operation.';
