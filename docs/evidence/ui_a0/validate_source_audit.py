#!/usr/bin/env python3
"""Audit-only guard against generic UI-A0 source descriptions. Stdlib only."""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
CATALOG = ROOT / "docs/UI_A0_SCREEN_DETAIL_CATALOG.md"
SCREENS = ROOT / "docs/evidence/ui_a0/screens.json"
PROHIBITED = (
    "inspect build method",
    "screen-owned sections",
    "trace in detail/catalog",
    "UNKNOWN from callback line",
    "repository mapping must be followed",
    "inline Flutter layout in listed screen/part sources",
    "Major source-ordered layout constructors:",
)
REQUIRED = (
    "exact_purpose",
    "visible_structure",
    "component_tree",
    "displayed_fields",
    "navigation_detail",
    "responsive_detail",
    "localization_detail",
    "theme_detail",
    "tests_detail",
    "backend_auth_detail",
    "forms_detail",
    "states_detail",
)


def main() -> int:
    try:
        screens = json.loads(SCREENS.read_text())
    except Exception as exc:  # malformed evidence is a failed audit
        print(f"FAIL: screens.json does not parse: {exc}")
        return 1
    catalog = CATALOG.read_text()
    failures = []
    if len(screens) != 59:
        failures.append(f"expected 59 screen objects, found {len(screens)}")
    ids = [s.get("screen_id") for s in screens]
    if len(set(ids)) != len(ids):
        failures.append("duplicate screen_id values")
    for s in screens:
        sid = s.get("screen_id", "<missing-id>")
        sa = s.get("source_audit", {})
        for key in REQUIRED:
            if not isinstance(sa.get(key), str) or not sa[key].strip():
                failures.append(f"{sid}: missing source_audit.{key}")
        start = catalog.find(f"## SCREEN: {sid}")
        if start < 0:
            failures.append(f"{sid}: no detail catalog section")
            continue
        end = catalog.find("\n## SCREEN:", start + 1)
        section = catalog[start:end if end >= 0 else None]
        for phrase in PROHIBITED:
            if phrase.casefold() in section.casefold():
                failures.append(f"{sid}: prohibited generic placeholder {phrase!r}")
    if failures:
        print("SOURCE AUDIT VALIDATION FAILED")
        for item in failures:
            print(f"- {item}")
        print(f"{len(failures)} issue(s); screen sections checked: {len(ids)}")
        return 1
    print(f"SOURCE AUDIT VALIDATION PASSED: {len(screens)} screen records and detail sections")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
