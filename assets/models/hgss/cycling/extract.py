"""Rebuild the Route 17 texture bank from the supplied Japanese HeartGold ZIP."""
from pathlib import Path
from struct import pack, pack_into, unpack_from
from zipfile import ZipFile

HERE = Path(__file__).resolve().parent


def u16(data, at):
    return unpack_from("<H", data, at)[0]


def u32(data, at):
    return unpack_from("<I", data, at)[0]


def records(data, at):
    sub = at + u16(data, at + 6)
    stride = u16(data, sub)
    names = sub + u16(data, sub + 2)
    result = {}
    for i in range(data[at + 1]):
        start = sub + 4 + i * stride
        name = data[names + 16 * i:names + 16 * (i + 1)]
        result[name] = data[start:start + stride]
    return result


def bindings(data):
    mdl = u32(data, 16)
    model = mdl + u32(next(iter(records(data, mdl + 8).values())), 0)
    materials = model + u32(data, model + 8)
    return [records(data, materials + u16(data, materials + k)) for k in (0, 2)]


def dictionary(entries):
    # Nitro uses a Patricia tree for banks of 16 or more names.
    keys = [0]
    nodes = [[127, 0, 0, 0]]
    for i, name in enumerate(entries):
        key = int.from_bytes(name, "little")

        def branch(node):
            return 1 + ((key >> nodes[node][0]) & 1)

        def descend(limit):
            parent, child = 0, nodes[0][1]
            while nodes[parent][0] > nodes[child][0] > limit:
                parent, child = child, nodes[child][branch(child)]
            return parent, child

        _, match = descend(-1)
        bit = (key ^ keys[match]).bit_length() - 1
        parent, child = descend(bit)
        nodes.append([bit, child, child, i])
        nodes[-1][branch(-1)] = i + 1
        nodes[parent][branch(parent)] = i + 1
        keys.append(key)

    count = len(entries)
    size = len(next(iter(entries.values())))
    sub = 8 + len(nodes) * 4
    length = sub + 4 + count * (size + 16)
    return (pack("<BBHHH", 0, count, length, 8, sub)
            + b"".join(bytes(node) for node in nodes)
            + pack("<HH", size, 4 + count * size)
            + b"".join(entries.values()) + b"".join(entries))


def subset(data, table, needed, start, length):
    # Stop at the next original offset, including unselected names. Keep aliases.
    offsets = sorted({u16(row, 0) * 8 for row in table.values()} | {length})
    end = dict(zip(offsets, offsets[1:]))
    remap, entries, bank = {}, {}, bytearray()
    for name, row in table.items():
        if name not in needed:
            continue
        old = u16(row, 0) * 8
        if old not in remap:
            remap[old] = len(bank) // 8
            bank.extend(data[start + old:start + end[old]])
        entries[name] = pack("<H", remap[old]) + row[2:]
    if set(entries) != needed:
        raise ValueError(f"Missing bindings: {needed - set(entries)}")
    return dictionary(entries), bank


def build():
    with ZipFile(HERE.parent / "heartgold-jp.zip") as archive:
        lands = []
        for i in range(176, 180):
            name, = [p for p in archive.namelist() if p.startswith(f"land/{i}_")]
            lands.append(archive.read(name))
        return build_bank(lands, archive.read("a/0/4/4/16.nsbtx"))


def build_bank(lands, source):
    textures, palettes = set(), set()
    for land in lands:
        tex, pal = bindings(land)
        textures.update(tex)
        palettes.update(pal)

    block = source[20:]
    if block[:4] != b"TEX0" or u16(block, 28):
        raise ValueError("Expected uncompressed TEX0")
    td, pixels = subset(block, records(block, 60), textures,
                        u32(block, 20), u16(block, 12) * 8)
    pd, colors = subset(block, records(block, u32(block, 52)), palettes,
                        u32(block, 56), u16(block, 48) * 8)
    header = bytearray(block[:60])
    start = len(header) + len(td) + len(pd)
    end = start + len(pixels)
    pack_into("<I", header, 4, end + len(colors))
    pack_into("<H", header, 12, len(pixels) // 8)
    pack_into("<I", header, 20, start)
    pack_into("<II", header, 36, end, end)
    pack_into("<H", header, 48, len(colors) // 8)
    pack_into("<II", header, 52, len(header) + len(td), end)
    result = bytearray(source[:20]) + header + td + pd + pixels + colors
    pack_into("<I", result, 8, len(result))
    return result


if __name__ == "__main__":
    (HERE / "route-17.nsbtx").write_bytes(build())
