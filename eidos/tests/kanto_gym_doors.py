"""Walk past locked Gym doors, try Up, then press A. Use private demo saves."""
import argparse
from pathlib import Path
import subprocess
import tempfile

from kanto_window import prepare, window


def check(args, city, x, z, gym, unlock):
    with tempfile.TemporaryDirectory() as tmp:
        work = Path(tmp)
        mod = prepare(args, work)
        with (mod / 'main.lua').open('a', encoding='utf-8') as lua:
            lua.write(f"""
local G, state = Mod.Game, Q.data
local attempted
local stage, unlocked = 0, {str(bool(unlock)).lower()}
Mod.OnFrame(function(t)
    if stage == 0 and G.FieldReady() and not Q.active() then
        state.metChen, state.starterChoice1g, state.blueBattleCompleted = true, 1, true
        state.chenParcel = "delivered"
        assert(G.Warp(428, 46, 270, 1))
        stage = 1
    elseif stage == 1 and G.Zone() == 428 and G.FieldReady() and not Q.active() then
        {unlock}
        assert(G.Warp({city}, {x-1}, {z}, 3))
        stage = 2
    elseif stage == 2 and G.Zone() == {city} and G.FieldReady() then
        if G.GetPlayer().position.x == {x-1} then G.HoldDirections(3) return end
        local p = G.GetPlayer().position
        assert(G.Zone() == {city} and p.x == {x} and p.z == {z} and not Q.active())
        stage, attempted = 3, t
    elseif stage == 3 then
        -- Exercise a sustained attempt to cross the locked tile.
        if not unlocked then assert(G.Zone() == {city} and not Q.active()) end
        if t - attempted <= 30 then G.HoldDirections(0) return end
        stage = 4
        print("test:attempted")
    elseif stage == 4 and ((unlocked and G.Zone() == {gym} and G.FieldReady())
                          or (not unlocked and Q.active())) then
        stage = 5
        if unlocked then
            assert(G.Zone() == {gym}, "unexpected zone " .. G.Zone())
        else
            local p = G.GetPlayer().position
            assert(G.Zone() == {city} and p.x == {x} and p.z == {z})
            assert(Q.active() == "tile:{city}:{x}:{z-1}")
        end
        print("test:gym-door-ok")
    end
end)
""")
        steps = "await attempted\n" + ("" if unlock else "key A\n") + "await gym-door-ok\nquit"
        cmd, env = window(args, work, steps=steps)
        result = subprocess.run(cmd, cwd=work, env=env, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, text=True, errors='replace', timeout=180)
        if result.returncode or 'Lua error' in result.stdout or 'gym-door-ok' not in result.stdout:
            raise RuntimeError(f'{city} ({unlock or "locked"})\n{result.stdout[-3000:]}')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    for city, x, z, gym, setup in [(434, 56, 169, 438, 'for i = 0, 6 do assert(G.BadgeSet(i) == 0) end'),
                                   (726, 55, 395, 739, 'assert(G.GetInventory():Add(661))')]:
        for unlock in ('', setup):
            check(args, city, x, z, gym, unlock)
    print('Kanto Gym doors OK')
