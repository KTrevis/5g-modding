"""Tiles a wandering trainer may use without closing a passage. No game launch required.

A tile is safe when everyone around it can still walk past the trainer. The
check covers a window of a few tiles, so a long detour does not count. Two
trainers that move near each other must also leave a way through together.
"""
from collections import defaultdict
from functools import lru_cache
import json
import subprocess

from maps import actors, audit_people

STEP = {"U": (0, -1), "D": (0, 1), "L": (-1, 0), "R": (1, 0)}
AROUND = tuple(STEP.values())
LEDGES = {0x72, 0x73, 0x74, 0x75}
REACH = 5


@lru_cache(None)
def occupied():
    cells = defaultdict(dict)
    for kind, zone, x, z, name, _ in actors.declarations():
        if kind == "position":
            cells[zone][name] = x, z
    for zone in list(cells):
        for _, x, z, name, _ in audit_people.native(zone):
            cells[zone][name] = x, z
    return cells


@lru_cache(None)
def doors():
    """Warp tiles, with the matrix coordinates used by scripts."""
    origins = {z["zone"]: (z["origin_x"], z["origin_z"])
               for z in json.loads((actors.ROOT / "maps/zones.json").read_text())}
    cells = defaultdict(set)
    for path in (actors.ROOT / "maps/plans").glob("*.json"):
        plan = json.loads(path.read_text())
        for warp in plan.get("warps", []):
            ox, oz = origins[plan["zone"]]
            cells[plan["zone"]].add((ox + warp["at"][0], oz + warp["at"][1]))
    return cells


@lru_cache(None)
def ground(zone, x, z):
    """'land', 'water' or None for walls and one-way ledges."""
    cell = audit_people.tile(zone, x, z)
    if not cell or cell[1] or cell[0] in LEDGES:
        return None
    return "water" if cell[0] in audit_people.WATER else "land"


def closes(zone, blockers, others):
    """Does standing on these tiles split the ground around them?"""
    x0, z0 = blockers[0]
    window = {(x, z) for x in range(x0 - REACH, x0 + REACH + 1) for z in range(z0 - REACH, z0 + REACH + 1)
              if (x, z) not in others and (ground(zone, x, z) or (x, z) in doors()[zone])}
    free = window - set(blockers)
    exits = {(x + dx, z + dz) for x, z in blockers for dx, dz in AROUND} & free
    if not exits:
        return True
    seen, queue = set(), [next(iter(exits))]
    while queue:
        cell = queue.pop()
        if cell not in seen:
            seen.add(cell)
            queue += [(cell[0] + dx, cell[1] + dz) for dx, dz in AROUND
                      if (cell[0] + dx, cell[1] + dz) in free]
    return not exits <= seen


def safe(zone, name, x, z):
    """May this trainer stand here when the others are at their posts?"""
    home = occupied()[zone][name]
    if (x, z) == home:
        return True
    others = {cell for who, cell in occupied()[zone].items() if who != name}
    cell = audit_people.tile(zone, x, z)
    return (ground(zone, x, z) is not None and ground(zone, x, z) == ground(zone, *home)
            and cell[2] == zone and (x, z) not in others
            and not any((x + dx, z + dz) in doors()[zone] for dx, dz in (*AROUND, (0, 0)))
            and audit_people.problem(zone, x, z, 40 if ground(zone, x, z) == "water" else 1) is None
            and not closes(zone, [(x, z)], others))


def tiles(move, home):
    """Tiles covered by a `walk` string or an `area` drawing."""
    x, z = home
    if move.get("walk"):
        cells = [(x, z)]
        for leg in move["walk"].split():
            dx, dz = STEP[leg[0]]
            for _ in range(int(leg[1:])):
                x, z = x + dx, z + dz
                cells.append((x, z))
        return cells
    rows = move["area"]
    row = next(i for i, line in enumerate(rows) if "H" in line)
    column = rows[row].index("H")
    return [(x + i - column, z + j - row) for j, line in enumerate(rows)
            for i, mark in enumerate(line) if mark in "Ho"]


def crowded(zone, first, second, moves):
    """Pairs of tiles where two moving trainers would close a passage together."""
    homes = occupied()[zone]
    others = {cell for who, cell in homes.items() if who not in (first, second)}
    for a in tiles(moves[first], homes[first]):
        for b in tiles(moves[second], homes[second]):
            if a != b and max(abs(a[0] - b[0]), abs(a[1] - b[1])) <= 2 and (a, b) != (homes[first], homes[second]):
                if closes(zone, [a, b], others):
                    yield a, b


def published():
    """Moving trainers from the scripts: {id: {walk, area}}."""
    script = ('package.path="mods/kanto/?.lua" for id,l in pairs(require("data.trainer_looks")) do '
              'if l.walk or l.area then print(id,l.walk or "",table.concat(l.area or {},"/")) end end')
    lines = subprocess.check_output(["lua", "-e", script], cwd=actors.ROOT, text=True)
    return {name: dict(walk=walk, area=area.split("/"))
            for name, walk, area in (line.split("\t") for line in lines.splitlines())}
