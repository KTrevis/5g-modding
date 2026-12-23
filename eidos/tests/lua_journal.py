"""Exercise the actual one-screen field menu on a disposable demo save."""
import argparse
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile

from lua_fixtures import kanto_mods

ROOT = Path(__file__).resolve().parents[2]

STEPS = """mash field A 35
wait field 10
frames 225
log opening
shot field
key X
wait field-menu 40
shot menu
key DOWN
frames 8
key DOWN
frames 8
shot selected
key A
frames 14
shot journal
key DOWN
frames 8
shot current
key RIGHT
frames 8
shot completed
key DOWN
frames 14
shot archive
cclick -90 107
frames 8
shot return
key B
wait field-menu 15
shot back
key Y
frames 12
shot shortcut
key B
frames 12
key X
wait field 20
quit
"""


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


def selection_y(shot):
    """Locate the Kosmos selection fill in a bottom-up 24-bit BMP."""
    bmp = shot.read_bytes()
    offset, _, width, height = struct.unpack_from("<IIii", bmp, 10)
    stride = (width * 3 + 3) & ~3
    navy = bytes.fromhex("4a2908")
    for row in range(height):
        start = offset + (height - 1 - row) * stride
        if bmp.count(navy, start, start + stride) > width // 10:
            return row
    return -1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("game", "save", "data", "output"):
        parser.add_argument("--" + name, type=Path, required=True)
    parser.add_argument("--state", choices=("mixed", "new", "finished", "pokedex", "regions"), default="mixed")
    args = parser.parse_args()
    dex = args.state in ("pokedex", "regions")
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="eidos-journal-") as directory:
        root = Path(directory)
        profile = root / "profile"
        (profile / "saves").mkdir(parents=True)
        shutil.copyfile(args.save, profile / "saves/pokeblack.sav")
        (profile / "settings.ini").write_text("[layout]\nui_theme = kosmos\n")
        mod = root / "kanto"
        shutil.copytree(ROOT / "mods/kanto", mod)
        with (mod / "main.lua").open("a") as entry:
            setup = {
                "new": "",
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
                "mixed": "Q.data.metChen, Q.data.blueBattleCompleted = true, true",
                "finished": "Q.data.metChen, Q.data.blueBattleCompleted, Q.data.chenParcel = true, true, 'delivered'",
            }[args.state]
            entry.write(f"""
Q.onReady(function()
    print("journal-ready")
    {setup}
end)
Mod.On("menu.open", function()
    assert(#Q.journal() == {2 if args.state == "new" else 4})
    print("journal-menu-ok")
end)
""")
        script = root / "steps.txt"
        script.write_text(DEX_STEPS if dex else STEPS)
        cmd = [args.game.resolve(), "--profile-dir", profile, "--data-root", args.data.resolve(),
               "--mod", f"{kanto_mods(mod)};{ROOT / 'mods/ui-kit'};{ROOT / 'mods/quest-journal'}", "--volume", "0", "--window", "--windowed", "--layout", "one",
               "--frames", "3200", "--screenshot-dir", root]
        env = dict(os.environ, EIDOS_WINDOW_HIDDEN="1", SDL_MAC_BACKGROUND_APP="1", EIDOS_UI_SCREEN_LOG="1", EIDOS_UI_SCRIPT=str(script), EIDOS_FAST_FORWARD="1")
        env.pop("EIDOS_DEBUG_WARP", None)
        with (output / "game.log").open("wb") as stream:
            result = subprocess.run(cmd, env=env, cwd=root, stdout=stream, stderr=subprocess.STDOUT, timeout=100)
        trace = (output / "game.log").read_text(errors="replace")
        shots = list(root.glob("*.bmp"))
        for shot in shots:
            shutil.copyfile(shot, output / shot.name)
        if (result.returncode or "Lua error |" in trace or "journal-menu-ok" not in trace
                or "the test script ended" not in trace):
            raise RuntimeError(trace[-2000:])
        if dex:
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
            return
        if len(shots) != 10:
            raise RuntimeError(trace[-2000:])
        positions = {p.stem: selection_y(p) for p in shots}
        first = positions["journal"]
        if ((first < 0) != (args.state == "finished")
                or (positions["completed"] < 0) != (args.state == "new")
                or positions["back"] >= 0 or positions["shortcut"] != first
                or positions["return"] != first):
            raise RuntimeError(f"Incorrect tab selection: {positions}")
        if args.state == "mixed" and (positions["current"] != first
                or positions["archive"] <= positions["completed"]):
            raise RuntimeError(f"Unexpected quest grouping: {positions}")
        print("Journal captures", output)


if __name__ == "__main__":
    main()
