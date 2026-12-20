"""Rejouer les mesures de chargement du SDK. Aucun lancement du jeu."""
from collections import Counter
import json
from pathlib import Path
import re
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
EIDOS = ROOT / "eidos"
PREVIEW = EIDOS / "build-sdk/engine/lua_ui/lua_ui_preview"


def probe(code, modules=None, expected=None):
    """Chaque essai utilise le vrai chargeur sur un mod temporaire indépendant."""
    with tempfile.TemporaryDirectory(prefix="eidos-api-") as work:
        mod = Path(work) / "probe"
        mod.mkdir()
        manifest = dict(id="probe", name="Probe", version="1.0.0", state="probe",
                        api=7, lua="main.lua")
        (mod / "eidos_mod.json").write_text(json.dumps(manifest))
        for filename, source in {"main.lua": code, **(modules or {})}.items():
            (mod / filename).parent.mkdir(exist_ok=True)
            (mod / filename).write_text(source)
        result = subprocess.run([PREVIEW, "--check", mod], cwd=work, text=True,
                                capture_output=True, timeout=30)
        log = result.stdout + result.stderr
        failed = result.returncode != 0 or "Lua error |" in log
        if failed != bool(expected) or (expected and expected not in log):
            raise RuntimeError(f"Diagnostic attendu {expected!r}, résultat {result.returncode}\n{log}")
        return log


def surface():
    events = json.loads((EIDOS / "sdk/api/v7/events.json").read_text())["events"]
    names = {event["name"] for event in events}
    lua = EIDOS / "sdk/lua"
    types = (lua / "types/game.lua").read_text()
    declared = set(re.findall(r"fun\(name: '([^']+)'", types))
    bound = set(re.findall(r'\[\d+\] = \{"([\w.]+)"', (lua / "generated.inc").read_text()))
    if names != declared or names != bound:
        raise RuntimeError((names ^ declared, names ^ bound))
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
show("Move", Mod.Game.Move)
local Q = Mod.Quest()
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
        raise RuntimeError(f"Écart Mod.Game et LuaLS {public ^ typed}")
    print(len(names), "événements reconnus,", len(public), "fonctions Mod.Game")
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
    modules = {p.name: p.read_text() for p in kanto.glob("*.lua")}
    entry = modules.pop("main.lua")
    for code, files, spare in [("", {}, 128), (entry, modules, 109)]:
        for count in (spare, spare + 1):
            probe(code + f'\nfor i=1,{count} do Mod.On("player.step",function() end) end',
                  files, "too many subscriptions" if count > spare else None)
    print("Limites reproduites pour les fichiers, les chemins et les abonnements")


def scale():
    # Charge synthétique. Les cartes et acteurs sont des références Lua sans rendu.
    for count in (0, 100, 223, 322):
        probe("""
local q = Mod.Quest()
for i=1,223 do q.map(i):onStep(function() end) end
for i=1,918 do q.map((i-1)%223+1):npc(i):onTalk(function() end) end
for i=1,COUNT do
    q.define{id="test"..i, title="Test", start={zone=1},
             objectives={{id="win", kind="defeatTrainer", trainer=i, text="Complete"}}}
end
q.register()
""".replace("COUNT", str(count)), expected="instruction limit" if count == 322 else None)
        print(count, "quêtes", "limite atteinte" if count == 322 else "chargement réussi")


def journal():
    renderer = (EIDOS / "sdk/lua/journal.lua").read_text()
    for count in (100, 223, 322):
        code = """
local render = require("journal")
local entries = {}
for i=1,COUNT do
    entries[i]={status="REWARDED", title=string.rep("T", 25),
                description=string.rep("D", 120),
                objectives={{current=1,total=1,text=string.rep("O", 50)}},
                reward={item=17, count=1, title=string.rep("R", 20)}}
end
print("SIZE:" .. #render(entries))
""".replace("COUNT", str(count))
        log = probe(code, {"journal.lua": renderer})
        size = int(re.search(r"SIZE:(\d+)", log)[1])
        print(count, "entrées de journal,", size, "octets")


if __name__ == "__main__":
    surface()
    limits()
    scale()
    journal()
