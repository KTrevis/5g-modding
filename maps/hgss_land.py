"""Write the plans of Route 28 and Mt. Silver from a HeartGold extraction.

The plans stay the source of truth: run this once for a new place, then edit
the result. Existing fields the script does not derive are kept.
Usage: python3 maps/hgss_land.py [ZONE ...]
"""
from collections import deque
import json
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[1]
RAW = ROOT / "extract/heartgold/raw"
PLANS = ROOT / "maps/plans"

GRASS = {0x00: "grass", 0x02: "tall_grass", 0x08: "cave_floor", 0x10: "water", 0x15: "water",
         0x13: "waterfall", 0xa8: "snow"}
CLOSED = {0x3b: "ledge", 0x38: "east_ledge", 0x39: "west_ledge", 0x4b: "climb", 0x4c: "climb"}
UP = {(0, 0): None, (0, 1): "south", (0, -1): "north", (1, 0): "east", (-1, 0): "west"}

# Lands run left to right, then north to south. Warps list the original
# order, so that the numbers match the source events.
PLACES = {
    968: dict(file="mt-silver", name="Mt. Silver", bank=10, lands=[125], columns=1, chunk=2256, music=2145,
              wild=85, spawn=[20, 11], warps=[([11, 4], "mat_north", [970, 0]), ([20, 9], "door", [978, 0])]),
    969: dict(file="route-28", name="Route 28", bank=10, lands=[123, 124], columns=2, chunk=2257, music=2145,
              wild=105, spawn=[52, 11], west=968,
              warps=[([55, 10], "mat_east", [749, 2]), ([55, 11], "mat_east", [749, 3]),
                     ([19, 7], "door", [980, 0])]),
    970: dict(file="mt-silver-1f", name="Mt. Silver Cave - 1F", bank=80, lands=range(568, 574), columns=2,
              chunk=2259, music=2159, wild=86, spawn=[40, 60],
              warps=[([40, 61], "exit", [968, 0]), ([15, 12], "mat_north", [974, 0]),
                     ([34, 47], "mat_north", [973, 0]), ([51, 46], "mat_east", [972, 2]),
                     ([53, 41], "mat_east", [972, 1]), ([55, 24], "mat_east", [972, 0]),
                     ([32, 9], "mat_north", [975, 0])]),
    971: dict(file="mt-silver-upper-mountainside", name="Mt. Silver - Upper Mountainside", bank=96,
              lands=range(574, 578), columns=2, chunk=2265, music=2159, wild=89, spawn=[25, 12],
              warps=[([24, 12], "mat_south", [975, 1]), ([39, 19], "mat_west", [975, 2]),
                     ([39, 31], "mat_west", [975, 3]), ([39, 43], "mat_west", [975, 4]),
                     ([32, 51], "mat_north", [975, 5]), ([18, 51], "mat_north", [975, 6]),
                     ([14, 39], "mat_north", [976, 0])]),
    972: dict(file="mt-silver-lower-mountainside", name="Mt. Silver - Lower Mountainside", bank=102,
              lands=range(578, 582), columns=2, chunk=2269, music=2159, wild=87, spawn=[20, 20],
              warps=[([19, 20], "mat_west", [970, 5]), ([23, 37], "mat_west", [970, 4]),
                     ([27, 42], "mat_west", [970, 3])]),
    973: dict(file="mt-silver-belt-chamber", name="Mt. Silver Cave - East Chamber", bank=80, lands=[582],
              columns=1, chunk=2273, music=2159, wild=88, spawn=[5, 7], warps=[([5, 8], "exit", [970, 2])]),
    974: dict(file="mt-silver-waterfall-chamber", name="Mt. Silver Cave - North Chamber", bank=80,
              lands=[583], columns=1, chunk=2274, music=2159, wild=79, spawn=[10, 21],
              warps=[([10, 22], "exit", [970, 1])]),
    975: dict(file="mt-silver-2f", name="Mt. Silver Cave - 2F", bank=80, lands=range(584, 588), columns=2,
              chunk=2275, music=2159, wild=80, spawn=[20, 21],
              warps=[([20, 22], "exit", [970, 6]), ([20, 1], "mat_north", [971, 0]),
                     ([38, 8], "mat_east", [971, 1]), ([38, 20], "mat_east", [971, 2]),
                     ([38, 32], "mat_east", [971, 3]), ([34, 38], "exit", [971, 4]),
                     ([20, 38], "exit", [971, 5])]),
    976: dict(file="mt-silver-3f", name="Mt. Silver Cave - 3F", bank=80, lands=[588, 589], columns=2,
              chunk=2279, music=2159, wild=81, spawn=[34, 17],
              warps=[([34, 18], "exit", [971, 6]), ([13, 1], "mat_north", [977, 0])]),
    977: dict(file="mt-silver-summit", name="Mt. Silver - Summit", bank=96, lands=range(590, 594), columns=2,
              chunk=2284, music=2160, wild=None, spawn=[30, 34], warps=[([30, 36], "exit", [976, 1])]),
}


def narc(path):
    data = (RAW / path).read_bytes()
    count, = struct.unpack_from("<I", data, 0x18)
    names = 0x10 + struct.unpack_from("<I", data, 0x14)[0]
    start = names + struct.unpack_from("<I", data, names + 4)[0] + 8
    spans = (struct.unpack_from("<2I", data, 0x1c + 8 * i) for i in range(count))
    return [data[start + a:start + b] for a, b in spans]


def land(data):
    """Permissions, buildings and height planes of one 32 x 32 block."""
    perms, builds, model, heights = struct.unpack_from("<4I", data)
    at = 20 + struct.unpack_from("<H", data, 18)[0]
    tiles = [(data[at + 2 * i], data[at + 2 * i + 1]) for i in range(1024)]
    at += perms
    props = []
    for i in range(builds // 48):
        member, x, y, z = struct.unpack_from("<I3i", data, at + 48 * i)
        props.append((member, [v / 65536 for v in (x, y, z)]))
    at += builds + model
    counts = struct.unpack_from("<6H", data, at + 4)
    points, normals, constants, planes = counts[:4]
    p = at + 16
    n = p + 8 * points
    c = n + 12 * normals
    k = c + 4 * constants
    solved = []
    for i in range(planes):
        a, b, normal, constant = struct.unpack_from("<4H", data, k + 8 * i)
        (x0, z0), (x1, z1) = (struct.unpack_from("<2i", data, p + 8 * v) for v in (a, b))
        nx, ny, nz = struct.unpack_from("<3i", data, n + 12 * normal)
        d, = struct.unpack_from("<i", data, c + 4 * constant)
        solved.append((sorted((x0 / 65536, x1 / 65536)), sorted((z0 / 65536, z1 / 65536)),
                       (-nx / ny, -nz / ny, -d / ny / 16)))
    floors = []
    for i in range(1024):
        x, z = i % 32 - 15.5, i // 32 - 15.5
        floors.append([(gx * x + gz * z + h, (round(gx), round(gz)))
                       for (x0, x1), (z0, z1), (gx, gz, h) in solved
                       if x0 <= x <= x1 and z0 <= z <= z1])
    return tiles, props, floors


def snap(height, slope):
    """HeartGold rounds some planes. Every one lies on a half tile."""
    value = round(height * 2) / 2
    if abs(value - height) > 0.13 or (slope != (0, 0) and value % 1 != 0.5):
        raise ValueError(f"Unexpected plane at {height} with slope {slope}")
    return value


def heights(floors):
    """One plane per tile. Where two overlap, continue the ground around them."""
    known = {at: (snap(*planes[0]), planes[0][1]) for at, planes in floors.items()
             if len({round(y, 1) for y, _ in planes}) == 1}
    for at, planes in floors.items():
        if at in known or not planes:
            continue
        x, z = at
        near = [known[n][0] for n in [(x, z - 1), (x, z + 1)] if n in known]
        known[at] = min(((snap(y, s), s) for y, s in planes),
                        key=lambda p: min((abs(p[0] - y) for y in near), default=0))
        print(f"  overlap at {at}: {planes} -> {known[at][0]}, near {near}")
    return known


def rectangles(known):
    """Join tiles of the same plane, row runs first."""
    left, found = dict(known), []
    for z, x in sorted((z, x) for x, z in known):
        if (x, z) not in left:
            continue
        y, slope = left[x, z]
        dx, dz = slope
        fits = lambda a, b: left.get((a, b)) == (y + dx * (a - x) + dz * (b - z), slope)
        w = d = 1
        while fits(x + w, z):
            w += 1
        while all(fits(a, z + d) for a in range(x, x + w)):
            d += 1
        for a in range(x, x + w):
            for b in range(z, z + d):
                del left[a, b]
        low = min(y, y + dx * (w - 1) + dz * (d - 1)) - (0.5 if slope != (0, 0) else 0)
        plane = {"bounds": [x, z, w, d], "height": low}
        if UP[slope]:
            plane["up"] = UP[slope]
        if low or UP[slope]:
            found.append(plane)
    return found


def reachable(rows, known, starts):
    """Tiles a player can stand on, with every field move."""
    ahead = {"ledge": (0, 1), "east_ledge": (1, 0), "west_ledge": (-1, 0)}
    size = len(rows[0]), len(rows)
    seen, queue = set(starts), deque(starts)
    level = lambda at: known.get(at, (0,))[0]
    while queue:
        x, z = queue.popleft()
        for dx, dz in [(1, 0), (-1, 0), (0, 1), (0, -1)]:
            to = x + dx, z + dz
            if not (0 <= to[0] < size[0] and 0 <= to[1] < size[1]):
                continue
            kind = rows[to[1]][to[0]]
            falls = "waterfall" in (kind, rows[z][x])
            if ahead.get(kind) == (dx, dz):
                to = to[0] + dx, to[1] + dz
            elif kind == "blocked" or kind in ahead or (abs(level(to) - level((x, z))) > 1 and not falls):
                continue
            if to not in seen and rows[to[1]][to[0]] != "blocked":
                seen.add(to)
                queue.append(to)
    return seen


def wild(data):
    """Day tables. Black has one set of slots for the whole day."""
    rates = data[:6]
    out = {}
    species = struct.unpack_from("<12H", data, 44)
    out["grass_encounters"] = {"rate": rates[0], "slots": [[s, l, l] for s, l in zip(species, data[8:20])]}
    at = 20 + 72 + 8
    tables = {}
    for name, count in [("surf", 5), ("rock", 2), ("old", 5), ("good", 5), ("super", 5)]:
        slots = [struct.unpack_from("<2BH", data, at + 4 * i) for i in range(count)]
        tables[name] = [[s, low, high] for low, high, s in slots]
        at += 4 * count
    return out, tables, rates


# Heights of the filler block that surrounds each outdoor block in the
# original matrix: west, north, east and south.
FILLER = {125: (13, 16, None, 13), 123: (None, 13, None, 13), 124: (None, 11, 9, 7)}


def plates(ids):
    out = []
    for n, member in enumerate(ids):
        west, north, east, south = FILLER.get(member, (None,) * 4)
        if west is not None:
            out.append({"block": n, "bounds": [-16, -16, 16, 64], "height": west})
        if north is not None:
            out.append({"block": n, "bounds": [0, -16, 32, 16], "height": north})
        if east is not None:
            out.append({"block": n, "bounds": [32, -16, 16, 64], "height": east})
        if south is not None:
            out.append({"block": n, "bounds": [0, 32, 32, 16], "height": south})
    return out


def build(zone, place, lands, tables):
    print(place["name"])
    columns, ids = place["columns"], list(place["lands"])
    width, depth = 32 * columns, 32 * (len(ids) // columns)
    perms, floors, props = {}, {}, []
    for n, member in enumerate(ids):
        ox, oz = n % columns * 32, n // columns * 32
        tiles, builds, planes = land(lands[member])
        for i in range(1024):
            at = ox + i % 32, oz + i // 32
            perms[at], floors[at] = tiles[i], planes[i]
        props += [(m, [x + ox + 16, y, z + oz + 16]) for m, (x, y, z) in builds]
    rows = []
    for z in range(depth):
        row = []
        for x in range(width):
            kind, flags = perms[x, z]
            row.append(CLOSED.get(kind, "blocked") if flags & 0x80 else
                       GRASS.get(kind, "grass") if floors[x, z] else "blocked")
        rows.append(row)
    known = heights(floors)
    # A closed ledge is only a ledge when somebody can jump it.
    starts = [tuple(w[0]) for w in place["warps"] if w[1] != "door"]
    starts += [(w[0][0], w[0][1] + 1) for w in place["warps"] if w[1] == "door"]
    seen = reachable(rows, known, starts)
    for z in range(depth):
        for x in range(width):
            if (x, z) not in seen and rows[z][x] not in ("ledge", "east_ledge", "west_ledge"):
                rows[z][x] = "blocked"
    raised = {at: plane for at, plane in known.items() if plane != (0, (0, 0))}
    path = PLANS / (place["file"] + ".json")
    plan = json.loads(path.read_text()) if path.exists() else {}
    plan.update({
        "zone": zone, "name": place["name"], "chunks": list(range(place["chunk"], place["chunk"] + len(ids))),
        "spawn": place["spawn"],
        "warps": [{"at": at, "kind": kind, "to": to} for at, kind, to in place["warps"]],
        "hgss_land": {"bank": place["bank"], "models": ids, "planes": rectangles(raised), "plates": plates(ids)},
        "rows": rows,
    })
    plan.setdefault("music", place["music"])
    if "west" in place:
        plan["west"] = place["west"]
    kinds = {cell for row in rows for cell in row}
    if "water" in kinds:
        plan["surfable_water"] = True
    if place["wild"] is not None:
        ground, fish, rates = wild(tables[place["wild"]])
        plan.update(ground)
        if "cave_floor" in kinds:
            plan["floor_encounters"] = True
        if "water" in kinds:
            plan["surf_encounters"] = {"rate": rates[1], "slots": fish["surf"]}
            # Black's rod is the Super Rod. The two others keep their own rates.
            plan["fishing_encounters"] = {"rate": rates[5], "slots": fish["super"]}
            plan["rod_encounters"] = {"665": {"rate": rates[3], "slots": fish["old"]},
                                      "666": {"rate": rates[4], "slots": fish["good"]}}
    # Eidos sees further than HeartGold: continue the panorama on both sides.
    props += [(m, (x + dx, y, z)) for m, (x, y, z) in props if m == 321 for dx in (-32, 32)]
    width = len(rows[0])
    plan["props"] = [{
        "model": 0xC000 + member, "at": [x, z],
        "elevation": round(y - known.get((min(max(int(x), 0), width - 1), max(int(z), 0)), (0,))[0], 4),
        "bounds": [min(max(int(x), 0), width - 1), max(int(z), 0), 1, 1], "passable": True,
    } for member, (x, y, z) in props if member not in (15, 94)]
    if not plan["hgss_land"]["plates"]:
        del plan["hgss_land"]["plates"]
    path.write_text(json.dumps(plan) + "\n")


if __name__ == "__main__":
    chosen = [int(z) for z in sys.argv[1:]] or list(PLACES)
    lands, tables = narc("a/0/6/5"), narc("a/0/3/7")
    for zone in chosen:
        build(zone, PLACES[zone], lands, tables)
