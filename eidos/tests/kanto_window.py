"""One-window Kanto fixtures. Always run against a private profile."""
from pathlib import Path
import shutil

from lua_fixtures import game_env, kanto_mods

ROOT = Path(__file__).resolve().parents[2]


def prepare(args, work):
    profile = work / 'profile'
    (profile / 'saves').mkdir(parents=True)
    shutil.copyfile(args.save, profile / 'saves/pokeblack.sav')
    mod = work / 'kanto'
    shutil.copytree(ROOT / 'mods/kanto', mod)
    return mod


def window(args, work, frames, *, record=False):
    script = work / 'ui.txt'
    script.write_text(f'frames {frames + 600}\n')
    env = game_env(EIDOS_UI_THEME='bw', EIDOS_UI_SCRIPT=str(script))
    env.pop('EIDOS_DEBUG_WARP', None)
    if record:
        env.pop('EIDOS_FAST_FORWARD', None)
    else:
        env['EIDOS_FAST_FORWARD'] = 'max'
    cmd = [args.game.resolve(), '--profile-dir', work / 'profile', '--data-root', args.data.resolve(),
           '--mod', kanto_mods(work / 'kanto'), '--frames', str(frames), '--volume', '0',
           '--window', '--windowed', '--layout', 'one', '--resolution', '1']
    return cmd, env
