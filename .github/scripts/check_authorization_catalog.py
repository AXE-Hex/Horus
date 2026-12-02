#!/usr/bin/env python3
"""Validate H13 source registers without granting or migrating any permission.

The supplied registers are proposed catalog inputs, not runtime policy. This
validator deliberately fails closed if their inactive baseline is widened.
"""
import argparse
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import re

REGISTERS = {
    'permissions': ('PERMISSION_POLICY_MATRIX_443.csv', 443, 'permission_key'),
    'titles': ('TITLE_NORMALIZATION_MATRIX_140.csv', 140, 'code'),
    'legacy': ('LEGACY_PERMISSION_CROSSWALK_30.csv', 30, 'legacy_key'),
    'tests': ('PERMISSION_TEST_REQUIREMENTS_1772.csv', 1772, 'test_id'),
    'authority': ('AUTHORITY_DECISION_REGISTER.csv', 21, 'id'),
    'templates': ('PERMISSION_TEMPLATE_PROPOSALS.csv', 23, 'template_code'),
    'resource_roles': ('HORUS_RESOURCE_LOCAL_ROLES_48_CANDIDATES.csv', 48, 'id'),
    'ui': ('HORUS_AUTHORIZATION_UI_PERMISSION_COVERAGE_443_PLUS_CANDIDATES.csv', 453, 'permission_key'),
}
SCENARIOS = {
    'CROSS_SCOPE': 'DENY', 'REVOKED': 'DENY', 'UNVERIFIED_SOURCE': 'DENY',
    'AUTHORIZED_CONTEXT': 'ALLOW_ONLY_AFTER_POLICY_ENABLED',
}
TEST_COLUMNS = {
    'CROSS_SCOPE': 'wrong_scope_test_id', 'REVOKED': 'revoked_test_id',
    'UNVERIFIED_SOURCE': 'unverified_source_test_id',
    'AUTHORIZED_CONTEXT': 'positive_test_id',
}


class CatalogViolation(ValueError):
    """Source data cannot safely enter the inactive H13 catalog."""


def require(condition, explanation):
    if not condition:
        raise CatalogViolation(explanation)


def key_set(cell):
    return {key.strip() for key in re.split(r'[,|]', cell) if key.strip()}


def read_registers(root):
    registers, sources = {}, []
    for label, (name, count, unique_column) in REGISTERS.items():
        path = root / 'docs/registers' / name
        with path.open(encoding='utf-8-sig', newline='') as stream:
            rows = list(csv.DictReader(stream))
        require(len(rows) == count, f'{label}: expected {count} rows')
        require(all(None not in row and None not in row.values() for row in rows),
                f'{label}: malformed CSV row')
        identifiers = [row[unique_column] for row in rows]
        require(all(identifiers) and len(set(identifiers)) == count,
                f'{label}: missing or duplicate {unique_column}')
        registers[label] = rows
        sources.append({'path': str(path.relative_to(root)), 'rows': count,
                        'sha256': hashlib.sha256(path.read_bytes()).hexdigest()})
    return registers, sources


def require_fields(rows, expected, label):
    for row in rows:
        for column, value in expected.items():
            require(row[column] == value, f'{label}: unsafe {column}')


def validate_baseline(registers):
    permissions = registers['permissions']
    require(len({row['domain'] for row in permissions}) == 28,
            'permissions: expected 28 domains')
    require_fields(permissions, {
        'activation': 'DISABLED_UNTIL_RECONCILED', 'authority_source': 'NOT_VERIFIED',
        'delegable': 'FALSE', 'allow_ancestor_scopes': 'FALSE',
        'default_decision': 'DENY', 'max_grant_seconds': '0',
        'risk_status': 'PROVISIONAL_UNREVIEWED',
    }, 'permissions')
    require_fields(registers['titles'], {
        'activation': 'DISABLED_UNTIL_SOURCE_APPROVAL', 'auto_grants': 'NEVER',
        'is_official': 'UNVERIFIED',
    }, 'titles')
    require_fields(registers['resource_roles'], {
        'status': 'PROPOSED_UNAPPROVED',
        'role_kind': 'RESOURCE_SCOPED_ASSIGNMENT_NOT_ACADEMIC_RANK',
    }, 'resource_roles')
    require_fields(registers['authority'], {
        'status': 'OPEN_REQUIRES_EXTERNAL_VERIFICATION', 'evidence_link': '',
    }, 'authority')
    for row in permissions:
        require(re.fullmatch(r'[a-z][a-z0-9_]*(\.[a-z][a-z0-9_]*)+', row['permission_key']),
                'permissions: invalid machine key')
        require(all(row[column].strip() for column in (
            'domain', 'operation_description', 'baseline_risk_hint', 'candidate_resource_scope')),
                'permissions: missing policy metadata')


def validate_test_links(registers):
    policies = {row['permission_key']: row for row in registers['permissions']}
    scenarios = Counter()
    for row in registers['tests']:
        key, scenario = row['permission_key'], row['scenario']
        require(key in policies and scenario in SCENARIOS, 'tests: unknown key/scenario')
        require(row['expected'] == SCENARIOS[scenario], 'tests: unsafe expected decision')
        require(row['domain'] == policies[key]['domain'], 'tests: wrong domain')
        require(row['test_id'] == f'{key}::{scenario}', 'tests: broken requirement reference')
        suffix = {'CROSS_SCOPE': 'CROSS_SCOPE', 'REVOKED': 'REVOKED',
                  'UNVERIFIED_SOURCE': 'SOURCE', 'AUTHORIZED_CONTEXT': 'ALLOW'}[scenario]
        policy_alias = f"PERM-{int(policies[key]['index']):03d}-{suffix}"
        require(policies[key][TEST_COLUMNS[scenario]] == policy_alias,
                'tests: broken policy/test alias')
        scenarios[(key, scenario)] += 1
    require(all(scenarios[(key, scenario)] == 1 for key in policies for scenario in SCENARIOS),
            'tests: require exactly four independent scenarios per key')


def validate_candidates(registers):
    baseline = {row['permission_key'] for row in registers['permissions']}
    ui_baseline = {row['permission_key'] for row in registers['ui'] if row['source_kind'] == 'BASELINE_443'}
    candidates = {row['permission_key'] for row in registers['ui'] if row['source_kind'] == 'CANDIDATE_10_INACTIVE'}
    require(ui_baseline == baseline and len(candidates) == 10 and not baseline & candidates,
            'ui: baseline/candidate partition differs')
    for row in registers['ui']:
        expected = ('DISABLED_UNTIL_RECONCILED' if row['permission_key'] in baseline
                    else 'CANDIDATE_INACTIVE_PENDING_APPROVAL')
        require(row['permission_activation'] == expected, 'ui: candidate activation')
        require(row['approved_authority_source'] == 'NOT_VERIFIED', 'ui: unapproved authority')
    known_keys = baseline | candidates
    for row in registers['templates']:
        require(row['status'] == 'PROPOSAL_NOT_APPROVED' and
                row['automatically_activated'] == 'FALSE' and
                row['max_duration_seconds'] == '0' and not row['approval_evidence'],
                'templates: proposal cannot issue rights')
        actions = key_set(row['proposed_actions'])
        require(key_set(row['missing_keys']) == actions - known_keys,
                'templates: unresolved keys must be explicit')
        require(key_set(row['verified_keys']) == actions & known_keys,
                'templates: verified_keys means catalog existence only')
    for row in registers['resource_roles']:
        require(key_set(row['matching_existing_v13_keys']) <= baseline,
                'resource_roles: unregistered proposed permission')
    for row in registers['legacy']:
        require(row['auto_equivalence'] == 'FORBIDDEN' and row['verified'] == 'FALSE'
                and row['legacy_access_until_cutover'] == 'PRESERVE_EXISTING_GUARDS',
                'legacy: automatic permission widening is forbidden')
        require(key_set(row['unresolved_key_candidates']) ==
                key_set(row['candidate_target_keys']) - known_keys,
                'legacy: unresolved keys must be explicit')
    return candidates


def validate_source_documents(root, registers, candidates):
    master_path = root / 'docs/specs/HORUS_ACADEMIC_AUTHORIZATION_V1_3_IMPLEMENTATION_READY.md'
    master = master_path.read_text()
    title_rows = {row.split('|')[1].strip(): row for row in master.splitlines()
                  if re.match(r'^\| (?:BT|LD|AR|AS|AD|ST|CM|SP|EX)\d{2} \|', row)}
    for row in registers['titles']:
        require(row['code'] in title_rows and row['arabic'] in title_rows[row['code']]
                and row['english'] in title_rows[row['code']], 'titles: bilingual source mismatch')
    section = master.split('## 4. Complete canonical permission inventory', 1)[1].split('## 5.', 1)[0]
    permission_rows = {line.split('|')[1].strip(): line.split('|') for line in section.splitlines()
                       if re.match(r'^\| [a-z][a-z_.]+ \|', line)}
    require(set(permission_rows) == {row['permission_key'] for row in registers['permissions']},
            'permissions: master/register keys differ')
    for row in registers['permissions']:
        cells = permission_rows[row['permission_key']]
        require(cells[2].strip() == row['operation_description'] and
                cells[3].strip() == row['baseline_risk_hint'], 'permissions: source semantics differ')
    candidate_section = master.split('### 0.4 Candidate additions', 1)[1].split('### 0.5', 1)[0]
    require(set(re.findall(r'^\| `([^`]+)` \|', candidate_section, re.M)) == candidates,
            'candidates: master/register keys differ')
    draft = (root / 'docs/specs/HORUS_ACADEMIC_AUTHORIZATION_V1_3_1_EXTENDED_RESOURCE_ROLES_DRAFT.md').read_text()
    require(master.strip() in draft, 'draft: preserved v1.3 source differs')


def validate_catalog(root):
    registers, sources = read_registers(root)
    validate_baseline(registers)
    validate_test_links(registers)
    candidates = validate_candidates(registers)
    validate_source_documents(root, registers, candidates)
    unresolved = {row['legacy_key']: sorted(key_set(row['unresolved_key_candidates']))
                  for row in registers['legacy'] if row['unresolved_key_candidates']}
    return {
        'status': 'PASS', 'scope': 'Source catalog integrity only; no runtime authorization certified',
        'sources': sources, 'permission_domains': 28, 'inactive_candidates': sorted(candidates),
        'unresolved_legacy_targets': unresolved,
        'test_identifier_mapping': [
            {'requirement_id': row['test_id'], 'permission_key': row['permission_key'],
             'policy_alias': next(policy[TEST_COLUMNS[row['scenario']]]
                                  for policy in registers['permissions']
                                  if policy['permission_key'] == row['permission_key'])}
            for row in registers['tests']],
        'open_authority_decisions': [row['id'] for row in registers['authority']
                                     if row['status'] == 'OPEN_REQUIRES_EXTERNAL_VERIFICATION'],
        'notes': ['1772 entries are test requirements, not executed database tests.',
                  'Template verified_keys denotes key existence, not institutional approval.',
                  'Resource-role labels never create assignments or grants.'],
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--output', type=Path)
    args = parser.parse_args()
    try:
        report = validate_catalog(args.root)
    except (CatalogViolation, OSError, KeyError, ValueError) as error:
        parser.exit(1, f'Authorization catalog validation failed: {error}\n')
    if args.output:
        args.output.write_text(json.dumps(report, indent=2) + '\n')
    print('H13 source catalog validated; all proposed privileges remain inactive.')


if __name__ == '__main__':
    main()
