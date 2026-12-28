"""Portable IPKJ 3D library. Preserve native Nitro formats and archive/member IDs."""
import csv
import json
from pathlib import Path
import struct
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[1] / "aletheia/tools/assets"))
from narc import Narc, decompress_lz11

COMPRESSED = {"a/2/4/3", "a/2/4/4"}


def _entries(compressed=None):
    # The legacy ZIP deduplicates aliases. Keep ALL source IDs here, including
    # fielddata/build_model and data/ aliases of numbered archives.
    with (HERE / "library.tsv").open(encoding="utf-8") as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            source = row["source"]
            if compressed is not None and (source in COMPRESSED) != compressed:
                continue
            member = int(row["member"])
            suffix = Path(row["file"]).suffix
            name = f"hgss/3d/{source}/{member}{suffix}"
            yield name, source, member, int(row["offset"]), row["name"]


def _container_size(data, start, end, name):
    magic = ("B" + name[-2:].upper() + "0").encode()
    if start + 16 > end or data[start:start+6] != magic + b"\xff\xfe":
        raise ValueError(f"Bad Nitro header for {name}")
    size, header, blocks = struct.unpack_from("<IHH", data, start + 8)
    if header != 16 or not blocks or size < header + 4 * blocks or start + size > end:
        raise ValueError(f"Bad Nitro size for {name}")
    return size


def iter_ranges(raw):
    """Copy the original standalone container, excluding any surrounding map data."""
    previous = None
    for name, source, member, offset, _ in _entries(False):
        if source != previous:
            data = (raw / source).read_bytes()
            bank = Narc(data) if data.startswith(b"NARC") else None
            previous = source
        start, end = 0, len(data)
        if bank is not None:
            item = bank.subfiles[member]
            start, end = item.offset, item.offset + item.size
        start += offset
        yield name, source, start, _container_size(data, start, end, name)


def extra_assets(raw):
    """Only these two archives need LZ11 decompression before use."""
    banks = {source: Narc((raw / source).read_bytes()) for source in COMPRESSED}
    outputs = {}
    for name, source, member, offset, _ in _entries(True):
        data = decompress_lz11(banks[source].read(member))
        size = _container_size(data, offset, len(data), name)
        outputs[name] = data[offset:offset+size]
    return outputs


def metadata(raw):
    """Stable paths, optional model names and numeric Kenon placement IDs."""
    index = {name: {"archive": source, "member": member, "name": label}
             for name, source, member, _, label in _entries()}
    for name, data in iter_assets(raw):
        record = index[name]
        source, member = record["archive"], record["member"]
        blocks, = struct.unpack_from("<H", data, 14)
        for i in range(blocks):
            block, = struct.unpack_from("<I", data, 16 + 4*i)
            if data[block:block+4] == b"TEX0":
                # TEX0 dictionary entry order is the stable slot number.
                record["textures"] = data[block+61]
        if source in ("a/0/4/0", "a/1/4/8") and "textures" in record:
            # A prop requires an embedded texture block. Some members have none.
            record["model"] = (0xc000 if source == "a/0/4/0" else 0xd000) + member
        if source == "a/0/4/4":
            record["terrain"] = f"hg{member:03d}_"
    return {"hgss/3d/index.json": json.dumps(index, separators=(",", ":")).encode()}


def iter_assets(raw):
    previous = None
    for name, source, offset, size in iter_ranges(raw):
        if previous != source:
            data = (raw / source).read_bytes()
            previous = source
        yield name, data[offset:offset+size]
    yield from extra_assets(raw).items()
