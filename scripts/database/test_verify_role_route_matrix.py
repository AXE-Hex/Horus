"""Regression checks for local CLI rows and effective route contracts."""

import subprocess
import shutil
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts.database import verify_role_route_matrix as verifier


class LocalQueryRowsTest(unittest.TestCase):
    def route_fixture(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        root = Path(directory.name)
        shutil.copytree(verifier.ROOT / "lib/core/router", root / "lib/core/router")
        (root / "lib/core/auth").mkdir(parents=True)
        shutil.copy2(
            verifier.ROOT / "lib/core/auth/role_extensions.dart",
            root / "lib/core/auth/role_extensions.dart",
        )
        return root

    def query(self, stdout: str):
        completed = subprocess.CompletedProcess(args=[], returncode=0, stdout=stdout, stderr="")
        with (
            patch.object(verifier.shutil, "which", return_value="supabase"),
            patch.object(verifier.subprocess, "run", return_value=completed) as run,
        ):
            rows = verifier.local_query_rows("select 1", "probe")
        command = run.call_args.args[0]
        self.assertIn("--local", command)
        self.assertEqual(command[command.index("--agent") + 1], "no")
        self.assertEqual(command[command.index("--output-format") + 1], "json")
        self.assertNotIn("--linked", command)
        return rows

    def test_accepts_cli_2_118_non_agent_row_array(self):
        self.assertEqual(self.query('[{"role":"guest","permission":null}]'), [
            {"role": "guest", "permission": None}
        ])

    def test_rejects_agent_wrapper_instead_of_decoding_first_row(self):
        with self.assertRaisesRegex(AssertionError, "expected a row array"):
            self.query('{"rows":[{"role":"guest","permission":null}]}')

    def test_rejects_empty_row_array(self):
        with self.assertRaisesRegex(AssertionError, "empty row array"):
            self.query("[]")

    def test_rejects_malformed_json_without_echoing_payload(self):
        with self.assertRaisesRegex(AssertionError, "stdout_bytes=4"):
            self.query("oops")

    def test_nested_routes_inherit_their_declared_capability(self):
        _, capabilities = verifier.route_contract()
        self.assertEqual(capabilities["/courses/:courseId"], capabilities["/courses"])
        self.assertEqual(
            capabilities["/courses/:courseId/:section"], capabilities["/courses"]
        )
        self.assertEqual(
            capabilities["/courses/:courseId/materials/folders/:folderId"],
            capabilities["/courses"],
        )
        self.assertIn("/conversations/:conversationId", capabilities)

    def test_effective_route_inventory_still_rejects_unfiltered_duplicates(self):
        root = self.route_fixture()
        route_file = root / "lib/core/router/routes/primary_routes.dart"
        route_file.write_text(
            route_file.read_text() + "\nGoRoute(path: '/colleges-selection');\n"
        )
        with patch.object(verifier, "ROOT", root):
            with self.assertRaisesRegex(AssertionError, "Duplicate GoRouter path"):
                verifier.route_contract()

    def test_changed_router_exclusion_requires_composition_review(self):
        root = self.route_fixture()
        router = root / "lib/core/router/app_router.dart"
        router.write_text(router.read_text().replace(
            "route.path != '/colleges-selection'", "route.path != '/unexpected'"
        ))
        with patch.object(verifier, "ROOT", root):
            with self.assertRaisesRegex(AssertionError, "exclusions changed"):
                verifier.route_contract()


if __name__ == "__main__":
    unittest.main()
