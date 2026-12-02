-- Preserve legacy RLS scope. An authenticated review records one terminal
-- request decision with a database timestamp and a transactional audit entry.
CREATE FUNCTION private.record_registration_request_review()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  reviewer_id uuid := auth.uid();
BEGIN
  IF current_setting('role', true) IS DISTINCT FROM 'authenticated' THEN
    RETURN NEW;
  END IF;

  IF reviewer_id IS NULL OR (
    (OLD.advisor_id = reviewer_id AND public.has_permission('students.advise')
      AND EXISTS (
        SELECT 1 FROM public.profiles student
        WHERE student.id = OLD.student_id AND student.advisor_id = reviewer_id
          AND student.is_active AND NOT student.is_banned AND student.deleted_at IS NULL
      ))
    OR (public.has_permission('registration.review')
      AND public.can_review_student(OLD.student_id))
  ) IS NOT TRUE THEN
    RAISE EXCEPTION 'Registration review is unavailable' USING ERRCODE = '42501';
  END IF;

  IF OLD.status <> 'pending' OR NEW.status IS NULL
     OR NEW.status NOT IN ('approved', 'rejected') THEN
    RAISE EXCEPTION 'Registration review requires a pending request and a decision'
      USING ERRCODE = '23514';
  END IF;

  NEW.reviewed_at := statement_timestamp();

  INSERT INTO public.audit_logs
    (performed_by, target_user, action, table_name, record_id, old_data, new_data)
  VALUES (
    reviewer_id, OLD.student_id,
    CASE NEW.status
      WHEN 'approved' THEN 'approve'::public.audit_action
      ELSE 'reject'::public.audit_action
    END,
    'registration_requests', OLD.id,
    jsonb_build_object('status', OLD.status),
    jsonb_build_object('status', NEW.status, 'reviewed_at', NEW.reviewed_at)
  );

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.record_registration_request_review()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER record_registration_request_review
  BEFORE UPDATE OF status, advisor_notes, reviewed_at ON public.registration_requests
  FOR EACH ROW EXECUTE FUNCTION private.record_registration_request_review();

-- The current advisor is already covered by can_review_student. A historic
-- advisor_id alone may not disclose a request after an assignment has ended.
ALTER POLICY registration_requests_read_owner_or_reviewer
ON public.registration_requests USING (
  (student_id = (SELECT auth.uid()) AND public.has_permission('courses.enroll'))
  OR public.can_review_student(student_id)
);
