"""Convert HGSS trainer cells to the two Gen V graphics layouts."""
import csv
from pathlib import Path
import struct
import sys

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "aletheia/tools/assets"))
sys.path.insert(0, str(HERE.parents[1] / "maps"))
from badges import leader_faces
import lz11
from narc import decompress_lz11

BATTLE = Path("mods/kanto/a/0/7/2")
VS = Path("mods/kanto/a/1/8/0")
# DS object cells in storage order, expressed as x, y, width, height.
BODY = [(0, 0, 64, 64), (64, 0, 16, 32), (64, 32, 16, 32),
        (0, 64, 32, 16), (32, 64, 32, 16), (64, 64, 16, 16)]
BUST = [(0, 0, 64, 64), (64, 0, 32, 64)]


def tiled(image):
    h, w = image.shape
    return image.reshape(h // 8, 8, w // 8, 8).transpose(0, 2, 1, 3).flatten()


def cells(raw, wide, reverse):
    blocks = BUST if wide else BODY
    image = np.zeros((64, 96) if wide else (80, 80), dtype=np.uint8)
    start = 48
    for x, y, w, h in reversed(blocks) if reverse else blocks:
        size = w * h // 2
        data = np.frombuffer(raw, np.uint8, size, start)
        indices = np.stack((data & 15, data >> 4), axis=1)
        tiles = indices.reshape(h // 8, w // 8, 8, 8)
        image[y:y+h, x:x+w] = tiles.transpose(0, 2, 1, 3).reshape(h, w)
        start += size
    return image


def graphics(indices, width, height, linear=False, *, encode=lz11.compress):
    pixels = (indices[::2] | (indices[1::2] << 4)).tobytes()
    small = width == 80
    size = 48 + len(pixels) + (0 if small else 16)
    # Small portraits keep Black's declared lengths even though the payload is 80 × 80.
    header = struct.pack("<4sHHIHH4sIHHIIIII", b"RGCN", 0xfeff, 0x101,
                         8240 if small else size, 16, 1 if small else 2, b"RAHC",
                         8224 if small else 32 + len(pixels), height // 8, width // 8,
                         3, 0, int(linear), len(pixels), 24)
    tail = b"" if small else struct.pack("<4sIIHH", b"SOPC", 16, 0, width // 8, width // 8)
    return encode(header + pixels + tail)


def palette(raw, lookup, delta, wide):
    colors = list(map(int, delta.split(",")))
    for index, value in enumerate(struct.unpack_from("<16H", raw, 40)):
        if lookup[index]:
            colors[lookup[index]] += value
    size = 512 if wide else 32
    return (struct.pack("<4sHHIHH4sIIIII", b"RLCN", 0xfeff, 0x100, size + 40,
                        16, 1, b"TTLP", size + 24, 3 if wide else 0xa0004, 0, size, 16)
            + struct.pack("<16H", *colors) + bytes(size - 32))


def generate(files):
    with (HERE / "portraits.tsv").open() as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            wide = row["kind"] == "vs"
            bank = files("a/1/0/9" if wide else "a/0/5/8")
            source, target = int(row["source"]), int(row["target"])
            lookup = np.array([int(c, 16) for c in row["indices"]], dtype=np.uint8)
            image = lookup[cells(bank[source], wide, wide and row["name"] == "giovanni")]
            dx, dy = int(row["dx"]), int(row["dy"])
            colors = palette(bank[source + (-1 if wide else 1)], lookup, row["palette_delta"], wide)
            if wide:
                canvas = np.zeros((128, 128), dtype=np.uint8)
                canvas[dy:64, dx:dx+96] = image[:64-dy]
                yield VS / str(target), graphics(tiled(canvas), 128, 128)
                yield VS / str(target + 22), colors
                continue

            image = np.roll(image, (dy, dx), axis=(0, 1))
            texture = np.zeros((128, 256), dtype=np.uint8)
            if row["name"] == "blue":
                small = np.concatenate([tiled(image[y:y+h, x:x+w]) for x, y, w, h in BODY])
                texture[:80, :80] = texture[:80, 128:208] = image[:, ::-1]
            elif row["name"] == "red":
                small = tiled(image)
                # The three 80x80 poses share a single 256-wide combat texture.
                for i in range(3):
                    frame = cells(bank[source][3200*i:], False, False)
                    texture[:80, 80*i:80*(i+1)] = lookup[frame]
            else:
                small = tiled(image)
                texture[:80, :80] = image
            yield BATTLE / str(target), graphics(small, 80, 80)
            yield BATTLE / str(target + 1), graphics(texture.flatten(), 256, 128, True)
            yield BATTLE / str(target + 7), colors

    # Keep the field sprite in the same install manifest as the trainer portraits.
    from sprite_library import overworld
    sheet, info = overworld(files("a/0/8/1")[170])
    if info != {"like": 13, "mode": "walk"}:
        raise ValueError("Unexpected Red overworld layout")
    yield Path("mods/kanto/sprites/rival-red.png"), sheet
