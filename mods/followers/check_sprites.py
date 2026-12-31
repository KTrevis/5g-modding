"""Check every declared follower sheet against the engine's limits and its credits."""
from collections import Counter
from pathlib import Path
from hashlib import sha256
import json
import struct

from PIL import Image

ROOT = Path(__file__).resolve().parent


def check_pack():
    job = json.loads((ROOT.parents[1] / "updates/generators/recipes.json").read_text())["followers"]
    assert job["inputs"] == ["black/data/a/0/4/9", "black/data/a/0/0/4"]
    pack = (ROOT / job["output"]).read_bytes()
    assert sha256(pack).hexdigest() == job["sha256"]
    offsets = struct.unpack_from("<494I", pack)
    assert offsets[0] == 494 * 4 and offsets[-1] == len(pack)
    for species, (start, end) in enumerate(zip(offsets, offsets[1:]), 1):
        stride, remainder = divmod(end-start-64, 8)
        assert not remainder and stride in (512, 2048), species
        for frame in range(8):
            pos = start + stride * frame
            assert any(pack[pos:pos+stride]), (species, frame)
    return job["output"]


def check():
    archive = check_pack()
    credited = {line.split("\t")[0] for line in (ROOT / "credits.tsv").read_text().splitlines()[1:]}
    counts, codes, names, cells = Counter(), set(), set(), {}
    for line in (ROOT / "eidos/tables/overworld.txt").read_text().splitlines():
        code, _, name, _, like, _, species, variant, *formats = line.split()
        assert int(code, 16) == (0x3C00 if variant == "shiny" else 0x3800) + int(species), line
        assert 1 <= int(species) <= 649 and variant in ("normal", "shiny"), line
        assert like == "180" and code not in codes, line
        codes.add(code)
        if int(species) <= 493:
            assert name == archive and formats == ["hgss"], line
            continue
        assert not formats, line
        assert name == f"sprites/{int(species):04}-{variant}.png" and name in credited, line
        names.add(name)
        image = Image.open(ROOT / name).convert("RGBA")
        cell = image.width // 3, image.height // 4
        assert cell in {(32, 32), (64, 64), (96, 80)}, (name, cell)
        cells[species, variant] = cell
        counts[cell] += 1
        assert set(image.getchannel("A").tobytes()) <= {0, 255}, name
        colours = {tuple(c >> 3 for c in p[:3]) for _, p in image.getcolors(1 << 16) if p[3]}
        assert len(colours) <= 15, (name, len(colours))
        for i in range(12):
            x, y = i % 3 * cell[0], i // 3 * cell[1]
            assert image.crop((x, y, x + cell[0], y + cell[1])).getbbox(), (name, i)
    assert len(codes) == 1298 and len(names) == 312
    assert names == credited == {f"sprites/{p.name}" for p in (ROOT / "sprites").glob("*.png")}
    print(f"493 Black entries and {len(names)} PNG sheets verified", dict(counts))


if __name__ == "__main__":
    check()
