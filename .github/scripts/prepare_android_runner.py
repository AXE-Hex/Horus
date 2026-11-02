#!/usr/bin/env python3
"""Reclaim unused preinstalled tools only on a disposable hosted Android runner."""
import os
from pathlib import Path
import platform
import shutil

if (os.environ.get('GITHUB_ACTIONS') != 'true'
        or os.environ.get('HORUS_RUNNER_ENVIRONMENT') != 'github-hosted'
        or platform.system() != 'Linux'
        or os.geteuid() != 0
        or not Path('/home/runner/work').is_dir()):
    raise SystemExit('Runner preparation is restricted to disposable GitHub-hosted Linux runners.')

print(f'Free space before Android preparation: {shutil.disk_usage(Path.cwd()).free // (1024**3)} GiB')
# This job uses Java/Android/Flutter. These unrelated preinstalled toolchains
# are not used by it; no project, Android SDK, Java or user cache is removed.
for name in ('/usr/share/dotnet', '/opt/ghc', '/usr/local/.ghcup', '/opt/hostedtoolcache/CodeQL'):
    path = Path(name)
    if path.is_dir() and not path.is_symlink():
        shutil.rmtree(path)
        print('Reclaimed unused hosted-runner toolchain: ' + name)
print(f'Free space after Android preparation: {shutil.disk_usage(Path.cwd()).free // (1024**3)} GiB')
