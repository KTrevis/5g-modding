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


# Kanto's sprite sets and versus pictures come after those of Black (95 sets,
# 44 members). Class 105 + n owns battle members 760 + 8n to 767 + 8n and
# versus members 44 + 2n and 45 + 2n. See mods/kanto/classes.lua.
OAK, OAK_BUST, OAK_SCALE = 864, 70, 0.66
# Lorelei and Agatha are external artwork. Only their cells are written here.
EXTERNAL = (824, 840)


def block(magic, kind, body):
    """One Nitro file with a single section and no labels."""
    return (struct.pack("<4sHHIHH4sI", magic, 0xfeff, 0x100, 24 + len(body), 16, 1, kind, 8 + len(body))
            + body)


def rig(width=80, height=80, scale=1):
    """Members 2 to 6 of a sprite set: one still pose, the feet on the ground."""
    blocks = BODY if (width, height) == (80, 80) else [(0, y, 64, 64) for y in range(0, height, 64)]
    shapes = {(64, 64): (0, 3), (16, 32): (2, 2), (32, 16): (1, 2), (16, 16): (0, 1)}
    objects, tile = b"", 0
    for x, y, w, h in blocks:
        shape, size = shapes[w, h]
        objects += struct.pack("<HHH", 40 - height + y & 255 | shape << 14,
                               x - width // 2 & 511 | size << 14, tile)
        tile += w * h // 128
    objects += bytes(-len(objects) % 4)
    cell = struct.pack("<HHIIIIIHHI", 1, 0, 24, 1, 0, 0, 0, len(blocks), 14, 0) + objects
    # One frame: cell 0, no rotation, the same scale on both axes.
    factor = round(scale * 4096)
    animation = (struct.pack("<HHIIIII", 1, 1, 24, 40, 48, 0, 0)
                 + struct.pack("<HHIII", 1, 0, 0x10001, 2, 0) + struct.pack("<IHH", 0, 40, 0xbeef)
                 + struct.pack("<HHiihh", 0, 0, factor, factor, 0, 0))
    # One node 40 pixels above the ground, drawn from animation 0.
    multi = (struct.pack("<HHIIII", 1, 0xbeef, 20, 28, 0, 0)
             + struct.pack("<HHI", 1, 1, 0) + struct.pack("<HhhBB", 0, 0, -40, 0x21, 0))
    # One frame of that multi-cell.
    motion = (struct.pack("<HHIIIII", 1, 1, 24, 40, 48, 0, 0)
              + struct.pack("<HHIII", 1, 0, 0x20000, 2, 0) + struct.pack("<IHH", 0, 4, 0xbeef)
              + struct.pack("<HH", 0, 0xcccc))
    # The picture in 3D, 16 pixels per unit.
    quad = struct.pack("<15i", 1, 0, 0, -width * 128, round((height - 40 / scale) * 256),
                       width * 4096, height * 4096, *[0] * 8)
    return {2: block(b"RECN", b"KBEC", cell), 3: lz11.compress(block(b"RNAN", b"KNBA", animation)),
            4: block(b"RCMN", b"KBCM", multi), 5: block(b"RAMN", b"KNBA", motion), 6: quad}


def oak(files):
    """The drawing of the opening speech of HGSS, 122 pixels high. Keep every
    pixel. Its cell animation sets the size on screen."""
    bank = files("a/1/2/0")
    raw = np.frombuffer(bank[10], np.uint8, 4096, 48)
    tiles = np.stack((raw & 15, raw >> 4), axis=1).reshape(16, 8, 8, 8)
    image = tiles.transpose(0, 2, 1, 3).reshape(128, 64)
    image = np.roll(image, 127 - np.nonzero(image.any(1))[0][-1], axis=0)
    texture = np.zeros((128, 256), dtype=np.uint8)
    texture[:, :64] = image
    return {0: graphics(np.concatenate([tiled(image[:64]), tiled(image[64:])]), 64, 128),
            1: graphics(texture.flatten(), 256, 128, True), **rig(64, 128, OAK_SCALE),
            7: palette(bank[11], range(16), ",".join("0" * 16), False)}


# The emblem that opens a battle against Team Rocket: classes 120 and 121.
ROCKET_LOGO = (74, 76)


def rocket_logo(files):
    """The large R of the encounter effect of HGSS, 128 x 128, with its own palette."""
    bank = files("a/1/0/9")
    raw = np.frombuffer(bank[153], np.uint8, 8192, 48)
    quarters = np.stack((raw & 15, raw >> 4), axis=1).reshape(4, 8, 8, 8, 8).transpose(0, 1, 3, 2, 4)
    top, bottom = (np.hstack(pair.reshape(2, 64, 64)) for pair in (quarters[:2], quarters[2:]))
    image = tiled(np.vstack([top, bottom]))
    return (graphics(image, 128, 128, encode=bytes),
            palette(bank[3], range(16), ",".join("0" * 16), True))


def bust(path):
    """Convert a 96 × 64 drawing of up to 15 colors. Return a VS image and its palette."""
    from PIL import Image
    pixels = np.array(Image.open(path).convert("RGBA"))
    if pixels.shape != (64, 96, 4):
        raise ValueError(f"Unexpected size for {path}")
    opaque = pixels[..., 3] > 0
    colors, inverse = np.unique(pixels[opaque][:, :3] >> 3, axis=0, return_inverse=True)
    if len(colors) > 15:
        raise ValueError(f"Too many colors in {path}")
    canvas = np.zeros((128, 128), dtype=np.uint8)
    canvas[:64, 12:108][opaque] = inverse.reshape(-1) + 1
    values = [14115] + [int(r) | int(g) << 5 | int(b) << 10 for r, g, b in colors]
    raw = bytes(40) + struct.pack("<16H", *values + [0] * (16 - len(values)))
    return graphics(tiled(canvas), 128, 128), palette(raw, range(16), "14115" + ",0" * 15, True)


def generate(files):
    for offset, data in oak(files).items():
        yield BATTLE / str(OAK + offset), data
    for target in ROCKET_LOGO:
        for offset, data in enumerate(rocket_logo(files)):
            yield VS / str(target + offset), data
    for target in EXTERNAL:
        for offset, data in rig().items():
            yield BATTLE / str(target + offset), data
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
                yield VS / str(target + 1), colors
                continue

            image = np.roll(image, (dy, dx), axis=(0, 1))
            texture = np.zeros((128, 256), dtype=np.uint8)
            if row["name"] == "blue":
                small = np.concatenate([tiled(image[y:y+h, x:x+w]) for x, y, w, h in BODY])
                image = image[:, ::-1]
            elif row["name"] == "red":
                small = tiled(image)
                # The three 80x80 poses share a single 256-wide combat texture.
                for i in range(3):
                    frame = cells(bank[source][3200*i:], False, False)
                    texture[:80, 80*i:80*(i+1)] = lookup[frame]
            else:
                small = tiled(image)
            if row["name"] != "red":
                texture[:80, :80] = image
            yield BATTLE / str(target), graphics(small, 80, 80)
            yield BATTLE / str(target + 1), graphics(texture.flatten(), 256, 128, True)
            yield BATTLE / str(target + 7), colors
            if row["name"] == "red":
                continue  # red-vs/build.py writes his three poses
            for offset, data in rig().items():
                yield BATTLE / str(target + offset), data

    # Keep the field sprite in the same install manifest as the trainer portraits.
    from sprite_library import overworld
    sheet, info = overworld(files("a/0/8/1")[170])
    if info != {"like": 13, "mode": "walk"}:
        raise ValueError("Unexpected Red overworld layout")
    yield Path("mods/kanto/sprites/rival-red.png"), sheet
    yield from executives(files)


def executives(files):
    """Three independent trainers and one shared VS portrait."""
    from sprite_library import first_cell, overworld
    for name, member in (("ariana", 175), ("archer", 176), ("petrel", 244)):
        sheet, info = overworld(files("a/0/8/1")[member])
        if info != {"like": 13, "mode": "walk"}:
            raise ValueError(f"Unexpected {name} field sprite")
        yield Path(f"mods/kanto/sprites/rocket-{name}.png"), sheet

    bank = files("a/0/5/8")
    # Ariana leans right in her cell. Leave space between her raised arm and Archer.
    for source, base, dx in ((580, 904, 0), (570, 912, -13), (590, 920, 3)):
        body = first_cell(bank[source], bank[source + 2], False)
        body = np.roll(body, dx, axis=1)
        texture = np.zeros((128, 256), dtype=np.uint8)
        texture[:80, :80] = body
        yield BATTLE / str(base), graphics(tiled(body), 80, 80)
        for offset, data in rig().items():
            yield BATTLE / str(base + offset), data
        yield BATTLE / str(base + 1), graphics(texture.flatten(), 256, 128, True)
        yield BATTLE / str(base + 7), palette(bank[source + 1], range(16), "0," * 15 + "0", False)

    # The VS screen has one 16-colour palette for the whole team.
    def composite(colours, layers):
        bank = files("a/1/0/9")
        canvas = np.zeros((128, 128), dtype=np.uint8)
        for source, x, y, lookup in layers:
            image = first_cell(bank[source], bank[source + 1], True)
            indices = np.array([int(c, 16) for c in lookup], dtype=np.uint8)
            layer = indices[image]
            left, right = max(x, 0), min(128, x + image.shape[1])
            pixels = layer[:64-y, left-x:right-x]
            np.copyto(canvas[y:64, left:right], pixels, where=pixels != 0)
        return canvas, palette(bytes(72), range(16), ",".join(map(str, colours)), True)

    bust, colors = composite([
        0, 0x2577, 0x14f3, 0x088b, 0x65b2, 0x552d, 0x2d4a, 0x169b,
        0x1063, 0x6f39, 0x45ab, 0x3107, 0x637f, 0x46bb, 0x2193, 0x7fde,
    ], [
        (235, -39, 1, "012386678999cdef"),
        (223, 35, 1, "0457b7668999cdef"),
        (231, 3, 3, "0b9a8866899acdef"),
    ])
    yield VS / "80", graphics(tiled(bust), 128, 128)
    yield VS / "81", colors


if __name__ == "__main__":
    # The VS bust of Oak is original artwork, tracked with the mod.
    root = HERE.parents[1]
    for member, data in zip((OAK_BUST, OAK_BUST + 1), bust(root / "assets/sprites/oak-vs/oak.png")):
        (root / VS / str(member)).write_bytes(data)
