#!/usr/bin/env python3
"""Measure lexical styling debt in ARCH-6 University surfaces and parts."""

from __future__ import annotations

import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]
MIGRATION = ROOT / "docs/evidence/arch6/university_migration.json"


def main() -> None:
    data = json.loads(MIGRATION.read_text())
    dart_files = list((ROOT / "lib").rglob("*.dart"))
    screen_files: set[Path] = set()
    for screen in data["screens"]:
        name = screen.get("current_class")
        if not name:
            continue
        declaration = re.compile(r"\bclass\s+" + re.escape(name) + r"\b")
        matches = [
            path
            for path in dart_files
            if declaration.search(path.read_text(errors="ignore"))
        ]
        if matches:
            screen_files.add(matches[0])

    scoped = set(screen_files)
    for path in tuple(screen_files):
        source = path.read_text(errors="ignore")
        for part in re.findall(r"^part\s+'([^']+)'", source, flags=re.MULTILINE):
            scoped.add(path.parent / part)
    # Some screen libraries declare parts while class resolution hits another
    # library in the same feature directory. Include only matching part files.
    for path in dart_files:
        source = path.read_text(errors="ignore")
        part_of = re.search(r"^part of\s+'([^']+)'", source, flags=re.MULTILINE)
        if part_of and (path.parent / part_of.group(1)) in scoped:
            scoped.add(path)

    patterns = {
        "color_hex": r"Color\(\s*0x[0-9a-fA-F]+",
        "colors_static": r"\bColors\.[A-Za-z_]\w*",
        "edge_insets": r"\bEdgeInsets(?:Geometry)?(?:\.[A-Za-z_]\w*)?\s*\(",
        "border_radius": r"\bBorderRadius(?:\.[A-Za-z_]\w*)?\s*\(",
        "box_shadow": r"\bBoxShadow\s*\(",
        "text_style": r"\bTextStyle\s*\(",
    }
    counts = {key: 0 for key in patterns}
    by_file: dict[str, dict[str, int]] = {}
    for path in sorted(scoped):
        if not path.exists():
            continue
        source = path.read_text(errors="ignore")
        local = {
            key: len(re.findall(pattern, source))
            for key, pattern in patterns.items()
        }
        by_file[str(path.relative_to(ROOT))] = local
        for key, value in local.items():
            counts[key] += value

    print(json.dumps({"screen_files": len(screen_files), "dart_files": len(by_file), "counts": counts, "by_file": by_file}, indent=2))


if __name__ == "__main__":
    main()
