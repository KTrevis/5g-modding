"""Convert SpriteCollab field animations to Black's 12-frame billboard layout."""
from pathlib import Path
import sys
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = Path(__file__).resolve().parent


def sheet(folder, action):
    anim = ET.parse(folder / "AnimData.xml").find(f".//Anim[Name='{action}']")
    w, h = (int(anim.findtext(key)) for key in ("FrameWidth", "FrameHeight"))
    src = Image.open(folder / f"{action}-Anim.png").convert("RGBA")
    count, rows = src.width // w, src.height // h
    assert rows in (1, 8) and src.size == (count*w, rows*h)
    frames = []
    for row in (4, 0, 6, 2):  # north, south, west, east
        y = row % rows * h
        for index in (0, count // 4, 3 * count // 4):
            x = index * w
            frames.append(src.crop((x, y, x + w, y + h)))
    # Keep one origin and scale across the cycle, including airborne frames.
    boxes = [frame.getbbox() for frame in frames]
    left, top = min(b[0] for b in boxes), min(b[1] for b in boxes)
    right, bottom = max(b[2] for b in boxes), max(b[3] for b in boxes)
    width, height = right - left, bottom - top
    cw, ch = next((x, y) for x, y in ((32, 32), (64, 64), (96, 80))
                  if width <= (28 if x == 32 else x) and height <= y)
    out = Image.new("RGBA", (3 * cw, 4 * ch))
    for i, frame in enumerate(frames):
        pic = frame.crop((left, top, right, bottom))
        out.paste(pic, (cw * (i % 3) + (cw - width) // 2, ch * (i // 3) + ch - height))
    if out.getcolors(16) is None:
        alpha = out.getchannel("A")
        out = out.convert("RGB").quantize(15).convert("RGBA")
        out.putalpha(alpha)
    return out


def main(source):
    names = {}
    for line in (source / "credit_names.txt").read_text().splitlines():
        name, key, *_ = line.split("\t")
        names[key] = name or key
    lines, credits = [], ["file\tsource\tartist\tlicense"]
    (ROOT / "sprites").mkdir(exist_ok=True)
    for shiny in (False, True):
        for species in range(1, 650):
            folder = source / "sprite" / f"{species:04}"
            if shiny:
                folder = folder / "0000/0001"
            # Diglett and Dugtrio only show moving dirt during Walk.
            walk = species not in (50, 51) and (folder / "Walk-Anim.png").exists()
            action = "Walk" if walk else "Idle"
            if not (folder / f"{action}-Anim.png").exists():
                print("Missing", folder)
                continue
            code = (0x3C00 if shiny else 0x3800) + species
            variant = "shiny" if shiny else "normal"
            name = f"sprites/{species:04}-{variant}.png"
            sheet(folder, action).save(ROOT / name)
            lines.append(f"0x{code:X} = {name} like 180 follower {species} {variant}")
            for line in (folder / "credits.txt").read_text().splitlines():
                _, key, status, license_id, actions = line.split("\t")
                if status == "CUR" and (actions == '"' or action in actions.split(",")):
                    credits.append(f"{name}\t{folder.relative_to(source)}/{action}-Anim.png\t{names.get(key, key)}\t{license_id}")
    (ROOT / "eidos/tables/overworld.txt").write_text("\n".join(lines) + "\n")
    (ROOT / "credits.tsv").write_text("\n".join(dict.fromkeys(credits)) + "\n")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
