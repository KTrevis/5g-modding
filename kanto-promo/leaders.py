"""Decode the mod's actual VS and battle graphics for the Remotion timeline."""
from pathlib import Path
import json
import subprocess
import struct
import sys
import shutil
from PIL import Image

sys.path.insert(0, "../aletheia/tools/assets")
from narc import decompress_lz11

out = Path("public/local")
archive = Path("../mods/kanto/a")
vs = archive / "1/8/0"
battle = archive / "0/7/2"
subprocess.run(["../game-assets", "catalog"], check=True)
catalog = Path("../extract/heartgold/catalog")
sheets = {row["label"]: catalog / row["image"]
          for row in json.loads((catalog / "index.json").read_text())
          if row["category"] == "overworld" and row.get("label")}
out.mkdir(parents=True, exist_ok=True)


def decode(source, index, palette, width, height, name):
    tiles = decompress_lz11((source / str(index)).read_bytes())[48:]
    colors = struct.unpack_from("<16H", (source / str(palette)).read_bytes(), 40)
    rgba = [tuple(round(((c >> k) & 31) * 255 / 31) for k in (0, 5, 10))
            + (255 if i else 0,) for i, c in enumerate(colors)]
    sprite = Image.new("RGBA", (width, height))
    for y in range(height):
        for x in range(width):
            p = 32 * (width // 8 * (y // 8) + x // 8) + 4*(y % 8) + x % 8 // 2
            sprite.putpixel((x, y), rgba[(tiles[p] >> (4*(x % 2))) & 15])
    sprite.crop(sprite.getbbox()).save(out / name)


for i, (face, graphic, sheet, badge) in enumerate(zip(
    [4, 6, 8, 9, 7, 11, 12, 10],
    [94, 11, 20, 21, 19, 23, 53, 22],
    "brock-hgss misty lt-surge erika koga sabrina blaine giovanni".split(),
    "Boulder Cascade Thunder Rainbow Soul Marsh Volcano Earth".split(),
)):
    decode(vs, face, face + 22, 128, 64, f"vs{i}.png")
    decode(battle, graphic*8, graphic*8+7, 80, 80, f"pose{i}.png")
    # The catalog has four directions per phase. Remotion uses three phases per direction.
    walk = Image.new("RGBA", (96, 128))
    with Image.open(sheets[sheet]) as source:
        for phase in range(3):
            for direction in range(4):
                x, y = 32 * direction, 32 * phase
                walk.paste(source.crop((x, y, x + 32, y + 32)), (y, x))
    walk.save(out / f"walk{i}.png")
    shutil.copyfile(f"../maps/badges/kanto/{badge}.png", out / f"badge{i}.png")
