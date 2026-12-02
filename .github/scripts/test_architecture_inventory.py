"""Use real Git fixtures to test source coverage and path safety."""
from pathlib import Path
import csv
import subprocess
import tempfile
import unittest
from architecture_inventory import inventory, write_inventory


class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.workspace = tempfile.TemporaryDirectory()
        self.addCleanup(self.workspace.cleanup)
        self.root = Path(self.workspace.name)
        subprocess.run(['git', 'init', '-q', str(self.root)], check=True)

    def source(self, relative, content='source'):
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content)
        return path

    def test_platform_ci_and_root_config_are_not_excluded_as_binary(self):
        paths = ['ios/Runner/Info.plist', 'ios/Runner.xcodeproj/project.pbxproj',
                 'macos/Runner/Release.entitlements', 'android/gradle.properties',
                 'linux/runner/main.cc', '.github/CODEOWNERS', '.githooks/pre-commit',
                 '.gitignore', 'pubspec.lock', 'lib/core/config.dart',
                 'scripts/database/integrity_audit.sql', 'ios/Runner/en.lproj/InfoPlist.strings',
                 'build.yaml', 'test_driver/app.dart', 'tool/browser.mjs',
                 'assets/translations/en.i18n.json', 'assets/academic_catalog.json',
                 'lib/features/build/domain/course.dart']
        for path in paths:
            self.source(path)
        rows = {row['path']: row for row in inventory(self.root)}
        for path in paths:
            with self.subTest(path=path):
                self.assertEqual(rows[path]['classification'], 'FIRST_PARTY_SOURCE_OR_CONFIG')
                self.assertEqual(rows[path]['status'], 'NOT_YET_INSPECTED')

    def test_native_generated_and_vendor_paths_do_not_inflate_first_party_scope(self):
        self.source('.gitignore', 'ios/Flutter/Generated.xcconfig\n')
        paths = {
            'linux/flutter/generated_plugin_registrant.cc': 'GENERATED_SOURCE',
            'windows/flutter/generated_plugins.cmake': 'GENERATED_SOURCE',
            'macos/Flutter/GeneratedPluginRegistrant.swift': 'GENERATED_SOURCE',
            'ios/Flutter/Generated.xcconfig': 'GENERATED_SOURCE',
            'android/gradlew': 'VENDOR_SCRIPT',
            '.github/scripts/verify_generated.py': 'FIRST_PARTY_SOURCE_OR_CONFIG',
            'test/generated_plugins.cmake': 'FIRST_PARTY_SOURCE_OR_CONFIG',
        }
        for path in paths:
            self.source(path)
        rows = {row['path']: row for row in inventory(self.root)}
        for path, classification in paths.items():
            with self.subTest(path=path):
                self.assertEqual(rows[path]['classification'], classification)
        self.assertEqual(rows['ios/Flutter/Generated.xcconfig']['git_state'], 'IGNORED')

    def test_source_and_regressions_share_feature_owner_without_merging_core(self):
        for path in ['lib/features/academic/domain/course.dart',
                     'test/features/academic/course_test.dart',
                     'lib/core/auth/auth.dart', 'lib/core/router/router.dart']:
            self.source(path)
        rows = {row['path']: row for row in inventory(self.root)}
        self.assertEqual(rows['lib/features/academic/domain/course.dart']['owner_module'],
                         rows['test/features/academic/course_test.dart']['owner_module'])
        self.assertNotEqual(rows['lib/core/auth/auth.dart']['owner_module'],
                            rows['lib/core/router/router.dart']['owner_module'])

    def test_missing_tracked_and_external_symlink_remain_visible(self):
        deleted = self.source('lib/deleted.dart')
        subprocess.run(['git', 'add', '.'], cwd=self.root, check=True)
        deleted.unlink()
        link = self.root / 'lib/external.dart'
        link.symlink_to('/outside-checkout/never-read.dart')
        rows = {row['path']: row for row in inventory(self.root)}
        self.assertEqual(rows['lib/deleted.dart']['classification'], 'MISSING_TRACKED_REVIEW')
        self.assertEqual(rows['lib/external.dart']['classification'], 'SYMLINK_REVIEW_NO_DEREFERENCE')
        self.assertTrue(rows['lib/external.dart']['sha256'])

    def test_tracked_child_under_replaced_directory_symlink_is_not_read(self):
        self.source('lib/domain/course.dart')
        subprocess.run(['git', 'add', '.'], cwd=self.root, check=True)
        original = self.root / 'lib/domain'
        original.rename(self.root / 'saved-domain')
        with tempfile.TemporaryDirectory() as external:
            Path(external, 'course.dart').write_text('OUTSIDE_CHECKOUT')
            original.symlink_to(external, target_is_directory=True)
            rows = {row['path']: row for row in inventory(self.root)}
        row = rows['lib/domain/course.dart']
        self.assertEqual(row['classification'], 'SYMLINK_ANCESTOR_REVIEW_NO_DEREFERENCE')
        self.assertEqual(row['sha256'], '')

    def test_refresh_retains_protected_hash_while_tracking_current_source(self):
        source = self.source('lib/course.dart', 'protected source')
        output = self.root / 'evidence.csv'
        write_inventory(self.root, output)
        with output.open(newline='') as stream:
            reader = csv.DictReader(stream)
            fields, rows = reader.fieldnames, list(reader)
        original = next(row for row in rows if row['path'] == 'lib/course.dart')
        original['baseline_hash'] = original['sha256']
        with output.open('w', newline='') as stream:
            writer = csv.DictWriter(stream, fieldnames=fields)
            writer.writeheader()
            writer.writerows(rows)
        source.write_text('new source')
        write_inventory(self.root, output)
        with output.open(newline='') as stream:
            refreshed = next(row for row in csv.DictReader(stream) if row['path'] == 'lib/course.dart')
        self.assertEqual(refreshed['baseline_hash'], original['sha256'])
        self.assertNotEqual(refreshed['sha256'], original['sha256'])
        self.assertEqual(refreshed['status'], 'NOT_YET_INSPECTED')

    def test_regeneration_preserves_semantic_evidence_for_removed_untracked_file(self):
        output = self.root / 'evidence.csv'
        previous = 'path,inspected,status\nlib/previous.dart,YES,VERIFIED_COMPLIANT\n'
        output.write_text(previous)
        with self.assertRaisesRegex(SystemExit, 'explicit reconciliation'):
            write_inventory(self.root, output)
        self.assertEqual(output.read_text(), previous)

    def test_generated_directories_never_override_sensitive_content_exclusion(self):
        paths = ['build/.env.local', 'android/app/build/signing.p12',
                 '.dart_tool/credentials.json', 'node_modules/key.properties']
        for relative in paths:
            self.source(relative, 'PRIVATE_TEST_VALUE')
        subprocess.run(['git', 'add', '-f', '.'], cwd=self.root, check=True)
        rows = {row['path']: row for row in inventory(self.root)}
        for relative in paths:
            with self.subTest(path=relative):
                self.assertEqual(rows[relative]['classification'], 'SENSITIVE_CONFIGURATION_REVIEW')
                self.assertEqual(rows[relative]['sha256'], '')
                self.assertEqual(rows[relative]['applicable_technologies'], 'META_OR_CLASSIFICATION_REVIEW')

    def test_ignored_source_is_included_without_build_tree_or_secret_contents(self):
        self.source('.gitignore', 'lib/local.dart\nbuild/\n.env.local\n*.p12\nandroid/key.properties\n')
        self.source('lib/local.dart')
        self.source('build/lib/cached.dart')
        for sensitive in ('.env.local', 'signing.p12', 'android/key.properties'):
            self.source(sensitive, 'PRIVATE_TEST_VALUE')
        rows = {row['path']: row for row in inventory(self.root)}
        self.assertEqual(rows['lib/local.dart']['git_state'], 'IGNORED')
        self.assertNotIn('build/lib/cached.dart', rows)
        for sensitive in ('.env.local', 'signing.p12', 'android/key.properties'):
            with self.subTest(sensitive=sensitive):
                self.assertEqual(rows[sensitive]['sha256'], '')
                self.assertEqual(rows[sensitive]['classification'], 'SENSITIVE_CONFIGURATION_REVIEW')


if __name__ == '__main__':
    unittest.main()
