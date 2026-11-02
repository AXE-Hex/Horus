#!/usr/bin/env python3
"""Create explicit fictional Auth/API fixtures only on the isolated local CI stack."""
import argparse
import json
import os
from pathlib import Path
import secrets
import urllib.request
import urllib.error
import uuid

parser = argparse.ArgumentParser()
parser.add_argument("status")
parser.add_argument("directory")
args = parser.parse_args()
settings = json.loads(Path(args.status).read_text())
if settings["API_URL"] != "http://127.0.0.1:57321":
    raise SystemExit("Only the isolated local messaging test stack is allowed.")
root = Path(args.directory)
root.mkdir(parents=True, exist_ok=True)
root.chmod(0o700)

def api(path, body=None, method="POST"):
    request = urllib.request.Request(settings["API_URL"] + path,
        data=None if body is None else json.dumps(body).encode(), method=method,
        headers={"apikey": settings["SERVICE_ROLE_KEY"], "Authorization": "Bearer " + settings["SERVICE_ROLE_KEY"], "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            payload = response.read()
    except urllib.error.HTTPError as error:
        try:
            payload = json.loads(error.read())
            code = payload.get("error_code", payload.get("code", "unknown"))
        except (ValueError, AttributeError):
            code = "unknown"
        print(f"Local fixture API failed: HTTP {error.code}, code {code}, endpoint {path.split('?')[0]}")
        raise
    return json.loads(payload) if payload else None

roles = {row["code"]: row["id"] for row in api("/rest/v1/role_definitions?select=id,code", method="GET")}
colleges = [str(uuid.uuid4()), str(uuid.uuid4())]
departments = [str(uuid.uuid4()), str(uuid.uuid4())]
created = []
credentials = {}
run = uuid.uuid4().hex[:10]
try:
    api("/rest/v1/colleges", [{"id": identifier, "code": f"CI-{run}-{index}", "name_en": f"Fictional CI College {index}", "name_ar": f"Fictional CI College {index}"} for index, identifier in enumerate(colleges)])
    api("/rest/v1/departments", [{"id": identifier, "college_id": colleges[index], "code": f"CI-D-{run}-{index}", "name_en": f"Fictional Department {index}", "name_ar": f"Fictional Department {index}"} for index, identifier in enumerate(departments)])
    for name, role in [("student", "regular_student"), ("professor", "professor"), ("ta", "teaching_assistant"), ("unrelated", "regular_student"), ("guest", "guest")]:
        credential = {"email": f"ci-{name}-{run}@horus.local", "password": secrets.token_urlsafe(30) + "Aa9!"}
        user = api("/auth/v1/admin/users", {**credential, "email_confirm": True, "user_metadata": {"full_name": f"CI {name.title()}"}})
        created.append(user["id"])
        index = 1 if name == "unrelated" else 0
        api(f"/rest/v1/profiles?id=eq.{user['id']}", {"college_id": colleges[index], "department_id": departments[index], "is_active": True}, "PATCH")
        api(f"/rest/v1/user_roles?user_id=eq.{user['id']}", method="DELETE")
        api("/rest/v1/user_roles", {"user_id": user["id"], "role_id": roles[role]})
        credentials[name] = credential
    for name, payload in [("credentials.json", credentials), ("client.json", {"SUPABASE_URL": settings["API_URL"], "SUPABASE_PUBLISHABLE_KEY": settings["ANON_KEY"]}), ("fixture-ledger.json", {"users": created, "colleges": colleges, "departments": departments})]:
        destination = root / name
        descriptor = os.open(destination, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600)
        with os.fdopen(descriptor, "w") as output:
            json.dump(payload, output)
    print("Created five isolated fictional messaging fixtures; credentials remain in private runner files.")
except Exception:
    for identifier in created:
        api(f"/auth/v1/admin/users/{identifier}", method="DELETE")
    for table, identifiers in [("departments", departments), ("colleges", colleges)]:
        for identifier in identifiers:
            api(f"/rest/v1/{table}?id=eq.{identifier}", method="DELETE")
    raise SystemExit("Local fixture preparation failed; created Auth identities were rolled back.") from None
