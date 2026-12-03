"""Connects a phone to a Hermes that was never set up for one: `hermes handheld`, from nothing to connected.

Needs lab.localhost in the hosts file. Like live.py, it uses a throwaway HERMES_HOME and starts its own Hermes.
"""
import os
import shlex
import shutil
import subprocess
import sys
import threading
import time

import live
from live import HERE, HERMES, HOME, hermes, wait

ADDRESS = f"http://lab.localhost:{live.PORT}"
CONFIG = live.CONFIG.replace(f'webapp: {{enabled: true, port: {live.PORT}, public_url: "{live.BASE}"}}',
                             f"webapp: {{port: {live.PORT}}}")

if __name__ == "__main__":
    for s in (sys.stdout, sys.stderr):
        s.reconfigure(encoding="utf-8", errors="replace")
    assert "public_url" not in CONFIG
    HOME.mkdir(parents=True, exist_ok=True)
    (HOME / "config.yaml").write_text(CONFIG, "utf-8")
    shutil.copytree(HERE / "handheld-push", HOME / "plugins/handheld-push", dirs_exist_ok=True,
                    ignore=shutil.ignore_patterns("__pycache__"))
    pair = live.load_pair()
    live.serve(live.Model, live.MODEL)
    out = open(HOME / "gateway.out", "ab")
    start = shlex.split(os.environ["LIVE_GATEWAY"]) if os.environ.get("LIVE_GATEWAY") else HERMES
    g = subprocess.Popen([*start, "gateway", "run"], env=live.ENV, stdin=subprocess.DEVNULL, stdout=out, stderr=out)
    said, ok = [], False
    try:
        wait("the worker", (HOME / "handheld/bridge.json").exists, 180)
        p = subprocess.Popen([*HERMES, "handheld", "--address", ADDRESS, "--terminal"], env=live.ENV, text=True,
                             stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             encoding="utf-8", errors="replace")

        def read():
            for line in p.stdout:
                said.append(line)
                print("   ", line.rstrip()[:150], flush=True)
        threading.Thread(target=read, daemon=True).start()
        t = time.time()
        wait("a code to scan", lambda: p.poll() is not None or any("Scan this" in x for x in said), 1200)
        assert p.poll() is None, "setup ended early"
        live.phone("iphone")  # what the app does once it has signed in
        wait("the end of setup", lambda: p.poll() is not None, 60)
        assert p.returncode == 0 and any("connected" in x for x in said)
        code, text = hermes("handheld", "check")
        assert code == 0 and "The address works" in text, text
        ok = True
        print(f"ok    set up from nothing ({time.time() - t:.0f} s)")
    finally:
        if not ok:
            print((HOME / "gateway.out").read_text("utf-8", "replace")[-3000:])
        hermes("gateway", "stop")
        live.stop(g)
