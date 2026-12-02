"""Check conditional scope mapping, including pure contracts and SQL artifacts."""
import unittest
from architecture_scope import technology_scopes, rule_groups, rule_group_rows


class ScopeTests(unittest.TestCase):
    def test_runtime_and_test_contracts_map_to_actual_technology_scopes(self):
        scenarios = [
            ('lib/features/academic/domain/course.dart', 'class Course {}', {'T01'}),
            ('assets/translations/en.i18n.json', '{}', {'T04'}),
            ('supabase/migrations/fix.sql', 'select auth.uid();', {'T07', 'T09'}),
            ('lib/chat.dart', "import 'package:flutter_riverpod/flutter_riverpod.dart';", {'T01', 'T02'}),
            ('lib/media.dart', 'client.storage.from(bucket).createSignedUrl(path, 60);', {'T01', 'T08', 'T10'}),
        ]
        for relative, source, expected in scenarios:
            with self.subTest(relative=relative):
                self.assertEqual(set(technology_scopes(relative, source)), expected)

    def test_rule_groups_reference_real_ids_without_certifying_context_examples(self):
        rules = [
            {'rule_id': 'ROOT-1', 'source': 'AGENTS.md', 'classification': 'MANDATORY'},
            {'rule_id': 'STATE-1', 'source': 'docs/ai/frontend/RIVERPOD.md', 'classification': 'CONDITIONAL_MANDATORY'},
            {'rule_id': 'EXAMPLE-1', 'source': 'docs/ai/frontend/RIVERPOD.md', 'classification': 'CONTEXT_OR_EXAMPLE'},
        ]
        rows = list(rule_group_rows(iter(rules)))
        self.assertIn('BASE', rule_groups('test/widget.dart', ['T01', 'T02']))
        self.assertIn('TEST', rule_groups('test/widget.dart', ['T01', 'T02']))
        self.assertEqual({row['rule_id'] for row in rows}, {'ROOT-1', 'STATE-1'})
        self.assertTrue(all('REVIEW_PENDING' in row['verification'] for row in rows))


if __name__ == '__main__':
    unittest.main()
