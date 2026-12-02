"""Verify the private permission revision guard with independent DB connections."""

import argparse
from pathlib import Path
from uuid import uuid4

from grant_proposal_concurrency_test import run_race
from source_reviewer_scope_concurrency_test import LOCAL_COMMAND, PROJECT, local_query


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", type=Path, required=True)
    args = parser.parse_args()
    supabase = args.workdir / "supabase"
    if f'project_id = "{PROJECT}"' not in (supabase / "config.toml").read_text().splitlines():
        raise RuntimeError("The disposable H13 test project is required")
    if (supabase / ".temp/project-ref").exists():
        raise RuntimeError("Linked Supabase projects are refused")
    fixture = (supabase / "tests/h13_permission_definition_revisions.test.sql").read_text()
    setup = fixture.split("CREATE FUNCTION pg_temp.policy_proposal", 1)[0]
    local_query(setup + "\nCOMMIT;")
    editor = "c1380000-0000-4000-8000-000000000001"
    scopes = ("government", "research", "academics")
    # Three separate academic scopes allow independent committed scenarios.
    for label, (isolation, sqlstate, advance) in zip(scopes, (
        ("READ COMMITTED", None, False),
        ("READ COMMITTED", None, True),
        ("REPEATABLE READ", "40001", True),
    ), strict=True):
        college, current, newer = (uuid4() for _ in range(3))
        local_query(
            f"INSERT INTO public.colleges(id,code,name_en,name_ar) "
            f"VALUES ('{college}','H13-REVISION-{label}','Synthetic college','Synthetic college');"
        )

        def insert(id, version):
            return (
                "INSERT INTO academic_authz.permission_definition_revisions "
                "(id,permission_key,college_id,resource_type,resource_id,revision,data_class,"
                f"risk_level,policy_notes,author_user_id,operation_id) VALUES ('{id}',"
                f"'governance.policy.view','{college}','college','{college}',{version},"
                f"'restricted','P2','Synthetic policy revision','{editor}','{uuid4()}');"
            )

        local_query(insert(current, 1))
        check = f"SELECT academic_authz.lock_current_permission_definition('{current}');"
        if advance:
            holder = insert(newer, 2) + "\nSELECT false;"
        else:
            holder = (
                "SELECT 1 FROM academic_authz.permission_definition_heads "
                f"WHERE college_id='{college}' FOR UPDATE;\nSELECT true;"
            )
        run_race(holder, check, isolation, sqlstate,
                 same_receipt=sqlstate is None, command=LOCAL_COMMAND)
        if local_query(check) != ("f" if advance else "t"):
            raise RuntimeError("Fresh read did not match the current revision")
        if advance and local_query(
            f"SELECT academic_authz.lock_current_permission_definition('{newer}');"
        ) != "t":
            raise RuntimeError("The current revision cannot be locked")
        print(f"PASS: {isolation}, revision {'advanced' if advance else 'unchanged'}")


if __name__ == "__main__":
    main()
