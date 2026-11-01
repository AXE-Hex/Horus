#!/usr/bin/env python3
"""Own and clean up only this run's loopback server and browser processes."""
import functools
import http.server
import json
import os
from pathlib import Path
import shutil
import subprocess
import threading
import time
import struct
import zlib
import urllib.request
state = Path(os.environ["HORUS_CI_STATE"]).resolve()
root = Path(__file__).resolve().parents[2]
chrome = os.environ.get("HORUS_CHROME_BIN") or next((shutil.which(name) for name in ("google-chrome", "chromium", "chromium-browser") if shutil.which(name)), None)
if not chrome:
    raise SystemExit("Chrome/Chromium is required for actual browser verification.")
output = state / "browser-evidence"
output.mkdir(exist_ok=True)
class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(QuietHandler, directory=str(state / "web")))
thread = threading.Thread(target=server.serve_forever, daemon=True)
thread.start()
fixture = state / "browser-fixture.png"
def png_chunk(kind, data):
    return struct.pack(">I",len(data)) + kind + data + struct.pack(">I",zlib.crc32(kind+data))
fixture.write_bytes(b"\x89PNG\r\n\x1a\n" + png_chunk(b"IHDR",struct.pack(">IIBBBBB",64,32,8,2,0,0,0)) + png_chunk(b"IDAT",zlib.compress((b"\x00"+b"\x08\x1c\x3b"*64)*32)) + png_chunk(b"IEND",b""))
profile = state / "chrome-profile"
if profile.exists():
    raise SystemExit("Refusing to reuse a browser profile containing private sessions.")
with (state / "chrome.log").open("w") as log:
    process = subprocess.Popen([chrome, "--headless=new", "--no-sandbox", "--disable-dev-shm-usage", "--use-fake-device-for-media-stream", "--use-fake-ui-for-media-stream", "--remote-debugging-port=0", "--remote-debugging-address=127.0.0.1", "--user-data-dir=" + str(profile), "about:blank"], stdout=log, stderr=log)
    try:
        active = profile / "DevToolsActivePort"
        for attempt in range(120):
            if active.exists():
                break
            if process.poll() is not None:
                raise SystemExit("Browser exited before its debugging endpoint was available.")
            time.sleep(.25)
        else:
            raise SystemExit("Browser startup timed out.")
        port = int(active.read_text().splitlines()[0])
        environment = dict(os.environ, HORUS_BROWSER_ORIGIN=f"http://127.0.0.1:{server.server_port}", HORUS_CDP_ORIGIN=f"http://127.0.0.1:{port}", HORUS_LOCAL_STATUS_FILE=str(state / "status.json"), HORUS_LOCAL_CREDENTIALS_FILE=str(state / "fixtures/credentials.json"), HORUS_BROWSER_EVIDENCE=str(output), HORUS_BROWSER_MEDIA_FILE=str(fixture), HORUS_BROWSER_VIDEO_FILE=str(root / "test/fixtures/messaging/synthetic_video.mp4"))
        result = subprocess.run(["node", str(root / "tool/verification/browser_chat_reference.mjs")], cwd=root, env=environment, timeout=300)
        if result.returncode:
            raise SystemExit(result.returncode)
    finally:
        process.terminate()
        try:
            process.wait(timeout=10)
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()
        server.shutdown()
        server.server_close()
        shutil.rmtree(profile)
