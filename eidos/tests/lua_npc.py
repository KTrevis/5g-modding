"""Opt-in field test using a private copy of the zone 391 demo save."""
import argparse
from pathlib import Path
import shutil
import subprocess
import tempfile

from lua_fixtures import ACTORS, game_env, make_mod


SCENARIO = """
local G, M = Mod.Game, Patrol.Move
local a, b, guide, phase
local moves, sequences, walks = 0, 0, 0
Mod.OnFrame(function(t)
    if not phase then
        if not G.FieldReady() or G.Zone() ~= 391 or #Patrol.ListNPCs() == 0 then return end
        a = assert(Patrol.SpawnNPC{id='iris', zone=391, sprite=4, x=3, z=4})
        b = assert(Patrol.SpawnNPC{id='leo', zone=391, sprite=1, x=5, z=4})
        guide = assert(Patrol.ControlNPC('guide', 0))
        assert(guide:Face(3) and guide:Inspect().dir == 3)
        assert(guide:Run(3, 1))
        local ok, why = a:Teleport(0, 0)
        assert(not ok and why == 'blocked')
        a:On('movement.done', function(_, result) assert(result == 'blocked'); moves = moves + 1 end)
        a:On('sequence.done', function(_, result) assert(result == 'blocked'); sequences = sequences + 1 end)
        b:On('sequence.done', function(_, result) assert(result == 'done'); walks = walks + 1 end)
        assert(a:Run(3, 3) and b:Play(M.sequence{M.right(1)}) and b:Pause())
        phase = "blocked"
    elseif phase == "blocked" and moves == 1 and sequences == 1 and not guide:Inspect().moving then
        phase = "resumed"
        assert(a:Inspect().x == 4 and b:Inspect().x == 5 and b:Resume())
        assert(guide:Inspect().x == 7 and guide:Stop())
        guide = assert(Patrol.ControlNPC('guide', 0))
    elseif phase == "resumed" and walks == 1 then
        phase = "returning"
        assert(b:Inspect().x == 6 and walks == 1)
        assert(b:Play(M.sequence{M.left(1)}))
    elseif phase == "returning" and b:Inspect().moving then
        phase = "restored"
        assert(b:Inspect().moving and b:Stop() and not b:IsValid())
        b = assert(Patrol.SpawnNPC{id='leo', zone=391, sprite=1, x=6, z=4})
    elseif phase == "restored" and G.FieldReady() then
        phase = "warp"
        assert(moves == 1 and sequences == 1 and walks == 1 and b:Inspect().x == 6)
        assert(Mod.Storage.Store(assert(a:Snapshot())))
        assert(a:Stop() and not a:IsValid())
        a = assert(Patrol.RestoreNPC(assert(Mod.Storage.Load())))
        assert(a:Inspect().x == 4 and #Patrol.ListNPCs() == 5)
        print('npc-field-ok')
        assert(G.Warp(390, 5, 5, 1))
    elseif phase == "warp" and G.Zone() == 390 and G.FieldReady() then
        phase = "done"
        assert(walks == 1 and moves == 1 and sequences == 1)
        assert(G.Zone() == 390 and not a:IsValid() and not b:IsValid() and not guide:IsValid())
        for _, row in ipairs(Patrol.ListNPCs()) do assert(row.kind == 'native') end
        print('test:npc-zone-ok')
    end
end)
"""

PATROL = """
local G, M = Mod.Game, Patrol.Move
local iris, leo, blockedAt
G.OnZoneEnter(391, function(zone)
    iris = assert(Patrol.SpawnNPC{id='iris', zone=zone, sprite=4, x=3, z=4})
    leo = assert(Patrol.SpawnNPC{id='leo', zone=zone, sprite=1, x=5, z=4})
    iris:On('sequence.done', function() error('loop stopped') end)
    iris:On('movement.done', function(actor, result, step)
        assert(result == 'done' and blockedAt)
        if step == 1 then
            assert(actor:Inspect().x == 5)
        else
            assert(actor:Inspect().x == 3 and actor:Stop())
            print('test:npc-retry-ok')
        end
    end)
    assert(iris:Play(M.loop{M.right(2), M.left(2)}))
end)
Mod.OnFrame(function(t)
    if not iris then return end
    local state = iris:Inspect()
    if not state or state.step ~= 1 or state.completed ~= 1 then return end
    blockedAt = blockedAt or t
    if t == blockedAt + 20 then assert(leo:Stop()) end
end)
"""

RESTORE = """
local G = Mod.Game
G.OnZoneEnter(391, function(zone)
    assert(zone == 391)
    local restored = assert(Patrol.RestoreNPC(assert(Mod.Storage.Load())))
    local state = restored:Inspect()
    assert(state.id == 'iris' and state.x == 4 and state.z == 4 and state.dir == 3)
    assert(#Patrol.ListNPCs() == 4 and restored:Stop() and #Patrol.ListNPCs() == 3)
    print('test:npc-restore-ok')
end)
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    args = parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='eidos-npc-') as folder:
        root = Path(folder)
        profile = root / 'profile'
        (profile / 'saves').mkdir(parents=True)
        shutil.copyfile(args.save, profile / 'saves/pokeblack.sav')
        (profile / 'settings.ini').write_text('[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n')
        mod = make_mod(root, dependencies=["actors"])
        cmd = [args.game.resolve(), '--profile-dir', profile, '--data-root', args.data.resolve(),
               '--window', '--windowed', '--layout', 'one', '--mod', f'{ACTORS};{mod}', '--volume', '0']
        for source, markers in (
            (SCENARIO, ['npc-field-ok', 'npc-zone-ok']),
            (RESTORE, ['npc-restore-ok']),
            (PATROL, ['npc-retry-ok']),
        ):
            (mod / 'main.lua').write_text('local Patrol = require("mods.actors.patrol")\n' + source)
            script = root / "steps"
            script.write_text(f"mash field A 35\nawait {markers[-1]}\nquit\n")
            env = game_env(EIDOS_UI_SCRIPT=str(script))
            env.pop('EIDOS_DEBUG_WARP', None)
            run = subprocess.run(cmd, env=env, cwd=root, stdout=subprocess.PIPE,
                                 stderr=subprocess.STDOUT, text=True, errors='replace', timeout=90)
            if run.returncode or 'Lua error |' in run.stdout or any(run.stdout.count(m) != 1 for m in markers):
                raise RuntimeError(run.stdout[-3000:])
            print(*markers)


if __name__ == '__main__':
    main()
