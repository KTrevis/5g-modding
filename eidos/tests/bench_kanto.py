#!/usr/bin/env python3
"""Measure presentations on a disposable Kanto route, including interpolated pictures."""
import argparse
import json
import math
import os
from pathlib import Path
import re
import shutil
import signal
import statistics
import subprocess
import tempfile

from lua_fixtures import MODS, game_env, make_mod

ROOT = MODS.parent
SITES = {
    428: ("Pallet Town", 46, 270, 1),
    433: ("Oak's lab", 8, 5, 3),
    473: ("Saffron City", 32, 52, 2),
    442: ("Viridian Forest", 47, 59, 0),
    524: ("Route 12", 269, 263, 1),
}
SCALES = ("75", "100", "125", "150", "200")
SHADOWS = {"original": "0", "sharp": "2"}  # EIDOS_SUN in sdk/field_sun.c

# A separate mod leaves Kanto's own OnFrame callback (including look.tick) intact.
SAMPLER = """
local G, sites = Mod.Game, {SITES}
local wantHD = WANT_HD
local state, index, direction, steps, previous = "next", 0, 3, 0
local start, observed
Mod.OnFrame(function(tick)
    G.HoldDirections()
    if state == "done" then return end
    local ready, zone = G.FieldReady(), G.Zone()
    if state == "next" and ready then
        index = index + 1
        local a = sites[index]
        assert(G.Warp(a[1], a[2], a[3], a[4]), "cannot warp from "..zone.." to "..a[1])
        state = "warp"
        return
    end
    local a = sites[index]
    if state == "warp" then
        local report = table.concat({zone, tostring(ready), tostring(G.LookShown()), G.ClockHour()}, " ")
        if observed ~= report then
            print("bench:expect "..a[1].." true "..tostring(wantHD).." 12, observed "..report)
            observed = report
        end
        if not ready or zone ~= a[1] or G.LookShown() ~= wantHD or G.ClockHour() ~= 12
           or not Mod.Field.playerIdle() then return end
        local p = assert(G.GetPlayer().position)
        assert(p.x == a[2] and p.z == a[3], "unexpected position "..p.x..","..p.z)
        state, steps, previous, start = "sample", 0, p.x, tick
        print("bench:begin-"..zone.." hd="..tostring(G.LookShown()))
    end
    if state ~= "sample" then return end
    assert(zone == a[1] and ready, "lost field in "..zone)
    if G.LookShown() ~= wantHD then
        error("expected HD-2D "..tostring(wantHD).." in "..zone..", got "..tostring(G.LookShown()))
    end
    if zone == 428 then
        local p = assert(G.GetPlayer().position)
        assert(p.z == a[3] and p.x >= 46 and p.x <= 49, "walk left the test path")
        if p.x ~= previous then steps, previous = steps+1, p.x end
        if p.x == 49 then direction = 2 elseif p.x == 46 then direction = 3 end
        G.HoldDirections(direction)
    end
    if tick - start >= TICKS then
        assert(zone ~= 428 or steps > 1, "expected a walk, observed "..steps.." steps")
        print("bench:end-"..zone)
        state = index == #sites and "done" or "next"
        print("test:sampled-"..zone)
    end
end)
"""


def measure(log, zone):
    match = re.search(rf"bench:begin-{zone}\b(.*?)bench:end-{zone}\b", log, re.S)
    if not match:
        raise ValueError(f"Missing sample for zone {zone}")
    text = match[1]
    samples = [int(x) / 1e6 for x in re.findall(r"eidos: frame_ns (\d+)", text)]
    if not samples:
        # Older hosts only report complete groups of 120 presentations.
        # The first group also includes the approach to the scene.
        fps = [float(x) for x in re.findall(r"eidos: fps ([\d.]+),", text)][1:]
        if not fps:
            raise ValueError(f"No complete presentation group in zone {zone}")
        return dict(frames=len(fps) * 120, fps=statistics.harmonic_mean(fps), p95_ms=None)
    # Remove the first quarter of the sample (shader warm-up and size selection).
    intervals = samples[len(samples) // 4:]
    if len(intervals) < 60:
        raise ValueError(f"Expected at least 60 presentations in zone {zone}, got {len(intervals)}")
    p95 = sorted(intervals)[math.ceil(.95 * len(intervals)) - 1]
    return dict(frames=len(intervals), fps=1000 / statistics.mean(intervals),
                p95_ms=p95, intervals_ms=intervals)


def run(args, work):
    kanto = work / "kanto"
    shutil.copytree(MODS / "kanto", kanto)
    with (kanto / "main.lua").open("a") as file:
        file.write("""
Q.onReady(function()
    Q.data.metChen, Q.data.starterChoice1g, Q.data.blueBattleCompleted = true, 1, true
end)
""")
    sites = ",".join("{%d,%d,%d,%d}" % (z, *SITES[z][1:]) for z in args.zones)
    hd = args.look == "hd-2d"
    source = (SAMPLER.replace("SITES", sites).replace("TICKS", str(args.ticks))
              .replace("WANT_HD", str(hd).lower()))
    probe = make_mod(work, "bench-kanto", source, dependencies=["kanto"])
    mods = [kanto if p.name == "kanto" else p for p in sorted(MODS.iterdir())
            if p.is_dir() and not (p / ".dev-only").exists()]
    script = work / "route"
    script.write_text("mash field A 25\n" +
                      "".join(f"await sampled-{z}\n" for z in args.zones) + "quit\n")
    env = game_env(EIDOS_UI_SCRIPT=str(script), EIDOS_FRAME_RATE=args.rate, EIDOS_FPS="trace",
                   EIDOS_LOOK=str(int(hd)), EIDOS_NO_AUDIO="1", EIDOS_RTC="2026-06-15 12:00:00",
                   EIDOS_WATCH_MODS=str(MODS), EIDOS_NOWAIT=str(int(args.uncapped)),
                   EIDOS_TEST_NO_VSYNC=str(int(args.no_vsync or args.uncapped)),
                   EIDOS_WINDOW_SIZE=args.window_size)
    for key in ("EIDOS_FAST_FORWARD", "EIDOS_LOOK_SIZE", "EIDOS_TEST_SPARSE_RENDER",
                "EIDOS_TEST_SPOT", "EIDOS_SIM_DISPLAY", "EIDOS_REFRESH_HZ",
                "EIDOS_DEBUG_WARP", "EIDOS_TEST_MOD_SAVES", "EIDOS_DEBUG_BATTLE",
                "EIDOS_SUN", "EIDOS_SUN_DARK", "EIDOS_SUN_LENGTH", "EIDOS_MOONLIGHT"):
        env.pop(key, None)
    if args.shadows != "default":
        env["EIDOS_SUN"] = SHADOWS[args.shadows]
    if args.scale != "auto":
        env["EIDOS_LOOK_SIZE"] = str(SCALES.index(args.scale))
    if args.game:
        env["GAME"] = str(args.game.resolve())
    command = [ROOT / "scripts/game/play-test", "--mods", ";".join(map(str, [*mods, probe])),
               "--resolution", str(args.resolution)]
    if args.engine_profile:
        command.extend(["--bench", f"{args.engine_profile.resolve()}:0"])
    with subprocess.Popen(command, cwd=ROOT, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, start_new_session=True) as proc:
        try:
            log = proc.communicate(timeout=args.timeout)[0].decode(errors="replace")
        except (subprocess.TimeoutExpired, KeyboardInterrupt) as exc:
            # play-test starts the game as a child. Stop the entire private group.
            os.killpg(proc.pid, signal.SIGTERM)
            observed = proc.communicate()[0].decode(errors="replace")
            if isinstance(exc, KeyboardInterrupt):
                raise
            raise RuntimeError(f"Expected samples for {args.zones}, last state: {diagnosis(observed)}") from exc
    if args.log:
        args.log.write_text(log)
    if (proc.returncode or "GL shader:" in log or "Lua error" in log
            or any(f"test:sampled-{z}" not in log for z in args.zones)):
        raise RuntimeError(f"Expected samples for {args.zones}, observed: {diagnosis(log)}")
    if args.engine_profile and (args.uncapped or args.no_vsync):
        # A fixed rate can bypass the display query and omit this field.
        profile = json.loads(args.engine_profile.read_text())
        if profile.get("vsync") == "on":
            raise RuntimeError("Expected VSync off, but the engine profile reports it is on")
    return {z: measure(log, z) for z in args.zones}


def diagnosis(log):
    return "\n".join(line for line in log.splitlines() if not line.startswith("eidos: frame_ns "))[-1400:]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--game", type=Path, help="already-built Eidos executable")
    parser.add_argument("--rate", default="120", help="target rate, display or 0 for original")
    parser.add_argument("--uncapped", action="store_true", help="measure throughput without pacing")
    parser.add_argument("--resolution", default="auto", help="DS 3D scale (the world follows the window)")
    parser.add_argument("--window-size", default="1024x576", help="window size in points, e.g. 1024x576")
    parser.add_argument("--no-vsync", action="store_true", help="disable VSync in the disposable profile")
    parser.add_argument("--look", choices=["hd-2d", "original"], default="hd-2d", help="field lighting")
    parser.add_argument("--shadows", choices=["default", *SHADOWS], default="default",
                        help="outdoor shadows with original lighting (0.3.1 or later)")
    parser.add_argument("--scale", choices=["auto", *SCALES], default="auto", help="HD-2D scale in percent")
    parser.add_argument("--ticks", type=int, default=600, help="game ticks sampled per stop")
    parser.add_argument("--zones", nargs="+", type=int, choices=SITES, default=list(SITES))
    parser.add_argument("--timeout", type=int, default=300)
    parser.add_argument("--output", type=Path, help="JSON with presentation intervals")
    parser.add_argument("--engine-profile", type=Path, help="engine phase timings for the whole run (JSON + CSV)")
    parser.add_argument("--log", type=Path)
    args = parser.parse_args()
    if args.look == "original" and args.scale != "auto":
        parser.error("--scale only controls the HD-2D pass")
    if args.look == "hd-2d" and args.shadows != "default":
        parser.error("--shadows requires --look original")
    if args.rate != "display" and (not args.rate.isdigit() or int(args.rate) > 1000):
        parser.error("Use an integer frame rate from 0 to 1000 or display")
    if not re.fullmatch(r"[1-9]\d*x[1-9]\d*", args.window_size):
        parser.error("Use WIDTHxHEIGHT for --window-size")
    if not 240 <= args.ticks <= 5000 or len(set(args.zones)) != len(args.zones):
        parser.error("Use 240 to 5000 ticks and unique zones")
    with tempfile.TemporaryDirectory(prefix="kanto-bench-") as tmp:
        results = run(args, Path(tmp))
    for z, data in results.items():
        tail = f", p95 {data['p95_ms']:.2f} ms" if data['p95_ms'] is not None else ""
        print(f"{SITES[z][0]:18s} {data['fps']:6.1f} FPS{tail} ({data['frames']} frames)")
    if args.output:
        report = dict(rate=args.rate, uncapped=args.uncapped, resolution=args.resolution,
                      window_size=args.window_size, vsync=not (args.uncapped or args.no_vsync),
                      ticks=args.ticks, look=args.look, shadows=args.shadows, scale=args.scale, zones=results)
        args.output.write_text(json.dumps(report, indent=2) + "\n")


if __name__ == "__main__":
    main()
