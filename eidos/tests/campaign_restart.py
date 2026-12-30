"""Desktop integration. Check scene ownership and saves across fresh processes."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import MODS, make_mod

ROOT = MODS.parent
SCENE = """
local S = require("mods.scenario-kit.scene")
function runScene()
    return S.run("hold", function() while true do coroutine.yield() end end)
end
function cancelScene() S.cancel() end
"""
STATE = """
local Q = require("mods.scenario-kit.quest")
local storage = require("mods.scenario-kit.storage")
local spaces = {shared={fields={visits="number"},defaults={visits=0}}}
if VERSION > 0 then
    spaces.gym = {version=VERSION, fields={wins="number", claimed="boolean"},
        migrate=function(values, old)
            assert(old == 1 and VERSION == 2)
            values.wins = values.wins + 1
        end}
end
Q.state(storage(spaces))
"""


def run(root):
    tools = root / "eidos/tools"
    tools.mkdir(parents=True)
    for name in ("play-mods.sh", "resolve_mods.py", "eidosctl", "scenario.lua"):
        shutil.copy2(ROOT / "eidos/tools" / name, tools)
    shutil.copytree(ROOT / "eidos/tools/commands", tools / "commands")
    (root / "scripts/game").mkdir(parents=True)
    shutil.copy2(ROOT / "scripts/game/play", root / "scripts/game")
    shutil.copytree(MODS / "scenario-kit", root / "mods/scenario-kit")
    campaign = make_mod(root / "mods", "school", dependencies=["scenario-kit"])
    make_mod(root / "mods", "rival", SCENE, dependencies=["scenario-kit"])
    key = hashlib.sha256(os.fsencode(root.resolve())).hexdigest()[:16]
    session = Path(f"/tmp/eidos-{os.getuid()}-{key}")
    env = dict(os.environ, EIDOS_NO_AUDIO="1", EIDOS_FAST_FORWARD="max")
    env.pop("EIDOS_TEST_MOD_SAVES", None)
    env.pop("EIDOS_DEBUG_WARP", None)
    target = []

    def cli(*args):
        process = subprocess.run([tools / "eidosctl", "--timeout", "60", *target, *args],
                                 env=env, text=True, capture_output=True, timeout=75)
        if process.returncode:
            raise RuntimeError(process.stdout + process.stderr + (session / "game.log").read_text()[-1500:])
        return json.loads(process.stdout)["result"]

    def evaluate(code, mod="school"):
        return cli("--mod", mod, "eval", code)

    # Disable the gym schema for one full save, then migrate and reload it twice.
    for index, version in enumerate((1, 0, 2, 2)):
        (campaign / "main.lua").write_text(SCENE + STATE.replace("VERSION", str(version)))
        target.clear()
        target.extend(["--session", cli("start")["id"]])
        try:
            cli("--mod", "school", "wait", "Mod.Game.FieldReady() and Mod.Session._questLoaded")
            cli("pause")
            assert evaluate("return Mod.Session['shared.visits']") == index
            if index == 0:
                assert evaluate("return runScene()")
                assert not evaluate("return runScene()", "rival")
                evaluate("cancelScene()")
                assert evaluate("return runScene()", "rival")
                cli("mods", "reload", "rival")
                assert evaluate("return runScene()")
                evaluate("cancelScene()")
                evaluate("Mod.Session['gym.wins']=7 Mod.Session['gym.claimed']=true")
            elif version == 0:
                assert evaluate("return Mod.Session['gym.wins'] == nil")
            else:
                assert evaluate("return Mod.Session['gym.wins']==8 and Mod.Session['gym.claimed']")
            if index < 3:
                evaluate("Mod.Session['shared.visits']=Mod.Session['shared.visits']+1")
                cli("--mod", "school", "checkpoint", "create", "saved")
                saves = next(session.glob("active/eidos-mods.*/saves"))
                snapshot = root / f"snapshot-{index}"
                shutil.copytree(saves, snapshot)
                env.update(SAVE=str(snapshot / "pokeblack.sav"), EIDOS_TEST_MOD_SAVES=str(snapshot / "mods"))
            print("Restart phase", index, "passed", flush=True)
        finally:
            cli("stop")
    shutil.rmtree(session)


if __name__ == "__main__":
    with tempfile.TemporaryDirectory(dir=ROOT) as temp:
        run(Path(temp))
