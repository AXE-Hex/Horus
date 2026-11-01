"""Restore the isolated local Realtime verifier after its self-hosted seed runs."""
import argparse
import json
import subprocess
import urllib.request


def stored_public_keys():
    value = subprocess.check_output([
        "docker", "exec", "supabase_db_HorusRegression", "psql", "-U", "postgres", "-d", "postgres", "-Atc",
        "SELECT jwt_jwks::text FROM _realtime.tenants WHERE external_id='realtime-dev';",
    ], text=True).strip()
    return json.loads(value) if value else None


def configure(settings_path):
    with open(settings_path, encoding="utf-8") as source:
        settings = json.load(source)
    origin = settings["API_URL"]
    if origin != "http://127.0.0.1:57321":
        raise ValueError("Only the isolated HorusRegression API is permitted")
    with urllib.request.urlopen(origin + "/auth/v1/.well-known/jwks.json", timeout=10) as response:
        jwks = json.load(response)
    if not jwks.get("keys") or any(
        key.get("kty") not in {"EC", "RSA"}
        or {"d", "p", "q", "dp", "dq", "qi", "k"}.intersection(key)
        for key in jwks["keys"]
    ):
        raise ValueError("Expected public asymmetric Auth verification keys")
    endpoint = origin + "/realtime/v1/api/tenants/realtime-dev"
    headers = {
        "apikey": settings["ANON_KEY"],
        "Authorization": "Bearer " + settings["SERVICE_ROLE_KEY"],
        "Content-Type": "application/json",
    }
    with urllib.request.urlopen(urllib.request.Request(endpoint, headers=headers), timeout=10) as response:
        tenant = json.load(response)["data"]
    if tenant.get("external_id") != "realtime-dev":
        raise ValueError("Dedicated local tenant not found")
    if stored_public_keys() == jwks:
        print("Local Realtime public verification keys already match Auth.")
        return
    payload = json.dumps({"tenant": {"jwt_jwks": jwks}}).encode()
    request = urllib.request.Request(endpoint, data=payload, headers=headers, method="PUT")
    with urllib.request.urlopen(request, timeout=10) as response:
        if response.status != 200:
            raise RuntimeError("Existing tenant update was not confirmed")
        json.load(response)
    # The supported API intentionally omits JWKS from its response projection.
    if stored_public_keys() != jwks:
        raise RuntimeError("Public key verification did not match")
    print("Restored matching public Auth verification keys on the isolated local Realtime tenant.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--status-file", required=True)
    configure(parser.parse_args().status_file)
