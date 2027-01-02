"""Check the one-screen Trainer Card on a private copy of the demo save.

Run once normally and once with --second-region. Only the test mod registers
Unova. Compare the badge case before and after each shoulder button press.
"""
import argparse
from pathlib import Path
import subprocess
import tempfile

from kanto_window import prepare, window

SETUP = """
local registry = require("mods.regions.registry")
local G, state = Mod.Game, Q.data
local region = require("campaign.region")
local stage = 0
Mod.On("menu.open", function() if stage == 2 then stage = 3 end end)
Mod.OnFrame(function(t)
    if not G.FieldReady() or Q.active() then return end
    if stage == 0 then
        state.metChen, state.starterChoice1g, state.blueBattleCompleted = true, 1, true
        state.chenParcel = "delivered"
        NATIVE_BADGES
        assert(G.GivePokemon(18,43))
        assert(G.Warp(428,46,270,1))
        stage = 1
    elseif stage == 1 and G.Zone() == 428 then
        for i = 0, LAST do assert(G.BadgeSet(i) == 0 and G.BadgeHas(i) == 1) end
        SECOND
        assert(state.kantoBadges == (1 << (LAST+1))-1)
        stage = 2
        print("test:card-ready")
    elseif stage == 3 then
        assert(registry.GetRegion() == "kanto")
        for i = 0, 7 do assert(G.BadgeHas(i) == (i <= LAST and 1 or 0)) end
        stage = 4
        print("test:card-closed-ok")
    end
end)
"""


def case_pixels(frame):
    # Exclude the clock, world and labels. Normalize the 16:9 window first.
    return subprocess.check_output([
        'ffmpeg', '-v', 'error', '-i', frame, '-vf', 'scale=640:360,crop=336:60:152:220',
        '-pix_fmt', 'rgb24', '-f', 'rawvideo', '-',
    ])


def check_portraits(pixels, earned):
    # Each portrait fills a 30px square above the badge. A missing portrait
    # leaves only the dark backing or an almost uniform empty badge slot.
    for slot in range(8):
        center = 23 + slot * 41
        offsets = (3*(336*y+x) for y in range(9, 29) for x in range(center-10, center+10))
        colors = [pixels[i:i+3] for i in offsets]
        reds = [rgb[0] for rgb in colors]
        assert max(reds) - min(reds) > 40, f'Missing leader in slot {slot+1}'
        # The native renderer dims unearned leaders to grayscale.
        saturated = sum(max(rgb) - min(rgb) > 40 for rgb in colors)
        assert (saturated >= 8) == bool(earned & (1 << slot)), (slot, saturated, earned)


def record(path, frames):
    with subprocess.Popen([
        'ffmpeg', '-v', 'error', '-y', '-f', 'image2pipe', '-framerate', '30',
        '-vcodec', 'bmp', '-i', '-', '-vf', 'scale=1536:864:flags=lanczos',
        '-c:v', 'libx264', '-preset', 'veryfast', '-crf', '15', '-pix_fmt', 'yuv420p',
        '-movflags', '+faststart', path,
    ], stdin=subprocess.PIPE) as encoder:
        for frame in frames:
            encoder.stdin.write(frame.read_bytes())
    if encoder.returncode:
        raise RuntimeError("Trainer Card encoding failed")
    subprocess.run(['ffmpeg', '-v', 'error', '-xerror', '-i', path, '-f', 'null', '-'], check=True)


def run(args, work):
    multi = args.second_region
    mod = prepare(args, work)
    second = 'assert(registry.SetRegions({region,{id="base",name="Unova",native=true,zones={389}}},state))'
    with (mod/'main.lua').open('a', encoding='utf-8') as lua:
        # Award a few native badges on the disposable save before entering Kanto.
        native = 'for _, i in ipairs({0,3,7}) do assert(G.BadgeSet(i)==0) end'
        lua.write(SETUP.replace('LAST', '7' if multi else '4')
                  .replace('NATIVE_BADGES', native if multi else '')
                  .replace('SECOND', second if multi else 'assert(registry.SetRegions({region},state))'))

    checks = ["before", "after"] + (["back"] if multi else [])
    steps = "await card-ready\n"
    if args.video:
        steps += "rec video 6000\n"
    steps += """key X
wait ready_field-menu 1
key DOWN
key A
wait ready_card 1
shot before
key R
wait ready_card 1
shot after
"""
    if multi:
        steps += "key L\nwait ready_card 1\nshot back\n"
    steps += "key B\nwait ready_field-menu 1\nkey B\nwait field 1\nawait card-closed-ok\nquit"
    cmd, env = window(args, work, record=bool(args.video), steps=steps)
    cmd.extend(['--screenshot-dir', work])
    result = subprocess.run(cmd, cwd=work, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            env=env,
                            text=True, errors='replace', timeout=420)
    if result.returncode or 'Lua error' in result.stdout or 'card-closed-ok' not in result.stdout:
        raise RuntimeError(result.stdout[-3000:])

    def frame(t):
        return work / f'{t}.bmp'

    before, after, *back = [case_pixels(frame(t)) for t in checks]
    check_portraits(before, 0xff if multi else 0x1f)
    check_portraits(after, 0x89 if multi else 0x1f)
    assert (before != after) == multi, 'R selected the wrong badge case'
    if multi:
        assert before == back[0], 'L did not restore Kanto'
    if args.video:
        args.video.parent.mkdir(parents=True, exist_ok=True)
        record(args.video, sorted(work.glob("video_*.bmp"))[::2])
    print('kanto-card-round-trip-ok' if multi else 'kanto-card-locked-ok')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ('game', 'save', 'data'):
        parser.add_argument('--' + name, type=Path, required=True)
    parser.add_argument('--second-region', action='store_true')
    parser.add_argument('--video', type=Path)
    with tempfile.TemporaryDirectory() as tmp:
        run(parser.parse_args(), Path(tmp))
