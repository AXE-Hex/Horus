-- Additive bridge for deployed legacy timetables; no role, grant or RLS changes.
-- The full S1 registration workflow is intentionally outside this migration.
-- Preflight must stop rather than invent an academic group or section.
DO $preflight$
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.student_course_registrations r
    WHERE r.section_name IS NOT NULL
      -- Owner approved preserving legacy registrations for courses with no
      -- registered groups. They remain entirely untouched, with NULL IDs.
      AND EXISTS (SELECT 1 FROM public.course_sections existing_group
        WHERE existing_group.course_id=r.course_id AND existing_group.semester=r.semester)
      AND (
      SELECT count(*) FROM public.course_sections s
      LEFT JOIN public.course_sub_sections ss
        ON ss.section_id=s.id AND ss.name=r.sub_section_name
      WHERE s.course_id=r.course_id AND s.semester=r.semester
        AND s.name=r.section_name
        AND (r.sub_section_name IS NULL OR ss.id IS NOT NULL)
    ) <> 1
  ) THEN
    RAISE EXCEPTION 'Timetable repair blocked: existing registrations have unresolved group or subsection assignments'
      USING ERRCODE='23514';
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.schedules t
    WHERE t.section_name IS NOT NULL AND (
      SELECT count(*) FROM public.course_sections s
      LEFT JOIN public.course_sub_sections ss
        ON ss.section_id=s.id AND ss.name=t.sub_section_name
      WHERE s.course_id=t.course_id AND s.semester=t.semester
        AND s.name=t.section_name
        AND (t.sub_section_name IS NULL OR ss.id IS NOT NULL)
    ) <> 1
  ) THEN
    RAISE EXCEPTION 'Timetable repair blocked: existing schedules have unresolved group or subsection assignments'
      USING ERRCODE='23514';
  END IF;
END;
$preflight$;

ALTER TABLE public.schedules
  ADD COLUMN IF NOT EXISTS course_section_id uuid REFERENCES public.course_sections(id) ON DELETE RESTRICT,
  ADD COLUMN IF NOT EXISTS course_sub_section_id uuid REFERENCES public.course_sub_sections(id) ON DELETE RESTRICT,
  ADD COLUMN IF NOT EXISTS professor_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT,
  ADD COLUMN IF NOT EXISTS teaching_assistant_id uuid REFERENCES public.profiles(id) ON DELETE RESTRICT;
ALTER TABLE public.student_course_registrations
  ADD COLUMN IF NOT EXISTS course_section_id uuid REFERENCES public.course_sections(id) ON DELETE RESTRICT,
  ADD COLUMN IF NOT EXISTS course_sub_section_id uuid REFERENCES public.course_sub_sections(id) ON DELETE RESTRICT;

-- Existing normalized assignments are never overwritten. Only exact legacy
-- course + semester + group + subsection matches can populate missing IDs.
UPDATE public.schedules t SET course_section_id=s.id
FROM public.course_sections s
WHERE t.course_section_id IS NULL AND s.course_id=t.course_id
  AND s.semester=t.semester AND s.name=t.section_name;
UPDATE public.schedules t SET course_sub_section_id=ss.id
FROM public.course_sub_sections ss
WHERE t.course_sub_section_id IS NULL AND ss.section_id=t.course_section_id
  AND ss.name=t.sub_section_name;
UPDATE public.schedules t SET professor_id=c.professor_id
FROM public.courses c
WHERE t.professor_id IS NULL AND c.id=t.course_id AND c.professor_id IS NOT NULL;
-- There is no reliable legacy subsection-to-TA mapping: never infer a TA.
UPDATE public.student_course_registrations r
SET course_section_id=s.id, course_sub_section_id=ss.id
FROM public.course_sections s
JOIN public.course_sub_sections ss ON ss.section_id=s.id
WHERE r.course_section_id IS NULL AND r.course_sub_section_id IS NULL
  AND s.course_id=r.course_id AND s.semester=r.semester
  AND s.name=r.section_name AND ss.name=r.sub_section_name;

CREATE INDEX IF NOT EXISTS schedules_course_section_lookup_idx
  ON public.schedules(course_section_id,day,start_time);
CREATE INDEX IF NOT EXISTS schedules_assigned_professor_idx
  ON public.schedules(professor_id,semester);
CREATE INDEX IF NOT EXISTS schedules_assigned_ta_idx
  ON public.schedules(teaching_assistant_id,semester);
NOTIFY pgrst, 'reload schema';
