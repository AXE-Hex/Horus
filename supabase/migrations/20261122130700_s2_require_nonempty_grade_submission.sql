-- The existing submit RPC validates the structure, marks and exact policy.
-- Refuse a submitted state with no student attempts in that course and term.
CREATE FUNCTION private.s2_require_grade_submission_attempts()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER
SET search_path = ''
AS $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM public.s2_academic_attempts attempt
    WHERE attempt.course_id = NEW.course_id
      AND attempt.semester_id = NEW.semester_id
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '23514',
      MESSAGE = 'GRADING_SUBMISSION_REQUIRES_ATTEMPTS';
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.s2_require_grade_submission_attempts()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER s2_grading_context_requires_submission_attempts
  BEFORE UPDATE OF workflow_state ON public.s2_grading_contexts
  FOR EACH ROW
  WHEN (NEW.workflow_state = 'SUBMITTED' AND OLD.workflow_state IS DISTINCT FROM NEW.workflow_state)
  EXECUTE FUNCTION private.s2_require_grade_submission_attempts();
