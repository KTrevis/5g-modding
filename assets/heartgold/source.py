"""One IPKJ input for the extractor, casino and future rebuilds."""
from hashlib import sha256
from pathlib import Path
import json

import ndspy.rom

# Only this revision has been verified against the model and overlay offsets.
IPKJ = "e912cb9bcd2a5f122deb1a660af15e4383d249d0a88ba8ed61f670832081d43a"


class Extracted:
    idCode = b"IPKJ"

    def __init__(self, path):
        self.path = path
        if (path / "source.sha256").read_text().strip() != IPKJ:
            raise ValueError("Unknown HeartGold extraction")

    def getFileByName(self, name):
        return (self.path / name).read_bytes()


def load(path):
    path = Path(path)
    if path.is_dir():
        return Extracted(path)
    data = path.read_bytes()
    if data[12:16] != b"IPKJ" or sha256(data).hexdigest() != IPKJ:
        raise ValueError("ROM incompatible. Utiliser HeartGold japonais (IPKJ) non modifié.")
    return ndspy.rom.NintendoDSRom(data)


def unpack(path, out):
    rom = load(path)
    index = []
    for i, data in enumerate(rom.files):
        name = rom.filenames.filenameOf(i) or f"_unnamed/{i}"
        dest = out / name
        dest.parent.mkdir(parents=True, exist_ok=True)
        dest.write_bytes(data)
        index.append(dict(id=i, path=name, size=len(data)))
    (out / "overlay77.bin").write_bytes(rom.loadArm9Overlays([77])[77].data)
    (out / "files.json").write_text(json.dumps(index, indent=2))
    (out / "source.sha256").write_text(IPKJ)


if __name__ == "__main__":
    import sys
    unpack(Path(sys.argv[1]), Path(sys.argv[2]))
