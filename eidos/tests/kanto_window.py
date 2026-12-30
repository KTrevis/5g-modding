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


def window(args, work, *, record=False, steps="play"):
    script = work / 'ui.txt'
    script.write_text('mash field A 35\n' + steps + '\n')
    env = game_env(EIDOS_UI_THEME='bw', EIDOS_UI_SCRIPT=str(script))
    env.pop('EIDOS_DEBUG_WARP', None)
    if record:
        env.pop('EIDOS_FAST_FORWARD', None)
    else:
        env['EIDOS_FAST_FORWARD'] = 'max'
    cmd = [args.game.resolve(), '--profile-dir', work / 'profile', '--data-root', args.data.resolve(),
           '--mod', kanto_mods(work / 'kanto'), '--volume', '0',
           '--window', '--windowed', '--layout', 'one', '--resolution', '1']
    return cmd, env


def fly_steps(button, x, y, *, confirm=False):
    """Select Fly, change region and confirm the selected town."""
    extra = "key A\nwait ready_field-menu 1\n" if confirm else ""
    return f"""wait ready_field 1
key X
wait ready_field-menu 1
{extra}key A
wait ready_party_pick 1
key A
wait ready_party_menu 1
key DOWN
key A
wait ready_townmap 1
key {button}
wait ready_townmap 1
tap {x} {y} 4
wait town_selected 1
tap {x} {y} 4
"""
