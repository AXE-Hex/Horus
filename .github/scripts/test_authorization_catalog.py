"""Exercise real source ingestion and fail-closed catalog validation."""
import csv
from pathlib import Path
import shutil
import tempfile
import unittest

from check_authorization_catalog import CatalogViolation, REGISTERS, validate_catalog

ROOT = Path(__file__).resolve().parents[2]


class CatalogTests(unittest.TestCase):
    def setUp(self):
        self.workspace = tempfile.TemporaryDirectory(prefix='horus-h13-catalog-')
        self.addCleanup(self.workspace.cleanup)
        self.root = Path(self.workspace.name)
        shutil.copytree(ROOT / 'docs/registers', self.root / 'docs/registers')
        shutil.copytree(ROOT / 'docs/specs', self.root / 'docs/specs')

    def change_row(self, register, column, value):
        path = self.root / 'docs/registers' / REGISTERS[register][0]
        with path.open(encoding='utf-8-sig', newline='') as stream:
            reader = csv.DictReader(stream)
            rows, fields = list(reader), reader.fieldnames
        rows[0][column] = value
        with path.open('w', encoding='utf-8-sig', newline='') as stream:
            writer = csv.DictWriter(stream, fieldnames=fields)
            writer.writeheader()
            writer.writerows(rows)

    def test_supplied_sources_reconcile_without_activating_privileges(self):
        report = validate_catalog(self.root)
        self.assertEqual(report['status'], 'PASS')
        self.assertEqual(len(report['inactive_candidates']), 10)
        self.assertEqual(len(report['open_authority_decisions']), 21)
        self.assertEqual(len(report['test_identifier_mapping']), 1772)
        self.assertEqual(report['unresolved_legacy_targets'], {
            'courses.enroll': ['registration.request'],
            'forums.access': ['messages.conversation.view'],
            'materials.read': ['courses.materials.view'],
            'registration.review': ['registration.review'],
        })

    def test_catalog_widening_cannot_pass_intake(self):
        changes = [
            ('permissions', 'activation', 'ACTIVE'),
            ('permissions', 'delegable', 'TRUE'),
            ('permissions', 'allow_ancestor_scopes', 'TRUE'),
            ('permissions', 'max_grant_seconds', '604800'),
            ('permissions', 'default_decision', 'ALLOW'),
            ('permissions', 'authority_source', 'DEAN_TITLE'),
            ('titles', 'auto_grants', 'ALWAYS'),
            ('titles', 'is_official', 'TRUE'),
            ('resource_roles', 'status', 'ACTIVE'),
            ('templates', 'automatically_activated', 'TRUE'),
            ('legacy', 'auto_equivalence', 'ALLOWED'),
            ('authority', 'status', 'VERIFIED'),
            ('ui', 'permission_activation', 'ACTIVE'),
        ]
        for register, column, value in changes:
            with self.subTest(register=register, column=column):
                path = self.root / 'docs/registers' / REGISTERS[register][0]
                original = path.read_bytes()
                self.change_row(register, column, value)
                with self.assertRaises(CatalogViolation):
                    validate_catalog(self.root)
                path.write_bytes(original)

    def test_duplicate_permission_rejected_even_with_unchanged_row_count(self):
        self.change_row('permissions', 'permission_key', 'governance.policy.propose')
        with self.assertRaisesRegex(CatalogViolation, 'duplicate'):
            validate_catalog(self.root)

    def test_unknown_or_rebound_scenarios_cannot_certify_another_key(self):
        for column, value in [('permission_key', 'not.registered'),
                              ('scenario', 'AUTHORITY_ASSUMED'),
                              ('test_id', 'forged-id'), ('expected', 'ALLOW')]:
            with self.subTest(column=column):
                path = self.root / 'docs/registers' / REGISTERS['tests'][0]
                original = path.read_bytes()
                self.change_row('tests', column, value)
                with self.assertRaises(CatalogViolation):
                    validate_catalog(self.root)
                path.write_bytes(original)

    def test_missing_scenario_cannot_be_hidden_by_duplicate_variant(self):
        self.change_row('tests', 'test_id', 'unique-but-wrong-scenario')
        self.change_row('tests', 'scenario', 'REVOKED')
        with self.assertRaises(CatalogViolation):
            validate_catalog(self.root)

    def test_unresolved_legacy_target_cannot_be_silently_dropped(self):
        self.change_row('legacy', 'candidate_target_keys', 'invented.grant')
        with self.assertRaisesRegex(CatalogViolation, 'unresolved keys'):
            validate_catalog(self.root)

    def test_template_key_existence_is_not_authority_approval(self):
        self.change_row('templates', 'approval_evidence', 'unverified-owner-label')
        with self.assertRaisesRegex(CatalogViolation, 'proposal cannot issue'):
            validate_catalog(self.root)

    def test_resource_role_cannot_import_new_permissions_as_baseline(self):
        self.change_row('resource_roles', 'matching_existing_v13_keys', 'groups.roles.assign')
        with self.assertRaisesRegex(CatalogViolation, 'unregistered'):
            validate_catalog(self.root)

    def test_master_description_drift_cannot_pass_as_same_key(self):
        self.change_row('permissions', 'operation_description', 'Read every private conversation')
        with self.assertRaisesRegex(CatalogViolation, 'source semantics'):
            validate_catalog(self.root)

    def test_csv_truncation_cannot_silently_drop_permissions(self):
        path = self.root / 'docs/registers' / REGISTERS['permissions'][0]
        path.write_text('\n'.join(path.read_text().splitlines()[:-1]) + '\n')
        with self.assertRaisesRegex(CatalogViolation, 'expected 443'):
            validate_catalog(self.root)


if __name__ == '__main__':
    unittest.main()
