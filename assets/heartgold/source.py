"""Japanese HeartGold and SoulSilver sources for local builds."""
from hashlib import sha256
from pathlib import Path
import json


# Keep the publisher reference separate from local cartridge variants.
IPKJ = "e912cb9bcd2a5f122deb1a660af15e4383d249d0a88ba8ed61f670832081d43a"


class Extracted:
    def __init__(self, path):
        self.path = path
        marker = path / "gamecode"
        self.idCode = marker.read_bytes() if marker.is_file() else b"IPKJ"
        if self.idCode not in (b"IPKJ", b"IPGJ"):
            raise ValueError("Unknown HGSS extraction")

    def getFileByName(self, name):
        return (self.path / name).read_bytes()


def check_header(header):
    if len(header) < 512:
        raise ValueError("Truncated cartridge header")
    crc = 0xffff
    for byte in header[:0x15e]:
        crc ^= byte
        for _ in range(8):
            crc = (crc >> 1) ^ (0xa001 if crc & 1 else 0)
    if crc != int.from_bytes(header[0x15e:0x160], "little"):
        raise ValueError("Damaged cartridge header")


def load(path):
    import ndspy.rom


    path = Path(path)
    if path.is_dir():
        return Extracted(path)
    data = path.read_bytes()
    check_header(data)
    if data[12:16] not in (b"IPKJ", b"IPGJ"):
        raise ValueError("Expected Japanese HeartGold or SoulSilver.")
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
    (out / "source.sha256").write_text(sha256(Path(path).read_bytes()).hexdigest())
    (out / "gamecode").write_bytes(rom.idCode)


if __name__ == "__main__":
    import sys
    unpack(Path(sys.argv[1]), Path(sys.argv[2]))
