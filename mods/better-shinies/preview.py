"""Generate a local palette workbench using the game's indexed battle poses."""
import argparse
import json
import os
from pathlib import Path
import shutil
import struct
import sys

from build import ROOT, build, catalog

sys.path.insert(0, str(ROOT.parents[1] / "aletheia/tools/assets"))
import narc
import rig


def open_archive():
    data = Path(os.getenv("DATA", Path.home() / "Library/Application Support/eidos/extract/data"))
    return narc.Narc((data / "a/0/0/4").read_bytes())


def pose(archive, offset):
    tiles, cells, nodes, anim, *_ = rig.load_rig_block(archive, offset, 9)
    w, h, pixels = rig.compose_pose(rig.parse_ncgr(tiles), rig.parse_ncer(cells),
                                   rig.parse_nmcr(nodes).rest_pose(), rig.parse_nanr(anim))
    return [w, h, "".join(format(i, "x") for i in pixels)]


def palette(archive, member):
    colors = struct.unpack_from("<16H", archive.read(member), 40)
    return ["#" + "".join(f"{(c >> s & 31) * 255 // 31:02x}" for s in (0, 5, 10))
            for c in colors]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--catalog", type=Path, help="complete JSON exported by the preview")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--all", action="store_true", help="write the full offline comparison")
    mode.add_argument("--changes", type=Path, help="preview only these new or edited rules")
    parser.add_argument("--only", nargs="+", type=int, help="select species 1..649, including new ones")
    parser.add_argument("--build", action="store_true", help="also compile an isolated test mod")
    args = parser.parse_args()
    text = (args.catalog or ROOT / "palettes.json").read_text()
    catalog(text)
    rules = json.loads(text)
    visible = rules
    if args.changes:
        changes = args.changes.read_text()
        catalog(changes)
        visible = json.loads(changes)
        merged = {r["species"]: r for r in rules}
        merged.update({r["species"]: r for r in visible})
        rules = list(merged.values())
    originals = {
        6: "Dracaufeu", 10: "Chenipan", 11: "Chrysacier", 12: "Papilusion",
        38: "Feunard", 129: "Magicarpe", 130: "Léviator", 131: "Lokhlass",
        132: "Métamorph", 151: "Mew", 213: "Caratroc", 222: "Corayon",
        224: "Octillery", 225: "Cadoizo", 233: "Porygon2", 241: "Écrémeuh",
        250: "Ho-Oh", 251: "Celebi",
        258: "Gobou", 259: "Flobio", 260: "Laggron", 263: "Zigzaton", 264: "Linéon",
        283: "Arakdo", 325: "Spoink", 331: "Cacnea", 332: "Cacturne", 333: "Tylton",
        334: "Altaria", 335: "Mangriff", 369: "Relicanth", 370: "Lovdisc",
        374: "Terhal", 375: "Métang", 376: "Métalosse", 384: "Rayquaza",
    }
    names = {} if args.changes else originals.copy()
    names.update({r["species"]: r["name"] for r in visible})
    if args.only:
        if args.all:
            parser.error("--only cannot be combined with --all")
        if any(i < 1 or i > 649 for i in args.only):
            parser.error("expected species 1..649")
        names = {i: names.get(i) or originals.get(i, f"Pokémon {i}") for i in args.only}
        visible = [r for r in visible if r["species"] in names]
    archive = open_archive()
    out = ROOT.parents[1] / "build-atlas/shinies/atelier"
    if args.all:
        out = out / "complete"
    elif args.changes or args.only:
        out = out / "changes"
    out.mkdir(parents=True, exist_ok=True)
    sprites = []
    for i, name in (names.items() if args.only or args.changes else sorted(names.items())):
        sprites.append(dict(id=i, name=name, views=[pose(archive, i*20+v) for v in (0, 9)],
                            normal=palette(archive, i*20+18), shiny=palette(archive, i*20+19)))
    sources = {v[0] for r in visible for v in r["colors"].values() if isinstance(v, list)}
    payload = json.dumps(dict(sprites=sprites, rules=visible,
                              sources={i: palette(archive, i*20+19) for i in sources}))
    page = (ROOT / "preview.html").read_text().replace("/*DATA*/", payload.replace("<", r"\u003c"))
    (out / "index.html").write_text(page)
    print(out / "index.html")
    if args.build:
        mod = out / "mod"
        mod.mkdir(exist_ok=True)
        build(json.dumps(rules), mod / "mod.wasm")
        shutil.copy(ROOT / "preview-manifest.json", mod / "eidos_mod.json")


if __name__ == "__main__":
    main()
