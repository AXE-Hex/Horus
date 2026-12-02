#!/usr/bin/env python3
"""Inventory checkout paths without treating lexical classification as compliance."""
import argparse
import csv
import hashlib
import os
from pathlib import Path
import subprocess
from architecture_scope import technology_scopes, rule_groups, rule_group_rows

SOURCE_ROOTS = frozenset({
    'lib', 'test', 'test_driver', 'integration_test', 'tool', 'scripts', '.github', '.githooks', '.vscode',
    'supabase', 'android', 'ios', 'linux', 'macos', 'windows', 'web',
})
SOURCE_SUFFIXES = frozenset({
    '.dart', '.py', '.sh', '.sql', '.ts', '.js', '.json', '.yaml', '.yml',
    '.toml', '.mjs', '.strings', '.xcworkspacedata', '.xcsettings', '.xib', '.xml', '.kt', '.kts', '.java', '.gradle', '.properties',
    '.swift', '.h', '.hpp', '.c', '.cc', '.cpp', '.m', '.mm', '.plist',
    '.entitlements', '.xcconfig', '.pbxproj', '.storyboard', '.xcscheme',
    '.cmake', '.txt', '.html', '.css', '.rc', '.manifest',
})
GENERATED_PARTS = frozenset({
    '.dart_tool', '.gradle', '.symlinks', 'Pods', 'node_modules',
    'ephemeral', '.plugin_symlinks', '.temp', '.branches', '__pycache__', '.pub-cache', '.pub', '.build',
})
ROOT_CONFIGS = frozenset({
    '.gitignore', '.gitattributes', '.metadata', '.env.example',
    '.flutter-plugins-dependencies', 'slang.yaml', 'pubspec.yaml',
    'pubspec.lock', 'analysis_options.yaml', 'Dockerfile',
})
SOURCE_NAMES = frozenset({
    'CODEOWNERS', 'pre-commit', 'gradlew', 'gradlew.bat', 'Podfile',
    'Gemfile', 'CMakeLists.txt', 'Makefile', '.gitignore', '.metadata', 'LICENSE',
})
NATIVE_GENERATED_PATHS = frozenset({
    'android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java',
    'ios/Runner/GeneratedPluginRegistrant.h', 'ios/Runner/GeneratedPluginRegistrant.m',
    'ios/Flutter/Generated.xcconfig', 'ios/Flutter/flutter_export_environment.sh',
    'macos/Flutter/GeneratedPluginRegistrant.swift',
    'linux/flutter/generated_plugin_registrant.cc',
    'linux/flutter/generated_plugin_registrant.h', 'linux/flutter/generated_plugins.cmake',
    'windows/flutter/generated_plugin_registrant.cc',
    'windows/flutter/generated_plugin_registrant.h', 'windows/flutter/generated_plugins.cmake',
    '.flutter-plugins-dependencies',
})
VENDOR_SCRIPTS = frozenset({'android/gradlew', 'android/gradlew.bat'})
SENSITIVE_SUFFIXES = frozenset({
    '.pem', '.key', '.p12', '.pfx', '.jks', '.keystore',
    '.mobileprovision', '.provisionprofile',
})
SENSITIVE_NAMES = frozenset({'key.properties', 'credentials.json'})
FIELDS = ('path', 'file_kind', 'classification', 'owner_module', 'first_party',
          'git_state', 'sha256', 'baseline_hash', 'inspected', 'inspection_evidence',
          'applicable_technologies', 'applicable_doc_rules', 'violations',
          'actual_changes', 'reason_no_change', 'focused_tests',
          'validation_result', 'status', 'blocker')


def git_paths(root, *options):
    encoded = subprocess.check_output(['git', 'ls-files', '-z', *options], cwd=root)
    return {os.fsdecode(path) for path in encoded.split(b'\0') if path}


def classify(relative):
    path = Path(relative)
    if (path.name.startswith('.env') and path.name != '.env.example') or path.suffix in SENSITIVE_SUFFIXES or path.name in SENSITIVE_NAMES:
        return 'SENSITIVE_CONFIGURATION_REVIEW'
    platform_build = path.parts[0] in {'android', 'ios', 'linux', 'macos', 'windows'} and 'build' in path.parts[1:4]
    if path.parts[0] in {'build', 'coverage', 'outputs'} or platform_build or any(part in GENERATED_PARTS for part in path.parts):
        return 'GENERATED_OR_TOOL_OUTPUT'
    if relative in NATIVE_GENERATED_PATHS:
        return 'GENERATED_SOURCE'
    if relative in VENDOR_SCRIPTS:
        return 'VENDOR_SCRIPT'
    if relative == 'android/gradle/wrapper/gradle-wrapper.jar':
        return 'VENDOR_BINARY'
    if path.suffix == '.log':
        return 'PRIVATE_RUNTIME_LOG'
    if path.name.endswith(('.g.dart', '.freezed.dart')) or 'shared/i18n/strings' in relative:
        return 'GENERATED_SOURCE'
    if relative == 'android/local.properties':
        return 'LOCAL_MACHINE_CONFIGURATION'
    if relative == 'LICENSE':
        return 'GOVERNANCE_DOCUMENT'
    if relative.startswith('docs/audits/'):
        return 'AUDIT_EVIDENCE'
    if path.suffix in {'.zip', '.tar', '.gz', '.7z'}:
        return 'ARCHIVE'
    if path.parts[0] == 'Task_Plan':
        return 'REFERENCE_SNAPSHOT_DOCUMENTATION'
    if path.parts[0] in {'docs', 'planning'} or path.suffix == '.md':
        return 'ENGINEERING_DOCUMENTATION'
    return editable_kind(relative)


def editable_kind(relative):
    path = Path(relative)
    if relative in ROOT_CONFIGS or path.name in SOURCE_NAMES:
        return 'FIRST_PARTY_SOURCE_OR_CONFIG'
    if path.parts[0] in SOURCE_ROOTS and path.suffix in SOURCE_SUFFIXES:
        return 'FIRST_PARTY_SOURCE_OR_CONFIG'
    if len(path.parts) == 1 and path.suffix in SOURCE_SUFFIXES:
        return 'FIRST_PARTY_SOURCE_OR_CONFIG'
    if path.parts[0] == 'assets' and path.suffix in {'.json', '.yaml', '.yml'}:
        return 'FIRST_PARTY_SOURCE_OR_CONFIG'
    if path.parts[0] == 'assets' or path.suffix in {'.png', '.jpg', '.jpeg', '.svg', '.ico', '.mp4', '.wav', '.ttf', '.woff2'}:
        return 'ASSET_REVIEW'
    return 'UNCLASSIFIED_REVIEW'


def owner(relative):
    parts = Path(relative).parts
    if len(parts) > 2 and parts[0] in {'lib', 'test'}:
        if parts[1] == 'features':
            return 'feature:' + parts[2]
        if parts[1] in {'core', 'shared'}:
            return parts[1] + ':' + parts[2]
    if len(parts) > 1 and parts[0] == 'supabase':
        return 'supabase:' + parts[1]
    if len(parts) == 1:
        return 'root:configuration'
    return 'lib:bootstrap' if parts[0] == 'lib' else parts[0]


def has_linked_parent(root, path):
    return any(parent.is_symlink() for parent in reversed(path.parents)
               if parent != root and root in parent.parents)


def path_fingerprint(root, relative):
    path = root / relative
    classification = classify(relative)
    digest = ''
    if has_linked_parent(root, path):
        classification = 'SYMLINK_ANCESTOR_REVIEW_NO_DEREFERENCE'
    elif path.is_symlink():
        classification = 'SYMLINK_REVIEW_NO_DEREFERENCE'
        digest = hashlib.sha256(os.fsencode(os.readlink(path))).hexdigest()
    elif not path.exists():
        classification = 'MISSING_TRACKED_REVIEW'
    elif not path.is_file():
        classification = 'NON_REGULAR_REVIEW'
    elif classification not in {'SENSITIVE_CONFIGURATION_REVIEW', 'AUDIT_EVIDENCE', 'LOCAL_MACHINE_CONFIGURATION', 'PRIVATE_RUNTIME_LOG'}:
        with path.open('rb') as source:
            digest = hashlib.file_digest(source, 'sha256').hexdigest()
    return classification, digest


def inventory(root):
    tracked = git_paths(root, '--cached')
    untracked = git_paths(root, '--others', '--exclude-standard')
    ignored = git_paths(root, '--others', '--ignored', '--exclude-standard')
    # Include ignored source/config candidates; build caches remain bounded exclusions.
    ignored_sources = {p for p in ignored if classify(p) in {
        'FIRST_PARTY_SOURCE_OR_CONFIG', 'SENSITIVE_CONFIGURATION_REVIEW',
        'GENERATED_SOURCE', 'VENDOR_SCRIPT', 'VENDOR_BINARY', 'LOCAL_MACHINE_CONFIGURATION', 'PRIVATE_RUNTIME_LOG',
    }}
    for relative in sorted(tracked | untracked | ignored_sources):
        path = root / relative
        classification, digest = path_fingerprint(root, relative)
        technologies = []
        groups = []
        if classification in {'FIRST_PARTY_SOURCE_OR_CONFIG', 'ENGINEERING_DOCUMENTATION', 'GOVERNANCE_DOCUMENT'}:
            technologies = technology_scopes(relative, path.read_text(errors='replace'))
            groups = rule_groups(relative, technologies)
        yield {
            'path': relative, 'file_kind': path.suffix or path.name,
            'classification': classification, 'owner_module': owner(relative),
            'first_party': 'IN_SCOPE_FOR_REVIEW' if classification in {'FIRST_PARTY_SOURCE_OR_CONFIG', 'ENGINEERING_DOCUMENTATION', 'GOVERNANCE_DOCUMENT'} else 'CLASSIFIED_EXCLUSION_OR_REVIEW',
            'git_state': 'TRACKED' if relative in tracked else 'IGNORED' if relative in ignored else 'UNTRACKED',
            'sha256': digest, 'baseline_hash': '', 'inspected': 'NO_FULL_SEMANTIC_REVIEW',
            'inspection_evidence': 'Path classification only; no semantic compliance claim',
            'applicable_technologies': ';'.join(technologies) or 'META_OR_CLASSIFICATION_REVIEW',
            'applicable_doc_rules': ';'.join('GROUP:' + group for group in groups) or 'CLASSIFICATION_REVIEW',
            'violations': '', 'actual_changes': '', 'reason_no_change': '',
            'focused_tests': '', 'validation_result': 'NOT_RUN_FOR_FILE_SIGNOFF',
            'status': 'NOT_YET_INSPECTED', 'blocker': '',
        }


def write_inventory(root, output):
    prior_rows = []
    if output.exists():
        with output.open(newline='') as previous:
            prior_rows = list(csv.DictReader(previous))
        if any(row.get('inspected', 'NO_FULL_SEMANTIC_REVIEW') != 'NO_FULL_SEMANTIC_REVIEW' for row in prior_rows):
            raise SystemExit('Existing semantic evidence requires explicit reconciliation; output retained.')
    rows = list(inventory(root))
    protected_hashes = {row['path']: row.get('baseline_hash', '') for row in prior_rows}
    for row in rows:
        row['baseline_hash'] = protected_hashes.get(row['path'], '')
    with output.open('w', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=FIELDS)
        writer.writeheader()
        writer.writerows(rows)
    return len(rows)


def write_rule_groups(root, output_directory):
    with (root / 'docs/audits/preauth_architecture/DOCS_RULE_COMPLIANCE.csv').open() as source:
        groups = list(rule_group_rows(csv.DictReader(source)))
    with (output_directory / 'RULE_APPLICABILITY_GROUPS.csv').open('w', newline='') as stream:
        writer = csv.DictWriter(stream, fieldnames=('group_id', 'rule_id', 'source', 'condition', 'verification'))
        writer.writeheader()
        writer.writerows(groups)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output', type=Path, required=True)
    arguments = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    count = write_inventory(root, arguments.output)
    write_rule_groups(root, arguments.output.parent)
    print(f'Inventory: {count} unique paths; semantic review remains required.')


if __name__ == '__main__':
    main()
