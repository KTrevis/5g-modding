"""Compile the opening camera track. The campaign supplies the three anchors."""
import argparse
from pathlib import Path

OUTPUT = Path(__file__).with_name("new-game-camera.txt")
FRAMES = 300
FADE_IN = FADE_OUT = 1
HIDE_PLAYER = 1


def sample(frame):
    t = frame / FRAMES
    t = t * t * (3 - 2 * t)
    s = 1 - t
    # Quadratic Bézier weights and scale relative to the field camera distance.
    return s * s, 2 * s * t, t * t, 1.24 - 0.46 * t


def compile_track():
    rows = [f"CAM1 {FRAMES + 1} {FADE_IN} {FADE_OUT} {HIDE_PLAYER}"]
    for frame in range(FRAMES + 1):
        rows.append(" ".join(map(repr, sample(frame))))
    return "\n".join(rows) + "\n"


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
