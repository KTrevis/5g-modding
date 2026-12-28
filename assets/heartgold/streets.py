"""Reapply the atlas crops and palette adjustments to Japanese field textures."""
from hashlib import sha256
import json
from pathlib import Path
import zlib

import numpy as np
from struct import pack

HERE = Path(__file__).resolve().parent / "streets"


def generate(banks, room, folder):
    texture, chunk = room["texture"], room["chunk"]
    for name, recipe in json.loads((HERE / "recipes.json").read_text()).items():
        strips = []
        for (source, turns, y, x), height in zip(recipe["strips"], (32, 16, 16)):
            w, h, indices, colors = texture(banks[recipe["bank"]], source, transparent=True)
            palette = np.frombuffer(colors, np.uint8).reshape(-1, 3)
            pixels = palette[np.frombuffer(indices, np.uint8).reshape(h, w)]
            pixels = np.rot90(pixels, turns)
            if name == "sa_fence":
                pixels = pixels.repeat(2, axis=1)
                pixels[np.all(pixels == pixels[0, 0], axis=2)] = 0
            tile = np.tile(pixels, (64 // pixels.shape[0], 64 // pixels.shape[1], 1))
            strips.append(np.roll(tile, (-y, -x), (0, 1))[:height])
        rgb = np.concatenate(strips).astype(float)
        if name == "sa_tile":
            rgb *= 0.8
        colors = np.unique(rgb.reshape(-1, 3), axis=0).astype(int)
        palette = np.array([colors[c[0]] + c[1:] if c else [0, 0, 0] for c in recipe["colors"]])
        indices = ((rgb[:, :, None] - palette) ** 2).sum(axis=-1).argmin(axis=-1).astype("u1")
        if recipe["correction"]:
            delta = zlib.decompress((HERE / f"{name}.xor.z").read_bytes())
            indices ^= np.frombuffer(delta, np.uint8).reshape(64, 64)
        colors = palette.astype("u1").tobytes()
        if sha256(indices.tobytes() + colors).hexdigest() != recipe["sha256"]:
            raise ValueError(f"Street texture mismatch: {name}")
        rows = b"".join(b"\0" + row.tobytes() for row in indices)
        png = (b"\x89PNG\r\n\x1a\n"
               + chunk(b"IHDR", pack(">IIBBBBB", 64, 64, 8, 3, 0, 0, 0))
               + chunk(b"PLTE", colors)
               + (chunk(b"tRNS", b"\0") if name == "sa_fence" else b"")
               + chunk(b"IDAT", zlib.compress(rows, 9)) + chunk(b"IEND", b""))
        (folder / f"hg_{name}.png").write_bytes(png)
