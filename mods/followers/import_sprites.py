"""Build the 12-pose follower sheets from PokeMMO followsprites packs.

    python3 mods/followers/import_sprites.py PACK [PACK...]

The first pack holding both the normal and shiny sheets of a species wins.
"""
from collections import Counter
import json
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = Path(__file__).resolve().parent
# File name stems of the default appearance, when a species has several.
STEMS = {521: ["521-m"], 592: ["592-m"],
         593: ["593-m"]}

# Keep floating Unova species above the ground line.
GROUND = 1
HOVER = {species: height for height, group in {
    1: (517, 518, 562, 582, 583, 584, 592, 593, 594, 635, 648),
    2: (527, 528, 561, 577, 578, 579, 587, 599, 600, 601, 602, 603, 608, 609, 615,
        637, 641, 642, 645),
}.items() for species in group}


def pack_poses(path):
    """Four poses per direction. Rows are front, left, right and back."""
    image = Image.open(path).convert("RGBA")
    image.putalpha(image.getchannel("A").point(lambda a: 255 if a > 127 else 0))
    size = image.width // 4
    assert image.size == (4*size, 4*size), path
    return [[image.crop((x*size, y*size, (x+1)*size, (y+1)*size)) for x in range(4)]
            for y in (3, 0, 1, 2)]


def drawing(image):
    return image.crop(image.getbbox()).tobytes()


def steps(poses):
    """Pick the idle pose and two steps. The field plays idle, step, idle, step.

    Most rows hold two drawings, each raised then lowered. Stand on the lowered
    first one and hop on the raised second one.
    """
    a, b, c, d = map(drawing, poses)
    return (1, 2, 2) if a == b and c == d else (0, 1, 3)


def gap(image):
    return image.height - image.getbbox()[3]


def parts(frame):
    """Split a pose into its separate drawings, such as the body and each sparkle."""
    pixels, bottom = frame.load(), frame.height
    seen, groups = set(), []
    for start in ((x, y) for y in range(bottom) for x in range(frame.width)):
        if start in seen or not pixels[start][3]:
            continue
        group, queue = [], [start]
        seen.add(start)
        while queue:
            x, y = queue.pop()
            group.append((x, y))
            for near in ((x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1)):
                if (near not in seen and 0 <= near[0] < frame.width and 0 <= near[1] < bottom
                        and pixels[near][3]):
                    seen.add(near)
                    queue.append(near)
        groups.append(group)
    return groups


def placed(frame, cell, drop):
    """Centre a pose in its cell, lowered by drop pixels."""
    left, top = (cell - frame.width) // 2, cell - frame.height + drop
    out = Image.new("RGBA", (cell, cell))
    source, target = frame.load(), out.load()
    groups = sorted(parts(frame), key=len, reverse=True)
    for i, group in enumerate(groups):
        # Loose sparkles stay whole inside the cell. The body keeps its place.
        over = max(y for _, y in group) + top - cell + 1
        lift = max(over, 0) if i and len(group) < 12 else 0
        for x, y in group:
            at = x + left, y + top - lift
            if 0 <= at[0] < cell and 0 <= at[1] < cell:
                target[at] = source[x, y]
    return out


def reduce(image):
    """Merge the closest pairs until 15 DS colours remain. Pixels never move."""
    pixels = [tuple(c >> 3 for c in p[:3]) if p[3] else None for p in pixels_of(image)]
    weight = Counter(p for p in pixels if p)
    merged = {}
    while len(weight) > 15:
        colours = list(weight)
        _, keep, drop = min(
            (min(weight[a], weight[b]) * sum((x - y)**2 for x, y in zip(a, b)),
             *((a, b) if weight[a] >= weight[b] else (b, a)))
            for i, a in enumerate(colours) for b in colours[:i])
        weight[keep] += weight.pop(drop)
        merged[drop] = keep
    out = []
    for p in pixels:
        while p in merged:
            p = merged[p]
        out.append(tuple(c * 255 // 31 for c in p) + (255,) if p else (0, 0, 0, 0))
    image.putdata(out)
    return image


def pixels_of(image):
    return image.get_flattened_data() if hasattr(image, "get_flattened_data") else image.getdata()


def sheet(rows, picks, drops, cell):
    out = Image.new("RGBA", (3*cell, 4*cell))
    for y, (row, pick, drop) in enumerate(zip(rows, picks, drops)):
        for x, index in enumerate(pick):
            out.paste(placed(row[index], cell, drop), (x*cell, y*cell))
    return reduce(out)


def find(packs, species):
    for pack in packs:
        for stem in STEMS.get(species, []) + [f"{species}-b", f"{species:03}-b"]:
            for end in (".png", "-.png"):
                paths = [pack / f"{stem}-{variant}{end}" for variant in "ns"]
                if paths[1].is_file() and not paths[0].is_file():
                    paths[0] = pack / f"{stem}-n-.png"
                if all(p.is_file() for p in paths):
                    return paths
    raise SystemExit(f"No pack holds both sheets of species {species}")


def artist(pack):
    """Read the pack's own credit from info.xml, two folders up."""
    info = ET.parse(pack.parents[1] / "info.xml").getroot()
    names = info.get("description").partition("Authors: ")[2] or info.get("author")
    return f"{info.get('name')} {info.get('version')}", names


def main(packs):
    archive = json.loads((ROOT.parents[1] / "updates/generators/recipes.json").read_bytes())["followers"]["output"]
    table, credits = {}, ["file\tsource\tartist\tlicense"]
    for species in range(1, 650):
        if species <= 493:
            for base, variant in ((0x3800, "normal"), (0x3C00, "shiny")):
                code = base + species
                table[code] = f"0x{code:X} = {archive} like 180 follower {species} {variant} hgss"
            continue
        paths = find(packs, species)
        rows = [pack_poses(path) for path in paths]
        # The normal drawing sets the cell, so both variants follow at the same
        # distance. Sparkles make shiny poses differ, so it also chooses the steps.
        cell = 64 if rows[0][0][0].width > 32 else 32
        picks = [steps(row) for row in rows[0]]
        ground = GROUND + HOVER.get(species, 0)
        drops = [min(gap(row[i]) for i in pick) - ground for row, pick in zip(rows[0], picks)]
        pack, names = artist(paths[0].parent)
        for shiny, variant in enumerate(("normal", "shiny")):
            name = f"sprites/{species:04}-{variant}.png"
            sheet(rows[shiny], picks, drops, cell).save(ROOT / name, optimize=True)
            credits.append(f"{name}\t{pack}, {paths[shiny].name}\t{names}\tUnspecified")
            code = (0x3C00 if shiny else 0x3800) + species
            table[code] = f"0x{code:X} = {name} like 180 follower {species} {variant}"
    (ROOT / "eidos/tables/overworld.txt").write_text("\n".join(table[c] for c in sorted(table)) + "\n")
    (ROOT / "credits.tsv").write_text("\n".join(credits) + "\n")


if __name__ == "__main__":
    main([Path(p) for p in sys.argv[1:]])
