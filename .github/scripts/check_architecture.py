#!/usr/bin/env python3
"""Enforce the application's existing state-management boundary without migrating legacy files."""
from pathlib import Path
import re
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
violations = []
for path in (root / "lib").rglob("*.dart"):
    if path.name.endswith(".g.dart"):
        continue
    source = path.read_text(encoding="utf-8")
    if re.search(r"(?:import|export)\s+['\"]package:(?:bloc|flutter_bloc|provider)/", source):
        violations.append(f"{path.relative_to(root)}: competing application state management")
if len(sys.argv) > 1:
    base = sys.argv[1]
    added = subprocess.check_output(
        ["git", "diff", "--name-only", "--diff-filter=A", base, "HEAD", "--", "lib"], cwd=root, text=True
    ).splitlines()
    for name in added:
        path = root / name
        if path.is_file() and path.suffix == ".dart" and not path.name.endswith(".g.dart"):
            if len(path.read_text(encoding="utf-8").splitlines()) > 600:
                violations.append(f"{name}: new source file exceeds the 600-line module guidance")
if violations:
    raise SystemExit("\n".join(violations))
print("Architecture: Riverpod boundary and focused new-source checks passed.")
