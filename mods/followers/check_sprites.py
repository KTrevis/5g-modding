"""Check the installed follower poses against a local SpriteCollab checkout."""
from collections import Counter
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

from PIL import Image, ImageChops

ROOT = Path(__file__).resolve().parent


def check(source):
    sources = {}
    for line in (ROOT / "credits.tsv").read_text().splitlines()[1:]:
        name, path, *_ = line.split("\t")
        sources[name] = source / path
    counts = Counter()
    codes = set()
    for line in (ROOT / "eidos/tables/overworld.txt").read_text().splitlines():
        code, _, name, *_ = line.split()
        assert code not in codes, code
        codes.add(code)
        path = sources[name]
        action = path.name.split("-")[0]
        anim = ET.parse(path.parent / "AnimData.xml").find(f".//Anim[Name='{action}']")
        w, h = (int(anim.findtext(key)) for key in ("FrameWidth", "FrameHeight"))
        src = Image.open(path).convert("RGBA")
        dst = Image.open(ROOT / name).convert("RGBA")
        cw, ch = dst.width // 3, dst.height // 4
        assert (cw, ch) in {(32, 32), (64, 64), (96, 80)}
        counts[cw, ch] += 1
        n = src.width // w
        for row, direction in enumerate((4, 0, 6, 2)):
            for col, phase in enumerate((0, n // 4, n * 3 // 4)):
                x, y = phase * w, direction % (src.height // h) * h
                ref = src.crop((x, y, x + w, y + h))
                tile = dst.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch))
                assert ref.getbbox() and tile.getbbox(), (name, row, col)
                ref = ref.crop(ref.getbbox())
                tile = tile.crop(tile.getbbox())
                assert ref.size == tile.size, (name, row, col)
                # RGB can be quantized for the 15-colour palette. Every
                # opaque and transparent pixel must retain its position.
                assert ImageChops.difference(ref, tile).getchannel("A").getbbox() is None, (name, row, col)
    print(f"{len(codes) * 12} poses verified", dict(counts))


if __name__ == "__main__":
    check(Path(sys.argv[1]))
