"""Portable IPKJ sprites. IDs are always source archive member numbers."""
from io import BytesIO
import json
import struct

import numpy as np
from PIL import Image
from ndspy import _lzCommon

import portraits


def compress(data):
    # ndspy.lz10.compress fills incomplete token groups with up to seven
    # empty bytes. Eidos only accepts NARC alignment padding (0..3 bytes).
    payload, _, _ = _lzCommon.compress(data, 1, 0x1000, 18, False, False)
    return struct.pack("<I", len(data) << 8 | 0x10) + payload


def u32(data, offset):
    return struct.unpack_from("<I", data, offset)[0]


def overworld(data):
    """Adapt BTX0 texture dictionaries to Black's 32- and 64-pixel billboards."""
    tex = u32(data, 16)
    table = tex + struct.unpack_from("<H", data, tex + 14)[0]
    count = data[table + 1]
    entries = table + 16 + 4 * count
    start = tex + u32(data, tex + 20)
    colors = tex + u32(data, tex + 56)
    frames = []
    for i in range(count):
        desc = u32(data, entries + 8 * i)
        width, height = 8 << (desc >> 20 & 7), 8 << (desc >> 23 & 7)
        if width != height or width not in (16, 32, 64) or desc >> 26 & 7 != 3:
            raise ValueError("Unsupported HGSS billboard texture")
        pos = start + (desc & 65535) * 8
        if pos not in frames:
            frames.append(pos)

    pixels = []
    for pos in frames:
        packed = np.frombuffer(data, np.uint8, width * width // 2, pos)
        pixels.append(np.stack((packed & 15, packed >> 4), axis=1).reshape(width, width))
    # The source texture dictionary is ordered by name (.1, .10, ...).
    # Black uses back, front, left, right, with idle before both steps.
    if count == 16 and len(frames) == 12:
        template, order, mode = 0x0D, [0, 7, 8, 9, 11, 10, 2, 3, 1, 4, 5, 6], "walk"
    elif count == 8 and width == 32:
        template, order, mode = 0x1000, range(8), "follower"
    elif count == 8 and width == 64:
        # The large Black template mirrors its third direction.
        template, order, mode = 0x10EF, range(6), "follower"
    elif width == 64:
        template, order, mode = 0x10EF, [0] * 6, "still"
    else:
        # A non-walking animation is not a set of four directions.
        template, order, mode = 0x6C, [0], "still"
        if width == 16:
            pixels[0] = np.pad(pixels[0], ((16, 0), (8, 8)))

    image = Image.frombytes("P", (max(width, 32) * len(order), max(width, 32)),
                            np.hstack([pixels[f] for f in order]).tobytes())
    palette = struct.unpack("<16H", data[colors:colors+32].ljust(32, b"\0"))
    image.putpalette([(value >> bit & 31) << 3 for value in palette for bit in (0, 5, 10)])
    stream = BytesIO()
    image.save(stream, format="PNG", bits=4, transparency=0)
    return stream.getvalue(), {"like": template, "mode": mode}


def first_cell(graphics, cells, wide):
    """Decode the first NCER cell, including narrow portraits and reversed objects."""
    count, flags, offset, mapping = struct.unpack_from("<HHII", cells, 24)
    if flags != 1 or mapping not in (0, 1):
        raise ValueError("Unsupported trainer cell layout")
    base = 24 + offset
    n, _, at = struct.unpack_from("<HHI", cells, base)
    objs = base + count * 16 + at
    width, height = (128, 128) if wide else (80, 80)
    canvas = np.zeros((height, width), dtype=np.uint8)
    sizes = (((8, 8), (16, 16), (32, 32), (64, 64)),
             ((16, 8), (32, 8), (32, 16), (64, 32)),
             ((8, 16), (8, 32), (16, 32), (32, 64)))
    for i in reversed(range(n)):
        a, b, c = struct.unpack_from("<HHH", cells, objs + i * 6)
        w, h = sizes[a >> 14][b >> 14]
        x = ((b + 256) % 512) - 256 + width // 2
        y = ((a + 128) % 256) - 128 + (32 if wide else 40)
        pos = 48 + ((c & 1023) << (5 + mapping))
        packed = np.frombuffer(graphics, np.uint8, w * h // 2, pos)
        tiles = np.stack((packed & 15, packed >> 4), axis=1).reshape(h // 8, w // 8, 8, 8)
        block = tiles.transpose(0, 2, 1, 3).reshape(h, w)
        if b & 0x1000:
            block = block[:, ::-1]
        if b & 0x2000:
            block = block[::-1]
        # The paired trainer uses two banks. Keep the 16-colour Black layout
        # and its first palette, so both figures share that palette.
        # A few animated cells extend outside the static portrait bounds.
        left, top = max(x, 0), max(y, 0)
        right, bottom = min(x+w, width), min(y+h, height)
        if right <= left or bottom <= top:
            continue
        dest = canvas[top:bottom, left:right]
        block = block[top-y:bottom-y, left-x:right-x]
        np.copyto(dest, block, where=block != 0)
    return canvas


def trainer(bank, source, wide):
    image = first_cell(bank[source], bank[source + (1 if wide else 2)], wide)
    colors = portraits.palette(bank[source + (-1 if wide else 1)], range(16), "0," * 15 + "0", wide)
    if wide:
        yield 0, portraits.graphics(portraits.tiled(image), 128, 128, encode=compress)
        yield 22, colors
    else:
        texture = np.zeros((128, 256), dtype=np.uint8)
        texture[:80, :80] = image
        yield 0, portraits.graphics(portraits.tiled(image), 80, 80, encode=compress)
        yield 1, portraits.graphics(texture.flatten(), 256, 128, True, encode=compress)
        yield 7, colors


def generate(files):
    index = {"overworld": {}, "battle": [], "vs": []}
    for member, data in enumerate(files("a/0/8/1")):
        if data.startswith(b"BTX0"):
            png, record = overworld(data)
            index["overworld"][member] = record
            yield f"hgss/overworld/{member}.png", png
    for kind, arc in (("battle", "a/0/5/8"), ("vs", "a/1/0/9")):
        bank = files(arc)
        wide = kind == "vs"
        for i, data in enumerate(bank):
            if wide:
                if not (len(data) == 3120 and data.startswith(b"RGCN") and i > 0
                        and bank[i-1].startswith(b"RLCN") and bank[i+1].startswith(b"RECN")):
                    continue
            elif i % 5:
                continue
            for offset, blob in trainer(bank, i, wide):
                yield f"hgss/{kind}/{i}/{offset}", blob
            index[kind].append(i)
    yield "hgss/sprites.json", json.dumps(index, separators=(",", ":")).encode()


def local_overworld(raw, table, output):
    """Provide the referenced library sheets for worktrees without the launcher."""
    from pathlib import Path
    import re
    import ndspy.narc

    members = set(re.findall(r"^\s*\w+\s*=\s*hgss:(\d+)\b", table.read_text(), re.M))
    if not members:
        return
    bank = ndspy.narc.NARC((raw / "a/0/8/1").read_bytes()).files
    output.mkdir(parents=True, exist_ok=True)
    # Generated sheets share the library namespace but have no NARC member.
    recipes = Path(__file__).resolve().parents[2] / "updates/generators/recipes.json"
    generated = {job["output"] for job in json.loads(recipes.read_bytes()).values()}
    for member in sorted(map(int, members)):
        if f"hgss/overworld/{member}.png" in generated:
            continue
        png, _ = overworld(bank[member])
        (output / f"{member}.png").write_bytes(png)


if __name__ == "__main__":
    from pathlib import Path
    import sys

    local_overworld(*map(Path, sys.argv[1:]))
