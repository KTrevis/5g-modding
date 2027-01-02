"""Cross every person's sprite with the ground of their tile. No game launch required.

Lists swimmers out of the water or drawn over a bank, walkers standing in it, and people inside a
blocked tile or outside the map. Covers Lua actors and the event files of the
mod's zones. Usage: python3 maps/audit_people.py [--all]. Set DATA for another
extraction. See maps/README.md.
"""
import os
from pathlib import Path
import struct
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
MOD = ROOT / "mods/kanto"
DATA = Path(os.environ.get("DATA", Path.home() / "Library/Application Support/eidos/extract/data"))
WATER = {0x3D, 0x3E, 0x3F, 0x42, 0x43}
SWIMMERS = {40, 41, 12577, 12578}
ON_BLOCKED = {(446, 8, 14)}  # `on_blocked` in the plans: Pewter Gym's curb
FIRST = 427  # zones below belong to the base game
_narcs = {}


def member(archive, index):
    path = MOD / archive / str(index)
    if path.is_file():
        return path.read_bytes()
    if archive not in _narcs:
        raw = (DATA / archive).read_bytes()
        table = struct.unpack_from("<H", raw, 12)[0]
        count = struct.unpack_from("<I", raw, table + 8)[0]
        spans = struct.iter_unpack("<II", raw[table + 12:table + 12 + 8*count])
        names = table + struct.unpack_from("<I", raw, table + 4)[0]
        body = names + struct.unpack_from("<I", raw, names + 4)[0] + 8
        _narcs[archive] = [raw[body+a:body+b] for a, b in spans]
    return _narcs[archive][index]


HEADERS = member("a/0/1/2", 0)
ZONES = len(HEADERS) // 48
_grids, _chunks = {}, {}


def chunk(index):
    if index not in _chunks:
        raw = member("a/0/0/8", index)
        tiles = {}
        if raw[:2] in (b"WB", b"GC", b"RD"):
            at = struct.unpack_from("<I", raw, 8)[0]
            w, h = struct.unpack_from("<HH", raw, at)
            for i in range(w*h):
                attr = struct.unpack_from("<I", raw, at + 8 + 8*i)[0]
                tiles[i % w, i // w] = attr
        _chunks[index] = tiles
    return _chunks[index]


def tile(zone, x, z):
    """(terrain id, blocked, zone that owns the tile), or None outside the map."""
    number = struct.unpack_from("<H", HEADERS, 48*zone + 4)[0]
    if number not in _grids:
        raw = member("a/0/0/9", number)
        mode, _, w, h = struct.unpack_from("<4H", raw)
        cells = struct.unpack_from(f"<{w*h*(2 if mode == 1 else 1)}I", raw, 8)
        _grids[number] = w, h, cells
    w, h, cells = _grids[number]
    cx, cz = x // 32, z // 32
    if not (0 <= cx < w and 0 <= cz < h) or cells[cz*w + cx] == 0xFFFFFFFF:
        return None
    attr = chunk(cells[cz*w + cx]).get((x % 32, z % 32))
    if attr is None or attr & 0xFFFF == 0xFF:
        return None
    owner = cells[w*h + cz*w + cx] if len(cells) > w*h else zone
    return attr & 0xFFFF, attr >> 16 & 1, owner


def scripted():
    lines = subprocess.check_output(["lua", "maps/actors.lua"], cwd=ROOT, text=True)
    for line in lines.splitlines():
        kind, zone, x, z, name, *args = line.split("\t")
        if kind == "position":
            yield int(zone), int(x), int(z), name, int(args[1])


def native(zone):
    events = struct.unpack_from("<H", HEADERS, 48*zone + 22)[0]
    if events == 0xFFFF:  # unused record
        return
    raw = member("a/1/2/5", events)
    if len(raw) < 8:
        return
    background, people = raw[4], raw[5]
    for i in range(people):
        at = 8 + 20*background + 36*i
        ident, sprite = struct.unpack_from("<HH", raw, at)
        rail = struct.unpack_from("<I", raw, at + 24)[0]
        x, z = struct.unpack_from("<HH", raw, at + 28)
        if not rail:
            yield zone, x, z, f"native-{ident}", sprite


def problem(zone, x, z, sprite):
    ground = tile(zone, x, z)
    if ground is None:
        return "outside"
    terrain, blocked, owner = ground
    if terrain in WATER:
        if sprite not in SWIMMERS:
            return "walker-in-water"
        # The upright sprite covers the tile behind it, so sand right to
        # the north makes the swimmer look like they swim in the ground. Reefs
        # and pool edges block walking and still read as water.
        north = tile(zone, x, z - 1)
        return None if not north or north[0] in WATER or north[1] else "swimmer-over-bank"
    if sprite in SWIMMERS:
        return "swimmer-on-land"
    if blocked and (zone, x, z) not in ON_BLOCKED:
        return "blocked"
    if owner != zone:
        return "other-zone"
    return None


def people(zones):
    yield from scripted()
    for zone in zones:
        yield from native(zone)


def audit(zones):
    for zone, x, z, name, sprite in people(zones):
        yield zone, x, z, name, sprite, tile(zone, x, z), problem(zone, x, z, sprite)


if __name__ == "__main__":
    rows = list(audit(range(FIRST, ZONES)))
    for zone, x, z, name, sprite, ground, why in rows:
        if why or "--all" in sys.argv:
            print(why or "ok", zone, name, f"sprite={sprite}", f"{x},{z}",
                  "none" if ground is None else f"0x{ground[0]:02x} blocked={ground[1]} zone={ground[2]}", sep="\t")
    print(len(rows), "people checked", file=sys.stderr)
