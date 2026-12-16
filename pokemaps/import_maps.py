# /// script
# dependencies = ["httpx[http2]", "pillow"]
# ///
"""Build the offline atlas from PokéMaps' public tile indexes."""

import json
import re
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import httpx
import interiors
from PIL import Image

ROOT = Path(__file__).resolve().parent / "atlas"
SITE = "https://pokemaps.net"
client = httpx.Client(base_url=SITE, http2=True, timeout=30, follow_redirects=True)


def fetch(path):
    for attempt in range(4):
        try:
            return client.get(path).raise_for_status().content
        except httpx.HTTPError:
            if attempt == 3:
                raise
            time.sleep(2**attempt)


def download(job):
    region, x, y, filename = job
    dest = ROOT / region / f"{x}-{y}.webp"
    if dest.exists() and dest.stat().st_size > 12:
        return
    data = fetch(f"/assets/maps/{region}/tiles/large/{filename}")
    if data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        raise ValueError(f"Invalid image {filename}")
    temp = dest.with_suffix(".part")
    temp.write_bytes(data)
    temp.replace(dest)


def overview(region, source, jobs):
    cols, rows = map(
        int, re.search(r"logicalGrid:{columns:(\d+),rows:(\d+)", source).groups()
    )
    side = int(re.search(r"tileSize:{width:(\d+)", source.split('size:"large"')[1])[1])
    cell = 1920 // max(cols, rows)
    preview = Image.new("RGBA", (cols * cell, rows * cell))
    positions = []
    for _, x, y, _ in jobs:
        path = ROOT / region / f"{x}-{y}.webp"
        with Image.open(path) as tile:
            if tile.size != (side, side):
                raise ValueError(f"Unexpected dimensions for {path}")
            preview.paste(
                tile.resize((cell, cell), Image.Resampling.LANCZOS),
                (x * cell, y * cell),
            )
        positions.append(y * cols + x)
    preview.save(ROOT / region / "preview.webp", quality=90)
    return {"cols": cols, "rows": rows, "side": side, "positions": positions}


def asset(source, prefix):
    name = re.search(prefix + r"-[\w-]+\.js", source)[0]
    return fetch("/assets/" + name).decode()


def main():
    index = asset(fetch("/").decode(), "index")
    payload = asset(index, "map-payloads")
    catalog = {}
    with ThreadPoolExecutor(max_workers=6) as pool:
        for name in sorted(set(re.findall(r"tile-data-[\w-]+\.js", payload))):
            source = fetch("/assets/" + name).decode()
            region = re.search(r'mapId:"([\w-]+)"', source)[1]
            if region in ("gen3-orre", "gen6-oras-hoenn"):
                continue
            large = source.split('size:"large"')[1].split("]}")[0]
            jobs = [
                (region, int(x), int(y), file + ".webp")
                for x, y, file in re.findall(
                    r'gridX:(\d+),gridY:(\d+),fileName:"(\w+)\.png"', large
                )
            ]
            print(region, len(jobs), flush=True)
            (ROOT / region).mkdir(parents=True, exist_ok=True)
            if not jobs or len(jobs) != large.count("fileName:"):
                raise ValueError(f"Incomplete tile index for {region}")
            list(pool.map(download, jobs))
            catalog[region] = overview(region, source, jobs)
    if len(catalog) != 17:
        raise ValueError("Check the current map list on PokéMaps")
    (ROOT / "sea.png").write_bytes(fetch("/assets/maps/gen7-alola/sea.png"))
    (ROOT / "catalog.js").write_text("window.atlas = " + json.dumps(catalog) + ";\n")
    interiors.build(payload, ROOT, fetch, download)


if __name__ == "__main__":
    main()
