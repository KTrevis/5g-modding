"""End-to-end desktop test. Uses only copies of the mods and the demo save."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import kanto_libraries, make_reload_pair

ROOT = Path(__file__).resolve().parents[2]


def stage(root):
    root.mkdir(parents=True, exist_ok=True)
    # Prepare the real assets before copying Kanto. The isolated launcher has
    # no extraction tools and must only request the already staged resources.
    subprocess.run([ROOT / "scripts/assets/game-assets", "prepare"], cwd=ROOT, check=True)
    assets = root / "scripts/assets/game-assets"
    assets.parent.mkdir(parents=True)
    assets.write_text('#!/bin/sh\n[ "$#" = 1 ] && [ "$1" = prepare ] && touch assets-requested\n')
    assets.chmod(0o755)
    tools = root / "eidos/tools"
    tools.mkdir(parents=True)
    for name in ("play-mods.sh", "resolve_mods.py", "eidosctl", "scenario.lua"):
        shutil.copy2(ROOT / "eidos/tools" / name, tools)
    shutil.copytree(ROOT / "eidos/tools/commands", tools / "commands")
    (root / "scripts/game").mkdir(parents=True)
    shutil.copy2(ROOT / "scripts/game/play", root / "scripts/game")
    shutil.copy2(ROOT / "scripts/game/play-test", root / "scripts/game")
    (root / "scripts/game/eidosctl").symlink_to("../../eidos/tools/eidosctl")
    for library in [*kanto_libraries(), ROOT / "mods/campaign-debugger"]:
        shutil.copytree(library, root / "mods" / library.name)
    make_reload_pair(root / "mods", clock_dependencies=["scenario-kit"])
    shutil.copytree(ROOT / "mods/kanto", root / "mods/kanto")


def test(root):
    stage(root)
    route = root / "mods/patrol/main.lua"
    original = route.read_text()
    # Test the normal save.begin/save.load callbacks on a copy of the demo.
    with (root / "mods/session-clock/main.lua").open("a") as script:
        script.write('\nrequire("mods.scenario-kit.quest").state({fields={progress="number"}})\n')

    target = []

    def cli(*args, fail=False):
        result = subprocess.run([root / "scripts/game/eidosctl", "--timeout", "60", *target, *args],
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
        assert (root / "assets-requested").is_file()
        assert sock.stat().st_mode & 0o777 == 0o600
        # Another checkout must never reach this game without its explicit ID.
        with tempfile.TemporaryDirectory() as other:
            tools = Path(other) / "eidos/tools"
            tools.mkdir(parents=True)
            shutil.copy2(root / "eidos/tools/eidosctl", tools)
            shutil.copytree(root / "eidos/tools/commands", tools / "commands")

            def foreign(*args):
                result = subprocess.run([tools / "eidosctl", *args], text=True, capture_output=True, timeout=40)
                return json.loads(result.stdout)

            try:
                for command in ("status", "stop"):
                    refused = foreign(command)
                    assert not refused["ok"] and "no active session in this worktree" in refused["error"], refused
                assert foreign("--session", started["id"], "status")["result"]["pid"] == pid
            finally:
                other_key = hashlib.sha256(os.fsencode(Path(other).resolve())).hexdigest()[:16]
                shutil.rmtree(f"/tmp/eidos-{os.getuid()}-{other_key}", ignore_errors=True)
        # Automation must use its own save even when ./scripts/game/play supports persistent profiles.
        assert not (root / "profiles/play").exists()
        [original_save] = session.glob("active/eidos-mods.*/saves/pokeblack.sav")
        original_bytes = original_save.read_bytes()
        mods = cli("mods", "list")
        assert {m["namespace"] for m in mods if m["live"]} == {"patrol", "session_clock", "kanto-lab"}
        # Actor IDs are local to the mod. Kanto may be the first loaded slot.
        target.extend(["--mod", "patrol"])
        cli("wait", 'Mod.Game.FieldReady() and Mod.Loaded["mods.actors.patrol"].GetNPC("patrol-1") ~= nil')
        frame = cli("pause")
        assert cli("step", "5")["frame"] == frame + 5
        assert cli("status")["paused"]
        assert not cli("status")["visible"]
        shot = root / "shot.png"
        cli("screenshot", str(shot))
        assert shot.read_bytes().startswith(b"\x89PNG")
        cli("screenshot", "shot.bmp", fail=True)
        tick = cli("status")["frame"]
        assert cli("key", "l+r", "3")["frame"] == tick + 5
        cli("key", "Q", fail=True)
        cli("key", "A", "0", fail=True)
        timeout = cli("--timeout", "0.5", "wait", "false", fail=True)
        assert timeout["timeout"] and "expected false" in timeout["error"] and "observed" in timeout["error"], timeout
        assert cli("native_prompt") is False
        assert cli("prompt") == {"message": False, "question": 0, "ending": False}
        assert cli("eval", 'return Mod.Game.ShowMessage("Ready?")')
        cli("resume")
        assert cli("prompt", "wait") == {"message": True, "question": 0, "ending": False}
        cli("pause")
        cli("key", "A")
        cli("resume")
        cli("wait", "Mod.Game.FieldReady()")
        cli("pause")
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

        def debug(*args, fail=False):
            return cli("--mod", "kanto-lab", "debug", *args, fail=fail)

        assert not debug("scene")["active"]
        assert not debug("progress", "route22.boulder")["ready"]
        assert not debug("flag", "leagueChampion")["set"] or not debug("flag", "leagueChampion")["value"]
        assert not debug("overlay", "on", fail=True)["ok"]
        assert not debug("break", "unknown", fail=True)["ok"]
        assert not debug("map", "7", fail=True)["ok"]
        assert len(debug("map", "2")["cells"]) == 25
        assert debug("break", "wait", "probe")["kind"] == "wait"
        assert kanto('local s=Mod.Loaded["mods.scenario-kit.scene"] return s.run("diagnostic",function() s.pause("probe") end)')
        cli("resume")
        cli("--mod", "kanto-lab", "wait", 'Mod.Loaded["mods.scenario-kit.scene"].current() and Mod.Loaded["mods.scenario-kit.scene"].current().label=="probe"')
        assert cli("status")["paused"]
        stopped = debug("scene")
        assert stopped["name"] == "diagnostic" and stopped["hit"]["id"] == "probe"
        cli("step", "1")
        assert not debug("scene")["active"]
        assert debug("history", "1")[0]["kind"] == "finish"
        assert debug("clear")
        summary = debug()
        assert "overlay" not in summary
        assert summary["recent"][-1]["kind"] == "finish" and summary["position"]
        gate = debug("why", "route22.boulder")
        assert gate["code"] == "requirements_unmet" and gate["missing"]
        assert gate["source"].startswith("route22.lua:")
        assert not debug("trace", "on", "bad key", fail=True)["ok"]
        assert not debug("until", "0", "wait", fail=True)["ok"]
        assert not debug("until", "3", "bad", fail=True)["ok"]
        assert kanto('local s=Mod.Loaded["mods.scenario-kit.scene"] return s.run("bounded",function() s.pause("marker") end)')
        hit = debug("until", "20", "wait", "marker")
        assert hit["matched"] and hit["advanced"] == 1 and hit["snapshot"]["hit"]["id"] == "marker", hit
        limit = debug("until", "3", "scene", "missing")
        assert limit["reason"] == "tick_limit" and limit["advanced"] == 3 and cli("status")["paused"], limit
        assert not debug().get("breakpoint")
        delta = debug("since", str(summary["cursor"]))
        assert [e["kind"] for e in delta["events"]] == ["scene", "wait", "finish"], delta

        assert not debug("diff", fail=True)["ok"]
        assert debug("diff", "mark")["marked"]
        assert debug("trace", "on", "probeFlag")["active"]
        kanto("Mod.Session.probeFlag=false")
        assert debug("trace")["changes"][0]["after"] is False
        assert {"key":"probeFlag","op":"add","after":False} in debug("diff")["flags"]
        kanto("Mod.Session.probeFlag=nil")
        assert debug("trace", "1")["changes"][0]["op"] == "remove"
        assert not debug("trace", "off")["active"]
        assert not debug("trace", "-1", fail=True)["ok"]
        assert not debug("diff")["flags"]
        assert debug("trace", "on")["active"]
        assert kanto('local s=Mod.Loaded["mods.scenario-kit.scene"] return s.run("write",function() Mod.Session.probeFlag=42 end)')
        cli("step", "1")
        change = next(row for row in debug("trace", "off")["changes"] if row["key"]=="probeFlag")
        assert change["scene"]=="write" and change["after"]==42
        kanto("Mod.Session.probeFlag=nil")
        assert kanto('local s=Mod.Loaded["mods.scenario-kit.scene"] return s.run("stuck",function() for i=1,600 do s.pause("door") end end)')
        stalled = debug("until", "610", "stall", "stuck")
        assert stalled["matched"] and stalled["snapshot"]["stalled"] and stalled["advanced"] == 600, stalled
        cli("step", "1")
        assert not debug()["stalled"]
        assert quest("list")["entries"][0]["id"] == "intro"
        assert quest("get", "intro")["objectives"][0]["id"] == "meet"
        assert quest("get", "parcel")["status"] == "LOCKED"
        assert not quest("get", "unknown", fail=True)["ok"]
        assert not quest("list", "0", fail=True)["ok"]
        assert quest("storage")["loaded"]
        count = cli("bag", "count", "17")
        assert cli("eval", "return Mod.Game.BadgeHas(0)") == 0
        kanto("local d=Mod.Session d.metChen=true d.starterChoice1g=2 d.blueBattleCompleted=true")
        assert quest("get", "parcel")["status"] == "AVAILABLE"
        clock("Mod.Session.progress = 3")
        cli("checkpoint", "create", "base")
        assert cli("checkpoint", "list") == ["base"]
        saves = original_save.parent / "campaign-kanto"
        assert (saves / "pokeblack.sav").read_bytes() != original_bytes
        assert original_save.read_bytes() == original_bytes
        sidecar = saves / "mods/patrol/pokeblack.bin"
        assert not sidecar.exists()
        cli("player", "money", "5678")
        assert cli("bag", "add", "17") == count + 1
        assert cli("eval", "return Mod.Game.BadgeSet(0)") == 0
        kanto('local d=Mod.Session d.starterChoice1g=3 d.chenParcel="delivered"')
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
        assert kanto("return Mod.Session.starterChoice1g") == 2
        assert quest("get", "parcel")["status"] == "AVAILABLE"
        assert not sidecar.exists() and not cli("eval", "return Mod.Storage.Load()")
        assert unrelated.read_bytes() == b"untouched"
        assert original_save.read_bytes() == original_bytes
        assert cli("player", "money") == 1234
        cli("checkpoint", "restore", "later")
        assert kanto("return Mod.Session.starterChoice1g") == 3
        assert quest("get", "parcel")["status"] == "REWARDED"
        assert cli("player", "money") == 5678 and clock("return Mod.Session.progress") == 8
        assert cli("bag", "count", "17") == count + 1
        assert cli("eval", "return Mod.Game.BadgeHas(0)") == 1
        assert cli("eval", "return Mod.Storage.Load()") == "second"
        assert unrelated.read_bytes() == b"untouched"
        assert original_save.read_bytes() == original_bytes
        cli("checkpoint", "restore", "base")
        assert cli("player", "money") == 1234
        assert cli("party", "list")[-1]["hp"] == 5
        assert cli("status")["paused"]
        cli("resume")
        cli("wait", 'Mod.Loaded["mods.actors.patrol"].GetNPC("patrol-1") ~= nil')
        cli("pause")
        route.write_text(original.replace("local distance = 3", "local distance = 1"))
        cli("mods", "reload", "patrol")
        for _ in range(50):
            cli("step", "5")
            info = cli("eval", 'local n = Mod.Loaded["mods.actors.patrol"].GetNPC("patrol-1") return n and n:Inspect()')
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
        assert kanto("return Mod.Game.Warp(442,47,59,0)")
        cli("wait", "Mod.Game.Zone()==442 and Mod.Game.FieldReady()")
        cli("pause")

        def explore(*args, fail=False):
            return cli("--mod", "kanto-lab", "explore", *args, fail=fail)

        assert explore() == {"exploring": False}
        assert explore("on") == {"exploring": True}
        explore("maybe", fail=True)
        # A duel ends at once: the scene goes on, with neither a win nor a loss.
        assert kanto('''exploreProbe=nil return Mod.Loaded["mods.scenario-kit.quest"].run("explore", function()
            local Q = Mod.Loaded["mods.scenario-kit.quest"]
            exploreProbe={duel=Q.map(442):npc(1):battle(1,"Probe",1)==nil, wild=Q.wildBattle(16,3)==nil}
        end)''')
        cli("resume")
        cli("--mod", "kanto-lab", "wait", "exploreProbe ~= nil and Mod.Game.FieldReady()")
        cli("pause")
        assert kanto("return exploreProbe") == {"duel": True, "wild": True}
        assert kanto("return Mod.Game.FieldReady()")
        assert explore("off") == {"exploring": False}
        assert debug("triggers")["steps"] > 0
        trainer = debug("trainer", "kenon_bug_catcher_1")
        assert debug("why", trainer["id"])["code"] == "outside_lane"
        assert trainer["id"] in [row["id"] for row in debug()["nearby"]]
        assert ".lua:" in trainer["source"] and debug("triggers")["handlers"][0]["source"]
        assert trainer["present"] and trainer["reason"] == "outside lane"
        cells = debug("map")["cells"]
        assert any(c.get("sight") == trainer["id"] for c in cells)
        assert any(c.get("mask") for c in cells)
        assert not cli("errors")
        # Walk on the real field, including a turn, an occupied edge and
        # recovery after releasing the pad. Leave normal encounters active.
        cli("walk", "-1", "59", fail=True)
        cli("walk", "47", fail=True)
        assert cli("walk", "47", "59") == "arrived"
        assert cli("walk", "50", "59") == "blocked"
        pos = cli("player", "get")["position"]
        assert (pos["x"], pos["z"]) == (49, 59), pos
        assert cli("walk", "47", "58") == "arrived"
        assert cli("status")["paused"]
        cli("step", "40")
        pos = cli("player", "get")["position"]
        assert (pos["x"], pos["z"]) == (47, 58), pos
        cli("resume")
        # tp uses the map's current spawn, including any moved city blocks.
        zones = {m["zone"]: m for m in json.loads((ROOT / "maps/zones.json").read_text())}
        for zone in (473, 455):
            _, map_x, _, map_z, _ = map(int, zones[zone]["debug_warp"].split())
            x, z = map_x // 16, map_z // 16
            assert cli("eval", f"return tp({zone})") is True
            cli("wait", f"Mod.Game.GetPlayer().zone == {zone} and Mod.Game.GetPlayer().position ~= nil")
            cli("wait", "Mod.Game.FieldReady()")
            cli("pause")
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
