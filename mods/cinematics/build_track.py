"""Compile the opening camera track. The campaign supplies the three anchors."""
import argparse
from pathlib import Path

OUTPUT = Path(__file__).with_name("new-game-camera.txt")
FADE_IN = FADE_OUT = 1
HIDE_PLAYER = 1

# Each shot eases between two poses, then the next one cuts in. A pose is
# (weights of anchors A, B and C), distance scale, yaw and pitch in degrees.
# The angles are relative to the field camera. Positive yaw moves the camera
# to the east of its target, negative pitch lowers it.
SHOTS = [
    # Rise from the southern shore towards the town.
    (120, ((0.78, 0.05, 0.17), 1.15, -28, -14), ((0.50, 0.13, 0.37), 1.05, -8, -4)),
    # Circle the residents beside the town sign.
    (100, ((0.25, 0.00, 0.75), 0.82, 34, -18), ((0.22, 0.05, 0.73), 0.75, 2, -14)),
    # Pass the southern resident and look up at the laboratory.
    (100, ((0.57, 0.33, 0.10), 0.75, -38, -16), ((0.22, 0.57, 0.21), 1.00, -14, -8)),
    # Drop from above the town to the player's house and the usual angle.
    (130, ((0.25, 0.25, 0.50), 1.45, 20, 22), ((0.00, 0.00, 1.00), 0.78, 0, 0)),
]


def pose(start, end, t):
    t = t * t * (3 - 2 * t)
    a, b = (list(p[0][:2]) + list(p[1:]) for p in (start, end))
    x, y, *view = (round(u + (v - u) * t, 6) for u, v in zip(a, b))
    return x, y, round(1 - x - y, 6), *view


def samples():
    for frames, start, end in SHOTS:
        for frame in range(frames + 1):
            yield pose(start, end, frame / frames)


def compile_track():
    rows = [" ".join(map(str, sample)) for sample in samples()]
    return "\n".join([f"CAM2 {len(rows)} {FADE_IN} {FADE_OUT} {HIDE_PLAYER}", *rows]) + "\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    track = compile_track()
    if args.check:
        if OUTPUT.read_text() != track:
            raise SystemExit(f"Regenerate {OUTPUT.name} with {Path(__file__).name}")
    else:
        OUTPUT.write_text(track)
