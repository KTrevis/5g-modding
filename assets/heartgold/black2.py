"""Verify the Black 2 / White 2 cartridge and run the player generator locally."""
from contextlib import contextmanager
import ctypes
from hashlib import sha256
import json
from pathlib import Path
import struct
import subprocess
import tempfile
import zipfile

from source import check_header

UPDATES = Path(__file__).resolve().parents[2] / "updates"
ROM = next(r for r in json.loads((UPDATES / "roms.json").read_bytes()) if r["id"] == "black2")
RECIPES = json.loads((UPDATES / "generators/recipes.json").read_bytes())
JOBS = [job for job in RECIPES.values() if job["module"] == "pwt"]
OUTPUTS = {"mods/kanto/" + job["output"]: job["sha256"] for job in JOBS}


@contextmanager
def cartridge(path):
    if zipfile.is_zipfile(path):
        with zipfile.ZipFile(path) as archive:
            names = [name for name in archive.namelist() if name.lower().endswith(".nds")]
            if len(names) != 1 or archive.getinfo(names[0]).file_size > ROM["size"]:
                raise ValueError("Expected one Black 2 or White 2 .nds in the ZIP")
            with archive.open(names[0]) as rom:
                yield rom
    else:
        with path.open("rb") as rom:
            yield rom


def unpack(path, stage):
    with cartridge(path) as rom:
        header = rom.read(512)
        check_header(header)
        if header[12:15] not in (b"IRE", b"IRD") or header[15] not in b"OFDIS":
            raise ValueError("Expected " + ROM["title"])
        fat, length = struct.unpack_from("<II", header, 0x48)
        if fat < 512 or length % 8 or not 419 * 8 <= length <= 65536 * 8:
            raise ValueError("Invalid sequel file table")
        rom.seek(fat)
        table = rom.read(length)
        if len(table) != length:
            raise ValueError("Truncated sequel file table")
        stage.mkdir(parents=True)
        ranges = sorted((a, b, i) for i, (a, b) in enumerate(struct.iter_unpack("<II", table)))
        total = 0
        for start, end, index in ranges:
            total += end - start
            if end < start or end > ROM["size"] or total > ROM["size"] or (start != end and start < 512):
                raise ValueError("Invalid NitroFS range")
            remaining = end - start
            with (stage / str(index)).open("wb") as out:
                if remaining:
                    rom.seek(start)
                while remaining:
                    data = rom.read(min(remaining, 256 << 10))
                    if not data:
                        raise ValueError("Truncated NitroFS file")
                    out.write(data)
                    remaining -= len(data)


def extract(raw, stage):
    if not 0 < (raw / "418").stat().st_size <= 2 << 20:
        raise ValueError("Invalid PWT range")
    bank = (raw / "418").read_bytes()
    src = bytearray(struct.pack("<III", 4, 0, len(bank)) + bank + bytes(-len(bank) % 4))
    buf = (ctypes.c_char * len(src)).from_buffer(src)
    with tempfile.TemporaryDirectory() as work:
        lib = Path(work) / "pwt.so"
        subprocess.run(["cc", "-shared", "-fPIC", UPDATES / "generators/pwt.c", "-o", lib], check=True)
        generate = ctypes.CDLL(str(lib)).generate
        for job in JOBS:
            out = ctypes.create_string_buffer(job["limit"])
            selector, source = job["inputs"]
            if not selector.startswith("u32/") or source != "rom/black2/418":
                raise ValueError("Invalid PWT recipe")
            struct.pack_into("<I", src, 4, int(selector[4:]))
            size = generate(buf, len(src), out, len(out))
            if not size or sha256(out[:size]).hexdigest() != job["sha256"]:
                raise ValueError("Invalid Black 2 output " + job["output"])
            dest = stage / "mods/kanto" / job["output"]
            dest.parent.mkdir(parents=True, exist_ok=True)
            dest.write_bytes(out[:size])
