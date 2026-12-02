"""Generation checks must detect drift without rejecting unrelated dirty work."""
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from verify_generated import verify_generated


class GeneratedSourceTests(unittest.TestCase):
    def setUp(self):
        self.workspace = tempfile.TemporaryDirectory()
        self.addCleanup(self.workspace.cleanup)
        self.root = Path(self.workspace.name)
        (self.root / "lib").mkdir()
        (self.root / "lib/identity.g.dart").write_text("existing local generated output")
        (self.root / "lib/screen.dart").write_text("uncommitted presentation work")

    def test_no_change_generator_accepts_existing_local_generated_work(self):
        verify_generated(self.root, [[sys.executable, "-c", "pass"]])
        self.assertEqual((self.root / "lib/screen.dart").read_text(), "uncommitted presentation work")

    def test_modified_added_or_missing_generated_output_fails_and_is_retained(self):
        for code in (
            "Path('lib/identity.g.dart').write_text('new output')",
            "Path('lib/additional.g.dart').write_text('new output')",
            "Path('lib/identity.g.dart').unlink()",
        ):
            with self.subTest(code=code), tempfile.TemporaryDirectory() as directory:
                root = Path(directory)
                (root / "lib").mkdir()
                (root / "lib/identity.g.dart").write_text("original")
                with self.assertRaisesRegex(SystemExit, "Generated source drift"):
                    verify_generated(root, [[sys.executable, "-c", "from pathlib import Path; " + code]])
                if "write_text" in code:
                    self.assertTrue(any(path.read_text() == "new output" for path in (root / "lib").glob("*.g.dart")))

    def test_failed_generator_stops_before_later_commands(self):
        with self.assertRaises(subprocess.CalledProcessError):
            verify_generated(self.root, [
                [sys.executable, "-c", "raise SystemExit(7)"],
                [sys.executable, "-c", "from pathlib import Path; Path('unexpected').touch()"],
            ])
        self.assertFalse((self.root / "unexpected").exists())
