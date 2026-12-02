#!/usr/bin/env python3
"""Verify generation against current bytes, preserving pre-existing local changes."""
from pathlib import Path
import hashlib
import subprocess


def generated_hashes(root):
    return {
        str(path.relative_to(root)): hashlib.sha256(path.read_bytes()).hexdigest()
        for path in sorted((root / "lib").rglob("*.g.dart"))
    }


def verify_generated(root, commands):
    before = generated_hashes(root)
    for command in commands:
        subprocess.run(command, cwd=root, check=True)
    after = generated_hashes(root)
    changed = sorted(path for path in before.keys() | after.keys() if before.get(path) != after.get(path))
    if changed:
        raise SystemExit("Generated source drift (outputs retained for review):\n" + "\n".join(changed))
    print(f"Generated source: {len(after)} files unchanged from current checkout.")


if __name__ == "__main__":
    verify_generated(
        Path(__file__).resolve().parents[2],
        [["dart", "run", "build_runner", "build"], ["dart", "run", "slang"]],
    )
