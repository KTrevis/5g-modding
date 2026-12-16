"""Read the public interior indexes as data, without executing remote code."""

import json
import re
from concurrent.futures import ThreadPoolExecutor


def parse(source):
    source = re.sub(
        r"""JSON.parse\('([^']+)'\)""",
        lambda m: re.sub(r'"(\w+)":', r"\1:", m[1]),
        source,
    )
    grids = {
        key: (int(x), int(y))
        for key, x, y in re.findall(r"([\w$]+)=\{columns:(\d+),rows:(\d+)\}", source)
    }
    sizes = {
        key: (int(x), int(y))
        for key, x, y in re.findall(r"([\w$]+)=\{width:(\d+),height:(\d+)\}", source)
    }
    variants = dict(re.findall(r'([\w$]+)=\[(\{size:"large".*?\]\})', source))
    configs = {
        key: (grid, tiles, native)
        for key, grid, tiles, native in re.findall(
            r"([\w$]+)=\{logicalGrid:([\w$]+),tileVariants:([\w$]+)(?:,nativePx:([\w$]+))?",
            source,
        )
    }
    rooms = {}
    for key, label, x, y in re.findall(
        r'\{id:"([\w-]+)",label:"([^"]+)",[^{}]*anchor:\{coord:\[([\d.-]+),([\d.-]+)\]',
        source,
    ):
        rooms[key] = {"label": label, "x": float(x), "y": float(y), "levels": {}}
    jobs = []
    # Hoenn also includes older fallback definitions. Keep the generated
    # levels, including the shared B1F plan for both Granite Cave entrances.
    for key, level, label, config in re.findall(
        r'\w+\("([\w-]+)","([\w-]+)","([^"]+)",([\w$]+)', source
    ):
        if level in rooms[key]["levels"] or level == "b1f-e" and key == "granite-cave":
            continue
        grid, tiles, native = configs[config]
        cols, rows = grids[grid]
        variant = variants[tiles]
        w, h = map(
            int, re.search(r"tileSize:\{width:(\d+),height:(\d+)", variant).groups()
        )
        width, height = sizes.get(native, (cols * w, rows * h))
        positions = []
        for x, y, file in re.findall(
            r'gridX:(\d+),gridY:(\d+),fileName:"([\w-]+)\.png"', variant
        ):
            positions.append(int(y) * cols + int(x))
            jobs.append((key, level, x, y, file + ".webp"))
        if not positions or len(positions) != variant.count("fileName:"):
            raise ValueError(variant[:190])
        rooms[key]["levels"][level] = {
            "label": label,
            "cols": cols,
            "rows": rows,
            "side": w,
            "tileHeight": h,
            "width": width,
            "height": height,
            "positions": positions,
        }
    if not rooms or any(not r["levels"] for r in rooms.values()):
        raise ValueError("Missing interior plans")
    return rooms, jobs


def build(payload, root, fetch, download):
    catalog = {}
    with ThreadPoolExecutor(max_workers=6) as pool:
        for name in sorted(
            set(re.findall(r"interiors(?:\.generated)?-[\w-]+\.js", payload))
        ):
            source = fetch("/assets/" + name).decode()
            region = re.search(r'scope:"([\w-]+)"', source)[1]
            if not (root / region).exists():
                continue
            catalog[region], jobs = parse(source)
            print(region, len(catalog[region]), len(jobs), flush=True)
            tasks = []
            for key, level, x, y, file in jobs:
                path = f"{region}/interiors/{key}/{level}"
                (root / path).mkdir(parents=True, exist_ok=True)
                tasks.append((path, x, y, file))
            list(pool.map(download, tasks))
    if len(catalog) != 10:
        raise ValueError("Check the current interior indexes on PokéMaps")
    (root / "interiors.js").write_text(
        "window.interiors = " + json.dumps(catalog) + ";\n"
    )
