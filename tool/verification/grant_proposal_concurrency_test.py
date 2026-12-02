"""Exercise H13 proposal races on a freshly seeded, dedicated synthetic stack."""

import argparse
import json
from pathlib import Path
import subprocess
import time
import uuid

ROOT = Path(__file__).resolve().parents[2]
CONTAINER = "supabase_db_HorusGrantProposalRaces"
COMMAND = [
    "docker", "exec", "-i", CONTAINER, "psql", "-U", "postgres", "-d", "postgres",
    "-X", "-At", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=sqlstate",
]
ACTOR = "c1370000-0000-4000-8000-000000000004"
SESSION = "c1370000-0000-4000-8000-000000000014"
REVIEWER = "c1370000-0000-4000-8000-000000000002"
REVIEWER_SESSION = "c1370000-0000-4000-8000-000000000012"
DESIGNATION = "c1370000-0000-4000-8000-000000000073"
EVIDENCE = "c1370000-0000-4000-8000-000000000034"
FIXTURE_REQUEST = "c1370000-0000-4000-8000-000000000095"


def identity(actor, session):
    return (
        f"SELECT set_config('request.jwt.claim.sub','{actor}',true);\n"
        "SELECT set_config('request.jwt.claims',"
        f"jsonb_build_object('sub','{actor}','session_id','{session}')::text,true);\n"
    )


def query(sql, command=COMMAND):
    result = subprocess.run(command, input=sql, capture_output=True, text=True, timeout=15)
    if result.returncode:
        raise RuntimeError(result.stderr)
    return result.stdout.strip()


def prepare_request(query_runner=query, *, assess=True):
    request = uuid.uuid4()
    definition = (
        "(SELECT definition_revision_id FROM academic_authz.permission_requests "
        f"WHERE id='{FIXTURE_REQUEST}')"
    )
    sql = (
        "BEGIN;\n" + identity(ACTOR, SESSION)
        + f"SELECT academic_authz.change_own_permission_request('{request}',{definition},"
        f"'create',0,'{uuid.uuid4()}','Synthetic race',now(),now()+interval '1 hour');\n"
        + f"SELECT academic_authz.change_own_permission_request('{request}',{definition},"
        f"'submit',1,'{uuid.uuid4()}');\n"
    )
    if assess:
        sql += (
            identity(REVIEWER, REVIEWER_SESSION)
            + f"SELECT academic_authz.assess_permission_request('{request}',2,'{DESIGNATION}',"
            f"'{EVIDENCE}','recommend','{uuid.uuid4()}');\n"
        )
    query_runner(sql + "COMMIT;")
    return request, definition


def run_race(first_sql, second_sql, isolation, expected_sqlstate, same_receipt=False,
             applicant_session=SESSION, *, command=COMMAND, first_identity=None, second_identity=None,
             before_commit_sql=""):
    # Both connections use the real installed migrations and acquire PostgreSQL locks.
    first = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                             stderr=subprocess.PIPE, text=True)
    second = None
    first_identity = first_identity or (ACTOR, applicant_session)
    second_identity = second_identity or (ACTOR, applicant_session)
    settings = "SET LOCAL statement_timeout='10s'; SET LOCAL lock_timeout='8s';\n"
    try:
        first.stdin.write("BEGIN;\n" + settings + identity(*first_identity)
                          + first_sql + "\nSELECT 'H13_LOCK_HELD';\n")
        first.stdin.flush()
        first_receipt = None
        while True:
            line = first.stdout.readline()
            if not line:
                raise RuntimeError(first.stderr.read())
            if line.strip() == "H13_LOCK_HELD":
                break
            first_receipt = line.strip()
        second = subprocess.Popen(command, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                  stderr=subprocess.PIPE, text=True)
        second.stdin.write(f"BEGIN ISOLATION LEVEL {isolation};\n" + settings
                           + identity(*second_identity) + second_sql + "\nCOMMIT;\n")
        second.stdin.flush()
        for _ in range(100):
            waiting = query(
                "SELECT EXISTS (SELECT 1 FROM pg_stat_activity WHERE datname=current_database() "
                "AND wait_event_type='Lock' AND query LIKE 'SELECT academic_authz.%');", command
            )
            if waiting == "t":
                break
            if second.poll() is not None:
                raise RuntimeError("Second transaction finished before waiting on a lock")
            time.sleep(0.02)
        else:
            raise RuntimeError("The expected lock wait was not observed")
        _, first_error = first.communicate(before_commit_sql + "\nCOMMIT;\n", timeout=12)
        second_output, second_error = second.communicate(timeout=12)
        if first.returncode:
            raise RuntimeError(first_error)
        if expected_sqlstate is not None:
            if second.returncode == 0 or f"ERROR:  {expected_sqlstate}" not in second_error:
                raise RuntimeError(f"Expected SQLSTATE {expected_sqlstate}, got {second_error}")
        elif second.returncode:
            raise RuntimeError(second_error)
        if same_receipt and first_receipt not in second_output.splitlines():
            raise RuntimeError("Identical concurrent creation returned different receipts")
    finally:
        for process in (first, second):
            if process is not None and process.poll() is None:
                process.kill()
                process.communicate(timeout=10)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", type=Path, required=True)
    args = parser.parse_args()
    config = (args.workdir / "supabase/config.toml").read_text()
    if 'project_id = "HorusGrantProposalRaces"' not in config.splitlines():
        raise RuntimeError("Refusing to write outside the dedicated synthetic project")
    if query("SELECT count(*) FROM academic_authz.permission_requests;") != "0":
        raise RuntimeError("This test requires the dedicated project's fresh synthetic database")
    fixture = (ROOT / "supabase/tests/h13_independent_source_review.test.sql").read_text()
    setup, _ = fixture.split("-- START GRANT PROPOSAL ASSERTIONS", 1)
    setup_result = query(setup + "\nCOMMIT;")
    if "not ok" in setup_result:
        raise RuntimeError("Independent assessment fixture assertions failed")

    evidence = []
    for name, first_operation, isolation, sqlstate, expected_rows, expected_prerequisite in [
        ("identical retries", "propose", "READ COMMITTED", None, "1", "awaiting_institutional_approval"),
        ("withdrawal wins", "withdraw", "READ COMMITTED", "40001", "0", "stale"),
        ("withdrawal wins under repeatable read", "withdraw", "REPEATABLE READ", "40001", "0", "stale"),
        ("proposal wins before withdrawal", "propose_then_withdraw", "READ COMMITTED", None, "1", "stale"),
    ]:
        request, definition = prepare_request()
        proposal = (
            "SELECT academic_authz.record_own_permission_grant_proposal("
            f"'{request}',2,'{uuid.uuid4()}');"
        )
        withdrawal = (
            f"SELECT academic_authz.change_own_permission_request('{request}',{definition},"
            f"'withdraw',2,'{uuid.uuid4()}');"
        )
        first = withdrawal if first_operation == "withdraw" else proposal
        second = withdrawal if first_operation == "propose_then_withdraw" else proposal
        run_race(first, second, isolation, sqlstate, same_receipt=name == "identical retries")
        count = query(f"SELECT count(*) FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';")
        prerequisite = query(f"SELECT academic_authz.permission_grant_proposal_prerequisite('{request}',2);")
        if count != expected_rows or prerequisite != expected_prerequisite:
            raise RuntimeError(f"Unexpected result for {name}: {count} / {prerequisite}")
        evidence.append({"scenario": name, "observed_lock_wait": True,
                         "second_result": sqlstate or "success",
                         "proposal_rows": int(count), "prerequisite": prerequisite})
    request, _ = prepare_request()
    proposal = (
        "SELECT academic_authz.record_own_permission_grant_proposal("
        f"'{request}',2,'{uuid.uuid4()}');"
    )
    fresh_session = uuid.uuid4()
    query(
        "INSERT INTO auth.sessions(id,user_id,not_after) "
        f"VALUES ('{fresh_session}','{ACTOR}',now()+interval '1 day');"
    )
    run_race(
        f"DELETE FROM auth.sessions WHERE id='{fresh_session}' AND user_id='{ACTOR}';",
        proposal, "READ COMMITTED", "42501", applicant_session=fresh_session,
    )
    count = query(
        f"SELECT count(*) FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';"
    )
    if count != "0":
        raise RuntimeError("A revoked applicant session persisted a proposal")
    evidence.append({
        "scenario": "applicant session revocation wins",
        "observed_lock_wait": True,
        "second_result": "42501",
        "proposal_rows": int(count),
    })
    request, _ = prepare_request()
    proposal = (
        "SELECT academic_authz.record_own_permission_grant_proposal("
        f"'{request}',2,'{uuid.uuid4()}');"
    )
    run_race(
        "INSERT INTO academic_authz.source_reviewer_revocations"
        "(designation_id,evidence_id,recorded_by) "
        f"VALUES ('{DESIGNATION}','c1370000-0000-4000-8000-000000000036','{ACTOR}');",
        proposal, "REPEATABLE READ", "40001",
    )
    count = query(
        f"SELECT count(*) FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';"
    )
    if count != "0":
        raise RuntimeError("A revoked assessment reviewer supported a stale-snapshot proposal")
    evidence.append({
        "scenario": "assessment reviewer revocation wins under repeatable read",
        "observed_lock_wait": True,
        "second_result": "40001",
        "proposal_rows": int(count),
    })
    print(json.dumps(evidence, indent=2))


if __name__ == "__main__":
    main()
