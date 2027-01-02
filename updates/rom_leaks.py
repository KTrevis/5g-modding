"""Reject recognizable ROM resources in the files published for the browser import."""
import re
import struct

PNG = b"\x89PNG\r\n\x1a\n"
MAGIC = [b"NARC", b"SDAT", b"SSEQ", b"SBNK", b"SWAR", b"STRM", b"BTX0", b"BMD0", b"BCA0", b"BTA0", b"BTP0", b"BMA0",
         b"RGCN", b"RLCN", b"RECN", b"RNAN", b"RCSN"]
# Programs contain the magic numbers they check and empty headers they fill. Real files declare a size.
NITRO = re.compile(b"(" + b"|".join(MAGIC) + rb")(?:\xff\xfe|\xfe\xff)..(?!\0{4}).{4}\x10\x00", re.S)
# Fragments already present in the native import's patches. Lower these limits when a
# generator replaces an output. Never raise them: write a generator instead.
KNOWN = {
    "graphics": {"PNG": 4, "BMD0": 103, "BTX0": 1},
    "trainers": {"RGCN": 16, "RLCN": 3, "RECN": 1, "RNAN": 1},
    "sound": {"SBNK": 1},
}


def scan(name, data):
    """Count image and Nitro signatures."""
    if name.endswith(".wasm"):
        found = {"PNG": len(re.findall(re.escape(PNG) + b"....IHDR", data, re.S))}
        for match in NITRO.finditer(data):
            kind = match[1].decode()
            found[kind] = found.get(kind, 0) + 1
    else:
        found = {"PNG": data.count(PNG), **{kind.decode(): data.count(kind) for kind in MAGIC}}
    return {kind: count for kind, count in found.items() if count}


def check(files, patches=()):
    """Check the published files by name. `patches` names the BSDiff groups among them."""
    errors = []
    for name, data in sorted(files.items()):
        for kind, count in scan(name, data).items():
            limit = KNOWN.get(name, {}).get(kind, 0)
            if count > limit:
                errors.append(f"{name} has {count} {kind} resources (expected at most {limit})")
        if name in patches and not struct.unpack_from("<I", data, 4)[0]:
            errors.append(f"{name} copies nothing from the player's ROM")
    if errors:
        raise ValueError("ROM data in the browser import. Use a generator in updates/generators.\n" + "\n".join(errors))
