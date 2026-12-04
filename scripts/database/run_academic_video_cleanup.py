#!/usr/bin/env python3
"""Run a scheduled academic media cleanup using a cleanup-only credential."""

import argparse
import base64
import json
import os
from pathlib import Path
import re
import stat
import time
from urllib.error import HTTPError, URLError
from run_local_academic_video_cleanup import (
    local_origin,
    request_cleanup_receipt,
    request_sweep,
)


HORUS_HOSTED_ORIGIN = "https://reyvrbvdgojpnbecvzwn.supabase.co"
CREDENTIAL_LIMIT = 16 * 1024


def read_credentials(path: Path) -> tuple[str, str]:
    flags = os.O_RDONLY | os.O_NONBLOCK | os.O_NOFOLLOW
    with os.fdopen(os.open(path, flags), "rb") as source:
        info = os.fstat(source.fileno())
        if not stat.S_ISREG(info.st_mode) or info.st_uid != os.getuid() or info.st_mode & 0o077:
            raise ValueError("An owner-only credential file is required.")
        raw = source.read(CREDENTIAL_LIMIT + 1)
    if len(raw) > CREDENTIAL_LIMIT:
        raise ValueError("Credential file is too large.")
    settings = json.loads(raw)
    public_key = settings["public_key"]
    cleanup_token = settings["cleanup_token"]
    if len(public_key) > 4096 or not re.fullmatch(
        r"[a-zA-Z0-9_-]+(?:\.[a-zA-Z0-9_-]+){2}", public_key
    ):
        raise ValueError("Expected the legacy anon JWT used by the gateway.")
    payload = public_key.split(".")[1]
    claims = json.loads(base64.urlsafe_b64decode(payload + "=" * (-len(payload) % 4)))
    # Configuration check only. The gateway and worker authenticate the request.
    if not isinstance(claims, dict) or claims.get("role") != "anon":
        raise ValueError("The scheduler does not accept privileged JWTs.")
    if not re.fullmatch(r"[a-f0-9]{64}", cleanup_token):
        raise ValueError("Invalid cleanup token.")
    return public_key, cleanup_token


def run_sweep(origin: str, credential_file: Path, target: str = "video") -> bool:
    try:
        public_key, cleanup_token = read_credentials(credential_file)
        headers = {
            "apikey": public_key,
            "Authorization": f"Bearer {public_key}",
            "X-Horus-Cleanup-Token": cleanup_token,
        }
        if target == "video":
            submitted, acknowledged = request_sweep(origin, headers)
            print(f"Sweep acknowledged {acknowledged} of {submitted} objects.", flush=True)
        elif target == "project-attachments":
            receipt = request_cleanup_receipt(
                origin, "academic-project-attachments",
                {**headers, "X-Horus-Project-Cleanup": "discarded"},
                timeout=40,
            )
            submitted = receipt["submitted"]
            if type(submitted) is not int or not 0 <= submitted <= 50:
                raise ValueError("Unexpected project attachment cleanup receipt.")
            print(
                f"Project attachment cleanup accepted. Submitted objects = {submitted}.",
                flush=True,
            )
        else:
            raise ValueError("Unsupported cleanup target.")
        return True
    except HTTPError as error:
        print(f"Sweep failed: HTTP {error.code}.", flush=True)
        error.close()
    except (KeyError, OSError, TypeError, URLError, ValueError):
        print("Sweep failed: invalid configuration or unavailable worker.", flush=True)
    return False


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--credentials", type=Path, required=True)
    parser.add_argument("--origin", required=True)
    parser.add_argument(
        "--target", choices=("video", "project-attachments"), default="video"
    )
    parser.add_argument("--confirm-hosted", action="store_true")
    parser.add_argument("--interval-seconds", type=int, default=600)
    cadence = parser.add_mutually_exclusive_group()
    cadence.add_argument("--runs", type=int, default=1)
    cadence.add_argument("--continuous", action="store_true")
    args = parser.parse_args()
    hosted = args.origin == HORUS_HOSTED_ORIGIN
    if hosted != args.confirm_hosted:
        parser.error("Use --confirm-hosted only with the approved HORUS hosted origin.")
    try:
        origin = HORUS_HOSTED_ORIGIN if hosted else local_origin(args.origin)
    except ValueError as error:
        parser.error(str(error))
    if args.interval_seconds < (60 if hosted else 1) or args.runs < 1:
        parser.error("Invalid interval or number of runs.")

    succeeded, attempts = True, 0
    try:
        while args.continuous or attempts < args.runs:
            attempts += 1
            succeeded = run_sweep(origin, args.credentials, args.target) and succeeded
            if args.continuous or attempts < args.runs:
                time.sleep(args.interval_seconds)
    except KeyboardInterrupt:
        return 130
    return 0 if succeeded else 1


if __name__ == "__main__":
    raise SystemExit(main())
