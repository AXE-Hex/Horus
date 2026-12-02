"""Check private H13 assessment scope and expiry using real PostgreSQL locks."""

import argparse
from functools import partial
import json
from pathlib import Path
import uuid

from grant_decision_intake_concurrency_test import REVOCATION_EVIDENCE, setup
from grant_proposal_concurrency_test import (
    ACTOR,
    COMMAND,
    DESIGNATION,
    EVIDENCE,
    REVIEWER,
    REVIEWER_SESSION,
    identity,
    prepare_request,
    query,
    run_race,
)

PROJECT = "HorusH13Assessment"
LOCAL_COMMAND = [*COMMAND[:3], f"supabase_db_{PROJECT}", *COMMAND[4:]]
LOCAL_QUERY = partial(query, command=LOCAL_COMMAND)
COLLEGE = "c1370000-0000-4000-8000-000000000021"
OTHER_COLLEGE = "c1370000-0000-4000-8000-000000000022"


def change_college(college):
    return f"UPDATE public.profiles SET college_id='{college}' WHERE id='{REVIEWER}';"


def assessment(request, operation, *, designation=DESIGNATION):
    return (
        f"SELECT academic_authz.assess_permission_request('{request}',2,'{designation}',"
        f"'{EVIDENCE}','recommend','{operation}');"
    )


def assess(statement):
    return LOCAL_QUERY("BEGIN;\n" + identity(REVIEWER, REVIEWER_SESSION) + statement + "\nCOMMIT;")


def assessment_count(request):
    return int(LOCAL_QUERY(
        f"SELECT count(*) FROM academic_authz.permission_request_assessments WHERE request_id='{request}';"
    ))


def verify_wait(name, request, preceding_write, statement, expected, rows, *,
                isolation="READ COMMITTED", session=REVIEWER_SESSION, before_commit_sql=""):
    run_race(
        preceding_write, statement, isolation, expected, command=LOCAL_COMMAND,
        second_identity=(REVIEWER, session), before_commit_sql=before_commit_sql,
    )
    actual = assessment_count(request)
    if actual != rows:
        raise RuntimeError(f"{name}: expected {rows} assessment receipts, found {actual}")
    return {
        "scenario": name, "isolation": isolation, "observed_lock_wait": True,
        "result": expected or "success", "persisted_receipts": actual,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", type=Path, required=True)
    args = parser.parse_args()
    config = (args.workdir / "supabase/config.toml").read_text().splitlines()
    if f'project_id = "{PROJECT}"' not in config:
        raise RuntimeError("Refusing to write outside the dedicated synthetic assessment project")
    setup(LOCAL_QUERY)

    results = []
    for isolation, expected in (("READ COMMITTED", "42501"), ("REPEATABLE READ", "40001")):
        request, _ = prepare_request(LOCAL_QUERY, assess=False)
        results.append(verify_wait(
            "reviewer transfer precedes assessment", request, change_college(OTHER_COLLEGE),
            assessment(request, uuid.uuid4()), expected, 0, isolation=isolation,
        ))
        LOCAL_QUERY(change_college(COLLEGE))

    request, _ = prepare_request(LOCAL_QUERY, assess=False)
    statement = assessment(request, uuid.uuid4())
    assess(statement)
    results.append(verify_wait(
        "reviewer transfer precedes identical retry", request, change_college(OTHER_COLLEGE),
        statement, "42501", 1,
    ))
    results.append(verify_wait(
        "current scope permits identical retry", request, change_college(COLLEGE),
        statement, None, 1,
    ))

    request, _ = prepare_request(LOCAL_QUERY, assess=False)
    session = uuid.uuid4()
    LOCAL_QUERY(
        f"INSERT INTO auth.sessions(id,user_id,not_after) VALUES ('{session}','{REVIEWER}',"
        "clock_timestamp()+interval '1 hour');"
    )
    results.append(verify_wait(
        "session deletion still denies pending assessment", request,
        f"DELETE FROM auth.sessions WHERE id='{session}';",
        assessment(request, uuid.uuid4()), "42501", 0, session=session,
    ))

    request, _ = prepare_request(LOCAL_QUERY, assess=False)
    short_designation = uuid.uuid4()
    LOCAL_QUERY(
        "INSERT INTO academic_authz.source_reviewer_designations "
        "(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until) "
        f"SELECT '{short_designation}',request_id,reviewer_user_id,evidence_id,recorded_by,"
        f"clock_timestamp()-interval '1 day',clock_timestamp()+interval '5 seconds' "
        f"FROM academic_authz.source_reviewer_designations WHERE id='{DESIGNATION}';"
    )
    results.append(verify_wait(
        "designation expires while assessment is waiting", request,
        f"SELECT id FROM public.profiles WHERE id='{REVIEWER}' FOR UPDATE;",
        assessment(request, uuid.uuid4(), designation=short_designation), "42501", 0,
        before_commit_sql=(
            "SELECT pg_sleep(greatest(0,extract(epoch FROM (valid_until-clock_timestamp()))) + 0.1) "
            f"FROM academic_authz.source_reviewer_designations WHERE id='{short_designation}';"
        ),
    ))

    request, _ = prepare_request(LOCAL_QUERY, assess=False)
    results.append(verify_wait(
        "designation revocation defeats stale assessor", request,
        "INSERT INTO academic_authz.source_reviewer_revocations(designation_id,evidence_id,recorded_by) "
        f"VALUES ('{DESIGNATION}','{REVOCATION_EVIDENCE}','{ACTOR}');",
        assessment(request, uuid.uuid4()), "40001", 0, isolation="REPEATABLE READ",
    ))
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
