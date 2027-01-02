"""Check field sprite inventories without requiring graphics."""
import argparse
import csv
import json
import re
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
NON_HUMAN = set("BOULDER CLIPBOARD FOSSIL OLD_AMBER PAPER POKEDEX POKE_BALL MONSTER BIRD FAIRY SEEL SNORLAX".split())


def rows(name):
    with (HERE / name).open(encoding="utf-8", newline="") as stream:
        return list(csv.DictReader(stream))


def placements(name):
    data = rows(name)
    index = {(r["map"], int(r["object_id"])): r for r in data}
    assert len(index) == len(data) == 918, name
    return index


def check_hgss(folder, matches):
    constants = (folder / "include/constants/sprites.h").read_text()
    ids = dict(re.findall(r"^#define\s+(SPRITE_\w+)\s+(\d+)\b", constants, re.M))
    events = {}
    for row in matches.values():
        sprite, zone = row["hgss_sprite"], row["zone_event"]
        if not sprite:
            continue
        assert ids.get(sprite) == row["hgss_id"], row
        if zone:
            if zone not in events:
                path = folder / "files/fielddata/eventdata/zone_event" / zone
                data = json.loads(path.read_text())
                events[zone] = {obj["spriteId"] for objects in data.values()
                                if isinstance(objects, list) for obj in objects
                                if isinstance(obj, dict) and "spriteId" in obj}
            assert sprite in events[zone], row
    print(len(events), "HGSS reference files checked")


def check_zones():
    zones = {z["zone"]: z["name"] for z in json.loads((ROOT / "maps/zones.json").read_text())}
    catalog = rows("maps-bw.csv")
    assert len(catalog) == len(zones)
    counts = Counter()
    for row in catalog:
        zone = row["zone_bw"]
        assert zones.pop(int(zone)) == row["name"]
        raw = (ROOT / "mods/kanto/a/1/2/5" / zone).read_bytes()
        start = 8 + 20 * raw[4]
        assert int(row["count"]) == raw[5] and len(raw) >= start + 36 * raw[5], zone
        codes = [str(int.from_bytes(raw[i+2:i+4], "little"))
                 for i in range(start, start + 36 * raw[5], 36)]
        assert "|".join(codes) == row["sprites_in_placement_order"], zone
        counts.update(codes)
    sprites = rows("bw.csv")
    assert len(sprites) == len({r["code_bw"] for r in sprites}) == 799
    assert {int(r["index_table"]) for r in sprites} == set(range(799))
    extras = rows("kanto.csv")
    assert [int(r["code_kanto"]) for r in extras] == list(range(0x3100, 0x3123))
    expected = Counter({r["code_bw"]: int(r["objects_kanto"]) for r in sprites})
    table = (ROOT / "mods/kanto/a/0/4/8/0").read_bytes()
    for i, row in enumerate(extras, 799):
        start = 4 + 28 * i
        assert int.from_bytes(table[start:start+2], "little") == int(row["code_kanto"])
        assert int.from_bytes(table[start+16:start+18], "little") == int(row["mod_member"])
        expected[row["code_kanto"]] = int(row["objects_kanto"])
    # Codes of overworld.txt have no row of their own in the mod's a/0/4/8.
    lines = (ROOT / "mods/kanto/eidos/tables/overworld.txt").read_text()
    for code in re.findall(r"(?m)^(0x3\w+)\s*=", lines):
        counts.pop(str(int(code, 16)), None)
    assert counts == expected
    for row in sprites + extras:
        if row["mod_member"]:
            assert (ROOT / "mods/kanto/a/0/4/9" / row["mod_member"]).is_file(), row
    print(len(catalog), "compiled zones verified")


def check_battles(source):
    table = rows("battle-bw.csv")
    assert [int(r["class_bw"]) for r in table] == list(range(106))
    assert {int(r["graphic"]) for r in table} == set(range(95))
    for row in table:
        first = 8 * int(row["graphic"])
        assert int(row["first_member"]) == first and int(row["last_member"]) == first + 7
    counts = Counter(row["argument1"] for row in source.values())
    lines = (HERE / "battles.md").read_text()
    classes = re.findall(r"^\| (\d+) \| `(\w+)` \| \w+ \| (\d+) \|", lines, re.M)
    assert [int(i) for i, _, _ in classes] == list(range(1, 48))
    for _, name, count in classes:
        assert counts["OPP_" + name] == int(count), name
    print(len(classes), "Gen I classes and", len(table), "Black battle entries verified")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--hgss", type=Path, help="local pokeheartgold directory")
    args = parser.parse_args()
    source, matches = placements("gen1.csv"), placements("hgss.csv")
    assert source.keys() == matches.keys()
    assert len({r["sprite"] for r in source.values()}) == 66
    for key, row in matches.items():
        for field in ("sprite", "actor"):
            assert row[field] == source[key][field], key
        for field in ("hgss_sprite", "hgss_id"):
            assert bool(row[field]) == (row["status"] != "no_candidate"), key
    humans = Counter(r["status"] for r in matches.values()
                     if r["sprite"].removeprefix("SPRITE_") not in NON_HUMAN)
    print(len(source), "placements verified, including", sum(humans.values()), "humans", dict(humans))
    if args.hgss:
        check_hgss(args.hgss, matches)
    check_zones()
    check_battles(source)


if __name__ == "__main__":
    main()
