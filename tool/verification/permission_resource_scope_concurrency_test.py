"""Verify exact academic ancestry row locks on the isolated H13 stack."""

import argparse
from pathlib import Path

from grant_proposal_concurrency_test import run_race
from source_reviewer_scope_concurrency_test import (
    LOCAL_COMMAND,
    PROJECT,
    local_query,
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", type=Path, required=True)
    args = parser.parse_args()
    config = args.workdir / "supabase" / "config.toml"
    if f'project_id = "{PROJECT}"' not in config.read_text().splitlines():
        raise RuntimeError("This test requires the isolated H13 stack")
    if (config.parent / ".temp" / "project-ref").exists():
        raise RuntimeError("Linked Supabase workdirs are refused")

    test_dir = config.parent / "tests"
    fixture = (test_dir / "h13_private_academic_ancestry.test.sql").read_text()
    inserts = fixture.split("INSERT INTO public.colleges", 1)[1].split(
        "SELECT extensions.is", 1
    )[0]
    prefix = "c1350000-0000-4000-8000-0000000000"
    college_a, college_b = prefix + "01", prefix + "02"
    course, subsection, department_a = college_a, prefix + "41", prefix + "11"
    check = (
        "SELECT academic_authz.lock_permission_resource_scope"
        f"('course_sub_section','{subsection}','{college_b}');"
    )
    course_row = f"FROM public.courses WHERE id='{course}'"
    local_query("BEGIN; INSERT INTO public.colleges" + inserts + "COMMIT;")
    try:
        run_race(
            f"SELECT 1 {course_row} FOR UPDATE; SELECT true;",
            check, "READ COMMITTED", None, same_receipt=True, command=LOCAL_COMMAND,
        )
        print("PASS: a held ancestor row serialized the scope check")
        move = (
            f"UPDATE public.courses SET department_id='{department_a}' WHERE id='{course}';"
        )
        restore = (
            f"UPDATE public.courses SET department_id='{prefix}12' WHERE id='{course}';"
        )
        for isolation, sqlstate in (("READ COMMITTED", None), ("REPEATABLE READ", "40001")):
            run_race(
                move + " SELECT false;", check, isolation, sqlstate,
                same_receipt=sqlstate is None, command=LOCAL_COMMAND,
            )
            if local_query(check) != "f":
                raise RuntimeError("The scope check still accepts a former college")
            local_query(restore)
            print(f"PASS: {isolation} rejects stale ancestry after a college change")
    finally:
        local_query(
            "BEGIN;"
            f"DELETE FROM public.course_sub_sections WHERE id='{subsection}';"
            f"DELETE FROM public.course_sections WHERE id='{prefix}31';"
            f"DELETE FROM public.courses WHERE id='{course}';"
            f"DELETE FROM public.departments WHERE id IN ('{department_a}','{prefix}12');"
            f"DELETE FROM public.colleges WHERE id IN ('{college_a}','{college_b}');"
            "COMMIT;"
        )


if __name__ == "__main__":
    main()
