#!/usr/bin/env python3
"""Validate POST-ARCH evidence without application dependencies."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def read(name: str):
    return json.loads((ROOT / name).read_text(encoding="utf-8"))


def main() -> None:
    files = sorted(ROOT.glob("*.json"))
    for path in files:
        json.loads(path.read_text(encoding="utf-8"))

    domains = read("domain_audit.json")
    styles = read("style_debt.json")
    routes = read("route_audit.json")
    ux = read("ux_findings.json")
    debt = read("remaining_debt.json")

    assert domains["architecture_changed"] is False
    assert domains["cross_domain_metrics"]["current_screen_inventory"] == 59
    assert domains["cross_domain_metrics"]["current_action_inventory"] == 274
    assert domains["cross_domain_metrics"]["unknown_or_unmapped"] == 0
    assert len(domains["domains"]) == 7
    assert len(routes["routes"]) == 64
    assert sum(routes["classification_counts"][key] for key in (
        "CANONICAL", "LEGACY_COMPATIBILITY", "REDIRECT_ONLY", "TEMPORARY", "DEAD"
    )) == 64
    assert routes["classification_counts"]["REDIRECT_ONLY"] == 4
    assert styles["totals"]["before"]["Colors.*"] == 794
    assert styles["totals"]["after"]["Colors.*"] == 789
    assert styles["additional_findings"]["empty_callback_sites_after"] == 0
    assert ux["counts"]["total"] == len(ux["findings"]) == 8
    assert "S2" in debt and "S3" in debt

    print(
        "POST-ARCH evidence PASS: "
        f"{len(files)} JSON files, 7 domains, 64 route records, "
        "59 screens, 274 actions, 0 empty callbacks, 0 unmapped."
    )


if __name__ == "__main__":
    main()
