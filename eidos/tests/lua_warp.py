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
Mod.OnFrame(function(t)
    if t == 900 then
        at(391, 5, 5)
        for _,id in ipairs({427, 65534}) do
            local ok, reason = G.Warp(id, 4, 5, 2)
            assert(not ok and reason == "destination")
        end
        local ok, reason = G.Warp(391, 32, 0, 1)
        assert(not ok and reason == "destination")
        assert(G.Warp(391, 2, 5, 2, 0))
        assert(not G.Warp(391, 4, 5, 2))
    elseif t == 1200 then
        at(391, 2, 5, 2)
        print("warp-grid-ok")
    elseif t == 1350 then
        -- (1,5) has a native blocked flag. The first LEFT must fail.
        at(391, 2, 5, 2)
        assert(G.SetTileCollision(1, 5, "open"))
    elseif t == 1500 then
        at(391, 1, 5, 2)
    elseif t == 1650 then
        at(391, 2, 5, 3)
        assert(G.SetTileCollision(1, 5, "default"))
    elseif t == 1800 then
        at(391, 2, 5, 2)
        print("warp-collision-ok")
        assert(G.Warp(393, 4, 5, 3))
    elseif t == 2120 then
        at(393, 4, 5, 3)
        print("warp-zone-ok")
        assert(G.Warp(473, 32, 52, 2))
    elseif t == 2440 then
        at(473, 32, 52, 2)
        print("warp-kanto-ok")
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
               '--mod', f'{mod};{kanto_mods(kanto)}', '--volume', '0', '--frames', '2470']
        for frame in range(40, 531, 35):
            cmd.extend(['--press', f'A@{frame}:4'])
        for key in ('LEFT@1250:10', 'LEFT@1400:10', 'RIGHT@1550:10', 'LEFT@1700:10'):
            cmd.extend(['--press', key])
        env = game_env()
        env.pop('EIDOS_DEBUG_WARP', None)
        run = subprocess.run(cmd, env=env, cwd=root, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                             text=True, errors='replace', timeout=120)
        markers = ['warp-grid-ok', 'warp-collision-ok', 'warp-zone-ok', 'warp-kanto-ok']
        if run.returncode or 'Lua error |' in run.stdout or any(run.stdout.count(m) != 1 for m in markers):
            raise RuntimeError(run.stdout[-3000:])
        print(*markers)


if __name__ == '__main__':
    main()
