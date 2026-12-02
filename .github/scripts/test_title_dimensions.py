"""Reject title-to-authority inference while preserving compositional metadata."""
from pathlib import Path
import unittest

from check_authorization_catalog import CatalogViolation, read_registers
from generate_title_dimensions import MODEL_DIMENSIONS, proposed_dimensions, render_title_dimensions

ROOT = Path(__file__).resolve().parents[2]


class TitleDimensionTests(unittest.TestCase):
    def test_all_actual_source_models_are_classified_without_duplicate_title_dimensions(self):
        registers, _ = read_registers(ROOT)
        titles = registers['titles']
        dimensions = proposed_dimensions(titles)
        self.assertEqual({row['source_model_type'] for row in titles}, set(MODEL_DIMENSIONS))
        self.assertEqual({code for code, _ in dimensions}, {row['code'] for row in titles})
        self.assertEqual(len(set(dimensions)), len(dimensions))

    def test_precise_program_assignment_is_not_promoted_by_broad_source_hint(self):
        registers, _ = read_registers(ROOT)
        coordinator = next(row for row in registers['titles'] if row['code'] == 'LD13')
        self.assertEqual(coordinator['target_dimension_candidate'], 'official_appointment')
        self.assertEqual(proposed_dimensions([coordinator]), [('LD13', 'functional_assignment')])

    def test_emeritus_composition_keeps_employment_separate_from_base_rank(self):
        dimensions = proposed_dimensions([
            {'code': 'AR01', 'source_model_type': 'Academic rank'},
            {'code': 'AR06', 'source_model_type': 'Rank plus employment status'},
        ])
        self.assertEqual(dimensions, [('AR01', 'academic_rank'),
                                     ('AR06', 'academic_rank'), ('AR06', 'employment_qualifier')])

    def test_unknown_source_model_cannot_fall_back_to_office_or_grant(self):
        with self.assertRaises(CatalogViolation):
            proposed_dimensions([{'code': 'EX99', 'source_model_type': 'Unverified super-role'}])

    def test_checked_in_migration_is_reproducible_from_original_register(self):
        path = ROOT / 'supabase/migrations/20261110073150_h13_nominal_title_dimensions.sql'
        self.assertEqual(path.read_text(), render_title_dimensions(ROOT))


if __name__ == '__main__':
    unittest.main()
