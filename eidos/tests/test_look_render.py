#!/usr/bin/env -S uv run --script
# /// script
# dependencies = ["pillow"]
# ///
"""Run with uv run eidos/tests/test_look_render.py on a desktop with Kanto assets."""
import json
import os
from pathlib import Path
import runpy
import signal
import subprocess
import tempfile

from PIL import Image, ImageChops, ImageStat

from lua_fixtures import game_env, make_mod

ROOT = Path(__file__).resolve().parents[2]
CTL = ROOT / "scripts/game/eidosctl"
ZONES = (473, 442, 430, 524, 433)  # City, forest, house, piers, Oak's lab


def mean_rgb(image, box):
    scale = image.width / 2048
    rect = tuple(round(v * scale) for v in box)
    return ImageStat.Stat(image.crop(rect).convert("RGB")).mean


def check_chooser(directory):
    """The first launch previews use the game renderer without entering a fight."""
    profile = directory / "profile"
    profile.mkdir()
    ini = profile / "settings.ini"
    ini.write_text("[display]\nvsync = off\nshadows = sharp\nlook = hd-2d\n[extras]\nbattle_models = 2\n")
    # A full campaign can preselect the interface style and skip this page.
    probe = make_mod(directory, "lighting-test", 'print("test:lighting")')
    script = directory / "chooser.txt"
    script.write_text("""mash title_menu A 23
key A
wait ready_lighting_field 1
shot beach
wait ready_lighting_glow 1
shot on
key Y
wait ready_lighting_glow 1
shot off
key Y
wait ready_lighting_battle 1
shot sprites
key RIGHT
key A
quit
""")
    env = game_env(DATA=str(Path(os.environ.get("DATA", ROOT / "extract/black/raw")).resolve()),
                   EIDOS_UI_SCRIPT=str(script), EIDOS_FRAME_RATE="60", EIDOS_NOWAIT="1",
                   EIDOS_WINDOW_SIZE="1024x576", EIDOS_RTC="2026-06-15 12:00:00",
                   EIDOS_ACCESS_TRACE="1", EIDOS_ACCESS_SILENT="1", EIDOS_NO_AUDIO="1")
    for key in ("EIDOS_SUN", "EIDOS_LOOK", "EIDOS_TEST_SPOT", "EIDOS_UI_THEME", "EIDOS_FAST_FORWARD"):
        env.pop(key, None)
    command = [ROOT / "scripts/game/play-test", "--mods", probe, "--profile-dir", profile,
               "--screenshot-dir", directory, "--resolution", "auto", "--speech", "on"]
    with subprocess.Popen(command, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, start_new_session=True, text=True, errors="replace") as proc:
        try:
            log, _ = proc.communicate(timeout=90)
        except subprocess.TimeoutExpired:
            os.killpg(proc.pid, signal.SIGTERM)
            log, _ = proc.communicate()
            raise TimeoutError(f"Expected the lighting previews and selection, observed {log[-1200:]}")
    assert proc.returncode == 0 and "GL shader:" not in log, log[-1600:]
    assert "HD-2D, 2 of 2" in log and "Original, 1 of 2" in log, log[-1600:]
    assert "look = original" in ini.read_text(), ini.read_text()[:600]
    with Image.open(directory / "beach.bmp") as image:
        original = mean_rgb(image, (416, 458, 540, 512))
        hd = mean_rgb(image, (1408, 458, 1532, 512))
        assert 90 < min(hd) and max(hd) < 251, f"Expected textured HD-2D sand, observed {hd}"
        assert sum(original) - sum(hd) > 10, f"Expected different lighting, observed {original} and {hd}"
    with Image.open(directory / "sprites.bmp") as image:
        # Compare each ground shadow with grass next to it on the first pair of cards.
        for mode, dx in (("Original", -992), ("HD-2D", 0)):
            for x, y, w, h, ground in ((1465, 570, 39, 20, 666), (1705, 386, 21, 6, 402)):
                shadow = mean_rgb(image, (dx + x, y, dx + x + w, y + h))[1]
                grass = mean_rgb(image, (dx + x, ground, dx + x + w, ground + h))[1]
                assert grass - shadow > 36, f"{mode} expected shadow at {x + dx},{y}, got {shadow} vs {grass}"
    with Image.open(directory / "on.bmp") as on, Image.open(directory / "off.bmp") as off:
        # Litwick's flame keeps its violet hue and casts blue light on the wax.
        for box, channel in (((226, 889, 243, 909), 0), ((242, 942, 297, 1004), 2)):
            lit, dim = mean_rgb(on, box), mean_rgb(off, box)
            assert lit[channel] > dim[channel] + 6, f"Expected Glow at {box}, got {lit} vs {dim}"
    print("Lighting chooser, sprite shadows and Glow passed", flush=True)


def check_lab(image, enabled, hour):
    # The camera is centred on the starter choice tile. Sample the two
    # orange lids and the left edge of the frame, away from the glass.
    label = f"Lab at {hour}:00, HD-2D={enabled}"
    for x in (854, 954):
        r, g, b = mean_rgb(image, (x, 297, x + 36, 326))
        assert r > 150 and r > g + 55 and g > b + 15, (
            f"{label} expected an orange Pokédex at x={x}, got RGB {r:.0f} {g:.0f} {b:.0f}")
    if enabled:
        trim = mean_rgb(image, (1067, 170, 1077, 216))
        assert min(trim) > 65, f"{label} expected a visible metal frame, got RGB {trim}"


def capture(directory, enabled, hour, *, spot=False, sun=None):
    # Use the same setting as the title and Display pages. A legacy script
    # requesting Sharp must not add another shadow pass to either mode.
    script = directory / "lighting.txt"
    script.write_text(f"option shadows 1\noption look {int(enabled)}\nmash field A 35\nplay\n")
    env = dict(os.environ, EIDOS_UI_SCRIPT=str(script), EIDOS_RTC=f"2026-06-15 {hour}:00:00",
               EIDOS_SUN_TRACE="1")
    env.pop("EIDOS_LOOK", None)
    env.setdefault("EIDOS_LOOK_SIZE", "2")
    env.pop("EIDOS_SUN", None)
    zones = ZONES
    if spot:
        # Render the command camera's map alone, without starting a fight.
        env.update(EIDOS_TEST_SPOT="A428.view", EIDOS_LOOK_SIZE="1")
        zones = (428,)
    elif sun is not None:
        env["EIDOS_SUN"] = str(sun)
        zones = (442,)

    def call(*args):
        process = subprocess.run([CTL, "--timeout", "45", *args], cwd=ROOT, env=env,
                                 stdout=subprocess.PIPE, text=True)
        reply = json.loads(process.stdout)
        if not reply["ok"]:
            raise RuntimeError(f"{args}: {reply['error']}")
        return reply["result"]

    session = call("start")["id"]

    def game(*args):
        return call("--session", session, "--mod", "kanto-lab", *args)

    frames = {}
    try:
        game("wait", "Mod.Game.FieldReady()")
        game("explore", "on")
        if spot:
            game("wait", "Mod.Game.Zone() == 391 and not Mod.Game.LookShown()")
        for zone in zones:
            current = game("eval", "return Mod.Game.GetPlayer().zone")
            warp = "Mod.Game.Warp(433, 8, 5, 3)" if zone == 433 else f"tp({zone})"
            if spot:
                warp = "Mod.Game.Warp(428, 46, 270, 1)"
            if current != zone and not game("eval", f"return {warp}"):
                raise AssertionError(f"Could not travel from zone {current} to zone {zone}")
            game("wait", f"Mod.Game.GetPlayer().zone == {zone} and Mod.Game.FieldReady()"
                 f" and Mod.Game.ClockHour() == {hour}"
                 f" and Mod.Game.LookShown() == {str(enabled).lower()}")
            path = directory / f"{zone}-{hour}-{enabled}.png"
            game("screenshot", str(path))
            with Image.open(path) as image:
                if zone == 433:
                    check_lab(image, enabled, hour)
                if spot and enabled:
                    # The house on the left has a lit window after dark. A
                    # shadow pass alone still leaves the window dark purple.
                    rgb = mean_rgb(image, (46, 266, 126, 361))
                    print(f"First HD-2D map, Pallet Town window RGB {rgb}", flush=True)
                    assert min(rgb[:2]) > 155, f"Expected a lit window, got RGB {rgb}"
                # Ignore the HUD and reduce sensitivity to moving sprites and fine edges.
                frame = image.convert("RGB").resize((128, 72)).crop((0, 9, 128, 70))
                assert max(frame.convert("L").getextrema()) > 32, f"Blank frame in {zone}"
                frames[zone] = frame
        log = runpy.run_path(str(CTL))["LOG"].read_text(errors="replace")
        if spot:
            assert "previewing spot A428.view" in log, log[-1000:]
        else:
            # Only the explicit Sharp test override starts the classic pass. The GPU also
            # logs "sun: ready" when it merely loads the shaders.
            cast = [line for line in log.splitlines() if line.startswith("sun: zone ")]
            assert bool(cast) == (sun == 2), (
                f"Expected classic shadows={sun == 2} for EIDOS_SUN={sun}, HD-2D={enabled}, "
                f"observed {cast[:2]}")
        errors = [line for line in log.splitlines() if "GL shader:" in line]
        assert not errors, errors[:5]
    finally:
        game("stop")
    return frames


def check_change(before, after, label):
    delta = ImageChops.difference(before, after).convert("L")
    changed = sum(delta.histogram()[8:]) / (delta.width * delta.height)
    print(f"{label} changed {changed:.1%} of sampled pixels", flush=True)
    assert changed > 0.10, f"{label} expected more than 10% change, got {changed:.1%}"


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp:
        check_chooser(Path(tmp))
        plain = capture(Path(tmp), False, 23, spot=True)
        lit = capture(Path(tmp), True, 23, spot=True)
        check_change(plain[428], lit[428], "Pallet Town command camera at night")
        # Exercise the retired Soft override and verify the trace with Sharp.
        for sun in (1, 2):
            capture(Path(tmp), False, 12, sun=sun)
        hd = {}
        for hour in (12, 23):
            plain = capture(Path(tmp), False, hour)
            hd[hour] = capture(Path(tmp), True, hour)
            for zone in ZONES:
                check_change(plain[zone], hd[hour][zone], f"Zone {zone} at {hour}:00 with HD-2D")
        for zone in ZONES:
            if zone not in (430, 433):  # Outdoor light follows the clock.
                check_change(hd[12][zone], hd[23][zone], f"Zone {zone} from noon to night")
