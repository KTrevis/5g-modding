"""Desktop integration test for grid warps, facing and native collision on the zone 391 demo."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import game_env, kanto_mods, make_mod

ROOT = Path(__file__).resolve().parents[2]

SCENARIO = """
local G = Mod.Game
local function at(zone, x, z, dir)
    local pos = G.GetPlayer().position
    assert(G.FieldReady() and G.Zone() == zone and pos, "expected idle field in "..zone)
    assert(pos.x == x and pos.z == z, "unexpected position "..pos.x..","..pos.z)
    if dir then assert(G.GetPlayerFacing() == dir, "unexpected facing") end
end
local phase, held = "start", 0
local function press(dir)
    G.HoldDirections(dir)
    held = held + 1
end
Mod.OnFrame(function()
    if not G.FieldReady() then return end
    local pos = G.GetPlayer().position
    if not pos then return end
    if phase == "start" then
        phase = "grid"
        at(391, 5, 5)
        for _,id in ipairs({427, 65534}) do
            local ok, reason = G.Warp(id, 4, 5, 2)
            assert(not ok and reason == "destination")
        end
        local ok, reason = G.Warp(391, 32, 0, 1)
        assert(not ok and reason == "destination")
        assert(G.Warp(391, 2, 5, 2, 0))
        assert(not G.Warp(391, 4, 5, 2))
    elseif phase == "grid" and pos.x == 2 then
        phase = "blocked"
        at(391, 2, 5, 2)
        print("warp-grid-ok")
    elseif phase == "blocked" or phase == "default" then
        -- Exercise exactly ten LEFT inputs against each blocked tile.
        if held < 10 then press(2); return end
        held = 0
        if G.GetPlayerFacing() ~= 2 then return end
        if phase == "default" then
            at(391, 2, 5, 2)
            print("warp-collision-ok")
            assert(G.Warp(393, 4, 5, 3))
            phase = "zone"
            return
        end
        phase = "open"
        -- (1,5) has a native blocked flag. The first LEFT must fail.
        at(391, 2, 5, 2)
        assert(G.SetTileCollision(1, 5, "open"))
    elseif phase == "open" then
        if pos.x == 2 then press(2); return end
        at(391, 1, 5, 2)
        phase = "return"
    elseif phase == "return" then
        if pos.x == 1 then press(3); return end
        at(391, 2, 5, 3)
        assert(G.SetTileCollision(1, 5, "default"))
        phase, held = "default", 0
    elseif phase == "zone" and G.Zone() == 393 then
        phase = "kanto"
        at(393, 4, 5, 3)
        print("warp-zone-ok")
        assert(G.Warp(473, 32, 52, 2))
    elseif phase == "kanto" and G.Zone() == 473 then
        phase = "done"
        at(473, 32, 52, 2)
        print("test:warp-kanto-ok")
    end
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='eidos-warp-') as folder:
        root = Path(folder)
        profile = root / 'profile'
        (profile / 'saves').mkdir(parents=True)
        shutil.copyfile(args.save, profile / 'saves/pokeblack.sav')
        (profile / 'settings.ini').write_text('[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n')
        mod = make_mod(root, source=SCENARIO)
        kanto = root / 'kanto'
        shutil.copytree(ROOT / 'mods/kanto', kanto)
        cmd = [args.game.resolve(), '--profile-dir', profile, '--data-root', args.data.resolve(),
               '--window', '--windowed', '--layout', 'one',
               '--mod', f'{mod};{kanto_mods(kanto)}', '--volume', '0']
        script = root / 'steps'
        script.write_text("mash field A 35\nawait warp-kanto-ok\nquit\n")
        env = game_env(EIDOS_UI_SCRIPT=str(script))
        env.pop('EIDOS_DEBUG_WARP', None)
        run = subprocess.run(cmd, env=env, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             text=True, errors='replace', timeout=120)
        markers = ['warp-grid-ok', 'warp-collision-ok', 'warp-zone-ok', 'warp-kanto-ok']
        if run.returncode or 'Lua error |' in run.stdout or any(run.stdout.count(m) != 1 for m in markers):
            raise RuntimeError(run.stdout[-3000:])
        print(*markers)


if __name__ == '__main__':
    main()
