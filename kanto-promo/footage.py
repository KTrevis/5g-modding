"""Transcode one continuous range of 60 Hz Eidos window captures."""

import argparse
from pathlib import Path
import shutil
import subprocess
from tempfile import TemporaryDirectory


def transcode(source, target, start, end, *, field=False, step=1):
    """Use [start, end) at game speed. Never silently substitute an old clip."""
    if start < 0 or end <= start or step not in (1, 2, 3):
        raise ValueError("Expected 0 <= start < end and step 1, 2 or 3")
    if target.exists():
        raise FileExistsError(target)
    frames = [source / f"eidos_boot_frame{i}_window.bmp" for i in range(start, end, step)]
    for frame in frames:
        if not frame.is_file():
            raise FileNotFoundError(frame)
    target.parent.mkdir(parents=True, exist_ok=True)
    filters = ["setsar=1"]
    if field:
        filters[:0] = ["crop=iw*0.9:ih*0.9:iw*0.05:ih*0.085", "scale=1536:864:flags=lanczos"]
    with TemporaryDirectory(dir=target.parent) as tmp:
        result = Path(tmp) / "clip.mp4"
        cmd = [
            "ffmpeg", "-v", "error", "-f", "image2pipe", "-framerate", str(60 // step),
            "-vcodec", "bmp", "-i", "-", "-vf", ",".join(filters), "-an",
            "-c:v", "libx264", "-preset", "veryfast", "-crf", "15",
            "-pix_fmt", "yuv420p", "-g", str(60 // step), str(result),
        ]
        with subprocess.Popen(cmd, stdin=subprocess.PIPE) as proc:
            with proc.stdin:
                for frame in frames:
                    with frame.open("rb") as stream:
                        shutil.copyfileobj(stream, proc.stdin)
        if proc.returncode:
            raise subprocess.CalledProcessError(proc.returncode, cmd)
        target.hardlink_to(result)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="Folder containing eidos_boot_frameN_window.bmp")
    parser.add_argument("target", type=Path, help="New MP4 file")
    parser.add_argument("start", type=int, help="First frame")
    parser.add_argument("end", type=int, help="First excluded frame")
    parser.add_argument("--field", action="store_true", help="Legacy 90%% crop and 1536x864 scale")
    parser.add_argument("--step", type=int, choices=[1, 2, 3], default=1, help="Sample at 60, 30 or 20 fps")
    transcode(**vars(parser.parse_args()))
