"""Build the field colour table and a self-contained review page from the same palettes."""
import base64
import io
import json
import struct
import sys

from PIL import Image

from preview import ROOT, catalog, open_archive, palette, pose

OUT = ROOT.parents[1] / "build-atlas/shinies/followers"
TABLE = ROOT.parent / "quality-of-life" / "eidos/tables/overworld-hgss-slots.txt"


def pack(rgb):
    return sum((c >> 3) << (5 * k) for k, c in enumerate(rgb[:3]))


def unpack(value):
    return tuple(((value >> shift) & 31) * 255 // 31 for shift in (0, 5, 10)) + (255,)


def battle(archive, species, colors):
    result = []
    for view in (0, 9):
        w, h, data = pose(archive, 20 * species + view)
        image = Image.new("RGBA", (w, h))
        image.putdata([colors[int(v, 16)] for v in data])
        result.append(image.crop(image.getbbox()))
    return result


def encoded(image):
    buf = io.BytesIO()
    image.save(buf, format="PNG")
    return base64.b64encode(buf.getvalue()).decode()


def field_sheets(data, species, slots, colors):
    """Match the eight field poses and the two palettes consumed by Eidos."""
    start, end = struct.unpack_from("<II", data, 4 * (species - 1))
    side = {4160: 32, 16448: 64}[end-start]
    pixels = bytes(v for b in data[start:end-64] for v in (b & 15, b >> 4))
    normal, shiny = [list(struct.unpack_from("<16H", data, p)) for p in (end-64, end-32)]
    custom = shiny.copy()
    changes = []
    used = set(pixels)
    for index, slot in sorted(slots.items(), key=lambda pair: int(pair[0])):
        j = int(index)
        if not 1 <= j <= 15 or j not in used or not 1 <= slot <= 15:
            raise ValueError(f"{species}: invalid field slot {j} or battle slot {slot}")
        if colors[slot] != shiny[j]:
            custom[j] = colors[slot]
            changes.append(f"{j:02X}={custom[j]:04X}")
    if not changes:
        raise ValueError(f"{species}: no visible field change")
    return changes, (pixels, side, normal, shiny, custom)


def render_sheets(pixels, side, *palettes):
    stride = side * side
    frames = [pixels[i*stride:(i+1)*stride] for i in range(8)]
    # Crop all variants to the same bounds to keep feet aligned during playback.
    bounds = [Image.frombytes("L", (side, side), f).getbbox() for f in frames]
    left, top, right, bottom = zip(*bounds)
    box = min(left), min(top), max(right), max(bottom)
    w, h = box[2]-box[0], box[3]-box[1]
    result = Image.new("P", (w*2, h*4))
    for j, frame in enumerate(frames):
        tile = Image.frombytes("P", (side, side), frame).crop(box)
        result.paste(tile, (j%2*w, j//2*h))
    result.info["transparency"] = 0
    variants = []
    for pal in palettes:
        result.putpalette([x for c in pal for x in unpack(c)[:3]])
        variants.append(encoded(result))
    return [w, h, *variants]


def generate(review=True):
    archive = open_archive()
    text = (ROOT / "palettes.json").read_text()
    catalog(text)
    hgss = json.loads((ROOT / "hgss-slots.json").read_text())
    archive = json.loads((ROOT.parents[1] / "updates/generators/recipes.json").read_bytes())["followers"]["output"]
    data = (ROOT.parent / "followers" / archive).read_bytes()
    indexed, entries = [], []
    for rule in json.loads(text):
        i = rule["species"]
        colors = palette(archive, 20 * i + 19)
        for key, value in rule["colors"].items():
            if isinstance(value, list):
                value = palette(archive, 20 * value[0] + 19)[value[1]]
            colors[int(key)] = value
        colors = [pack(bytes.fromhex(c[1:])) for c in colors]
        changes, art = field_sheets(data, i, hgss[str(i)], colors)
        indexed.append(f"{0x3C00+i:04X} " + " ".join(changes))
        if review:
            views = battle(archive, i, [(0, 0, 0, 0)] + [unpack(c) for c in colors[1:]])
            entries.append([i, rule["name"], *map(encoded, views), *render_sheets(*art)])
    if set(hgss) != {str(r["species"]) for r in json.loads(text)}:
        raise ValueError("Field and battle catalogues differ")
    return "\n".join(indexed) + "\n", entries


if __name__ == "__main__":
    check = "--check" in sys.argv
    indexed, entries = generate(not check)
    if check:
        if TABLE.read_text() != indexed:
            raise SystemExit("Rebuild the field palettes with followers.py")
    else:
        OUT.mkdir(exist_ok=True, parents=True)
        page = (ROOT / "followers.html").read_text()
        payload = json.dumps(entries, ensure_ascii=False).replace("<", r"\u003c")
        (OUT / "index.html").write_text(page.replace("/*DATA*/", payload))
        TABLE.write_text(indexed)
        print(OUT / "index.html")
