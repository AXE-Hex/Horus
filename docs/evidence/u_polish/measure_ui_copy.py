#!/usr/bin/env python3
"""Count narrow literal UI-copy candidates in University screen sources."""
import json
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
BASE = '7db8980849687fcc47a139ff032871b891b55e5f'
DATA = json.loads((ROOT / 'docs/evidence/arch6/university_migration.json').read_text())
PATTERN = re.compile(r"\b(?:Text|TextSpan|Tooltip|InputDecoration)\s*\([^\n)]*?(['\"])(?=[^'\"\n]*[A-Za-z])[^'\"\n]*?\1")


def files_at(ref: str) -> set[str]:
    dart = subprocess.check_output(['git', 'ls-tree', '-r', '--name-only', ref, '--', 'lib'], cwd=ROOT, text=True).splitlines()
    screen_files = set()
    texts = {}
    for path in dart:
        try:
            texts[path] = subprocess.check_output(['git', 'show', f'{ref}:{path}'], cwd=ROOT, text=True, stderr=subprocess.DEVNULL)
        except subprocess.CalledProcessError:
            continue
    for row in DATA['screens']:
        name = row.get('current_class')
        if not name:
            continue
        rx = re.compile(r'\bclass\s+' + re.escape(name) + r'\b')
        found = next((path for path, source in texts.items() if rx.search(source)), None)
        if found:
            screen_files.add(found)
    scoped = set(screen_files)
    for path in tuple(screen_files):
        for part in re.findall(r"^part\s+'([^']+)'", texts[path], re.M):
            scoped.add(str(Path(path).parent / part))
    for path, source in texts.items():
        match = re.search(r"^part of\s+'([^']+)'", source, re.M)
        if match and str(Path(path).parent / match.group(1)) in scoped:
            scoped.add(path)
    return scoped


def count(ref: str, paths: set[str]) -> int:
    total = 0
    for path in paths:
        try:
            source = subprocess.check_output(['git', 'show', f'{ref}:{path}'], cwd=ROOT, text=True, stderr=subprocess.DEVNULL)
        except subprocess.CalledProcessError:
            continue
        total += len(PATTERN.findall(source))
    return total

before_files = files_at(BASE)
after_files = files_at('HEAD')
# HEAD is the pre-edit commit; count the current worktree explicitly.
current = 0
for path in after_files:
    file = ROOT / path
    if file.exists():
        current += len(PATTERN.findall(file.read_text(errors='ignore')))
print(json.dumps({
    'metric': 'narrow literal UI-copy candidates; includes false positives and misses composed strings',
    'baseline_ref': BASE,
    'before_files': len(before_files),
    'after_files': len(after_files),
    'before': count(BASE, before_files),
    'after': current,
}, indent=2))
