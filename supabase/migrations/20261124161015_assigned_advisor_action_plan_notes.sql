-- Preserve the authorized advisory note workflow behind one field-specific command.
ALTER TABLE public.action_plan_items
  ADD COLUMN advisor_note_revision integer NOT NULL DEFAULT 0
  CHECK (advisor_note_revision >= 0);

CREATE FUNCTION academic_authz.advance_action_plan_note_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY INVOKER SET search_path = ''
AS $$
BEGIN
  NEW.advisor_note_revision := OLD.advisor_note_revision +
    CASE WHEN NEW.notes IS DISTINCT FROM OLD.notes THEN 1 ELSE 0 END;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.advance_action_plan_note_revision()
  FROM PUBLIC, anon, authenticated, service_role;

CREATE TRIGGER action_plan_note_revision
  BEFORE UPDATE ON public.action_plan_items
  FOR EACH ROW EXECUTE FUNCTION academic_authz.advance_action_plan_note_revision();

-- First-party clients had no callers for the generic table mutation helper.
-- Restrict client mutations while leaving the existing read policies in place.
REVOKE INSERT, UPDATE, DELETE ON public.action_plan_items FROM PUBLIC, anon, authenticated;

CREATE FUNCTION public.save_assigned_advisor_plan_note(
  p_student_id uuid, p_item_id uuid, p_expected_revision integer, p_note text
) RETURNS integer
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = ''
AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_college uuid;
  v_prior public.action_plan_items%ROWTYPE;
  v_note text := nullif(btrim(p_note), '');
  v_revision integer;
BEGIN
  IF p_student_id IS NULL OR p_item_id IS NULL OR p_student_id = v_actor THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='ADVISOR_PLAN_UNAVAILABLE';
  END IF;
  IF p_expected_revision IS NULL OR p_expected_revision < 0 THEN
    RAISE EXCEPTION USING ERRCODE='22023', MESSAGE='ADVISOR_PLAN_REVISION_INVALID';
  END IF;

  PERFORM 1 FROM auth.sessions session
  JOIN auth.users account ON account.id = session.user_id
  WHERE session.id = (auth.jwt()->>'session_id')::uuid AND session.user_id = v_actor
  FOR SHARE OF session, account;

  PERFORM 1 FROM public.profiles
  WHERE id IN (v_actor, p_student_id) ORDER BY id FOR SHARE;
  SELECT college_id INTO v_college FROM public.profiles WHERE id=v_actor;

  PERFORM 1 FROM public.user_roles membership
  JOIN public.role_definitions role ON role.id=membership.role_id
  WHERE membership.user_id IN (v_actor, p_student_id)
  ORDER BY membership.user_id, membership.role_id FOR SHARE OF membership, role;
  PERFORM 1 FROM public.user_roles membership
  JOIN public.role_permissions link ON link.role_id=membership.role_id
  JOIN public.permissions permission ON permission.id=link.permission_id
  WHERE membership.user_id=v_actor AND permission.code='students.advise'
  ORDER BY membership.role_id FOR SHARE OF link, permission;

  IF v_college IS NULL OR NOT public.has_permission('students.advise')
     OR NOT EXISTS (
       SELECT 1 FROM public.get_advisor_directory(v_college, true, false) learner
       WHERE learner.id=p_student_id
     )
  THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='ADVISOR_PLAN_UNAVAILABLE';
  END IF;

  SELECT plan.* INTO v_prior FROM public.action_plan_items plan
  WHERE plan.id=p_item_id AND plan.student_id=p_student_id FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='ADVISOR_PLAN_UNAVAILABLE';
  END IF;

  IF NOT EXISTS (
      SELECT 1 FROM auth.sessions session
      JOIN auth.users account ON account.id=session.user_id
      WHERE session.id=(auth.jwt()->>'session_id')::uuid AND session.user_id=v_actor
        AND (session.not_after IS NULL OR session.not_after>clock_timestamp())
        AND account.deleted_at IS NULL
        AND (account.banned_until IS NULL OR account.banned_until<=clock_timestamp())
    ) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='AUTH_REQUEST_UNAVAILABLE';
  END IF;
  PERFORM academic_authz.require_live_request_actor();

  IF NOT EXISTS (
     SELECT 1 FROM public.user_roles membership
     JOIN public.role_definitions role ON role.id=membership.role_id
     JOIN public.role_permissions link ON link.role_id=membership.role_id
     JOIN public.permissions permission ON permission.id=link.permission_id
     WHERE membership.user_id=v_actor AND role.is_active
       AND permission.code='students.advise'
       AND membership.granted_at<=clock_timestamp()
       AND (membership.expires_at IS NULL OR membership.expires_at>clock_timestamp())
   ) OR NOT EXISTS (
     SELECT 1 FROM public.user_roles membership
     JOIN public.role_definitions role ON role.id=membership.role_id
     WHERE membership.user_id=p_student_id AND role.is_active
       AND role.code IN ('student','regular_student','freshman')
       AND membership.granted_at<=clock_timestamp()
       AND (membership.expires_at IS NULL OR membership.expires_at>clock_timestamp())
   ) THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='ADVISOR_PLAN_UNAVAILABLE';
  END IF;

  IF v_prior.advisor_note_revision <> p_expected_revision THEN
    RAISE EXCEPTION USING ERRCODE='PT409', MESSAGE='ADVISOR_PLAN_NOTE_CHANGED';
  END IF;
  IF v_prior.notes IS NOT DISTINCT FROM v_note THEN
    RETURN v_prior.advisor_note_revision;
  END IF;

  UPDATE public.action_plan_items SET notes=v_note
  WHERE id=p_item_id RETURNING advisor_note_revision INTO v_revision;

  INSERT INTO public.audit_logs
    (performed_by, target_user, action, table_name, record_id, old_data, new_data)
  VALUES (v_actor, p_student_id, 'update', 'action_plan_items', p_item_id,
    jsonb_build_object('advisor_note_revision', v_prior.advisor_note_revision,
      'advisor_note_present', v_prior.notes IS NOT NULL),
    jsonb_build_object('advisor_note_revision', v_revision,
      'advisor_note_present', v_note IS NOT NULL));
  RETURN v_revision;
END;
$$;

REVOKE ALL ON FUNCTION public.save_assigned_advisor_plan_note(uuid,uuid,integer,text)
  FROM PUBLIC, anon, authenticated, service_role;

GRANT EXECUTE ON FUNCTION public.save_assigned_advisor_plan_note(uuid,uuid,integer,text)
  TO authenticated;

CREATE OR REPLACE FUNCTION public.get_assigned_advisor_action_plan(p_student_id uuid)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY INVOKER SET search_path = ''
AS $$
DECLARE
  v_college_id uuid;
BEGIN
  SELECT p.college_id INTO v_college_id
  FROM public.profiles p
  WHERE p.id=(SELECT auth.uid());

  IF v_college_id IS NULL OR p_student_id IS NULL
     OR NOT public.has_permission('students.advise')
     OR NOT EXISTS (
       SELECT 1 FROM public.get_advisor_directory(v_college_id, true, false) student
       WHERE student.id=p_student_id
     )
  THEN
    RAISE EXCEPTION USING ERRCODE='42501', MESSAGE='ADVISOR_PLAN_UNAVAILABLE';
  END IF;

  RETURN (
    SELECT coalesce(jsonb_agg(
      jsonb_build_object(
        'id', plan.id,
        'student_id', plan.student_id,
        'semester', plan.semester,
        'semester_id', plan.semester_id,
        'year', plan.year,
        'course_id', plan.course_id,
        'status', plan.status,
        'grade_letter', plan.grade_letter,
        'notes', plan.notes,
        'advisor_note_revision', plan.advisor_note_revision,
        'created_at', plan.created_at,
        'courses', CASE WHEN course.id IS NOT NULL THEN jsonb_build_object(
          'name_en', course.name_en, 'name_ar', course.name_ar
        ) END
      ) ORDER BY plan.year, plan.created_at, plan.id
    ), '[]'::jsonb)
    FROM public.action_plan_items plan
    LEFT JOIN public.courses course ON course.id=plan.course_id
    WHERE plan.student_id=p_student_id
  );
END;
$$;
