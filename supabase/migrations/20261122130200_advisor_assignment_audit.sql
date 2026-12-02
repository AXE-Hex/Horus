-- The existing scoped assignment RPC remains the only client write path.
-- Preserve the old and new assignment in the same transaction as the change.
CREATE FUNCTION private.record_advisor_assignment_audit()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  actor_id uuid := auth.uid();
BEGIN
  IF current_setting('role', true) = 'authenticated'
     AND actor_id IS NOT NULL THEN
    INSERT INTO public.audit_logs
      (performed_by, target_user, action, table_name, record_id, old_data, new_data)
    VALUES (
      actor_id, NEW.id, 'update', 'profiles', NEW.id,
      jsonb_build_object('advisor_id', OLD.advisor_id),
      jsonb_build_object('advisor_id', NEW.advisor_id)
    );
  END IF;
  RETURN NULL;
END;
$$;

REVOKE ALL ON FUNCTION private.record_advisor_assignment_audit()
  FROM PUBLIC, anon, authenticated;

CREATE TRIGGER record_advisor_assignment_audit
  AFTER UPDATE OF advisor_id ON public.profiles FOR EACH ROW
  WHEN (OLD.advisor_id IS DISTINCT FROM NEW.advisor_id)
  EXECUTE FUNCTION private.record_advisor_assignment_audit();
