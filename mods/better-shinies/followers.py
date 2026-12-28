"""Build the field colour table and a self-contained review page from the same palettes."""
import base64
import io
import json
import sys

from PIL import Image

from preview import ROOT, catalog, open_archive, palette, pose

OUT = ROOT.parents[1] / "build-atlas/shinies/followers"
TABLE = ROOT.parent / "quality-of-life" / "eidos/tables/overworld-colours.txt"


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


def crop_sheet(sheet):
    """Remove transparent padding in the viewer only, keeping a stable walk origin."""
    w, h = sheet.width // 3, sheet.height // 4
    frames = [sheet.crop((x*w, y*h, (x+1)*w, (y+1)*h)) for y in range(4) for x in range(3)]
    left, top, right, bottom = zip(*(f.getbbox() for f in frames))
    box = min(left), min(top), max(right), max(bottom)
    w, h = box[2] - box[0], box[3] - box[1]
    result = Image.new("RGBA", (3*w, 4*h))
    for j, frame in enumerate(frames):
        result.paste(frame.crop(box), (j % 3 * w, j // 3 * h))
    return result


def encoded(image):
    buf = io.BytesIO()
    image.save(buf, format="PNG")
    return base64.b64encode(buf.getvalue()).decode()


def generate(review=True):
    archive = open_archive()
    text = (ROOT / "palettes.json").read_text()
    catalog(text)
    slots = json.loads((ROOT / "follower-slots.json").read_text())
    lines, entries = [], []
    for rule in json.loads(text):
        i = rule["species"]
        colors = palette(archive, 20 * i + 19)
        for key, value in rule["colors"].items():
            if isinstance(value, list):
                value = palette(archive, 20 * value[0] + 19)[value[1]]
            colors[int(key)] = value
        colors = [pack(bytes.fromhex(c[1:])) for c in colors]
        sheet = Image.open(ROOT.parent / "followers/sprites" / f"{i:04}-shiny.png").convert("RGBA")
        visible = {pack(c) for _, c in sheet.getcolors() if c[3]}
        mapping = {}
        for src, slot in slots[str(i)].items():
            key = int(src, 16)
            if key not in visible or not 1 <= slot <= 15:
                raise ValueError(f"{i}: invalid field colour {src} or battle slot {slot}")
            if colors[slot] != key:
                mapping[key] = colors[slot]
        if not mapping or len(mapping) > 15:
            raise ValueError(f"{i}: expected 1–15 colour changes")
        lines.append(f"{0x3C00+i:04X} " + " ".join(f"{k:04X}={v:04X}" for k, v in mapping.items()))
        if review:
            lookup = {c: unpack(mapping.get(pack(c), pack(c))) if c[3] else c
                      for _, c in sheet.getcolors()}
            pixels = sheet.get_flattened_data() if hasattr(sheet, "get_flattened_data") else sheet.getdata()
            sheet.putdata([lookup[c] for c in pixels])
            sheet = crop_sheet(sheet)
            views = battle(archive, i, [(0, 0, 0, 0)] + [unpack(c) for c in colors[1:]])
            entries.append([i, rule["name"], *map(encoded, views), encoded(sheet),
                            sheet.width // 3, sheet.height // 4])
    if set(slots) != {str(r["species"]) for r in json.loads(text)}:
        raise ValueError("Field and battle catalogues differ")
    return "\n".join(lines) + "\n", entries


if __name__ == "__main__":
    check = "--check" in sys.argv
    table, entries = generate(not check)
    if check:
        if TABLE.read_text() != table:
            raise SystemExit("Rebuild the field palettes with followers.py")
    else:
        OUT.mkdir(exist_ok=True, parents=True)
        page = (ROOT / "followers.html").read_text()
        payload = json.dumps(entries, ensure_ascii=False).replace("<", r"\u003c")
        (OUT / "index.html").write_text(page.replace("/*DATA*/", payload))
        TABLE.write_text(table)
        print(OUT / "index.html")
