#!/usr/bin/env bash
set -euo pipefail

readonly SUPABASE_CLI_VERSION="2.121.0"
readonly FLUTTER_VERSION="3.47.6"
readonly ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

database_workdir=""
client_defines=""
while (( $# )); do
  case "$1" in
    --database-workdir|--client-defines)
      if (( $# < 2 )); then
        echo "Missing value for $1." >&2
        exit 2
      fi
      if [[ "$1" == --database-workdir ]]; then database_workdir="$2"; else client_defines="$2"; fi
      shift 2
      ;;
    --help|-h)
      echo "Usage: tool/verify.sh --database-workdir EXISTING_ISOLATED_BACKEND --client-defines CLIENT_SAFE_JSON"
      echo "Uses installed tools only. Never starts, stops, resets or deploys a backend."
      exit 0
      ;;
    *) echo "Unknown argument: $1" >&2; exit 2 ;;
  esac
done

if [[ -z "$database_workdir" || -z "$client_defines" ]]; then
  echo "An existing isolated database workspace and client-safe defines file are required; see --help." >&2
  exit 2
fi
for executable in flutter dart python3 supabase; do
  command -v "$executable" >/dev/null || { echo "$executable is required; no tool will be installed automatically." >&2; exit 1; }
done
flutter --version | head -n 1 | grep -F "Flutter ${FLUTTER_VERSION} " >/dev/null || {
  echo "This repository requires Flutter ${FLUTTER_VERSION}." >&2; exit 1;
}
[[ "$(supabase --version)" == "$SUPABASE_CLI_VERSION" ]] || {
  echo "This repository requires Supabase CLI ${SUPABASE_CLI_VERSION}." >&2; exit 1;
}

cd -- "$ROOT"
python3 - "$database_workdir" "$client_defines" <<'PYTHON'
import json
import os
import subprocess
from pathlib import Path
import sys
import tomllib
from urllib.parse import urlsplit

config = tomllib.loads((Path(sys.argv[1]) / 'supabase/config.toml').read_text())
if config['project_id'] not in {'HorusCI', 'HorusReadinessReplay'}:
    raise SystemExit('Only the dedicated CI/replay database workspace is allowed.')
client = json.loads(Path(sys.argv[2]).read_text())
if urlsplit(client.get('SUPABASE_URL', '')).hostname not in {'127.0.0.1', 'localhost', '::1'}:
    raise SystemExit('Verification builds require loopback client configuration.')
if {'SERVICE_ROLE_KEY', 'SUPABASE_SERVICE_ROLE_KEY', 'SUPABASE_SECRET_KEY'} & client.keys():
    raise SystemExit('Privileged keys are forbidden in client build defines.')
subprocess.run(
    ['dart', 'run', 'tool/verification/validate_client_config.dart'],
    env={**os.environ, 'SUPABASE_URL': client['SUPABASE_URL'],
         'SUPABASE_PUBLISHABLE_KEY': client.get('SUPABASE_PUBLISHABLE_KEY', client.get('SUPABASE_ANON_KEY', ''))},
    check=True,
)
PYTHON

# Resolve only the committed lockfile; do not update package versions.
flutter pub get --enforce-lockfile
python3 .github/scripts/verify_generated.py
dart format --output=none --set-exit-if-changed lib test tool
python3 .github/scripts/check_architecture.py
dart run tool/check_design_resources.dart
flutter analyze --no-pub
dart run custom_lint
python3 -m unittest discover -s .github/scripts -p 'test_*.py'
python3 -m unittest discover -s scripts/database -p 'test_*.py'
flutter test --no-pub --coverage --reporter expanded
flutter build apk --debug --no-pub --dart-define-from-file="$client_defines"
flutter build web --release --no-pub --dart-define-from-file="$client_defines"
supabase test db --local --workdir "$database_workdir" "$ROOT/supabase/tests"
supabase db lint --local --fail-on error --workdir "$database_workdir"
git diff --check
