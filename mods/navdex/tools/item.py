#!/usr/bin/env python3
"""Rebuild the NavDex item (676): its record, names and Bag icon."""
from pathlib import Path
import struct

ITEM, TILE, PALETTE = 676, 1011, 1012
OUT = Path(__file__).resolve().parents[1] / "a/0"

# A key item: no price, no effect in battle, can be registered.
RECORD = bytes.fromhex("0000000000000000" "3f02010000000064") + bytes(20)
TEXT = {
    53: "A device that lists the wild Pokémon living nearby. Search for one to raise its search level.",
    54: "NavDex",
    279: "a NavDex",
    280: "NavDexes",
}
COLORS = {
    ".": "000000", "o": "292931", "h": "ffe794", "y": "f7b531", "d": "bd6b18",
    "w": "ffffff", "g": "4a5a42", "v": "94a584",
    "b": "84d6f7", "t": "10def7", "a": "3984ad", "l": "73846b", "r": "394231",
}
PIXELS = """
........................
............ooo.........
...........ohhhooo......
...........ohhhhhhooo...
..........ohhooohhhhyooo
..........ohovvvooohhydo
..........ohovvvllggoydo
.........ohovllggggoydo.
.........ohogggggggoydo.
........ohogggggggoydo..
........oyoooggggroydo..
........oyyyoooggroyo...
.......owoooyyyoooydo...
......obwhhhoooyyydo....
.....obwwhhhhhhoooo.....
....obwwhhhhhhhwbo......
..obwwwhhdddhhwbao......
.obwwwhdttdyhwbao.......
obwwdydbbdyhwbao........
oawwhydddyywbao.........
.oabbwwyywwbao..........
...oabbwwwbao...........
.....oabbbao............
.......oooo.............
""".split()


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


# The headers of a 32x32 tile sheet (NCGR) and of a 256-color palette (NCLR).
SHEET = struct.pack("<4sHHIHH4sIIIIIII", b"RGCN", 0xFEFF, 0x0101, 560, 16, 1,
                    b"RAHC", 544, 0xFFFFFFFF, 3, 16, 0, 512, 24)
SWATCH = struct.pack("<4sHHIHH4sIIIII", b"RLCN", 0xFEFF, 0x0100, 552, 16, 1, b"TTLP", 536, 3, 0, 512, 16)


def icon():
    # 32x32, 4 bits per pixel, 8x8 tiles.
    keys = list(COLORS)
    grid = [[keys.index(c) for c in row.ljust(32, ".")] for row in PIXELS]
    grid += [[0] * 32 for _ in range(32 - len(grid))]
    tiles = bytearray()
    for ty in range(0, 32, 8):
        for tx in range(0, 32, 8):
            for y in range(ty, ty + 8):
                for x in range(tx, tx + 8, 2):
                    tiles.append(grid[y][x] | grid[y][x + 1] << 4)
    colors = bytearray(512)
    for i, rgb in enumerate(COLORS.values()):
        r, g, b = (v >> 3 for v in bytes.fromhex(rgb))
        struct.pack_into("<H", colors, i * 2, r | g << 5 | b << 10)
    return tiles, colors


tiles, colors = icon()
write(OUT / "2/5" / str(TILE), SHEET + tiles)
write(OUT / "2/5" / str(PALETTE), SWATCH + colors)
write(OUT / "2/4" / str(ITEM), RECORD)
for bank, text in TEXT.items():
    write(OUT / "0/2" / f"{bank}.msg", f"{ITEM} = {text}\n".encode())
