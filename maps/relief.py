#!/usr/bin/env python3
"""Find climbs that lead nowhere in the ground solved from the map plans.

A flight is a hump when the ground beside its landing slopes back down within
a few steps. Climbing it changes nothing. Parallel slopes, which rejoin the
landing from the same low ground, are the expected alternative to a flight.

    python3 maps/relief.py                 list the humps
    python3 maps/relief.py --draw DIR      also draw each zone, brighter is higher
"""
import argparse
from collections import deque
import json
from pathlib import Path
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
# Steps a player takes on the landing before the ground may drop again.
MIN_WALK = 8
SIDES = [(0, -1), (0, 1), (1, 0), (-1, 0)]


def solved(plans=ROOT / "maps/plans"):
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "heights.json"
        result = subprocess.run([ROOT / "scripts/maps/kenon-map", "heights", plans, out], cwd=ROOT,
                                capture_output=True, text=True)
        if result.returncode:
            raise ValueError(result.stderr[-3000:])
        return {int(zone): data for zone, data in json.loads(out.read_text()).items()}


class Ground:
    def __init__(self, data):
        self.name = data["name"]
        self.width = data["width"]
        self.kinds = data["kinds"]
        self.cells = data["cells"]
        self.depth = len(self.cells) // self.width

    def index(self, x, z):
        return z * self.width + x if 0 <= x < self.width and 0 <= z < self.depth else None

    def uphill(self, i):
        """Direction in which a tile climbs, None on level ground."""
        sw, se, ne, nw = self.cells[i]
        if sw == se == ne == nw:
            return None
        if nw != sw:
            return (0, -1) if nw > sw else (0, 1)
        return (1, 0) if se > sw else (-1, 0)

    def walkable(self, i):
        return i is not None and self.kinds[i] in ".S"

    def flights(self):
        """Rectangles [x, z, width, depth] of stone steps."""
        seen, found = set(), []
        for i, kind in enumerate(self.kinds):
            if kind != "S" or i in seen:
                continue
            x, z = i % self.width, i // self.width
            w = next((n for n in range(self.width - x) if self.kinds[i + n] != "S"), self.width - x)
            h = 0
            while self.index(x, z + h) is not None and self.kinds[i + h * self.width] == "S":
                h += 1
            seen.update(i + b * self.width + a for b in range(h) for a in range(w))
            found.append([x, z, w, h])
        return found

    def drop(self, flight):
        """Walk from a landing to the nearest way down other than back south.

        Returns (steps, x, z), or None when the landing never comes down."""
        x, z, w, _ = flight
        queue, seen = deque(), set()
        for a in range(x, x + w):
            i = self.index(a, z - 1)
            if self.walkable(i):
                queue.append((i, 1))
                seen.add(i)
        while queue:
            i, steps = queue.popleft()
            a, b = i % self.width, i // self.width
            up = self.uphill(i)
            if up is not None:
                # Reached from its high side: the tile comes down.
                if up != (0, -1) and self.kinds[i] == ".":
                    return steps, a, b
                continue
            for dx, dz in SIDES:
                j = self.index(a + dx, b + dz)
                if j not in seen and self.walkable(j):
                    slope = self.uphill(j)
                    # Entering a further climb is not a drop.
                    if slope == (dx, dz):
                        continue
                    seen.add(j)
                    queue.append((j, steps + 1))
        return None


def humps(zones):
    for zone, data in sorted(zones.items()):
        ground = Ground(data)
        for flight in ground.flights():
            drop = ground.drop(flight)
            if drop and drop[0] < MIN_WALK:
                yield zone, ground.name, flight, drop


def draw(zones, folder):
    from PIL import Image, ImageDraw
    folder.mkdir(parents=True, exist_ok=True)
    for zone, data in zones.items():
        ground = Ground(data)
        top = max(2, max(max(c) for c, k in zip(ground.cells, ground.kinds) if k in ".S"))
        s = 10
        image = Image.new("RGB", (ground.width * s, ground.depth * s))
        pen = ImageDraw.Draw(image)
        for i, (cell, kind) in enumerate(zip(ground.cells, ground.kinds)):
            x, z = i % ground.width * s, i // ground.width * s
            t = sum(cell) / 4 / top
            colour = {"~": (30, 60, 150), "#": (45, 35, 30), "o": (20, 60, 30), "t": (200, 90, 60),
                      "S": (255, 40, 200)}.get(kind, (60 + int(195 * t), 200 - int(60 * t), 90 - int(90 * t)))
            pen.rectangle([x, z, x + s - 1, z + s - 1], fill=colour)
            up = ground.uphill(i)
            if kind == "." and up:
                pen.line([x + 5 - up[0] * 4, z + 5 - up[1] * 4, x + 5 + up[0] * 4, z + 5 + up[1] * 4],
                         fill=(255, 255, 255), width=2)
                pen.ellipse([x + 3 + up[0] * 3, z + 3 + up[1] * 3, x + 6 + up[0] * 3, z + 6 + up[1] * 3],
                            fill=(255, 0, 0))
        for n in range(0, ground.width, 8):
            pen.text((n * s, 0), str(n), fill="white")
        for n in range(8, ground.depth, 8):
            pen.text((0, n * s), str(n), fill="white")
        image.save(folder / f"{zone}.png")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--draw", type=Path, metavar="DIR")
    args = parser.parse_args()
    zones = solved()
    if args.draw:
        draw(zones, args.draw)
    found = list(humps(zones))
    for zone, name, [x, z, w, h], (steps, a, b) in found:
        print(f"{zone} {name}: flight ({x}, {z}) {w}x{h} drops after {steps} steps at ({a}, {b})")
    print(f"{len(zones)} zones with relief, {len(found)} humps")
    return bool(found)


if __name__ == "__main__":
    sys.exit(main())
