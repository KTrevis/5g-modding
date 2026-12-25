"""Decode the supplied HeartGold soundtrack with NCSF123, then level-match cuts."""

import os
import struct
import subprocess as sp
import sys
import tempfile
import zipfile
import zlib
from pathlib import Path

root = Path(__file__).resolve().parent
cache = root.parent / "build-atlas/promo"
player = cache / "ncsftool/NCSF123/bin/Release/net10.0/NCSF123.dll"
# Constant gain per source keeps its native dynamics. No note conversion.
levels = {1258: 10, 1046: 8, 1126: 3, 1127: 3, 1069: 5, 1119: 4, 1124: 2}


def archive(source):
    if source.suffix.lower() == ".sdat":
        return source.read_bytes()
    import ndspy.rom

    with zipfile.ZipFile(source) as bundle:
        (name,) = [name for name in bundle.namelist() if name.lower().endswith(".nds")]
        rom = ndspy.rom.NintendoDSRom(bundle.read(name))
    return rom.getFileByName("data/sound/gs_sound_data.sdat")


def main(source):
    data = archive(source)
    program = zlib.compress(data, 2)
    output = root / "public/local"
    output.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as work:
        for index, gain in levels.items():
            seq = root.parent / f"mods/kanto/wb_sound_data.sdat/hgss/{index}.sseq"
            if seq.read_bytes() not in data:
                raise ValueError(f"Sequence {index} does not match the game library")
            # NCSF wraps the unmodified SDAT with an index into its sequence table.
            path = Path(work) / f"{index}.ncsf"
            path.write_bytes(
                b"PSF%"
                + struct.pack("<4I", 4, len(program), zlib.crc32(program), index)
                + program
                + b"[TAG]title=Kanto\n"
            )
            wav = path.with_suffix(".wav")
            sp.run(
                [
                    "dotnet",
                    player,
                    "output",
                    "-l",
                    "30",
                    "-f",
                    "0",
                    "-s",
                    "48000",
                    "-v",
                    "0.35",
                    "-o",
                    wav,
                    path,
                ],
                check=True,
                env={**os.environ, "LANG": "en_US.UTF-8", "LC_ALL": "en_US.UTF-8"},
            )
            sp.run(
                [
                    "ffmpeg",
                    "-loglevel",
                    "error",
                    "-y",
                    "-i",
                    wav,
                    "-af",
                    f"volume={gain}dB",
                    "-c:a",
                    "pcm_s24le",
                    output / f"hg-{index}.wav",
                ],
                check=True,
            )


if __name__ == "__main__":
    main(Path(sys.argv[1]))
