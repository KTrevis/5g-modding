"""List the palette slots used by both battle poses, from the local game archive."""
import argparse
from collections import Counter
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[4] / "mods/better-shinies"))
from preview import open_archive, palette, pose


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("species", type=int, nargs="+")
    ids = parser.parse_args().species
    if not all(1 <= i <= 649 for i in ids):
        parser.error("expected National Pokédex numbers 1..649")
    archive = open_archive()
    for i in ids:
        base = 20 * i
        normal, shiny = (palette(archive, base + offset) for offset in (18, 19))
        face, back = (Counter(pose(archive, base + offset)[2]) for offset in (0, 9))
        print(f"#{i:03d}  normal   shiny    face   dos (pixels)")
        for slot in range(1, 16):
            key = format(slot, "x")
            if face[key] or back[key]:
                print(f"{slot:4}  {normal[slot]}  {shiny[slot]}  {face[key]:4}  {back[key]:4}")


if __name__ == "__main__":
    main()
