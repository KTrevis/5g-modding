"""Generate Kenon's reservation list from trusted Kanto scripts. No game required."""
from collections import defaultdict
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
FILE = ROOT / 'mods/kanto/kenon-actors.json'

# Actors allocated by cutscenes instead of actors.place. Each row reserves
# one slot across all listed spawn positions. The two Rocket drops reuse their NPC.
TRANSIENT = {
    428: ("guide", [(48, 258), (49, 258)]),
    429: ("guide", [(48, 249), (49, 249)]),
    433: ("dexRival", [(6, 11)]),
    470: ("bill", [(9, 8), (12, 8), (5, 6)]),
    760: ("maitre-oak", [(7, 16)]),
}

# These pairs cannot be visible at the same time. Other conditional actors
# reserve a slot even if an earlier playthrough collected an item.
ALTERNATES = {
    # The course changes the coach at each of the three starting positions.
    **{f"trial-{mode}-{floor}-{slot}": f"trial-{slot}-{floor}-{slot}"
       for floor in range(1, 9) for slot in range(1, 4) for mode in range(slot + 1, 5)},
    **{f"west-tree-{i}": f"lostelle-bike-{i + 2}" for i in range(2, 5)},
    # Island matrices stream mutually exclusive groups as the player travels.
    **{f"east5{g}{n}": f"east5N{n}" for g, count in [("V", 7), ("M", 4)] for n in range(1, count+1)},
    **{f"east6{g}{n}": f"east6R{n}" for g, count in [("W", 8), ("C", 12)] for n in range(1, count+1)},
    **{f"north-s{i}": f"north-n{i}" for i in range(1, 12)},
    "west-woman3": "lostelle-bike-1", "west-boy3": "lostelle-bike-2",
    "west-doduo": "lostelle-bike-3", "west-amara": "sevii-bill-pier",
    "saffron-engineer": "saffron-west", "saffron-staff": "saffron-south",
    "saffron-worker": "saffron-east", "saffron-owner": "saffron-north",
    "parkKabuto": "parkOmanyte",
    "silphStaff-7-26-14": "silph-rival",
    **{f"victoryPlate{i}Rest": f"victoryPlate{i}" for i in range(1, 5)},
}


def declarations():
    lines = subprocess.check_output(["lua", "maps/actors.lua"], cwd=ROOT, text=True)
    for line in lines.splitlines():
        kind, zone, x, z, name, *args = line.split("\t")
        yield kind, int(zone), int(x), int(z), name, [int(n) for n in args]


def window_sizes():
    script = 'for z,r in pairs(dofile("mods/kanto/sevii_radius.lua")) do print(z,r) end'
    lines = subprocess.check_output(["lua", "-e", script], cwd=ROOT, text=True)
    return dict(tuple(map(int, row.split())) for row in lines.splitlines())


def peak_slots(entries, radius):
    # A maximum square can always slide left and up to an occupied edge.
    points = [p for cells in entries.values() for p in cells]
    return max(sum(left <= x <= left + 2*radius and top <= y <= top + 2*radius
                   for x, y in points) for left, _ in points for _, top in points)


def reservations(rows):
    radii = window_sizes()
    by_zone = defaultdict(dict)
    for kind, zone, x, z, name, _ in rows:
        if kind == "position" and not name.startswith("kenon_"):
            if name in by_zone[zone]:
                raise ValueError(f"Duplicate scripted actor {zone} {name}")
            by_zone[zone][name] = [(x, z)]
    for zone, (name, cells) in TRANSIENT.items():
        by_zone[zone][name] = cells
    result = {}
    for zone, entries in sorted(by_zone.items()):
        occupied = {}
        slots = set()
        for name, cells in sorted(entries.items()):
            slot = ALTERNATES.get(name, name)
            if slot not in entries:
                raise ValueError(f"Missing alternate {zone} {slot}")
            slots.add(slot)
            for x, z in cells:
                key = f"{x},{z}"
                if key in occupied and occupied[key] != slot:
                    raise ValueError(f"Scripted actors overlap at {zone} {key}")
                occupied[key] = slot
        count = peak_slots(entries, radii[zone]) if zone in radii else len(slots)
        if count > 16:
            raise ValueError(f"Too many scripted actors in zone {zone}")
        result[str(zone)] = dict(slots=count, cells=occupied)
    return result


def generate():
    data = reservations(declarations())
    return "{\n" + ",\n".join(f'  "{k}": {json.dumps(v)}' for k, v in data.items()) + "\n}\n"


if __name__ == "__main__":
    FILE.write_text(generate())
