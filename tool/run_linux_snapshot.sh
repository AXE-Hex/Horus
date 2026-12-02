#!/usr/bin/env bash
set -euo pipefail

project_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
case "$(uname -m)" in
  x86_64) architecture=x64 ;;
  aarch64) architecture=arm64 ;;
  *) printf 'Unsupported Linux architecture.\n' >&2; exit 2 ;;
esac

use_existing=false
if [[ "${1:-}" == --existing ]]; then
  use_existing=true
  shift
  if (( $# != 0 )); then
    printf 'Pass Flutter build options without --existing.\n' >&2
    exit 2
  fi
fi

snapshot=$(mktemp -d "${TMPDIR:-/tmp}/horus-linux-bundle.XXXXXXXX")
trap 'rm -rf -- "$snapshot"' EXIT

bundle="$project_dir/build/linux/$architecture/debug/bundle"
check_bundle() {
  local directory=$1
  if [[ ! -x "$directory/horus" ||
        ! -s "$directory/data/flutter_assets/AssetManifest.bin" ||
        ! -s "$directory/data/flutter_assets/assets/images/Logo_light.png" ||
        ! -s "$directory/data/flutter_assets/assets/images/Logo_dark.png" ]]; then
    printf 'The Linux bundle is incomplete. Build a complete debug bundle before launching.\n' >&2
    exit 1
  fi
}

cd -- "$project_dir"
mkdir -p build
(
  flock -x 9
  if [[ "$use_existing" == false ]]; then
    flutter build linux --debug "$@"
  fi
  check_bundle "$bundle"
  cp -aL -- "$bundle/." "$snapshot/"
  check_bundle "$snapshot"
) 9>build/.horus-linux-launch.lock

"$snapshot/horus"
