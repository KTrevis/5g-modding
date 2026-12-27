#!/usr/bin/env python3
"""Regenerate the Link Cable's icon, item record and evolution rows.

Run from the repository root after ./game-assets prepare. Stdlib only.
"""
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "aletheia/tools/assets"))
import narc  # noqa: E402

RAW = ROOT / "extract/black/raw/a/0"
OUT = ROOT / "mods/kanto/a/0"
ITEM, TILE, PALETTE = 675, 1009, 1010
THUNDER_STONE = 83
TRADE, TRADE_ITEM, TRADE_PAIR, USE_ITEM = 5, 6, 7, 8

COLORS = {".": "000000", "o": "313131", "d": "4a424a", "m": "635a63",
          "h": "847b84", "W": "ffffff", "g": "ded6ce", "G": "9c9494"}
PIXELS = """
........................
..ooooo.................
..oWggo.................
..oggGo.................
.ooooooo..........oo....
.ohmmmdo.........oWgo...
.omhhmdo........oogGGo..
.ommmddo.......ohmogGGo.
..ooooo.......ohhmmoGo..
...ohmo.......ommmmdo...
...ohmooooooo..ommddo...
..oohmohhhhmoo..oddo....
.ohoohmoommmmmoohmo.....
ohmoohmooooommohmoo.....
ohmo.ohmo..oddohmommo...
ohmo..ohmo..oohmooomdo..
ohmo..oohmooohmo..omdo..
ommo...oohdohmoo..omdo..
ommdo....oohmodo..omdo..
.ommdooooohmoohmoommdo..
..ommmmmmmmdo.ommmmdo...
...oodddddoo...odddo....
.....ooooo......ooo.....
........................
""".split()


def write(path, data):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)


def icon():
    # 32x32, 4 bits per pixel, 8x8 tiles. Same headers as the game's icons.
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
    # Reuse the Bike Voucher's containers, whose payloads have these sizes.
    voucher = OUT / "2/5"
    write(voucher / str(TILE), (voucher / "1005").read_bytes()[:0x30] + tiles)
    write(voucher / str(PALETTE), (voucher / "1006").read_bytes()[:0x28] + colors)


def item():
    # An evolution stone's record: same pocket, party screen and price.
    record = narc.parse_file(str(RAW / "2/4")).read(THUNDER_STONE)
    write(OUT / "2/4" / str(ITEM), record)


def evolutions():
    archive = narc.parse_file(str(RAW / "1/9"))
    for species in range(len(archive.subfiles)):
        values = struct.unpack("<21H", archive.read(species))
        rows = [values[i:i + 3] for i in range(0, 21, 3) if values[i]]
        cable = [(USE_ITEM, ITEM, target) for method, _, target in rows
                 if method in (TRADE, TRADE_ITEM, TRADE_PAIR)]
        if not cable:
            continue
        rows += cable
        assert len(rows) <= 7, species
        flat = [v for row in rows for v in row]
        write(OUT / "1/9" / str(species), struct.pack("<21H", *flat, *[0] * (21 - len(flat))))


icon()
item()
evolutions()
