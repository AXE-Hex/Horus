"""Protect the immutable authority requirement import boundary."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

from generate_authority_requirements import render_authority_requirements

ROOT = Path(__file__).resolve().parents[2]
MIGRATION = ROOT / 'supabase/migrations/20261110122435_h13_authority_decision_requirements.sql'


class AuthorityRequirementRenderTests(unittest.TestCase):
    def test_sql_snapshot_matches_the_complete_validated_source(self):
        self.assertEqual(MIGRATION.read_text(), render_authority_requirements(ROOT))

    def test_cli_cannot_replace_a_nonempty_migration(self):
        with tempfile.TemporaryDirectory(prefix='horus-source-requirements-') as directory:
            target = Path(directory) / 'existing.sql'
            target.write_text('protected source history')
            result = subprocess.run([
                sys.executable, str(ROOT / '.github/scripts/generate_authority_requirements.py'),
                str(target),
            ], capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('Refusing to overwrite history', result.stderr)
            self.assertEqual(target.read_text(), 'protected source history')


if __name__ == '__main__':
    unittest.main()
