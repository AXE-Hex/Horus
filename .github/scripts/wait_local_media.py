#!/usr/bin/env python3
"""Wait for the isolated authenticated media endpoint; never accept a public bypass."""
import os
import time
import urllib.error
import urllib.request
from pathlib import Path
import json
state = Path(os.environ["HORUS_CI_STATE"])
settings = json.loads((state / "status.json").read_text())
if settings["API_URL"] != "http://127.0.0.1:57321":
    raise SystemExit("Refusing a non-isolated backend.")
url = settings["API_URL"] + "/functions/v1/chat-media"
for attempt in range(60):
    try:
        request = urllib.request.Request(url, data=b'{"action":"download"}', headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(request, timeout=2):
            raise SystemExit("Media endpoint unexpectedly accepted an unauthenticated request.")
    except urllib.error.HTTPError as error:
        if error.code == 401:
            print("Local media function is ready and rejects unauthenticated requests.")
            break
    except (urllib.error.URLError, TimeoutError):
        pass
    time.sleep(1)
else:
    raise SystemExit("Local media function did not become ready; inspect private functions.log.")
