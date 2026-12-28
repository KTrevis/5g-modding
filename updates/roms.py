"""Describe a required DS cartridge without publishing its contents."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import struct

MAX_SIZE = 512 << 20
CONFIG = Path(__file__).with_name("roms.json")


def validate(roms):
    if not isinstance(roms, list) or len(roms) > 32:
        raise ValueError("Invalid required ROM list")
    ids, hashes = {"black", "heartgold"}, set()
    for r in roms:
        if (not isinstance(r, dict) or set(r) != {"id", "title", "code", "size", "sha256", "cache_sha256"}
                or any(not isinstance(v, str) for k, v in r.items() if k != "size")
                or not re.fullmatch(r"[a-z][a-z0-9_]{0,31}", r["id"]) or r["id"] in ids
                or not re.fullmatch(r"[A-Z0-9]{4}", r["code"]) or r["code"] in ("IRBO", "IPKJ")
                or not r["title"].strip() or len(r["title"].encode()) > 120 or not r["title"].isprintable()
                or type(r["size"]) is not int or not 512 <= r["size"] <= MAX_SIZE
                or not all(re.fullmatch(r"[0-9a-f]{64}", r[k]) for k in ("sha256", "cache_sha256"))
                or r["sha256"] in hashes):
            raise ValueError("Invalid or duplicate required DS ROM")
        ids.add(r["id"])
        hashes.add(r["sha256"])
    return roms


def describe(path, identifier, title):
    size = path.stat().st_size
    if not 512 <= size <= MAX_SIZE:
        raise ValueError("Invalid DS ROM size")
    with path.open("rb") as f:
        sha = hashlib.sha256()
        for block in iter(lambda: f.read(256 << 10), b""):
            sha.update(block)
        digest = sha.hexdigest()
        f.seek(0)
        header = f.read(512)
        fat, length = struct.unpack_from("<II", header, 0x48)
        if fat < 512 or length % 8 or not 8 <= length <= 65536 * 8 or fat + length > size:
            raise ValueError("Invalid NitroFS table")
        f.seek(fat)
        table = f.read(length)
        cache = hashlib.sha256(struct.pack("<I", length // 8))
        total = 0
        for start, end in struct.iter_unpack("<II", table):
            if not start <= end <= size or (start != end and start < 512):
                raise ValueError("Invalid NitroFS file")
            total += end - start
            if total > size:
                raise ValueError("Oversize NitroFS")
            cache.update(struct.pack("<I", end - start))
        for start, end in struct.iter_unpack("<II", table):
            f.seek(start)
            remaining = end - start
            while remaining:
                chunk = f.read(min(remaining, 256 << 10))
                if not chunk:
                    raise ValueError("Truncated NitroFS")
                cache.update(chunk)
                remaining -= len(chunk)
    return validate([dict(id=identifier, title=title, code=header[12:16].decode("ascii"),
                          size=size, sha256=digest, cache_sha256=cache.hexdigest())])[0]


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("rom", type=Path)
    parser.add_argument("id")
    parser.add_argument("title")
    parser.add_argument("--add", action="store_true", help="Add this mandatory game to roms.json")
    args = parser.parse_args()
    entry = describe(args.rom, args.id, args.title)
    if args.add:
        entries = validate([*validate(json.loads(CONFIG.read_bytes())), entry])
        tmp = CONFIG.with_suffix(".json.tmp")
        tmp.write_text(json.dumps(entries, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        tmp.replace(CONFIG)
    print(json.dumps(entry, indent=2, ensure_ascii=False))
