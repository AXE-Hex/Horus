#!/usr/bin/env python3
"""Bootstrap a disposable local Supabase copy without emitting generated server keys."""
import argparse
import json
import os
from pathlib import Path
import re
import shutil
import subprocess

parser = argparse.ArgumentParser()
parser.add_argument("state")
parser.add_argument("--stop", action="store_true")
args = parser.parse_args()
root = Path(__file__).resolve().parents[2]
state = Path(args.state).resolve()
workdir = state / "backend"
cli = os.environ.get("SUPABASE_BIN", "supabase")

def run(arguments, filename):
    with (state / filename).open("w") as log:
        result = subprocess.run([cli, *arguments, "--workdir", str(workdir)], stdout=log, stderr=subprocess.STDOUT)
    if result.returncode:
        print(f"Local backend operation failed ({filename}); raw credential-bearing output was retained privately.")
        raise SystemExit(result.returncode)

if args.stop:
    if (state / "started").exists():
        run(["stop", "--no-backup"], "stop.log")
else:
    state.mkdir(parents=True, exist_ok=True)
    state.chmod(0o700)
    if workdir.exists():
        raise SystemExit("Refusing to replace an existing local backend workspace.")
    shutil.copytree(root / "supabase", workdir / "supabase", ignore=shutil.ignore_patterns(".temp", ".branches"))
    config = workdir / "supabase/config.toml"
    source = config.read_text()
    source = source.replace('project_id = "Horus"', 'project_id = "HorusCI"')
    source = re.sub(r"\b553(\d{2})\b", r"573\1", source)
    config.write_text(source)
    os.umask(0o077)
    run(["start", "--exclude", "studio,imgproxy,logflare,vector,supavisor"], "bootstrap.log")
    (state / "started").touch()
    run(["db", "reset", "--local"], "reset.log")
    with (state / "status.json").open("w") as status:
        result = subprocess.run([cli, "status", "--output", "json", "--workdir", str(workdir)], stdout=status, stderr=subprocess.DEVNULL)
    if result.returncode:
        raise SystemExit("Local backend status could not be read.")
    settings = json.loads((state / "status.json").read_text())
    if settings.get("API_URL") != "http://127.0.0.1:57321":
        raise SystemExit("Unexpected local API endpoint; refusing test writes.")
    print("Disposable HorusCI backend replayed successfully on loopback ports 57321/57322.")
