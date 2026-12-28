"""Rebuild Kanto inputs in a new directory from one Japanese HeartGold dump."""
import argparse
import csv
from functools import lru_cache
from hashlib import sha256
from pathlib import Path
import runpy
import struct
import subprocess
import sys
from tempfile import TemporaryDirectory

import bsdiff4
import ndspy.narc
import source
import numpy as np
from PIL import Image

import portraits
import walking
import streets

HERE = Path(__file__).resolve().parent
ROOT = HERE if getattr(sys, "frozen", False) else HERE.parents[1]
MODELS = Path("scenario/models/hgss")
ROOM = Path("kenon/core/src/bin/kenon-map/hgss/room")
SOUND = Path("mods/kanto/wb_sound_data.sdat")
sys.path.insert(0, str(ROOT / MODELS / "cycling"))
import bridge
import extract as cycling


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def checked(data, digest, label):
    if sha256(data).hexdigest() != digest:
        raise ValueError(f"Unexpected data for {label}")
    return data


def models(files, out):
    with (HERE / "models.tsv").open() as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            path = Path(row["path"])
            member = files(row["archive"])[int(row["member"])]
            start = int(row["offset"])
            data = member[start:start + int(row["size"])]
            checked(data, row["source_sha256"], f"{path} (source)")
            if row["method"] == "bsdiff":
                patch = HERE / "patches" / (path.name + ".bsdiff")
                data = bsdiff4.patch(bytes(data), patch.read_bytes())
            write(out / MODELS / path, checked(data, row["output_sha256"], path))

    dest = out / MODELS / "cycling"
    dest.mkdir()
    lands = []
    for row in range(4):
        member = files("a/0/6/5")[176 + row]
        start = member.index(b"BMD0")
        size, = struct.unpack_from("<I", member, start + 8)
        land = member[start:start + size]
        lands.append(land)
        bridge.convert(land, row, dest)
    banks = files("a/0/4/4")
    write(dest / "route-17.nsbtx", cycling.build_bank(lands, banks[16]))

    room = runpy.run_path(str(ROOT / ROOM / "extract.py"))
    (out / ROOM).mkdir(parents=True, exist_ok=True)
    streets.generate(banks, room, (out / ROOM).parent)
    bike = room["texture"](files("a/1/4/8")[83], "c_bike01")
    (out / "maps/plans").mkdir(parents=True, exist_ok=True)
    bike_sheet(*bike).save(out / "maps/plans/bike.png")
    for group, size in [("FLOORS", (16, 16)), ("WALLS", (16, 32)), ("CARPETS", None)]:
        for suffix, member, name in room[group]:
            texture = room["texture"](banks[member], name)
            write(out / ROOM / f"hg_i_{suffix}.png", room["sheet"](texture, size))


def bike_sheet(width, height, indices, colors):
    """Use the red shop bike as a stationary prop on the existing NPC grid."""
    palette = np.frombuffer(colors, np.uint8).reshape(16, 3)
    pixels = np.frombuffer(indices, np.uint8).reshape(height, width)
    y, x = np.nonzero(pixels)
    bike = pixels[y.min():y.max()+1, x.min():x.max()+1]
    # Kenon samples every second pixel and shifts down one row.
    frame = np.zeros((32, 32, 4), dtype=np.uint8)
    left = (32 - bike.shape[1]) // 2
    region = frame[31-bike.shape[0]:31, left:left+bike.shape[1]]
    visible = bike != 0
    region[visible, :3] = palette[bike[visible]]
    region[visible, 3] = 255
    return Image.fromarray(np.tile(frame.repeat(2, 0).repeat(2, 1), (4, 4, 1)))


def sprites(files, out):
    with (HERE / "sprites.tsv").open() as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            data = files("a/0/8/1")[int(row["member"])]
            if data[:4] != b"BTX0" or len(data) != 6760:
                raise ValueError(row["name"])
            offset, = struct.unpack_from("<I", data, 40)
            pixels = np.frombuffer(data, np.uint8, 6144, 20 + offset)
            indices = np.stack((pixels & 15, pixels >> 4), axis=1)
            # Twelve frames stored by walk phase, displayed by direction.
            frames = indices.reshape(3, 4, 32, 32)
            frames = np.roll(frames, (int(row["dy"]), int(row["dx"])), axis=(2, 3))
            sheet = frames.reshape(12, 32, 32)
            colors = struct.unpack_from("<16H", data, len(data) - 32)
            palette = np.array([[((v >> k) & 31) * 8 for k in (0, 5, 10)] + [255]
                                for v in colors], dtype=np.uint8)
            palette[0] = 0
            path = out / "maps/plans" / (row["name"] + ".png")
            path.parent.mkdir(parents=True, exist_ok=True)
            Image.fromarray(walking.layout(row["name"], palette[sheet])).save(path)


def rebuild(path, out):
    rom = source.load(path)

    @lru_cache(None)
    def files(name):
        return list(map(bytes, ndspy.narc.NARC(rom.getFileByName(name)).files))

    models(files, out)
    sprites(files, out)
    for filename, data in portraits.generate(files):
        write(out / filename, data)
    write(out / "mods/kanto/kanto.leaders", portraits.leader_faces(out / portraits.VS))
    music = runpy.run_path(str(ROOT / "scenario/music/import_hgss.py"))
    music["export_music"](rom, out / SOUND, out / "scenario/music/hgss.csv")
    write(out / SOUND / "sdat.txt", (ROOT / SOUND / "sdat.txt").read_bytes())
    subprocess.run([sys.executable, ROOT / "scenario/casino/import_hg.py",
                    path, out / SOUND.parent], check=True)


def verify(out):
    def content(base, relative):
        path = base / relative
        if path.parent.name == "hgss" and path.suffix == ".png":
            with Image.open(path) as im:
                return im.tobytes(), im.getpalette(), im.info.get("transparency")
        if path.parent.name != "plans" or path.suffix != ".png":
            raw = path.read_bytes()
            if relative.parent in (portraits.VS, portraits.BATTLE) and raw[0] == 17:
                return portraits.decompress_lz11(raw)
            return raw
        with Image.open(path) as image:
            rgba = np.array(image.convert("RGBA"))
            return walking.visible(path.stem, rgba)

    paths = {p.relative_to(out) for p in out.rglob("*") if p.is_file()}
    expected = set()
    for folder, pattern in [(MODELS, "*/*.nsb*"), (ROOM, "*.png"),
                            (SOUND, "hgss/*"), (SOUND, "johto-*"), (SOUND, "oaks-lab.*")]:
        expected.update(p.relative_to(ROOT) for p in (ROOT / folder).glob(pattern)
                        if p.is_file() and p.name not in {"door_pc_op.nsbca", "door_pc_cl.nsbca"})
    expected.update(p.relative_to(ROOT) for p in (ROOT / ROOM.parent).glob("hg_*.png"))
    expected.add(Path("mods/kanto/kanto.leaders"))
    expected.update(Path("mods/kanto/sprites") / name for name in (
        "rival-red.png", "rocket-ariana.png", "rocket-archer.png", "rocket-petrel.png"))
    expected.update([SOUND / "sdat.txt", Path("scenario/music/hgss.csv"), Path("maps/plans/bike.png")])
    expected.update(SOUND.parent / f"slot_{part}.lua" for part in ("panel", "tiles", "painter"))
    with (HERE / "sprites.tsv").open() as stream:
        expected.update(Path("maps/plans") / (row["name"] + ".png")
                        for row in csv.DictReader(stream, delimiter="\t"))
    # Exclude external artwork and Black animation metadata.
    for folder, excluded in [(portraits.VS, {15, 16, 37, 38}), (portraits.BATTLE, {616, 617, 623, 632, 633, 639})]:
        for path in (ROOT / folder).iterdir():
            if path.name.isdigit() and int(path.name) not in excluded:
                if folder == portraits.VS or int(path.name) % 8 in (0, 1, 7):
                    expected.add(path.relative_to(ROOT))
    if expected != paths:
        raise ValueError(f"Missing: {expected - paths}, unexpected: {paths - expected}")
    # The reference for Surge is a noisy rescan, so pin the clean IPKJ pixels.
    surge = Path("maps/plans/lt-surge.png")
    with Image.open(out / surge) as image:
        if image.size != (96, 128):
            raise ValueError(f"Unexpected size for {surge}")
        checked(image.convert("RGBA").tobytes(),
                "81c7e5985e4377b229d745ce6fc7d90ff6cdbc4367a1ce3e16f0f86e983de7d3", surge)
    changed = [p for p in paths - {surge} if not (ROOT / p).is_file()
               or content(ROOT, p) != content(out, p)]
    if changed:
        raise ValueError("Differences: " + ", ".join(map(str, changed)))
    print(f"Verified {len(paths)} files (NPC poses, decoded trainer graphics and file bytes)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom", type=Path)
    parser.add_argument("--output", type=Path, help="new directory, otherwise verify only")
    args = parser.parse_args()
    parent = args.output.resolve().parent if args.output else None
    if args.output and args.output.exists():
        parser.error("output already exists")
    if parent:
        parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=parent) as tmp:
        stage = Path(tmp) / "assets"
        rebuild(args.rom, stage)
        if args.output:
            stage.rename(args.output)
        else:
            verify(stage)
