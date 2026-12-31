"""Repeat SDK loading measurements without launching the game."""
from collections import Counter
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
EIDOS = ROOT / "eidos"
PREVIEW = Path(os.environ.get("EIDOS_LUA_PREVIEW", EIDOS / "build-sdk/engine/lua_ui/lua_ui_preview")).resolve()
if not PREVIEW.is_file():
    PREVIEW = EIDOS / "build-lua-module/engine/lua_ui/lua_ui_preview"


def probe(code, modules=None, expected=None, *, campaign=False):
    """Each test uses the real loader with a separate temporary mod."""
    with tempfile.TemporaryDirectory(prefix="eidos-api-") as work:
        mod = Path(work) / "probe"
        mod.mkdir()
        kanto = ROOT / "mods/kanto"
        source_manifest = json.loads((kanto / "eidos_mod.json").read_text())
        libraries = source_manifest["dependencies"]
        manifest = dict(id="probe", name="Probe", version="1.0.0", state="probe",
                        api=7, lua="main.lua", dependencies=libraries)
        if campaign:
            manifest["tables"] = source_manifest["tables"]
            for table in manifest["tables"]:
                filename = table.split(maxsplit=1)[1]
                (mod / filename).write_bytes((kanto / filename).read_bytes())
        (mod / "eidos_mod.json").write_text(json.dumps(manifest))
        for filename, source in {"main.lua": code, **(modules or {})}.items():
            (mod / filename).parent.mkdir(parents=True, exist_ok=True)
            (mod / filename).write_text(source)
        roots = [ROOT / "mods" / name for name in libraries]
        result = subprocess.run([PREVIEW, "--check", *roots, mod], cwd=work, text=True,
                                capture_output=True, timeout=30)
        log = result.stdout + result.stderr
        failed = result.returncode != 0 or "Lua error |" in log
        if failed != bool(expected) or (expected and expected not in log):
            raise RuntimeError(f"Expected diagnostic {expected!r}, got {result.returncode}\n{log}")
        return log


def surface():
    events = json.loads((EIDOS / "sdk/api/v7/events.json").read_text())["events"]
    names = {event["name"] for event in events}
    lua = EIDOS / "sdk/lua"
    types = (lua / "types/game.lua").read_text()
    declared = set(re.findall(r"fun\(name: '([^']+)'", types))
    bound = set(re.findall(r'\[\d+\] = \{"([\w.]+)"', (lua / "generated.inc").read_text()))
    # Lua-only events are defined directly in bindings.c, outside the C API.
    extra = set(re.findall(r'(?m)^static const LuaEvent \w+ = \{\s*"([\w.]+)"',
                           (lua / "bindings.c").read_text()))
    if names != bound or names | extra != declared:
        raise RuntimeError(((names | extra) ^ declared, names ^ bound))
    names.update(extra)
    probe("\n".join(f'Mod.On("{name}", function() end)' for name in sorted(names)))
    exposed = probe("""
local function show(key, t)
    for k, v in pairs(t) do
        if type(v) == "function" then print("EXPOSED:" .. key .. "." .. k) end
    end
end
show("Mod", Mod)
show("Game", Mod.Game)
show("Storage", Mod.Storage)
local actors = require("mods.actors.patrol")
show("Actors", actors)
show("Move", actors.Move)
local services = require("mods.scenario-kit.services")
services.patrol = actors
services.shop = require("mods.shop-kit.shop")
services.combat = require("mods.battle-kit.orchestrate")
local Q = require("mods.scenario-kit.quest")
show("Q", Q)
show("Player", Q.player)
local m = Q.map(1)
show("Map", m)
show("NPC", m:npc(1))
if Mod.UI then show("UI", Mod.UI) end
assert(type(tp) == "function")
""")
    calls = set(re.findall(r"EXPOSED:([\w.]+)", exposed))
    public = {key[5:] for key in calls if key.startswith("Game.")}
    typed = set()
    for path in (lua / "types").glob("*.lua"):
        typed.update(re.findall(r"function Mod\.Game\.(\w+)\(", path.read_text()))
    if public != typed:
        raise RuntimeError(f"Mod.Game and LuaLS differ: {public ^ typed}")
    print(len(names), "recognized events,", len(public), "Mod.Game functions")
    print(dict(sorted(Counter(k.split(".")[0] for k in calls).items())))


def limits():
    for count in (33, 224, 512, 513):
        probe(f'for i=1,{count-1} do require("m"..i) end',
              {f"m{i}.lua": "return true" for i in range(1, count)},
              "too many Lua modules" if count == 513 else None)
    for size in (65536, 65537):
        probe("--" + "x" * (size - 2),
              expected="oversized Lua file" if size == 65537 else None)
    probe('assert(require("maps.route") == 42)', {"maps/route.lua": "return 42"})
    for name in (".route", "maps.", "maps..route", "../route", "maps/route"):
        probe(f'require("{name}")', expected="require expects a local module name")
    kanto = ROOT / "mods/kanto"
    modules = {p.relative_to(kanto).as_posix(): p.read_text() for p in kanto.rglob("*.lua")
               if "tests" not in p.relative_to(kanto).parts}
    entry = modules.pop("main.lua")
    for code, files, spare in [("", {}, 128), (entry, modules, 63)]:
        for count in (spare, spare + 1):
            probe(code + f'\nfor i=1,{count} do Mod.On("player.step",function() end) end',
                  files, "too many subscriptions" if count > spare else None, campaign=bool(files))
    print("Reproduced file, path and subscription limits")


def scale():
    # Synthetic load. Maps and actors are Lua references without rendering.
    for count in (0, 100, 223, 322, 512):
        probe("""
local q = require("mods.scenario-kit.quest")
for i=1,223 do q.map(i):onStep(function() end) end
for i=1,918 do q.map((i-1)%223+1):npc(i):onTalk(function() end) end
for i=1,COUNT do
    q.define{id="test"..i, title="Test", start={zone=1},
             objectives={{id="win", kind="defeatTrainer", trainer=i, text="Complete"}}}
end
q.register()
""".replace("COUNT", str(count)))
        print(count, "quests loaded successfully")
    probe("while true do end", expected="instruction limit")


def journal():
    for count in (100, 223, 322):
        code = """
local codec = require("mods.scenario-kit.entries")
local entries = {}
for i=1,COUNT do
    entries[i]={id="test"..i, startZone=1, status="REWARDED", title=string.rep("T", 25),
                description=string.rep("D", 120),
                objectives={{id="go",kind="visitMap",zone=2,current=1,total=1,text=string.rep("O", 50)}},
                reward={kind="item",item=17, count=1, title=string.rep("R", 20)}}
end
local packet = codec.encode(entries)
assert(#codec.decode(packet) == #entries)
Mod.Publish("quests", packet)
print("SIZE:" .. #packet)
""".replace("COUNT", str(count))
        log = probe(code)
        size = int(re.search(r"SIZE:(\d+)", log)[1])
        print(count, "public quest entries,", size, "bytes")


if __name__ == "__main__":
    surface()
    limits()
    scale()
    journal()
