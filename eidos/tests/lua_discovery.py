"""Exercise live Lua mod discovery in a disposable, single-screen Eidos session."""
import json
import os
import shutil
from pathlib import Path
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[2]


def manifest(folder, **extra):
    folder.mkdir()
    data = {"id": folder.name, "name": folder.name, "api": 7, "lua": "main.lua", **extra}
    (folder / "eidos_mod.json").write_text(json.dumps(data))
    return folder / "main.lua"


def run(folder):
    clock = folder / "clock"
    manifest(clock).write_text("""
print("clock-start")
Mod.OnFrame(function(t)
    if t % 60 == 0 then print("clock-frame", t) end
end)
""")
    env = dict(os.environ, EIDOS_WATCH_MODS=str(folder))
    env.pop("EIDOS_DEV_FD", None)
    log = folder / "game.log"
    command = ["./play-test", "--mods", str(clock), "--frames", "1680"]
    with log.open("wb") as stream, subprocess.Popen(
        command, cwd=ROOT, env=env, stdout=stream, stderr=subprocess.STDOUT
    ) as game:
        def wait_for(marker, timeout=60):
            deadline = time.monotonic() + timeout
            while marker not in log.read_text(errors="replace"):
                if game.poll() is not None or time.monotonic() > deadline:
                    raise RuntimeError(f"Missing {marker}")
                time.sleep(0.01)

        try:
            wait_for("clock-frame\t60", timeout=1200)  # Allow a first build.
            hidden = manifest(folder / "hidden")
            (hidden.parent / ".dev-only").touch()
            hidden.write_text('print("unexpected-load")')
            manifest(folder / "duplicate", id="clock").write_text('print("unexpected-load")')
            entry = manifest(folder / "late", order=-1)
            wait_for("clock-frame\t180")
            assert "added Lua mod late" not in log.read_text(errors="replace")
            entry.write_text('print("late-start")')
            wait_for("late-start")
            consumer = manifest(folder / "consumer", dependencies=["provider"])
            consumer.write_text('print(require("mods.provider.value"))')
            wait_for("clock-frame\t360")
            assert "added Lua mod consumer" not in log.read_text(errors="replace")
            provider = folder / "provider"
            provider.mkdir()
            (provider / "value.lua").write_text('return "import-success"')
            (provider / "eidos_mod.json").write_text(json.dumps({
                "id": "provider", "name": "Provider", "library": "lua", "api": 7,
            }))
            wait_for("import-success")
            entry.write_text('print("late-reload")')
            wait_for("late-reload")
            config = entry.parent / "eidos_mod.json"
            data = json.loads(config.read_text())
            config.write_text("{")
            wait_for("clock-frame\t540")
            assert "removed Lua mod" not in log.read_text(errors="replace")
            data.update(lua="other.lua", name="Renamed")
            config.write_text(json.dumps(data))
            wait_for("clock-frame\t660")
            assert "removed Lua mod" not in log.read_text(errors="replace")
            (entry.parent / "other.lua").write_text("""
print("changed-entry", Mod.Manifest.name)
Mod.OnUnload(function() print("changed-unload") end)
""")
            wait_for("changed-entry\tRenamed")
            data["name"] = "Updated"
            config.write_text(json.dumps(data))
            wait_for("changed-entry\tUpdated")
            shutil.rmtree(entry.parent)
            wait_for("clock-frame\t960")
            assert log.read_text(errors="replace").count("changed-unload") == 2
            replacement = manifest(folder / "late", dependencies=["provider"])
            replacement.write_text('assert(require("mods.provider.value")); print("restored-mod")')
            wait_for("restored-mod")
            shutil.rmtree(provider)
            wait_for("clock-frame\t1140")
            assert f"removed Lua mod {consumer.parent}" in log.read_text(errors="replace")
            provider.mkdir()
            (provider / "value.lua").write_text('return "import-restored"')
            (provider / "eidos_mod.json").write_text(json.dumps({
                "id": "provider", "name": "Provider", "library": "lua", "api": 7,
            }))
            wait_for("import-restored")
            legacy = folder / "legacy"
            legacy.mkdir()
            (legacy / "start.lua").write_text('print("legacy-start")')
            (legacy / "new.lua").write_text('print("legacy-new")')
            text = legacy / "eidos_mod.txt"
            text.write_text("name = Legacy\napi = 7\nlua = start.lua\n")
            wait_for("legacy-start")
            wait_for("clock-frame\t1380")
            text.write_text("name = Legacy\napi = 7\nlua = new.lua\n")
            wait_for("legacy-new")
            text.unlink()
            wait_for("clock-frame\t1620")
            assert game.wait(timeout=60) == 0
            output = log.read_text(errors="replace")
            assert output.count(f"removed Lua mod {legacy}") == 2
            assert output.count("restored-mod") == 2
            for marker in ("clock-start", "late-start", "late-reload", "changed-entry\tUpdated",
                           "import-success", "legacy-start", "legacy-new"):
                assert output.count(marker) == 1, marker
            assert "unexpected-load" not in output
            assert "Lua error" not in output
        except BaseException:
            print(log.read_text(errors="replace")[-3500:])
            raise


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        run(Path(tmp).resolve())
    print("Lua discovery OK")
