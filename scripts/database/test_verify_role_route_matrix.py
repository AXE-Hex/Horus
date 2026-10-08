"""Regression checks for the local Supabase CLI row format."""

import subprocess
import unittest
from unittest.mock import patch

from scripts.database import verify_role_route_matrix as verifier


class LocalQueryRowsTest(unittest.TestCase):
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
        self.assertIn("/conversations/:conversationId", capabilities)


if __name__ == "__main__":
    unittest.main()
