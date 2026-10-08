-- Specialization projects are read-only for clients until a separately
-- authorized project-administration backend is designed. The old FOR ALL
-- management policy also granted SELECT and bypassed the read restriction.
DROP POLICY department_projects_manage_scope ON public.department_projects;
DROP POLICY department_projects_read_scope ON public.department_projects;

REVOKE INSERT, UPDATE, DELETE ON public.department_projects
  FROM PUBLIC, anon, authenticated;
REVOKE SELECT ON public.department_projects FROM PUBLIC, anon;
GRANT SELECT ON public.department_projects TO authenticated;

CREATE POLICY department_projects_read_scope ON public.department_projects
  FOR SELECT TO authenticated
  USING (
    (SELECT auth.uid()) IS NOT NULL
    AND (SELECT public.has_permission('profiles.read'))
    AND EXISTS (
      SELECT 1
      FROM public.profiles actor
      JOIN public.user_roles assignment ON assignment.user_id = actor.id
      JOIN public.role_definitions role ON role.id = assignment.role_id
      WHERE actor.id = (SELECT auth.uid())
        AND actor.department_id = department_projects.department_id
        AND assignment.granted_at <= now()
        AND (assignment.expires_at IS NULL OR assignment.expires_at > now())
        AND role.is_active
        AND role.code IN (
          'student', 'regular_student', 'freshman', 'class_representative',
          'professor', 'lecturer', 'teaching_assistant'
        )
    )
  );

-- Keep the existing restrictive department_projects_account_boundary policy:
-- it rejects inactive, banned, deleted, and unassigned accounts for every
-- command, while this SELECT policy enforces the narrower academic scope.
