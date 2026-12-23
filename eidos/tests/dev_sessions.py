"""Desktop integration check for discovery and selection across three launch roots."""
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time

from dev_cli import ROOT, stage


def cli(root, *args, fail=False):
    proc = subprocess.run([root / "eidosctl", *args], capture_output=True, text=True, timeout=40)
    data = json.loads(proc.stdout)
    assert data["ok"] == (proc.returncode == 0) == (not fail), data
    return data["error"] if fail else data["result"]


def test(base):
    a, b, observer = [base / name for name in ("a", "b", "observer")]
    for root in (a, b, observer):
        stage(root)
    existing = cli(observer, "sessions")
    with subprocess.Popen([a / "play", "--no-dev", "--frames", "120"],
                          env=dict(os.environ, EIDOS_WINDOW_HIDDEN="1")) as game:
        time.sleep(0.5)
        assert game.poll() is None
        assert all(s["worktree"] != str(a) for s in cli(observer, "sessions"))
        assert game.wait(timeout=30) == 0

    first = cli(a, "start")
    try:
        if not existing:
            assert cli(observer, "status")["id"] == first["id"]
        assert "unknown" in cli(a, "--session", "", "status", fail=True)
        cli(a, "pause")
        with subprocess.Popen([b / "play", "--frames", "1200"],
                              env=dict(os.environ, CODEX_THREAD_ID="test")) as game:
            try:
                end = time.monotonic() + 30
                while time.monotonic() < end:
                    listed = {s["worktree"]: s for s in cli(observer, "sessions")}
                    if str(b) in listed:
                        break
                    time.sleep(0.1)
                second = listed[str(b)]
                assert not second["visible"] and second["state"] == "running"
                assert not listed[str(a)]["visible"] and listed[str(a)]["state"] == "paused"
                assert cli(a, "status")["id"] == first["id"]
                assert cli(b, "status")["id"] == second["id"]
                assert "--session" in cli(observer, "status", fail=True)
                cli(a, "--session", second["id"], "hide")
                assert not cli(b, "status")["visible"]
                script = base / "scenario.lua"
                script.write_text('assert(Dev.Call("status").state == "paused")')
                cli(b, "--session", first["id"], "scenario", str(script))
            finally:
                for s in cli(observer, "sessions"):
                    if s["worktree"] == str(b):
                        cli(observer, "--session", s["id"], "stop")
            assert game.wait(timeout=15) == 0
        assert "unknown" in cli(a, "--session", second["id"], "status", fail=True)
    finally:
        cli(a, "--session", first["id"], "stop")


if __name__ == "__main__":
    os.environ["GAME"] = str(Path(os.environ.get("GAME", ROOT / "eidos/build-npc/host/eidos")).resolve())
    with tempfile.TemporaryDirectory(dir=ROOT) as temp:
        test(Path(temp))
