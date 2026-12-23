"""End-to-end desktop test. Uses only copies of the mods and the demo save."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import make_reload_pair

ROOT = Path(__file__).resolve().parents[2]


def stage(root):
    tools = root / "eidos/tools"
    tools.mkdir(parents=True)
    for name in ("play-mods.sh", "eidosctl", "scenario.lua"):
        shutil.copy2(ROOT / "eidos/tools" / name, tools)
    shutil.copytree(ROOT / "eidos/tools/commands", tools / "commands")
    shutil.copy2(ROOT / "play", root)
    shutil.copy2(ROOT / "play-test", root)
    (root / "eidosctl").symlink_to("eidos/tools/eidosctl")
    make_reload_pair(root / "mods")
    shutil.copytree(ROOT / "mods/kanto", root / "mods/kanto")


def test(root):
    stage(root)
    route = root / "mods/patrol/main.lua"
    original = route.read_text()
    # Test the normal save.begin/save.load callbacks on a copy of the demo.
    with (root / "mods/session-clock/main.lua").open("a") as script:
        script.write('\nMod.Quest().state({fields={progress="number"}})\n')

    target = []

    def cli(*args, fail=False):
        result = subprocess.run([root / "eidosctl", "--timeout", "60", *target, *args],
                                text=True, capture_output=True, timeout=70)
        print(*args, result.stdout[:300], result.stderr[:300], flush=True)
        data = json.loads(result.stdout)
        assert data["ok"] == (result.returncode == 0) == (not fail), data
        return data if fail else data["result"]

    assert not cli("--session", "missing", "status", fail=True)["ok"]
    key = hashlib.sha256(os.fsencode(root.resolve())).hexdigest()[:16]
    session = Path(f"/tmp/eidos-{os.getuid()}-{key}")
    session.chmod(0o755)
    try:
        assert "unsafe" in cli("status", fail=True)["error"]
    finally:
        session.chmod(0o700)
    started = cli("start")
    target = ["--session", started["id"]]
    pid = started["pid"]
    sock = session / (started["id"] + ".sock")
    try:
        assert sock.stat().st_mode & 0o777 == 0o600
        # Automation must use its own save even when ./play supports persistent profiles.
        assert not (root / "profiles/play").exists()
        assert len(list(session.glob("active/eidos-mods.*/saves/pokeblack.sav"))) == 1
        mods = cli("mods", "list")
        assert {m["namespace"] for m in mods if m["live"]} == {"patrol", "session_clock", "kanto-lab"}
        # Actor IDs are local to the mod. Kanto may be the first loaded slot.
        target.extend(["--mod", "patrol"])
        cli("wait", 'Mod.Game.GetNPC("patrol-1") ~= nil')
        frame = cli("pause")
        assert cli("step", "5")["frame"] == frame + 5
        assert cli("status")["paused"]
        assert not cli("status")["visible"]
        assert cli("--timeout", "0.5", "wait", "false", fail=True)["timeout"]
        scenario = root / "test.lua"
        scenario.write_text("local t = Dev.Pause()\nassert(Dev.Step(2).frame == t+2)\n"
                            "assert(Dev.Eval([[return 123]]) == 123)")
        cli("scenario", str(scenario))
        assert cli("eval", 'return {1, false, "a\\nb"}') == [1, False, "a\nb"]
        cli("eval", "while true do end", fail=True)
        cli("eval", "local t = {} t.self = t return t", fail=True)
        assert cli("player", "get")["zone"] == 391
        assert cli("player", "money", "1234") == 1234
        cli("party", "add", "25", "0", fail=True)
        team = cli("party", "add", "25", "20")
        assert team[-1]["species"] == 25 and team[-1]["level"] == 20
        assert cli("party", "set", str(len(team)), "hp", "5")["hp"] == 5

        def clock(source):
            return cli("--mod", "session_clock", "eval", source)

        def quest(*args, fail=False):
            return cli("--mod", "kanto-lab", "quest", *args, fail=fail)

        def kanto(source):
            return cli("--mod", "kanto-lab", "eval", source)

        assert quest("list")["entries"][0]["id"] == "intro"
        assert quest("get", "intro")["objectives"][0]["id"] == "meet"
        assert quest("get", "parcel")["status"] == "LOCKED"
        assert not quest("get", "unknown", fail=True)["ok"]
        assert not quest("list", "0", fail=True)["ok"]
        assert quest("storage")["loaded"]
        count = cli("bag", "count", "17")
        assert cli("eval", "return Mod.Game.BadgeHas(0)") == 0
        kanto("local d=Mod.Quest().data d.metChen=true d.starterChoice1g=2 d.blueBattleCompleted=true")
        assert quest("get", "parcel")["status"] == "AVAILABLE"
        clock("Mod.Session.progress = 3")
        cli("checkpoint", "create", "base")
        assert cli("checkpoint", "list") == ["base"]
        saves = next(session.glob("active/eidos-mods.*/saves"))
        sidecar = saves / "mods/patrol/pokeblack.bin"
        assert not sidecar.exists()
        cli("player", "money", "5678")
        assert cli("bag", "add", "17") == count + 1
        assert cli("eval", "return Mod.Game.BadgeSet(0)") == 0
        kanto('local d=Mod.Quest().data d.starterChoice1g=3 d.chenParcel="delivered"')
        clock("Mod.Session.progress = 8")
        assert cli("eval", 'return Mod.Storage.Store("second")')
        cli("checkpoint", "create", "later")
        assert sidecar.is_file()
        unrelated = sidecar.with_name("another.bin")
        unrelated.write_bytes(b"untouched")
        broken = session / "active/checkpoints/broken.zip"
        broken.write_bytes(b"partial snapshot")
        assert "corrupt" in cli("checkpoint", "restore", "broken", fail=True)["error"]
        assert cli("status")["paused"] and cli("player", "money") == 5678
        assert cli("eval", "return Mod.Storage.Load()") == "second"
        broken.unlink()
        cli("checkpoint", "restore", "base")
        assert cli("bag", "count", "17") == count
        assert cli("eval", "return Mod.Game.BadgeHas(0)") == 0
        assert clock("return Mod.Session.progress") == 3
        assert quest("storage") == {"loaded": True, "inStep": True}
        assert kanto("return Mod.Quest().data.starterChoice1g") == 2
        assert quest("get", "parcel")["status"] == "AVAILABLE"
        assert not sidecar.exists() and not cli("eval", "return Mod.Storage.Load()")
        assert unrelated.read_bytes() == b"untouched"
        assert cli("player", "money") == 1234
        cli("checkpoint", "restore", "later")
        assert kanto("return Mod.Quest().data.starterChoice1g") == 3
        assert quest("get", "parcel")["status"] == "REWARDED"
        assert cli("player", "money") == 5678 and clock("return Mod.Session.progress") == 8
        assert cli("bag", "count", "17") == count + 1
        assert cli("eval", "return Mod.Game.BadgeHas(0)") == 1
        assert cli("eval", "return Mod.Storage.Load()") == "second"
        assert unrelated.read_bytes() == b"untouched"
        cli("checkpoint", "restore", "base")
        assert cli("player", "money") == 1234
        assert cli("party", "list")[-1]["hp"] == 5
        assert cli("status")["paused"]
        cli("resume")
        cli("wait", 'Mod.Game.GetNPC("patrol-1") ~= nil')
        cli("pause")
        route.write_text(original.replace("local distance = 3", "local distance = 1"))
        cli("mods", "reload", "patrol")
        for _ in range(50):
            cli("step", "5")
            info = cli("eval", 'local n = Mod.Game.GetNPC("patrol-1") return n and n:Inspect()')
            if info and info["x"] == 4 and info["step"] == 2:
                break
        assert info and (info["x"], info["z"], info["step"]) == (4, 7, 2)
        route.write_text("local =")
        cli("mods", "reload", "patrol", fail=True)
        assert cli("errors")[0]["error"]
        assert cli("npc", "get", "patrol-1")["x"] == 4
        route.write_text(original)
        cli("mods", "reload", "patrol")
        assert not cli("errors")
        assert cli("logs") and cli("events")
        assert cli("status")["pid"] == pid
        cli("resume")
        cli("eval", "tp(427)", fail=True)
        cli("eval", "tp(65534)", fail=True)
        assert cli("player", "get")["zone"] == 391
        for zone, x, z in [(473, 32, 52), (455, 26, 49)]:
            assert cli("eval", f"return tp({zone})") is True
            cli("wait", f"Mod.Game.GetPlayer().zone == {zone} and Mod.Game.GetPlayer().position ~= nil")
            cli("step", "120")
            player = cli("player", "get")
            assert player["zone"] == zone
            assert (player["position"]["x"], player["position"]["z"]) == (x, z)
            cli("resume")
    finally:
        cli("stop")
        assert not (session / "active").exists()
        assert not sock.exists()
        shutil.rmtree(session)


if __name__ == "__main__":
    game = Path(os.environ.get("GAME", ROOT / "eidos/build-npc/host/eidos")).resolve()
    assert game.is_file(), game
    os.environ["GAME"] = str(game)
    with tempfile.TemporaryDirectory(dir=ROOT) as temp:
        test(Path(temp))
