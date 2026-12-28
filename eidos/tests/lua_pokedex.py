"""Exercise regional Pokédex switching on a disposable demo save."""
import argparse
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile

from lua_fixtures import kanto_mods

ROOT = Path(__file__).resolve().parents[2]

# Check the former National unlock and a simulated second regional unlock.
DEX_STEPS = """mash field A 35
wait field 10
frames 225
key X
wait field-menu 40
key DOWN
frames 12
key A
wait pokedex 60
frames 160
shot title
key A
frames 260
shot list
key SELECT
frames 150
shot next
key SELECT
frames 150
shot again
key A
frames 160
shot detail
key B
frames 150
key START
frames 170
shot search
key B
frames 180
key B
wait field-menu 15
shot back
quit
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "save", "data", "output"):
        parser.add_argument("--" + name, type=Path, required=True)
    parser.add_argument("--state", choices=("pokedex", "regions"), default="pokedex")
    args = parser.parse_args()
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="eidos-pokedex-") as directory:
        root = Path(directory)
        profile = root / "profile"
        (profile / "saves").mkdir(parents=True)
        shutil.copyfile(args.save, profile / "saves/pokeblack.sav")
        (profile / "settings.ini").write_text("[layout]\nui_theme = kosmos\n")
        mod = root / "kanto"
        shutil.copytree(ROOT / "mods/kanto", mod)
        with (mod / "main.lua").open("a") as entry:
            setup = {
                "pokedex": """
    Q.data.metChen, Q.data.blueBattleCompleted = true, true
    assert(Mod.Game.AddPartyMember(4, 5))
    assert(Q.player:receivePokedex(true))
    Q.data.chenParcel = "delivered"
    print("dex-ready")""",
                "regions": """
    Q.data.metChen, Q.data.blueBattleCompleted = true, true
    assert(Mod.Game.AddPartyMember(4, 5))
    assert(Mod.Game.AddPartyMember(495, 5))
    assert(Q.player:receivePokedex(false))
    assert(Mod.Game.NationalDex() == 0)
    assert(Mod.Game.SetPokedexRegions({"kanto", "unova"}))
    assert(not Mod.Game.SetPokedexRegions({"kanto", "kanto"}))
    assert(not Mod.Game.SetPokedexRegions({"bad"}))
    Q.data.chenParcel = "delivered"
    print("dex-ready")""",
            }[args.state]
            entry.write(f"""
Q.onReady(function()
    {setup}
end)
Mod.On("menu.open", function()
    assert(Q.status("parcel") == "REWARDED")
    print("dex-menu-ok")
end)
""")
        script = root / "steps.txt"
        script.write_text(DEX_STEPS)
        cmd = [args.game.resolve(), "--profile-dir", profile, "--data-root", args.data.resolve(),
               "--mod", kanto_mods(mod), "--volume", "0", "--window", "--windowed", "--layout", "one",
               "--frames", "3200", "--screenshot-dir", root]
        env = dict(os.environ, EIDOS_WINDOW_HIDDEN="1", SDL_MAC_BACKGROUND_APP="1", EIDOS_UI_SCREEN_LOG="1", EIDOS_UI_SCRIPT=str(script), EIDOS_FAST_FORWARD="1")
        env.pop("EIDOS_DEBUG_WARP", None)
        with (output / "game.log").open("wb") as stream:
            result = subprocess.run(cmd, env=env, cwd=root, stdout=stream, stderr=subprocess.STDOUT, timeout=100)
        trace = (output / "game.log").read_text(errors="replace")
        shots = list(root.glob("*.bmp"))
        for shot in shots:
            shutil.copyfile(shot, output / shot.name)
        if (result.returncode or "Lua error |" in trace or "dex-menu-ok" not in trace
                or "the test script ended" not in trace):
            raise RuntimeError(trace[-2000:])
        if "dex-ready" not in trace or {p.stem for p in shots} != {"title", "list", "next", "again", "detail", "search", "back"}:
            raise RuntimeError(trace[-2000:])
        # Compare the static region heading, excluding the moving sprite.
        def header(name, percent=50):
            bmp = (output / (name + ".bmp")).read_bytes()
            offset, _, width, height = struct.unpack_from("<IIii", bmp, 10)
            stride = (width * 3 + 3) & ~3
            return b"".join(bmp[offset + row * stride:offset + row * stride + width * 3 * percent // 100]
                            for row in range(height * 88 // 100, height * 95 // 100))
        if header("list") != header("again") or (header("list") != header("next")) != (args.state == "regions"):
            raise RuntimeError("Unexpected regional Dex switch")
        # Before the page subtitle, list, detail and search name the same region.
        for page in ("detail", "search"):
            if header(page, 25) != header("list", 25):
                raise RuntimeError(f"Unexpected region heading on {page}")
        print("Pokédex captures", output)


if __name__ == "__main__":
    main()
