"""Verify that H13 grant preparation rechecks the recorded assessor at write time."""

import argparse
from functools import partial
import json
from pathlib import Path
import uuid

from grant_decision_intake_concurrency_test import (
    RECORDER,
    RECORDER_SESSION,
    attach,
    prepare_proposal,
    setup,
)
from grant_proposal_concurrency_test import (
    ACTOR,
    COMMAND,
    REVIEWER,
    SESSION,
    prepare_request,
    query,
    run_race,
)

PROJECT = "HorusGrantAssessorVerify"
LOCAL_COMMAND = [*COMMAND[:3], f"supabase_db_{PROJECT}", *COMMAND[4:]]
COLLEGE = "c1370000-0000-4000-8000-000000000021"
OTHER_COLLEGE = "c1370000-0000-4000-8000-000000000022"
local_query = partial(query, command=LOCAL_COMMAND)


def move_assessor(college):
    return (
        f"UPDATE public.profiles SET college_id='{college}', department_id=NULL "
        f"WHERE id='{REVIEWER}';"
    )


def set_assessor_ban(until):
    return f"UPDATE auth.users SET banned_until={until} WHERE id='{REVIEWER}';"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", required=True, type=Path)
    args = parser.parse_args()
    config = (args.workdir / "supabase/config.toml").read_text().splitlines()
    if f'project_id = "{PROJECT}"' not in config:
        raise RuntimeError("Refusing to write outside the dedicated synthetic assessor project")
    setup(local_query)
    evidence = []

    for isolation, sqlstate in [("READ COMMITTED", "42501"), ("REPEATABLE READ", "40001")]:
        request, _ = prepare_request(local_query)
        proposal_write = (
            "SELECT academic_authz.record_own_permission_grant_proposal("
            f"'{request}',2,'{uuid.uuid4()}');"
        )
        try:
            run_race(move_assessor(OTHER_COLLEGE), proposal_write, isolation,
                     sqlstate, command=LOCAL_COMMAND, second_identity=(ACTOR, SESSION))
            count = local_query(
                "SELECT count(*) FROM academic_authz.permission_grant_proposals "
                f"WHERE request_id='{request}';"
            )
            if count != "0":
                raise RuntimeError("A queued proposal used a transferred assessor")
            evidence.append({"scenario": "assessor college transfer versus new proposal",
                             "isolation": isolation, "observed_lock_wait": True,
                             "sqlstate": sqlstate, "written_rows": 0})
        finally:
            local_query(move_assessor(COLLEGE))

    for isolation, sqlstate in [("READ COMMITTED", "42501"), ("REPEATABLE READ", "40001")]:
        _, _, proposal = prepare_proposal(local_query)
        try:
            run_race(set_assessor_ban("clock_timestamp()+interval '1 hour'"),
                     attach(proposal, uuid.uuid4()), isolation, sqlstate,
                     command=LOCAL_COMMAND, second_identity=(RECORDER, RECORDER_SESSION))
            count = local_query(
                "SELECT count(*) FROM academic_authz.grant_decision_intake_events "
                f"WHERE proposal_id='{proposal}';"
            )
            if count != "0":
                raise RuntimeError("Queued decision evidence used a banned assessor")
            evidence.append({"scenario": "assessor Auth ban versus outcome evidence",
                             "isolation": isolation, "observed_lock_wait": True,
                             "sqlstate": sqlstate, "written_rows": 0})
        finally:
            local_query(set_assessor_ban("NULL"))

    print(json.dumps(evidence, indent=2))


if __name__ == "__main__":
    main()
