"""Exercise live source reviewer scope on the dedicated H13 synthetic stack."""

import argparse
from functools import partial
import json
from pathlib import Path
import subprocess
import uuid

from grant_decision_intake_concurrency_test import RECORDER, RECORDER_SESSION, setup
from grant_proposal_concurrency_test import (
    ACTOR, COMMAND, DESIGNATION, EVIDENCE, REVIEWER, REVIEWER_SESSION, SESSION, identity,
    prepare_request, query, run_race,
)

PROJECT = 'HorusH13PreflightReplay'
LOCAL_COMMAND = [*COMMAND[:3], f'supabase_db_{PROJECT}', *COMMAND[4:]]
COLLEGE = 'c1370000-0000-4000-8000-000000000021'
OTHER_COLLEGE = 'c1370000-0000-4000-8000-000000000022'
UNREVIEWED_SOURCE = 'c1370000-0000-4000-8000-000000000046'
VERIFIED_SOURCE = 'c1370000-0000-4000-8000-000000000047'
REVOCATION_EVIDENCE = 'c1370000-0000-4000-8000-000000000036'
APP_EVIDENCE = 'c1370000-0000-4000-8000-000000000161'
DESIGNATION_EVIDENCE = 'c1370000-0000-4000-8000-000000000162'
ASSESSMENT_EVIDENCE = 'c1370000-0000-4000-8000-000000000163'
SOURCE_SUBMITTER = 'c1370000-0000-4000-8000-000000000001'
local_query = partial(query, command=LOCAL_COMMAND)


def review(designation=DESIGNATION):
    return (
        f"SELECT academic_authz.record_independent_source_review('{UNREVIEWED_SOURCE}',"
        f"'{designation}','{EVIDENCE}',repeat('a',64),'confirmed','{uuid.uuid4()}');"
    )


def move_reviewer(college):
    return f"UPDATE public.profiles SET college_id='{college}' WHERE id='{REVIEWER}';"


def create_separate_assessor():
    designation = uuid.uuid4()
    local_query(
        "BEGIN;\n" + identity(RECORDER, RECORDER_SESSION)
        + "INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES "
        + f"('{APP_EVIDENCE}','synthetic-assessor-application',repeat('4',64),'{RECORDER}'),"
          f"('{DESIGNATION_EVIDENCE}','synthetic-separate-designation',repeat('5',64),'{SOURCE_SUBMITTER}'),"
          f"('{ASSESSMENT_EVIDENCE}','synthetic-separate-assessment',repeat('6',64),'{RECORDER}');\n"
        + "INSERT INTO academic_authz.source_reviewer_designations"
          "(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until) "
        + f"VALUES ('{designation}',academic_authz.submit_reviewer_designation_request('{COLLEGE}',"
          f"'DEC-001','{APP_EVIDENCE}','{uuid.uuid4()}'),'{RECORDER}','{DESIGNATION_EVIDENCE}',"
          f"'{SOURCE_SUBMITTER}',now()-interval '1 minute',now()+interval '1 day');\nCOMMIT;"
    )
    return designation


def assessment(request, assessor):
    return (
        f"SELECT academic_authz.assess_permission_request('{request}',2,'{assessor}',"
        f"'{ASSESSMENT_EVIDENCE}','recommend','{uuid.uuid4()}');"
    )


def assessment_count(request):
    return f"SELECT count(*) FROM academic_authz.permission_request_assessments WHERE request_id='{request}';"


def create_source_case(expected_definition_revision, lifetime):
    # Reuse the prior synthetic evidence and related reviewer, but give each
    # terminal transition a distinct source, designation and immutable request.
    source, source_identity, designation = uuid.uuid4(), uuid.uuid4(), uuid.uuid4()
    source_request, definition, request = uuid.uuid4(), uuid.uuid4(), uuid.uuid4()
    local_query(
        "BEGIN;\n" + identity(REVIEWER, REVIEWER_SESSION)
        + "INSERT INTO academic_authz.reviewer_designation_requests "
          "(id,requester_user_id,college_id,authority_decision_code,evidence_id,idempotency_key) "
        + f"SELECT '{source_request}',requester_user_id,college_id,authority_decision_code,evidence_id,'{uuid.uuid4()}' "
          f"FROM academic_authz.reviewer_designation_requests WHERE id=(SELECT request_id FROM "
          f"academic_authz.source_reviewer_designations WHERE id='{DESIGNATION}');\n"
        + "INSERT INTO academic_authz.source_reviewer_designations "
          "(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until) "
        + f"SELECT '{designation}','{source_request}',reviewer_user_id,evidence_id,recorded_by,"
          f"clock_timestamp()-interval '1 minute',clock_timestamp()+interval '{lifetime}' "
          f"FROM academic_authz.source_reviewer_designations WHERE id='{DESIGNATION}';\n"
        + "INSERT INTO academic_authz.authority_source_versions (id,source_id,revision,college_id,issuer_body,"
          "evidence_id,submitted_by,review_status,reviewed_by,reviewed_at,decision_reference,valid_from,valid_until) "
        + f"SELECT '{source}','{source_identity}',1,college_id,issuer_body,evidence_id,submitted_by,review_status,"
          "reviewed_by,clock_timestamp(),'synthetic-separate-source',valid_from,valid_until FROM "
          f"academic_authz.authority_source_versions WHERE id='{VERIFIED_SOURCE}';\n"
        + f"SELECT academic_authz.record_independent_source_review('{source}','{designation}',"
          f"'{EVIDENCE}',repeat('a',64),'confirmed','{uuid.uuid4()}');\n"
        + identity(SOURCE_SUBMITTER, 'c1370000-0000-4000-8000-000000000011')
        + "SELECT academic_authz.record_permission_definition_revision('governance.policy.view','college',"
          f"'{COLLEGE}',{expected_definition_revision},'restricted','P2','Synthetic separate policy',"
          f"'{definition}','{source}','DEC-001');\n"
        + "COMMIT;"
    )
    definition = uuid.UUID(local_query(
        f"SELECT id FROM academic_authz.permission_definition_revisions WHERE source_version_id='{source}';"))
    local_query(
        "BEGIN;\n" + identity(ACTOR, SESSION)
        + f"SELECT academic_authz.change_own_permission_request('{request}','{definition}',"
          f"'create',0,'{uuid.uuid4()}','Synthetic separate verification',now(),now()+interval '1 hour');\n"
        + f"SELECT academic_authz.change_own_permission_request('{request}','{definition}',"
          f"'submit',1,'{uuid.uuid4()}');\nCOMMIT;"
    )
    return source, source_request, designation, request


def verify_stale_source_designation(source, request, assessor, invalidate):
    # Take a real snapshot before a separate connection commits the ending.
    # Test the old repeatable-read snapshot and then a fresh transaction.
    current = f"SELECT academic_authz.has_current_source_review('{source}','DEC-001','{COLLEGE}');"
    process = subprocess.Popen(LOCAL_COMMAND, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                               stderr=subprocess.PIPE, text=True)
    actor = identity(RECORDER, RECORDER_SESSION)
    try:
        process.stdin.write("BEGIN ISOLATION LEVEL REPEATABLE READ; SET LOCAL statement_timeout='10s';\n"
                            + actor + current + "\nSELECT 'H13_SOURCE_SNAPSHOT_READY';\n")
        process.stdin.flush()
        last = None
        while True:
            line = process.stdout.readline()
            if not line:
                raise RuntimeError(process.stderr.read())
            if line.strip() == 'H13_SOURCE_SNAPSHOT_READY':
                break
            last = line.strip()
        if last != 't':
            raise RuntimeError('Fixture source was unavailable before invalidation')
        local_query(invalidate)
        if local_query(current) != 'f':
            raise RuntimeError('A fresh session did not observe the invalidation')
        statement = assessment(request, assessor)
        _, error = process.communicate(statement + '\nCOMMIT;', timeout=12)
        if process.returncode == 0 or 'ERROR:  40001' not in error:
            raise RuntimeError(f'Stale assessment expected SQLSTATE 40001, got {error or process.returncode}')
        fresh = subprocess.run(LOCAL_COMMAND, input='BEGIN;\n'+actor+statement+'\nCOMMIT;',
                               text=True, capture_output=True, timeout=12)
        if fresh.returncode == 0 or 'ERROR:  42501' not in fresh.stderr:
            raise RuntimeError(f'Fresh assessment expected SQLSTATE 42501, got {fresh.stderr or fresh.returncode}')
        if local_query(assessment_count(request)) != '0':
            raise RuntimeError('A stale or fresh attempt committed an assessment')
    finally:
        if process.poll() is None:
            process.kill()
            process.communicate(timeout=10)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--workdir', required=True, type=Path)
    args = parser.parse_args()
    config = (args.workdir / 'supabase/config.toml').read_text().splitlines()
    if f'project_id = "{PROJECT}"' not in config:
        raise RuntimeError('Refusing to write outside the disposable H13 project')
    setup(local_query)
    assessor = create_separate_assessor()
    evidence = []

    def verify(name, first, second, isolation, sqlstate, actor, count_sql, before_commit=''):
        run_race(first, second, isolation, sqlstate, command=LOCAL_COMMAND,
                 second_identity=actor, before_commit_sql=before_commit)
        if local_query(count_sql) != '0':
            raise RuntimeError(f'{name} persisted a row after denial')
        evidence.append({'scenario': name, 'isolation': isolation, 'observed_lock_wait': True,
                         'sqlstate': sqlstate, 'written_rows': 0})

    reviewer_actor = (REVIEWER, REVIEWER_SESSION)
    review_count = ("SELECT count(*) FROM academic_authz.independent_source_reviews "
                    f"WHERE source_version_id='{UNREVIEWED_SOURCE}';")
    for isolation, sqlstate in [('READ COMMITTED','42501'),('REPEATABLE READ','40001')]:
        try:
            verify('reviewer transfer versus new source review', move_reviewer(OTHER_COLLEGE),
                   review(), isolation, sqlstate, reviewer_actor, review_count)
        finally:
            local_query(move_reviewer(COLLEGE))

        request, _ = prepare_request(local_query, assess=False)
        assertion = (
            f"SELECT academic_authz.assess_permission_request('{request}',2,'{assessor}',"
            f"'{ASSESSMENT_EVIDENCE}','recommend','{uuid.uuid4()}');"
        )
        try:
            verify('source reviewer transfer versus a different assessor', move_reviewer(OTHER_COLLEGE),
                   assertion, isolation, sqlstate, (RECORDER, RECORDER_SESSION),
                   f"SELECT count(*) FROM academic_authz.permission_request_assessments WHERE request_id='{request}';")
        finally:
            local_query(move_reviewer(COLLEGE))

    revocable_session = uuid.uuid4()
    local_query("INSERT INTO auth.sessions(id,user_id,not_after) "
                f"VALUES ('{revocable_session}','{REVIEWER}',now()+interval '1 day');")
    verify('reviewer session removal wins against a queued review',
           f"DELETE FROM auth.sessions WHERE id='{revocable_session}';", review(),
           'READ COMMITTED', '42501', (REVIEWER, str(revocable_session)), review_count)

    short_designation = uuid.uuid4()
    local_query(
        "INSERT INTO academic_authz.source_reviewer_designations"
        "(id,request_id,reviewer_user_id,evidence_id,recorded_by,valid_from,valid_until) "
        f"SELECT '{short_designation}',request_id,reviewer_user_id,evidence_id,recorded_by,"
        "clock_timestamp()-interval '1 minute',clock_timestamp()+interval '5 seconds' "
        f"FROM academic_authz.source_reviewer_designations WHERE id='{DESIGNATION}';"
    )
    verify('designation expires while review waits on its live profile',
           f"SELECT id FROM public.profiles WHERE id='{REVIEWER}' FOR UPDATE;",
           review(short_designation), 'READ COMMITTED', '42501', reviewer_actor, review_count,
           "SELECT pg_sleep(greatest(0,extract(epoch FROM ((SELECT valid_until FROM "
           "academic_authz.source_reviewer_designations "
           f"WHERE id='{short_designation}')-clock_timestamp())))+.15);")
    request, _ = prepare_request(local_query, assess=False)
    revoke = (
        'INSERT INTO academic_authz.source_reviewer_revocations(designation_id,evidence_id,recorded_by) '
        f"VALUES ('{DESIGNATION}','{REVOCATION_EVIDENCE}','{ACTOR}');"
    )
    verify_stale_source_designation(VERIFIED_SOURCE, request, assessor, revoke)
    evidence.append({'scenario': 'distinct source designation revoked before stale assessment',
                     'repeatable_read_sqlstate': '40001', 'fresh_sqlstate': '42501', 'written_rows': 0})

    source, source_request, _, request = create_source_case(1, '1 day')
    withdraw = (
        'BEGIN;\n'+identity(*reviewer_actor)
        + f"SELECT academic_authz.withdraw_reviewer_designation_request('{source_request}',1,'{uuid.uuid4()}');\nCOMMIT;"
    )
    verify_stale_source_designation(source, request, assessor, withdraw)
    evidence.append({'scenario': 'distinct source designation request withdrawn before stale assessment',
                     'repeatable_read_sqlstate': '40001', 'fresh_sqlstate': '42501', 'written_rows': 0})

    _, _, expiring_source, request = create_source_case(2, '6 seconds')
    verify('distinct source designation expires while assessment waits on its own reviewer',
           f"SELECT id FROM public.profiles WHERE id='{RECORDER}' FOR UPDATE;",
           assessment(request, assessor), 'READ COMMITTED', '42501',
           (RECORDER, RECORDER_SESSION), assessment_count(request),
           "SELECT pg_sleep(greatest(0,extract(epoch FROM ((SELECT valid_until FROM "
           "academic_authz.source_reviewer_designations "
           f"WHERE id='{expiring_source}')-clock_timestamp())))+.15);")
    print(json.dumps(evidence, indent=2))


if __name__ == '__main__':
    main()
