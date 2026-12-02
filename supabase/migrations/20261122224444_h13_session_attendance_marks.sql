-- Preserve the original occurrence identity even if a timetable row is removed.
-- The remaining identifiers are historical snapshots, resolved and fenced by
-- the only write contract below. They must not cascade into academic history.
CREATE TABLE academic_authz.attendance_session_occurrences (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  schedule_source_id uuid NOT NULL,
  occurrence_date date NOT NULL CHECK (pg_catalog.isfinite(occurrence_date)),
  course_id uuid NOT NULL,
  semester_id uuid NOT NULL,
  college_id uuid NOT NULL,
  course_section_id uuid NOT NULL,
  course_sub_section_id uuid,
  starts_at timestamptz NOT NULL,
  ends_at timestamptz NOT NULL CHECK (ends_at > starts_at),
  UNIQUE (schedule_source_id, occurrence_date)
);

CREATE TABLE academic_authz.attendance_session_marks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  occurrence_id uuid NOT NULL REFERENCES academic_authz.attendance_session_occurrences(id),
  student_id uuid NOT NULL,
  status public.attendance_status NOT NULL,
  revision integer NOT NULL CHECK (revision > 0),
  recorded_by uuid NOT NULL,
  UNIQUE (occurrence_id, student_id)
);

ALTER TABLE academic_authz.attendance_session_occurrences ENABLE ROW LEVEL SECURITY;
ALTER TABLE academic_authz.attendance_session_marks ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON academic_authz.attendance_session_occurrences, academic_authz.attendance_session_marks
  FROM PUBLIC, anon, authenticated, service_role;

-- Lock the existing authority and membership rows before re-evaluating their
-- scope. The student profile lock also fences concurrent registration inserts
-- through their profile FKs. No lock is held across network calls.
CREATE FUNCTION academic_authz.lock_staff_attendance_mark_context(
  p_actor uuid, p_schedule_id uuid, p_occurrence_date date, p_student_id uuid
) RETURNS void
LANGUAGE plpgsql SECURITY INVOKER SET search_path = '' AS $$
DECLARE
  v_scope record;
BEGIN
  SELECT * INTO STRICT v_scope
  FROM academic_authz.resolve_staff_attendance_session(p_schedule_id, p_occurrence_date);
  IF NOT academic_authz.student_matches_live_membership(
       p_student_id,
       CASE WHEN v_scope.course_sub_section_id IS NULL THEN 'course_section' ELSE 'course_sub_section' END,
       coalesce(v_scope.course_sub_section_id, v_scope.course_section_id), v_scope.semester_id)
    OR clock_timestamp() < v_scope.starts_at THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ATTENDANCE_SESSION_UNAVAILABLE';
  END IF;

  PERFORM 1 FROM auth.sessions session
  JOIN auth.users account ON account.id = session.user_id
  JOIN public.profiles actor ON actor.id = account.id
  WHERE session.id = (auth.jwt()->>'session_id')::uuid AND actor.id = p_actor
  FOR SHARE OF session, account, actor;

  PERFORM 1 FROM public.schedules slot
  JOIN public.courses course ON course.id = slot.course_id
  JOIN public.semesters term ON term.id = slot.semester_id
  JOIN public.course_sections section ON section.id = slot.course_section_id
  WHERE slot.id = p_schedule_id
  FOR SHARE OF slot, course, term, section;
  PERFORM 1 FROM public.course_sub_sections sub
  WHERE sub.section_id = v_scope.course_section_id FOR SHARE;
  PERFORM 1 FROM public.registration_groups cohort
  JOIN public.course_sections section ON section.registration_group_id = cohort.id
  WHERE section.id = v_scope.course_section_id FOR SHARE OF cohort;
  PERFORM 1 FROM public.registration_sections cohort_section
  JOIN public.course_sub_sections sub ON sub.registration_section_id = cohort_section.id
  WHERE sub.section_id = v_scope.course_section_id FOR SHARE OF cohort_section;
  PERFORM 1 FROM public.teaching_assistants staff
  WHERE staff.profile_id = p_actor AND staff.course_id = v_scope.course_id FOR SHARE;
  PERFORM 1 FROM public.user_roles membership
  JOIN public.role_definitions role ON role.id = membership.role_id
  JOIN public.role_permissions link ON link.role_id = role.id
  JOIN public.permissions permission ON permission.id = link.permission_id
  WHERE membership.user_id = p_actor AND permission.code = 'attendance.manage'
  FOR SHARE OF membership, role, link, permission;

  PERFORM 1 FROM auth.users account WHERE account.id = p_student_id FOR SHARE;
  PERFORM 1 FROM public.profiles learner WHERE learner.id = p_student_id FOR UPDATE;
  PERFORM 1 FROM public.enrollments enrollment WHERE enrollment.student_id = p_student_id
    AND enrollment.course_id = v_scope.course_id AND enrollment.semester_id = v_scope.semester_id FOR SHARE;
  PERFORM 1 FROM public.student_course_registrations registration WHERE registration.student_id = p_student_id
    AND registration.course_id = v_scope.course_id AND registration.semester_id = v_scope.semester_id FOR SHARE;
  PERFORM 1 FROM public.student_registrations registration WHERE registration.student_id = p_student_id
    AND registration.semester_id = v_scope.semester_id FOR SHARE;

  IF NOT EXISTS (
    SELECT 1 FROM auth.sessions session WHERE session.id = (auth.jwt()->>'session_id')::uuid
      AND (session.not_after IS NULL OR session.not_after > clock_timestamp())
  ) THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'AUTH_REQUEST_UNAVAILABLE';
  END IF;

  -- If the slot was re-scoped before its lock was acquired, the new context
  -- has not been locked. Require a reload using the changed schedule.
  IF EXISTS (
    SELECT 1 FROM academic_authz.resolve_staff_attendance_session(
      p_schedule_id, p_occurrence_date, true, clock_timestamp()) locked
    WHERE (locked.course_id, locked.semester_id, locked.college_id,
           locked.course_section_id, locked.course_sub_section_id, locked.starts_at, locked.ends_at)
      IS DISTINCT FROM (v_scope.course_id, v_scope.semester_id, v_scope.college_id,
           v_scope.course_section_id, v_scope.course_sub_section_id, v_scope.starts_at, v_scope.ends_at)
  ) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ATTENDANCE_SESSION_CHANGED';
  END IF;
END;
$$;

CREATE FUNCTION public.save_staff_attendance_session_mark(
  p_schedule_id uuid, p_occurrence_date date, p_student_id uuid,
  p_expected_revision integer, p_status public.attendance_status
) RETURNS TABLE (status public.attendance_status, revision integer)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_actor uuid := academic_authz.require_live_request_actor();
  v_scope record;
  v_occurrence_id uuid;
  v_before academic_authz.attendance_session_marks%ROWTYPE;
  v_after academic_authz.attendance_session_marks%ROWTYPE;
BEGIN
  IF p_student_id IS NULL OR p_expected_revision IS NULL OR p_expected_revision < 0 OR p_status IS NULL THEN
    RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'ATTENDANCE_MARK_INVALID';
  END IF;
  IF p_student_id = v_actor THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ATTENDANCE_SESSION_UNAVAILABLE';
  END IF;
  PERFORM academic_authz.lock_staff_attendance_mark_context(
    v_actor, p_schedule_id, p_occurrence_date, p_student_id);
  SELECT * INTO STRICT v_scope
  FROM academic_authz.resolve_staff_attendance_session(p_schedule_id, p_occurrence_date);

  IF NOT academic_authz.student_matches_live_membership(
       p_student_id,
       CASE WHEN v_scope.course_sub_section_id IS NULL THEN 'course_section' ELSE 'course_sub_section' END,
       coalesce(v_scope.course_sub_section_id, v_scope.course_section_id), v_scope.semester_id)
    OR clock_timestamp() < v_scope.starts_at THEN
    RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'ATTENDANCE_SESSION_UNAVAILABLE';
  END IF;

  INSERT INTO academic_authz.attendance_session_occurrences (
    schedule_source_id, occurrence_date, course_id, semester_id, college_id,
    course_section_id, course_sub_section_id, starts_at, ends_at
  ) VALUES (
    p_schedule_id, p_occurrence_date, v_scope.course_id, v_scope.semester_id, v_scope.college_id,
    v_scope.course_section_id, v_scope.course_sub_section_id, v_scope.starts_at, v_scope.ends_at
  ) ON CONFLICT (schedule_source_id, occurrence_date) DO NOTHING;

  SELECT occurrence.id INTO v_occurrence_id
  FROM academic_authz.attendance_session_occurrences occurrence
  WHERE occurrence.schedule_source_id = p_schedule_id AND occurrence.occurrence_date = p_occurrence_date
    AND (occurrence.course_id, occurrence.semester_id, occurrence.college_id,
         occurrence.course_section_id, occurrence.course_sub_section_id, occurrence.starts_at, occurrence.ends_at)
      IS NOT DISTINCT FROM (v_scope.course_id, v_scope.semester_id, v_scope.college_id,
           v_scope.course_section_id, v_scope.course_sub_section_id, v_scope.starts_at, v_scope.ends_at);
  IF NOT FOUND THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ATTENDANCE_SESSION_CHANGED';
  END IF;

  SELECT mark.* INTO v_before FROM academic_authz.attendance_session_marks mark
  WHERE mark.occurrence_id = v_occurrence_id AND mark.student_id = p_student_id FOR UPDATE;
  IF coalesce(v_before.revision, 0) <> p_expected_revision THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ATTENDANCE_MARK_CHANGED';
  END IF;
  IF v_before.id IS NULL THEN
    INSERT INTO academic_authz.attendance_session_marks (occurrence_id, student_id, status, revision, recorded_by)
    VALUES (v_occurrence_id, p_student_id, p_status, 1, v_actor) RETURNING * INTO v_after;
  ELSIF v_before.status = p_status THEN
    RETURN QUERY SELECT v_before.status, v_before.revision;
    RETURN;
  ELSE
    UPDATE academic_authz.attendance_session_marks mark SET status = p_status, revision = mark.revision + 1
    WHERE mark.id = v_before.id RETURNING * INTO v_after;
  END IF;

  INSERT INTO public.audit_logs (performed_by, target_user, action, table_name, record_id, old_data, new_data)
  VALUES (v_actor, p_student_id,
    CASE WHEN v_before.id IS NULL THEN 'create'::public.audit_action ELSE 'update'::public.audit_action END,
    'attendance_session_marks', v_after.id,
    CASE WHEN v_before.id IS NOT NULL THEN jsonb_build_object('status', v_before.status, 'revision', v_before.revision) END,
    jsonb_build_object('occurrence_id', v_occurrence_id, 'status', v_after.status, 'revision', v_after.revision));
  RETURN QUERY SELECT v_after.status, v_after.revision;
END;
$$;

REVOKE ALL ON FUNCTION academic_authz.lock_staff_attendance_mark_context(uuid,uuid,date,uuid),
  public.save_staff_attendance_session_mark(uuid,date,uuid,integer,public.attendance_status)
  FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.save_staff_attendance_session_mark(uuid,date,uuid,integer,public.attendance_status)
  TO authenticated;

COMMENT ON FUNCTION public.save_staff_attendance_session_mark(uuid,date,uuid,integer,public.attendance_status) IS
  'Record or correct one started occurrence with live staff and membership validation, expected revision and an atomic audit receipt.';

CREATE FUNCTION public.list_staff_attendance_sessions(p_course_id uuid, p_occurrence_date date)
RETURNS TABLE (
  schedule_id uuid, schedule_type text, section_name text, sub_section_name text,
  start_time time, end_time time, can_mark boolean
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
BEGIN
  PERFORM academic_authz.require_live_request_actor();
  RETURN QUERY
  SELECT slot.id, slot.schedule_type, section.name, sub.name,
    slot.start_time, slot.end_time, scope.starts_at <= statement_timestamp()
  FROM public.schedules slot
  CROSS JOIN LATERAL academic_authz.resolve_staff_attendance_session(slot.id, p_occurrence_date, false) scope
  JOIN public.course_sections section ON section.id = scope.course_section_id
  LEFT JOIN public.course_sub_sections sub ON sub.id = scope.course_sub_section_id
  WHERE slot.course_id = p_course_id
    AND slot.day = (pg_catalog.enum_range(NULL::public.day_of_week))[
      extract(isodow FROM CASE WHEN pg_catalog.isfinite(p_occurrence_date) THEN p_occurrence_date END)::integer]
  ORDER BY slot.start_time, slot.id;
END;
$$;

CREATE FUNCTION public.list_staff_attendance_session_marks(
  p_schedule_id uuid, p_occurrence_date date, p_after_student_id uuid DEFAULT NULL
) RETURNS TABLE (
  student_id uuid, full_name text, full_name_ar text,
  status public.attendance_status, revision integer
)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  v_scope record;
  v_occurrence academic_authz.attendance_session_occurrences%ROWTYPE;
BEGIN
  SELECT * INTO STRICT v_scope
  FROM academic_authz.resolve_staff_attendance_session(p_schedule_id, p_occurrence_date);
  SELECT occurrence.* INTO v_occurrence
  FROM academic_authz.attendance_session_occurrences occurrence
  WHERE occurrence.schedule_source_id = p_schedule_id AND occurrence.occurrence_date = p_occurrence_date;
  IF FOUND AND (v_occurrence.course_id, v_occurrence.semester_id, v_occurrence.college_id,
       v_occurrence.course_section_id, v_occurrence.course_sub_section_id, v_occurrence.starts_at, v_occurrence.ends_at)
    IS DISTINCT FROM (v_scope.course_id, v_scope.semester_id, v_scope.college_id,
       v_scope.course_section_id, v_scope.course_sub_section_id, v_scope.starts_at, v_scope.ends_at) THEN
    RAISE EXCEPTION USING ERRCODE = 'PT409', MESSAGE = 'ATTENDANCE_SESSION_CHANGED';
  END IF;

  RETURN QUERY
  SELECT roster.student_id, roster.full_name, roster.full_name_ar, mark.status, coalesce(mark.revision, 0)
  FROM academic_authz.list_staff_attendance_session_roster(p_schedule_id, p_occurrence_date) roster
  LEFT JOIN academic_authz.attendance_session_marks mark
    ON mark.occurrence_id = v_occurrence.id AND mark.student_id = roster.student_id
  WHERE p_after_student_id IS NULL OR roster.student_id > p_after_student_id
  ORDER BY roster.student_id
  LIMIT 100;
END;
$$;

REVOKE ALL ON FUNCTION public.list_staff_attendance_sessions(uuid,date),
  public.list_staff_attendance_session_marks(uuid,date,uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.list_staff_attendance_sessions(uuid,date),
  public.list_staff_attendance_session_marks(uuid,date,uuid) TO authenticated;
