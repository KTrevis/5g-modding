"""Check the presented field frames at normal speed with the zone 391 demo save."""
import os
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile

from kanto_window import ROOT
from lua_fixtures import kanto_mods


WALK = """
local warped = false
Mod.OnFrame(function(t)
    local G = Mod.Game
    if not warped and G.FieldReady() and not Q.active() then
        warped = true
        Q.data.metChen, Q.data.starterChoice1g, Q.data.blueBattleCompleted = true, 1, true
        assert(G.Warp(428, 46, 270, 1))
    elseif warped and G.Zone() == 428 and G.FieldReady() then
        local p = assert(G.GetPlayer().position)
        assert(p.z == 270)
        if warped == true then
            assert(p.x == 46)
            print("test:camera-position-ok-start")
            warped = "walking"
        elseif warped == "walking" and p.x >= 49 then
            assert(p.x == 49)
            print("test:camera-position-ok-end")
            warped = "done"
        end
    end
end)
"""


def scenery(path):
    # Sample the left side of the window, away from the player and HUD.
    bmp = path.read_bytes()
    offset, _, width, height, _, bits = struct.unpack_from('<IIiiHH', bmp, 10)
    pixel = bits // 8
    stride = (width * pixel + 3) & ~3
    return b''.join(bmp[row + width//6 * pixel:row + width//3 * pixel]
                    for row in range(offset + height//3 * stride,
                                     offset + height*3//4 * stride, 4 * stride))


def main():
    with tempfile.TemporaryDirectory(prefix='kanto-camera-') as name:
        work = Path(name)
        mod = work / 'kanto'
        shutil.copytree(ROOT / 'mods/kanto', mod)
        with (mod / 'main.lua').open('a', encoding='utf-8') as entry:
            entry.write(WALK)
        # Skip the initial turn. Capture consecutive frames during the walk.
        frames = range(12, 41)
        script = work / "steps"
        script.write_text("mash field A 35\nawait camera-position-ok-start\n"
                          "rec walk 41\nkey RIGHT 68\nawait camera-position-ok-end\nquit\n")
        env = dict(os.environ, EIDOS_UI_SCRIPT=str(script))
        env.pop('EIDOS_FAST_FORWARD', None)
        run = subprocess.run([
            './scripts/game/play-test', '--mods', kanto_mods(mod), '--resolution', '1', '--screenshot-dir', work,
        ], cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, errors='replace', timeout=420)
        if run.returncode or 'Lua error' in run.stdout or run.stdout.count('camera-position-ok') != 2:
            raise RuntimeError(run.stdout[-3000:])
        previous = None
        repeated = []
        for t in frames:
            current = scenery(work / f'walk_{t:04d}.bmp')
            if current == previous:
                repeated.append(t)
            previous = current
        if repeated:
            raise AssertionError(f'Repeated field frames during movement: {repeated}')
        print(f'Camera moved on all {len(frames) - 1} frame transitions')


if __name__ == '__main__':
    main()
