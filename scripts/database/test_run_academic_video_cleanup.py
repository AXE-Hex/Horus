import base64
import json
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from threading import Thread
import unittest
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


RUNNER = Path(__file__).with_name("run_academic_video_cleanup.py")


def synthetic_public_key(role: str) -> str:
    claims = json.dumps({"role": role}).encode()
    payload = base64.urlsafe_b64encode(claims).decode().rstrip("=")
    return f"header.{payload}.local-signature"


class SchedulerTest(unittest.TestCase):
    def setUp(self):
        self.events = []
        self.replies = [503, 200]
        self.bodies = []
        events, replies, bodies = self.events, self.replies, self.bodies

        class Endpoint(BaseHTTPRequestHandler):
            def do_POST(self):
                events.append((
                    self.path,
                    self.headers.get("Authorization"),
                    self.headers.get("X-Horus-Upload-Action")
                    or self.headers.get("X-Horus-Project-Cleanup"),
                    self.headers.get("X-Horus-Cleanup-Token"),
                ))
                self.send_response(replies.pop(0))
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                body = bodies.pop(0) if bodies else b'{"submitted":1,"acknowledged":1}'
                self.wfile.write(body)

            def log_message(self, *args):
                pass

        server = ThreadingHTTPServer(("127.0.0.1", 0), Endpoint)
        thread = Thread(target=server.serve_forever, daemon=True)
        thread.start()
        self.addCleanup(server.server_close)
        self.addCleanup(server.shutdown)
        self.origin = f"http://127.0.0.1:{server.server_port}"
        directory = self.enterContext(TemporaryDirectory())
        self.credentials = Path(directory) / "worker.json"
        self.credentials.touch(mode=0o600)
        self.token = "a" * 64
        self.public_key = synthetic_public_key("anon")
        self.credentials.write_text(json.dumps({
            "public_key": self.public_key,
            "cleanup_token": self.token,
        }))

    def run_worker(self, *arguments):
        return subprocess.run([
            sys.executable, str(RUNNER), "--credentials", str(self.credentials),
            "--origin", self.origin, *arguments,
        ], capture_output=True, text=True, timeout=8)

    def test_next_pass_runs_after_transient_failure(self):
        result = self.run_worker("--runs", "2", "--interval-seconds", "1")
        self.assertEqual(result.returncode, 1)
        self.assertIn("HTTP 503", result.stdout)
        self.assertIn("acknowledged 1 of 1", result.stdout)
        self.assertNotIn(self.token, result.stdout + result.stderr)
        self.assertEqual(self.events, [(
            "/functions/v1/academic-draft-upload",
            f"Bearer {self.public_key}",
            "cleanup-video",
            self.token,
        )] * 2)

    def test_discarded_attachment_worker_retries_with_its_cleanup_only_credential(self):
        self.bodies.extend([b'{}', b'{"submitted":1}'])
        result = self.run_worker(
            "--target", "project-attachments", "--runs", "2",
            "--interval-seconds", "1",
        )
        self.assertEqual(result.returncode, 1)
        self.assertIn("HTTP 503", result.stdout)
        self.assertIn("Submitted objects = 1", result.stdout)
        self.assertNotIn(self.token, result.stdout + result.stderr)
        self.assertEqual(self.events, [(
            "/functions/v1/academic-project-attachments",
            f"Bearer {self.public_key}",
            "discarded",
            self.token,
        )] * 2)

    def test_project_worker_rejects_an_out_of_bounds_or_non_integer_receipt(self):
        self.replies[:] = [200, 200]
        self.bodies.extend([b'{"submitted":51}', b'{"submitted":true}'])
        result = self.run_worker(
            "--target", "project-attachments", "--runs", "2",
            "--interval-seconds", "1",
        )
        self.assertEqual(result.returncode, 1)
        self.assertNotIn("Project attachment cleanup accepted", result.stdout)
        self.assertEqual(result.stdout.count("Sweep failed:"), 2)
        self.assertEqual(len(self.events), 2)

    def test_wide_permissions_and_symlinks_never_reach_worker(self):
        self.credentials.chmod(0o644)
        self.assertEqual(self.run_worker().returncode, 1)
        self.credentials.chmod(0o600)
        alias = self.credentials.with_name("alias.json")
        alias.symlink_to(self.credentials)
        self.credentials = alias
        self.assertEqual(self.run_worker().returncode, 1)
        self.assertEqual(self.events, [])

    def test_hosted_origin_is_rejected_without_explicit_selection(self):
        self.origin = "https://reyvrbvdgojpnbecvzwn.supabase.co"
        self.assertEqual(self.run_worker().returncode, 2)
        self.assertEqual(self.events, [])

    def test_service_role_jwt_never_leaves_the_scheduler(self):
        privileged = synthetic_public_key("service_role")
        self.credentials.write_text(json.dumps({
            "public_key": privileged,
            "cleanup_token": self.token,
        }))
        result = self.run_worker()
        self.assertEqual(result.returncode, 1)
        self.assertNotIn(privileged, result.stdout + result.stderr)
        self.assertEqual(self.events, [])
