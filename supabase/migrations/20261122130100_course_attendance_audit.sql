-- Keep original recorder identity immutable. Store the authenticated actor
-- separately whenever an attendance status changes through existing RLS.
CREATE FUNCTION private.record_course_attendance_audit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  actor_id uuid := auth.uid();
  record_row public.attendance;
  event_action public.audit_action;
  before_state jsonb;
  after_state jsonb;
BEGIN
  IF current_setting('role', true) IS DISTINCT FROM 'authenticated'
     OR actor_id IS NULL THEN
    RETURN NULL;
  END IF;

  IF TG_OP = 'UPDATE' AND NEW.status IS NOT DISTINCT FROM OLD.status THEN
    RETURN NULL;
  END IF;

  IF TG_OP = 'DELETE' THEN
    record_row := OLD;
    event_action := 'delete';
  ELSIF TG_OP = 'INSERT' THEN
    record_row := NEW;
    event_action := 'create';
  ELSE
    record_row := NEW;
    event_action := 'update';
  END IF;

  IF TG_OP <> 'INSERT' THEN
    before_state := jsonb_build_object('status', OLD.status);
  END IF;
  IF TG_OP <> 'DELETE' THEN
    after_state := jsonb_build_object('status', NEW.status);
  END IF;

  INSERT INTO public.audit_logs
    (performed_by, target_user, action, table_name, record_id, old_data, new_data)
  VALUES (actor_id, record_row.student_id, event_action, 'attendance',
    record_row.id, before_state, after_state);
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION private.record_course_attendance_audit()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER record_course_attendance_audit
  AFTER INSERT OR UPDATE OF status OR DELETE ON public.attendance
  FOR EACH ROW EXECUTE FUNCTION private.record_course_attendance_audit();
