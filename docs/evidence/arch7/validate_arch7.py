#!/usr/bin/env python3
"""Validate ARCH-7 parity counts and dashboard source retirement."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
EVIDENCE = ROOT / "docs/evidence/arch7"


def load(name: str):
    return json.loads((EVIDENCE / name).read_text(encoding="utf-8"))


ledger = load("dashboard_capabilities.json")
actions = load("final_action_status.json")
screens = load("final_screen_status.json")
routes = load("legacy_routes.json")
management = load("management_migration.json")

assert ledger["counts"]["reconciled"] == 36
assert len(ledger["dashboard_capabilities"]) == 36
assert ledger["counts"]["unknown"] == 0
assert len(actions["actions"]) == 274
assert len({item["action_id"] for item in actions["actions"]}) == 274
assert actions["counts"]["unknown"] == actions["counts"]["unmapped"] == 0
assert len(screens["screens"]) == 59
assert len({item["screen_id"] for item in screens["screens"]}) == 59
assert screens["unknown"] == 0
assert len(routes["legacy_dashboard_destinations"]) == 4
assert management["counts"]["unknown"] == 0
assert len(management["roles"]) == 21

valid_action_states = {
    "MIGRATED",
    "MERGED",
    "DOCUMENTED_EXISTING_DEBT",
    "FUTURE_S2",
    "FUTURE_S3",
    "REMOVE_PRODUCT_DECISION",
    "BLOCKED_BY_BACKEND",
}
assert all(item["final_status"] in valid_action_states for item in actions["actions"])

valid_screen_states = {
    "MIGRATED",
    "MERGED",
    "LEGACY_REMOVED",
    "COMPATIBILITY_ONLY",
    "FUTURE_DEPENDENCY",
    "PRODUCT_DECISION",
}
assert all(item["final_status"] in valid_screen_states for item in screens["screens"])

route_sources = (
    ROOT / "lib/core/router/routes/home_routes.dart"
).read_text(encoding="utf-8") + (
    ROOT / "lib/core/router/routes/academic_routes.dart"
).read_text(encoding="utf-8")
for route in routes["legacy_dashboard_destinations"]:
    assert route["route"] in route_sources
    assert route["redirect_to"] in route_sources

dart_sources = [
    path.read_text(encoding="utf-8")
    for path in (ROOT / "lib").rglob("*.dart")
]
source = "\n".join(dart_sources)
for retired_class in (
    "class DashboardScreen",
    "class ControlDashboardScreen",
    "class ProfessorDashboardScreen",
):
    assert retired_class not in source, retired_class

print(
    "ARCH-7 evidence PASS: 36 dashboard capabilities, 274 actions, "
    "59 screens, 4 compatibility redirects, 21 roles, 0 unknown."
)
