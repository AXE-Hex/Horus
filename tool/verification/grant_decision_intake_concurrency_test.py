"""Verify actual intake revision and revocation races in a local synthetic project."""

import argparse
from functools import partial
import json
from pathlib import Path
import uuid

from grant_proposal_concurrency_test import (
    ACTOR,
    COMMAND,
    DESIGNATION,
    ROOT,
    SESSION,
    identity,
    prepare_request,
    query,
    run_race,
)

PROJECT = "HorusH13DecisionIntake"
INTAKE_COMMAND = [*COMMAND[:3], f"supabase_db_{PROJECT}", *COMMAND[4:]]
RECORDER = "c1370000-0000-4000-8000-000000000003"
RECORDER_SESSION = "c1370000-0000-4000-8000-000000000013"
INTAKE_EVIDENCE = "c1370000-0000-4000-8000-000000000147"
REVOCATION_EVIDENCE = "c1370000-0000-4000-8000-000000000036"
local_query = partial(query, command=INTAKE_COMMAND)


def setup(query_runner=local_query):
    if query_runner("SELECT count(*) FROM academic_authz.permission_requests;") != "0":
        raise RuntimeError("A fresh, dedicated synthetic database is required")
    fixture = (ROOT / "supabase/tests/h13_independent_source_review.test.sql").read_text()
    review_setup = fixture.split("-- START GRANT PROPOSAL ASSERTIONS", 1)[0]
    intake_setup = fixture.split("-- START GRANT DECISION INTAKE FIXTURES", 1)[1].split(
        "-- END GRANT DECISION INTAKE FIXTURES", 1
    )[0]
    result = query_runner(review_setup + intake_setup + "\nCOMMIT;")
    if "not ok" in result:
        raise RuntimeError("The independent assessment setup failed")


def prepare_proposal(query_runner=local_query):
    request, definition = prepare_request(query_runner)
    query_runner(
        "BEGIN;\n" + identity(ACTOR, SESSION)
        + f"SELECT academic_authz.record_own_permission_grant_proposal('{request}',2,'{uuid.uuid4()}');\n"
        + "COMMIT;"
    )
    proposal_id = uuid.UUID(query_runner(
        f"SELECT id FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';"
    ))
    return request, definition, proposal_id


def attach(proposal_id, operation):
    return (
        f"SELECT academic_authz.record_grant_decision_intake('{proposal_id}',0,'{operation}',"
        f"'attach','{INTAKE_EVIDENCE}','approve');"
    )


def intake_count(proposal_id):
    return int(local_query(
        f"SELECT count(*) FROM academic_authz.grant_decision_intake_events WHERE proposal_id='{proposal_id}';"
    ))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", required=True, type=Path)
    args = parser.parse_args()
    config = (args.workdir / "supabase/config.toml").read_text().splitlines()
    if f'project_id = "{PROJECT}"' not in config:
        raise RuntimeError("Refusing to write outside the dedicated intake test project")
    setup()
    recorder_identity = (RECORDER, RECORDER_SESSION)
    applicant_identity = (ACTOR, SESSION)
    evidence = []

    def verify(name, proposal_id, first, second, isolation, sqlstate, rows, *,
               same_receipt=False, first_actor=recorder_identity, second_actor=recorder_identity):
        run_race(
            first, second, isolation, sqlstate, same_receipt=same_receipt,
            command=INTAKE_COMMAND, first_identity=first_actor, second_identity=second_actor,
        )
        actual_rows = intake_count(proposal_id)
        if actual_rows != rows:
            raise RuntimeError(f"Incorrect intake data after {name}: {actual_rows}")
        evidence.append({"scenario": name, "observed_lock_wait": True,
                         "second_result": sqlstate or "same_revision", "event_rows": actual_rows})

    for label, isolation, same_operation in [
        ("identical retries", "READ COMMITTED", True),
        ("competing revision under read committed", "READ COMMITTED", False),
        ("competing revision under repeatable read", "REPEATABLE READ", False),
    ]:
        _, _, proposal = prepare_proposal()
        first_operation = uuid.uuid4()
        second_operation = first_operation if same_operation else uuid.uuid4()
        verify(label, proposal, attach(proposal, first_operation), attach(proposal, second_operation),
               isolation, None if same_operation else "40001", 1, same_receipt=same_operation)

    request, definition, proposal = prepare_proposal()
    withdrawal = (
        f"SELECT academic_authz.change_own_permission_request('{request}',{definition},"
        f"'withdraw',2,'{uuid.uuid4()}');"
    )
    verify("applicant withdrawal wins", proposal, withdrawal, attach(proposal, uuid.uuid4()),
           "REPEATABLE READ", "40001", 0, first_actor=applicant_identity)

    _, _, proposal = prepare_proposal()
    alternate_session = uuid.uuid4()
    local_query(
        "INSERT INTO auth.sessions(id,user_id,not_after) "
        f"VALUES ('{alternate_session}','{RECORDER}',now()+interval '1 day');"
    )
    verify("recorder session revocation wins", proposal,
           f"DELETE FROM auth.sessions WHERE id='{alternate_session}' AND user_id='{RECORDER}';",
           attach(proposal, uuid.uuid4()), "READ COMMITTED", "42501", 0,
           second_actor=(RECORDER, alternate_session))

    _, _, proposal = prepare_proposal()
    verify("reviewer revocation wins", proposal,
           "INSERT INTO academic_authz.source_reviewer_revocations(designation_id,evidence_id,recorded_by) "
           f"VALUES ('{DESIGNATION}','{REVOCATION_EVIDENCE}','{ACTOR}');",
           attach(proposal, uuid.uuid4()), "REPEATABLE READ", "40001", 0,
           first_actor=applicant_identity)
    print(json.dumps(evidence, indent=2))


if __name__ == "__main__":
    main()
