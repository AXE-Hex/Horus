#!/usr/bin/env python3
"""Local-only concurrent last-seat test for S1 registration RPC."""

from __future__ import annotations

import subprocess
import sys
import threading
import uuid
from concurrent.futures import ThreadPoolExecutor


CONTAINER = "supabase_db_Horus"


def sql(statement: str, *, stdin: str | None = None) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        [
            "podman",
            "exec",
            "-i",
            CONTAINER,
            "psql",
            "-X",
            "-v",
            "ON_ERROR_STOP=1",
            "-U",
            "postgres",
            "-d",
            "postgres",
            "-At",
            "-c",
            statement,
        ],
        input=stdin,
        text=True,
        capture_output=True,
        check=False,
    )


def require_success(result: subprocess.CompletedProcess[str], label: str) -> str:
    if result.returncode:
        raise RuntimeError(f"{label} failed: {result.stderr.strip()}")
    return result.stdout.strip()


def main() -> int:
    inspect = subprocess.run(
        ["podman", "inspect", "--format", "{{.Name}}", CONTAINER],
        text=True,
        capture_output=True,
        check=False,
    )
    if inspect.returncode or inspect.stdout.strip().lstrip("/") != CONTAINER:
        print("BLOCKED: expected local Horus Supabase container is unavailable.")
        return 2

    fixture = [str(uuid.uuid4()) for _ in range(11)]
    dean, student_a, student_b, college, department, semester, group, section = fixture[:8]
    course_a, course_b, course_c = fixture[8:]
    short = uuid.uuid4().hex[:10]
    email = lambda user: f"s1-last-seat-{short}-{user[:8]}@example.invalid"

    user_values = ",\n".join(
        f"('{user}','authenticated','authenticated','{email(user)}',"
        "'{\"full_name\":\"Local concurrency fixture\"}'::jsonb)"
        for user in [dean, student_a, student_b]
    )
    course_values = ",\n".join(
        f"('{course}','{department}','S1-RACE-{short}-{index}',"
        f"'Race course {index}','مقرر اختبار {index}',3,NULL,true)"
        for index, course in enumerate([course_a, course_b, course_c], 1)
    )

    setup = f"""
BEGIN;
INSERT INTO auth.users(id,aud,role,email,raw_user_meta_data) VALUES {user_values};
INSERT INTO public.colleges(id,code,name_en,name_ar)
VALUES ('{college}','S1-RACE-{short}','S1 Race College','كلية اختبار');
INSERT INTO public.departments(id,college_id,code,name_en,name_ar)
VALUES ('{department}','{college}','S1-RACE-D-{short}','S1 Race Dept','قسم اختبار');
INSERT INTO public.semesters(id,code,name_en,name_ar,academic_year,start_date,end_date,is_active)
VALUES ('{semester}','s1-race-{short}','S1 Race','اختبار','2026-2027',
        current_date-1,current_date+30,true);
UPDATE public.profiles SET college_id='{college}',department_id='{department}'
WHERE id IN ('{dean}','{student_a}','{student_b}');
DELETE FROM public.user_roles WHERE user_id IN ('{dean}','{student_a}','{student_b}');
INSERT INTO public.user_roles(user_id,role_id)
SELECT user_id,rd.id FROM (VALUES
  ('{dean}'::uuid,'dean'),
  ('{student_a}'::uuid,'regular_student'),
  ('{student_b}'::uuid,'regular_student')
) AS fixture(user_id,code)
JOIN public.role_definitions rd ON rd.code=fixture.code;
INSERT INTO public.courses(id,department_id,code,name_en,name_ar,credit_hours,professor_id,is_active)
VALUES {course_values};
INSERT INTO public.semester_gpa(student_id,semester,semester_id,cumulative_gpa,is_official)
VALUES ('{student_a}','race-prior-a','{semester}',3.80,true),
       ('{student_b}','race-prior-b','{semester}',3.80,true);
INSERT INTO public.registration_groups(id,semester_id,college_id,name,capacity,created_by)
VALUES ('{group}','{semester}','{college}','RACE',1,'{dean}');
INSERT INTO public.registration_sections(id,group_id,name,capacity)
VALUES ('{section}','{group}','R1',1);
INSERT INTO public.registration_capacity_events(section_id,registered_count,capacity)
VALUES ('{section}',0,1);
"""

    for index, course in enumerate([course_a, course_b, course_c]):
        section_row = str(uuid.uuid4())
        subsection_row = str(uuid.uuid4())
        start_hour = 8 + index
        setup += f"""
INSERT INTO public.course_sections(id,course_id,name,semester,semester_id,max_students,registration_group_id)
VALUES ('{section_row}','{course}','RACE','s1-race-{short}','{semester}',1,'{group}');
INSERT INTO public.course_sub_sections(id,section_id,name,max_students,registration_section_id)
VALUES ('{subsection_row}','{section_row}','R1',1,'{section}');
INSERT INTO public.schedules(course_id,day,start_time,end_time,semester,semester_id,
  section_name,sub_section_name,registration_group_id,registration_section_id,
  course_section_id,course_sub_section_id)
VALUES ('{course}','monday','{start_hour:02}:00','{start_hour+1:02}:00',
  's1-race-{short}','{semester}','RACE','R1','{group}','{section}',
  '{section_row}','{subsection_row}');
"""
    setup += "COMMIT;"
    require_success(sql(setup), "local fixture setup")

    manager_sql = f"""
BEGIN;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','{dean}',true);
SELECT public.publish_registration_priority_snapshot('{semester}','{college}');
SELECT public.save_registration_window('{semester}','{college}',NULL,NULL,
  clock_timestamp()-interval '1 minute',clock_timestamp()+interval '1 hour');
COMMIT;
"""
    try:
        require_success(sql(manager_sql), "priority snapshot and window setup")
    except Exception:
        cleanup(fixture, short)
        raise

    course_array = f"ARRAY['{course_a}','{course_b}','{course_c}']::uuid[]"
    barrier = threading.Barrier(2)

    def confirm(student: str) -> subprocess.CompletedProcess[str]:
        barrier.wait()
        statement = f"""
BEGIN;
SET LOCAL ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','{student}',true);
SELECT pg_sleep(0.1);
SELECT public.confirm_student_registration('{semester}','{group}','{section}',{course_array});
COMMIT;
"""
        return sql(statement)

    try:
        with ThreadPoolExecutor(max_workers=2) as executor:
            calls = [executor.submit(confirm, student) for student in (student_a, student_b)]
            results = [call.result() for call in calls]
        successes = [result for result in results if result.returncode == 0]
        failures = [result for result in results if result.returncode != 0]
        if len(successes) != 1 or len(failures) != 1:
            raise RuntimeError(
                f"expected one success and one failure; got {len(successes)} success, "
                f"{len(failures)} failure"
            )
        if "section_full" not in failures[0].stderr:
            raise RuntimeError(
                f"losing transaction did not fail with SectionFull: {failures[0].stderr.strip()}"
            )
        counts = require_success(
            sql(
                "SELECT (SELECT count(*) FROM public.student_registrations sr "
                f"WHERE sr.registration_group_id='{group}')::text || ':' || "
                "(SELECT count(*) FROM public.student_course_registrations scr "
                f"WHERE scr.semester_id='{semester}')::text || ':' || "
                "(SELECT registered_count FROM public.registration_capacity_events "
                f"WHERE section_id='{section}')::text"
            ),
            "final capacity assertion",
        )
        if counts != "1:3:1":
            raise RuntimeError(f"expected 1 student, 3 atomic course rows, and 1/1 capacity; got {counts}")
        print("PASS: two concurrent confirmations; one success, one SectionFull; capacity 1/1; all 3 courses committed atomically.")
        return 0
    finally:
        cleanup(fixture, short)


def cleanup(fixture: list[str], short: str) -> None:
    dean, student_a, student_b, college, department, semester, group, section = fixture[:8]
    cleanup_sql = f"""
BEGIN;
DELETE FROM public.student_course_registrations WHERE student_id IN ('{student_a}','{student_b}');
DELETE FROM public.enrollments WHERE student_id IN ('{student_a}','{student_b}');
DELETE FROM public.student_registrations WHERE student_id IN ('{student_a}','{student_b}');
DELETE FROM public.registration_windows WHERE semester_id='{semester}';
DELETE FROM public.registration_priority_snapshots WHERE semester_id='{semester}';
DELETE FROM public.registration_priority_publications WHERE semester_id='{semester}';
DELETE FROM public.schedules WHERE semester_id='{semester}';
DELETE FROM public.courses WHERE code LIKE 'S1-RACE-{short}-%';
DELETE FROM public.registration_sections WHERE group_id='{group}';
DELETE FROM public.registration_groups WHERE id='{group}';
DELETE FROM public.semester_gpa WHERE student_id IN ('{student_a}','{student_b}');
DELETE FROM auth.users WHERE id IN ('{dean}','{student_a}','{student_b}');
DELETE FROM public.departments WHERE id='{department}';
DELETE FROM public.colleges WHERE id='{college}';
DELETE FROM public.semesters WHERE id='{semester}';
COMMIT;
"""
    result = sql(cleanup_sql)
    if result.returncode:
        print(f"CLEANUP ERROR: {result.stderr.strip()}", file=sys.stderr)


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as error:
        print(f"FAIL: {error}", file=sys.stderr)
        raise SystemExit(1)
