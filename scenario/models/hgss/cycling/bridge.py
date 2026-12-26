"""Fit HeartGold land 176–179 to the flat Route 17 grid used by Kenon."""
from struct import pack, pack_into, unpack_from
from zipfile import ZipFile

from extract import HERE, records, u32

# The bridge slopes in HGSS. Heights are in units of 1/1024 tile.
PROFILES = (
    [(0, 5120), (8, 5120), (12, 5088), (16, 4960), (24, 4703), (32, 4414)],
    [(0, 4426), (32, 3287)],
    [(0, 3284), (32, 2104)],
    [(0, 2159), (32, 1024)],
)


def height(row, x, z):
    keys = PROFILES[row]
    for (a, low), (b, high) in zip(keys, keys[1:]):
        if z <= b:
            break
    offset = low + (high - low) * (z - a) / (b - a)
    if row == 0 and x >= 44:
        offset += 4 * max(0, z - 24)
    return round(offset)


def commands(data, shape):
    """Expand relative GX positions before moving a strip to another block."""
    pos = shape + u32(data, shape + 8)
    end = pos + u32(data, shape + 12)
    x = y = z = 0
    while pos < end:
        ops = data[pos:pos + 4]
        pos += 4
        for op in ops:
            if not op:
                continue
            assert op in (0x20, 0x21, 0x22, 0x40, 0x41) or 0x23 <= op <= 0x28
            size = 8 if op == 0x23 else 0 if op == 0x41 else 4
            argument = data[pos:pos + size]
            pos += size
            if op == 0x23:
                x, y, z = unpack_from('<hhh', argument)
            elif op in (0x24, 0x28):
                word = u32(argument, 0)
                dx, dy, dz = [((word >> bit) + 512) % 1024 - 512 for bit in (0, 10, 20)]
                if op == 0x24:
                    x, y, z = 64 * dx, 64 * dy, 64 * dz
                else:
                    x, y, z = x + dx, y + dy, z + dz
            elif op == 0x25:
                x, y = unpack_from('<hh', argument)
            elif op == 0x26:
                x, z = unpack_from('<hh', argument)
            elif op == 0x27:
                y, z = unpack_from('<hh', argument)
            else:
                yield op, argument
                continue
            yield 0x23, (x, y, z)
    assert pos == end


def encode(stream):
    result = bytearray()
    for i in range(0, len(stream), 4):
        ops, args = zip(*stream[i:i + 4])
        result.extend(bytes(ops).ljust(4, b'\0'))
        result.extend(b''.join(args))
    return result or bytes(4)


def split(data, shape, row):
    halves = [[], []]
    run = []
    state = {}
    for op, arg in commands(data, shape):
        if op == 0x40:
            run = [(op, arg), *state.items()]
        elif op in (0x20, 0x21, 0x22):
            state[op] = arg
            run.append((op, arg))
        elif op == 0x23:
            x, y, z = arg
            x += 34 * 1024
            y -= height(row, x / 1024, 16 + z / 1024)
            run.append((op, (x, y, z)))
        elif op == 0x41:
            # Keep each primitive whole. A double position scale accommodates
            # wide strips that overhang their owning block.
            xs = [v[0] for cmd, v in run if cmd == 0x23]
            east = min(xs) + max(xs) >= 64 * 1024
            center = 48 if east else 16
            for cmd, v in run:
                if cmd == 0x23:
                    x, y, z = v
                    v = pack('<hhhxx', round((x - center * 1024) / 2), round(y / 2), round(z / 2))
                halves[east].append((cmd, v))
            halves[east].append((op, arg))
            run = []
    assert not run
    return [encode(h) for h in halves]


def water(row, level):
    """Continue both HGSS sea layers across Kenon's wider camera frustum."""
    halves = []
    # Join the water at exactly the same elevation on both sides of each seam.
    shore = (5120, 4420, 3286, 2130, 1024)
    for side in range(2):
        stream = [(0x40, pack('<I', 1)), (0x21, pack('<I', 0x0127fc00))]
        for start in range(0, 32, 8):
            for x, z in ((0, start+8), (32, start+8), (32, start), (0, start)):
                y = level - (shore[row] * (32 - z) + shore[row+1] * z) / 32
                stream.append((0x22, pack('<hh', (x-2)*256, (z-14)*256)))
                stream.append((0x23, pack('<hhhxx', (x-16)*512, round(y/2), (z-16)*512)))
        stream.append((0x41, b''))
        halves.append(encode(stream))
    return halves


def convert(data, row, output=HERE):
    mdl = u32(data, 16)
    model = mdl + u32(next(iter(records(data, mdl + 8).values())), 0)
    assert u32(data, model + 28) == 64 * 4096
    base = model + u32(data, model + 12)
    shapes = [base + u32(rec, 0) for rec in records(data, base).values()]
    first = min(s + u32(data, s + 8) for s in shapes)
    parts = [split(data, s, row) for s in shapes]
    # The original perspective only needs 32 tiles of ocean on most rows.
    lower = [25, 11, 13, 1][row]
    for i, level in enumerate((448, 512), lower):
        assert all(v[1] == level for op, v in commands(data, shapes[i]) if op == 0x23)
        parts[i] = water(row, level)
    for side, suffix in enumerate('we'):
        out = bytearray(data[:first])
        pack_into('<II', out, model + 28, 128 * 4096, 32)
        for shape, pair in zip(shapes, parts):
            pack_into('<II', out, shape + 8, len(out) - shape, len(pair[side]))
            out.extend(pair[side])
        for offset, start in [(8, 0), (mdl + 4, mdl), (model, model), (model + 16, model)]:
            pack_into('<I', out, offset, len(out) - start)
        (output / f'{176 + row}{suffix}.nsbmd').write_bytes(out)


if __name__ == '__main__':
    with ZipFile(HERE.parent / 'heartgold-jp.zip') as archive:
        for i in range(176, 180):
            name, = [f for f in archive.namelist() if f.startswith(f'land/{i}_')]
            convert(archive.read(name), i - 176)
