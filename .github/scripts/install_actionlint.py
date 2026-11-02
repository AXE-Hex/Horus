#!/usr/bin/env python3
"""Fetch one checksum-pinned official actionlint binary into an explicit temp path."""
import hashlib
import io
from pathlib import Path
import platform
import subprocess
import sys
import tarfile
import urllib.request

VERSION = "1.7.12"
SHA256 = "8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8"
if platform.system() != "Linux" or platform.machine() not in {"x86_64", "AMD64"}:
    raise SystemExit("This verification tool is pinned for the Linux x64 CI runner.")
url = f"https://github.com/rhysd/actionlint/releases/download/v{VERSION}/actionlint_{VERSION}_linux_amd64.tar.gz"
with urllib.request.urlopen(url, timeout=60) as response:
    archive = response.read(50 * 1024 * 1024 + 1)
if len(archive) > 50 * 1024 * 1024 or hashlib.sha256(archive).hexdigest() != SHA256:
    raise SystemExit("Official workflow-validator checksum mismatch.")
destination = Path(sys.argv[1]).resolve()
destination.parent.mkdir(parents=True, exist_ok=True)
with tarfile.open(fileobj=io.BytesIO(archive), mode="r:gz") as bundle:
    member = bundle.getmember("actionlint")
    if not member.isfile():
        raise SystemExit("Unexpected workflow-validator archive entry.")
    source = bundle.extractfile(member)
    if source is None:
        raise SystemExit("Workflow-validator binary is missing.")
    destination.write_bytes(source.read())
destination.chmod(0o755)
subprocess.run([str(destination), "-version"], check=True)
