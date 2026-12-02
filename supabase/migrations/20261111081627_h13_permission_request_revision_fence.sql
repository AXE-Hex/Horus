-- A version row changes with each immutable event. PostgreSQL can therefore
-- reject an assessment waiting with a stale repeatable-read snapshot.
CREATE TABLE academic_authz.permission_request_current_revisions (
  request_id uuid PRIMARY KEY,
  revision integer NOT NULL,
  FOREIGN KEY (request_id,revision)
    REFERENCES academic_authz.permission_request_events(request_id,revision) ON DELETE RESTRICT
);
INSERT INTO academic_authz.permission_request_current_revisions(request_id,revision)
SELECT request_id,max(revision) FROM academic_authz.permission_request_events GROUP BY request_id;
ALTER TABLE academic_authz.permission_request_current_revisions ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.permission_request_current_revisions FORCE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE academic_authz.permission_request_current_revisions
  FROM PUBLIC, anon, authenticated, service_role;

CREATE FUNCTION academic_authz.advance_permission_request_revision()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  IF NEW.revision=1 THEN
    INSERT INTO academic_authz.permission_request_current_revisions(request_id,revision)
    VALUES (NEW.request_id,NEW.revision);
  ELSE
    UPDATE academic_authz.permission_request_current_revisions SET revision=NEW.revision
      WHERE request_id=NEW.request_id AND revision=NEW.revision-1;
    IF NOT FOUND THEN
      RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='PERMISSION_REQUEST_VERSION_CONFLICT';
    END IF;
  END IF;
  RETURN NEW;
END;
$$;

CREATE FUNCTION academic_authz.require_current_assessment_revision()
RETURNS trigger LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
BEGIN
  PERFORM 1 FROM academic_authz.permission_request_current_revisions
    WHERE request_id=NEW.request_id AND revision=NEW.request_revision FOR SHARE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='40001', MESSAGE='PERMISSION_ASSESSMENT_STALE';
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION academic_authz.advance_permission_request_revision(),
  academic_authz.require_current_assessment_revision()
  FROM PUBLIC, anon, authenticated, service_role;
CREATE TRIGGER permission_request_event_advance_revision AFTER INSERT ON academic_authz.permission_request_events
  FOR EACH ROW EXECUTE FUNCTION academic_authz.advance_permission_request_revision();
CREATE TRIGGER permission_assessment_current_revision BEFORE INSERT ON academic_authz.permission_request_assessments
  FOR EACH ROW EXECUTE FUNCTION academic_authz.require_current_assessment_revision();
