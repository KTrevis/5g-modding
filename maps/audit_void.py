"""Find exposed outdoor tiles in Kanto and check the wide field view in Eidos."""
import argparse
from collections import defaultdict, deque
import json
import os
from pathlib import Path
import subprocess
import time

ROOT = Path(__file__).resolve().parents[1]
MAPS = ROOT / "maps"
MIN_PERCENT = 0.2
# mods/kanto/systems/travel/old_piers.lua redirects old saves to the integrated town piers.
RETIRED_PIERS = {804, *range(819, 828)}


def outdoor(plan):
    if plan["zone"] in RETIRED_PIERS or "rows" not in plan:
        return False
    if "cave_palette" in plan or "ice_cave" in plan:
        return False
    if plan.get("hgss_land", {}).get("bank") in (27, 48):  # Gift shop and Magnet Train interiors
        return False
    if plan.get("hgss_land", {}).get("indoor"):
        return False
    return not ("hgss_land" in plan and any("cave_floor" in row for row in plan["rows"]))


def reachable(tiles, seeds):
    queue = deque(seeds)
    seen = set()
    while queue:
        pos = x, z = queue.popleft()
        if pos not in tiles or pos in seen:
            continue
        seen.add(pos)
        queue.extend(((x-1, z), (x+1, z), (x, z-1), (x, z+1)))
    return seen


def exposures(x, z, blocks):
    """Check all eight adjacent chunks, including a missing diagonal at a junction."""
    bx, dx = divmod(x, 32)
    bz, dz = divmod(z, 32)
    for i, side, w in [(-1, "W", 11-dx), (0, "", 11), (1, "E", dx-20)]:
        for j, end, h in [(-1, "N", 7-dz), (0, "", 7), (1, "S", dz-25)]:
            if w > 0 and h > 0 and (bx+i, bz+j) not in blocks:
                yield end + side, w*h


def candidates():
    # Load the ROM-backed reader only for map scans. Image checks work without a ROM.
    if __package__:
        from .audit_people import WATER, tile
    else:
        from audit_people import WATER, tile
    plans = {}
    for path in (MAPS / "plans").glob("*.json"):
        plan = json.loads(path.read_text())
        plans[plan["zone"]] = plan
    matrices = defaultdict(list)
    for zone in json.loads((MAPS / "zones.json").read_text()):
        if outdoor(plans[zone["zone"]]):
            matrices[zone["matrix"]].append(zone)
    for zones in matrices.values():
        blocks = set()
        tiles = {}
        seeds = []
        for zone in zones:
            key = zone["zone"]
            plan = plans[key]
            ox, oz = zone["origin_x"], zone["origin_z"]
            cols = len(plan["rows"][0]) // 32
            for index, chunk in enumerate(plan["chunks"]):
                if not chunk:
                    continue
                left, top = ox + index % cols * 32, oz + index // cols * 32
                blocks.add((left//32, top//32))
                for z in range(top, top+32):
                    for x in range(left, left+32):
                        ground = tile(key, x, z)
                        if ground and not ground[1] and ground[2] == key:
                            tiles[x, z] = zone, ground[0] in WATER
            for x, z in [plan["spawn"], *(warp["at"] for warp in plan.get("warps", []))]:
                seeds.append((ox+x, oz+z))
        # Imported scenery may stop inside an occupied chunk. Keep a northern
        # control point even when the matrix has no exposed boundary nearby.
        controls = {}
        exposed = set()
        for x, z in sorted(reachable(tiles, seeds), key=lambda pos: (pos[1], pos[0])):
            sides = list(exposures(x, z, blocks))
            zone, surf = tiles[x, z]
            key = zone["zone"]
            if not sides and key in controls:
                continue
            point = dict(zone=key, name=zone["name"], x=x-zone["origin_x"],
                         z=z-zone["origin_z"], matrix_x=x, matrix_z=z, surf=surf,
                         edges=dict(sides))
            controls.setdefault(key, point)
            if sides:
                exposed.add(key)
                yield point
        for key, point in controls.items():
            if key not in exposed:
                yield point


def sample(points):
    """Keep the most exposed tile per chunk, side and travel mode."""
    groups = defaultdict(list)
    for point in points:
        if not point["edges"]:
            yield point
            continue
        for edge, score in point["edges"].items():
            key = point["zone"], point["matrix_x"]//32, point["matrix_z"]//32, edge, point["surf"]
            groups[key].append((score, point))
    seen = set()
    for group in groups.values():
        best = max(score for score, _ in group)
        ties = [p for score, p in group if score == best]
        p = ties[len(ties)//2]
        key = p["zone"], p["x"], p["z"]
        if key not in seen:
            seen.add(key)
            yield p


def inspect_image(path):
    from PIL import Image
    with Image.open(path) as image:
        # Discard the HUD and sample at a fixed size on desktop and phone.
        image = image.convert("RGB").resize((400, 180), Image.Resampling.NEAREST)
        field = image.crop((0, 9, 400, 180))
        pixels = field.get_flattened_data() if hasattr(field, "get_flattened_data") else field.getdata()
    # Gatehouses have large black entrances. Only a shutter runs to the edge.
    black = {(i % 400, i // 400) for i, rgb in enumerate(pixels) if max(rgb) < 3}
    if len(black) > len(pixels)*0.02:
        border = [(x, y) for x, y in black if x in (0, 399) or y in (0, 170)]
        if len(reachable(black, border)) > len(pixels)*0.02:
            return None
    # The desktop clear colour is #421894. The mobile vignette darkens it.
    purple = {(i % 400, i // 400) for i, (r, g, b) in enumerate(pixels)
              if 70 <= b <= 185 and .34*b <= r <= .49*b and .09*b <= g <= .26*b}
    border = [(x, y) for x, y in purple if x in (0, 399) or y in (0, 170)]
    return round(100 * len(reachable(purple, border)) / len(pixels), 2)


def capture(points, output, mod):
    env = dict(os.environ, EIDOS_WINDOW_SIZE="1000x446", EIDOS_FAST_FORWARD="max")

    def ctl(*args):
        reply = subprocess.run([ROOT / "scripts/game/eidosctl", *args], cwd=ROOT, env=env, text=True, capture_output=True)
        if reply.returncode:
            raise RuntimeError(reply.stdout or reply.stderr)
        return json.loads(reply.stdout)["result"]

    session = ctl("--timeout", "180", "start")["id"]

    def game(*args):
        return ctl("--session", session, "--mod", mod, *args)

    try:
        # The launcher starts in a hidden single-screen window on a disposable save.
        deadline = time.monotonic() + 60
        while True:
            states = game("mods", "list")
            state = next((s for s in states if s["namespace"] == mod), None)
            if state and state["live"]:
                break
            if (state and state["error"]) or time.monotonic() >= deadline:
                raise RuntimeError(f"Expected live {mod}, observed {state}")
        for p in points:
            zone, x, z = p["zone"], p["matrix_x"], p["matrix_z"]
            game("wait", "Mod.Game.FieldReady()")
            if not game("eval", f"return Mod.Game.Warp({zone},{x},{z},3)"):
                raise RuntimeError(f"Warp rejected for {p}")
            game("wait", f"Mod.Game.FieldReady() and Mod.Game.Zone()=={zone} and "
                 f"Mod.Game.GetPlayer().position~=nil and Mod.Game.GetPlayer().position.x=={x} "
                 f"and Mod.Game.GetPlayer().position.z=={z}")
            path = output / f"{zone}-{p['x']}-{p['z']}.png"
            deadline = time.monotonic() + 10
            while True:
                game("screenshot", str(path))
                percent = inspect_image(path)
                if percent is not None:
                    break
                if time.monotonic() >= deadline:
                    raise RuntimeError(f"Expected visible field at {p}, observed black mask in {path}")
            yield dict(p, image=path.name, void_percent=percent, detected=percent >= MIN_PERCENT)
    finally:
        game("stop")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--zone", type=int, action="append")
    parser.add_argument("--capture", type=Path, help="start Eidos and save PNGs and results here")
    parser.add_argument("--all", action="store_true", help="keep every candidate tile")
    parser.add_argument("--image", type=Path, nargs="+", help="inspect existing field screenshots")
    parser.add_argument("--mod", default="kanto-lab")
    args = parser.parse_args()
    if args.image:
        for path in args.image:
            value = inspect_image(path)
            print(json.dumps(dict(image=str(path), void_percent=value,
                                  detected=None if value is None else value >= MIN_PERCENT)))
        return
    points = [p for p in candidates() if not args.zone or p["zone"] in args.zone]
    if not args.all:
        points = list(sample(points))
    if args.capture and points:
        args.capture.mkdir(parents=True, exist_ok=True)
        with (args.capture / "results.jsonl").open("w") as report:
            for row in capture(points, args.capture.resolve(), args.mod):
                print(json.dumps(row), file=report, flush=True)
                if row["detected"]:
                    print(json.dumps(row), flush=True)
    else:
        for point in points:
            print(json.dumps(point))


if __name__ == "__main__":
    main()
