"""Declared technology/rule scopes; these are not implementation signoffs."""
from pathlib import Path
import re

TECHNOLOGY_PATTERNS = {
    'T02': r'riverpod|ProviderScope|ref\.(watch|read|listen)',
    'T03': r'go_router|GoRouter|GoRoute\(|core/(router|navigation)/|context\.(go|push)\(',
    'T04': r'slang|strings\.g\.dart|TranslationProvider|LocaleSettings|\.i18n\.json',
    'T05': r'package:flutter/material\.dart|ThemeData|ColorScheme|useMaterial3',
    'T06': r'ProviderScope|Provider(?:<|\(|\b)|ref\.(watch|read)|SupabaseClient\s+client',
    'T07': r'AuthState|AuthController|ProfileModel|auth\.uid|auth\.users|core/auth/',
    'T08': r'\.rpc\(|\.from\(|Postgrest|core/data/db_row|supabase/functions/',
    'T10': r'\.storage\b|storage\.objects|[Ss]ignedUrl|uploadBinary',
    'T11': r'RealtimeChannel|RealtimeClient|\.channel\(|onPostgresChanges|postgres_changes',
}
RULE_SOURCES = {
    'BASE': {'AGENTS.md', 'ARCHITECTURE.md', 'CODING_STANDARDS.md'},
    'META': {'TESTING.md', 'AGENT_WORKFLOW.md'},
    'T01': {'TECH_STACK.md'},
    'T02': {'RIVERPOD.md'},
    'T03': {'NAVIGATION.md', 'AUTHORIZATION_RLS.md'},
    'T04': {'LOCALIZATION.md', 'RESOURCE_OWNERSHIP.md'},
    'T05': {'DESIGN.md', 'RESOURCE_OWNERSHIP.md', 'RESPONSIVE_ACCESSIBILITY.md', 'VISUAL_REGRESSION_ACCESSIBILITY.md'},
    'T06': {'ARCHITECTURE.md', 'RIVERPOD.md'},
    'T07': {'SUPABASE.md', 'AUTHORIZATION_RLS.md', 'SECURE_DEVELOPMENT.md'},
    'T08': {'SUPABASE.md', 'SECURE_DEVELOPMENT.md'},
    'T09': {'DATABASE_MIGRATIONS.md', 'AUTHORIZATION_RLS.md', 'SECURE_DEVELOPMENT.md'},
    'T10': {'STORAGE_REALTIME.md', 'OFFLINE_SYNC_NOTIFICATIONS.md', 'SECURE_DEVELOPMENT.md'},
    'T11': {'STORAGE_REALTIME.md', 'OFFLINE_SYNC_NOTIFICATIONS.md'},
    'TEST': {'TESTING.md'},
    'OPS': {'RELIABILITY_OBSERVABILITY_RECOVERY.md'},
    'SECURITY_REVIEW': {'SECURE_DEVELOPMENT.md'},
}


def technology_scopes(relative, source):
    path = Path(relative)
    technologies = {key for key, pattern in TECHNOLOGY_PATTERNS.items()
                    if re.search(pattern, relative + '\n' + source)}
    if path.suffix == '.dart' or relative.startswith(('pubspec.', 'android/', 'ios/', 'linux/', 'macos/', 'windows/', 'web/')):
        technologies.add('T01')
    if path.suffix == '.sql':
        technologies.add('T09')
    if relative == 'supabase/config.toml':
        technologies.update({'T07', 'T08', 'T09', 'T10', 'T11'})
    return sorted(technologies)


def rule_groups(relative, technologies):
    groups = {'BASE', *technologies}
    if not technologies or Path(relative).suffix in {'.py', '.sh', '.yml', '.yaml'}:
        groups.add('META')
    if relative.startswith(('test/', 'integration_test/', 'test_driver/', '.github/')):
        groups.add('TEST')
    if set(technologies) & {'T07', 'T08', 'T09', 'T10', 'T11'}:
        groups.add('OPS')
    if relative.startswith(('.github/', 'scripts/', 'tool/', '.githooks/')):
        groups.add('SECURITY_REVIEW')
    return sorted(groups)


def rule_group_rows(rules):
    rules = tuple(rules)
    for group, sources in sorted(RULE_SOURCES.items()):
        for rule in rules:
            if Path(rule['source']).name in sources and rule['classification'] not in {'CONTEXT_OR_EXAMPLE', 'SUPERSEDED_SCOPE'}:
                yield {'group_id': group, 'rule_id': rule['rule_id'],
                       'source': rule['source'], 'condition': rule.get('scope_condition', ''),
                       'verification': 'CONDITIONAL_MAPPING_ONLY; SOURCE_APPLICABILITY_REVIEW_PENDING'}
