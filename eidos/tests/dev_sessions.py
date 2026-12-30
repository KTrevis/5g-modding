"""Desktop integration check for discovery and selection across three launch roots."""
from contextlib import contextmanager
import json
import os
from pathlib import Path
import signal
import subprocess
import tempfile
import time

from dev_cli import ROOT, stage


def cli(root, *args, fail=False):
    proc = subprocess.run([root / "scripts/game/eidosctl", *args], capture_output=True, text=True, timeout=40)
    data = json.loads(proc.stdout)
    assert data["ok"] == (proc.returncode == 0) == (not fail), data
    return data["error"] if fail else data["result"]


@contextmanager
def private_game(command, **kwargs):
    # A launcher waiting on SDL must not turn a failed check into an unbounded wait.
    with subprocess.Popen(command, start_new_session=True, **kwargs) as game:
        try:
            yield game
        finally:
            if game.poll() is None:
                try:
                    os.killpg(game.pid, signal.SIGKILL)
                except ProcessLookupError:
                    pass


def test(base):
    a, b, observer = [base / name for name in ("a", "b", "observer")]
    for root in (a, b, observer):
        stage(root)
    assert all(s["worktree"] not in (str(a), str(b)) for s in cli(observer, "sessions"))
    # End the private game only after checking discovery.
    script, log = a / "steps", a / "game.log"
    script.write_text("log private-ready\nawait checked\nquit\n")
    env = dict(os.environ, EIDOS_UI_SCRIPT=str(script))
    with log.open("w") as stream, private_game(
        [a / "scripts/game/play-test"], env=env, stdout=stream, stderr=subprocess.STDOUT
    ) as game:
        try:
            end = time.monotonic() + 30
            while "ui script: private-ready" not in log.read_text(errors="replace"):
                if game.poll() is not None or time.monotonic() >= end:
                    raise RuntimeError(f"Expected private game ready: {log.read_text(errors='replace')[-1000:]}")
                time.sleep(0.03)
            assert game.poll() is None
            assert all(s["worktree"] != str(a) for s in cli(observer, "sessions"))
            assert game.poll() is None
        finally:
            (a / "mods/session-clock/main.lua").write_text('print("test:checked")')
        assert game.wait(timeout=30) == 0, log.read_text(errors="replace")[-1000:]

    first = cli(a, "start")
    try:
        assert cli(observer, "--session", first["id"], "status")["id"] == first["id"]
        assert "no active session in this worktree" in cli(observer, "status", fail=True)
        assert "unknown" in cli(a, "--session", "", "status", fail=True)
        cli(a, "--session", first["id"], "pause")
        with private_game([b / "scripts/game/play-test", "--dev"]) as game:
            try:
                listed = {}
                end = time.monotonic() + 30
                while time.monotonic() < end:
                    listed = {s["worktree"]: s for s in cli(observer, "sessions")}
                    if str(b) in listed and listed[str(b)]["state"] == "running":
                        break
                    time.sleep(0.1)
                else:
                    raise RuntimeError(f"Expected running session in {b}, got {listed}")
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
