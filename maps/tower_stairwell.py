"""Build the separate stairwell experiment without touching the live Kanto mod."""
import json
from pathlib import Path
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]


def prepare(plans):
    for i in range(7):
        path = plans / f"lavender-tower-{i+1}.json"
        floor = json.loads(path.read_text())
        floor["room"].pop("spiral_stairs", None)
        for warp in floor["warps"]:
            if warp["kind"] == "up":
                warp["to"] = [968+i, 0]
            elif warp["kind"] == "down":
                warp["to"] = [967+i, 1]
        path.write_text(json.dumps(floor))
        if i == 6:
            break
        stair = {
            "zone": 968+i, "chunks": [2256+i], "name": floor["name"],
            "props": [], "music": floor["music"], "spawn": [6, 16],
            "room": {"bounds": [6, 16, 21, 1], "floor": "km217_033",
                     "wall": "km242_042", "stairwell": True},
            "warps": [
                {"at": [5, 16], "kind": "down", "to": [502+i, 1]},
                {"at": [27, 16], "kind": "up", "to": [503+i, 0]},
            ],
        }
        (plans / f"tower-stairwell-{i}.json").write_text(json.dumps(stair))


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as work:
        plans = Path(work) / "plans"
        stage = Path(work) / "stage"
        shutil.copytree(ROOT / "maps/plans", plans)
        prepare(plans)
        subprocess.run([ROOT / "scripts/maps/kenon-map", "compile", plans, stage], check=True, stdout=subprocess.DEVNULL)
        output = ROOT / "build-atlas/lavanville/escalier/cage/kanto"
        shutil.copytree(ROOT / "mods/kanto", output, dirs_exist_ok=True)
        shutil.copytree(stage / "mod/a", output / "a", dirs_exist_ok=True)
        print(";".join(str(output if p.name == "kanto" else p)
                       for p in sorted((ROOT / "mods").iterdir())
                       if p.is_dir() and not (p / ".dev-only").exists()))
