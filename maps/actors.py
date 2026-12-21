"""Generate Kenon's reservation list from trusted Kanto scripts. No game required."""
from collections import defaultdict
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
FILE = ROOT / 'mods/kanto/kenon-actors.json'

# Actors allocated by cutscenes instead of actors.place. Each row reserves
# one slot across all listed spawn positions. Safari wildlife spawns near
# the player and has no fixed cell. The two Rocket drops reuse their NPC.
TRANSIENT = {
    428: ("guide", [(48, 258), (49, 258)]),
    429: ("guide", [(48, 249), (49, 249)]),
    433: ("dexRival", [(6, 11)]),
    470: ("bill", [(9, 8), (12, 8), (5, 6)]),
    551: ("verm-marshal", [(6, 8), (9, 7)]),
    760: ("maitre-oak", [(7, 16)]),
    **{zone: ("safari-wild", []) for zone in range(680, 684)},
}

# These pairs cannot be visible at the same time. Other conditional actors
# reserve a slot even if an earlier playthrough collected an item.
ALTERNATES = {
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


def reservations(rows):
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
        if len(slots) > 16:
            raise ValueError(f"Too many scripted actors in zone {zone}")
        result[str(zone)] = dict(slots=len(slots), cells=occupied)
    return result


def generate():
    data = reservations(declarations())
    return "{\n" + ",\n".join(f'  "{k}": {json.dumps(v)}' for k, v in data.items()) + "\n}\n"


if __name__ == "__main__":
    FILE.write_text(generate())
