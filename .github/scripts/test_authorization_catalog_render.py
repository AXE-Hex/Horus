"""Protect SQL rendering and source validation at the catalog import boundary."""
from pathlib import Path
import tempfile
import subprocess
import sys
import unittest

from generate_authorization_catalog import render_catalog, sql_text

ROOT = Path(__file__).resolve().parents[2]
MIGRATION = ROOT / 'supabase/migrations/20261110064024_h13_inactive_source_catalogs.sql'


class CatalogRenderTests(unittest.TestCase):
    def test_record_text_is_escaped_as_sql_data_not_executable_syntax(self):
        self.assertEqual(sql_text("O'Brien'); DROP TABLE public.profiles; --"),
                         "'O''Brien''); DROP TABLE public.profiles; --'")

    def test_actual_generated_snapshot_matches_every_validated_source(self):
        self.assertEqual(MIGRATION.read_text(), render_catalog(ROOT))

    def test_renderer_refuses_overwriting_existing_migration_history(self):
        with tempfile.TemporaryDirectory(prefix='horus-catalog-render-') as directory:
            target = Path(directory) / 'protected.sql'
            target.write_text('protected migration history')
            completed = subprocess.run(
                [sys.executable, str(ROOT / '.github/scripts/generate_authorization_catalog.py'),
                 str(target), '--root', str(ROOT)], capture_output=True, text=True)
            self.assertNotEqual(completed.returncode, 0)
            self.assertIn('Refusing to overwrite history', completed.stderr)
            self.assertEqual(target.read_text(), 'protected migration history')


if __name__ == '__main__':
    unittest.main()
