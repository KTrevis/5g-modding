"""Play the standalone Kanto triple with A and check who chose each action."""
import os
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parents[2]
cmd = ['./scripts/game/play-trio', '--window', '--layout', 'one', '--frames', '11500']
for frame in range(542, 11500, 18):
    cmd.extend(['--press', f'A@{frame}:3'])
result = subprocess.run(cmd, cwd=root, env=dict(os.environ, EIDOS_WINDOW_HIDDEN='1',
                        EIDOS_FAST_FORWARD='max'), stdout=subprocess.PIPE,
                        stderr=subprocess.STDOUT, text=True, errors='replace', timeout=420)
log = result.stdout
if result.returncode or 'battle only: the battle is over' not in log or 'Lua error' in log:
    raise RuntimeError(log[-2000:])
choices = re.findall(r'trio: (\w+) slot=(\d+) species=(\d+) move=(\d+) target=(\d+)', log)
assert [c[:3] for c in choices[:3]] == [
    ('Red', '0', '3'), ('player', '1', '6'), ('Blue', '2', '9')
], choices
for owner, slot, species, move, target in choices:
    assert owner == {'3': 'Red', '6': 'player', '9': 'Blue'}[species]
    if owner == 'player':
        assert move == '0', (owner, move)
    else:
        assert int(move) > 0 and target in ('1', '3', '5'), (owner, move, target)
print('Triple completed with Red and Blue under trainer AI.')
