"""Build the portable IPKJ library index. Only metadata goes into clients."""
from hashlib import sha256
import json
from pathlib import Path
import struct


def members(data):
    """Return original member IDs as indices into a list of (offset, length)."""
    if data.startswith(b"NARC"):
        if data[16:20] != b"BTAF":
            raise ValueError("Invalid NARC allocation table")
        size, count = struct.unpack_from("<IH", data, 20)
        names = 16 + size
        base = names + struct.unpack_from("<I", data, names + 4)[0]
        if data[names:names+4] != b"BTNF" or data[base:base+4] != b"GMIF":
            raise ValueError("Invalid NARC layout")
        for i in range(count):
            start, end = struct.unpack_from("<II", data, 28 + 8 * i)
            yield base + 8 + start, end - start
    elif data.startswith(b"SDAT"):
        fat, = struct.unpack_from("<I", data, 32)
        if data[fat:fat+4] != b"FAT ":
            raise ValueError("Invalid SDAT allocation table")
        count, = struct.unpack_from("<I", data, fat + 8)
        for i in range(count):
            yield struct.unpack_from("<II", data, fat + 12 + 16 * i)


def build(raw=Path(__file__).resolve().parents[1] / "extract/heartgold/raw"):
    files = json.loads((raw / "files.json").read_bytes())
    for i, item in enumerate(files):
        path = raw / item["path"]
        data = path.read_bytes()
        if item["id"] != i or len(data) != item["size"]:
            raise ValueError(f"Stale NitroFS index at {path}")
        item["sha256"] = sha256(data).hexdigest()
        if spans := list(members(data)):
            if any(length < 0 or start + length > len(data) for start, length in spans):
                raise ValueError(f"Invalid member range at {path}")
            item["members"] = spans
    return json.dumps(files, separators=(",", ":")).encode()
