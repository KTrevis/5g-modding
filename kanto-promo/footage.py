"""Transcode single-screen Eidos captures into local edit proxies."""

import shutil
import subprocess
from pathlib import Path

src = Path("../build-atlas/promo")


def transcode(name, folder, start, end, field=False, step=2):
    target = Path(f"public/local/{name}.mp4")
    if target.exists():
        return
    archive = src / "media" / target.name
    target.parent.mkdir(parents=True, exist_ok=True)
    if archive.is_file():
        shutil.copyfile(archive, target)
        return
    cmd = [
        "ffmpeg",
        "-loglevel",
        "error",
        "-y",
        "-f",
        "image2pipe",
        "-framerate",
        str(60 // step),
        "-vcodec",
        "bmp",
        "-i",
        "-",
        "-vf",
        ("crop=iw*0.9:ih*0.9:iw*0.05:ih*0.085," if field else "")
        + "scale=1536:864:flags=lanczos,setsar=1",
        "-an",
        "-c:v",
        "libx264",
        "-preset",
        "veryfast",
        "-crf",
        "15",
        "-pix_fmt",
        "yuv420p",
        "-g",
        "30",
        str(target.with_suffix(".tmp.mp4")),
    ]
    with subprocess.Popen(cmd, stdin=subprocess.PIPE) as p:
        for i in range(start, end, step):
            p.stdin.write(
                (src / f"{folder}/eidos_boot_frame{i}_window.bmp").read_bytes()
            )
        p.stdin.close()
        if p.wait():
            raise RuntimeError(name)
    target.with_suffix(".tmp.mp4").replace(target)
    print(name, (end - start) / 60, flush=True)


for args in [
    ("casino", "casino", 980, 1148, 1),
    ("pallet", "frames", 960, 1260, 1),
    ("oak", "frames", 1480, 1920),
    ("choice", "case", 1000, 1760),
    ("run", "route", 3370, 3568, 1),
    ("woods", "route", 1770, 1970, 1),
    ("city", "route", 2170, 2370, 1),
    ("bridge", "route", 2570, 2770, 1),
    ("cliff", "route", 2970, 3170, 1),
    ("lab", "lab", 1040, 2750),
    ("rival", "duel", 1040, 2750),
    ("safari", "safari", 1040, 2750),
    ("bird", "wild", 1560, 1730),
    ("ice", "wild", 1370, 1540, 1),
    ("cave", "wild", 980, 1170, 1),
]:
    transcode(*args)
for args in [
    ("jackpot", "jackpot", 1190, 1740),
    ("island", "gym", 970, 1140, 1, 3),
    ("fire", "gym", 1340, 1510, 1, 3),
    ("tower", "gym", 1710, 1880, 1, 3),
    ("brock", "gym", 2260, 3760, 0, 3),
]:
    transcode(*args)
for name, start in [
    ("lavender", 970),
    ("silph", 1340),
    ("league", 1710),
    ("pewter", 2450),
]:
    transcode(name, "end", start, start + 170, True)
transcode("cash", "cash", 1100, 1696)

# V2. Sources start on the same phase of the north-facing run.
for name, folder, start, frames in [
    ("north", "run2", 1361, 144),
    ("trees", "paths", 1361, 144),
    ("moon", "tunnel", 981, 144),
    ("azuria", "paths", 1741, 116),
    ("nugget", "run2", 2501, 144),
    ("cinnabar", "paths", 2121, 144),
    ("leagueRoad", "paths", 2493, 122),
    ("victory", "tunnel", 2113, 126),
    ("gymRun", "halls", 1735, 128),
    ("roomRun", "room", 1345, 142),
    ("mewtwo", "stops", 965, 180),
    ("articuno", "stops", 1345, 150),
    ("moltres", "stops", 1725, 162),
    ("isle", "finish", 2105, 132),
    ("towerRun", "stops", 2485, 144),
    ("lavenderRun", "halls2", 1725, 112),
]:
    transcode(name, folder, start, start + frames, True)
transcode("palletRun", "depart", 965, 1205, True)
transcode("nuggetRun", "nugget", 981, 1125, True)
transcode("cityRun", "nugget", 1361, 1477, True)
transcode("oakRun", "depart", 1205, 1395)
transcode("giovanni", "nugget", 2105, 2275)
transcode("fromHome", "depart", 965, 1395)

# V3. Run east with a shared stride phase across all six cuts.
for name, folder, start in [
    ("eastPewter", "sideA", 1741),
    ("eastRoute3", "sideB", 981),
    ("eastMoon", "sideA", 2121),
    ("eastRoute25", "sideC", 981),
    ("eastCeladon", "sideB", 2121),
    ("eastCinnabar", "sideD", 981),
]:
    transcode(name, folder, start, start + 144, True)

# V4. Capture field movement separately from stationary legendary encounters.
transcode("eastArcade", "casinoEast", 1365, 1535, True)
transcode("quietIce", "quiet", 965, 1095, True)
transcode("summitFire", "summit", 965, 1095, True)
transcode("eastPallet", "eastWalk", 971, 1125, True)
transcode("eastIsland", "walkEnd", 987, 1111, True)
transcode("eastGhost", "ghost", 1349, 1425, True)

# Prepared Elite Four clips use the native 30 fps field animation.
for room in range(756, 760):
    target = Path(f"public/local/league{room}.mp4")
    if not target.exists():
        shutil.copyfile(src / "media" / target.name, target)
