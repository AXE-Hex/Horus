"""Exercise H13 source-restriction fencing in a disposable synthetic project."""

import argparse
from dataclasses import dataclass
from functools import partial
import json
from pathlib import Path
import subprocess
import uuid

from grant_decision_intake_concurrency_test import (
    RECORDER,
    RECORDER_SESSION,
    REVOCATION_EVIDENCE,
    attach,
    prepare_proposal,
    setup,
)
from grant_proposal_concurrency_test import (
    ACTOR,
    COMMAND,
    DESIGNATION,
    EVIDENCE,
    REVIEWER,
    REVIEWER_SESSION,
    SESSION,
    identity,
    prepare_request,
    query,
    run_race,
)

PROJECT = "HorusH13SourceRestriction"
LOCAL_COMMAND = [*COMMAND[:3], f"supabase_db_{PROJECT}", *COMMAND[4:]]
SOURCE = "c1370000-0000-4000-8000-000000000047"
APPLICANT = (ACTOR, SESSION)
ASSESSOR = (REVIEWER, REVIEWER_SESSION)
EVIDENCE_RECORDER = (RECORDER, RECORDER_SESSION)
local_query = partial(query, command=LOCAL_COMMAND)


@dataclass(frozen=True)
class WriteCase:
    name: str
    actor: tuple[str, str]
    statement: str
    count_query: str
    expected_rows: str


def proposal(request):
    return (
        f"SELECT academic_authz.record_own_permission_grant_proposal('{request}',2,'{uuid.uuid4()}');"
    )


def restriction(reference, effective_at):
    return (
        "INSERT INTO academic_authz.authority_source_restrictions"
        "(source_version_id,restriction_kind,effective_at,evidence_id,recorded_by,decision_reference) "
        f"VALUES ('{SOURCE}','revoked',{effective_at},'{REVOCATION_EVIDENCE}','{ACTOR}','{reference}');"
    )


def create_cases():
    cases = []
    for is_retry in (False, True):
        label = "retry" if is_retry else "new write"
        row_count = "1" if is_retry else "0"

        request, _ = prepare_request(local_query, assess=False)
        assessment = (
            f"SELECT academic_authz.assess_permission_request('{request}',2,'{DESIGNATION}',"
            f"'{EVIDENCE}','recommend','{uuid.uuid4()}');"
        )
        cases.append(WriteCase(
            f"assessment {label}", ASSESSOR, assessment,
            f"SELECT count(*) FROM academic_authz.permission_request_assessments WHERE request_id='{request}';",
            row_count,
        ))

        request, _ = prepare_request(local_query)
        cases.append(WriteCase(
            f"proposal {label}", APPLICANT, proposal(request),
            f"SELECT count(*) FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';",
            row_count,
        ))

        _, _, proposal_id = prepare_proposal(local_query)
        cases.append(WriteCase(
            f"intake {label}", EVIDENCE_RECORDER, attach(proposal_id, uuid.uuid4()),
            f"SELECT count(*) FROM academic_authz.grant_decision_intake_events WHERE proposal_id='{proposal_id}';",
            row_count,
        ))

    for case in cases:
        if case.expected_rows == "1":
            local_query("BEGIN;\n" + identity(*case.actor) + case.statement + "\nCOMMIT;")
    return cases


def begin_snapshot(process, case):
    process.stdin.write(
        "BEGIN ISOLATION LEVEL REPEATABLE READ; SET LOCAL statement_timeout='10s';\n"
        + identity(*case.actor)
        + "SELECT revision FROM academic_authz.authority_source_restriction_revisions "
          f"WHERE source_version_id='{SOURCE}';\nSELECT 'SOURCE_SNAPSHOT_READY';\n"
    )
    process.stdin.flush()
    while True:
        line = process.stdout.readline()
        if not line:
            raise RuntimeError(process.stderr.read())
        if line.strip() == "SOURCE_SNAPSHOT_READY":
            return


def require_sqlstate(result, error, sqlstate, case):
    if result == 0 or f"ERROR:  {sqlstate}" not in error:
        raise RuntimeError(f"{case.name} expected SQLSTATE {sqlstate}, got {error or result}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--workdir", required=True, type=Path)
    args = parser.parse_args()
    config = (args.workdir / "supabase/config.toml").read_text().splitlines()
    if f'project_id = "{PROJECT}"' not in config:
        raise RuntimeError("Refusing to write outside the dedicated source-restriction test project")
    setup(local_query)
    evidence = []

    request, _ = prepare_request(local_query)
    run_race(
        restriction("synthetic-future-restriction", "clock_timestamp()+interval '30 minutes'"),
        proposal(request), "READ COMMITTED", None, command=LOCAL_COMMAND,
    )
    if local_query(
        f"SELECT count(*) FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';"
    ) != "1":
        raise RuntimeError("Future restriction incorrectly blocked the current proposal")
    evidence.append({"scenario": "future restriction waits then permits preparation",
                     "observed_lock_wait": True, "new_receipts": 1})

    cases = create_cases()
    case_sessions = []
    try:
        for case in cases:
            process = subprocess.Popen(LOCAL_COMMAND, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                                       stderr=subprocess.PIPE, text=True)
            case_sessions.append((case, process))
            begin_snapshot(process, case)

        request, _ = prepare_request(local_query)
        run_race(
            restriction("synthetic-current-revocation", "clock_timestamp()"),
            proposal(request), "READ COMMITTED", "42501", command=LOCAL_COMMAND,
        )
        if local_query(
            f"SELECT count(*) FROM academic_authz.permission_grant_proposals WHERE request_id='{request}';"
        ) != "0":
            raise RuntimeError("A waiting read-committed writer persisted a revoked proposal")
        evidence.append({"scenario": "current revocation wins under read committed",
                         "observed_lock_wait": True, "sqlstate": "42501", "new_receipts": 0})

        for case, process in case_sessions:
            _, error = process.communicate(case.statement + "\nCOMMIT;\n", timeout=12)
            require_sqlstate(process.returncode, error, "40001", case)

            fresh = subprocess.run(
                LOCAL_COMMAND, input="BEGIN;\n" + identity(*case.actor) + case.statement + "\nCOMMIT;",
                capture_output=True, text=True, timeout=12,
            )
            require_sqlstate(fresh.returncode, fresh.stderr, "42501", case)
            if local_query(case.count_query) != case.expected_rows:
                raise RuntimeError(f"{case.name} changed immutable receipt history after revocation")
            evidence.append({"scenario": case.name, "stale_snapshot_sqlstate": "40001",
                             "fresh_snapshot_sqlstate": "42501", "retained_rows": int(case.expected_rows)})
    finally:
        for _, process in case_sessions:
            if process.poll() is None:
                process.kill()
                process.communicate(timeout=10)
    print(json.dumps(evidence, indent=2))


if __name__ == "__main__":
    main()
