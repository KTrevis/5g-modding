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
    if not warped and t >= 780 and G.FieldReady() then
        warped = true
        Q.data.metChen, Q.data.starterChoice1g, Q.data.blueBattleCompleted = true, 1, true
        assert(G.Warp(428, 46, 270, 1))
    elseif t == 2100 or t == 2160 then
        local p = G.GetPlayer().position
        assert(G.Zone() == 428 and p.z == 270)
        assert(p.x == (t == 2100 and 46 or 49))
        print("camera-position-ok", t)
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
        frames = range(2112, 2141)
        env = os.environ.copy()
        env.pop('EIDOS_FAST_FORWARD', None)
        run = subprocess.run([
            './play-test', '--mods', kanto_mods(mod), '--resolution', '1', '--press', 'RIGHT@2100:68',
            '--frames', '2170', '--screenshot-dir', work, '--screenshot', ','.join(map(str, frames)),
        ], cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, errors='replace', timeout=420)
        if run.returncode or 'Lua error' in run.stdout or run.stdout.count('camera-position-ok') != 2:
            raise RuntimeError(run.stdout[-3000:])
        previous = None
        repeated = []
        for t in frames:
            current = scenery(work / f'eidos_boot_frame{t}_window.bmp')
            if current == previous:
                repeated.append(t)
            previous = current
        if repeated:
            raise AssertionError(f'Repeated field frames during movement: {repeated}')
        print(f'Camera moved on all {len(frames) - 1} frame transitions')


if __name__ == '__main__':
    main()
