#!/usr/bin/env python3
"""Run one bounded sweep against an isolated loopback HORUS stack."""

import argparse
import json
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import HTTPRedirectHandler, ProxyHandler, Request, build_opener


class NoRedirect(HTTPRedirectHandler):
    """Never forward cleanup credentials to a redirected endpoint."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        return None


def local_origin(raw: str) -> str:
    parsed = urlsplit(raw)
    if (
        parsed.scheme != "http"
        or parsed.hostname != "127.0.0.1"
        or parsed.port is None
        or parsed.username is not None
        or parsed.password is not None
        or parsed.path not in ("", "/")
        or parsed.query
        or parsed.fragment
    ):
        raise ValueError("A numeric loopback HTTP origin and explicit port are required.")
    return f"http://127.0.0.1:{parsed.port}"


def request_cleanup_receipt(
    origin: str, function_name: str, headers: dict[str, str], *, timeout: float = 26
) -> dict[str, object]:
    request = Request(
        f"{origin}/functions/v1/{function_name}", method="POST", headers=headers
    )
    with build_opener(ProxyHandler({}), NoRedirect()).open(request, timeout=timeout) as response:
        receipt = json.loads(response.read(1024))
    if not isinstance(receipt, dict):
        raise ValueError("Unexpected sweep receipt.")
    return receipt


def request_sweep(origin: str, credentials: dict[str, str]) -> tuple[int, int]:
    receipt = request_cleanup_receipt(
        origin, "academic-draft-upload",
        {**credentials, "X-Horus-Upload-Action": "cleanup-video"},
    )
    submitted, acknowledged = receipt["submitted"], receipt["acknowledged"]
    if type(submitted) is not int or type(acknowledged) is not int or not (
        0 <= acknowledged == submitted <= 100
    ):
        raise ValueError("Unexpected sweep receipt.")
    return submitted, acknowledged


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--status-file", type=Path, required=True)
    parser.add_argument("--function-origin", required=True)
    args = parser.parse_args()
    try:
        if args.status_file.stat().st_mode & 0o077:
            raise ValueError("Status file must be readable only by its owner.")
        settings = json.loads(args.status_file.read_text())
        local_origin(settings["API_URL"])
        origin = local_origin(args.function_origin)
        key = settings["SERVICE_ROLE_KEY"]
        if not isinstance(key, str) or not key or any(c.isspace() for c in key):
            raise ValueError("Invalid service key.")
        submitted, acknowledged = request_sweep(
            origin, {"apikey": key, "Authorization": f"Bearer {key}"}
        )
        print(f"Local sweep acknowledged {acknowledged} of {submitted} objects.")
        return 0
    except HTTPError as error:
        print(f"Local sweep failed: HTTP {error.code}.")
        error.close()
    except (KeyError, OSError, TypeError, URLError, ValueError):
        print("Local sweep failed: invalid configuration or unavailable test worker.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
