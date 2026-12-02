"""Real transactional source-identity races in a disposable, isolated database."""
import argparse
import hashlib
import json
import re
from pathlib import Path
import subprocess
import time
import uuid

ROOT = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--container', required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()
CONTAINER = args.container
OUT = args.output
OUT.mkdir(mode=0o700, parents=True, exist_ok=True)
DATABASE = 'h13_source_contract_' + uuid.uuid4().hex[:12]


def command(database):
    return ['docker', 'exec', '-i', CONTAINER, 'psql', '-U', 'postgres', '-d', database, '-X', '-At', '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=sqlstate']


def run(database, sql):
    result = subprocess.run(command(database), input=sql, text=True, capture_output=True)
    if result.returncode:
        raise RuntimeError(result.stderr)
    return result.stdout


def race_statements(first_sql, second_sql, expected_error=None, context_sql=''):
    """Hold a real first transaction until the second waits on its lock."""
    first = subprocess.Popen(command(DATABASE), stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    second = None
    prefix = "BEGIN; SET LOCAL statement_timeout='8s'; SET LOCAL lock_timeout='5s'; " + context_sql
    try:
        first.stdin.write(prefix + first_sql + " SELECT 'H13_READY';\n")
        first.stdin.flush()
        while first.stdout.readline().strip() != 'H13_READY':
            if first.poll() is not None:
                raise RuntimeError('First transaction did not reach lock marker')
        second = subprocess.Popen(command(DATABASE), stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        second.stdin.write(prefix + second_sql + ' COMMIT;\n')
        second.stdin.flush()
        blocked = False
        for _ in range(30):
            waiting = run(DATABASE, "SELECT count(*) FROM pg_stat_activity WHERE datname=current_database() AND wait_event_type='Lock';")
            if int(waiting.strip()) > 0:
                blocked = True
                break
            time.sleep(0.02)
        if not blocked:
            raise RuntimeError('Second transaction did not contend on the first')
        _, first_error = first.communicate('COMMIT;\n', timeout=10)
        _, second_error = second.communicate(timeout=10)
        match = re.search(r'ERROR:\s*([A-Z0-9]{5})', second_error)
        actual_error = match.group(1) if match else None
        if first.returncode or actual_error != expected_error or ((second.returncode == 0) != (expected_error is None)):
            raise RuntimeError(f'Unexpected transaction outcomes: {first.returncode}/{second.returncode}: {first_error} {second_error}')
        return {'observed_lock_wait': True, 'second_transaction_sqlstate': actual_error or 'success'}
    finally:
        for process in [first, second]:
            if process is not None and process.poll() is None:
                process.kill()
                process.communicate(timeout=10)


state = json.loads(subprocess.run(['docker', 'inspect', CONTAINER], text=True, capture_output=True, check=True).stdout)[0]
if state['HostConfig']['NetworkMode'] != 'none' or state['HostConfig']['PortBindings']:
    raise RuntimeError('Refusing a network-accessible database container')
run('postgres', f'CREATE DATABASE {DATABASE};')
results = []
try:
    # Only the two FK dependencies are fixtures. Both private production migrations
    # below run unchanged; no mock transaction or simulated database constraint.
    run(DATABASE, 'CREATE SCHEMA auth; CREATE TABLE auth.users(id uuid PRIMARY KEY); CREATE TABLE public.colleges(id uuid PRIMARY KEY);')
    foundation = ROOT / 'supabase/migrations/20261110062933_h13_private_authority_foundation.sql'
    identity = ROOT / 'supabase/migrations/20261110121205_h13_authority_source_scope_identity.sql'
    run(DATABASE, 'BEGIN;\n' + foundation.read_text() + '\nCOMMIT;')
    user, college_a, college_b, evidence = [str(uuid.uuid4()) for _ in range(4)]
    fixture_sql = f"INSERT INTO auth.users VALUES ('{user}'); INSERT INTO public.colleges VALUES ('{college_a}'),('{college_b}'); INSERT INTO academic_authz.authority_evidence(id,evidence_reference,document_sha256,submitted_by) VALUES ('{evidence}','synthetic-race-proof',repeat('a',64),'{user}');"

    def insert(source, college, revision):
        return f"INSERT INTO academic_authz.authority_source_versions(source_id,revision,college_id,issuer_body,evidence_id,submitted_by,valid_from,valid_until) VALUES ('{source}',{revision},'{college}','Synthetic race','{evidence}','{user}','2026-01-01Z','2027-01-01Z');"

    # Existing contradictory revisions must abort the entire additive migration.
    source = str(uuid.uuid4())
    probe = subprocess.run(
        command(DATABASE),
        input='BEGIN;\n' + fixture_sql + insert(source, college_a, 1)
        + insert(source, college_b, 2) + identity.read_text() + '\nCOMMIT;',
        text=True, capture_output=True, timeout=10,
    )
    if probe.returncode == 0 or '23505' not in probe.stderr:
        raise RuntimeError('Ambiguous source backfill did not reject conflicting identities')
    restored = run(DATABASE, "SELECT to_regclass('academic_authz.authority_source_identities') IS NULL; SELECT count(*) FROM academic_authz.authority_source_versions;")
    if restored.strip().splitlines() != ['t', '0']:
        raise RuntimeError('Failed migration left partial identity schema or evidence changes')
    results.append({'scenario': 'ambiguous source backfill', 'status': 'PASS', 'sqlstate': '23505', 'partial_schema_absent': True, 'fixture_transaction_rolled_back': True})
    run(DATABASE, 'BEGIN;\n' + identity.read_text() + '\nCOMMIT;')
    run(DATABASE, fixture_sql)

    for same_college in [False, True]:
        source = str(uuid.uuid4())
        outcome = race_statements(insert(source, college_a, 1), insert(source, college_a if same_college else college_b, 2), None if same_college else '23503')
        count = int(run(DATABASE, f"SELECT count(*) FROM academic_authz.authority_source_versions WHERE source_id='{source}';").strip())
        if count != (2 if same_college else 1):
            raise RuntimeError('Incorrect committed revision count')
        results.append({'scenario': 'same-college concurrent revisions' if same_college else 'different-college concurrent first revisions', **outcome, 'committed_revisions': count, 'status': 'PASS'})
    # A requirement snapshot cannot attach to a different imported CSV revision.
    requirements = ROOT / 'supabase/migrations/20261110122435_h13_authority_decision_requirements.sql'
    source_path = 'docs/registers/AUTHORITY_DECISION_REGISTER.csv'
    digest = hashlib.sha256((ROOT / source_path).read_bytes()).hexdigest()
    run(DATABASE, "CREATE TABLE academic_authz.catalog_imports(source_path text PRIMARY KEY,sha256 text NOT NULL); INSERT INTO academic_authz.catalog_imports VALUES ('" + source_path + "',repeat('0',64));")
    probe = subprocess.run(command(DATABASE), input='BEGIN;\n' + requirements.read_text() + '\nCOMMIT;', text=True, capture_output=True, timeout=10)
    if probe.returncode == 0 or 'P0001' not in probe.stderr:
        raise RuntimeError('Mismatched source revision was not rejected')
    if run(DATABASE, "SELECT to_regclass('academic_authz.authority_decision_requirements') IS NULL;").strip() != 't':
        raise RuntimeError('Rejected source import left a partial requirement table')
    run(DATABASE, "UPDATE academic_authz.catalog_imports SET sha256='" + digest + "';")
    run(DATABASE, 'BEGIN;\n' + requirements.read_text() + '\nCOMMIT;')
    if run(DATABASE, "SELECT count(*) FROM academic_authz.authority_decision_requirements WHERE source_status='OPEN_REQUIRES_EXTERNAL_VERIFICATION' AND evidence_link='';").strip() != '21':
        raise RuntimeError('Validated source requirements were not preserved inactive')
    results.append({'scenario': 'source requirement revision binding', 'status': 'PASS', 'mismatch_sqlstate': 'P0001', 'partial_schema_absent': True, 'matching_revision_open_requirements': 21})
    # Reuse the same isolated transaction harness for pending reviewer requests.
    # The real Auth functions are copied as definitions, not mocked. Minimal FK
    # dependency tables are fixtures; this does not claim GoTrue API acceptance.
    definitions = run('postgres', "SELECT pg_get_functiondef('auth.uid()'::regprocedure)||';'; SELECT pg_get_functiondef('auth.jwt()'::regprocedure)||';';")
    run(DATABASE, "ALTER TABLE auth.users ADD deleted_at timestamptz, ADD banned_until timestamptz; ALTER TABLE public.colleges ADD is_active boolean NOT NULL DEFAULT true; CREATE TABLE auth.sessions(id uuid PRIMARY KEY,user_id uuid REFERENCES auth.users(id),not_after timestamptz); CREATE TABLE public.profiles(id uuid PRIMARY KEY REFERENCES auth.users(id),deleted_at timestamptz,is_active boolean NOT NULL DEFAULT true,is_banned boolean NOT NULL DEFAULT false);")
    run(DATABASE, definitions)
    session = str(uuid.uuid4())
    run(DATABASE, f"INSERT INTO public.profiles(id) VALUES ('{user}'); INSERT INTO auth.sessions(id,user_id,not_after) VALUES ('{session}','{user}',now()+interval '1 day');")
    workflow = ROOT / 'supabase/migrations/20261110124412_h13_pending_reviewer_requests.sql'
    run(DATABASE, 'BEGIN;\n' + workflow.read_text() + '\nCOMMIT;')
    claims = json.dumps({'sub': user, 'session_id': session})
    context = f"SELECT set_config('request.jwt.claim.sub','{user}',true); SELECT set_config('request.jwt.claims','{claims}',true);"

    def submit(key, college):
        return f"SELECT academic_authz.submit_reviewer_designation_request('{college}','DEC-001','{evidence}','{key}');"

    for conflicting in [False, True]:
        key = str(uuid.uuid4())
        outcome = race_statements(submit(key, college_a), submit(key, college_b if conflicting else college_a), '23505' if conflicting else None, context)
        counts = run(DATABASE, f"SELECT count(*),sum((SELECT count(*) FROM academic_authz.reviewer_request_events e WHERE e.request_id=r.id)) FROM academic_authz.reviewer_designation_requests r WHERE idempotency_key='{key}';").strip()
        if counts != '1|1':
            raise RuntimeError('Concurrent submission duplicated a request or audit event')
        results.append({'scenario': 'conflicting reviewer submission retry' if conflicting else 'identical concurrent reviewer submission', **outcome, 'committed_requests': 1, 'audit_events': 1, 'status': 'PASS'})
    for conflicting in [False, True]:
        key, withdrawal = str(uuid.uuid4()), str(uuid.uuid4())
        response = run(DATABASE, 'BEGIN;' + context + submit(key, college_a) + 'COMMIT;')
        ids = re.findall(r'(?m)^[0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12}$', response)
        request_id = ids[-1]
        second_key = str(uuid.uuid4()) if conflicting else withdrawal
        first_sql = f"SELECT academic_authz.withdraw_reviewer_designation_request('{request_id}',1,'{withdrawal}');"
        second_sql = f"SELECT academic_authz.withdraw_reviewer_designation_request('{request_id}',1,'{second_key}');"
        outcome = race_statements(first_sql, second_sql, '40001' if conflicting else None, context)
        result = run(DATABASE, f"SELECT state,revision,(SELECT count(*) FROM academic_authz.reviewer_request_events e WHERE e.request_id=r.id) FROM academic_authz.reviewer_designation_requests r WHERE id='{request_id}';").strip()
        if result != 'withdrawn|2|2':
            raise RuntimeError('Concurrent withdrawal lost revision/audit integrity')
        results.append({'scenario': 'conflicting concurrent reviewer withdrawal' if conflicting else 'identical concurrent reviewer withdrawal', **outcome, 'revision': 2, 'audit_events': 2, 'status': 'PASS'})
finally:
    # This name is generated here; never drop the container's original databases.
    run('postgres', f'DROP DATABASE {DATABASE};')
(OUT / 'concurrency-results.json').write_text(json.dumps({'database': DATABASE, 'database_removed': True, 'platform_dependencies': 'Minimal real Auth-user/college PK fixtures; production private migrations unchanged', 'scenarios': results}, indent=2) + '\n')
print(json.dumps(results, indent=2))
