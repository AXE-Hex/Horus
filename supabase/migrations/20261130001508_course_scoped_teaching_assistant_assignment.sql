-- Preserve each assignment ID and allow the same staff pair in distinct courses.
ALTER TABLE public.teaching_assistants
  ADD CONSTRAINT teaching_assistants_profile_professor_course_key
    UNIQUE NULLS NOT DISTINCT (profile_id, professor_id, course_id),
  DROP CONSTRAINT teaching_assistants_profile_id_professor_id_key;

CREATE FUNCTION public.ensure_course_teaching_assistant(
  p_course_id uuid, p_assistant_id uuid
) RETURNS uuid
LANGUAGE plpgsql VOLATILE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  actor_id uuid := academic_authz.require_live_request_actor();
  instructor_id uuid;
  assignment_id uuid;
  change_kind public.audit_action := 'create';
BEGIN
  IF p_assistant_id = actor_id OR NOT public.has_permission('teaching_assistants.manage') THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'TA_ASSIGNMENT_UNAVAILABLE';
  END IF;

  SELECT course.professor_id INTO instructor_id
  FROM public.courses course
  JOIN public.departments department ON department.id = course.department_id
  JOIN public.profiles actor ON actor.id = actor_id AND actor.college_id = department.college_id
  JOIN public.profiles assistant ON assistant.id = p_assistant_id
    AND assistant.college_id = department.college_id
    AND assistant.is_active AND NOT assistant.is_banned AND assistant.deleted_at IS NULL
  JOIN auth.users account ON account.id = assistant.id AND account.deleted_at IS NULL
    AND (account.banned_until IS NULL OR account.banned_until <= statement_timestamp())
  JOIN public.user_roles membership ON membership.user_id = assistant.id
    AND membership.granted_at <= statement_timestamp()
    AND (membership.expires_at IS NULL OR membership.expires_at > statement_timestamp())
  JOIN public.role_definitions role ON role.id = membership.role_id
    AND role.code = 'teaching_assistant' AND role.is_active
  WHERE course.id = p_course_id AND course.is_active
    AND (course.professor_id = actor_id OR public.can_manage_course(course.id))
  FOR SHARE OF course, department, actor, assistant, account, membership, role;
  IF NOT FOUND OR instructor_id IS NULL OR instructor_id = p_assistant_id THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'TA_ASSIGNMENT_UNAVAILABLE';
  END IF;

  INSERT INTO public.teaching_assistants(profile_id, professor_id, course_id, ta_role)
  VALUES (p_assistant_id, instructor_id, p_course_id, 'teaching_assistant')
  ON CONFLICT ON CONSTRAINT teaching_assistants_profile_professor_course_key DO NOTHING
  RETURNING id INTO assignment_id;

  IF assignment_id IS NULL THEN
    change_kind := 'update';
    UPDATE public.teaching_assistants
    SET is_active = true
    WHERE profile_id = p_assistant_id AND professor_id = instructor_id
      AND course_id = p_course_id AND NOT is_active
    RETURNING id INTO assignment_id;
  END IF;

  IF assignment_id IS NOT NULL THEN
    INSERT INTO public.audit_logs(performed_by, action, table_name, record_id, new_data)
    VALUES (actor_id, change_kind, 'teaching_assistants', assignment_id,
      jsonb_build_object('course_id', p_course_id, 'active', true));
    RETURN assignment_id;
  END IF;

  SELECT id INTO assignment_id FROM public.teaching_assistants
  WHERE profile_id = p_assistant_id AND professor_id = instructor_id
    AND course_id = p_course_id AND is_active;
  IF assignment_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'TA_ASSIGNMENT_CHANGED';
  END IF;
  RETURN assignment_id;
END;
$$;

REVOKE ALL ON FUNCTION public.ensure_course_teaching_assistant(uuid, uuid)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.ensure_course_teaching_assistant(uuid, uuid) TO authenticated;
