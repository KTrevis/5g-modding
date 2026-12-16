# /// script
# requires-python = ">=3.10"
# dependencies = ["pillow>=10"]
# ///
"""Inspect the offline atlas without a browser. Coordinates are native pixels."""

import argparse
import json
import os
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
ATLAS = Path(os.environ.get("POKEMAPS_ATLAS", ROOT / "atlas"))


def read_data(path, name):
    text = path.read_text(encoding="utf-8").strip()
    return json.loads(text.removeprefix(f"window.{name} = ").removesuffix(";"))


def dimensions(plan):
    return (
        plan.get("width", plan["cols"] * plan["side"]),
        plan.get("height", plan["rows"] * plan["side"]),
    )


def bounds(value, plan):
    w, h = dimensions(plan)
    if value is None:
        return 0, 0, w, h
    try:
        x, y, right, bottom = map(int, value.split(","))
    except ValueError:
        raise ValueError("Format attendu : --bounds x0,y0,x1,y1") from None
    if not (0 <= x < right <= w and 0 <= y < bottom <= h):
        raise ValueError(f"Rectangle vide ou hors carte ({w} × {h} px)")
    return x, y, right, bottom


def entries(rooms, side, box):
    left, top, right, bottom = box
    result = []
    for key, room in rooms.items():
        x, y = round(room["x"] * side), round(room["y"] * side)
        if left <= x < right and top <= y < bottom:
            levels = [
                {"id": k, "name": v["label"], "size": dimensions(v)}
                for k, v in room["levels"].items()
            ]
            result.append(
                {
                    "id": key,
                    "name": room["label"],
                    "anchor": [x, y],
                    "offset": [x - left, y - top],
                    "levels": levels,
                }
            )
    return result


def background(color, size, origin, side, scale):
    if not color.startswith("url("):
        return Image.new("RGBA", size, None if color == "transparent" else color)
    image = Image.new("RGBA", size)
    with Image.open(ATLAS / "sea.png") as sea:
        step = max(1, round(side * scale / 2))
        origin = tuple(round(v * scale) for v in origin)
        water = sea.resize((step, step))
        for y in range(-(origin[1] % step), size[1], step):
            for x in range(-(origin[0] % step), size[0], step):
                image.paste(water, (x, y))
    return image


def render(folder, plan, box, color, overview):
    left, top, right, bottom = box
    w, h = right - left, bottom - top
    scale = min(1, 1600 / max(w, h)) if overview else 1
    if w * h * scale**2 > 32_000_000:
        raise ValueError("Zone trop grande. Utiliser --overview ou réduire --bounds.")
    size = max(1, round(w * scale)), max(1, round(h * scale))
    tw = plan["side"]
    th = plan.get("tileHeight", tw)
    image = background(color, size, (left, top), tw, scale)
    for pos in plan["positions"]:
        row, col = divmod(pos, plan["cols"])
        x, y = col * tw, row * th
        x0, y0 = max(left, x), max(top, y)
        x1, y1 = min(right, x + tw), min(bottom, y + th)
        if x1 <= x0 or y1 <= y0:
            continue
        dest = round((x0 - left) * scale), round((y0 - top) * scale)
        target = (
            round((x1 - left) * scale) - dest[0],
            round((y1 - top) * scale) - dest[1],
        )
        if min(target) < 1:
            continue
        with Image.open(folder / f"{col}-{row}.webp") as tile:
            crop = tile.crop((x0 - x, y0 - y, x1 - x, y1 - y)).convert("RGBA")
            if target != crop.size:
                crop = crop.resize(target, Image.Resampling.LANCZOS)
            image.alpha_composite(crop, dest)
    return image


def grid(image, box, step):
    draw = ImageDraw.Draw(image, "RGBA")
    left, top, right, bottom = box
    for axis, (start, end) in enumerate(((left, right), (top, bottom))):
        for v in range((-start) % step, end - start, step):
            line = (0, v, image.width, v) if axis else (v, 0, v, image.height)
            draw.line(line, fill=(255, 80, 40, 170))
            if (start + v) % (step * max(1, 64 // step)) == 0:
                draw.text(
                    (2, v + 2) if axis else (v + 2, 2),
                    str(start + v),
                    fill="white",
                    stroke_width=1,
                    stroke_fill="black",
                )


def capture(args, region, rooms, style):
    plan = region
    folder = ATLAS / args.region
    color = style[2] if len(style) > 2 else "transparent"
    result = {"region": args.region}
    if args.interior:
        if args.with_interiors:
            raise ValueError("--with-interiors nécessite une zone extérieure")
        if args.interior not in rooms:
            raise ValueError("Lieu inconnu. Consulter la commande interiors.")
        levels = rooms[args.interior]["levels"]
        level = args.floor or next(iter(levels))
        if level not in levels:
            raise ValueError("Étages disponibles : " + ", ".join(levels))
        plan = levels[level]
        color = "transparent"
        folder = folder / "interiors" / args.interior / level
        result.update(interior=args.interior, floor=level)
    elif args.floor:
        raise ValueError("--floor nécessite --interior")
    box = bounds(args.bounds, plan)
    if args.grid is not None and (args.grid < 1 or args.overview):
        raise ValueError("--grid exige un pas positif et une image native")
    image = render(folder, plan, box, color, args.overview)
    out = args.out or Path(tempfile.mkdtemp(prefix="pokemaps-"))
    out = out.resolve()
    out.mkdir(parents=True, exist_ok=True)
    image.save(out / "map.png")
    result.update(
        bounds=box,
        size=image.size,
        image=str(out / "map.png"),
        native_size=dimensions(plan),
        overview=args.overview,
    )
    if args.grid:
        grid(image, box, args.grid)
        image.save(out / "grid.png")
        result.update(grid=str(out / "grid.png"), grid_step=args.grid)
    if not args.interior:
        result["interiors"] = entries(rooms, plan["side"], box)
        if args.with_interiors:
            for room in result["interiors"]:
                for level in room["levels"]:
                    directory = folder / "interiors" / room["id"] / level["id"]
                    data = rooms[room["id"]]["levels"][level["id"]]
                    preview = render(
                        directory, data, bounds(None, data), "transparent", True
                    )
                    dest = out / "interiors" / room["id"] / (level["id"] + ".png")
                    dest.parent.mkdir(parents=True, exist_ok=True)
                    preview.save(dest)
                    level.update(image=str(dest), image_size=preview.size)
    result["manifest"] = str(out / "manifest.json")
    (out / "manifest.json").write_text(
        json.dumps(result, ensure_ascii=False, indent=2) + "\n"
    )
    return result


def run(args):
    if not all((ATLAS / name).is_file() for name in ("catalog.js", "interiors.js")):
        raise ValueError(
            "Atlas absent ou incomplet. Exécuter uv run pokemaps/import_maps.py"
        )
    catalog = read_data(ATLAS / "catalog.js", "atlas")
    rooms = read_data(ATLAS / "interiors.js", "interiors")
    styles = read_data(ROOT / "regions.js", "regions")

    def info(key):
        return {
            "id": key,
            "name": styles[key][0],
            "game": styles[key][1],
            "size": dimensions(catalog[key]),
            "interiors": len(rooms.get(key, {})),
        }

    if args.command == "regions":
        return [info(key) for key in sorted(catalog)]
    if args.region not in catalog:
        raise ValueError("Région inconnue. Consulter la commande regions.")
    region = catalog[args.region]
    places = rooms.get(args.region, {})
    if args.command == "info":
        return {
            **info(args.region),
            "tile_px": region["side"],
            "tile_grid": [region["cols"], region["rows"]],
        }
    if args.command == "interiors":
        return entries(places, region["side"], bounds(args.bounds, region))
    return capture(args, region, places, styles[args.region])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    commands.add_parser("regions", help="Lister les cartes locales")
    for name in ("info", "interiors"):
        cmd = commands.add_parser(name)
        cmd.add_argument("region")
    cmd = commands.add_parser(
        "screenshot", help="Exporter une capture PNG et ses métadonnées"
    )
    cmd.add_argument("region")
    for sub in (commands.choices["interiors"], cmd):
        sub.add_argument(
            "--bounds", metavar="X0,Y0,X1,Y1", help="Pixels natifs, fin exclue"
        )
    cmd.add_argument(
        "--overview", action="store_true", help="Aperçu de 1600 px maximum"
    )
    cmd.add_argument("--interior", help="Identifiant du lieu")
    cmd.add_argument("--floor", help="Identifiant de l’étage, sinon premier plan")
    cmd.add_argument(
        "--with-interiors", action="store_true", help="Inclure les aperçus des salles"
    )
    cmd.add_argument(
        "--grid", type=int, metavar="PX", help="Ajouter une copie quadrillée"
    )
    cmd.add_argument(
        "--out", type=Path, help="Dossier de sortie, temporaire par défaut"
    )
    args = parser.parse_args()
    try:
        print(json.dumps(run(args), ensure_ascii=False))
    except (ValueError, OSError) as exc:
        print(json.dumps({"error": str(exc)}, ensure_ascii=False), file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
