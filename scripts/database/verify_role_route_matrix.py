"""Verify Flutter role/permission/route contracts against LOCAL Supabase only."""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EXPECTED_ROLES = {
    "rector", "dean", "department_head", "assistant_hod",
    "academic_coordinator", "professor", "lecturer", "teaching_assistant",
    "registrar_officer", "academic_advisor", "librarian", "freshman",
    "regular_student", "student", "class_representative", "alumni",
    "dorm_supervisor", "security_officer", "guest", "parent", "recruiter",
}


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def enum_body(source: str, enum_name: str) -> str:
    match = re.search(rf"enum\s+{enum_name}\s*\{{(.*?)\}}", source, re.S)
    require(match is not None, f"Could not parse {enum_name} enum")
    return match.group(1)


def dart_to_snake(value: str) -> str:
    return re.sub(r"(?<=[a-z0-9])[A-Z]", lambda match: "_" + match[0].lower(), value).lower()


def local_query_rows(query: str, label: str) -> list[dict[str, str | None]]:
    cli = ["supabase"] if shutil.which("supabase") else ["npx", "--no-install", "supabase"]
    workdir = os.environ.get("HORUS_LOCAL_SUPABASE_WORKDIR")
    location = ["--workdir", workdir] if workdir else []
    result = subprocess.run(
        [*cli, *location, "db", "query", "--local", "--output-format", "json", "--agent", "no", query],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=True,
        timeout=60,
    )
    try:
        rows = json.loads(result.stdout)
    except json.JSONDecodeError as exc:
        raise AssertionError(
            f"Local Supabase {label} query returned invalid JSON "
            f"(stdout_bytes={len(result.stdout.encode('utf-8'))})"
        ) from exc
    require(
        isinstance(rows, list),
        f"Local Supabase {label} query returned {type(rows).__name__}, expected a row array",
    )
    require(bool(rows), f"Local Supabase {label} query returned an empty row array")
    require(
        all(isinstance(row, dict) for row in rows),
        f"Local Supabase {label} query returned non-object rows",
    )
    print(f"Local Supabase {label}: {len(rows)} rows (JSON array)")
    return rows


def local_database_rows() -> list[dict[str, str | None]]:
    query = """
      select rd.code as role, p.code as permission
      from public.role_definitions rd
      left join public.role_permissions rp on rp.role_id = rd.id
      left join public.permissions p on p.id = rp.permission_id
      where rd.is_active
      order by rd.code, p.code
    """
    rows = local_query_rows(query, "role matrix")
    require(
        all(
            isinstance(row.get("role"), str)
            and (row.get("permission") is None or isinstance(row["permission"], str))
            for row in rows
        ),
        "Local Supabase role matrix has invalid columns",
    )
    return rows


def local_permission_catalog() -> set[str]:
    query = "select code from public.permissions order by code"
    rows = local_query_rows(query, "permission catalog")
    require(
        all(isinstance(row.get("code"), str) for row in rows),
        "Local Supabase permission catalog has invalid columns",
    )
    return {row["code"] for row in rows}


def route_contract() -> tuple[set[str], dict[str, set[str]]]:
    guard = (ROOT / "lib/core/router/route_guard.dart").read_text()
    role_ext = (ROOT / "lib/core/auth/role_extensions.dart").read_text()
    permission_codes = dict(
        re.findall(r"RolePermission\.(\w+)\s*=>\s*'([^']+)'", role_ext)
    )
    require(len(permission_codes) == 31 and permission_codes.get("accessMessaging") == "messaging.access", "Flutter permission enum mapping count changed")

    capabilities_section = guard.split("const Map<String, Set<RolePermission>> routeCapabilities = {", 1)
    require(len(capabilities_section) == 2, "Typed route capability map is missing")
    capability_text = capabilities_section[1].split("\n};", 1)[0]
    capabilities: dict[str, set[str]] = {}
    for path, body in re.findall(r"(?m)^\s*'([^']+)':\s*\{([^}]*)\}", capability_text):
        enum_names = re.findall(r"RolePermission\.(\w+)", body)
        require(all(name in permission_codes for name in enum_names), f"Unknown route capability at {path}")
        capabilities[path] = {permission_codes[name] for name in enum_names}

    public_section = guard.split("const Set<String> publicRoutes = {", 1)
    require(len(public_section) == 2, "Public route set is missing")
    public_text = public_section[1].split("\n};", 1)[0]
    public_routes = set(re.findall(r"'([^']+)'", public_text))

    composition = (ROOT / "lib/core/router/app_router.dart").read_text()
    onboarding_filter = composition.split("final authenticatedOnboardingRoutes =", 1)
    require(len(onboarding_filter) == 2, "Authenticated onboarding composition is missing")
    filter_text = onboarding_filter[1].split("final profileMoreRoutes =", 1)[0]
    excluded_onboarding_paths = re.findall(r"route\.path\s*!=\s*'([^']+)'", filter_text)
    require(
        excluded_onboarding_paths == ["/colleges-selection"],
        "Authenticated onboarding exclusions changed; review effective route composition",
    )

    declared: list[str] = []
    for route_file in sorted((ROOT / "lib/core/router/routes").glob("*.dart")):
        paths = re.findall(r"path:\s*'([^']+)'", route_file.read_text())
        if route_file.name == "onboarding_routes.dart":
            # The primary Colleges branch replaces this onboarding declaration.
            # Keep duplicate detection for every route that actually participates.
            for excluded in excluded_onboarding_paths:
                require(paths.count(excluded) == 1, "Excluded onboarding declaration changed")
                paths.remove(excluded)
        declared.extend(paths)
    require(len(declared) == len(set(declared)), "Duplicate GoRouter path declaration")
    # GoRouter child paths are relative to their parent. Course child routes
    # inherit the /courses capability in requiredCapabilitiesForRoute().
    nested = {
        ":conversationId": "/conversations/:conversationId",
        ":courseId": "/courses/:courseId",
        ":section": "/courses/:courseId/:section",
        "folders/:folderId": "/courses/:courseId/materials/folders/:folderId",
    }
    require(
        {path for path in declared if not path.startswith("/")} == set(nested),
        "The nested GoRouter route inventory changed",
    )
    require(
        "/courses" in capabilities
        and bool(capabilities["/courses"])
        and "routeCapabilities['/courses']" in guard
        and "isCourseMaterialFolderPath(path)" in guard,
        "Nested course routes lost their parent capability",
    )
    full_paths = {nested.get(path, path) for path in declared}
    inherited_course_paths = {
        nested[":courseId"], nested[":section"], nested["folders/:folderId"]
    }
    for path in inherited_course_paths:
        capabilities[path] = set(capabilities["/courses"])
    require(
        full_paths == public_routes | capabilities.keys(),
        "A route is missing public/protected classification",
    )
    return public_routes, capabilities


def main() -> None:
    auth_source = (ROOT / "lib/core/auth/role_types.dart").read_text()
    db_roles = {
        dart_to_snake(role)
        for role in re.findall(r"\b([A-Za-z][A-Za-z0-9]*)\s*,", enum_body(auth_source, "UserRole"))
    }
    permission_names = set(re.findall(
        r"\b([A-Za-z][A-Za-z0-9]*)\s*,", enum_body(auth_source, "RolePermission")
    ))
    role_ext = (ROOT / "lib/core/auth/role_extensions.dart").read_text()
    permission_codes = dict(
        re.findall(r"RolePermission\.(\w+)\s*=>\s*'([^']+)'", role_ext)
    )
    require(db_roles == EXPECTED_ROLES, "Database role codes differ from the expected 21-role contract")
    require(len(db_roles) == 21, "Expected exactly 21 roles")
    require(permission_names == set(permission_codes), "Every RolePermission enum must map to one database code")
    require(len(permission_codes) == 31, "Expected 30 catalog permissions and one caller-bound messaging capability")

    rows = local_database_rows()
    grants: dict[str, set[str]] = {role: set() for role in db_roles}
    database_roles: set[str] = set()
    for row in rows:
        role = row["role"]
        database_roles.add(role)
        if row["permission"] is not None:
            grants[role].add(row["permission"])
    require(database_roles == db_roles, "Live local role definitions differ from Flutter UserRole")
    database_permissions = local_permission_catalog()
    require(database_permissions == set(permission_codes.values()) - {"messaging.access"}, "Live local permission catalog differs from Flutter RolePermission")

    public_routes, capabilities = route_contract()
    # Messaging eligibility is caller/session/context bound, not a role_permissions
    # row. The mandatory real 21-role Auth/API suite verifies these routes.
    messaging_routes = {path for path, required in capabilities.items() if "messaging.access" in required}
    protected_routes = set(capabilities) - {"/access-pending"} - messaging_routes
    matrix_count = 0
    for role, permissions in grants.items():
        allowed = {
            path for path, required in capabilities.items()
            if path in protected_routes and required and permissions.intersection(required)
        }
        denied = protected_routes - allowed
        require(not (allowed & denied), f"Route matrix overlap for {role}")
        require(not allowed.intersection(public_routes), f"Public route classified as protected for {role}")
        matrix_count += len(protected_routes)

    require(not grants["guest"], "Guest must remain least privileged")
    require("grades.manage" not in grants["teaching_assistant"], "TA acquired grade management")
    require("groups.manage" not in grants["lecturer"], "Lecturer acquired group management")
    require("teaching_assistants.manage" not in grants["lecturer"], "Lecturer acquired TA management")
    require(grants["parent"] <= {"notifications.read"}, "Parent has academic access without a relationship contract")
    require(grants["recruiter"] == {"jobs.read"}, "Recruiter permission escaped the job-board scope")
    require(grants["professor"] != grants["lecturer"], "Professor and lecturer grants were merged")

    print(f"PASS: {len(db_roles)} roles × {matrix_count // len(db_roles)} protected routes checked")
    print(f"PASS: {len(database_permissions)} persisted permissions match the local database catalog")
    print(f"SEPARATE GATE: {len(messaging_routes)} caller-bound messaging routes require messaging_all_roles_contract_test.dart")
    print(f"PASS: {len(public_routes)} public routes and {len(capabilities)} capability routes cover every GoRouter declaration")
    print("PASS: guest, parent, recruiter, professor, lecturer, and teaching-assistant negative contracts")


if __name__ == "__main__":
    main()
